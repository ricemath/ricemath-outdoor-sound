# Withdrawn functions

## What is withdrawn and why

Five functions and their uncertainty forms are withdrawn. The full list, with one reason for each name, is in [withdrawn.txt](withdrawn.txt).

- `attenuation_coefficient`, `relaxation_frequency_oxygen`, `relaxation_frequency_nitrogen` and `saturation_pressure_ratio`: the free reports repeat the fitted numbers of a paid standard, and the original papers were not read.
- `meteorological_correction`: the only free source has an unclear copyright status.
- The forms `*_propagate` and `*_u` of these five go with them.

This is caution. It is no statement that the code infringed a right.

These functions stay and keep their values: `molar_concentration_water_vapour`, `barrier_attenuation`, `barrier_path_difference`, `fresnel_number`, `kurze_anderson_attenuation`, `a_weighted_level`, `ground_attenuation_alternative` and `receiver_level`. The caller gives the air absorption and the correction to `receiver_level` as numbers.

## The decision

Owner decision of 2026-12-25: this library uses only public academic, government and open source works. Functions without a clear free source are withdrawn, to respect the rights of other people.

## What a user can do

- Give the value as an input. For example, pass the air absorption and the weather correction to `receiver_level` as numbers.
- Use the standard that you own, with your own copy and your own licence.

## What must be true before a function can come back

1. A free source was read, and the origin of each number is written down.
2. The owner writes a new decision.

Until then, nobody implements, repairs, extends, tests for values or ports these functions, and nobody adds them to a language.
