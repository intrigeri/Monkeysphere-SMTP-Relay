package Monkeysphere::SMTP::Relay;

use 5.10.1;

use Moose;
use namespace::autoclean;

BEGIN {
    use Monkeysphere::Types::EmailAddress;
    use Monkeysphere::Types::ExceptionClass;
    use Monkeysphere::Types::MonkeysphereSMTPClient;
}

use MooseX::Method::Signatures;
use MooseX::StrictConstructor;
use MooseX::Types::Path::Class qw{Dir};


=head1 NAME

Monkeysphere::SMTP::Relay - server class to send mail over SMTP with Monkeysphere certificate validation

=cut

use version; our $VERSION = qv('0.01');


=head1 SYNOPSIS

    use Monkeysphere::SMTP::Relay;

    See ms-smtp-relay for a real world usage example.

=cut

with 'MooseX::Daemonize';
with 'Monkeysphere::SMTP::HasToggleableSyslog';
with 'Monkeysphere::SMTP::HasVerbose';
with 'Monkeysphere::SMTP::HasLogger';
with 'MooseX::Getopt::Dashes';

use Carp;
use Config::Any ();
use Data::Dumper::Concise;
use Email::Address;
use English qw{-no_match_vars};
use Exception::Class::TryCatch;
use File::Slurp qw{slurp};
use IPC::Open2;
use JSON::XS;
use LWP::UserAgent;
use Monkeysphere::SMTP::Client;
use Net::DNS::Resolver;
use Net::SMTP::Server;
use Net::SSLGlue::SMTP;
use Net::SSLeay;
use Path::Class;
use URI;
use signatures;

use X::Monkeysphere::SMTP::InvalidCertificate;
use X::Monkeysphere::SMTP::MsvaConnectionError;
use X::Monkeysphere::SMTP::NoMX;
use X::Monkeysphere::SMTP::NoSMTP;
use X::Monkeysphere::SMTP::NoSTARTTLS;
use X::Monkeysphere::SMTP::OpenSSL;
use X::Monkeysphere::SMTP::SMTPError;

=head1 ATTRIBUTES

=cut

has '+progname' => (
    traits => [ 'NoGetopt' ],
    default => sub { 'monkeysphere-smtp-relay' },
);

# hide some attributes from the --help message.
for my $attr (qw{ basedir dont_close_all_files ignore_zombies no_double_fork pidfile stop_timeout }) {
    has "+$attr" => ( metaclass => 'NoGetopt' );
}

has configdir => (
    documentation => 'Directory where the daemon can find its configuration file.',
    is => 'ro',
    isa => Dir,
    coerce => 1,
    required => 1,
    default => sub { dir( '/', 'etc', 'monkeysphere' ) },
);

has server => (
    traits => [ 'NoGetopt' ],
    is => 'ro',
    isa => 'Net::SMTP::Server',
    required => 1,
    lazy_build => 1
);

has listen_addr => (
    documentation => 'The network addresses this program receives mail on.',
    isa => 'Str',
    is => 'ro',
    required => 1,
    lazy_build => 1,
);

has listen_port => (
    documentation => 'The TCP port this program receives mail on.',
    isa => 'Int',
    is => 'ro',
    required => 1,
    lazy_build => 1,
);

has msva_host => (
    documentation => 'The network address the MSVA is listening on.',
    isa => 'Str',
    is => 'ro',
    required   => 1,
    lazy_build => 1,
);

has msva_port => (
    documentation => 'The TCP port the MSVA is listening on.',
    isa => 'Int',
    is => 'ro',
    required   => 1,
    lazy_build => 1,
);

has lwp_ua => (
    traits => [ 'NoGetopt' ],
    isa => 'LWP::UserAgent',
    is => 'ro',
    required => 1,
    default => sub {
        my $self = shift;
        return LWP::UserAgent->new;
    }
);

has resolver => (
    traits => [ 'NoGetopt' ],
    isa => 'Net::DNS::Resolver',
    is => 'ro',
    required => 1,
    lazy_build => 1,
);

