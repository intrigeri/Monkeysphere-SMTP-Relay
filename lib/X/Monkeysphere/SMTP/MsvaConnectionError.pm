=head1 X::Monkeysphere::Postfix::SMTP::MsvaConnectionError

X::Monkeysphere::Postfix::SMTP::MsvaConnectionError - MsvaConnectionError exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::SMTP::MsvaConnectionError' => {
        description => 'Error connecting to MSVA',
        fields      => [ 'code' ],
        alias       => 'throw_msva_connection_error',
    }
);

1;
