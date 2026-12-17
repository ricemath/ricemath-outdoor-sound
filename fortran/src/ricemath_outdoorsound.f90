!> Outdoor sound propagation: a Fortran binding of the C library ricemath-outdoor-sound.
!> Every calculation exists for real64 and real32 (c_double and c_float).
!> A call never stops the program: read `status`. The result changes only on success.
module ricemath_outdoorsound
    use, intrinsic :: iso_c_binding, only: c_char, c_double, c_double_complex, c_float, &
        c_float_complex, c_int32_t, c_int64_t, c_uint32_t, c_size_t, c_ptr, c_null_char, &
        c_f_pointer
    implicit none
    private

    public :: outdoorsound_status, version, error_kind, error_kind_name
    public :: saturation_pressure_ratio
    public :: molar_concentration_water_vapour
    public :: relaxation_frequency_oxygen
    public :: relaxation_frequency_nitrogen
    public :: attenuation_coefficient
    public :: barrier_path_difference
    public :: fresnel_number
    public :: barrier_attenuation
    public :: kurze_anderson_attenuation
    public :: receiver_level
    public :: meteorological_correction
    public :: a_weighted_level
    public :: ground_attenuation_alternative
    public :: path_length_difference
    public :: specular_cos_angle
    public :: two_ray_excess_attenuation
    public :: delany_bazley_impedance
    public :: plane_wave_reflection_coefficient
    public :: ray_radius_of_curvature
    public :: ray_height
    public :: shadow_zone_distance
    public :: point_source_level
    public :: divergence_between
    public :: line_source_level
    public :: finite_line_source_level

    !> Error kinds, the values of status%kind.
    integer, parameter, public :: OUTDOORSOUND_OK = 0
    integer, parameter, public :: OUTDOORSOUND_INVALID_INPUT = 1
    integer, parameter, public :: OUTDOORSOUND_NO_VALUE = 2
    integer, parameter, public :: OUTDOORSOUND_NULL_POINTER = 3
    integer, parameter, public :: OUTDOORSOUND_PANIC = 4
    integer, parameter, public :: OUTDOORSOUND_UNKNOWN_ERROR = 5

    !> What happened in a call.
    type :: outdoorsound_status
        !> The full code of the C library; zero means success.
        integer :: code = OUTDOORSOUND_OK
        !> One of the OUTDOORSOUND_ error kinds.
        integer :: kind = OUTDOORSOUND_OK
        !> Position of the rejected input, counted from 1 in the C argument list; 0 if unknown.
        integer :: position = 0
        !> Name of the rejected input, or blank.
        character(len=32) :: field = ''
        !> Why the call failed, or blank.
        character(len=128) :: reason = ''
        !> Each has_ flag tells whether the number beside it is set.
        logical :: has_expected = .false., has_found = .false., has_index = .false.
        logical :: has_expected_value = .false., has_found_value = .false.
        integer(c_int64_t) :: expected = 0, found = 0, index = 0
        real(c_double) :: expected_value = 0, found_value = 0
    contains
        procedure :: ok => status_ok
    end type outdoorsound_status

    ! The layout of rm_outdoorsound_error_detail.
    type, bind(c) :: c_detail
        integer(c_int32_t) :: code = 0
        integer(c_uint32_t) :: set = 0
        integer(c_int64_t) :: expected = 0, found = 0, index = 0
        real(c_double) :: expected_value = 0, found_value = 0
        character(kind=c_char) :: field(32) = c_null_char
        character(kind=c_char) :: reason(128) = c_null_char
    end type c_detail

    interface saturation_pressure_ratio
        module procedure saturation_pressure_ratio_r64, saturation_pressure_ratio_r32
    end interface
    interface molar_concentration_water_vapour
        module procedure molar_concentration_water_vapour_r64, molar_concentration_water_vapour_r32
    end interface
    interface relaxation_frequency_oxygen
        module procedure relaxation_frequency_oxygen_r64, relaxation_frequency_oxygen_r32
    end interface
    interface relaxation_frequency_nitrogen
        module procedure relaxation_frequency_nitrogen_r64, relaxation_frequency_nitrogen_r32
    end interface
    interface attenuation_coefficient
        module procedure attenuation_coefficient_r64, attenuation_coefficient_r32
    end interface
    interface barrier_path_difference
        module procedure barrier_path_difference_r64, barrier_path_difference_r32
    end interface
    interface fresnel_number
        module procedure fresnel_number_r64, fresnel_number_r32
    end interface
    interface barrier_attenuation
        module procedure barrier_attenuation_r64, barrier_attenuation_r32
    end interface
    interface kurze_anderson_attenuation
        module procedure kurze_anderson_attenuation_r64, kurze_anderson_attenuation_r32
    end interface
    interface receiver_level
        module procedure receiver_level_r64, receiver_level_r32
    end interface
    interface meteorological_correction
        module procedure meteorological_correction_r64, meteorological_correction_r32
    end interface
    interface a_weighted_level
        module procedure a_weighted_level_r64, a_weighted_level_r32
    end interface
    interface ground_attenuation_alternative
        module procedure ground_attenuation_alternative_r64, ground_attenuation_alternative_r32
    end interface
    interface path_length_difference
        module procedure path_length_difference_r64, path_length_difference_r32
    end interface
    interface specular_cos_angle
        module procedure specular_cos_angle_r64, specular_cos_angle_r32
    end interface
    interface two_ray_excess_attenuation
        module procedure two_ray_excess_attenuation_r64, two_ray_excess_attenuation_r32
    end interface
    interface delany_bazley_impedance
        module procedure delany_bazley_impedance_r64, delany_bazley_impedance_r32
    end interface
    interface plane_wave_reflection_coefficient
        module procedure plane_wave_reflection_coefficient_r64, plane_wave_reflection_coefficient_r32
    end interface
    interface ray_radius_of_curvature
        module procedure ray_radius_of_curvature_r64, ray_radius_of_curvature_r32
    end interface
    interface ray_height
        module procedure ray_height_r64, ray_height_r32
    end interface
    interface shadow_zone_distance
        module procedure shadow_zone_distance_r64, shadow_zone_distance_r32
    end interface
    interface point_source_level
        module procedure point_source_level_r64, point_source_level_r32
    end interface
    interface divergence_between
        module procedure divergence_between_r64, divergence_between_r32
    end interface
    interface line_source_level
        module procedure line_source_level_r64, line_source_level_r32
    end interface
    interface finite_line_source_level
        module procedure finite_line_source_level_r64, finite_line_source_level_r32
    end interface

    interface
        integer(c_int32_t) function c_error_kind(code) bind(c, name="rm_outdoorsound_error_kind")
            import
            integer(c_int32_t), value :: code
        end function c_error_kind
        type(c_ptr) function c_error_kind_name(code) &
            bind(c, name="rm_outdoorsound_error_kind_name")
            import
            integer(c_int32_t), value :: code
        end function c_error_kind_name
        type(c_ptr) function c_version() bind(c, name="rm_outdoorsound_version")
            import
        end function c_version
        integer(c_int32_t) function c_saturation_pressure_ratio_r64(temperature, out, detail) &
            bind(c, name="rm_outdoorsound_saturation_pressure_ratio")
            import
            real(c_double), value :: temperature
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_saturation_pressure_ratio_r64
        integer(c_int32_t) function c_saturation_pressure_ratio_r32(temperature, out, detail) &
            bind(c, name="rm_outdoorsound_saturation_pressure_ratio_f32")
            import
            real(c_float), value :: temperature
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_saturation_pressure_ratio_r32
        integer(c_int32_t) function c_molar_concentration_water_vapour_r64(relative_humidity, &
            temperature, pressure, out, detail) &
            bind(c, name="rm_outdoorsound_molar_concentration_water_vapour")
            import
            real(c_double), value :: relative_humidity
            real(c_double), value :: temperature
            real(c_double), value :: pressure
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_molar_concentration_water_vapour_r64
        integer(c_int32_t) function c_molar_concentration_water_vapour_r32(relative_humidity, &
            temperature, pressure, out, detail) &
            bind(c, name="rm_outdoorsound_molar_concentration_water_vapour_f32")
            import
            real(c_float), value :: relative_humidity
            real(c_float), value :: temperature
            real(c_float), value :: pressure
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_molar_concentration_water_vapour_r32
        integer(c_int32_t) function c_relaxation_frequency_oxygen_r64(molar_concentration, &
            pressure, out, detail) &
            bind(c, name="rm_outdoorsound_relaxation_frequency_oxygen")
            import
            real(c_double), value :: molar_concentration
            real(c_double), value :: pressure
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_relaxation_frequency_oxygen_r64
        integer(c_int32_t) function c_relaxation_frequency_oxygen_r32(molar_concentration, &
            pressure, out, detail) &
            bind(c, name="rm_outdoorsound_relaxation_frequency_oxygen_f32")
            import
            real(c_float), value :: molar_concentration
            real(c_float), value :: pressure
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_relaxation_frequency_oxygen_r32
        integer(c_int32_t) function c_relaxation_frequency_nitrogen_r64(molar_concentration, &
            temperature, pressure, out, detail) &
            bind(c, name="rm_outdoorsound_relaxation_frequency_nitrogen")
            import
            real(c_double), value :: molar_concentration
            real(c_double), value :: temperature
            real(c_double), value :: pressure
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_relaxation_frequency_nitrogen_r64
        integer(c_int32_t) function c_relaxation_frequency_nitrogen_r32(molar_concentration, &
            temperature, pressure, out, detail) &
            bind(c, name="rm_outdoorsound_relaxation_frequency_nitrogen_f32")
            import
            real(c_float), value :: molar_concentration
            real(c_float), value :: temperature
            real(c_float), value :: pressure
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_relaxation_frequency_nitrogen_r32
        integer(c_int32_t) function c_attenuation_coefficient_r64(frequency, temperature, &
            relative_humidity, pressure, out, detail) &
            bind(c, name="rm_outdoorsound_attenuation_coefficient")
            import
            real(c_double), value :: frequency
            real(c_double), value :: temperature
            real(c_double), value :: relative_humidity
            real(c_double), value :: pressure
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_attenuation_coefficient_r64
        integer(c_int32_t) function c_attenuation_coefficient_r32(frequency, temperature, &
            relative_humidity, pressure, out, detail) &
            bind(c, name="rm_outdoorsound_attenuation_coefficient_f32")
            import
            real(c_float), value :: frequency
            real(c_float), value :: temperature
            real(c_float), value :: relative_humidity
            real(c_float), value :: pressure
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_attenuation_coefficient_r32
        integer(c_int32_t) function c_barrier_path_difference_r64(source, edge, receiver, out, &
            detail) &
            bind(c, name="rm_outdoorsound_barrier_path_difference")
            import
            real(c_double), intent(in) :: source(2)
            real(c_double), intent(in) :: edge(2)
            real(c_double), intent(in) :: receiver(2)
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_barrier_path_difference_r64
        integer(c_int32_t) function c_barrier_path_difference_r32(source, edge, receiver, out, &
            detail) &
            bind(c, name="rm_outdoorsound_barrier_path_difference_f32")
            import
            real(c_float), intent(in) :: source(2)
            real(c_float), intent(in) :: edge(2)
            real(c_float), intent(in) :: receiver(2)
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_barrier_path_difference_r32
        integer(c_int32_t) function c_fresnel_number_r64(path_difference, wavelength, out, detail) &
            bind(c, name="rm_outdoorsound_fresnel_number")
            import
            real(c_double), value :: path_difference
            real(c_double), value :: wavelength
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_fresnel_number_r64
        integer(c_int32_t) function c_fresnel_number_r32(path_difference, wavelength, out, detail) &
            bind(c, name="rm_outdoorsound_fresnel_number_f32")
            import
            real(c_float), value :: path_difference
            real(c_float), value :: wavelength
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_fresnel_number_r32
        integer(c_int32_t) function c_barrier_attenuation_r64(path_difference, wavelength, c2, &
            c3, meteorological_factor, out, detail) &
            bind(c, name="rm_outdoorsound_barrier_attenuation")
            import
            real(c_double), value :: path_difference
            real(c_double), value :: wavelength
            real(c_double), value :: c2
            real(c_double), value :: c3
            real(c_double), value :: meteorological_factor
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_barrier_attenuation_r64
        integer(c_int32_t) function c_barrier_attenuation_r32(path_difference, wavelength, c2, &
            c3, meteorological_factor, out, detail) &
            bind(c, name="rm_outdoorsound_barrier_attenuation_f32")
            import
            real(c_float), value :: path_difference
            real(c_float), value :: wavelength
            real(c_float), value :: c2
            real(c_float), value :: c3
            real(c_float), value :: meteorological_factor
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_barrier_attenuation_r32
        integer(c_int32_t) function c_kurze_anderson_attenuation_r64(fresnel_number, out, detail) &
            bind(c, name="rm_outdoorsound_kurze_anderson_attenuation")
            import
            real(c_double), value :: fresnel_number
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_kurze_anderson_attenuation_r64
        integer(c_int32_t) function c_kurze_anderson_attenuation_r32(fresnel_number, out, detail) &
            bind(c, name="rm_outdoorsound_kurze_anderson_attenuation_f32")
            import
            real(c_float), value :: fresnel_number
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_kurze_anderson_attenuation_r32
        integer(c_int32_t) function c_receiver_level_r64(sound_power_level, &
            directivity_correction, attenuations, attenuations_len, out, detail) &
            bind(c, name="rm_outdoorsound_receiver_level")
            import
            real(c_double), value :: sound_power_level
            real(c_double), value :: directivity_correction
            real(c_double), intent(in) :: attenuations(*)
            integer(c_size_t), value :: attenuations_len
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_receiver_level_r64
        integer(c_int32_t) function c_receiver_level_r32(sound_power_level, &
            directivity_correction, attenuations, attenuations_len, out, detail) &
            bind(c, name="rm_outdoorsound_receiver_level_f32")
            import
            real(c_float), value :: sound_power_level
            real(c_float), value :: directivity_correction
            real(c_float), intent(in) :: attenuations(*)
            integer(c_size_t), value :: attenuations_len
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_receiver_level_r32
        integer(c_int32_t) function c_meteorological_correction_r64(c0, source_height, &
            receiver_height, distance, out, detail) &
            bind(c, name="rm_outdoorsound_meteorological_correction")
            import
            real(c_double), value :: c0
            real(c_double), value :: source_height
            real(c_double), value :: receiver_height
            real(c_double), value :: distance
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_meteorological_correction_r64
        integer(c_int32_t) function c_meteorological_correction_r32(c0, source_height, &
            receiver_height, distance, out, detail) &
            bind(c, name="rm_outdoorsound_meteorological_correction_f32")
            import
            real(c_float), value :: c0
            real(c_float), value :: source_height
            real(c_float), value :: receiver_height
            real(c_float), value :: distance
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_meteorological_correction_r32
        integer(c_int32_t) function c_a_weighted_level_r64(band_levels, band_levels_len, &
            a_corrections, a_corrections_len, out, detail) &
            bind(c, name="rm_outdoorsound_a_weighted_level")
            import
            real(c_double), intent(in) :: band_levels(*)
            integer(c_size_t), value :: band_levels_len
            real(c_double), intent(in) :: a_corrections(*)
            integer(c_size_t), value :: a_corrections_len
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_a_weighted_level_r64
        integer(c_int32_t) function c_a_weighted_level_r32(band_levels, band_levels_len, &
            a_corrections, a_corrections_len, out, detail) &
            bind(c, name="rm_outdoorsound_a_weighted_level_f32")
            import
            real(c_float), intent(in) :: band_levels(*)
            integer(c_size_t), value :: band_levels_len
            real(c_float), intent(in) :: a_corrections(*)
            integer(c_size_t), value :: a_corrections_len
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_a_weighted_level_r32
        integer(c_int32_t) function c_ground_attenuation_alternative_r64(mean_height, distance, &
            out, detail) &
            bind(c, name="rm_outdoorsound_ground_attenuation_alternative")
            import
            real(c_double), value :: mean_height
            real(c_double), value :: distance
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_ground_attenuation_alternative_r64
        integer(c_int32_t) function c_ground_attenuation_alternative_r32(mean_height, distance, &
            out, detail) &
            bind(c, name="rm_outdoorsound_ground_attenuation_alternative_f32")
            import
            real(c_float), value :: mean_height
            real(c_float), value :: distance
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_ground_attenuation_alternative_r32
        integer(c_int32_t) function c_path_length_difference_r64(source_height, receiver_height, &
            distance, out, detail) &
            bind(c, name="rm_outdoorsound_path_length_difference")
            import
            real(c_double), value :: source_height
            real(c_double), value :: receiver_height
            real(c_double), value :: distance
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_path_length_difference_r64
        integer(c_int32_t) function c_path_length_difference_r32(source_height, receiver_height, &
            distance, out, detail) &
            bind(c, name="rm_outdoorsound_path_length_difference_f32")
            import
            real(c_float), value :: source_height
            real(c_float), value :: receiver_height
            real(c_float), value :: distance
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_path_length_difference_r32
        integer(c_int32_t) function c_specular_cos_angle_r64(source_height, receiver_height, &
            distance, out, detail) &
            bind(c, name="rm_outdoorsound_specular_cos_angle")
            import
            real(c_double), value :: source_height
            real(c_double), value :: receiver_height
            real(c_double), value :: distance
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_specular_cos_angle_r64
        integer(c_int32_t) function c_specular_cos_angle_r32(source_height, receiver_height, &
            distance, out, detail) &
            bind(c, name="rm_outdoorsound_specular_cos_angle_f32")
            import
            real(c_float), value :: source_height
            real(c_float), value :: receiver_height
            real(c_float), value :: distance
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_specular_cos_angle_r32
        integer(c_int32_t) function c_two_ray_excess_attenuation_r64(source_height, &
            receiver_height, distance, wavenumber, reflection, out, detail) &
            bind(c, name="rm_outdoorsound_two_ray_excess_attenuation")
            import
            real(c_double), value :: source_height
            real(c_double), value :: receiver_height
            real(c_double), value :: distance
            real(c_double), value :: wavenumber
            real(c_double), intent(in) :: reflection(2)
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_two_ray_excess_attenuation_r64
        integer(c_int32_t) function c_two_ray_excess_attenuation_r32(source_height, &
            receiver_height, distance, wavenumber, reflection, out, detail) &
            bind(c, name="rm_outdoorsound_two_ray_excess_attenuation_f32")
            import
            real(c_float), value :: source_height
            real(c_float), value :: receiver_height
            real(c_float), value :: distance
            real(c_float), value :: wavenumber
            real(c_float), intent(in) :: reflection(2)
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_two_ray_excess_attenuation_r32
        integer(c_int32_t) function c_delany_bazley_impedance_r64(frequency, flow_resistivity, &
            out, detail) &
            bind(c, name="rm_outdoorsound_delany_bazley_impedance")
            import
            real(c_double), value :: frequency
            real(c_double), value :: flow_resistivity
            complex(c_double_complex), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_delany_bazley_impedance_r64
        integer(c_int32_t) function c_delany_bazley_impedance_r32(frequency, flow_resistivity, &
            out, detail) &
            bind(c, name="rm_outdoorsound_delany_bazley_impedance_f32")
            import
            real(c_float), value :: frequency
            real(c_float), value :: flow_resistivity
            complex(c_float_complex), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_delany_bazley_impedance_r32
        integer(c_int32_t) function c_plane_wave_reflection_coefficient_r64(impedance, cos_angle, &
            out, detail) &
            bind(c, name="rm_outdoorsound_plane_wave_reflection_coefficient")
            import
            real(c_double), intent(in) :: impedance(2)
            real(c_double), value :: cos_angle
            complex(c_double_complex), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_plane_wave_reflection_coefficient_r64
        integer(c_int32_t) function c_plane_wave_reflection_coefficient_r32(impedance, cos_angle, &
            out, detail) &
            bind(c, name="rm_outdoorsound_plane_wave_reflection_coefficient_f32")
            import
            real(c_float), intent(in) :: impedance(2)
            real(c_float), value :: cos_angle
            complex(c_float_complex), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_plane_wave_reflection_coefficient_r32
        integer(c_int32_t) function c_ray_radius_of_curvature_r64(sound_speed, gradient, &
            launch_angle, out, detail) &
            bind(c, name="rm_outdoorsound_ray_radius_of_curvature")
            import
            real(c_double), value :: sound_speed
            real(c_double), value :: gradient
            real(c_double), value :: launch_angle
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_ray_radius_of_curvature_r64
        integer(c_int32_t) function c_ray_radius_of_curvature_r32(sound_speed, gradient, &
            launch_angle, out, detail) &
            bind(c, name="rm_outdoorsound_ray_radius_of_curvature_f32")
            import
            real(c_float), value :: sound_speed
            real(c_float), value :: gradient
            real(c_float), value :: launch_angle
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_ray_radius_of_curvature_r32
        integer(c_int32_t) function c_ray_height_r64(sound_speed, gradient, launch_angle, &
            distance, out, detail) &
            bind(c, name="rm_outdoorsound_ray_height")
            import
            real(c_double), value :: sound_speed
            real(c_double), value :: gradient
            real(c_double), value :: launch_angle
            real(c_double), value :: distance
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_ray_height_r64
        integer(c_int32_t) function c_ray_height_r32(sound_speed, gradient, launch_angle, &
            distance, out, detail) &
            bind(c, name="rm_outdoorsound_ray_height_f32")
            import
            real(c_float), value :: sound_speed
            real(c_float), value :: gradient
            real(c_float), value :: launch_angle
            real(c_float), value :: distance
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_ray_height_r32
        integer(c_int32_t) function c_shadow_zone_distance_r64(source_height, receiver_height, &
            sound_speed, gradient, out, detail) &
            bind(c, name="rm_outdoorsound_shadow_zone_distance")
            import
            real(c_double), value :: source_height
            real(c_double), value :: receiver_height
            real(c_double), value :: sound_speed
            real(c_double), value :: gradient
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_shadow_zone_distance_r64
        integer(c_int32_t) function c_shadow_zone_distance_r32(source_height, receiver_height, &
            sound_speed, gradient, out, detail) &
            bind(c, name="rm_outdoorsound_shadow_zone_distance_f32")
            import
            real(c_float), value :: source_height
            real(c_float), value :: receiver_height
            real(c_float), value :: sound_speed
            real(c_float), value :: gradient
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_shadow_zone_distance_r32
        integer(c_int32_t) function c_point_source_level_r64(sound_power_level, &
            directivity_factor, distance, out, detail) &
            bind(c, name="rm_outdoorsound_point_source_level")
            import
            real(c_double), value :: sound_power_level
            real(c_double), value :: directivity_factor
            real(c_double), value :: distance
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_point_source_level_r64
        integer(c_int32_t) function c_point_source_level_r32(sound_power_level, &
            directivity_factor, distance, out, detail) &
            bind(c, name="rm_outdoorsound_point_source_level_f32")
            import
            real(c_float), value :: sound_power_level
            real(c_float), value :: directivity_factor
            real(c_float), value :: distance
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_point_source_level_r32
        integer(c_int32_t) function c_divergence_between_r64(reference_distance, distance, out, &
            detail) &
            bind(c, name="rm_outdoorsound_divergence_between")
            import
            real(c_double), value :: reference_distance
            real(c_double), value :: distance
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_divergence_between_r64
        integer(c_int32_t) function c_divergence_between_r32(reference_distance, distance, out, &
            detail) &
            bind(c, name="rm_outdoorsound_divergence_between_f32")
            import
            real(c_float), value :: reference_distance
            real(c_float), value :: distance
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_divergence_between_r32
        integer(c_int32_t) function c_line_source_level_r64(sound_power_level, distance, out, &
            detail) &
            bind(c, name="rm_outdoorsound_line_source_level")
            import
            real(c_double), value :: sound_power_level
            real(c_double), value :: distance
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_line_source_level_r64
        integer(c_int32_t) function c_line_source_level_r32(sound_power_level, distance, out, &
            detail) &
            bind(c, name="rm_outdoorsound_line_source_level_f32")
            import
            real(c_float), value :: sound_power_level
            real(c_float), value :: distance
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_line_source_level_r32
        integer(c_int32_t) function c_finite_line_source_level_r64(sound_power_level, distance, &
            start, end, out, detail) &
            bind(c, name="rm_outdoorsound_finite_line_source_level")
            import
            real(c_double), value :: sound_power_level
            real(c_double), value :: distance
            real(c_double), value :: start
            real(c_double), value :: end
            real(c_double), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_finite_line_source_level_r64
        integer(c_int32_t) function c_finite_line_source_level_r32(sound_power_level, distance, &
            start, end, out, detail) &
            bind(c, name="rm_outdoorsound_finite_line_source_level_f32")
            import
            real(c_float), value :: sound_power_level
            real(c_float), value :: distance
            real(c_float), value :: start
            real(c_float), value :: end
            real(c_float), intent(inout) :: out
            type(c_detail), intent(inout) :: detail
        end function c_finite_line_source_level_r32
    end interface

