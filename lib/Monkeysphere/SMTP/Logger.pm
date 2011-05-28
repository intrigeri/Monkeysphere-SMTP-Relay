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

with 'Monkeysphere::SMTP::HasToggleableSyslog';
with 'Monkeysphere::SMTP::HasVerbose';

use 5.10.1;
use Sys::Syslog qw{:standard :macros};

=head1 ATTRIBUTES

=cut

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

=head2 displayMessage

=cut
method displayMessage (Int :$level = 4, Str :$msg = "Empty message") {
    my $log_level_num = Monkeysphere::Types::LogLevel::verbosityToInt($self->verbose);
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
    my $level_str = Monkeysphere::Types::LogLevel::intToLogLevel($level_num);

    if ( defined $level_str ) {
        Sys::Syslog::syslog($level_str, $msg);
    }

    return;
}

=head2 logging methods

=cut

for my $level (Monkeysphere::Types::LogLevel::verbosities()) {
    given (Monkeysphere::Types::LogLevel::verbosityToInt($level)) {
        when (0) { 1; }
        # crit..emerg
        when ($_ > 0 && $_ <= 3) {
            method "$level" (Int $code, Str $msg = "Empty message") {
                $self->displayMessage(level => 1, msg => $msg);
                $self->displayMessage(level => 1, msg => 'Exiting.');
                exit($code);
            }
        }
        # debug..error
        when ($_ > 3) {
            method "$level" (Str $msg = "Empty message") {
                $self->displayMessage(
                    level => $_,
                    msg => $msg);
            }
        }
        default {
            die "This should not happen.";
        }
    }
}

=head1 COPYRIGHT

Copyright 2010-2011 Ben Voui <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

} # end of the class

no MooseX::Declare;
1; # End of Monkeysphere::SMTP::Logger
