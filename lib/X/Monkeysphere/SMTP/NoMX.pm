=head1 X::Monkeysphere::SMTP::NoMX

X::Monkeysphere::SMTP::NoMX - NoMX exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::SMTP::NoMX' => {
        description => 'No MX server can be found for the destination domain',
        fields      => [ 'code' ],
        alias       => 'throw_no_mx',
    }
);

1;
