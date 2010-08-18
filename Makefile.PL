use inc::Module::Install;

name     'Monkeysphere-Postfix-TlsPolicyMap';
all_from 'lib/Monkeysphere/Postfix/TlsPolicyMap.pm';
author   q{intrigeri <intrigeri@boum.org>};
license  'GPL';

build_requires 'Test::More';

resources(
    'license' => 'http://www.gnu.org/licenses/gpl.html',
);

install_script glob('bin/*');

auto_install;

WriteAll;

