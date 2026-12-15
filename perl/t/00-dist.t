package main;

use 5.020;
use strict;
use warnings;

use Carp       qw(croak);
use English    qw( -no_match_vars );
use File::Find qw(find);
use File::Temp qw(tempdir);
use FindBin    qw($Bin);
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
my @manifest = split /\n/xms, read_text("$root/MANIFEST");
my @files;
find(
    {   no_chdir => 1,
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
is $Math::RiceMath::OutdoorSound::VERSION,          $version, 'Perl version equals crate version';
is scalar @Math::RiceMath::OutdoorSound::EXPORT_OK, 26,       'part 2 functions are exportable';

# Given POD diagnostics, when checked, then filenames do not count as errors.
my $gate = read_text("$root/../tools/gate.sh");
my ($pod_step) = $gate =~ /(step[ ]"Perl:[ ]perl[ ]-c.*?)(?=step[ ]"Perl:[ ]perlcritic)/xms;
ok defined $pod_step, 'Perl syntax and POD gate step exists';
my $temporary = tempdir( CLEANUP => 1 );
my $module    = "$temporary/Error.pm";
open my $module_file, '>', $module or croak "Cannot create $module: $OS_ERROR";
print {$module_file} "package Error;\n1;\n__END__\n=head1 NAME\n\nError - test\n\n=cut\n"
    or croak "Cannot write $module: $OS_ERROR";
close $module_file or croak "Cannot close $module: $OS_ERROR";

sub run_shell {
    my ($script) = @_;
    open my $process, '-|', '/bin/bash', '-c', "exec 2>&1\n$script"
        or croak "Cannot run bash: $OS_ERROR";
    local $INPUT_RECORD_SEPARATOR = undef;
    my $output  = <$process>;
    my $success = close $process;
    return [ $success ? 0 : 1, $output ];
}

my $setup = <<'SHELL';
set -euo pipefail
step() { :; }
fail() { printf '%s\n' "$*"; exit 1; }
require_tool() { command -v "$1" >/dev/null || fail "required tool $1"; }
find() { printf '%s\0' "$POD_TEST_MODULE"; }
SHELL
local $ENV{POD_TEST_MODULE} = $module;
is run_shell("$setup\n$pod_step")->[0], 0, 'Error.pm with valid POD passes';
for my $diagnostic ( '*** ERROR: broken POD', '*** WARNING: ambiguous POD' ) {
    local $ENV{POD_TEST_DIAGNOSTIC} = $diagnostic;
    my $mock = 'podchecker() { printf "%s\\n" "$POD_TEST_DIAGNOSTIC"; }';
    is run_shell("$setup\n$mock\n$pod_step")->[0], 1,
        'POD diagnostic fails even with a zero checker exit';
}
is run_shell("$setup\npodchecker() { return 7; }\n$pod_step")->[0], 1,
    'nonzero POD checker exit fails';

# Given a lint exception, when checked, then it needs policies and a reason.
my ($exception_step) = $gate =~ /(\#\ Validate\ exceptions.*?)(?=require_tool\ perlcritic)/xms;
ok defined $exception_step, 'independent exception check exists';
my $directive = '## no ' . 'critic';
for my $case (
    [ $directive,                                         1 ],
    [ "$directive (Policy::Name)",                        1 ],
    [ "$directive (Policy::Name) -- ",                    1 ],
    [ "$directive (Policy::Name) -- justified exception", 0 ],
    )
{
    open my $exception, '>', $module or croak "Cannot create $module: $OS_ERROR";
    print {$exception} "$case->[0]\n" or croak "Cannot write $module: $OS_ERROR";
    close $exception                  or croak "Cannot close $module: $OS_ERROR";
    is run_shell("$setup\nperl_files=(\"\$POD_TEST_MODULE\")\n$exception_step")->[0],
        $case->[1], "exception validation: $case->[0]";
}

# Given missing Perl prerequisites, when probed, then the gate fails by name.
my ($module_checks) = $gate =~ /(perl[ ]-MFFI::Platypus.*?)(?=cargo[ ]build)/xms;
ok defined $module_checks, 'Perl module prerequisite checks exist';
for my $missing ( 'FFI::Platypus', 'Test2::V0' ) {
    local $ENV{MISSING_PERL_MODULE} = $missing;
    my $mock   = 'perl() { [[ "$*" != *"$MISSING_PERL_MODULE"* ]]; }';
    my $result = run_shell("$setup\n$mock\n$module_checks");
    is $result->[0], 1, "missing $missing fails";
    like $result->[1], qr/required[ ]Perl[ ]module[ ]\Q$missing\E/xms,
        'failure names missing module';
}
my ($required_tool) = $gate =~ /(require_tool\(\)[ ]\{.*?^\})/xms;
ok defined $required_tool, 'required tool helper exists';
for my $tool (qw(perl podchecker perlcritic perltidy prove)) {
    my $result = run_shell("$setup\n$required_tool\ncommand() { return 1; }\nrequire_tool $tool");
    is $result->[0], 1, "missing $tool fails";
    like $result->[1], qr/required[ ]tool[ ]\Q$tool\E/xms, "failure names missing $tool";
}

done_testing;

1;
