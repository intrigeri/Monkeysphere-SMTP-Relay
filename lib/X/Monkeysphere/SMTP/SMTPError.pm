=head1 X::Monkeysphere::SMTP::SMTPError

X::Monkeysphere::SMTP::SMTPError - SMTPError exception class

=cut

use warnings;
use strict;

use Exception::Class (
    'X::Monkeysphere::SMTP::SMTPError' => {
        description => 'SMTP error',
        fields      => [ 'code' ],
        alias       => 'throw_smtp_error',
    }
);

1;
