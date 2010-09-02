=head1 X::Monkeysphere::Postfix::TlsPolicyMap::Config

X::Monkeysphere::Postfix::TlsPolicyMap::Config - Config exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::TlsPolicyMap::Config' => {
        description => 'Invalid configuration',
        alias       => 'throw_config',
    }
);

1;
