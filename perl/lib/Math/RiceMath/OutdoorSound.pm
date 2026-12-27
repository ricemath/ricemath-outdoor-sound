package Math::RiceMath::OutdoorSound;
use 5.020;
use strict;
use warnings;
use Carp           qw(carp croak);
use Exporter       qw(import);
use File::Basename qw(dirname);
use File::Spec;
use Scalar::Util qw(blessed looks_like_number);
use Math::RiceMath::OutdoorSound::FFI;
our $VERSION = 'v0.1.2';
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
    my ( $location, @names ) = @_;
    Math::RiceMath::OutdoorSound::Error::LibraryNotFound->throw(
        kind_name => 'library_not_found',
        reason    => "C library file $names[0] is missing ($location); set the environment "
            . 'variable RICEMATH_OUTDOOR_SOUND_LIB to its full path, or get the C archive from '
            . 'https://github.com/ricemath/ricemath-outdoor-sound/releases'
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

# Uncertain inputs: reached only after the numeric check fails (a record where a number is expected).
my %no_uncertain = map { $_ => 1 } qw(receiver_level a_weighted_level);
my %part_names   = (
    source   => [qw(source_x source_y)],
    edge     => [qw(edge_x edge_y)],
    receiver => [qw(receiver_x receiver_y)],
);

sub bad_std_dev {
    my ( $function, $label ) = @_;
    Math::RiceMath::OutdoorSound::Error::BadStdDev->throw(
        status    => 6,
        kind      => 6,
        kind_name => 'bad_std_dev',
        field     => 'std_dev',
        reason    => "$function: std_dev of $label must be finite and at least 0"
    );
    return;
}

sub record_slot {
    my ( $function, $label, $item ) = @_;
    return ( $item, 0 ) if !ref $item;
    croak "$function: $label is an object. Uncertain objects are rejected because converting "
        . 'them would lose correlations. Pass { value => ..., std_dev => ... } records.'
        if blessed $item;
    croak "$function: $label must be a number or a { value, std_dev } record"
        if ref $item ne 'HASH';
    my @unknown = grep { $_ ne 'value' && $_ ne 'std_dev' } keys %{$item};
    croak "$function: $label record has unknown key $unknown[0]" if @unknown;
    croak "$function: $label record needs value and std_dev"
        if !defined $item->{value} || !defined $item->{std_dev};
    my ( $value, $std_dev ) = @{$item}{qw(value std_dev)};
    croak "$function: $label value must be a number"
        if ref $value || !looks_like_number($value);
    bad_std_dev( $function, $label )
        if ref $std_dev
        || !looks_like_number($std_dev)
        || $std_dev != $std_dev
        || $std_dev - $std_dev != 0
        || $std_dev < 0;
    return ( $value, $std_dev );
}

sub propagate_inputs {
    my ( $function, $arguments, $given ) = @_;
    my ( @values, @devs, @names );
    for my $index ( 0 .. $#{$arguments} ) {
        my $argument = $arguments->[$index];
        my $item     = $given->[$index];
        my $kind     = Math::RiceMath::OutdoorSound::FFI::argument_kind($argument);
        croak "$function: $argument takes numbers only" if $kind == 1;
        croak "$argument must be an array reference"    if $kind && ref $item ne 'ARRAY';
        croak "$argument must have two coordinates"     if $kind && @{$item} != 2;
        my @labels
            = $kind
            ? @{ $part_names{$argument} // [ $argument . '_re', $argument . '_im' ] }
            : ($argument);
        my @items = $kind ? @{$item} : ($item);

        for my $part ( 0 .. $#items ) {
            my ( $value, $std_dev ) = record_slot( $function, $labels[$part], $items[$part] );
            push @values, $value;
            push @devs,   $std_dev;
            push @names,  $labels[$part];
        }
    }
    return ( \@values, \@devs, \@names );
}

# The numeric check: a plain call has no reference, except a point or complex pair of numbers.
sub has_record {
    my ($given) = @_;
    for my $item ( @{$given} ) {
        next     if !ref $item;
        return 1 if ref $item ne 'ARRAY';
        return 1 if @{$item} == 2 && ( ref $item->[0] || ref $item->[1] );
    }
    return 0;
}

sub propagate_call {
    my ( $context, $given ) = @_;
    my ( $function, $c_name, $arguments, $single, $complex )
        = @{$context}{qw(name c_name arguments single complex)};
    croak "$function does not accept uncertain inputs. See docs/uncertainty-scope.md."
        if $no_uncertain{ $function =~ s/_f32\z//xmsr };
    my ( $values, $devs, $names ) = propagate_inputs( $function, $arguments, $given );
    my $call = Math::RiceMath::OutdoorSound::FFI::bind_propagate(
        $c_name . '_propagate' . ( $single ? '_f32' : q{} ) );
    my $type         = $single ? 'f' : 'd';
    my $size         = $single ? 4   : 8;
    my $width        = 2 * $size + 8;
    my $rows         = $complex ? 2 : 1;
    my $count        = @{$values};
    my $value_buffer = pack "$type*", @{$values};
    my $dev_buffer   = pack "$type*", @{$devs};
    my $out_buffer   = "\0" x ( $width * $rows );
    my $grad_buffer  = "\0" x ( $size * $count * $rows );
    my $detail       = Math::RiceMath::OutdoorSound::FFI::Detail->new;
    my $status       = $call->call(
        Math::RiceMath::OutdoorSound::FFI::buffer_pointer( \$value_buffer ),
        Math::RiceMath::OutdoorSound::FFI::buffer_pointer( \$dev_buffer ),
        undef,
        Math::RiceMath::OutdoorSound::FFI::buffer_pointer( \$out_buffer ),
        Math::RiceMath::OutdoorSound::FFI::buffer_pointer( \$grad_buffer ),
        $detail
    );
    Math::RiceMath::OutdoorSound::FFI::check( $status, $detail );
    my @gradient = unpack "$type*", $grad_buffer;
    my ( @results, %warned );

    for my $row ( 0 .. $rows - 1 ) {
        my ( $value, $std_dev, $note ) = unpack "$type $type L", substr $out_buffer, $row * $width,
            $width;
        my %result;
        my $kind = $note & 255;
        if ( $kind == 2 ) {
            %result = (
                value       => undef,
                std_dev     => undef,
                gradient    => undef,
                unavailable => Math::RiceMath::OutdoorSound::FFI::note_text($kind)
            );
        }
        else {
            %result = (
                value    => $value,
                std_dev  => $std_dev,
                gradient => [ @gradient[ $row * $count .. ( $row + 1 ) * $count - 1 ] ]
            );
        }
        if ( $kind == 1 ) {
            my $position = ( $note >> 8 ) & 255;
            my $label
                = $position >= 1 && $position <= $count ? $names->[ $position - 1 ] : 'corner';
            carp "near_limit: $label" if !$warned{$label}++;
        }
        push @results, \%result;
    }
    if ( !grep { !exists $_->{unavailable} } @results ) {
        Math::RiceMath::OutdoorSound::Error::Unavailable->throw(
            status    => 8,
            kind      => 8,
            kind_name => 'unavailable',
            reason    => $results[0]{unavailable}
        );
    }
    return $complex ? { re => $results[0], im => $results[1] } : $results[0];
}

for my $row (@functions) {
    my ( $base, $c_name, $arguments, $complex ) = @{$row};
    for my $single ( 0, 1 ) {
        my $name = $base . ( $single ? '_f32' : q{} );
        my $function;
        my $context = {
            name      => $name,
            c_name    => $c_name,
            arguments => $arguments,
            single    => $single,
            complex   => $complex
        };
        push @EXPORT_OK, $name;
        ## no critic (TestingAndDebugging::ProhibitNoStrict) -- Install the public API from one fixed table.
        no strict 'refs';
        *{$name} = sub {
            croak "$name expects " . @{$arguments} . ' arguments' if @_ != @{$arguments};
            $function
                //= Math::RiceMath::OutdoorSound::FFI::bind_function(
                $c_name . ( $single ? '_f32' : q{} ),
                $arguments, $single, $complex );
            return propagate_call( $context, \@_ ) if has_record( \@_ );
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

Math::RiceMath::OutdoorSound - Calculate outdoor sound propagation, absorption and screening

=head1 VERSION

Version v0.1.2.

=head1 SYNOPSIS

    use strict;
    use warnings;
    use Math::RiceMath::OutdoorSound qw(
        molar_concentration_water_vapour fresnel_number point_source_level
    );
    printf "molar_concentration_water_vapour: %.6f\n", molar_concentration_water_vapour( 50, 293.15, 101325 );
    printf "fresnel_number: %.6f\n", fresnel_number(0.5, 0.34);
    printf "point_source_level: %.4f\n", point_source_level(100, 1, 50);

=head1 DESCRIPTION

Calculate air absorption, geometric spreading, ground reflection, barrier screening, linear-profile refraction and combined sound levels. This binding calls the verified Rust core through the ricemath-outdoor-sound-capi C shared library via FFI::Platypus. You supply all standard table values, coefficients and band corrections. The library supplies equations. It does not check their physical range of validity.

=head1 INSTALLATION

Use Perl 5.20 or later and FFI::Platypus 2.00 or later. Get the prebuilt ricemath-outdoor-sound-capi shared library from L<https://github.com/ricemath/ricemath-outdoor-sound/releases>. Extract the archive. Install the shared library in a system search path. Alternatively, set C<RICEMATH_OUTDOOR_SOUND_LIB> to its full file path. Then install the Perl module:

    cpanm Math::RiceMath::OutdoorSound

Discovery checks the explicit environment path first. A missing explicit path fails. Otherwise it checks Alien::RiceMath, installed share directories, FFI::CheckLib, system paths, then target/release in a repository checkout. Importing functions does not load the native library. The first numeric call loads it.

=head1 EXPORTS

Nothing is exported by default. Select names from C<@EXPORT_OK>:

    use Math::RiceMath::OutdoorSound qw(fresnel_number fresnel_number_f32);

=head1 FUNCTIONS

The index gives each call's argument order. Points are C<[x, y]> array references. Slices are array references. Complex numbers are C<[re, im]> array references. Use SI units, percent and dB as stated below. Geometry can use one common length unit. Every input number must be finite. Each function throws C<InvalidInput> for a domain failure and C<NoValue> for a non-finite result, unless stated otherwise below. All calls can throw the library errors in L</ERRORS>. A wrong argument count or array shape throws a plain Perl error. Each example assumes that you import the function in use.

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

=head2 saturation_pressure_ratio

Returns a numeric scalar. Saturation pressure divided by 101325 Pa, with no unit. C<temperature> (K): finite and greater than 0. Example: C<my $value = saturation_pressure_ratio(293.15);>.

=head2 saturation_pressure_ratio_f32

Single-precision form of L</saturation_pressure_ratio>. The argument order, domains, return shape and errors are the same. Example: C<saturation_pressure_ratio_f32(293.15)>.

=head2 molar_concentration_water_vapour

Returns a numeric scalar. Water vapour molar concentration, in percent. C<relative_humidity> (%): finite, from 0 to 100 inclusive. C<temperature> (K): finite and greater than 0. C<pressure> (Pa): finite and greater than 0. Example: C<my $value = molar_concentration_water_vapour(50, 293.15, 101325);>.

=head2 molar_concentration_water_vapour_f32

Single-precision form of L</molar_concentration_water_vapour>. The argument order, domains, return shape and errors are the same. Example: C<molar_concentration_water_vapour_f32(50, 293.15, 101325)>.

=head2 relaxation_frequency_oxygen

Returns a numeric scalar. Oxygen relaxation frequency, in Hz. C<molar_concentration> (%): finite and at least 0. C<pressure> (Pa): finite and greater than 0. Example: C<my $value = relaxation_frequency_oxygen(1, 101325);>.

=head2 relaxation_frequency_oxygen_f32

Single-precision form of L</relaxation_frequency_oxygen>. The argument order, domains, return shape and errors are the same. Example: C<relaxation_frequency_oxygen_f32(1, 101325)>.

=head2 relaxation_frequency_nitrogen

Returns a numeric scalar. Nitrogen relaxation frequency, in Hz. C<molar_concentration> (%): finite and at least 0. C<temperature> (K): finite and greater than 0. C<pressure> (Pa): finite and greater than 0. Example: C<my $value = relaxation_frequency_nitrogen(1, 293.15, 101325);>.

=head2 relaxation_frequency_nitrogen_f32

Single-precision form of L</relaxation_frequency_nitrogen>. The argument order, domains, return shape and errors are the same. Example: C<relaxation_frequency_nitrogen_f32(1, 293.15, 101325)>.

=head2 attenuation_coefficient

Returns a numeric scalar. Air attenuation in dB/m; multiply by the path length in m to get loss in dB. C<frequency> (Hz): finite and greater than 0. C<temperature> (K): finite and greater than 0. C<relative_humidity> (%): finite, from 0 to 100 inclusive. C<pressure> (Pa): finite and greater than 0. Example: C<my $value = attenuation_coefficient(1000, 293.15, 50, 101325);>.

=head2 attenuation_coefficient_f32

Single-precision form of L</attenuation_coefficient>. The argument order, domains, return shape and errors are the same. Example: C<attenuation_coefficient_f32(1000, 293.15, 50, 101325)>.

=head2 barrier_path_difference

Returns a numeric scalar. Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit. C<source> (m): each coordinate finite. C<edge> (m): each coordinate finite. C<receiver> (m): each finite, with receiver x greater than source x. Example: C<my $value = barrier_path_difference([0, 0], [1, 1], [2, 0]);>.

=head2 barrier_path_difference_f32

Single-precision form of L</barrier_path_difference>. The argument order, domains, return shape and errors are the same. Example: C<barrier_path_difference_f32([0, 0], [1, 1], [2, 0])>.

=head2 fresnel_number

Returns a numeric scalar. Signed Fresnel number, with no unit; negative values are retained. C<path_difference> (m): any finite value. C<wavelength> (m): finite and greater than 0. Example: C<my $value = fresnel_number(0.5, 0.34);>.

=head2 fresnel_number_f32

Single-precision form of L</fresnel_number>. The argument order, domains, return shape and errors are the same. Example: C<fresnel_number_f32(0.5, 0.34)>.

=head2 barrier_attenuation

Returns a numeric scalar. Barrier attenuation in dB; no upper limit is applied. C<path_difference> (m): any finite value. C<wavelength> (m): finite and greater than 0. C<c2> (no unit): finite and greater than 0. C<c3> (no unit): finite and greater than 0. C<meteorological_factor> (no unit): finite, greater than 0 and at most 1. You supply c2, c3 and the weather factor. Apply any upper limit yourself. NoValue also means that the logarithm argument is not positive. Example: C<my $value = barrier_attenuation(0.5, 0.34, 20, 1, 1);>.

=head2 barrier_attenuation_f32

Single-precision form of L</barrier_attenuation>. The argument order, domains, return shape and errors are the same. Example: C<barrier_attenuation_f32(0.5, 0.34, 20, 1, 1)>.

=head2 kurze_anderson_attenuation

Returns a numeric scalar. Barrier attenuation in dB; the value at zero is 5 dB. C<fresnel_number> (no unit): finite and at least 0. This is the Kurze-Anderson approximation. Negative Fresnel numbers are outside its domain. Example: C<my $value = kurze_anderson_attenuation(2);>.

=head2 kurze_anderson_attenuation_f32

Single-precision form of L</kurze_anderson_attenuation>. The argument order, domains, return shape and errors are the same. Example: C<kurze_anderson_attenuation_f32(2)>.

=head2 receiver_level

Returns a numeric scalar. Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading. C<sound_power_level> (dB re 1 pW): any finite value. C<directivity_correction> (dB): any finite value. C<attenuations> (dB): each entry finite, including negative values; an empty list is valid. Subtracts the sum of losses from power level plus directivity correction. Example: C<my $value = receiver_level(100, 0, [10, 3]);>.

=head2 receiver_level_f32

Single-precision form of L</receiver_level>. The argument order, domains, return shape and errors are the same. Example: C<receiver_level_f32(100, 0, [10, 3])>.

=head2 meteorological_correction

Returns a numeric scalar. Weather correction in dB. C<c0> (dB): finite and at least 0. C<source_height> (m): finite and at least 0. C<receiver_height> (m): finite and at least 0. C<distance> (m): finite and greater than 0. Returns zero when distance is at most ten times the sum of the heights. Example: C<my $value = meteorological_correction(3, 2, 3, 100);>.

=head2 meteorological_correction_f32

Single-precision form of L</meteorological_correction>. The argument order, domains, return shape and errors are the same. Example: C<meteorological_correction_f32(3, 2, 3, 100)>.

=head2 a_weighted_level

Returns a numeric scalar. Combined A-weighted level in dB, with the same reference as the band levels. C<band_levels> (dB): each entry finite. C<a_corrections> (dB): each entry finite and list length equal to band_levels. Use nonempty arrays of equal length. You supply the A corrections. Example: C<my $value = a_weighted_level([60, 65], [-3, 0]);>.

=head2 a_weighted_level_f32

Single-precision form of L</a_weighted_level>. The argument order, domains, return shape and errors are the same. Example: C<a_weighted_level_f32([60, 65], [-3, 0])>.

=head2 ground_attenuation_alternative

Returns a numeric scalar. Ground attenuation in dB, at least 0. C<mean_height> (m): finite and at least 0. C<distance> (m): finite and greater than 0. Example: C<my $value = ground_attenuation_alternative(1, 100);>.

=head2 ground_attenuation_alternative_f32

Single-precision form of L</ground_attenuation_alternative>. The argument order, domains, return shape and errors are the same. Example: C<ground_attenuation_alternative_f32(1, 100)>.

=head2 path_length_difference

Returns a numeric scalar. Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result. C<source_height> (m): finite and at least 0. C<receiver_height> (m): finite and at least 0. C<distance> (m): finite and greater than 0. Example: C<my $value = path_length_difference(1, 2, 20);>.

=head2 path_length_difference_f32

Single-precision form of L</path_length_difference>. The argument order, domains, return shape and errors are the same. Example: C<path_length_difference_f32(1, 2, 20)>.

=head2 specular_cos_angle

Returns a numeric scalar. Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit. C<source_height> (m): finite and at least 0. C<receiver_height> (m): finite and at least 0. C<distance> (m): finite and greater than 0. Example: C<my $value = specular_cos_angle(1, 2, 20);>.

=head2 specular_cos_angle_f32

Single-precision form of L</specular_cos_angle>. The argument order, domains, return shape and errors are the same. Example: C<specular_cos_angle_f32(1, 2, 20)>.

=head2 two_ray_excess_attenuation

Returns a numeric scalar. Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit. C<source_height> (m): finite and at least 0. C<receiver_height> (m): finite and at least 0. C<distance> (m): finite and greater than 0. C<wavenumber> (rad/m): finite and greater than 0. C<reflection> (no unit): each part can be any finite value. NoValue also means exact wave cancellation. Positive attenuation means loss relative to the direct ray. Example: C<my $value = two_ray_excess_attenuation(1, 2, 20, 3, [1, 0]);>.

=head2 two_ray_excess_attenuation_f32

Single-precision form of L</two_ray_excess_attenuation>. The argument order, domains, return shape and errors are the same. Example: C<two_ray_excess_attenuation_f32(1, 2, 20, 3, [1, 0])>.

=head2 delany_bazley_impedance

Returns a C<[re, im]> array reference. Complex normalized ground impedance, with no unit. C<frequency> (Hz): finite and greater than 0. C<flow_resistivity> (Pa s/m^2): finite and greater than 0. Uses the Delany-Bazley model with time convention exp(+i omega t). Its physical validity range is not enforced. Example: C<my $value = delany_bazley_impedance(1000, 20000);>.

=head2 delany_bazley_impedance_f32

Single-precision form of L</delany_bazley_impedance>. The argument order, domains, return shape and errors are the same. Example: C<delany_bazley_impedance_f32(1000, 20000)>.

=head2 plane_wave_reflection_coefficient

Returns a C<[re, im]> array reference. Complex reflection coefficient, with no unit. C<impedance> (no unit): finite real part at least 0 and any finite imaginary part. C<cos_angle> (no unit): finite, from 0 to 1 inclusive. Uses a locally reacting surface and time convention exp(+i omega t). Example: C<my $value = plane_wave_reflection_coefficient([2, -1], 0.5);>.

=head2 plane_wave_reflection_coefficient_f32

Single-precision form of L</plane_wave_reflection_coefficient>. The argument order, domains, return shape and errors are the same. Example: C<plane_wave_reflection_coefficient_f32([2, -1], 0.5)>.

=head2 ray_radius_of_curvature

Returns a numeric scalar. Ray radius in m. C<sound_speed> (m/s): finite and greater than 0. C<gradient> (1/s): any finite value. C<launch_angle> (rad): finite and strictly between -pi/2 and pi/2. NoValue also means that the gradient is zero: the ray is straight. Example: C<my $value = ray_radius_of_curvature(340, 0.1, 0);>.

=head2 ray_radius_of_curvature_f32

Single-precision form of L</ray_radius_of_curvature>. The argument order, domains, return shape and errors are the same. Example: C<ray_radius_of_curvature_f32(340, 0.1, 0)>.

=head2 ray_height

Returns a numeric scalar. Ray height relative to the launch point in m; it can be negative. C<sound_speed> (m/s): finite and greater than 0. C<gradient> (1/s): any finite value. C<launch_angle> (rad): finite and strictly between -pi/2 and pi/2. C<distance> (m): finite and at least 0. NoValue also means that the ray turns vertical before this distance. A zero gradient gives a straight ray. Example: C<my $value = ray_height(340, 0, 0, 100);>.

=head2 ray_height_f32

Single-precision form of L</ray_height>. The argument order, domains, return shape and errors are the same. Example: C<ray_height_f32(340, 0, 0, 100)>.

=head2 shadow_zone_distance

Returns a numeric scalar. Start distance of the shadow zone in m. C<source_height> (m): finite and at least 0. C<receiver_height> (m): finite and at least 0. C<sound_speed> (m/s): finite and greater than 0. C<gradient> (1/s): any finite value. NoValue also means that gradient is zero or positive, or a height is at least sound_speed / (-gradient). Example: C<my $value = shadow_zone_distance(1, 2, 340, -0.1);>.

=head2 shadow_zone_distance_f32

Single-precision form of L</shadow_zone_distance>. The argument order, domains, return shape and errors are the same. Example: C<shadow_zone_distance_f32(1, 2, 340, -0.1)>.

=head2 point_source_level

Returns a numeric scalar. Sound pressure level in dB re 20 micropascals. C<sound_power_level> (dB re 1 pW): any finite value. C<directivity_factor> (no unit): finite and greater than 0. C<distance> (m): finite and greater than 0. Assumes rho c = 400 rayl. Example: C<my $value = point_source_level(100, 1, 50);>.

=head2 point_source_level_f32

Single-precision form of L</point_source_level>. The argument order, domains, return shape and errors are the same. Example: C<point_source_level_f32(100, 1, 50)>.

=head2 divergence_between

Returns a numeric scalar. Spreading loss in dB; negative when the new distance is smaller. C<reference_distance> (m): finite and greater than 0. C<distance> (m): finite and greater than 0. Example: C<my $value = divergence_between(10, 100);>.

=head2 divergence_between_f32

Single-precision form of L</divergence_between>. The argument order, domains, return shape and errors are the same. Example: C<divergence_between_f32(10, 100)>.

=head2 line_source_level

Returns a numeric scalar. Sound pressure level in dB re 20 micropascals. C<sound_power_level> (dB re 1 pW per m): any finite value. C<distance> (m): finite and greater than 0. Uses an incoherent infinite line and rho c = 400 rayl. Example: C<my $value = line_source_level(80, 10);>.

=head2 line_source_level_f32

Single-precision form of L</line_source_level>. The argument order, domains, return shape and errors are the same. Example: C<line_source_level_f32(80, 10)>.

=head2 finite_line_source_level

Returns a numeric scalar. Sound pressure level in dB re 20 micropascals. C<sound_power_level> (dB re 1 pW per m): any finite value. C<distance> (m): finite and greater than 0. C<start> (m): any finite value. C<end> (m): finite and greater than start. Uses an incoherent finite line and rho c = 400 rayl. Example: C<my $value = finite_line_source_level(80, 10, -5, 5);>.

=head2 finite_line_source_level_f32

Single-precision form of L</finite_line_source_level>. The argument order, domains, return shape and errors are the same. Example: C<finite_line_source_level_f32(80, 10, -5, 5)>.

=head1 ERRORS

Failed calls die with subclasses of L<Math::RiceMath::OutdoorSound::Error>. Test the object with C<< $error->isa('Math::RiceMath::OutdoorSound::Error') >>. The prefix for each class below is C<Math::RiceMath::OutdoorSound::Error::>.

=over

=item InvalidInput

An input fails a stated domain check. C<field> names the failing core argument.

=item NoValue

Valid inputs give no finite result or meet a function-specific failure listed above.

=item NullPointer

A required C pointer is null. Normal Perl calls supply these pointers internally.

=item Panic

The native library caught a Rust panic. Report this error.

=item UnknownError

The native library returned an unrecognized error. Report this error.

=item LibraryNotFound

The native library was not found. C<reason> names the searched path and library names. Set C<RICEMATH_OUTDOOR_SOUND_LIB> to a shared-library file.

=back

Read-only methods are C<status> (full C code), C<kind> (decoded kind), C<kind_name>, C<field>, C<reason> and C<position> (zero-based C parameter position, including C length arguments, or C<undef>). Optional numeric methods C<expected>, C<found>, C<index>, C<expected_value> and C<found_value> return C<undef> when absent. LibraryNotFound supplies C<kind_name> and C<reason>; its other fields are absent. C<message> and string conversion give the kind name, field and reason. C<throw> accepts named fields and throws an error object of its invocant class. Wrong argument counts and malformed arrays throw plain Perl errors via Carp.

=head1 NUMBER TYPES AND ACCURACY

Unsuffixed functions pass C double values to the core. C<_f32> functions pass C float values. Perl integers and numeric strings undergo the normal FFI numeric conversion. There is no separate exact-integer or decimal-string API and no exact-integer result guarantee. Values can round when converted to the selected type. Supply numeric values; this binding does not validate string syntax before conversion. Double precision has about 15 decimal digits. Single precision has about 7. The Perl binding repeats no formulas. Results match the C library and Rust core bits for the same converted inputs. All core transcendental math uses libm. Core validation uses independent 60-digit calculations, float64 comparisons and properties. The recorded largest errors are 1.228 eps * scale for f64 and 1.473 for f32. The fixture limit is 16 eps * scale. Scale includes result size and input sensitivity. These checks compare code with equations, not with measurements.

=head1 SEE ALSO

L<Math::RiceMath::OutdoorSound::Error>, L<Math::RiceMath::OutdoorSound::FFI>, L<Math::RiceMath>, L<https://github.com/ricemath/ricemath-outdoor-sound/blob/HEAD/docs/perl.md>, L<https://ricemath.com/>.

=head1 SUPPORT

Report problems at L<https://github.com/ricemath/ricemath-outdoor-sound/issues>. See L<https://metacpan.org/pod/Math::RiceMath::OutdoorSound> for the published POD.

=head1 AUTHOR

Kevin J. Rice E<lt>info@ricemath.comE<gt>.

=head1 COPYRIGHT AND LICENSE

Copyright (c) 2026 Kevin J. Rice. Licensed under MIT. See the distribution LICENSE. L<https://justanyone.com> is the author's home page.

=cut
