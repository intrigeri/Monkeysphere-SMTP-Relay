package MooseX::Types::LogLevel;

=head1 NAME

MooseX::Types::LogLevel - LogLevel type for Moose

=cut

use Moose::Util::TypeConstraints;

my @loglevels = qw( nothing fatal error warn info debug );

enum 'LogLevel' => @loglevels;

coerce 'LogLevel'
    => from 'Int'
    => via {
        if ( exists $loglevels[$_] && defined $loglevels[$_] ) {
            $loglevels[$_]
        }
    };


=head1 COPYRIGHT

Copyright 2010-2011 intrigeri <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

no Moose::Util::TypeConstraints;
1;
