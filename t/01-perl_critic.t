use Test::Most;

plan skip_all => "Author tests not required for installation"
    unless $ENV{AUTOMATED_TESTING} or $ENV{RELEASE_TESTING};

my @MODULES = ( 'Test::Perl::Critic 1.02' );
foreach my $MODULE ( @MODULES ) {
    eval "use $MODULE";
    if ( $@ ) {
        $ENV{RELEASE_TESTING}
            ? die( "Failed to load required release-testing module $MODULE" )
            : plan( skip_all => "$MODULE not available for testing" );
    }
}

use Path::Class;
my $rcfile = file( 't', 'perlcriticrc' );
Test::Perl::Critic->import( -profile => "$rcfile" );
all_critic_ok();
