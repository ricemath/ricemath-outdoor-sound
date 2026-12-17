! Given input the C library rejects, when a function is called, then the caller gets a status,
! the result keeps its value and the program goes on.
program errors
    use, intrinsic :: iso_fortran_env, only: real32, real64
    use ricemath_outdoorsound
    implicit none
    type(outdoorsound_status) :: status
    real(real64) :: value, none(0), one(1)
    real(real32) :: single
    complex(real64) :: z

    value = -7
    call attenuation_coefficient(1000.0_real64, 293.15_real64, 150.0_real64, 101325.0_real64, &
        value, status)
    call check(.not. status%ok(), 'humidity above 100 is rejected')
    call check(status%kind == OUTDOORSOUND_INVALID_INPUT, 'kind')
    call check(status%position == 3 .and. status%field == 'relative_humidity', 'field')
    call check(status%reason /= '', 'reason')
    call check(error_kind(status%code) == status%kind, 'error_kind')
    call check(len(error_kind_name(status%code)) > 0, 'error_kind_name')
    call check(abs(value + 7) <= 0, 'the result is unchanged')

    single = -7
    call ray_radius_of_curvature(340.0_real32, 0.0_real32, 0.0_real32, single, status)
    call check(.not. status%ok() .and. abs(single + 7) <= 0, 'zero gradient, real32')

    z = (-7, -7)
    call delany_bazley_impedance(0.0_real64, 1000.0_real64, z, status)
    call check(.not. status%ok() .and. abs(z - (-7, -7)) <= 0, 'zero frequency')

    one = 0
    call a_weighted_level(none, none, value, status)
    call check(.not. status%ok(), 'empty band list')
    call a_weighted_level(one, none, value, status)
    call check(.not. status%ok() .and. status%reason /= '', 'lists of different length')

    call point_source_level(100.0_real64, 1.0_real64, 50.0_real64, value, status)
    call check(status%ok() .and. status%field == '' .and. abs(value + 7) > 0, 'success clears status')
    call check(version() == '0.1.1', 'version')
    print '(a)', 'fortran errors: passed'

contains

    subroutine check(passed, what)
        logical, intent(in) :: passed
        character(len=*), intent(in) :: what
        if (passed) return
        print '(2a)', 'failed: ', what
        error stop 1
    end subroutine check

end program errors
