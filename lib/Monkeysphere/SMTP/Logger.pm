=head1 NAME

Monkeysphere::SMTP::Logger - logging role for applications based on
Monkeysphere::SMTP

=cut

=head1 SYNOPSIS

Have a look to Monkeysphere::SMTP::Relay for a full-blown real life usage examples.

=cut

use MooseX::Declare;
use MooseX::StrictConstructor;

class Monkeysphere::SMTP::Logger {

with 'Monkeysphere::SMTP::HasVerbose';

use 5.10.1;
use Sys::Syslog qw{:standard :macros};


=head1 CLASS DATA

=cut

my %verbosityToInt = (
    nothing => 0,
    fatal   => 1, error   => 2, warn => 3,
    info    => 4, debug   => 5
);

my @intToLogLevel = ( undef, LOG_CRIT, LOG_ERR, LOG_WARNING, LOG_INFO, LOG_DEBUG );

=head1 ATTRIBUTES

=cut

has 'syslog' => (
    is       => 'rw',
    isa      => 'Bool',
    required => 1,
    default  => 0,
);

has 'facility' => (
    is       => 'rw',
    isa      => 'Str',
    required => 0,
    default  => LOG_DAEMON,
);


=head1 CONSTRUCTORS AND DESTRUCTORS

=head2 BUILD

=cut
method BUILD {
    Sys::Syslog::openlog('ms-smtp-relay', 'ndelay,pid', $self->facility);
}

=head2 DEMOLISH

=cut
method DEMOLISH {
    Sys::Syslog::closelog();
}


=head1 METHODS

=cut

=head2 verbosityToInt

Convert log level from text (nothing - trace) to integer (0-6),
or return undef.

=cut
method verbosityToInt (Str $str) {
    if ( exists $verbosityToInt{$str} && defined $verbosityToInt{$str} ) {
        return $verbosityToInt{$str};
    }

    return;
}

=head2 intToLogLevel

Convert log level from integer (0-6) to text (nothing - trace),
or return undef.

=cut
method intToLogLevel (Int $num) {
    if ( exists $intToLogLevel[$num] && defined $intToLogLevel[$num] ) {
        return $intToLogLevel[$num];
    }

    return;
}

=head2 displayMessage

=cut
method displayMessage (Int :$level = 4, Str :$msg = "Empty message") {
    my $log_level_num = $self->verbosityToInt($self->verbose);
    if ( defined $log_level_num && $log_level_num >= $level ) {
        if ( $self->syslog ) {
            $self->logMessage($level, $msg);
        }
        else {
            say($msg);
        }
    }

    return;
}

=head2 logMessage

Log a message to syslog.

=cut
method logMessage (Int $level_num, Str $msg) {
    my $level_str = $self->intToLogLevel($level_num);

    if ( defined $level_str ) {
        Sys::Syslog::syslog($level_str, $msg);
    }

    return;
}

=head2 fatal

Display message if verbose >= 1, then exit.
The first argument is the exit code.

=cut
method fatal (Int $code, Str $msg = "Empty message") {
    $self->displayMessage(level => 1, msg => $msg);
    $self->displayMessage(level => 1, msg => 'Exiting.');
    exit($code);
}

=head2 error

Display message if verbose >= 2.

=cut
method error (Str $msg = "Empty message") { $self->displayMessage(level => 2, msg => $msg); }

=head2 warn

Display message if verbose >= 3.

=cut
method warn  (Str $msg = "Empty message") { $self->displayMessage(level => 3, msg => $msg); }

=head2 info

Display message if verbose >= 4.

=cut
method info  (Str $msg = "Empty message") { $self->displayMessage(level => 4, msg => $msg); }

=head2 debug

Display message if verbose >= 5.

=cut
method debug (Str $msg = "Empty message") { $self->displayMessage(level => 5, msg => $msg); }


=head1 COPYRIGHT

Copyright 2010-2011 intrigeri <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

} # end of the class

no MooseX::Declare;
1; # End of Monkeysphere::SMTP::Logger
