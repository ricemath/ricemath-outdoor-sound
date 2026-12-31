## no critic (Modules::ProhibitExcessMainComplexity) -- this test script combines independent gate regression assertions
package main;

use 5.020;
use strict;
use warnings;
use Carp       qw(croak);
use English    qw(-no_match_vars);
use File::Temp qw(tempdir);
use File::Find qw(find);
use Pod::Checker;
use Math::RiceMath::OutdoorSound ();
use FindBin                      qw($Bin);
use Test2::V0;
use lib "$Bin/lib";
use NativeLibrary qw(library_available skip_reason);

sub read_text {
    my ($path) = @_;
    open my $handle, '<', $path or croak "Cannot open $path: $OS_ERROR";
    local $INPUT_RECORD_SEPARATOR = undef;
    my $text = <$handle>;
    close $handle or croak "Cannot close $path: $OS_ERROR";
    return $text;
}

sub check_distribution_pod {

    # Given the installed distribution, when checked, then every module has clean POD.
    my @modules;
    find(
        {   no_chdir => 1,
            wanted   => sub {
                push @modules, $File::Find::name if -f && /[.]pm\z/xms;
                return;
            }
        },
        "$Bin/../lib"
    );
    ok scalar @modules, 'module files found';
    for my $path ( sort @modules ) {
        my $diagnostics = q{};
        open my $sink, '>', \$diagnostics or croak "Cannot capture POD: $OS_ERROR";
        my $checker = Pod::Checker->new( -warnings => 2 );
        $checker->parse_from_file( $path, $sink );
        close $sink or croak "Cannot close POD capture: $OS_ERROR";
        is $checker->num_errors,   0, "$path has no POD errors"   or diag $diagnostics;
        is $checker->num_warnings, 0, "$path has no POD warnings" or diag $diagnostics;
    }

    # Given the public API, when POD is inspected, then sections and all exports are documented.
    my $source = read_text("$Bin/../lib/Math/RiceMath/OutdoorSound.pm");
    my ( undef, $pod ) = split / ^__END__\n /xms, $source, 2;
    $pod //= q{};
    my @sections = $pod =~ /^=head1[ ]([^\n]+)/xmsg;
    is \@sections,
        [
        'NAME',                      'VERSION',  'SYNOPSIS',  'DESCRIPTION',
        'INSTALLATION',              'EXPORTS',  'FUNCTIONS', 'ERRORS',
        'NUMBER TYPES AND ACCURACY', 'SEE ALSO', 'SUPPORT',   'AUTHOR',
        'COPYRIGHT AND LICENSE'
        ],
        '13 CPAN sections in order';
    like $pod, qr{https://justanyone[.]com}xms, 'author homepage';
    like $pod, qr/ v0[.]1[.]2 /xms,             'documented version';

    for my $name (@Math::RiceMath::OutdoorSound::EXPORT_OK) {
        my ($body) = $pod =~ /^=head2[ ]\Q$name\E\n(.*?)(?=^=head[12]|^=cut|\z)/xms;
        like $body // q{}, qr/\S/xms, "$name has a nonempty head2 section";
    }

    # Given SYNOPSIS, when extracted and executed, then it calls the API and prints results.
    my ($synopsis) = $pod =~ /^=head1[ ]SYNOPSIS\n(.*?)(?=^=head1)/xms;
    my $snippet = join q{}, ( $synopsis // q{} ) =~ /^([ ]{4}[^\n]*\n)/xmsg;
    $snippet =~ s/^[ ]{4}//xmsg;
    like $snippet, qr/use[ ]strict;/xms,                           'self-contained strict example';
    like $snippet, qr/use[ ]warnings;/xms,                         'example enables warnings';
    like $snippet, qr/use[ ]Math::RiceMath::OutdoorSound[ ]qw/xms, 'example imports functions';
    unlike $snippet, qr/\$VERSION/xms, 'example does not merely print VERSION';
SKIP: {
        my $library_path = NativeLibrary::library_path();
        skip NativeLibrary::skip_reason(), 2 if !defined $library_path;
        local $ENV{RICEMATH_OUTDOOR_SOUND_LIB} = $library_path;
        open my $process, '-|', $EXECUTABLE_NAME, "-I$Bin/../lib", '-e', $snippet
            or croak "Cannot run SYNOPSIS: $OS_ERROR";
        local $INPUT_RECORD_SEPARATOR = undef;
        my $output = <$process>;
        ok close($process), 'SYNOPSIS exits with zero';
        like $output // q{}, qr/\S/xms, 'SYNOPSIS prints results';
    }

    # Given Changes, when read, then it records the current release.
    my $version = $Math::RiceMath::OutdoorSound::VERSION;
    $version =~ s/\Av//xms;
    like read_text("$Bin/../Changes"), qr/\b(?:v)?\Q$version\E\b/xms,
        'Changes records current version';
    return;
}

check_distribution_pod();
if ( !-e "$Bin/../../.git" ) {
    done_testing;
    exit 0;
}

# Given POD diagnostics, when checked, then filenames do not count as errors.
my $root       = "$Bin/..";
my $gate       = read_text("$root/../tools/gate.sh");
my $lint       = read_text("$root/../tools/lint.sh");
my ($pod_step) = $lint =~ /(for[ ]f[ ]in[ ]\$perl_files;[ ]do.*?done)/xms;
ok defined $pod_step, 'independent POD lint step exists';
$pod_step
    = 'check_pod() { perl_files="$POD_TEST_MODULE"; ' . ( $pod_step // q{} ) . "; }\ncheck_pod";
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
my ($exception_step) = $lint =~ /(perl[ ]-e[ ]'.*?)(?=[ ]{4}perlcritic)/xms;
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
    is run_shell("$setup\nperl_files=\"\$POD_TEST_MODULE\"\n$exception_step")->[0],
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
