#!perl -T

use Test::More tests => 1;

BEGIN {
    use_ok( 'Monkeysphere::Postfix::TlsPolicyMap' ) || print "Bail out!
";
}

diag( "Testing Monkeysphere::Postfix::TlsPolicyMap $Monkeysphere::Postfix::TlsPolicyMap::VERSION, Perl $], $^X" );
