use inc::Module::Install;

name     'Monkeysphere-SMTP-Relay';
all_from 'lib/Monkeysphere/SMTP/Relay.pm';
author   q{Ben Voui <intrigeri@boum.org>};
license  'perl';

build_requires(
);

requires(
    'Carp'                       => '0',
    'Config::Any'                => '0.19',
    'Data::Dumper::Concise'      => '1.100',
    'English' =>                 => '0',
    'Exception::Class'           => '1.24',
    'Exception::Class::TryCatch' => '1.12',
    'File::Slurp'                => '9999.12',
    'IPC::Open2'                 => '0',
    'JSON::XS'                   => '1.01',
    'LWP::UserAgent'             => '5.813',
    'Moose'                      => '0.54',
    'MooseX::Daemonize'          => '0.10',
    'MooseX::Declare'            => '0.32',
    'MooseX::Getopt'             => '0.18',
    'MooseX::StrictConstructor'  => '0.06',
    'MooseX::Types::Path::Class' => '0.05',
    'Net::Server::MSVA'          => '0',
    'Net::DNS::Resolver'         => '0.63',
    'Net::SMTP::Server'          => '1.1',
    'Net::SSLGlue'               => '0.2',
    'Net::SSLeay'                => '1.35',
    'Path::Class'                => '0.19',
    'URI'                        => '1.54',
    'signatures'                 => '0.05',
    'version'                    => '0.77',
);

test_requires (
    'Module::Pluggable::Object'  => '0',
    'Test::Most'                 => '0',
    'Test::Perl::Critic'         => '1.01',
);

resources(
    'license'    => 'http://dev.perl.org/licenses/',
    'repository' => 'git://n-t-h.org/Monkeysphere-SMTP-Relay',
    'homepage'   => 'https://git.n-t-h.org/?p=Monkeysphere-SMTP-Relay',
);

install_script glob('bin/*');

auto_install;

WriteAll;

