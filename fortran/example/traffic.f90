program traffic
    use, intrinsic :: iso_fortran_env, only: real64
    use ricemath_outdoorsound
    implicit none
    type(outdoorsound_status) :: status
    real(real64) :: level, loss_per_metre, at_listener

    ! A small source of 100 dB sound power, 50 m from the listener.
    call point_source_level(100.0_real64, 1.0_real64, 50.0_real64, level, status)
    if (.not. status%ok()) error stop 'spreading failed'
    ! Air loss at 1000 Hz, 20 degrees Celsius, 50 percent humidity.
    call attenuation_coefficient(1000.0_real64, 293.15_real64, 50.0_real64, 101325.0_real64, &
        loss_per_metre, status)
    if (.not. status%ok()) error stop 'air loss failed'
    at_listener = level - loss_per_metre * 50.0_real64
    print '(a, f0.2, a)', 'after spreading: ', level, ' dB'
    print '(a, f0.2, a)', 'at the listener: ', at_listener, ' dB'

    ! A wrong input does not stop the program.
    call attenuation_coefficient(1000.0_real64, 293.15_real64, 150.0_real64, 101325.0_real64, &
        loss_per_metre, status)
    print '(4a)', 'error in ', trim(status%field), ': ', trim(status%reason)
end program traffic
