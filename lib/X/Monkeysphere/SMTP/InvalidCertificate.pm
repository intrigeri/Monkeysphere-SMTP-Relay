=head1 X::Monkeysphere::SMTP::InvalidCertificate

X::Monkeysphere::SMTP::InvalidCertificate - InvalidCertificate exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::SMTP::InvalidCertificate' => {
        description => 'The certificate could not be validated using Monkeysphere',
        fields      => [ 'code' ],
        alias       => 'throw_invalid_certificate',
    }
);

1;
