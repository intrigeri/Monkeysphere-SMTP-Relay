=head1 X::Monkeysphere::Postfix::TlsPolicyMap::OpenSSL

X::Monkeysphere::Postfix::TlsPolicyMap::OpenSSL - OpenSSL exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::TlsPolicyMap::OpenSSL' => {
        description => 'OpenSSL error',
        alias       => 'throw_openssl',
    },

    'X::Monkeysphere::Postfix::TlsPolicyMap::OpenSSL::ExitStatus' => {
        description => 'OpenSSL exited with an error status',
        fields      => [ 'exit_status' ],
        alias       => 'throw_openssl_exit_status',
    },
);

1;
