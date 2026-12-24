!> Outdoor sound propagation: a Fortran binding of the C library ricemath-outdoor-sound.
!> Every calculation exists for real64 and real32 (c_double and c_float).
!> A call never stops the program: read `status`. The result changes only on success.
module ricemath_outdoorsound
    use, intrinsic :: iso_c_binding, only: c_char, c_double, c_double_complex, c_float, &
        c_float_complex, c_int32_t, c_int64_t, c_size_t, c_ptr, c_null_char, &
        c_f_pointer, c_loc, c_null_ptr
    implicit none
    private

    public :: outdoorsound_status, version, error_kind, error_kind_name
    public :: measured, uncertain_result, note_text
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
        integer(c_int32_t) :: set = 0
        integer(c_int64_t) :: expected = 0, found = 0, index = 0
        real(c_double) :: expected_value = 0, found_value = 0
        character(kind=c_char) :: field(32) = c_null_char
        character(kind=c_char) :: reason(128) = c_null_char
    end type c_detail

    !> Note kinds, the low byte of a note.
    integer, parameter, public :: OUTDOORSOUND_NOTE_NONE = 0
    integer, parameter, public :: OUTDOORSOUND_NOTE_NEAR_LIMIT = 1
    integer, parameter, public :: OUTDOORSOUND_NOTE_UNAVAILABLE = 2
    !> Error kinds that only the measured calls give.
    integer, parameter, public :: OUTDOORSOUND_BAD_STD_DEV = 6
    integer, parameter, public :: OUTDOORSOUND_BAD_CORRELATION = 7
    integer, parameter, public :: OUTDOORSOUND_UNAVAILABLE = 8

    !> A measured input: a value and its standard deviation. A zero std_dev is an exact input.
    type :: measured
        real(c_double) :: value = 0
        real(c_double) :: std_dev = 0
    end type measured

    !> The result of a measured call. Outputs 1 to n_outputs are set (a complex result has the
    !> real part first). gradient(output, input) holds the derivatives. note(k) holds the note
    !> of output k: its low byte is the note kind, bits 8 to 15 the 1-based input of a
    !> near_limit note. Read a note with note_text.
    type :: uncertain_result
        integer :: n_inputs = 0
        integer :: n_outputs = 0
        real(c_double) :: value(2) = 0
        real(c_double) :: std_dev(2) = 0
        real(c_double) :: gradient(2, 6) = 0
        integer :: note(2) = 0
        character(len=32) :: input_names(6) = ''
    end type uncertain_result

    ! The layout of rm_outdoorsound_uncertain.
    type, bind(c) :: c_uncertain
        real(c_double) :: value = 0
        real(c_double) :: std_dev = 0
        integer(c_int32_t) :: note = 0
        integer(c_int32_t) :: reserved = 0
    end type c_uncertain

    interface saturation_pressure_ratio
        module procedure saturation_pressure_ratio_r64, saturation_pressure_ratio_r32
        module procedure saturation_pressure_ratio_m
    end interface
    interface molar_concentration_water_vapour
        module procedure molar_concentration_water_vapour_r64, molar_concentration_water_vapour_r32
        module procedure molar_concentration_water_vapour_m
    end interface
    interface relaxation_frequency_oxygen
        module procedure relaxation_frequency_oxygen_r64, relaxation_frequency_oxygen_r32
        module procedure relaxation_frequency_oxygen_m
    end interface
    interface relaxation_frequency_nitrogen
        module procedure relaxation_frequency_nitrogen_r64, relaxation_frequency_nitrogen_r32
        module procedure relaxation_frequency_nitrogen_m
    end interface
    interface attenuation_coefficient
        module procedure attenuation_coefficient_r64, attenuation_coefficient_r32
        module procedure attenuation_coefficient_m
    end interface
    interface barrier_path_difference
        module procedure barrier_path_difference_r64, barrier_path_difference_r32
        module procedure barrier_path_difference_m
    end interface
    interface fresnel_number
        module procedure fresnel_number_r64, fresnel_number_r32
        module procedure fresnel_number_m
    end interface
    interface barrier_attenuation
        module procedure barrier_attenuation_r64, barrier_attenuation_r32
        module procedure barrier_attenuation_m
    end interface
    interface kurze_anderson_attenuation
        module procedure kurze_anderson_attenuation_r64, kurze_anderson_attenuation_r32
        module procedure kurze_anderson_attenuation_m
    end interface
    interface receiver_level
        module procedure receiver_level_r64, receiver_level_r32
    end interface
    interface meteorological_correction
        module procedure meteorological_correction_r64, meteorological_correction_r32
        module procedure meteorological_correction_m
    end interface
    interface a_weighted_level
        module procedure a_weighted_level_r64, a_weighted_level_r32
    end interface
    interface ground_attenuation_alternative
        module procedure ground_attenuation_alternative_r64, ground_attenuation_alternative_r32
        module procedure ground_attenuation_alternative_m
    end interface
    interface path_length_difference
        module procedure path_length_difference_r64, path_length_difference_r32
        module procedure path_length_difference_m
    end interface
    interface specular_cos_angle
        module procedure specular_cos_angle_r64, specular_cos_angle_r32
        module procedure specular_cos_angle_m
    end interface
    interface two_ray_excess_attenuation
        module procedure two_ray_excess_attenuation_r64, two_ray_excess_attenuation_r32
        module procedure two_ray_excess_attenuation_m
    end interface
    interface delany_bazley_impedance
        module procedure delany_bazley_impedance_r64, delany_bazley_impedance_r32
        module procedure delany_bazley_impedance_m
    end interface
    interface plane_wave_reflection_coefficient
        module procedure plane_wave_reflection_coefficient_r64, plane_wave_reflection_coefficient_r32
        module procedure plane_wave_reflection_coefficient_m
    end interface
    interface ray_radius_of_curvature
        module procedure ray_radius_of_curvature_r64, ray_radius_of_curvature_r32
        module procedure ray_radius_of_curvature_m
    end interface
    interface ray_height
        module procedure ray_height_r64, ray_height_r32
        module procedure ray_height_m
    end interface
    interface shadow_zone_distance
        module procedure shadow_zone_distance_r64, shadow_zone_distance_r32
        module procedure shadow_zone_distance_m
    end interface
    interface point_source_level
        module procedure point_source_level_r64, point_source_level_r32
        module procedure point_source_level_m
    end interface
    interface divergence_between
        module procedure divergence_between_r64, divergence_between_r32
        module procedure divergence_between_m
    end interface
    interface line_source_level
        module procedure line_source_level_r64, line_source_level_r32
        module procedure line_source_level_m
    end interface
    interface finite_line_source_level
        module procedure finite_line_source_level_r64, finite_line_source_level_r32
        module procedure finite_line_source_level_m
    end interface

    interface note_text
        module procedure note_text_code, note_text_result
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
        type(c_ptr) function c_note_text(note) bind(c, name="rm_outdoor_sound_note_text")
            import
            integer(c_int32_t), value :: note
        end function c_note_text
        integer(c_int32_t) function c_saturation_pressure_ratio_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_saturation_pressure_ratio_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_saturation_pressure_ratio_u
        integer(c_int32_t) function c_molar_concentration_water_vapour_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_molar_concentration_water_vapour_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_molar_concentration_water_vapour_u
        integer(c_int32_t) function c_relaxation_frequency_oxygen_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_relaxation_frequency_oxygen_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_relaxation_frequency_oxygen_u
        integer(c_int32_t) function c_relaxation_frequency_nitrogen_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_relaxation_frequency_nitrogen_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_relaxation_frequency_nitrogen_u
        integer(c_int32_t) function c_attenuation_coefficient_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_attenuation_coefficient_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_attenuation_coefficient_u
        integer(c_int32_t) function c_barrier_path_difference_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_barrier_path_difference_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_barrier_path_difference_u
        integer(c_int32_t) function c_fresnel_number_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_fresnel_number_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_fresnel_number_u
        integer(c_int32_t) function c_barrier_attenuation_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_barrier_attenuation_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_barrier_attenuation_u
        integer(c_int32_t) function c_kurze_anderson_attenuation_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_kurze_anderson_attenuation_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_kurze_anderson_attenuation_u
        integer(c_int32_t) function c_meteorological_correction_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_meteorological_correction_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_meteorological_correction_u
        integer(c_int32_t) function c_ground_attenuation_alternative_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_ground_attenuation_alternative_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_ground_attenuation_alternative_u
        integer(c_int32_t) function c_path_length_difference_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_path_length_difference_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_path_length_difference_u
        integer(c_int32_t) function c_specular_cos_angle_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_specular_cos_angle_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_specular_cos_angle_u
        integer(c_int32_t) function c_two_ray_excess_attenuation_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_two_ray_excess_attenuation_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_two_ray_excess_attenuation_u
        integer(c_int32_t) function c_delany_bazley_impedance_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_delany_bazley_impedance_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_delany_bazley_impedance_u
        integer(c_int32_t) function c_plane_wave_reflection_coefficient_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_plane_wave_reflection_coefficient_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_plane_wave_reflection_coefficient_u
        integer(c_int32_t) function c_ray_radius_of_curvature_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_ray_radius_of_curvature_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_ray_radius_of_curvature_u
        integer(c_int32_t) function c_ray_height_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_ray_height_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_ray_height_u
        integer(c_int32_t) function c_shadow_zone_distance_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_shadow_zone_distance_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_shadow_zone_distance_u
        integer(c_int32_t) function c_point_source_level_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_point_source_level_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_point_source_level_u
        integer(c_int32_t) function c_divergence_between_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_divergence_between_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_divergence_between_u
        integer(c_int32_t) function c_line_source_level_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_line_source_level_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_line_source_level_u
        integer(c_int32_t) function c_finite_line_source_level_u(values, std_devs, correlation, out, &
            out_grad, detail) bind(c, name="rm_outdoorsound_finite_line_source_level_propagate")
            import
            real(c_double), intent(in) :: values(*)
            real(c_double), intent(in) :: std_devs(*)
            type(c_ptr), value :: correlation
            type(c_uncertain), intent(inout) :: out(*)
            real(c_double), intent(inout) :: out_grad(*)
            type(c_detail), intent(inout) :: detail
        end function c_finite_line_source_level_u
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
        ! The reason of a bad deviation names the std_dev argument and the input.
        if (status%kind == OUTDOORSOUND_BAD_STD_DEV) then
            status%reason = 'std_dev of ' // trim(status%field) // ': ' // trim(status%reason)
        end if
        status%has_expected =iand(detail%set, 1_c_int32_t) /= 0
        status%has_found = iand(detail%set, 2_c_int32_t) /= 0
        status%has_index = iand(detail%set, 4_c_int32_t) /= 0
        status%has_expected_value = iand(detail%set, 8_c_int32_t) /= 0
        status%has_found_value = iand(detail%set, 16_c_int32_t) /= 0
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


    !> The text of a note. Give input_names to name the input of a near_limit note.
    function note_text_code(note, input_names) result(text)
        integer, intent(in) :: note
        character(len=*), intent(in), optional :: input_names(:)
        character(len=:), allocatable :: text
        character(len=16) :: digits
        integer :: input
        text = c_text_long(c_note_text(int(note, c_int32_t)))
        if (iand(note, 255) /= OUTDOORSOUND_NOTE_NEAR_LIMIT) return
        input = iand(ishft(note, -8), 255)
        if (input == 0) return
        if (present(input_names)) then
            if (input <= size(input_names)) then
                text = text // ' (input: ' // trim(input_names(input)) // ')'
                return
            end if
        end if
        write (digits, '(i0)') input
        text = text // ' (input: ' // trim(digits) // ')'
    end function note_text_code

    !> The text of the note of output k of a measured result.
    function note_text_result(result, k) result(text)
        type(uncertain_result), intent(in) :: result
        integer, intent(in) :: k
        character(len=:), allocatable :: text
        text = note_text_code(result%note(k), result%input_names(1:max(result%n_inputs, 1)))
    end function note_text_result

    function c_text_long(pointer) result(text)
        type(c_ptr), intent(in) :: pointer
        character(len=:), allocatable :: text
        character(kind=c_char), pointer :: chars(:)
        integer :: i
        call c_f_pointer(pointer, chars, [256])
        text = ''
        do i = 1, size(chars)
            if (chars(i) == c_null_char) exit
            text = text // chars(i)
        end do
    end function c_text_long

    ! One call of a C _propagate function. The result changes only on success.
    subroutine propagate_run(fn, n_in, n_out, v, s, correlation, names, result, status)
        interface
            integer(c_int32_t) function fn(values, std_devs, correlation, out, out_grad, detail) &
                bind(c)
                import :: c_ptr, c_double, c_int32_t, c_uncertain, c_detail
                real(c_double), intent(in) :: values(*)
                real(c_double), intent(in) :: std_devs(*)
                type(c_ptr), value :: correlation
                type(c_uncertain), intent(inout) :: out(*)
                real(c_double), intent(inout) :: out_grad(*)
                type(c_detail), intent(inout) :: detail
            end function fn
        end interface
        integer, intent(in) :: n_in, n_out
        real(c_double), intent(in) :: v(:), s(:)
        real(c_double), intent(in), optional :: correlation(:, :)
        character(len=*), intent(in) :: names(:)
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), target :: flat(36)
        real(c_double) :: grad(12)
        type(c_uncertain) :: out(2)
        type(c_detail) :: detail
        integer(c_int32_t) :: code
        integer :: i, j, k
        if (present(correlation)) then
            if (size(correlation, 1) /= n_in .or. size(correlation, 2) /= n_in) then
                status%code = OUTDOORSOUND_BAD_CORRELATION
                status%kind = OUTDOORSOUND_BAD_CORRELATION
                status%field = 'correlation'
                status%reason = 'the correlation matrix must be n by n for n inputs'
                return
            end if
            do i = 1, n_in
                do j = 1, n_in
                    flat((i - 1) * n_in + j) = correlation(i, j)
                end do
            end do
            code = fn(v, s, c_loc(flat), out, grad, detail)
        else
            code = fn(v, s, c_null_ptr, out, grad, detail)
        end if
        call set_status(code, detail, status)
        if (code /= OUTDOORSOUND_OK) return
        result%n_inputs = n_in
        result%n_outputs = n_out
        result%input_names = ''
        result%input_names(1:n_in) = names(1:n_in)
        result%gradient = 0
        do k = 1, n_out
            result%value(k) = out(k)%value
            result%std_dev(k) = out(k)%std_dev
            result%note(k) = int(out(k)%note)
            do i = 1, n_in
                result%gradient(k, i) = grad((k - 1) * n_in + i)
            end do
        end do
    end subroutine propagate_run

    !> saturation_pressure_ratio with measured inputs: value, standard deviation, gradient and notes.
    subroutine saturation_pressure_ratio_m(temperature, &
        result, status, correlation)
        type(measured), intent(in) :: temperature
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(1), s(1)
        v(1) = temperature%value
        s(1) = temperature%std_dev
        call propagate_run(c_saturation_pressure_ratio_u, 1, 1, v, s, correlation, &
            [character(len=32) :: 'temperature'], result, status)
    end subroutine saturation_pressure_ratio_m
    !> molar_concentration_water_vapour with measured inputs: value, standard deviation, gradient and notes.
    subroutine molar_concentration_water_vapour_m(relative_humidity, temperature, pressure, &
        result, status, correlation)
        type(measured), intent(in) :: relative_humidity
        type(measured), intent(in) :: temperature
        type(measured), intent(in) :: pressure
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(3), s(3)
        v(1) = relative_humidity%value
        s(1) = relative_humidity%std_dev
        v(2) = temperature%value
        s(2) = temperature%std_dev
        v(3) = pressure%value
        s(3) = pressure%std_dev
        call propagate_run(c_molar_concentration_water_vapour_u, 3, 1, v, s, correlation, &
            [character(len=32) :: 'relative_humidity', &
            'temperature', &
            'pressure'], result, status)
    end subroutine molar_concentration_water_vapour_m
    !> relaxation_frequency_oxygen with measured inputs: value, standard deviation, gradient and notes.
    subroutine relaxation_frequency_oxygen_m(molar_concentration, pressure, &
        result, status, correlation)
        type(measured), intent(in) :: molar_concentration
        type(measured), intent(in) :: pressure
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(2), s(2)
        v(1) = molar_concentration%value
        s(1) = molar_concentration%std_dev
        v(2) = pressure%value
        s(2) = pressure%std_dev
        call propagate_run(c_relaxation_frequency_oxygen_u, 2, 1, v, s, correlation, &
            [character(len=32) :: 'molar_concentration', &
            'pressure'], result, status)
    end subroutine relaxation_frequency_oxygen_m
    !> relaxation_frequency_nitrogen with measured inputs: value, standard deviation, gradient and notes.
    subroutine relaxation_frequency_nitrogen_m(molar_concentration, temperature, pressure, &
        result, status, correlation)
        type(measured), intent(in) :: molar_concentration
        type(measured), intent(in) :: temperature
        type(measured), intent(in) :: pressure
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(3), s(3)
        v(1) = molar_concentration%value
        s(1) = molar_concentration%std_dev
        v(2) = temperature%value
        s(2) = temperature%std_dev
        v(3) = pressure%value
        s(3) = pressure%std_dev
        call propagate_run(c_relaxation_frequency_nitrogen_u, 3, 1, v, s, correlation, &
            [character(len=32) :: 'molar_concentration', &
            'temperature', &
            'pressure'], result, status)
    end subroutine relaxation_frequency_nitrogen_m
    !> attenuation_coefficient with measured inputs: value, standard deviation, gradient and notes.
    subroutine attenuation_coefficient_m(frequency, temperature, relative_humidity, pressure, &
        result, status, correlation)
        type(measured), intent(in) :: frequency
        type(measured), intent(in) :: temperature
        type(measured), intent(in) :: relative_humidity
        type(measured), intent(in) :: pressure
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(4), s(4)
        v(1) = frequency%value
        s(1) = frequency%std_dev
        v(2) = temperature%value
        s(2) = temperature%std_dev
        v(3) = relative_humidity%value
        s(3) = relative_humidity%std_dev
        v(4) = pressure%value
        s(4) = pressure%std_dev
        call propagate_run(c_attenuation_coefficient_u, 4, 1, v, s, correlation, &
            [character(len=32) :: 'frequency', &
            'temperature', &
            'relative_humidity', &
            'pressure'], result, status)
    end subroutine attenuation_coefficient_m
    !> barrier_path_difference with measured inputs: value, standard deviation, gradient and notes.
    subroutine barrier_path_difference_m(source, edge, receiver, &
        result, status, correlation)
        type(measured), intent(in) :: source(2)
        type(measured), intent(in) :: edge(2)
        type(measured), intent(in) :: receiver(2)
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(6), s(6)
        v(1:2) = source%value
        s(1:2) = source%std_dev
        v(3:4) = edge%value
        s(3:4) = edge%std_dev
        v(5:6) = receiver%value
        s(5:6) = receiver%std_dev
        call propagate_run(c_barrier_path_difference_u, 6, 1, v, s, correlation, &
            [character(len=32) :: 'source_x', &
            'source_y', &
            'edge_x', &
            'edge_y', &
            'receiver_x', &
            'receiver_y'], result, status)
    end subroutine barrier_path_difference_m
    !> fresnel_number with measured inputs: value, standard deviation, gradient and notes.
    subroutine fresnel_number_m(path_difference, wavelength, &
        result, status, correlation)
        type(measured), intent(in) :: path_difference
        type(measured), intent(in) :: wavelength
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(2), s(2)
        v(1) = path_difference%value
        s(1) = path_difference%std_dev
        v(2) = wavelength%value
        s(2) = wavelength%std_dev
        call propagate_run(c_fresnel_number_u, 2, 1, v, s, correlation, &
            [character(len=32) :: 'path_difference', &
            'wavelength'], result, status)
    end subroutine fresnel_number_m
    !> barrier_attenuation with measured inputs: value, standard deviation, gradient and notes.
    subroutine barrier_attenuation_m(path_difference, wavelength, c2, c3, meteorological_factor, &
        result, status, correlation)
        type(measured), intent(in) :: path_difference
        type(measured), intent(in) :: wavelength
        type(measured), intent(in) :: c2
        type(measured), intent(in) :: c3
        type(measured), intent(in) :: meteorological_factor
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(5), s(5)
        v(1) = path_difference%value
        s(1) = path_difference%std_dev
        v(2) = wavelength%value
        s(2) = wavelength%std_dev
        v(3) = c2%value
        s(3) = c2%std_dev
        v(4) = c3%value
        s(4) = c3%std_dev
        v(5) = meteorological_factor%value
        s(5) = meteorological_factor%std_dev
        call propagate_run(c_barrier_attenuation_u, 5, 1, v, s, correlation, &
            [character(len=32) :: 'path_difference', &
            'wavelength', &
            'c2', &
            'c3', &
            'meteorological_factor'], result, status)
    end subroutine barrier_attenuation_m
    !> kurze_anderson_attenuation with measured inputs: value, standard deviation, gradient and notes.
    subroutine kurze_anderson_attenuation_m(fresnel_number, &
        result, status, correlation)
        type(measured), intent(in) :: fresnel_number
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(1), s(1)
        v(1) = fresnel_number%value
        s(1) = fresnel_number%std_dev
        call propagate_run(c_kurze_anderson_attenuation_u, 1, 1, v, s, correlation, &
            [character(len=32) :: 'fresnel_number'], result, status)
    end subroutine kurze_anderson_attenuation_m
    !> meteorological_correction with measured inputs: value, standard deviation, gradient and notes.
    subroutine meteorological_correction_m(c0, source_height, receiver_height, distance, &
        result, status, correlation)
        type(measured), intent(in) :: c0
        type(measured), intent(in) :: source_height
        type(measured), intent(in) :: receiver_height
        type(measured), intent(in) :: distance
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(4), s(4)
        v(1) = c0%value
        s(1) = c0%std_dev
        v(2) = source_height%value
        s(2) = source_height%std_dev
        v(3) = receiver_height%value
        s(3) = receiver_height%std_dev
        v(4) = distance%value
        s(4) = distance%std_dev
        call propagate_run(c_meteorological_correction_u, 4, 1, v, s, correlation, &
            [character(len=32) :: 'c0', &
            'source_height', &
            'receiver_height', &
            'distance'], result, status)
    end subroutine meteorological_correction_m
    !> ground_attenuation_alternative with measured inputs: value, standard deviation, gradient and notes.
    subroutine ground_attenuation_alternative_m(mean_height, distance, &
        result, status, correlation)
        type(measured), intent(in) :: mean_height
        type(measured), intent(in) :: distance
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(2), s(2)
        v(1) = mean_height%value
        s(1) = mean_height%std_dev
        v(2) = distance%value
        s(2) = distance%std_dev
        call propagate_run(c_ground_attenuation_alternative_u, 2, 1, v, s, correlation, &
            [character(len=32) :: 'mean_height', &
            'distance'], result, status)
    end subroutine ground_attenuation_alternative_m
    !> path_length_difference with measured inputs: value, standard deviation, gradient and notes.
    subroutine path_length_difference_m(source_height, receiver_height, distance, &
        result, status, correlation)
        type(measured), intent(in) :: source_height
        type(measured), intent(in) :: receiver_height
        type(measured), intent(in) :: distance
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(3), s(3)
        v(1) = source_height%value
        s(1) = source_height%std_dev
        v(2) = receiver_height%value
        s(2) = receiver_height%std_dev
        v(3) = distance%value
        s(3) = distance%std_dev
        call propagate_run(c_path_length_difference_u, 3, 1, v, s, correlation, &
            [character(len=32) :: 'source_height', &
            'receiver_height', &
            'distance'], result, status)
    end subroutine path_length_difference_m
    !> specular_cos_angle with measured inputs: value, standard deviation, gradient and notes.
    subroutine specular_cos_angle_m(source_height, receiver_height, distance, &
        result, status, correlation)
        type(measured), intent(in) :: source_height
        type(measured), intent(in) :: receiver_height
        type(measured), intent(in) :: distance
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(3), s(3)
        v(1) = source_height%value
        s(1) = source_height%std_dev
        v(2) = receiver_height%value
        s(2) = receiver_height%std_dev
        v(3) = distance%value
        s(3) = distance%std_dev
        call propagate_run(c_specular_cos_angle_u, 3, 1, v, s, correlation, &
            [character(len=32) :: 'source_height', &
            'receiver_height', &
            'distance'], result, status)
    end subroutine specular_cos_angle_m
    !> two_ray_excess_attenuation with measured inputs: value, standard deviation, gradient and notes.
    subroutine two_ray_excess_attenuation_m(source_height, receiver_height, distance, wavenumber, reflection, &
        result, status, correlation)
        type(measured), intent(in) :: source_height
        type(measured), intent(in) :: receiver_height
        type(measured), intent(in) :: distance
        type(measured), intent(in) :: wavenumber
        type(measured), intent(in) :: reflection(2)
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(6), s(6)
        v(1) = source_height%value
        s(1) = source_height%std_dev
        v(2) = receiver_height%value
        s(2) = receiver_height%std_dev
        v(3) = distance%value
        s(3) = distance%std_dev
        v(4) = wavenumber%value
        s(4) = wavenumber%std_dev
        v(5:6) = reflection%value
        s(5:6) = reflection%std_dev
        call propagate_run(c_two_ray_excess_attenuation_u, 6, 1, v, s, correlation, &
            [character(len=32) :: 'source_height', &
            'receiver_height', &
            'distance', &
            'wavenumber', &
            'reflection_re', &
            'reflection_im'], result, status)
    end subroutine two_ray_excess_attenuation_m
    !> delany_bazley_impedance with measured inputs: value, standard deviation, gradient and notes.
    subroutine delany_bazley_impedance_m(frequency, flow_resistivity, &
        result, status, correlation)
        type(measured), intent(in) :: frequency
        type(measured), intent(in) :: flow_resistivity
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(2), s(2)
        v(1) = frequency%value
        s(1) = frequency%std_dev
        v(2) = flow_resistivity%value
        s(2) = flow_resistivity%std_dev
        call propagate_run(c_delany_bazley_impedance_u, 2, 2, v, s, correlation, &
            [character(len=32) :: 'frequency', &
            'flow_resistivity'], result, status)
    end subroutine delany_bazley_impedance_m
    !> plane_wave_reflection_coefficient with measured inputs: value, standard deviation, gradient and notes.
    subroutine plane_wave_reflection_coefficient_m(impedance, cos_angle, &
        result, status, correlation)
        type(measured), intent(in) :: impedance(2)
        type(measured), intent(in) :: cos_angle
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(3), s(3)
        v(1:2) = impedance%value
        s(1:2) = impedance%std_dev
        v(3) = cos_angle%value
        s(3) = cos_angle%std_dev
        call propagate_run(c_plane_wave_reflection_coefficient_u, 3, 2, v, s, correlation, &
            [character(len=32) :: 'impedance_re', &
            'impedance_im', &
            'cos_angle'], result, status)
    end subroutine plane_wave_reflection_coefficient_m
    !> ray_radius_of_curvature with measured inputs: value, standard deviation, gradient and notes.
    subroutine ray_radius_of_curvature_m(sound_speed, gradient, launch_angle, &
        result, status, correlation)
        type(measured), intent(in) :: sound_speed
        type(measured), intent(in) :: gradient
        type(measured), intent(in) :: launch_angle
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(3), s(3)
        v(1) = sound_speed%value
        s(1) = sound_speed%std_dev
        v(2) = gradient%value
        s(2) = gradient%std_dev
        v(3) = launch_angle%value
        s(3) = launch_angle%std_dev
        call propagate_run(c_ray_radius_of_curvature_u, 3, 1, v, s, correlation, &
            [character(len=32) :: 'sound_speed', &
            'gradient', &
            'launch_angle'], result, status)
    end subroutine ray_radius_of_curvature_m
    !> ray_height with measured inputs: value, standard deviation, gradient and notes.
    subroutine ray_height_m(sound_speed, gradient, launch_angle, distance, &
        result, status, correlation)
        type(measured), intent(in) :: sound_speed
        type(measured), intent(in) :: gradient
        type(measured), intent(in) :: launch_angle
        type(measured), intent(in) :: distance
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(4), s(4)
        v(1) = sound_speed%value
        s(1) = sound_speed%std_dev
        v(2) = gradient%value
        s(2) = gradient%std_dev
        v(3) = launch_angle%value
        s(3) = launch_angle%std_dev
        v(4) = distance%value
        s(4) = distance%std_dev
        call propagate_run(c_ray_height_u, 4, 1, v, s, correlation, &
            [character(len=32) :: 'sound_speed', &
            'gradient', &
            'launch_angle', &
            'distance'], result, status)
    end subroutine ray_height_m
    !> shadow_zone_distance with measured inputs: value, standard deviation, gradient and notes.
    subroutine shadow_zone_distance_m(source_height, receiver_height, sound_speed, gradient, &
        result, status, correlation)
        type(measured), intent(in) :: source_height
        type(measured), intent(in) :: receiver_height
        type(measured), intent(in) :: sound_speed
        type(measured), intent(in) :: gradient
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(4), s(4)
        v(1) = source_height%value
        s(1) = source_height%std_dev
        v(2) = receiver_height%value
        s(2) = receiver_height%std_dev
        v(3) = sound_speed%value
        s(3) = sound_speed%std_dev
        v(4) = gradient%value
        s(4) = gradient%std_dev
        call propagate_run(c_shadow_zone_distance_u, 4, 1, v, s, correlation, &
            [character(len=32) :: 'source_height', &
            'receiver_height', &
            'sound_speed', &
            'gradient'], result, status)
    end subroutine shadow_zone_distance_m
    !> point_source_level with measured inputs: value, standard deviation, gradient and notes.
    subroutine point_source_level_m(sound_power_level, directivity_factor, distance, &
        result, status, correlation)
        type(measured), intent(in) :: sound_power_level
        type(measured), intent(in) :: directivity_factor
        type(measured), intent(in) :: distance
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(3), s(3)
        v(1) = sound_power_level%value
        s(1) = sound_power_level%std_dev
        v(2) = directivity_factor%value
        s(2) = directivity_factor%std_dev
        v(3) = distance%value
        s(3) = distance%std_dev
        call propagate_run(c_point_source_level_u, 3, 1, v, s, correlation, &
            [character(len=32) :: 'sound_power_level', &
            'directivity_factor', &
            'distance'], result, status)
    end subroutine point_source_level_m
    !> divergence_between with measured inputs: value, standard deviation, gradient and notes.
    subroutine divergence_between_m(reference_distance, distance, &
        result, status, correlation)
        type(measured), intent(in) :: reference_distance
        type(measured), intent(in) :: distance
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(2), s(2)
        v(1) = reference_distance%value
        s(1) = reference_distance%std_dev
        v(2) = distance%value
        s(2) = distance%std_dev
        call propagate_run(c_divergence_between_u, 2, 1, v, s, correlation, &
            [character(len=32) :: 'reference_distance', &
            'distance'], result, status)
    end subroutine divergence_between_m
    !> line_source_level with measured inputs: value, standard deviation, gradient and notes.
    subroutine line_source_level_m(sound_power_level, distance, &
        result, status, correlation)
        type(measured), intent(in) :: sound_power_level
        type(measured), intent(in) :: distance
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(2), s(2)
        v(1) = sound_power_level%value
        s(1) = sound_power_level%std_dev
        v(2) = distance%value
        s(2) = distance%std_dev
        call propagate_run(c_line_source_level_u, 2, 1, v, s, correlation, &
            [character(len=32) :: 'sound_power_level', &
            'distance'], result, status)
    end subroutine line_source_level_m
    !> finite_line_source_level with measured inputs: value, standard deviation, gradient and notes.
    subroutine finite_line_source_level_m(sound_power_level, distance, start, end, &
        result, status, correlation)
        type(measured), intent(in) :: sound_power_level
        type(measured), intent(in) :: distance
        type(measured), intent(in) :: start
        type(measured), intent(in) :: end
        type(uncertain_result), intent(inout) :: result
        type(outdoorsound_status), intent(out) :: status
        real(c_double), intent(in), optional :: correlation(:, :)
        real(c_double) :: v(4), s(4)
        v(1) = sound_power_level%value
        s(1) = sound_power_level%std_dev
        v(2) = distance%value
        s(2) = distance%std_dev
        v(3) = start%value
        s(3) = start%std_dev
        v(4) = end%value
        s(4) = end%std_dev
        call propagate_run(c_finite_line_source_level_u, 4, 1, v, s, correlation, &
            [character(len=32) :: 'sound_power_level', &
            'distance', &
            'start', &
            'end'], result, status)
    end subroutine finite_line_source_level_m

end module ricemath_outdoorsound
