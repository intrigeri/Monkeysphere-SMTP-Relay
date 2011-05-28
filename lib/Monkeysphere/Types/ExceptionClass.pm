package Monkeysphere::Types::ExceptionClass;

=head1 NAME

Monkeysphere::Types::ExceptionClass - ExceptionClass type for Moose

=cut

use MooseX::Types -declare => [ 'ExceptionClass' ];
class_type 'ExceptionClass', { class => 'Exception::Class::Base' };


=head1 COPYRIGHT

Copyright 2010-2011 Ben Voui <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

1;
