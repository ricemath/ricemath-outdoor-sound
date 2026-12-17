package main;

use 5.020;
use strict;
use warnings;

use Carp               qw(croak);
use English            qw( -no_match_vars );
use ExtUtils::Manifest qw(maniread);
use File::Find         qw(find);
use FindBin            qw($Bin);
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

my $root     = "$Bin/..";
my @manifest = grep { !/\A(?:META|MYMETA)[.](?:yml|json)\z/xms }
    keys %{ maniread("$root/MANIFEST") };
my @files;
find(
    {   no_chdir => 1,
        wanted   => sub {
            if ( -d $File::Find::name && $File::Find::name =~ m{/blib\z}xms ) {
                $File::Find::prune = 1;
                return;
            }
            return if !-f $File::Find::name;
            my $name = $File::Find::name;
            $name =~ s{\A\Q$root/\E}{}xms;
            return if $name =~ /\A(?:META|MYMETA)[.](?:yml|json)\z/xms;
            return if $name =~ /\AMakefile(?:[.]old)?\z/xms;
            return if $name eq 'pm_to_blib' || $name eq 'OutdoorSound.bs';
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
if ( -f "$root/../Cargo.toml" ) {
    my $cargo = read_text("$root/../Cargo.toml");
    my ($version) = $cargo =~ /\A\[package\]\n.*?^version\s*=\s*"([^"]+)"/xms;
    ok defined $version, 'crate version found';
    my $perl_version = $Math::RiceMath::OutdoorSound::VERSION;
    $perl_version =~ s/\Av//xms;
    is $perl_version, $version, 'Perl version equals crate version';
}
is scalar @Math::RiceMath::OutdoorSound::EXPORT_OK, 50, 'all functions are exportable';

if ( -e "$root/../.git" ) {

    # Given the repository, when the CPAN workflow is read, then publishing is tag-only and guarded.
    my $workflow = read_text("$root/../.github/workflows/cpan.yml");
    like $workflow, qr/tags:\s*\[[^\]]*v\*[^\]]*perl-v\*[^\]]*\]/xms,
        'workflow triggers on version tags';
    like $workflow, qr/workflow_dispatch/xms,        'workflow supports manual test runs';
    like $workflow, qr/environment:\s*cpan/xms,      'publish uses the cpan environment';
    like $workflow, qr/fastapi[.]metacpan[.]org/xms, 'publish checks MetaCPAN for duplicates';
    like $workflow, qr/if:\s*\$\{\{\s*github[.]event_name\s*==\s*'push'/xms,
        'publish requires a push event';
    like $workflow, qr/startsWith\(github[.]ref,\s*'refs\/tags\/v'/xms, 'publish accepts v tags';
    like $workflow, qr/startsWith\(github[.]ref,\s*'refs\/tags\/perl-v'/xms,
        'publish accepts perl-v tags';
    like $workflow, qr/cpan-upload\s+-u\s+"\$PAUSE_USER"\s+-p\s+"\$PAUSE_PASSWORD"/xms,
        'publish uses cpan-upload credentials';
}

done_testing;

1;
