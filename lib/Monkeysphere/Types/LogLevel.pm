package Monkeysphere::Types::LogLevel;

=head1 NAME

Monkeysphere::Types::LogLevel - LogLevel type for Moose

=cut

use 5.10.1;

use MooseX::Types::Moose qw{Str};
use Moose::Util::TypeConstraints;
use Sys::Syslog qw{:macros};


=head1 CLASS DATA

=cut

my %verbosityToInt = (
    nothing  => 0,
    emerg    => 1,
    alert    => 2,
    fatal    => 3,
    crit     => 3,
    critical => 3,
    error    => 4,
    err      => 4,
    warning  => 5,
    warn     => 5,
    notice   => 6,
    info     => 7,
    debug    => 8,
);

my @intToVerbosity = qw{
    nothing emerg alert fatal error warning notice info debug
};

my %verbosityToLogLevel = (
    nothing  => undef,
    emerg    => LOG_EMERG,
    alert    => LOG_ALERT,
    fatal    => LOG_CRIT,
    crit     => LOG_CRIT,
    critical => LOG_CRIT,
    error    => LOG_ERR,
    err      => LOG_ERR,
    warning  => LOG_WARNING,
    warn     => LOG_WARNING,
    notice   => LOG_NOTICE,
    info     => LOG_INFO,
    debug    => LOG_DEBUG,
);


=head1 Class functions

=cut

=head2 verbosities

=cut
sub verbosities {
    @intToVerbosity;
}

=head2 intToLogLevel

Convert log level from integer (0..8) to syslog log level (undef..LOG_DEBUG),
or return undef.

=cut
sub intToLogLevel {
    $verbosityToLogLevel{$intToVerbosity[shift()]};
}

=head2 verbosityToInt

Convert log level from text (nothing..debug) to integer (0..8),
or return undef.

=cut
sub verbosityToInt {
    my $str = shift;

    if ( exists $verbosityToInt{$str} && defined $verbosityToInt{$str} ) {
        return $verbosityToInt{$str};
    }

    return;
}


=head1 Types

=cut

subtype 'LogLevel',
    as 'Str',
    where {
        exists $verbosityToLogLevel{$_} && defined $verbosityToLogLevel{$_}
    },
    message { "'$_' is not a valid log level." };

coerce 'LogLevel'
    => from 'Int'
    => via {
        if ( exists $intToVerbosity[$_] && defined $intToVerbosity[$_] ) {
            return $intToVerbosity[$_];
        }
        return;
    };


=head1 COPYRIGHT

Copyright 2010-2011 Ben Voui <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

no Moose::Util::TypeConstraints;
1;
