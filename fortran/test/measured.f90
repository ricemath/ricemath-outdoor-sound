! Given the measured calls of every in-scope procedure, when they run on the reference rows and on
! edge cases, then values, gradients, deviations, notes and errors agree with the rules.
! RICEMATH_OUTDOOR_SOUND_REFERENCE names tests/data/uncertain_reference.tsv.
program measured_test
    use, intrinsic :: iso_fortran_env, only: real64
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan, ieee_positive_inf
    use ricemath_outdoorsound
    implicit none
    character(len=8192) :: path, line, col(5)
    integer :: unit, ios, length, rows, n, nout, i, j, tab(6), p
    real(real64) :: v(8), s(8), g(8), sd, ref_sd, c(8, 8), sum2, ssum
    type(uncertain_result) :: res
    type(outdoorsound_status) :: status
    real(real64) :: plain

    call get_environment_variable('RICEMATH_OUTDOOR_SOUND_REFERENCE', path, length, ios)
    if (ios /= 0 .or. length == 0) error stop 'set RICEMATH_OUTDOOR_SOUND_REFERENCE'
    open (newunit=unit, file=trim(path), status='old', action='read')
    rows = 0
    do
        read (unit, '(a)', iostat=ios) line
        if (ios /= 0) exit
        if (line(1:1) == '#' .or. len_trim(line) == 0) cycle
        tab = 0
        n = 0
        do i = 1, len_trim(line)
            if (line(i:i) == achar(9)) then
                n = n + 1
                tab(n) = i
            end if
        end do
        col(1) = line(1:tab(1) - 1)
        col(2) = line(tab(1) + 1:tab(2) - 1)
        col(3) = line(tab(2) + 1:tab(3) - 1)
        col(4) = line(tab(3) + 1:tab(4) - 1)
        col(5) = line(tab(4) + 1:)
        nout = 1
        p = index(col(1), '.im')
        if (p > 0) then
            nout = 2
            col(1) = col(1)(1:p - 1)
        end if
        p = index(col(1), '.re')
        if (p > 0) col(1) = col(1)(1:p - 1)
        call numbers(col(2), v, n)
        call numbers(col(3), s, n)
        call numbers(col(4), g, n)
        call numbers(col(5), g(8:8), i)
        ref_sd = g(8)
        call numbers(col(4), g, n)
        rows = rows + 1
        ! Omitted correlation and an identity matrix give the same result.
        call dispatch(trim(col(1)), v(1:n), s(1:n), res, status)
        call check(status%ok(), 'status ok ' // trim(col(1)))
        call check(res%n_inputs == n, 'n_inputs')
        ssum = 0
        do i = 1, n
            call check(close(res%gradient(nout, i), g(i)), 'gradient ' // trim(col(1)))
            ssum = ssum + (g(i) * s(i))**2
        end do
        call check(close(res%std_dev(nout), ref_sd), 'std_dev ' // trim(col(1)))
        call check(close(res%std_dev(nout), sqrt(ssum)), 'variance sum ' // trim(col(1)))
        sd = res%std_dev(nout)
        c = 0
        do i = 1, n
            c(i, i) = 1
        end do
        call dispatch(trim(col(1)), v(1:n), s(1:n), res, status, c(1:n, 1:n))
        call check(status%ok() .and. abs(res%std_dev(nout) - sd) <= 0, 'identity matrix ' // trim(col(1)))
        if (n >= 2) then
            ! Full covariance sum with a nonidentity correlation.
            c(1, 2) = 0.5_real64
            c(2, 1) = 0.5_real64
            call dispatch(trim(col(1)), v(1:n), s(1:n), res, status, c(1:n, 1:n))
            call check(status%ok(), 'correlated ' // trim(col(1)))
            sum2 = 0
            do i = 1, n
                do j = 1, n
                    sum2 = sum2 + g(i) * s(i) * c(i, j) * g(j) * s(j)
                end do
            end do
            call check(close(res%std_dev(nout), sqrt(sum2)), 'covariance sum ' // trim(col(1)))
        end if
    end do
    call check(rows >= 60, 'reference rows were read')

    ! Nominal value has the bits of the plain call.
    call dispatch('point_source_level', [100.0_real64, 2.0_real64, 50.0_real64], &
        [0.5_real64, 0.1_real64, 1.0_real64], res, status)
    call point_source_level(100.0_real64, 2.0_real64, 50.0_real64, plain, status)
    call check(abs(res%value(1) - plain) <= 0, 'nominal bits')

    ! Exact inputs give zero deviation; mixed inputs ignore the exact one.
    call point_source_level(measured(100.0_real64, 0.0_real64), measured(2.0_real64, 0.0_real64), &
        measured(50.0_real64, 0.0_real64), res, status)
    call check(status%ok() .and. abs(res%std_dev(1)) <= 0, 'all exact')
    call point_source_level(measured(100.0_real64, 0.5_real64), measured(2.0_real64, 0.0_real64), &
        measured(50.0_real64, 0.0_real64), res, status)
    call check(status%ok() .and. close(res%std_dev(1), 0.5_real64), 'one measured input')

    ! Invalid standard deviations name std_dev.
    call check_bad(-1.0_real64)
    call check_bad(ieee_value(1.0_real64, ieee_positive_inf))
    call check_bad(ieee_value(1.0_real64, ieee_quiet_nan))

    ! A core error keeps its reason and does not change the result.
    res%value(1) = -7
    call line_source_level(measured(100.0_real64, 1.0_real64), measured(-5.0_real64, 0.1_real64), &
        res, status)
    call check(.not. status%ok() .and. status%reason /= '' .and. abs(res%value(1) + 7) <= 0, 'core error')

    ! Two standard deviations reach the limit: success with a near_limit note naming the input.
    call line_source_level(measured(100.0_real64, 1.0_real64), measured(1.0_real64, 0.6_real64), &
        res, status)
    call check(status%ok(), 'near limit succeeds')
    call check(iand(res%note(1), 255) == OUTDOORSOUND_NOTE_NEAR_LIMIT, 'near_limit kind')
    call check(index(note_text(res, 1), 'near_limit') > 0 .and. index(note_text(res, 1), 'distance') > 0, &
        'note text names the input')
    call check(iand(res%note(1), 255) == 1 .and. note_text(0) == 'none', 'note none')

    ! No single slope: an error, not a result.
    res%value(1) = -7
    call shadow_zone_distance(measured(0.0_real64, 0.1_real64), measured(1.0_real64, 0.0_real64), &
        measured(340.0_real64, 0.0_real64), measured(-0.1_real64, 0.0_real64), res, status)
    call check(.not. status%ok() .and. status%kind == OUTDOORSOUND_UNAVAILABLE .and. abs(res%value(1) + 7) <= 0, &
        'unavailable single output is an error')
    print '(a)', 'fortran measured: passed'

contains

    subroutine check_bad(bad)
        real(real64), intent(in) :: bad
        call point_source_level(measured(100.0_real64, 0.5_real64), measured(2.0_real64, bad), &
            measured(50.0_real64, 0.0_real64), res, status)
        call check(.not. status%ok() .and. status%kind == OUTDOORSOUND_BAD_STD_DEV .and. &
            index(status%field // status%reason, 'std_dev') > 0, 'bad std_dev')
    end subroutine check_bad

    logical function close(a, b)
        real(real64), intent(in) :: a, b
        close = abs(a - b) <= 1.0e-9_real64 * abs(b) + 1.0e-14_real64
    end function close

    subroutine check(passed, what)
        logical, intent(in) :: passed
        character(len=*), intent(in) :: what
        if (passed) return
        print '(2a)', 'failed: ', what
        error stop 1
    end subroutine check

    subroutine numbers(text, out, count)
        character(len=*), intent(in) :: text
        real(real64), intent(inout) :: out(:)
        integer, intent(out) :: count
        character(len=len(text)) :: work
        integer :: k
        work = text
        do k = 1, len(work)
            if (work(k:k) == ',') work(k:k) = ' '
        end do
        count = 0
        do
            read (work, *, iostat=ios) out(1:count + 1)
            if (ios /= 0) exit
            count = count + 1
            if (count >= size(out)) exit
        end do
    end subroutine numbers

    subroutine dispatch(name, m_v, m_s, res, status, corr)
        character(len=*), intent(in) :: name
        real(real64), intent(in) :: m_v(:), m_s(:)
        type(uncertain_result), intent(inout) :: res
        type(outdoorsound_status), intent(out) :: status
        real(real64), intent(in), optional :: corr(:, :)
        type(measured) :: m(size(m_v))
        integer :: k
        do k = 1, size(m_v)
            m(k) = measured(m_v(k), m_s(k))
        end do
        select case (name)
        case ('saturation_pressure_ratio')
            call saturation_pressure_ratio(m(1), res, status, corr)
        case ('molar_concentration_water_vapour')
            call molar_concentration_water_vapour(m(1), m(2), m(3), res, status, corr)
        case ('relaxation_frequency_oxygen')
            call relaxation_frequency_oxygen(m(1), m(2), res, status, corr)
        case ('relaxation_frequency_nitrogen')
            call relaxation_frequency_nitrogen(m(1), m(2), m(3), res, status, corr)
        case ('attenuation_coefficient')
            call attenuation_coefficient(m(1), m(2), m(3), m(4), res, status, corr)
        case ('barrier_path_difference')
            call barrier_path_difference(m(1:2), m(3:4), m(5:6), res, status, corr)
        case ('fresnel_number')
            call fresnel_number(m(1), m(2), res, status, corr)
        case ('barrier_attenuation')
            call barrier_attenuation(m(1), m(2), m(3), m(4), m(5), res, status, corr)
        case ('kurze_anderson_attenuation')
            call kurze_anderson_attenuation(m(1), res, status, corr)
        case ('meteorological_correction')
            call meteorological_correction(m(1), m(2), m(3), m(4), res, status, corr)
        case ('ground_attenuation_alternative')
            call ground_attenuation_alternative(m(1), m(2), res, status, corr)
        case ('path_length_difference')
            call path_length_difference(m(1), m(2), m(3), res, status, corr)
        case ('specular_cos_angle')
            call specular_cos_angle(m(1), m(2), m(3), res, status, corr)
        case ('two_ray_excess_attenuation')
            call two_ray_excess_attenuation(m(1), m(2), m(3), m(4), m(5:6), res, status, corr)
        case ('delany_bazley_impedance')
            call delany_bazley_impedance(m(1), m(2), res, status, corr)
        case ('plane_wave_reflection_coefficient')
            call plane_wave_reflection_coefficient(m(1:2), m(3), res, status, corr)
        case ('ray_radius_of_curvature')
            call ray_radius_of_curvature(m(1), m(2), m(3), res, status, corr)
        case ('ray_height')
            call ray_height(m(1), m(2), m(3), m(4), res, status, corr)
        case ('shadow_zone_distance')
            call shadow_zone_distance(m(1), m(2), m(3), m(4), res, status, corr)
        case ('point_source_level')
            call point_source_level(m(1), m(2), m(3), res, status, corr)
        case ('divergence_between')
            call divergence_between(m(1), m(2), res, status, corr)
        case ('line_source_level')
            call line_source_level(m(1), m(2), res, status, corr)
        case ('finite_line_source_level')
            call finite_line_source_level(m(1), m(2), m(3), m(4), res, status, corr)
        case default
            error stop 'unknown function'
        end select
    end subroutine dispatch

end program measured_test

