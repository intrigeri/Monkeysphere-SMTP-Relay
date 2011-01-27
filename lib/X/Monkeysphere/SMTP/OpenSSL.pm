use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::SMTP::OpenSSL' => {
        description => 'OpenSSL error',
        alias       => 'throw_openssl',
    },

    'X::Monkeysphere::SMTP::OpenSSL::ExitStatus' => {
        description => 'OpenSSL exited with an error status',
        fields      => [ 'code', 'exit_status' ],
        alias       => 'throw_openssl_exit_status',
    },
);

1;
