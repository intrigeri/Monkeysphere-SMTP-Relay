use Test::Most;
plan skip_all => "Author tests not required for installation"
    unless $ENV{AUTOMATED_TESTING} or $ENV{RELEASE_TESTING};

# Test::Pod::Coverage doesn't require a minimum Pod::Coverage version,
# but older versions don't recognize some common documentation styles
my @MODULES = (
    'Pod::Coverage 0.18',
    'Test::Pod::Coverage 1.08',
 );
foreach my $MODULE ( @MODULES ) {
    eval "use $MODULE";
    if ( $@ ) {
        $ENV{RELEASE_TESTING}
            ? die( "Failed to load required release-testing module $MODULE" )
            : plan( skip_all => "$MODULE not available for testing" );
    }
}

pod_coverage_ok(all_modules('lib/Monkeysphere'));
