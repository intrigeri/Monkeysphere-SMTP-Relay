use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::SMTP::NoSMTP' => {
        description => 'It was not possible to setup a SMTP connection to the destination server',
        fields      => [ 'code' ],
        alias       => 'throw_no_smtp',
    }
);

1;
