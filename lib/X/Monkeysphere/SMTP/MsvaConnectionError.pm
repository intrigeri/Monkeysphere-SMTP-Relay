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
