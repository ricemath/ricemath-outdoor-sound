"""The level of a source behind a barrier, with atmospheric absorption and ground effect."""

from __future__ import annotations

import cmath
import math

import pyrmathoutdoorsound as ods

FREQUENCY = 500.0  # hertz
SOUND_SPEED = 343.2  # metres per second
DISTANCE = 100.0  # metres


def main() -> None:
    """Print one line for each step of the calculation."""
    wavelength = SOUND_SPEED / FREQUENCY
    alpha = ods.attenuation_coefficient(FREQUENCY, 293.15, 70.0, 101325.0)
    print(f"absorption: {alpha * DISTANCE:.4f} dB over {DISTANCE:.0f} m")
    level = ods.point_source_level(100.0, 1.0, DISTANCE)
    print(f"point source: {level:.4f} dB")

    impedance = ods.delany_bazley_impedance(FREQUENCY, 200000.0)
    cos_angle = ods.specular_cos_angle(1.0, 1.5, DISTANCE)
    reflection = ods.plane_wave_reflection_coefficient(impedance, cos_angle)
    print(f"reflection: {abs(reflection):.4f} at {cmath.phase(reflection):.4f} rad")
    wavenumber = 2.0 * math.pi / wavelength
    excess = ods.two_ray_excess_attenuation(1.0, 1.5, DISTANCE, wavenumber, reflection)
    print(f"ground effect: {excess:.4f} dB")

    path = ods.barrier_path_difference((0.0, 1.0), (40.0, 4.0), (DISTANCE, 1.5))
    number = ods.fresnel_number(path, wavelength)
    print(
        f"barrier: {ods.kurze_anderson_attenuation(number):.4f} dB for N = {number:.4f}"
    )

    try:
        ods.shadow_zone_distance(1.0, 1.5, SOUND_SPEED, 0.1)
    except ods.NoValueError as error:
        print(f"shadow zone: {error}")


if __name__ == "__main__":
    main()
