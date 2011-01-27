package MooseX::Types::MonkeysphereSMTPClient;

=head1 NAME

MooseX::Types::MonkeysphereSMTPClient - MonkeysphereSMTPClient type for Moose

=cut

use Moose::Util::TypeConstraints;

class_type 'Monkeysphere::SMTP::Client';

=head1 COPYRIGHT

Copyright 2010-2011 intrigeri <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

no Moose::Util::TypeConstraints;
1;
