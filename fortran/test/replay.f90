! Given the native results of every fixture row, when each row is called from Fortran,
! then the status, the rejected input and the result bits agree.
! RICEMATH_OUTDOOR_SOUND_RESULTS names the file of native results (see README.md).
program replay
    use, intrinsic :: iso_fortran_env, only: real32, real64, int64
    use ricemath_outdoorsound
    implicit none
    character(len=4096) :: path, line, column(8)
    integer :: unit, ios, rows, differences, number, status_code, n, values, length
    integer :: rows_f64, rows_f32
    logical :: seen(0:24, 2), ended
    real(real64) :: given(1024), results(2), wanted(1024)
    integer :: wanted_n, i
    ! Withdrawn functions (0, 2, 3, 4, 10) have no fixture rows: they only return an error.
    logical :: withdrawn(0:24)
    type(outdoorsound_status) :: status

    call get_environment_variable('RICEMATH_OUTDOOR_SOUND_RESULTS', path, length, ios)
    if (ios /= 0 .or. length == 0) error stop 'set RICEMATH_OUTDOOR_SOUND_RESULTS'
    open (newunit=unit, file=trim(path), status='old', action='read')
    rows = 0
    rows_f64 = 0
    rows_f32 = 0
    differences = 0
    seen = .false.
    withdrawn = .false.
    withdrawn([0, 2, 3, 4, 10]) = .true.
    ended = .false.
    do
        read (unit, '(a)', iostat=ios) line
        if (ios /= 0) exit
        if (line(1:4) == 'END ') then
            read (line(5:), *) n
            ended = n == rows
            exit
        end if
        call split(line, column)
        rows = rows + 1
        read (column(3), *) number
        read (column(7), *) status_code
        call numbers(column(5), given, n)
        call numbers(column(6), wanted, wanted_n)
        if (column(2) == 'f64') then
            rows_f64 = rows_f64 + 1
            seen(number, 1) = .true.
            call call_f64(number, given, n, results, values, status)
        else
            rows_f32 = rows_f32 + 1
            seen(number, 2) = .true.
            call call_f32(number, given, n, results, values, status)
        end if
        if (status%code /= status_code .or. values /= wanted_n .or. &
            trim(dash(status%field)) /= trim(column(8))) then
            differences = differences + 1
        else
            do i = 1, values
                if (transfer(results(i), 0_int64) /= transfer(wanted(i), 0_int64)) then
                    differences = differences + 1
                    exit
                end if
            end do
        end if
    end do
    close (unit)
    if (.not. ended) error stop 'the results file is not complete'
    if (rows_f64 == 0 .or. rows_f32 == 0 .or. &
        .not. all(seen(:, 1) .or. withdrawn) .or. .not. all(seen(:, 2) .or. withdrawn)) &
        error stop 'a function has no row'
    if (differences /= 0) then
        print '(i0, a)', differences, ' rows differ'
        error stop 1
    end if
    print '(a, i0, a)', 'fortran replay: ', rows, ' fixture rows with equal bits'

