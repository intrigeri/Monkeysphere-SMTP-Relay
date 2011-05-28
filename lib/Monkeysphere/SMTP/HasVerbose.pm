=head1 NAME

Monkeysphere::SMTP::HasVerbose - verbosity role for Monkeysphere::SMTP

=cut

=head1 SYNOPSIS

Have a look to Monkeysphere::SMTP::Relay for a full-blown real life
usage example.

=cut

use MooseX::Declare;

role Monkeysphere::SMTP::HasVerbose with MooseX::Getopt::Dashes {

    use Monkeysphere::Types::LogLevel qw{LogLevel};
    use MooseX::Getopt::OptionTypeMap;
    MooseX::Getopt::OptionTypeMap->add_option_type_to_map( 'LogLevel', '=s' );

    has 'verbose' => (
        documentation => "Verbosity: "
            . join(', ', Monkeysphere::Types::LogLevel::verbosities())
            . '.',
        traits => [ 'Getopt' ],
        cmd_aliases => [qw{v}],
        is => 'rw',
        isa => 'LogLevel',
        required => 1,
        lazy_build => 1,
    );

    method _build_verbose { 'info' }
}


=head1 COPYRIGHT

Copyright 2010-2011 Ben Voui <intrigeri@boum.org>

This module is free software; you can redistribute it and/or modify it
under the same terms as Perl itself.

=cut

no MooseX::Declare;
1; # End of Monkeysphere::SMTP::HasVerbose
