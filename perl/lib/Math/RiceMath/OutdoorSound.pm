package Math::RiceMath::OutdoorSound;
use 5.020;
use strict;
use warnings;
use Carp     qw(croak);
use Exporter qw(import);
use Math::RiceMath::OutdoorSound::FFI;
our $VERSION = '0.1.1';
our @EXPORT_OK;
my @functions = (
    [ 'saturation_pressure_ratio', 'rm_outdoorsound_saturation_pressure_ratio', [qw(temperature)] ],
    [   'molar_concentration_water_vapour',
        'rm_outdoorsound_molar_concentration_water_vapour',
        [qw(relative_humidity temperature pressure)]
    ],
    [   'relaxation_frequency_oxygen', 'rm_outdoorsound_relaxation_frequency_oxygen',
        [qw(molar_concentration pressure)]
    ],
    [   'relaxation_frequency_nitrogen',
        'rm_outdoorsound_relaxation_frequency_nitrogen',
        [qw(molar_concentration temperature pressure)]
    ],
    [   'attenuation_coefficient',
        'rm_outdoorsound_attenuation_coefficient',
        [qw(frequency temperature relative_humidity pressure)]
    ],
    [   'barrier_path_difference', 'rm_outdoorsound_barrier_path_difference',
        [qw(source edge receiver)]
    ],
    [ 'fresnel_number', 'rm_outdoorsound_fresnel_number', [qw(path_difference wavelength)] ],
    [   'barrier_attenuation',
        'rm_outdoorsound_barrier_attenuation',
        [qw(path_difference wavelength c2 c3 meteorological_factor)]
    ],
    [   'kurze_anderson_attenuation', 'rm_outdoorsound_kurze_anderson_attenuation',
        [qw(fresnel_number)]
    ],
    [   'receiver_level',
        'rm_outdoorsound_receiver_level',
        [qw(sound_power_level directivity_correction attenuations)]
    ],
    [   'meteorological_correction',
        'rm_outdoorsound_meteorological_correction',
        [qw(c0 source_height receiver_height distance)]
    ],
    [ 'a_weighted_level', 'rm_outdoorsound_a_weighted_level', [qw(band_levels a_corrections)] ],
    [   'ground_attenuation_alternative', 'rm_outdoorsound_ground_attenuation_alternative',
        [qw(mean_height distance)]
    ],
);

for my $row (@functions) {
    my ( $base, $c_name, $arguments ) = @{$row};
    for my $single ( 0, 1 ) {
        my $name = $base . ( $single ? '_f32' : q{} );
        my $function;
        push @EXPORT_OK, $name;
        ## no critic (ProhibitNoStrict) -- Install the public API from one fixed table.
        no strict 'refs';
        *{$name} = sub {
            croak "$name expects " . @{$arguments} . ' arguments' if @_ != @{$arguments};
            $function //= Math::RiceMath::OutdoorSound::FFI::bind( $name, $arguments, $single );
            my @values;
            for my $index ( 0 .. $#{$arguments} ) {
                my $value    = $_[$index];
                my $argument = $arguments->[$index];
                if ( $argument
                    =~ /\A(?:source|edge|receiver|attenuations|band_levels|a_corrections)\z/xms )
                {
                    croak "$argument must be an array reference" if ref $value ne 'ARRAY';
                    croak "$argument must have two coordinates"
                        if $index < 3 && $base eq 'barrier_path_difference' && @{$value} != 2;
                    my $length = @{$value};
                    push @values, $length ? $value : [0];
                    push @values, $length if $base ne 'barrier_path_difference';
                }
                else { push @values, $value; }
            }
            my $detail = Math::RiceMath::OutdoorSound::FFI::Detail->new;
            my $result = 0;
            my $status = $function->call( @values, \$result, $detail );
            Math::RiceMath::OutdoorSound::FFI::check( $status, $detail );
            return $result;
        };
    }
}
1;
__END__

=head1 NAME

Math::RiceMath::OutdoorSound - Outdoor sound propagation through the C library

=head1 SYNOPSIS

    use Math::RiceMath::OutdoorSound qw(fresnel_number);
    my $number = fresnel_number(0.5, 0.34);

=head1 FUNCTIONS

All functions return a scalar. Arguments are positional, in the order below.
The _f32 forms use single precision. Points and slices are array references.
Units are SI; humidity and molar concentration are percentages; levels are dB.
Coefficients and band corrections are supplied by the caller.

=over

=item saturation_pressure_ratio, saturation_pressure_ratio_f32

C<temperature>.

=item molar_concentration_water_vapour, molar_concentration_water_vapour_f32

C<relative_humidity, temperature, pressure>.

=item relaxation_frequency_oxygen, relaxation_frequency_oxygen_f32

C<molar_concentration, pressure>.

=item relaxation_frequency_nitrogen, relaxation_frequency_nitrogen_f32

C<molar_concentration, temperature, pressure>.

=item attenuation_coefficient, attenuation_coefficient_f32

C<frequency, temperature, relative_humidity, pressure>.

=item barrier_path_difference, barrier_path_difference_f32

C<source, edge, receiver>.

=item fresnel_number, fresnel_number_f32

C<path_difference, wavelength>.

=item barrier_attenuation, barrier_attenuation_f32

C<path_difference, wavelength, c2, c3, meteorological_factor>.

=item kurze_anderson_attenuation, kurze_anderson_attenuation_f32

C<fresnel_number>.

=item receiver_level, receiver_level_f32

C<sound_power_level, directivity_correction, attenuations>.

=item meteorological_correction, meteorological_correction_f32

C<c0, source_height, receiver_height, distance>.

=item a_weighted_level, a_weighted_level_f32

C<band_levels, a_corrections>.

=item ground_attenuation_alternative, ground_attenuation_alternative_f32

C<mean_height, distance>.

=back

=head1 ERRORS

Failures throw Math::RiceMath::OutdoorSound::Error subclasses InvalidInput,
NoValue, NullPointer, Panic or UnknownError, with full C status, kind, kind_name,
field, reason and zero-based C position. Optional numeric fields are undef when
absent. Errors stringify to a message. LibraryNotFound names the environment
path and repository fallback. Set RICEMATH_OUTDOOR_SOUND_LIB for an installed
library; otherwise the repository target/release shared library is used.

=head1 LICENSE

MIT OR Apache-2.0

=cut