has max_message_size => (
    documentation => 'Messages bigger than this are rejected (bytes).',
    isa => 'Int',
    is => 'ro',
    required => 1,
    lazy_build => 1,
);

has ehlo => (
    documentation => 'The hostname sent by our EHLO command to remote servers.',
    isa => 'Str',
    is => 'ro',
    required => 1,
    lazy_build => 1,
);

has ciphers => (
    documentation => 'The list of SSL ciphers that can be used.',
    isa => 'Str',
    is => 'ro',
    required => 1,
    lazy_build => 1,
);

has ssl_version => (
    documentation => "'SSLv2/3', 'SSLv2', 'SSLv3', or 'TLSv1'",
    isa => 'Str',
    is => 'ro',
    required => 1,
    lazy_build => 1,
);

has 'command' => (
    documentation => 'The start/stop/restart/status passed on the command line',
    traits        => [ 'NoGetopt' ],
    isa           => 'Str',
    is            => 'rw',
    required      => 0,
);


=head1 SUBROUTINES

=head2 pem_to_der

=cut
sub pem_to_der ($pem) {
    my @cmd = qw{openssl x509 -inform PEM -outform DER};
    my $pid = open2(my $out, my $in, @cmd);
    print {$in} $pem;
    close $in;
    my $der = slurp($out);
    close $out;
    waitpid($pid, 0);
    my $openssl_exit_status = $CHILD_ERROR >> 8;
    $openssl_exit_status == 0
        or throw_openssl_exit_status
              code        => 421,
              error       => "OpenSSL exited with an error status",
              exit_status => $openssl_exit_status;

    return $der;
}


=head2 to_nums

