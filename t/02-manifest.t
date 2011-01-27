#!perl -T

use Test::Most;

plan skip_all => "Author tests not required for installation"
    unless $ENV{AUTOMATED_TESTING} or $ENV{RELEASE_TESTING};

my @MODULES = ( 'Test::CheckManifest 0.9' );
foreach my $MODULE ( @MODULES ) {
    eval "use $MODULE";
    if ( $@ ) {
        $ENV{RELEASE_TESTING}
            ? die( "Failed to load required release-testing module $MODULE" )
            : plan( skip_all => "$MODULE not available for testing" );
    }
}

ok_manifest();
