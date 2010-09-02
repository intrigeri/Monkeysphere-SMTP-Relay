=head1 X::Monkeysphere::Postfix::TlsPolicyMap::UnknownDigest

X::Monkeysphere::Postfix::TlsPolicyMap::UnknownDigest - UnknownDigest exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::TlsPolicyMap::UnknownDigest' => {
        description => 'Unknown certificate digest',
        alias       => 'throw_unknown_digest',
    }
);

1;