contains

    !> True when the call succeeded.
    pure logical function status_ok(self)
        class(outdoorsound_status), intent(in) :: self
        status_ok = self%code == OUTDOORSOUND_OK
    end function status_ok

    !> The error kind held in a full code.
    integer function error_kind(code)
        integer, intent(in) :: code
        error_kind = int(c_error_kind(int(code, c_int32_t)))
    end function error_kind

    !> The name of the error kind of a code.
    function error_kind_name(code) result(name)
        integer, intent(in) :: code
        character(len=:), allocatable :: name
        name = c_text(c_error_kind_name(int(code, c_int32_t)))
    end function error_kind_name

    !> The version of the C library in use.
    function version() result(text)
        character(len=:), allocatable :: text
        text = c_text(c_version())
    end function version

    ! Copy a short, zero-terminated static text of the library.
    function c_text(pointer) result(text)
        type(c_ptr), intent(in) :: pointer
        character(len=:), allocatable :: text
        character(kind=c_char), pointer :: chars(:)
        integer :: i
        call c_f_pointer(pointer, chars, [64])
        text = ''
        do i = 1, size(chars)
            if (chars(i) == c_null_char) exit
            text = text // chars(i)
        end do
    end function c_text

    subroutine copy_text(chars, text)
        character(kind=c_char), intent(in) :: chars(:)
        character(len=*), intent(out) :: text
        integer :: i
        text = ''
        do i = 1, min(size(chars), len(text))
            if (chars(i) == c_null_char) exit
            text(i:i) = chars(i)
        end do
    end subroutine copy_text

    subroutine set_status(code, detail, status)
        integer(c_int32_t), intent(in) :: code
        type(c_detail), intent(in) :: detail
        type(outdoorsound_status), intent(inout) :: status
        if (code == OUTDOORSOUND_OK) return
        status%code = int(code)
        status%kind = error_kind(status%code)
        status%position = status%code / 256
        call copy_text(detail%field, status%field)
        call copy_text(detail%reason, status%reason)
        status%has_expected = iand(detail%set, 1_c_uint32_t) /= 0
        status%has_found = iand(detail%set, 2_c_uint32_t) /= 0
        status%has_index = iand(detail%set, 4_c_uint32_t) /= 0
        status%has_expected_value = iand(detail%set, 8_c_uint32_t) /= 0
        status%has_found_value = iand(detail%set, 16_c_uint32_t) /= 0
        status%expected = detail%expected
        status%found = detail%found
        status%index = detail%index
        status%expected_value = detail%expected_value
        status%found_value = detail%found_value
    end subroutine set_status

    !> Saturation pressure ratio at temperature in kelvin.
    subroutine saturation_pressure_ratio_r64(temperature, out, status)
        real(c_double), intent(in) :: temperature
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_saturation_pressure_ratio_r64(temperature, out, detail)
        call set_status(code, detail, status)
    end subroutine saturation_pressure_ratio_r64

    !> Saturation pressure ratio at temperature in kelvin.
    subroutine saturation_pressure_ratio_r32(temperature, out, status)
        real(c_float), intent(in) :: temperature
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_saturation_pressure_ratio_r32(temperature, out, detail)
        call set_status(code, detail, status)
    end subroutine saturation_pressure_ratio_r32

    !> Water vapour molar concentration in percent.
    subroutine molar_concentration_water_vapour_r64(relative_humidity, temperature, pressure, &
        out, status)
        real(c_double), intent(in) :: relative_humidity
        real(c_double), intent(in) :: temperature
        real(c_double), intent(in) :: pressure
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_molar_concentration_water_vapour_r64(relative_humidity, temperature, pressure, &
            out, detail)
        call set_status(code, detail, status)
    end subroutine molar_concentration_water_vapour_r64

    !> Water vapour molar concentration in percent.
    subroutine molar_concentration_water_vapour_r32(relative_humidity, temperature, pressure, &
        out, status)
        real(c_float), intent(in) :: relative_humidity
        real(c_float), intent(in) :: temperature
        real(c_float), intent(in) :: pressure
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_molar_concentration_water_vapour_r32(relative_humidity, temperature, pressure, &
            out, detail)
        call set_status(code, detail, status)
    end subroutine molar_concentration_water_vapour_r32

    !> Oxygen relaxation frequency in hertz.
    subroutine relaxation_frequency_oxygen_r64(molar_concentration, pressure, out, status)
        real(c_double), intent(in) :: molar_concentration
        real(c_double), intent(in) :: pressure
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_relaxation_frequency_oxygen_r64(molar_concentration, pressure, out, detail)
        call set_status(code, detail, status)
    end subroutine relaxation_frequency_oxygen_r64

    !> Oxygen relaxation frequency in hertz.
    subroutine relaxation_frequency_oxygen_r32(molar_concentration, pressure, out, status)
        real(c_float), intent(in) :: molar_concentration
        real(c_float), intent(in) :: pressure
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_relaxation_frequency_oxygen_r32(molar_concentration, pressure, out, detail)
        call set_status(code, detail, status)
    end subroutine relaxation_frequency_oxygen_r32

    !> Nitrogen relaxation frequency in hertz.
    subroutine relaxation_frequency_nitrogen_r64(molar_concentration, temperature, pressure, out, &
        status)
        real(c_double), intent(in) :: molar_concentration
        real(c_double), intent(in) :: temperature
        real(c_double), intent(in) :: pressure
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_relaxation_frequency_nitrogen_r64(molar_concentration, temperature, pressure, &
            out, detail)
        call set_status(code, detail, status)
    end subroutine relaxation_frequency_nitrogen_r64

    !> Nitrogen relaxation frequency in hertz.
    subroutine relaxation_frequency_nitrogen_r32(molar_concentration, temperature, pressure, out, &
        status)
        real(c_float), intent(in) :: molar_concentration
        real(c_float), intent(in) :: temperature
        real(c_float), intent(in) :: pressure
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_relaxation_frequency_nitrogen_r32(molar_concentration, temperature, pressure, &
            out, detail)
        call set_status(code, detail, status)
    end subroutine relaxation_frequency_nitrogen_r32

    !> Atmospheric attenuation coefficient in dB/m.
    subroutine attenuation_coefficient_r64(frequency, temperature, relative_humidity, pressure, &
        out, status)
        real(c_double), intent(in) :: frequency
        real(c_double), intent(in) :: temperature
        real(c_double), intent(in) :: relative_humidity
        real(c_double), intent(in) :: pressure
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_attenuation_coefficient_r64(frequency, temperature, relative_humidity, pressure, &
            out, detail)
        call set_status(code, detail, status)
    end subroutine attenuation_coefficient_r64

    !> Atmospheric attenuation coefficient in dB/m.
    subroutine attenuation_coefficient_r32(frequency, temperature, relative_humidity, pressure, &
        out, status)
        real(c_float), intent(in) :: frequency
        real(c_float), intent(in) :: temperature
        real(c_float), intent(in) :: relative_humidity
        real(c_float), intent(in) :: pressure
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_attenuation_coefficient_r32(frequency, temperature, relative_humidity, pressure, &
            out, detail)
        call set_status(code, detail, status)
    end subroutine attenuation_coefficient_r32

    !> Signed path difference over a thin barrier edge.
    subroutine barrier_path_difference_r64(source, edge, receiver, out, status)
        real(c_double), intent(in) :: source(2)
        real(c_double), intent(in) :: edge(2)
        real(c_double), intent(in) :: receiver(2)
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_barrier_path_difference_r64(source, edge, receiver, out, detail)
        call set_status(code, detail, status)
    end subroutine barrier_path_difference_r64

    !> Signed path difference over a thin barrier edge.
    subroutine barrier_path_difference_r32(source, edge, receiver, out, status)
        real(c_float), intent(in) :: source(2)
        real(c_float), intent(in) :: edge(2)
        real(c_float), intent(in) :: receiver(2)
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_barrier_path_difference_r32(source, edge, receiver, out, detail)
        call set_status(code, detail, status)
    end subroutine barrier_path_difference_r32

    !> Dimensionless Fresnel number.
    subroutine fresnel_number_r64(path_difference, wavelength, out, status)
        real(c_double), intent(in) :: path_difference
        real(c_double), intent(in) :: wavelength
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_fresnel_number_r64(path_difference, wavelength, out, detail)
        call set_status(code, detail, status)
    end subroutine fresnel_number_r64

    !> Dimensionless Fresnel number.
    subroutine fresnel_number_r32(path_difference, wavelength, out, status)
        real(c_float), intent(in) :: path_difference
        real(c_float), intent(in) :: wavelength
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_fresnel_number_r32(path_difference, wavelength, out, detail)
        call set_status(code, detail, status)
    end subroutine fresnel_number_r32

    !> Barrier attenuation with caller coefficients in decibels.
    subroutine barrier_attenuation_r64(path_difference, wavelength, c2, c3, &
        meteorological_factor, out, status)
        real(c_double), intent(in) :: path_difference
        real(c_double), intent(in) :: wavelength
        real(c_double), intent(in) :: c2
        real(c_double), intent(in) :: c3
        real(c_double), intent(in) :: meteorological_factor
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_barrier_attenuation_r64(path_difference, wavelength, c2, c3, &
            meteorological_factor, out, detail)
        call set_status(code, detail, status)
    end subroutine barrier_attenuation_r64

    !> Barrier attenuation with caller coefficients in decibels.
    subroutine barrier_attenuation_r32(path_difference, wavelength, c2, c3, &
        meteorological_factor, out, status)
        real(c_float), intent(in) :: path_difference
        real(c_float), intent(in) :: wavelength
        real(c_float), intent(in) :: c2
        real(c_float), intent(in) :: c3
        real(c_float), intent(in) :: meteorological_factor
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_barrier_attenuation_r32(path_difference, wavelength, c2, c3, &
            meteorological_factor, out, detail)
        call set_status(code, detail, status)
    end subroutine barrier_attenuation_r32

    !> Kurze-Anderson attenuation in decibels.
    subroutine kurze_anderson_attenuation_r64(fresnel_number, out, status)
        real(c_double), intent(in) :: fresnel_number
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_kurze_anderson_attenuation_r64(fresnel_number, out, detail)
        call set_status(code, detail, status)
    end subroutine kurze_anderson_attenuation_r64

    !> Kurze-Anderson attenuation in decibels.
    subroutine kurze_anderson_attenuation_r32(fresnel_number, out, status)
        real(c_float), intent(in) :: fresnel_number
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_kurze_anderson_attenuation_r32(fresnel_number, out, detail)
        call set_status(code, detail, status)
    end subroutine kurze_anderson_attenuation_r32

    !> Receiver level in decibels.
    subroutine receiver_level_r64(sound_power_level, directivity_correction, attenuations, out, &
        status)
        real(c_double), intent(in) :: sound_power_level
        real(c_double), intent(in) :: directivity_correction
        real(c_double), intent(in) :: attenuations(:)
        real(c_double) :: attenuations_copy(max(size(attenuations), 1))
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        attenuations_copy(1:size(attenuations)) = attenuations
        code = c_receiver_level_r64(sound_power_level, directivity_correction, attenuations_copy, &
            size(attenuations, kind=c_size_t), out, detail)
        call set_status(code, detail, status)
    end subroutine receiver_level_r64

    !> Receiver level in decibels.
    subroutine receiver_level_r32(sound_power_level, directivity_correction, attenuations, out, &
        status)
        real(c_float), intent(in) :: sound_power_level
        real(c_float), intent(in) :: directivity_correction
        real(c_float), intent(in) :: attenuations(:)
        real(c_float) :: attenuations_copy(max(size(attenuations), 1))
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        attenuations_copy(1:size(attenuations)) = attenuations
        code = c_receiver_level_r32(sound_power_level, directivity_correction, attenuations_copy, &
            size(attenuations, kind=c_size_t), out, detail)
        call set_status(code, detail, status)
    end subroutine receiver_level_r32

    !> Meteorological correction in decibels.
    subroutine meteorological_correction_r64(c0, source_height, receiver_height, distance, out, &
        status)
        real(c_double), intent(in) :: c0
        real(c_double), intent(in) :: source_height
        real(c_double), intent(in) :: receiver_height
        real(c_double), intent(in) :: distance
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_meteorological_correction_r64(c0, source_height, receiver_height, distance, out, &
            detail)
        call set_status(code, detail, status)
    end subroutine meteorological_correction_r64

    !> Meteorological correction in decibels.
    subroutine meteorological_correction_r32(c0, source_height, receiver_height, distance, out, &
        status)
        real(c_float), intent(in) :: c0
        real(c_float), intent(in) :: source_height
        real(c_float), intent(in) :: receiver_height
        real(c_float), intent(in) :: distance
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_meteorological_correction_r32(c0, source_height, receiver_height, distance, out, &
            detail)
        call set_status(code, detail, status)
    end subroutine meteorological_correction_r32

    !> A-weighted band energy sum in decibels.
    subroutine a_weighted_level_r64(band_levels, a_corrections, out, status)
        real(c_double), intent(in) :: band_levels(:)
        real(c_double) :: band_levels_copy(max(size(band_levels), 1))
        real(c_double), intent(in) :: a_corrections(:)
        real(c_double) :: a_corrections_copy(max(size(a_corrections), 1))
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        band_levels_copy(1:size(band_levels)) = band_levels
        a_corrections_copy(1:size(a_corrections)) = a_corrections
        code = c_a_weighted_level_r64(band_levels_copy, size(band_levels, kind=c_size_t), &
            a_corrections_copy, size(a_corrections, kind=c_size_t), out, detail)
        call set_status(code, detail, status)
    end subroutine a_weighted_level_r64

    !> A-weighted band energy sum in decibels.
    subroutine a_weighted_level_r32(band_levels, a_corrections, out, status)
        real(c_float), intent(in) :: band_levels(:)
        real(c_float) :: band_levels_copy(max(size(band_levels), 1))
        real(c_float), intent(in) :: a_corrections(:)
        real(c_float) :: a_corrections_copy(max(size(a_corrections), 1))
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        band_levels_copy(1:size(band_levels)) = band_levels
        a_corrections_copy(1:size(a_corrections)) = a_corrections
        code = c_a_weighted_level_r32(band_levels_copy, size(band_levels, kind=c_size_t), &
            a_corrections_copy, size(a_corrections, kind=c_size_t), out, detail)
        call set_status(code, detail, status)
    end subroutine a_weighted_level_r32

    !> Alternative ground attenuation in decibels.
    subroutine ground_attenuation_alternative_r64(mean_height, distance, out, status)
        real(c_double), intent(in) :: mean_height
        real(c_double), intent(in) :: distance
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_ground_attenuation_alternative_r64(mean_height, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine ground_attenuation_alternative_r64

    !> Alternative ground attenuation in decibels.
    subroutine ground_attenuation_alternative_r32(mean_height, distance, out, status)
        real(c_float), intent(in) :: mean_height
        real(c_float), intent(in) :: distance
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_ground_attenuation_alternative_r32(mean_height, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine ground_attenuation_alternative_r32

    !> Path length difference of the reflected ray in metres.
    subroutine path_length_difference_r64(source_height, receiver_height, distance, out, status)
        real(c_double), intent(in) :: source_height
        real(c_double), intent(in) :: receiver_height
        real(c_double), intent(in) :: distance
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_path_length_difference_r64(source_height, receiver_height, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine path_length_difference_r64

    !> Path length difference of the reflected ray in metres.
    subroutine path_length_difference_r32(source_height, receiver_height, distance, out, status)
        real(c_float), intent(in) :: source_height
        real(c_float), intent(in) :: receiver_height
        real(c_float), intent(in) :: distance
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_path_length_difference_r32(source_height, receiver_height, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine path_length_difference_r32

    !> Cosine of the specular grazing angle.
    subroutine specular_cos_angle_r64(source_height, receiver_height, distance, out, status)
        real(c_double), intent(in) :: source_height
        real(c_double), intent(in) :: receiver_height
        real(c_double), intent(in) :: distance
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_specular_cos_angle_r64(source_height, receiver_height, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine specular_cos_angle_r64

    !> Cosine of the specular grazing angle.
    subroutine specular_cos_angle_r32(source_height, receiver_height, distance, out, status)
        real(c_float), intent(in) :: source_height
        real(c_float), intent(in) :: receiver_height
        real(c_float), intent(in) :: distance
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_specular_cos_angle_r32(source_height, receiver_height, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine specular_cos_angle_r32

    !> Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
    subroutine two_ray_excess_attenuation_r64(source_height, receiver_height, distance, &
        wavenumber, reflection, out, status)
        real(c_double), intent(in) :: source_height
        real(c_double), intent(in) :: receiver_height
        real(c_double), intent(in) :: distance
        real(c_double), intent(in) :: wavenumber
        complex(c_double_complex), intent(in) :: reflection
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_two_ray_excess_attenuation_r64(source_height, receiver_height, distance, &
            wavenumber, [real(reflection), aimag(reflection)], out, detail)
        call set_status(code, detail, status)
    end subroutine two_ray_excess_attenuation_r64

    !> Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
    subroutine two_ray_excess_attenuation_r32(source_height, receiver_height, distance, &
        wavenumber, reflection, out, status)
        real(c_float), intent(in) :: source_height
        real(c_float), intent(in) :: receiver_height
        real(c_float), intent(in) :: distance
        real(c_float), intent(in) :: wavenumber
        complex(c_float_complex), intent(in) :: reflection
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_two_ray_excess_attenuation_r32(source_height, receiver_height, distance, &
            wavenumber, [real(reflection), aimag(reflection)], out, detail)
        call set_status(code, detail, status)
    end subroutine two_ray_excess_attenuation_r32

    !> Delany-Bazley normalised impedance.
    subroutine delany_bazley_impedance_r64(frequency, flow_resistivity, out, status)
        real(c_double), intent(in) :: frequency
        real(c_double), intent(in) :: flow_resistivity
        complex(c_double_complex), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_delany_bazley_impedance_r64(frequency, flow_resistivity, out, detail)
        call set_status(code, detail, status)
    end subroutine delany_bazley_impedance_r64

    !> Delany-Bazley normalised impedance.
    subroutine delany_bazley_impedance_r32(frequency, flow_resistivity, out, status)
        real(c_float), intent(in) :: frequency
        real(c_float), intent(in) :: flow_resistivity
        complex(c_float_complex), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_delany_bazley_impedance_r32(frequency, flow_resistivity, out, detail)
        call set_status(code, detail, status)
    end subroutine delany_bazley_impedance_r32

    !> Plane-wave reflection coefficient; impedance is real part then imaginary part.
    subroutine plane_wave_reflection_coefficient_r64(impedance, cos_angle, out, status)
        complex(c_double_complex), intent(in) :: impedance
        real(c_double), intent(in) :: cos_angle
        complex(c_double_complex), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_plane_wave_reflection_coefficient_r64([real(impedance), aimag(impedance)], &
            cos_angle, out, detail)
        call set_status(code, detail, status)
    end subroutine plane_wave_reflection_coefficient_r64

    !> Plane-wave reflection coefficient; impedance is real part then imaginary part.
    subroutine plane_wave_reflection_coefficient_r32(impedance, cos_angle, out, status)
        complex(c_float_complex), intent(in) :: impedance
        real(c_float), intent(in) :: cos_angle
        complex(c_float_complex), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_plane_wave_reflection_coefficient_r32([real(impedance), aimag(impedance)], &
            cos_angle, out, detail)
        call set_status(code, detail, status)
    end subroutine plane_wave_reflection_coefficient_r32

    !> Ray radius of curvature in metres.
    subroutine ray_radius_of_curvature_r64(sound_speed, gradient, launch_angle, out, status)
        real(c_double), intent(in) :: sound_speed
        real(c_double), intent(in) :: gradient
        real(c_double), intent(in) :: launch_angle
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_ray_radius_of_curvature_r64(sound_speed, gradient, launch_angle, out, detail)
        call set_status(code, detail, status)
    end subroutine ray_radius_of_curvature_r64

    !> Ray radius of curvature in metres.
    subroutine ray_radius_of_curvature_r32(sound_speed, gradient, launch_angle, out, status)
        real(c_float), intent(in) :: sound_speed
        real(c_float), intent(in) :: gradient
        real(c_float), intent(in) :: launch_angle
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_ray_radius_of_curvature_r32(sound_speed, gradient, launch_angle, out, detail)
        call set_status(code, detail, status)
    end subroutine ray_radius_of_curvature_r32

    !> Ray height in metres.
    subroutine ray_height_r64(sound_speed, gradient, launch_angle, distance, out, status)
        real(c_double), intent(in) :: sound_speed
        real(c_double), intent(in) :: gradient
        real(c_double), intent(in) :: launch_angle
        real(c_double), intent(in) :: distance
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_ray_height_r64(sound_speed, gradient, launch_angle, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine ray_height_r64

    !> Ray height in metres.
    subroutine ray_height_r32(sound_speed, gradient, launch_angle, distance, out, status)
        real(c_float), intent(in) :: sound_speed
        real(c_float), intent(in) :: gradient
        real(c_float), intent(in) :: launch_angle
        real(c_float), intent(in) :: distance
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_ray_height_r32(sound_speed, gradient, launch_angle, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine ray_height_r32

    !> Shadow zone distance in metres.
    subroutine shadow_zone_distance_r64(source_height, receiver_height, sound_speed, gradient, &
        out, status)
        real(c_double), intent(in) :: source_height
        real(c_double), intent(in) :: receiver_height
        real(c_double), intent(in) :: sound_speed
        real(c_double), intent(in) :: gradient
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_shadow_zone_distance_r64(source_height, receiver_height, sound_speed, gradient, &
            out, detail)
        call set_status(code, detail, status)
    end subroutine shadow_zone_distance_r64

    !> Shadow zone distance in metres.
    subroutine shadow_zone_distance_r32(source_height, receiver_height, sound_speed, gradient, &
        out, status)
        real(c_float), intent(in) :: source_height
        real(c_float), intent(in) :: receiver_height
        real(c_float), intent(in) :: sound_speed
        real(c_float), intent(in) :: gradient
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_shadow_zone_distance_r32(source_height, receiver_height, sound_speed, gradient, &
            out, detail)
        call set_status(code, detail, status)
    end subroutine shadow_zone_distance_r32

    !> Point source sound level in decibels.
    subroutine point_source_level_r64(sound_power_level, directivity_factor, distance, out, status)
        real(c_double), intent(in) :: sound_power_level
        real(c_double), intent(in) :: directivity_factor
        real(c_double), intent(in) :: distance
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_point_source_level_r64(sound_power_level, directivity_factor, distance, out, &
            detail)
        call set_status(code, detail, status)
    end subroutine point_source_level_r64

    !> Point source sound level in decibels.
    subroutine point_source_level_r32(sound_power_level, directivity_factor, distance, out, status)
        real(c_float), intent(in) :: sound_power_level
        real(c_float), intent(in) :: directivity_factor
        real(c_float), intent(in) :: distance
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_point_source_level_r32(sound_power_level, directivity_factor, distance, out, &
            detail)
        call set_status(code, detail, status)
    end subroutine point_source_level_r32

    !> Geometric divergence between two distances in decibels.
    subroutine divergence_between_r64(reference_distance, distance, out, status)
        real(c_double), intent(in) :: reference_distance
        real(c_double), intent(in) :: distance
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_divergence_between_r64(reference_distance, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine divergence_between_r64

    !> Geometric divergence between two distances in decibels.
    subroutine divergence_between_r32(reference_distance, distance, out, status)
        real(c_float), intent(in) :: reference_distance
        real(c_float), intent(in) :: distance
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_divergence_between_r32(reference_distance, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine divergence_between_r32

    !> Infinite line source level in decibels.
    subroutine line_source_level_r64(sound_power_level, distance, out, status)
        real(c_double), intent(in) :: sound_power_level
        real(c_double), intent(in) :: distance
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_line_source_level_r64(sound_power_level, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine line_source_level_r64

    !> Infinite line source level in decibels.
    subroutine line_source_level_r32(sound_power_level, distance, out, status)
        real(c_float), intent(in) :: sound_power_level
        real(c_float), intent(in) :: distance
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_line_source_level_r32(sound_power_level, distance, out, detail)
        call set_status(code, detail, status)
    end subroutine line_source_level_r32

    !> Finite line source level in decibels.
    subroutine finite_line_source_level_r64(sound_power_level, distance, start, end, out, status)
        real(c_double), intent(in) :: sound_power_level
        real(c_double), intent(in) :: distance
        real(c_double), intent(in) :: start
        real(c_double), intent(in) :: end
        real(c_double), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_finite_line_source_level_r64(sound_power_level, distance, start, end, out, detail)
        call set_status(code, detail, status)
    end subroutine finite_line_source_level_r64

    !> Finite line source level in decibels.
    subroutine finite_line_source_level_r32(sound_power_level, distance, start, end, out, status)
        real(c_float), intent(in) :: sound_power_level
        real(c_float), intent(in) :: distance
        real(c_float), intent(in) :: start
        real(c_float), intent(in) :: end
        real(c_float), intent(inout) :: out
        type(outdoorsound_status), intent(out) :: status
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        code = c_finite_line_source_level_r32(sound_power_level, distance, start, end, out, detail)
        call set_status(code, detail, status)
    end subroutine finite_line_source_level_r32

end module ricemath_outdoorsound
