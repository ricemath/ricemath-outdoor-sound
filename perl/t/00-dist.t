package Math::RiceMath::OutdoorSound::Test::Dist;

use 5.020;
use strict;
use warnings;

use Carp qw(croak);
use English qw( -no_match_vars );
use File::Find qw(find);
use FindBin qw($Bin);
use Test2::V0;

sub read_text {
    my ($path) = @_;
    open my $handle, '<', $path or croak "Cannot open $path: $OS_ERROR";
    local $INPUT_RECORD_SEPARATOR = undef;
    my $text = <$handle>;
    close $handle or croak "Cannot close $path: $OS_ERROR";
    return $text;
}

# Given the dist, when loaded, then its module is available.
ok lives { require Math::RiceMath::OutdoorSound; }, 'module loads';

my $root = "$Bin/..";
my @manifest = split /\n/xms, read_text("$root/MANIFEST");
my @files;
find(
    {
        no_chdir => 1,
        wanted   => sub {
            return if !-f $File::Find::name;
            my $name = $File::Find::name;
            $name =~ s{\A\Q$root/\E}{}xms;
            push @files, $name;
            return;
        },
    },
    $root
);

# Given the dist, when inventoried, then MANIFEST lists exactly its files.
is [ sort @manifest ], [ sort @files ], 'MANIFEST lists every dist file exactly once';
for my $name (@manifest) {
    ok -f "$root/$name", "MANIFEST entry exists: $name";
}

# Given the crate version, when compared, then the Perl version matches it.
my $cargo = read_text("$root/../Cargo.toml");
my ($version) = $cargo =~ /\A\[package\]\n.*?^version\s*=\s*"([^"]+)"/xms;
ok defined $version, 'crate version found';
is $Math::RiceMath::OutdoorSound::VERSION, $version, 'Perl version equals crate version';
is \@Math::RiceMath::OutdoorSound::EXPORT_OK, [], 'no functions exported yet';

done_testing;

1;
