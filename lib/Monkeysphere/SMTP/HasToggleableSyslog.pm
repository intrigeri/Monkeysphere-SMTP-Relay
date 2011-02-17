=head1 NAME

Monkeysphere::SMTP::HasToggleableSyslog - toggleable syslog role for Monkeysphere::SMTP

=cut

=head1 SYNOPSIS

Have a look to Monkeysphere::SMTP::Relay for a full-blown real life
usage example.

=cut

use MooseX::Declare;

role Monkeysphere::SMTP::HasToggleableSyslog with MooseX::Getopt::Dashes {

    has 'syslog' => (
        documentation => 'Log to syslog.',
        traits        => [ 'Getopt' ],
        is            => 'rw',
        isa           => 'Bool',
        required      => 1,
        lazy_build    => 1,
    );

    method _build_syslog { 0 }

}


=head1 COPYRIGHT

Copyright 2010-2011 intrigeri <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

no MooseX::Declare;
1; # End of Monkeysphere::SMTP::HasToggleableSyslog