=cut
sub to_nums ($str) {
    defined $str or return '';
    my @nums = map { ord($_) } split(//, $str);
    return \@nums;
}


=head1 CONSTRUCTORS

=head2 BUILD

Read and apply settings from configuration file.

=cut

sub BUILD {
    my $self = shift;

    if ( $self->command =~ /^(start|restart)$/ ) {
        $self->apply_config;
    }

    # Propagate syslog and verbose attributes to logger:
    # MooseX::Getopt's new_with_options cannot be around'ed in ::HasLogger
    $self->propagate_to_logger();

    $self->debug(Dumper($self));
}

=head1 METHODS

=cut

=head2 Moose builders

=cut

method _build_listen_addr      { 'localhost' }
method _build_listen_port      { 10066 }
method _build_max_message_size { 10240000 }
method _build_ehlo             { 'localhost' }
method _build_ciphers          { 'HIGH' }
method _build_ssl_version      { 'SSLv2/3' }


method _build_server {
    my $server = Net::SMTP::Server->new($self->listen_addr, $self->listen_port)
        or croak("Unable to build Net::SMTP::Server object: $!\n");
    return $server;
}

method _build_resolver {
    my $resolver = Net::DNS::Resolver->new(
        debug => $self->verbose eq 'debug' ? 1 : undef,
    );
    return $resolver;
}

sub _build_msva_host {
    if (exists $ENV{MONKEYSPHERE_VALIDATION_AGENT_SOCKET}
            && length $ENV{MONKEYSPHERE_VALIDATION_AGENT_SOCKET}) {
        my $msva_uri = URI->new($ENV{MONKEYSPHERE_VALIDATION_AGENT_SOCKET});
        return $msva_uri->host;
    }
    else {
         return 'localhost';
    }

    return;
}

sub _build_msva_port {
    if (exists $ENV{MONKEYSPHERE_VALIDATION_AGENT_SOCKET}
            && length $ENV{MONKEYSPHERE_VALIDATION_AGENT_SOCKET}) {
        my $msva_uri = URI->new($ENV{MONKEYSPHERE_VALIDATION_AGENT_SOCKET});
        return $msva_uri->port;
    }
    elsif (exists $ENV{MSVA_PORT}
            && length $ENV{MSVA_PORT}) {
        return $ENV{MSVA_PORT};
    }

    return;
}

=head2 apply_config

Find a daemon configuration file, read it, apply its setting.

The daemon configuration file shall be called
monkeysphere-smtp-relay.EXTENSION, be written in any supported format,
and be in the $self->configdir directory.

=cut
method apply_config {
    if (! -d $self->configdir) {
        $self->warning("The configuration directory (" . $self->configdir . ") does not exist.");
    }

    my $raw_cfany = Config::Any->load_stems({
        use_ext => 1,
        stems => [ file($self->configdir, 'monkeysphere-smtp-relay') ],
    } );

    if (@{$raw_cfany} > 1) {
        $self->warning("More than one configuration file was found in the "
                     . "configuration directory (" . $self->configdir . "). Ignoring all.");
        return;
    }
    if (@{$raw_cfany} < 1) {
        $self->warning("No supported configuration file could be found in the "
                     . "configuration directory (" . $self->configdir . ").");
        return;
    }

    my @keys = keys %{$raw_cfany->[0]};
    my $configfile = $keys[0];

    $self->debug("Loading the daemon configuration file from " . $configfile . ".");

    my $raw_config = $raw_cfany->[0]->{$configfile};
    $self->fatal(3, "The configuration file must represent a hash structure.")
        unless $raw_config && ref $raw_config && ref $raw_config eq 'HASH';

    my %config = %{$raw_config};
    foreach my $key (keys %config) {
        # Any documented parameter is lazy_build and has thus a has_ATTR predicate.
        my $predicate = "has_$key";
        $self->can("$predicate")
            or $self->fatal(5, "The parameter $key cannot be set from a configuration file. If you think it should, please report a bug.");
        if ($self->$predicate) {
            $self->debug("Not overriding command-line parameter '$key' from configuration file.");
        }
        else {
            $self->$key($config{$key})
                or $self->fatal(4, "Could not set parameter '$key'.");
        }
    }
}

=head2 _usage_format

Override MooseX::Getopt::Basic's default format to take care
of the daemon commands.

=cut
sub _usage_format {
    return "usage: %c ( status | restart | stop | start ) %o";
}

=head2 @mxhosts = mxhosts($host)

This method accepts a domain name as its argument.

It returns an array of MX hosts in "priority" order or an empty array
on error.

=cut
method mxhosts (Str $host) {
    my %mxhosts;

    $self->debug("Querying MX for $host");
    foreach my $rr ($self->resolver->mx($host)) {
        $mxhosts{$rr->exchange} = $rr->preference;
    }
    $self->debug('Finished DNS queries');

    sort { $mxhosts{$a} <=> $mxhosts{$b} } keys %mxhosts;
}

=head2 msva_status

=cut
method msva_status (Str $key) {
    my $msva_host = $self->msva_host;
    my $msva_port = $self->msva_port;

    my $response = $self->lwp_ua->get("http://$msva_host:$msva_port/");

    $response->is_success
        or throw_msva_connection_error
              code  => 421,
              error => "Error connecting to MSVA: " . $response->status_line;

    my %result = %{decode_json($response->decoded_content)};

    return $result{$key};
}

=head2 msva_is_available

=cut
method msva_is_available returns(Bool) {
    my $res;
    eval { $res = $self->msva_status('available') };
    if (catch my $error) {
        $self->fatal(16, "$error");
    }
    return $res;
}

=head2 msva_protoversion

=cut
method msva_protoversion {
    my $res;
    eval { $res = $self->msva_status('protoversion') };
    if (catch my $error) {
        $self->fatal(32, "$error");
    }
    return $res;
}

=head2 monkeysphere_validate

=cut
method monkeysphere_validate (Str $fqdn, $ssl_cert) {
    defined $fqdn     or return;
    defined $ssl_cert or return;

    my $pem = Net::SSLeay::PEM_get_string_X509($ssl_cert);
    my $der = pem_to_der($pem);

    my $postdata = encode_json {
        context => 'smtp',
        peer    => $fqdn,
        pkc     => { data => to_nums $der },
    };

    my $msva_host = $self->msva_host;
    my $msva_port = $self->msva_port;

    $self->debug("Querying MSVA");
    my $response = $self->lwp_ua->post(
        "http://$msva_host:$msva_port/reviewcert",
        Content_Type => 'application/json',
        Content      => $postdata,
    );

    $response->is_success
        or throw_msva_connection_error
              "Error connecting to MSVA: " . $response->status_line;

    my %result = %{decode_json($response->decoded_content)};

    unless ($result{valid}) {
        $self->info("MSVA replied: " . $result{message});
        return;
    }

    $self->debug("monkeysphere_validate: validated certificate for $fqdn");
    return 1;
}

=head2 ssl_opts

=cut
method ssl_opts {
    my %ssl_param = (
        ciphers     => "SSL_cipher_list",
        ssl_version => "SSL_version",
    );
    map { $ssl_param{$_} => $self->$_ } (keys %ssl_param);
}

=head2 send_mail

=cut
method send_mail (EmailAddress $to, Str $from, Str $msg) {

    $self->debug("Sending mail to: " . $to->address . ", from: $from");

    my ($host) = $to->host;
    my $head = 'To: '. $to->address ."\nFrom: ". $from ."\n";

    my @mxhosts = $self->mxhosts($host)
        or throw_no_mx
              code  => 421,
              error => "No MX server can be reached for $host";

    my $smtp;
    my $mx;
    foreach(@mxhosts) {
        $smtp = Net::SMTP->new(
            $_,
            Hello => $self->ehlo,
            Debug => $self->verbose eq 'debug' ? 1 : undef,
        );
        if ($smtp) {
            $mx = $_;
            $self->debug("Connected to MX $mx");
            last;
        }
    }

    $smtp or throw_no_smtp
        code  => 421,
        error => "No SMTP connection can be setup to $mx";

    $smtp->starttls(SSL_verify_mode => 0, $self->ssl_opts);
    $smtp->can('peer_certificate')
        or throw_no_starttls
            code  => 421,
            error => "It was not possible to setup a STARTTLS connection to $mx";

    $self->debug("Established STARTTLS connection to $mx, checking certificate");

    my $ssl_cert = $smtp->peer_certificate();
    my $valid = $self->monkeysphere_validate($host, $ssl_cert);

    if ($valid) {
        # go on with the mail delivery
        $self->debug("Successfully verified certificate for $host, going on with the delivery");
        # FIXME: factorize (e.g. with a Net::SMTP subclass that makes commands fatal)
        $smtp->hello($self->ehlo)
            or throw_smtp_error
                code  => $smtp->code(),
                error => "SMTP error: failed to send EHLO command: " . $smtp->message();
        $smtp->mail($from)
            or throw_smtp_error
                code  => $smtp->code(),
                error => "SMTP error: failed to send the MAIL command: " . $smtp->message();
        $smtp->recipient($to->address)
            or throw_smtp_error
                code  => $smtp->code(),
                error => "SMTP error: failed to set the recipient: " . $smtp->message();
        $smtp->data()
            or throw_smtp_error
                code  => $smtp->code(),
                error => "SMTP error: failed to initiate the sending of data: " . $smtp->message();
        $smtp->datasend($head)
            or throw_smtp_error
                code  => $smtp->code(),
                error => "SMTP error: failed to send the head: " . $smtp->message();
        $smtp->datasend($msg)
            or throw_smtp_error
                code  => $smtp->code(),
                error => "SMTP error: failed to send the message: " . $smtp->message();
        $smtp->dataend()
            or throw_smtp_error
                code  => $smtp->code(),
                error => "SMTP error: failed to end data transmission: " . $smtp->message();
        $smtp->quit()
            or throw_smtp_error
                code  => $smtp->code(),
                error => "SMTP error: failed to send the QUIT command: " . $smtp->message();
    }
    else {
        # tell the sender the email cannot be delivered
        $self->error("Could not validate certificate for $host");
        throw_invalid_certificate
            code  => 421,
            error => "Could not validate certificate for $host";
    }

    return;
}

=head2 reply_delivered

=cut
method reply_delivered (MonkeysphereSMTPClient $client) {
    $self->info("Delivered mail to " . $client->{TO});
    $client->okay("Message delivered.");
}

=head2 reply_error

=cut
method reply_error (MonkeysphereSMTPClient $client,
                    ExceptionClass $error) {
    $self->error("$error");
    if ($error->can('code')) {
        $client->fail($error->code, "$error");
    }
    else {
        $client->fail(554, "$error");
    }
}

=head1 METHOD MODIFIERS

=head2 after is_daemon

When the is_daemon attribute changes, accordingly set the syslog one.
FIXME

=cut
after 'is_daemon' => sub {
    my $self   = shift;
    my $newval = shift;

    return if $self->has_syslog;
    if (defined $newval) {
        if ($self->is_daemon && ! $self->foreground) {
            $self->syslog(1);
        }
        else {
            $self->syslog(0);
        }
    }
};

=head2 after start

Run the daemon infinite loop.

=cut
after 'start' => sub {
    my $self = shift;
    return unless $self->is_daemon;

    my $msva_host      = $self->msva_host;
    my $msva_port      = $self->msva_port;

    $self->info("Using MSVA at http://$msva_host:$msva_port");
    $self->info("Using SSL version " . $self->ssl_version);
    $self->info("Using SSL ciphers " . $self->ciphers);

    $self->debug("Querying MSVA availability");
    $self->msva_is_available()
        or $self->fatal(2, "MSVA tells us it is not available");
    $self->debug("MSVA tells us it is available");
    $self->debug("Querying MSVA protocol version");
    my $msva_protoversion = $self->msva_protoversion();
    $self->debug("MSVA is using protocol version $msva_protoversion");
    $msva_protoversion == 1
        or $self->fatal(4, "MSVA protocol version mismatch: we know v1 but MSVA is using $msva_protoversion");

    while(my $conn = $self->server->accept()) {
        # Handle the client's connection and spawn off a new parser.
        # FIXME: use a fork() or a new thread
        my $client = Monkeysphere::SMTP::Client->new(
            $conn,
            debug => $self->verbose eq 'debug' ? 1 : undef,
        ) or $self->fatal(8, "Unable to handle client connection: $!\n");

        $client->greet();

        while ($client->get_message) {

            if (length($client->{MSG}) > $self->max_message_size) {
                $client->too_long;
            }
            else {
                # FIXME: croak if passed more than one destination address
                my @to_addresses = Email::Address->parse($client->{TO}->[0]);
                my $to = $to_addresses[0];

                eval { $self->send_mail($to, $client->{FROM}, $client->{MSG}) };
                if (catch my $error) {
                    $self->reply_error($client, $error);
                }
                else {
                    $self->reply_delivered($client);
                }
            }
        }
    }
};


=head1 AUTHOR

Ben Voui, C<< <intrigeri at boum.org> >>

=head1 BUGS

Please report any bugs or feature requests to C<intrigeri at boum.org>.

=head1 SUPPORT

You can find documentation for this module with the perldoc command.

    perldoc Monkeysphere::SMTP::Relay

You can also look for information at:

=over 4

=item * Git

L<git://n-t-h.org/Monkeysphere-SMTP-Relay>

=item * Gitweb

L<https://git.n-t-h.org/?p=Monkeysphere-SMTP-Relay>

=item * Monkeysphere homepage

L<http://web.monkeysphere.info/>

=back


=head1 ACKNOWLEDGEMENTS


=head1 COPYRIGHT

Copyright 2010-2011 Ben Voui <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

__PACKAGE__->meta->make_immutable;
1; # end of Monkeysphere::SMTP::Relay
