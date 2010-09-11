=head1 X::Monkeysphere::SMTP::NoSTARTTLS

X::Monkeysphere::SMTP::NoSTARTTLS - NoSTARTTLS exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::SMTP::NoSTARTTLS' => {
        description => 'It was not possible to setup a STARTTLS connection to the destination server',
        fields      => [ 'code' ],
        alias       => 'throw_no_starttls',
    }
);

1;
