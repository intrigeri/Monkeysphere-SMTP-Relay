=head1 X::Monkeysphere::Postfix::SMTP::SMTPError

X::Monkeysphere::Postfix::SMTP::SMTPError - SMTPError exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::Postfix::SMTP::SMTPError' => {
        description => 'SMTP error',
        fields      => [ 'code' ],
        alias       => 'throw_smtp_error',
    }
);

1;
