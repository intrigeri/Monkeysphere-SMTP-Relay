=head1 X::Monkeysphere::Postfix::SMTP::NoSTARTTLS

X::Monkeysphere::Postfix::SMTP::NoSTARTTLS - NoSTARTTLS exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::SMTP::NoSTARTTLS' => {
        description => 'It was not possible to setup a STARTTLS connection to the destination server',
        fields      => [ 'code' ],
        alias       => 'throw_no_starttls',
    }
);

1;
