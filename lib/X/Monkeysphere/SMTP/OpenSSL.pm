=head1 X::Monkeysphere::Postfix::SMTP::OpenSSL

X::Monkeysphere::Postfix::SMTP::OpenSSL - OpenSSL exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::SMTP::OpenSSL' => {
        description => 'OpenSSL error',
        alias       => 'throw_openssl',
    },

    'X::Monkeysphere::Postfix::SMTP::OpenSSL::ExitStatus' => {
        description => 'OpenSSL exited with an error status',
        fields      => [ 'code', 'exit_status' ],
        alias       => 'throw_openssl_exit_status',
    },
);

1;
