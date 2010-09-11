=head1 X::Monkeysphere::Postfix::SMTP::NoSMTP

X::Monkeysphere::Postfix::SMTP::NoSMTP - NoSMTP exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::SMTP::NoSMTP' => {
        description => 'It was not possible to setup a SMTP connection to the destination server',
        fields      => [ 'code' ],
        alias       => 'throw_no_smtp',
    }
);

1;
