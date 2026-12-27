## no critic (Modules::ProhibitExcessMainComplexity) -- this test script combines independent C library checks
package main;
use 5.020;
use strict;
use warnings;
use Carp    qw(croak);
use English qw(-no_match_vars);
use FindBin qw($Bin);
use Test2::V0;
use lib "$Bin/lib";
use NativeLibrary qw(library_available skip_reason);
plan skip_all => skip_reason() if !library_available();
use Math::RiceMath::OutdoorSound qw(fresnel_number);
use lib "$Bin/lib";
use Replay qw(withdrawn_names);

plan skip_all => 'repository checkout required' if !-e "$Bin/../../.git";

my @names = qw(saturation_pressure_ratio molar_concentration_water_vapour
    relaxation_frequency_oxygen relaxation_frequency_nitrogen attenuation_coefficient
    barrier_path_difference fresnel_number barrier_attenuation kurze_anderson_attenuation
    receiver_level meteorological_correction a_weighted_level ground_attenuation_alternative);
my @exports  = map { ( $_, "${_}_f32" ) } @names;
my %exported = map { $_ => 1 } @Math::RiceMath::OutdoorSound::EXPORT_OK;

sub check_exports {
    for my $name (@exports) { ok $exported{$name}, "$name exported"; }
    return;
}
check_exports();

# Given a missing override, when loaded, then a typed error names both search paths.
sub missing_override {
    local $ENV{RICEMATH_OUTDOOR_SOUND_LIB} = "$Bin/no-library";
    my $error = dies { fresnel_number( 1, 1 ); };
    isa_ok $error, 'Math::RiceMath::OutdoorSound::Error::LibraryNotFound';
    like "$error", qr/RICEMATH_OUTDOOR_SOUND_LIB=.*no-library/xms, 'explicit override named';
    return;
}
missing_override();

# Given native Rust results from one gate run, when called through Perl, then bits agree.
# The fixture_results Rust example calls the core; no expected value is handwritten here.
my $path = $ENV{RICEMATH_OUTDOOR_SOUND_RESULTS} // "$Bin/../../target/perl/fixture_results.tsv";
open my $input, '<', $path or croak "Cannot open $path: $OS_ERROR";
my %counts;

# A withdrawn function (docs/withdrawn.txt) is closed: no row of it is replayed (docs/WITHDRAWN.md).
my %withdrawn = withdrawn_names("$Bin/../..");
my @rows      = <$input>;
close $input or croak "Cannot close $path: $OS_ERROR";
for my $line (@rows) {
    chomp $line;
    my ( $tag, $precision, $number, $variant, $arguments, $expected, $status, $field )
        = split /\t/xms, $line;
    next if $tag ne 'R' || $number > $#names || $withdrawn{ $names[$number] };
    my $name = $names[$number] . ( $precision eq 'f32' ? '_f32' : q{} );
    my @args = map { unpack 'd>', pack 'H*', $_ } split /;/xms, $arguments;
    if ( $number == 5 ) {
        @args = map { [ splice @args, 0, 2 ] } 1 .. 3;
    }
    if ( $number == 9 ) { @args = ( @args[ 0, 1 ], [ @args[ 2 .. $#args ] ] ); }
    if ( $number == 11 ) {
        my $length = shift @args;
        @args = ( [ splice @args, 0, $length ], [@args] );
    }
    my $function = Math::RiceMath::OutdoorSound->can($name);
    if ( !$status ) {
        my $result    = $function->(@args);
        my $format    = $precision eq 'f32' ? 'f' : 'd';
        my $reference = unpack 'd>', pack 'H*', $expected;
        is unpack( 'H*', pack $format, $result ), unpack( 'H*', pack $format, $reference ),
            "$name $variant Rust bits";
        $counts{$name}++;
    }
    else {
        my $error = dies { $function->(@args); };
        my $class = $Math::RiceMath::OutdoorSound::Error::KINDS[ $status & 255 ];
        isa_ok $error, "Math::RiceMath::OutdoorSound::Error::$class";
        is $error->status, $status,                      "$name full C status";
        is $error->field,  $field eq '-' ? q{} : $field, "$name C field";
    }
}

sub check_counts {
    my ( $closed, $seen ) = @_;
    for my $name ( grep { !$closed->{s/_f32\z//xmsr} } @exports ) {
        cmp_ok $seen->{$name} // 0, '>=', 2, "$name two valid inputs";
    }
    return;
}
check_counts( \%withdrawn, \%counts );

# Given invalid inputs in each module, when called, then typed errors retain C detail.
for my $case (
    [ molar_concentration_water_vapour => [ 50, 293.15, 0 ], 'pressure' ],
    [ fresnel_number                   => [ 1, 0 ], 'wavelength' ],
    [ ground_attenuation_alternative   => [ 0, 0 ], 'distance' ]
    )
{
    my $error = dies { Math::RiceMath::OutdoorSound->can( $case->[0] )->( @{ $case->[1] } ); };
    isa_ok $error, 'Math::RiceMath::OutdoorSound::Error::InvalidInput';
    is $error->kind,      1,                        'invalid input kind';
    is $error->kind_name, 'invalid_input',          'C kind name';
    is $error->field,     $case->[2],               'C argument name';
    is $error->reason,    'must be greater than 0', 'C reason';
    is $error->position,  @{ $case->[1] } - 1,      'zero based C position';
    is $error->expected,  undef,                    'absent numeric detail';
    like "$error", qr/must[ ]be[ ]greater/xms, 'message stringification';
}

# Given public names, when POD is inspected, then each has an entry.
open my $pod, '<', "$Bin/../lib/Math/RiceMath/OutdoorSound.pm" or croak $OS_ERROR;
my $text = do { local $INPUT_RECORD_SEPARATOR = undef; <$pod> };
close $pod or croak $OS_ERROR;
for my $name (@exports) { like $text, qr/^=item[^\n]*\b\Q$name\E\b/xms, "$name documented"; }
done_testing;
1;
