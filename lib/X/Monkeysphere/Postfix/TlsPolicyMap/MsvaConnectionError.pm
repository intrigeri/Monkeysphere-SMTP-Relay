=head1 X::Monkeysphere::Postfix::TlsPolicyMap::MsvaConnectionError

X::Monkeysphere::Postfix::TlsPolicyMap::MsvaConnectionError - MsvaConnectionError exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::TlsPolicyMap::MsvaConnectionError' => {
        description => 'Error connecting to MSVA',
        alias       => 'throw_msva_connection_error',
    }
);

1;
