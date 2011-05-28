package Monkeysphere::Types::MonkeysphereSMTPClient;

=head1 NAME

Monkeysphere::Types::MonkeysphereSMTPClient - MonkeysphereSMTPClient type for Moose

=cut

use MooseX::Types -declare => [ 'MonkeysphereSMTPClient' ];
class_type 'MonkeysphereSMTPClient', { class => 'Monkeysphere::SMTP::Client' };


=head1 COPYRIGHT

Copyright 2010-2011 Ben Voui <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

1;
