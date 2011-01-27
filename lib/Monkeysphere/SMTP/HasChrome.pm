=head1 NAME

Monkeysphere::SMTP::HasChrome - role for anything Monkeysphere::SMTP-related that needs a chrome

=cut

=head1 SYNOPSIS

Have a look to Monkeysphere::SMTP::Relay for a full-blown real life
usage example.

=cut

use MooseX::Declare;

role Monkeysphere::SMTP::HasChrome with MooseX::Getopt::Dashes {

    use Monkeysphere::SMTP::Chrome;

    has 'chrome' => (
        is       => 'rw',
        isa      => 'Monkeysphere::SMTP::Chrome',
        traits   => [ 'NoGetopt' ],
        required => 1,
        handles  => [ qw( syslog facility fatal error warn info debug ) ],
        default  => sub { Monkeysphere::SMTP::Chrome->new() },
    );

}


=head1 COPYRIGHT

Copyright 2010-2011 intrigeri <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

no MooseX::Declare;
1; # End of Monkeysphere::SMTP::HasChrome
