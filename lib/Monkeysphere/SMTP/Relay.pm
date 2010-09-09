use MooseX::Declare;
use MooseX::StrictConstructor;

class Monkeysphere::SMTP::Relay {

    with 'MooseX::Daemonize';
    with 'Monkeysphere::SMTP::HasChrome';
    with 'Monkeysphere::SMTP::HasVerbose';
    with 'MooseX::Getopt::Dashes';

    use 5.10.0;

    use Carp;
    use Data::Dumper::Concise;
    use Net::SMTP::Server;
    use Net::SMTP::Server::Client;

    has server => (
        traits => [ 'NoGetopt' ],
        is => 'ro',
        isa => 'Net::SMTP::Server',
        required => 1,
        lazy_build => 1
    );

    has listen_addr => (
        isa => 'Str',
        is => 'ro',
        required => 1,
        default => 'localhost',
    );

    has listen_port => (
        isa => 'Int',
        is => 'ro',
        required => 1,
        default => 10066,
    );

    has msva_host => (
        isa => 'Str',
        is => 'ro',
        required => 1,
        default => 'localhost',
    );

    has msva_port => (
        isa => 'Int',
        is => 'ro',
        required => 1,
    );

=head1 CONSTRUCTORS

=head2 BUILD

Propagate the verbose attribute to the chrome object

=cut

method BUILD {
    $self->chrome->verbose($self->verbose);
}

=head1 METHODS

=cut

=head2 Moose builders

=cut

method _build_server {
    my $server = Net::SMTP::Server->new($self->listen_addr, $self->listen_port)
        or croak("Unable to build Net::SMTP::Server object: $!\n");
    return $server;
}

=head2 send_mail

=cut
method send_mail {
    shift;
    my ($to, $from, $msg) = @_;

    say "to: " . Dumper($to) . "; from: $from";

    return;
}

=head1 METHOD MODIFIERS

=head2 after is_daemon

When the is_daemon attribute changes, accordingly set the syslog one.

=cut
after is_daemon ($newval?) {
    if (defined $newval) {
        if ($self->is_daemon && ! $self->foreground) {
            $self->syslog(1);
        }
        else {
            $self->syslog(0);
        }
    }
}

=head2 after start

Run the daemon infinite loop.

=cut
after start {
    return unless $self->is_daemon;

    my $msva_host      = $self->{msva_host};
    my $msva_port      = $self->{msva_port};

    $self->info("MSVA: http://$msva_host:$msva_port");

    while(my $conn = $self->server->accept()) {
        # Handle the client's connection and spawn off a new parser.
        # FIXME: use a fork() or a new thread
        my $client = Net::SMTP::Server::Client->new($conn)
            or croak("Unable to handle client connection: $!\n");

        # Process the client. This command will block until
        # the connecting client completes the SMTP transaction.
        $client->process or next;

        # FIXME: handle errors
        $self->send_mail($client->{TO}, $client->{FROM}, $client->{MSG});
    }
}

} # end of the class

no MooseX::Declare;
1; # end of Monkeysphere::SMTP::Relay
