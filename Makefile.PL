use inc::Module::Install;

name     'Monkeysphere-Postfix-TlsPolicyMap';
all_from 'lib/Monkeysphere/Postfix/TlsPolicyMap.pm';
author   q{intrigeri <intrigeri@boum.org>};
license  'GPL-3+';

build_requires(
);

requires(
    'Convert::PEM'              => '0.07',
    'JSON::XS'                  => '1.01',
    'LWP::UserAgent'            => '5.813',
    'Net::DNS::Resolver'        => '0.63',
    'Net::Server::Fork'         => '0.97',
    'Net::SSLGlue'              => '0.2',
    'Net::SSLeay'               => '1.35',
    'signatures'                => '0.05',
    'version'                   => '0.77',
);

test_requires (
    'Module::Pluggable::Object'	=> '0',
    'Test::More'                => '0',
    'Test::Perl::Critic'        => '1.01',
);

resources(
    'license' => 'http://www.gnu.org/licenses/gpl.html',
);

install_script glob('bin/*');

auto_install;

WriteAll;

