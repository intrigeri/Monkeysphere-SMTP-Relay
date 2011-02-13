=head1 NAME

Monkeysphere::SMTP::HasLogger - role providing a logger attribute for Monkeysphere::SMTP

=cut

=head1 SYNOPSIS

Have a look to Monkeysphere::SMTP::Relay for a full-blown real life
usage example.

=cut

use MooseX::Declare;

role Monkeysphere::SMTP::HasLogger with MooseX::Getopt::Dashes {

requires 'syslog';
requires 'verbose';
use Monkeysphere::SMTP::Logger;

=head1 ATTRIBUTES

=cut

has 'logger' => (
    is       => 'rw',
    isa      => 'Monkeysphere::SMTP::Logger',
    traits => [ 'NoGetopt' ],
    required => 1,
    handles  => [ qw( facility fatal error warn info debug ) ],
    default  => sub { Monkeysphere::SMTP::Logger->new() },
);


=head1 CONSTRUCTORS

=cut

=head2 BUILD

The post-construction method.

=cut
method BUILD {
    $self->logger->syslog($self->syslog);
    $self->logger->verbose($self->verbose);
}


=head1 METHOD MODIFIERS

=cut

=head2 after verbose

Propagate the verbose attribute to the logger object.

=cut
after verbose ($newval?) {
    if (defined $newval) {
        $self->logger->verbose($self->verbose);
    }
}

=head2 after syslog

Propagate the syslog attribute to the logger object.

=cut
after syslog ($newval?) {
    if (defined $newval) {
        $self->logger->syslog($self->syslog);
    }
}

}

no MooseX::Declare;
1; # End of Monkeysphere::SMTP::HasLogger
