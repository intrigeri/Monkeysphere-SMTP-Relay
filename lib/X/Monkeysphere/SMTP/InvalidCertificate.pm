=head1 X::Monkeysphere::Postfix::SMTP::InvalidCertificate

X::Monkeysphere::Postfix::SMTP::InvalidCertificate - InvalidCertificate exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::SMTP::InvalidCertificate' => {
        description => 'The certificate could not be validated using Monkeysphere',
        fields      => [ 'code' ],
        alias       => 'throw_invalid_certificate',
    }
);

1;
