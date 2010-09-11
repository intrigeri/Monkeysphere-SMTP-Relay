=head1 X::Monkeysphere::Postfix::SMTP::NoMX

X::Monkeysphere::Postfix::SMTP::NoMX - NoMX exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::SMTP::NoMX' => {
        description => 'No MX server can be found for the destination domain',
        fields      => [ 'code' ],
        alias       => 'throw_no_mx',
    }
);

1;
