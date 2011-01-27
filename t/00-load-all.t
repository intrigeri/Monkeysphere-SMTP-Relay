use Test::Most qw{no_plan};

use Path::Class;
use Module::Pluggable::Object;
eval { require Win32; };

# progs
my @progs=file("bin", "ms-smtp-relay");
foreach my $file (@progs) {
        ok(system("perl -c $file") eq 0, $file);
}

# libs
my $finder = Module::Pluggable::Object->new(
    search_path => [ qw{Monkeysphere::SMTP X::Monkeysphere::SMTP} ],
);
foreach my $class (grep !/\.ToDo/,
                   sort do { local @INC = ('lib'); $finder->plugins }) {
  use_ok($class);
}
