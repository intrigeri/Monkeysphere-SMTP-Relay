=head1 X::Monkeysphere::Postfix::TlsPolicyMap::NoSTARTTLS

X::Monkeysphere::Postfix::TlsPolicyMap::NoSTARTTLS - NoSTARTTLS exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::TlsPolicyMap::NoSTARTTLS' => {
        description => 'It was not possible to setup a STARTTLS connection to the destination server',
        alias       => 'throw_no_starttls',
    }
);

1;
