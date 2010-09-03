package Monkeysphere::Postfix::TlsPolicyMap;

use warnings;
use strict;

use version; our $VERSION = qv('0.01');

use 5.10.0;

use base qw(Net::Server::Fork);

use Carp;
use Crypt::OpenSSL::X509;
use English;
use Exception::Class::TryCatch;
use File::Slurp qw/slurp/;
use IPC::Open2;
use JSON::XS;
use LWP::UserAgent;
use Net::DNS::Resolver;
use Net::SSLGlue::SMTP;
use Net::SSLeay;
use signatures;

use X::Monkeysphere::Postfix::TlsPolicyMap::Config;
use X::Monkeysphere::Postfix::TlsPolicyMap::InvalidCertificate;
use X::Monkeysphere::Postfix::TlsPolicyMap::MsvaConnectionError;
use X::Monkeysphere::Postfix::TlsPolicyMap::NoSTARTTLS;
use X::Monkeysphere::Postfix::TlsPolicyMap::OpenSSL;
use X::Monkeysphere::Postfix::TlsPolicyMap::UnknownDigest;


=head1 NAME

Monkeysphere::Postfix::TlsPolicyMap - tcp_tables daemon that adds Monkeysphere support to Postfix

=cut



=head1 SYNOPSIS

    use Monkeysphere::Postfix::TlsPolicyMap;

    my $server = Monkeysphere::Postfix::TlsPolicyMap->new();
    $server->run();

=head1 CLASS DATA

=cut
my $ua = LWP::UserAgent->new;
my $resolver = Net::DNS::Resolver->new;

=head1 SUBROUTINES

=head2 mx

=cut
sub mx ($host) {
    my $server;
    my $pref = -1;

    foreach my $rr ($resolver->mx($host)) {
        if ($rr->preference < $pref || $pref == -1) {
            $pref   = $rr->preference;
            $server = $rr->exchange;
        }
    }

    return $server;
}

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
    my $openssl_exit_status = $? >> 8;
    $openssl_exit_status == 0
        or throw_openssl_exit_status
              error       => "OpenSSL exited with an error status",
              exit_status => $openssl_exit_status;

    return $der;
}

=head2 get_ssl_cert

=cut
sub get_ssl_cert ($fqdn) {
    my $smtp = Net::SMTP->new($fqdn) or return;
    $smtp->starttls(SSL_verify_mode => 0);
    $smtp->can('peer_certificate') or throw_no_starttls
        "It was not possible to setup a STARTTLS connection to $fqdn";
    $smtp->peer_certificate();
}

=head2 to_nums