contains

    character(len=32) function dash(field)
        character(len=*), intent(in) :: field
        dash = field
        if (field == '') dash = '-'
    end function dash

    ! Split a line at its tab characters.
    subroutine split(text, parts)
        character(len=*), intent(in) :: text
        character(len=*), intent(out) :: parts(:)
        integer :: part, start, stop_at
        start = 1
        parts = ''
        do part = 1, size(parts)
            stop_at = index(text(start:), achar(9))
            if (stop_at == 0) then
                parts(part) = text(start:)
                return
            end if
            parts(part) = text(start:start + stop_at - 2)
            start = start + stop_at
        end do
    end subroutine split

    ! Read the hexadecimal bit patterns of a list; '-' is the empty list.
    subroutine numbers(text, list, count)
        character(len=*), intent(in) :: text
        real(real64), intent(out) :: list(:)
        integer, intent(out) :: count
        integer(int64) :: bits
        integer :: start
        count = 0
        list = 0
        if (text == '-') return
        start = 1
        do while (start <= len_trim(text))
            read (text(start:start + 15), '(z16)') bits
            count = count + 1
            list(count) = transfer(bits, 0.0_real64)
            start = start + 17
        end do
    end subroutine numbers

    subroutine call_f64(number, given, n, results, values, status)
        integer, parameter :: k = real64
        integer, intent(in) :: number, n
        real(real64), intent(in) :: given(:)
        real(real64), intent(out) :: results(2)
        integer, intent(out) :: values
        type(outdoorsound_status), intent(out) :: status
        real(k) :: a(n), x
        complex(k) :: z
        a = real(given(1:n), k)
        x = 0
        z = 0
        values = 1
        select case (number)
        case (0)
            call saturation_pressure_ratio( &
                a(1), &
                x, status)
        case (1)
            call molar_concentration_water_vapour( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (2)
            call relaxation_frequency_oxygen( &
                a(1), &
                a(2), &
                x, status)
        case (3)
            call relaxation_frequency_nitrogen( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (4)
            call attenuation_coefficient( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case (5)
            call barrier_path_difference( &
                a(1:2), &
                a(3:4), &
                a(5:6), &
                x, status)
        case (6)
            call fresnel_number( &
                a(1), &
                a(2), &
                x, status)
        case (7)
            call barrier_attenuation( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                a(5), &
                x, status)
        case (8)
            call kurze_anderson_attenuation( &
                a(1), &
                x, status)
        case (9)
            call receiver_level( &
                a(1), &
                a(2), &
                a(3:n), &
                x, status)
        case (10)
            call meteorological_correction( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case (11)
            call a_weighted_level( &
                a(2:1+nint(a(1))), &
                a(2+nint(a(1)):n), &
                x, status)
        case (12)
            call ground_attenuation_alternative( &
                a(1), &
                a(2), &
                x, status)
        case (13)
            call path_length_difference( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (14)
            call specular_cos_angle( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (15)
            call two_ray_excess_attenuation( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                cmplx(a(5), a(6), k), &
                x, status)
        case (16)
            call delany_bazley_impedance( &
                a(1), &
                a(2), &
                z, status)
            values = 2
        case (17)
            call plane_wave_reflection_coefficient( &
                cmplx(a(1), a(2), k), &
                a(3), &
                z, status)
            values = 2
        case (18)
            call ray_radius_of_curvature( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (19)
            call ray_height( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case (20)
            call shadow_zone_distance( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case (21)
            call point_source_level( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (22)
            call divergence_between( &
                a(1), &
                a(2), &
                x, status)
        case (23)
            call line_source_level( &
                a(1), &
                a(2), &
                x, status)
        case (24)
            call finite_line_source_level( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case default
            error stop 'unknown function number'
        end select
        if (values == 2) then
            results = [real(real(z), real64), real(aimag(z), real64)]
        else
            results = [real(x, real64), 0.0_real64]
        end if
        if (.not. status%ok()) values = 0
    end subroutine call_f64

    subroutine call_f32(number, given, n, results, values, status)
        integer, parameter :: k = real32
        integer, intent(in) :: number, n
        real(real64), intent(in) :: given(:)
        real(real64), intent(out) :: results(2)
        integer, intent(out) :: values
        type(outdoorsound_status), intent(out) :: status
        real(k) :: a(n), x
        complex(k) :: z
        a = real(given(1:n), k)
        x = 0
        z = 0
        values = 1
        select case (number)
        case (0)
            call saturation_pressure_ratio( &
                a(1), &
                x, status)
        case (1)
            call molar_concentration_water_vapour( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (2)
            call relaxation_frequency_oxygen( &
                a(1), &
                a(2), &
                x, status)
        case (3)
            call relaxation_frequency_nitrogen( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (4)
            call attenuation_coefficient( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case (5)
            call barrier_path_difference( &
                a(1:2), &
                a(3:4), &
                a(5:6), &
                x, status)
        case (6)
            call fresnel_number( &
                a(1), &
                a(2), &
                x, status)
        case (7)
            call barrier_attenuation( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                a(5), &
                x, status)
        case (8)
            call kurze_anderson_attenuation( &
                a(1), &
                x, status)
        case (9)
            call receiver_level( &
                a(1), &
                a(2), &
                a(3:n), &
                x, status)
        case (10)
            call meteorological_correction( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case (11)
            call a_weighted_level( &
                a(2:1+nint(a(1))), &
                a(2+nint(a(1)):n), &
                x, status)
        case (12)
            call ground_attenuation_alternative( &
                a(1), &
                a(2), &
                x, status)
        case (13)
            call path_length_difference( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (14)
            call specular_cos_angle( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (15)
            call two_ray_excess_attenuation( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                cmplx(a(5), a(6), k), &
                x, status)
        case (16)
            call delany_bazley_impedance( &
                a(1), &
                a(2), &
                z, status)
            values = 2
        case (17)
            call plane_wave_reflection_coefficient( &
                cmplx(a(1), a(2), k), &
                a(3), &
                z, status)
            values = 2
        case (18)
            call ray_radius_of_curvature( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (19)
            call ray_height( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case (20)
            call shadow_zone_distance( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case (21)
            call point_source_level( &
                a(1), &
                a(2), &
                a(3), &
                x, status)
        case (22)
            call divergence_between( &
                a(1), &
                a(2), &
                x, status)
        case (23)
            call line_source_level( &
                a(1), &
                a(2), &
                x, status)
        case (24)
            call finite_line_source_level( &
                a(1), &
                a(2), &
                a(3), &
                a(4), &
                x, status)
        case default
            error stop 'unknown function number'
        end select
        if (values == 2) then
            results = [real(real(z), real64), real(aimag(z), real64)]
        else
            results = [real(x, real64), 0.0_real64]
        end if
        if (.not. status%ok()) values = 0
    end subroutine call_f32
end program replay
