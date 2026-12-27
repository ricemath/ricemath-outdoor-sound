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
use Math::RiceMath::OutdoorSound;

plan skip_all => 'repository results required'
    if !-e "$Bin/../../.git" && !$ENV{RICEMATH_OUTDOOR_SOUND_RESULTS};

my @names = qw(path_length_difference specular_cos_angle two_ray_excess_attenuation
    delany_bazley_impedance plane_wave_reflection_coefficient ray_radius_of_curvature
    ray_height shadow_zone_distance point_source_level divergence_between
    line_source_level finite_line_source_level);
my @exports = map { ( $_, "${_}_f32" ) } @names;
for my $name (@exports) {
    ok( Math::RiceMath::OutdoorSound->can($name), "$name available" );
}

# Given one native Rust-core run by fixture_results, when Perl replays it, then bits agree.
# The gate creates the results; no expected numeric value is handwritten here.
my $path = $ENV{RICEMATH_OUTDOOR_SOUND_RESULTS} // "$Bin/../../target/perl/fixture_results.tsv";
open my $input, '<', $path or croak "Cannot open $path: $OS_ERROR";
my @rows = <$input>;
close $input or croak "Cannot close $path: $OS_ERROR";
replay_results( \@rows );

sub replay_results {
    my ($rows) = @_;
    my %inputs;
    for my $line ( @{$rows} ) {
        chomp $line;
        my ( $tag, $precision, $number, $variant, $arguments, $expected, $status, $field )
            = split /\t/xms, $line;
        next if $tag ne 'R' || $number < 13 || $number > 24;
        my $name     = $names[ $number - 13 ] . ( $precision eq 'f32' ? '_f32' : q{} );
        my $function = Math::RiceMath::OutdoorSound->can($name);
        next if !$function;
        my @args = map { unpack 'd>', pack 'H*', $_ } split /;/xms, $arguments;
        if ( $number == 15 ) { @args = ( @args[ 0 .. 3 ], [ @args[ 4, 5 ] ] ); }
        if ( $number == 17 ) { @args = ( [ @args[ 0, 1 ] ], $args[2] ); }

        if ( !$status ) {
            my $result    = $function->(@args);
            my @actual    = ref $result eq 'ARRAY' ? @{$result} : ($result);
            my @reference = map { unpack 'd>', pack 'H*', $_ } split /;/xms, $expected;
            my $format    = $precision eq 'f32' ? 'f' : 'd';
            is [ map { unpack 'H*', pack $format, $_ } @actual ],
                [ map { unpack 'H*', pack $format, $_ } @reference ], "$name $variant Rust bits";
            $inputs{$name}{$arguments} = 1;
        }
        else {
            my $error = dies { $function->(@args); };
            my $class = $Math::RiceMath::OutdoorSound::Error::KINDS[ $status & 255 ];
            isa_ok $error, "Math::RiceMath::OutdoorSound::Error::$class";
            is $error->status, $status,                      "$name full C status";
            is $error->field,  $field eq '-' ? q{} : $field, "$name C field";
        }
    }
    for my $name (@exports) {
        cmp_ok scalar keys %{ $inputs{$name} // {} }, '>=', 2, "$name two distinct valid inputs";
    }

    return;
}

# Given invalid inputs per module, when either precision runs, then full C detail survives.
for my $case (
    [ path_length_difference  => [ 1, 1, 0 ],    'distance',         2 ],
    [ delany_bazley_impedance => [ 1, 0 ],       'flow_resistivity', 1 ],
    [ ray_height              => [ 0, 0, 0, 1 ], 'sound_speed',      0 ],
    [ point_source_level      => [ 100, 1, 0 ],  'distance',         2 ]
    )
{
    for my $suffix ( q{}, '_f32' ) {
        my $name     = $case->[0] . $suffix;
        my $function = Math::RiceMath::OutdoorSound->can($name);
        next if !$function;
        my $error = dies { $function->( @{ $case->[1] } ); };
        isa_ok $error, 'Math::RiceMath::OutdoorSound::Error::InvalidInput';
        is $error->status,    1 + 256 * ( $case->[3] + 1 ), "$name full status";
        is $error->kind,      1,                            "$name kind";
        is $error->kind_name, 'invalid_input',              "$name kind name";
        is $error->field,     $case->[2],                   "$name field";
        is $error->reason,    'must be greater than 0',     "$name reason";
        is $error->position,  $case->[3],                   "$name C position";

        for my $field (qw(expected found index expected_value found_value)) {
            is $error->$field(), undef, "$name absent $field";
        }
    }
}

# Given malformed complex inputs, when called, then Perl rejects them before the FFI call.
for my $base (qw(plane_wave_reflection_coefficient two_ray_excess_attenuation)) {
    for my $suffix ( q{}, '_f32' ) {
        my $function = Math::RiceMath::OutdoorSound->can( $base . $suffix );
        next if !$function;
        for my $bad ( 1, [], [1], [ 1, 2, 3 ] ) {
            my @args = $base eq 'two_ray_excess_attenuation' ? ( 1, 1, 10, 1, $bad ) : ( $bad, 1 );
            like dies { $function->(@args); }, qr/must[ ](?:be|have)/xms, 'complex pair required';
        }
        like dies { $function->(); }, qr/expects/xms, 'argument count checked';
    }
}

# Given every exported name, when POD is inspected, then its entry exists.
open my $pod, '<', "$Bin/../lib/Math/RiceMath/OutdoorSound.pm" or croak $OS_ERROR;
my $text = do { local $INPUT_RECORD_SEPARATOR = undef; <$pod> };
close $pod or croak $OS_ERROR;
for my $name (@Math::RiceMath::OutdoorSound::EXPORT_OK) {
    like $text, qr/^=item[^\n]*\b\Q$name\E\b/xms, "$name documented";
}
done_testing;
1;
