=head1 X::Monkeysphere::SMTP::MsvaConnectionError

X::Monkeysphere::SMTP::MsvaConnectionError - MsvaConnectionError exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::SMTP::MsvaConnectionError' => {
        description => 'Error connecting to MSVA',
        fields      => [ 'code' ],
        alias       => 'throw_msva_connection_error',
    }
);

1;
