package Math::RiceMath::OutdoorSound;
use 5.020;
use strict;
use warnings;
use Carp           qw(croak);
use Exporter       qw(import);
use File::Basename qw(dirname);
use File::Spec;
use Math::RiceMath::OutdoorSound::FFI;
our $VERSION = 'v0.1.1';
our @EXPORT_OK;

# Discovery is lazy: importing the API needs no installed native library.
sub library_names {
    my ($platform) = @_;
    return qw(ricemath_outdoor_sound_capi.dll libricemath_outdoor_sound_capi.dll)
        if $platform eq 'MSWin32';
    return 'libricemath_outdoor_sound_capi.dylib' if $platform eq 'darwin';
    return 'libricemath_outdoor_sound_capi.so';
}

sub first_library {
    my (@paths) = @_;
    for my $path (@paths) {
        return File::Spec->rel2abs($path) if defined $path && length $path && -f $path;
    }
    return;
}

sub in_directories {
    my ( $names, @directories ) = @_;
    for my $directory ( grep { defined && length && !ref } @directories ) {
        my $found = first_library( map { File::Spec->catfile( $directory, $_ ) } @{$names} );
        return $found if defined $found;
    }
    return;
}

sub library_path {
    my @names    = library_names($^O);
    my $override = $ENV{RICEMATH_OUTDOOR_SOUND_LIB};
    if ( defined $override && length $override ) {
        my $found = first_library($override);
        return $found if defined $found;
        return library_missing( "RICEMATH_OUTDOOR_SOUND_LIB=$override", @names );
    }
    my @alien = eval { require Alien::RiceMath; Alien::RiceMath->dynamic_libs(); };
    my $found = first_library(@alien);
    return $found if defined $found;
    $found = in_directories( \@names,
        map { File::Spec->catdir( $_, qw(auto share dist Math-RiceMath-OutdoorSound) ) }
        grep { !ref } @INC );
    return $found if defined $found;
    my @checked = eval {
        require FFI::CheckLib;
        FFI::CheckLib::find_lib( lib => 'ricemath_outdoor_sound_capi' );
    };
    $found = first_library(@checked);
    return $found if defined $found;
    my $separator = $^O eq 'MSWin32' ? qr/;/xms : qr/:/xms;
    my @variables = $^O eq 'MSWin32' ? qw(PATH) : qw(LD_LIBRARY_PATH DYLD_LIBRARY_PATH);
    $found = in_directories(
        \@names,
        ( map { split $separator, $ENV{$_} // q{} } @variables ),
        qw(/usr/local/lib /usr/lib /opt/homebrew/lib)
    );
    return $found if defined $found;
    my $root = File::Spec->rel2abs(__FILE__);
    $root = dirname($root) for 1 .. 5;
    my $fallback = File::Spec->catdir( $root, qw(target release) );
    $found = in_directories( \@names, $fallback );
    return $found if defined $found;
    return library_missing( "RICEMATH_OUTDOOR_SOUND_LIB unset; fallback=$fallback", @names );
}

sub library_missing {
    my (@locations) = @_;
    Math::RiceMath::OutdoorSound::Error::LibraryNotFound->throw(
        kind_name => 'library_not_found',
        reason    => join( '; ',
            @locations,
            'Get the C library: https://github.com/ricemath/ricemath-outdoor-sound/releases' )
    );
    return;
}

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
    [   'path_length_difference', 'rm_outdoorsound_path_length_difference',
        [qw(source_height receiver_height distance)]
    ],
    [   'specular_cos_angle', 'rm_outdoorsound_specular_cos_angle',
        [qw(source_height receiver_height distance)]
    ],
    [   'two_ray_excess_attenuation',
        'rm_outdoorsound_two_ray_excess_attenuation',
        [qw(source_height receiver_height distance wavenumber reflection)]
    ],
    [   'delany_bazley_impedance',        'rm_outdoorsound_delany_bazley_impedance',
        [qw(frequency flow_resistivity)], 1
    ],
    [   'plane_wave_reflection_coefficient', 'rm_outdoorsound_plane_wave_reflection_coefficient',
        [qw(impedance cos_angle)],           1
    ],
    [   'ray_radius_of_curvature', 'rm_outdoorsound_ray_radius_of_curvature',
        [qw(sound_speed gradient launch_angle)]
    ],
    [   'ray_height', 'rm_outdoorsound_ray_height', [qw(sound_speed gradient launch_angle distance)]
    ],
    [   'shadow_zone_distance',
        'rm_outdoorsound_shadow_zone_distance',
        [qw(source_height receiver_height sound_speed gradient)]
    ],
    [   'point_source_level', 'rm_outdoorsound_point_source_level',
        [qw(sound_power_level directivity_factor distance)]
    ],
    [   'divergence_between', 'rm_outdoorsound_divergence_between',
        [qw(reference_distance distance)]
    ],
    [ 'line_source_level', 'rm_outdoorsound_line_source_level', [qw(sound_power_level distance)] ],
    [   'finite_line_source_level', 'rm_outdoorsound_finite_line_source_level',
        [qw(sound_power_level distance start end)]
    ],
);

for my $row (@functions) {
    my ( $base, $c_name, $arguments, $complex ) = @{$row};
    for my $single ( 0, 1 ) {
        my $name = $base . ( $single ? '_f32' : q{} );
        my $function;
        push @EXPORT_OK, $name;
        ## no critic (TestingAndDebugging::ProhibitNoStrict) -- Install the public API from one fixed table.
        no strict 'refs';
        *{$name} = sub {
            croak "$name expects " . @{$arguments} . ' arguments' if @_ != @{$arguments};
            $function
                //= Math::RiceMath::OutdoorSound::FFI::bind_function(
                $c_name . ( $single ? '_f32' : q{} ),
                $arguments, $single, $complex );
            my @values;
            for my $index ( 0 .. $#{$arguments} ) {
                my $value    = $_[$index];
                my $argument = $arguments->[$index];
                my $kind     = Math::RiceMath::OutdoorSound::FFI::argument_kind($argument);
                if ($kind) {
                    croak "$argument must be an array reference" if ref $value ne 'ARRAY';
                    croak "$argument must have two coordinates"
                        if $kind == 2 && @{$value} != 2;
                    my $length = @{$value};
                    push @values, $length ? $value : [0];
                    push @values, $length if $kind == 1;
                }
                else { push @values, $value; }
            }
            my $detail = Math::RiceMath::OutdoorSound::FFI::Detail->new;
            my $class  = 'Math::RiceMath::OutdoorSound::FFI::Complex' . ( $single ? 'F32' : q{} );
            my $result = $complex ? $class->new : 0;
            my $status = $function->call( @values, $complex ? $result : \$result, $detail );
            Math::RiceMath::OutdoorSound::FFI::check( $status, $detail );
            return $complex ? [ $result->re, $result->im ] : $result;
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

Functions return scalars, except the two reflection functions return [re, im].
Complex inputs (reflection and impedance) are [re, im] array references.
_f32 uses single precision. Arguments follow the order below.
Points and slices are array references. Units are SI, percentages and dB.
Coefficients and band corrections come from the caller.

=over

=item saturation_pressure_ratio, saturation_pressure_ratio_f32 (temperature)

=item molar_concentration_water_vapour, molar_concentration_water_vapour_f32 (relative_humidity, temperature, pressure)

=item relaxation_frequency_oxygen, relaxation_frequency_oxygen_f32 (molar_concentration, pressure)

=item relaxation_frequency_nitrogen, relaxation_frequency_nitrogen_f32 (molar_concentration, temperature, pressure)

=item attenuation_coefficient, attenuation_coefficient_f32 (frequency, temperature, relative_humidity, pressure)

=item barrier_path_difference, barrier_path_difference_f32 (source, edge, receiver)

=item fresnel_number, fresnel_number_f32 (path_difference, wavelength)

=item barrier_attenuation, barrier_attenuation_f32 (path_difference, wavelength, c2, c3, meteorological_factor)

=item kurze_anderson_attenuation, kurze_anderson_attenuation_f32 (fresnel_number)

=item receiver_level, receiver_level_f32 (sound_power_level, directivity_correction, attenuations)

=item meteorological_correction, meteorological_correction_f32 (c0, source_height, receiver_height, distance)

=item a_weighted_level, a_weighted_level_f32 (band_levels, a_corrections)

=item ground_attenuation_alternative, ground_attenuation_alternative_f32 (mean_height, distance)

=item path_length_difference, path_length_difference_f32 (source_height, receiver_height, distance)

=item specular_cos_angle, specular_cos_angle_f32 (source_height, receiver_height, distance)

=item two_ray_excess_attenuation, two_ray_excess_attenuation_f32 (source_height, receiver_height, distance, wavenumber, reflection)

=item delany_bazley_impedance, delany_bazley_impedance_f32 (frequency, flow_resistivity)

=item plane_wave_reflection_coefficient, plane_wave_reflection_coefficient_f32 (impedance, cos_angle)

=item ray_radius_of_curvature, ray_radius_of_curvature_f32 (sound_speed, gradient, launch_angle)

=item ray_height, ray_height_f32 (sound_speed, gradient, launch_angle, distance)

=item shadow_zone_distance, shadow_zone_distance_f32 (source_height, receiver_height, sound_speed, gradient)

=item point_source_level, point_source_level_f32 (sound_power_level, directivity_factor, distance)

=item divergence_between, divergence_between_f32 (reference_distance, distance)

=item line_source_level, line_source_level_f32 (sound_power_level, distance)

=item finite_line_source_level, finite_line_source_level_f32 (sound_power_level, distance, start, end)

=back

=head1 ERRORS

Failures throw Math::RiceMath::OutdoorSound::Error subclasses InvalidInput,
NoValue, NullPointer, Panic or UnknownError, with full C status, kind, kind_name,
field, reason and zero-based C position. Optional numeric fields are undef when
absent. Errors stringify to a message. LibraryNotFound names the environment
path and the platform filename. Set RICEMATH_OUTDOOR_SOUND_LIB to a library file.
Otherwise discovery checks Alien::RiceMath, installed share directories,
FFI::CheckLib, system paths, then target/release in a repository checkout.
Get prebuilt C libraries from
L<https://github.com/ricemath/ricemath-outdoor-sound/releases>.

=head1 LICENSE

MIT

=cut