=cut
sub to_nums ($str) {
    defined $str or return '';
    my @nums = map { ord($_) } split(//, $str);
    return \@nums;
}

=head2 cert_fingerprint

=cut
sub cert_fingerprint ($ssl_cert, $digest) {
    $digest =~ m/^(?:sha1|md5)$/
        or throw_unknown_digest "Unknown digest $digest";

    my $x509 = Crypt::OpenSSL::X509->new_from_string(
        Net::SSLeay::PEM_get_string_X509($ssl_cert),
        Crypt::OpenSSL::X509::FORMAT_PEM,
    );
    given ($digest) {
        when ('md5') { return $x509->fingerprint_md5() }
        when ('sha1') { return $x509->fingerprint_sha1() }
    }

    return;
}

=head2 reply_found

=cut
sub reply_found ($msg) {
    say "200 $msg";
}

=head2 reply_not_found

=cut
sub reply_not_found ($msg) {
    say "500 $msg";
}

=head2 reply_error

=cut
sub reply_error ($msg) {
    say "400 $msg";
}

=head2 msva_environment

Return the (host, port) pair extracted from
MONKEYSPHERE_VALIDATION_AGENT_SOCKET or undef.

=cut
sub msva_environment () {
    if (defined $ENV{MONKEYSPHERE_VALIDATION_AGENT_SOCKET}) {
        return ( $ENV{MONKEYSPHERE_VALIDATION_AGENT_SOCKET} =~
                     m|http://([^\n]+):([0-9]+)|xms );
    }
    return;
}

=head2 postfix_digest

Return the value of the smtp_tls_fingerprint_digest Postfix configuration
setting.

=cut
sub postfix_digest () {
    my $digest = `postconf -h smtp_tls_fingerprint_digest`;
    chomp $digest;
    return $digest;
}

=head1 METHODS

=head2 lookup

=cut
sub lookup ($self, $host) {
    my $fqdn = mx $host;
    $fqdn ||= $host;

    my $ssl_cert = get_ssl_cert $fqdn;
    my $valid = $self->monkeysphere_validate($fqdn, $ssl_cert);

    if ($valid) {
        my $fingerprint = cert_fingerprint(
            $ssl_cert,
            $self->{server}->{postfix_digest}
        );
        $self->log(4, "lookup: found valid fingerprint for $host: $fingerprint");
        return $fingerprint;
    }
    else {
        $self->log(4, "lookup: could not validate certificate for $host");
        throw_invalid_certificate "lookup: could not validate certificate for $host";
    }
}


=head2 monkeysphere_validate

=cut
sub monkeysphere_validate ($self, $fqdn, $ssl_cert) {
    defined $fqdn     or return;
    defined $ssl_cert or return;

    my $pem = Net::SSLeay::PEM_get_string_X509($ssl_cert);
    my $der = pem_to_der($pem);

    $self->log(4, "monkeysphere_validate: PEM = \n$pem");

    my $postdata = encode_json {
        context => 'smtp',
        peer    => $fqdn,
        pkc     => { data => to_nums $der },
    };

    my $msva_host = $self->{server}->{msva_host};
    my $msva_port = $self->{server}->{msva_port};

    my $response = $ua->post(
        "http://$msva_host:$msva_port/reviewcert",
        Content_Type => 'application/json',
        Content      => $postdata,
    );

    # FIXME: add the response code to the thrown exception
    $response->is_success
        or throw_msva_connection_error "Error connecting to MSVA";

    my %result = %{decode_json($response->decoded_content)};

    unless ($result{valid}) {
        $self->log(2, "MSVA replied: " . $result{message});
        return;
    }

    $self->log(4, "monkeysphere_validate: validated certificate for $fqdn");
    return 1;
}

=head2 options

Add custom options to Net::Server ones.

=cut
sub options {
    my $self     = shift;
    my $prop     = $self->{server};
    my $template = shift;

    # setup options in the parent classes
    $self->SUPER::options($template);

    # add custom options
    $prop->{msva_host} ||= undef;
    $template->{msva_host} = \ $prop->{msva_host};

    $prop->{msva_port} ||= undef;
    $template->{msva_port} = \ $prop->{msva_port};

    $prop->{postfix_digest} ||= undef;
    $template->{postfix_digest} = \ $prop->{postfix_digest};
}

=head2 default_values

Define default options values.

=cut
sub default_values {

    my ($msva_host, $msva_port, $postfix_digest);

    ($msva_host, $msva_port) = msva_environment();
    $msva_host ||= 'localhost';

    $postfix_digest = postfix_digest();

    return {
        conf_file      => '/etc/monkeysphere/postfix-tlspolicymap.conf',
        postfix_digest => $postfix_digest,
        host           => 'localhost',
        msva_host      => $msva_host,
        msva_port      => $msva_port,
        # conf_file => '/etc/my_server.conf',
    }
}

=head2 post_configure_hook

Validate configuration.

=cut
sub post_configure_hook ($self) {
    my $prop = $self->{'server'};

    for my $setting qw/msva_host msva_port postfix_digest/ {
        # FIXME: error class
        defined $prop->{$setting}
            or throw_config error => "The $setting option must be set.";
    }
}

=head2 pre_loop_hook

Display debug information before entering the main loop.

=cut
sub pre_loop_hook ($self) {
    my $msva_host      = $self->{server}->{msva_host};
    my $msva_port      = $self->{server}->{msva_port};
    my $postfix_digest = $self->{server}->{postfix_digest};

    $self->log(2, "MSVA: http://$msva_host:$msva_port");
    $self->log(2, "Postfix fingerprint digest: $postfix_digest");
}


=head2 process_request

Main process loop.

=cut
sub process_request {
    my $self = shift;

    while (<STDIN>) {
        chomp;
        if (my ($host) = ($_ =~ /\A get \s ([^\n]+) \b/xms)) {
            $self->log(3, "asked to validate $host");
            my $fingerprint;
            eval { $fingerprint = $self->lookup($host) };
            if (catch my $err) {
                if ($err->isa('X::Monkeysphere::Postfix::TlsPolicyMap::InvalidCertificate')) {
                    reply_not_found $host;
                    $self->log(2, "replying 500 (not found) for $host");
                }
                else {
                    reply_error $err;
                    $self->log(0, $err);
                }
            }
            elsif ($fingerprint) {
                reply_found "fingerprint match=$fingerprint";
                $self->log(2, "replying 200 (found) fingerprint match=$fingerprint for $host");
            }
            else {
                reply_error $host;
                $self->log(0, "replying 500 (not found) for $host; this shall no happen, please report a bug");
            }
        }
        else {
            reply_error $_;
        }
        last if /\A quit \b/xmsi;
    }
}


=head1 AUTHOR

Ben Voui, C<< <intrigeri at boum.org> >>

=head1 BUGS

Please report any bugs or feature requests to C<intrigeri at boum.org>.

=head1 SUPPORT

You can find documentation for this module with the perldoc command.

    perldoc Monkeysphere::Postfix::TlsPolicyMap

You can also look for information at:

=over 4

=item * Git

L<git://n-t-h.org/Monkeysphere-Postfix-TlsPolicyMap>

=item * Gitweb

L<https://git.n-t-h.org/?p=Monkeysphere-Postfix-TlsPolicyMap>

=item * Monkeysphere homepage

L<http://web.monkeysphere.info/>

=back


=head1 ACKNOWLEDGEMENTS


=head1 COPYRIGHT

Copyright 2010 Ben Voui <intrigeri@boum.org>

Licensed under the GNU GPL version 3 or any later version.

=cut

1; # End of Monkeysphere::Postfix::TlsPolicyMap
