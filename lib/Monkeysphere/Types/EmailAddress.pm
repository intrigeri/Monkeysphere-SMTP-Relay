package Monkeysphere::Types::EmailAddress;

=head1 NAME

Monkeysphere::Types::EmailAddress - EmailAddress type for Moose

=cut

use MooseX::Types -declare => [ 'EmailAddress' ];
class_type 'EmailAddress', { class => 'Email::Address'};


=head1 COPYRIGHT

Copyright 2010-2011 Ben Voui <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

1;
