use inc::Module::Install;

name     'Monkeysphere-SMTP-Relay';
all_from 'lib/Monkeysphere/SMTP/Relay.pm';
author   q{Ben Voui <intrigeri@boum.org>};
license  'GPL-3+';

build_requires(
);

requires(
    'Carp'                       => '0',
    'Crypt::OpenSSL::X509'       => '1.3',
    'Data::Dumper::Concise' => '1.100',
    'Exception::Class'           => '1.24',
    'Exception::Class::TryCatch' => '1.12',
    'File::Slurp'                => '9999.12',
    'JSON::XS'                   => '1.01',
    'LWP::UserAgent'             => '5.813',
    'Moose'                      => '0.54',
    'MooseX::Daemonize'          => '0.10',
    'MooseX::Declare'            => '0.32',
    'MooseX::Getopt'             => '0.18',
    'MooseX::StrictConstructor'  => '0.06',
    'Net::Server::MSVA'          => '0',
    'Net::DNS::Resolver'         => '0.63',
    'Net::Server::Fork'          => '0.97',
    'Net::SSLGlue'               => '0.2',
    'Net::SSLeay'                => '1.35',
    'parent'                     => '0',
    'signatures'                 => '0.05',
    'version'                    => '0.77',
);

test_requires (
    'Module::Pluggable::Object'  => '0',
    'Test::More'                 => '0',
    'Test::Perl::Critic'         => '1.01',
);

resources(
    'license'    => 'http://www.gnu.org/licenses/gpl.html',
    'repository' => 'git://n-t-h.org/Monkeysphere-Postfix-TlsPolicyMap',
    'homepage'   => 'https://git.n-t-h.org/?p=Monkeysphere-Postfix-TlsPolicyMap',
);

install_script glob('bin/*');

auto_install;

WriteAll;

