=head1 NAME

Monkeysphere::SMTP::Chrome - chrome class for applications based on Monkeysphere::SMTP

=cut

=head1 SYNOPSIS

Have a look to Monkeysphere::SMTP::Relay for a full-blown real life usage examples.

=cut

use MooseX::Declare;
# use MooseX::StrictConstructor;

class Monkeysphere::SMTP::Chrome {

    # force the role application in correct order
    with 'Monkeysphere::SMTP::HasVerbose';
    with 'Monkeysphere::SMTP::HasLogger';

}

=head1 COPYRIGHT

Copyright 2010 intrigeri <intrigeri@boum.org>

Licensed under the GNU GPL version 3 or any later version.

=cut

# no Moose;
1; # End of Monkeysphere::SMTP::Chrome
