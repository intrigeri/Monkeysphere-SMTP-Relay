=head1 X::Monkeysphere::Postfix::TlsPolicyMap::InvalidCertificate

X::Monkeysphere::Postfix::TlsPolicyMap::InvalidCertificate - InvalidCertificate exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::TlsPolicyMap::InvalidCertificate' => {
        description => 'The certificate could not be validated using Monkeysphere',
        alias       => 'throw_invalid_certificate',
    }
);

1;
