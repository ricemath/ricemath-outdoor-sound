from collections.abc import Iterable
from fractions import Fraction
from typing import Any, NoReturn, Protocol, TypeAlias, overload

_Value: TypeAlias = Any

class _Uncertain(Protocol):
    @property
    def nominal(self) -> _Value: ...
    @property
    def std_dev(self) -> _Value: ...

class _Float32(Protocol):
    @property
    def itemsize(self) -> int: ...
    def __float__(self) -> float: ...

_Real: TypeAlias = float | int | Fraction | _Float32
_Number: TypeAlias = float | _Uncertain
_Point: TypeAlias = Iterable[_Number]
_PlainPoint: TypeAlias = Iterable[float]

__version__: str
__all__ = [
    "InvalidInputError",
    "NearLimitWarning",
    "NoValueError",
    "OutdoorSoundError",
    "UncertainInputError",
    "__version__",
    "a_weighted_level",
    "a_weighted_level_f32",
    "attenuation_coefficient",
    "attenuation_coefficient_f32",
    "barrier_attenuation",
    "barrier_attenuation_f32",
    "barrier_path_difference",
    "barrier_path_difference_f32",
    "delany_bazley_impedance",
    "delany_bazley_impedance_f32",
    "divergence_between",
    "divergence_between_f32",
    "finite_line_source_level",
    "finite_line_source_level_f32",
    "fresnel_number",
    "fresnel_number_f32",
    "ground_attenuation_alternative",
    "ground_attenuation_alternative_f32",
    "kurze_anderson_attenuation",
    "kurze_anderson_attenuation_f32",
    "line_source_level",
    "line_source_level_f32",
    "meteorological_correction",
    "meteorological_correction_f32",
    "molar_concentration_water_vapour",
    "molar_concentration_water_vapour_f32",
    "path_length_difference",
    "path_length_difference_f32",
    "plane_wave_reflection_coefficient",
    "plane_wave_reflection_coefficient_f32",
    "point_source_level",
    "point_source_level_f32",
    "ray_height",
    "ray_height_f32",
    "ray_radius_of_curvature",
    "ray_radius_of_curvature_f32",
    "receiver_level",
    "receiver_level_f32",
    "relaxation_frequency_nitrogen",
    "relaxation_frequency_nitrogen_f32",
    "relaxation_frequency_oxygen",
    "relaxation_frequency_oxygen_f32",
    "saturation_pressure_ratio",
    "saturation_pressure_ratio_f32",
    "shadow_zone_distance",
    "shadow_zone_distance_f32",
    "specular_cos_angle",
    "specular_cos_angle_f32",
    "two_ray_excess_attenuation",
    "two_ray_excess_attenuation_f32",
]

class OutdoorSoundError(Exception):
    kind: int
    kind_name: str
    name: str
    reason: str

class InvalidInputError(OutdoorSoundError, ValueError): ...
class NoValueError(OutdoorSoundError, ArithmeticError): ...

class NearLimitWarning(UserWarning):
    input: str

class UncertainInputError(TypeError): ...

@overload
def a_weighted_level(
    band_levels: Iterable[float], a_corrections: Iterable[float]
) -> float: ...
@overload
def a_weighted_level(
    band_levels: Iterable[float], a_corrections: Iterable[float]
) -> float: ...
@overload
def a_weighted_level(
    band_levels: Iterable[_Uncertain], a_corrections: Iterable[_Uncertain]
) -> NoReturn: ...
@overload
def a_weighted_level_f32(
    band_levels: Iterable[float], a_corrections: Iterable[float]
) -> float: ...
@overload
def a_weighted_level_f32(
    band_levels: Iterable[_Uncertain], a_corrections: Iterable[_Uncertain]
) -> NoReturn: ...
@overload
def attenuation_coefficient(
    frequency: float, temperature: float, relative_humidity: float, pressure: float
) -> float: ...
@overload
def attenuation_coefficient(
    frequency: _Number,
    temperature: _Number,
    relative_humidity: _Number,
    pressure: _Number,
) -> _Value: ...
@overload
def attenuation_coefficient_f32(
    frequency: float, temperature: float, relative_humidity: float, pressure: float
) -> float: ...
@overload
def attenuation_coefficient_f32(
    frequency: _Number,
    temperature: _Number,
    relative_humidity: _Number,
    pressure: _Number,
) -> _Value: ...
@overload
def barrier_attenuation(
    path_difference: float,
    wavelength: float,
    c2: float,
    c3: float,
    meteorological_factor: float,
) -> float: ...
@overload
def barrier_attenuation(
    path_difference: _Real,
    wavelength: _Real,
    c2: _Real,
    c3: _Real,
    meteorological_factor: _Real,
) -> float: ...
@overload
def barrier_attenuation(
    path_difference: _Number,
    wavelength: _Number,
    c2: _Number,
    c3: _Number,
    meteorological_factor: _Number,
) -> _Value: ...
@overload
def barrier_attenuation_f32(
    path_difference: float,
    wavelength: float,
    c2: float,
    c3: float,
    meteorological_factor: float,
) -> float: ...
@overload
def barrier_attenuation_f32(
    path_difference: _Number,
    wavelength: _Number,
    c2: _Number,
    c3: _Number,
    meteorological_factor: _Number,
) -> _Value: ...
@overload
def barrier_path_difference(
    source: _PlainPoint, edge: _PlainPoint, receiver: _PlainPoint
) -> float: ...
@overload
def barrier_path_difference(
    source: _Point, edge: _Point, receiver: _Point
) -> _Value: ...
@overload
def barrier_path_difference_f32(
    source: _PlainPoint, edge: _PlainPoint, receiver: _PlainPoint
) -> float: ...
@overload
def barrier_path_difference_f32(
    source: _Point, edge: _Point, receiver: _Point
) -> _Value: ...
@overload
def delany_bazley_impedance(frequency: float, flow_resistivity: float) -> complex: ...
@overload
def delany_bazley_impedance(frequency: _Real, flow_resistivity: _Real) -> complex: ...
@overload
def delany_bazley_impedance(
    frequency: _Number, flow_resistivity: _Number
) -> _Value: ...
@overload
def delany_bazley_impedance_f32(
    frequency: float, flow_resistivity: float
) -> complex: ...
@overload
def delany_bazley_impedance_f32(
    frequency: _Number, flow_resistivity: _Number
) -> _Value: ...
@overload
def divergence_between(reference_distance: float, distance: float) -> float: ...
@overload
def divergence_between(reference_distance: _Real, distance: _Real) -> float: ...
@overload
def divergence_between(reference_distance: _Number, distance: _Number) -> _Value: ...
@overload
def divergence_between_f32(reference_distance: float, distance: float) -> float: ...
@overload
def divergence_between_f32(
    reference_distance: _Number, distance: _Number
) -> _Value: ...
@overload
def finite_line_source_level(
    sound_power_level: float, distance: float, start: float, end: float
) -> float: ...
@overload
def finite_line_source_level(
    sound_power_level: _Real, distance: _Real, start: _Real, end: _Real
) -> float: ...
@overload
def finite_line_source_level(
    sound_power_level: _Number, distance: _Number, start: _Number, end: _Number
) -> _Value: ...
@overload
def finite_line_source_level_f32(
    sound_power_level: float, distance: float, start: float, end: float
) -> float: ...
@overload
def finite_line_source_level_f32(
    sound_power_level: _Number, distance: _Number, start: _Number, end: _Number
) -> _Value: ...
@overload
def fresnel_number(path_difference: float, wavelength: float) -> float: ...
@overload
def fresnel_number(path_difference: _Real, wavelength: _Real) -> Fraction: ...
@overload
def fresnel_number(path_difference: _Number, wavelength: _Number) -> _Value: ...
@overload
def fresnel_number_f32(path_difference: float, wavelength: float) -> float: ...
@overload
def fresnel_number_f32(path_difference: _Number, wavelength: _Number) -> _Value: ...
@overload
def ground_attenuation_alternative(mean_height: float, distance: float) -> float: ...
@overload
def ground_attenuation_alternative(mean_height: _Real, distance: _Real) -> float: ...
@overload
def ground_attenuation_alternative(
    mean_height: _Number, distance: _Number
) -> _Value: ...
@overload
def ground_attenuation_alternative_f32(
    mean_height: float, distance: float
) -> float: ...
@overload
def ground_attenuation_alternative_f32(
    mean_height: _Number, distance: _Number
) -> _Value: ...
@overload
def kurze_anderson_attenuation(fresnel_number: float) -> float: ...
@overload
def kurze_anderson_attenuation(fresnel_number: _Real) -> float: ...
@overload
def kurze_anderson_attenuation(fresnel_number: _Number) -> _Value: ...
@overload
def kurze_anderson_attenuation_f32(fresnel_number: float) -> float: ...
@overload
def kurze_anderson_attenuation_f32(fresnel_number: _Number) -> _Value: ...
@overload
def line_source_level(sound_power_level: float, distance: float) -> float: ...
@overload
def line_source_level(sound_power_level: _Real, distance: _Real) -> float: ...
@overload
def line_source_level(sound_power_level: _Number, distance: _Number) -> _Value: ...
@overload
def line_source_level_f32(sound_power_level: float, distance: float) -> float: ...
@overload
def line_source_level_f32(sound_power_level: _Number, distance: _Number) -> _Value: ...
@overload
def meteorological_correction(
    c0: float, source_height: float, receiver_height: float, distance: float
) -> float: ...
@overload
def meteorological_correction(
    c0: _Number, source_height: _Number, receiver_height: _Number, distance: _Number
) -> _Value: ...
@overload
def meteorological_correction_f32(
    c0: float, source_height: float, receiver_height: float, distance: float
) -> float: ...
@overload
def meteorological_correction_f32(
    c0: _Number, source_height: _Number, receiver_height: _Number, distance: _Number
) -> _Value: ...
@overload
def molar_concentration_water_vapour(
    relative_humidity: float, temperature: float, pressure: float
) -> float: ...
@overload
def molar_concentration_water_vapour(
    relative_humidity: _Real, temperature: _Real, pressure: _Real
) -> float: ...
@overload
def molar_concentration_water_vapour(
    relative_humidity: _Number, temperature: _Number, pressure: _Number
) -> _Value: ...
@overload
def molar_concentration_water_vapour_f32(
    relative_humidity: float, temperature: float, pressure: float
) -> float: ...
@overload
def molar_concentration_water_vapour_f32(
    relative_humidity: _Number, temperature: _Number, pressure: _Number
) -> _Value: ...
@overload
def path_length_difference(
    source_height: float, receiver_height: float, distance: float
) -> float: ...
@overload
def path_length_difference(
    source_height: _Real, receiver_height: _Real, distance: _Real
) -> float: ...
@overload
def path_length_difference(
    source_height: _Number, receiver_height: _Number, distance: _Number
) -> _Value: ...
@overload
def path_length_difference_f32(
    source_height: float, receiver_height: float, distance: float
) -> float: ...
@overload
def path_length_difference_f32(
    source_height: _Number, receiver_height: _Number, distance: _Number
) -> _Value: ...
@overload
def plane_wave_reflection_coefficient(
    impedance: complex, cos_angle: float
) -> complex: ...
@overload
def plane_wave_reflection_coefficient(
    impedance: complex, cos_angle: _Real
) -> complex: ...
@overload
def plane_wave_reflection_coefficient(
    impedance: _Number | complex, cos_angle: _Number
) -> _Value: ...
@overload
def plane_wave_reflection_coefficient_f32(
    impedance: complex, cos_angle: float
) -> complex: ...
@overload
def plane_wave_reflection_coefficient_f32(
    impedance: _Number | complex, cos_angle: _Number
) -> _Value: ...
@overload
def point_source_level(
    sound_power_level: float, directivity_factor: float, distance: float
) -> float: ...
@overload
def point_source_level(
    sound_power_level: _Real, directivity_factor: _Real, distance: _Real
) -> float: ...
@overload
def point_source_level(
    sound_power_level: _Number, directivity_factor: _Number, distance: _Number
) -> _Value: ...
@overload
def point_source_level_f32(
    sound_power_level: float, directivity_factor: float, distance: float
) -> float: ...
@overload
def point_source_level_f32(
    sound_power_level: _Number, directivity_factor: _Number, distance: _Number
) -> _Value: ...
@overload
def ray_height(
    sound_speed: float, gradient: float, launch_angle: float, distance: float
) -> float: ...
@overload
def ray_height(
    sound_speed: _Real, gradient: _Real, launch_angle: _Real, distance: _Real
) -> float: ...
@overload
def ray_height(
    sound_speed: _Number, gradient: _Number, launch_angle: _Number, distance: _Number
) -> _Value: ...
@overload
def ray_height_f32(
    sound_speed: float, gradient: float, launch_angle: float, distance: float
) -> float: ...
@overload
def ray_height_f32(
    sound_speed: _Number, gradient: _Number, launch_angle: _Number, distance: _Number
) -> _Value: ...
@overload
def ray_radius_of_curvature(
    sound_speed: float, gradient: float, launch_angle: float
) -> float: ...
@overload
def ray_radius_of_curvature(
    sound_speed: _Real, gradient: _Real, launch_angle: _Real
) -> float: ...
@overload
def ray_radius_of_curvature(
    sound_speed: _Number, gradient: _Number, launch_angle: _Number
) -> _Value: ...
@overload
def ray_radius_of_curvature_f32(
    sound_speed: float, gradient: float, launch_angle: float
) -> float: ...
@overload
def ray_radius_of_curvature_f32(
    sound_speed: _Number, gradient: _Number, launch_angle: _Number
) -> _Value: ...
@overload
def receiver_level(
    sound_power_level: float,
    directivity_correction: float,
    attenuations: Iterable[float],
) -> float: ...
@overload
def receiver_level(
    sound_power_level: _Real,
    directivity_correction: _Real,
    attenuations: Iterable[float],
) -> float: ...
@overload
def receiver_level(
    sound_power_level: _Number,
    directivity_correction: _Number,
    attenuations: Iterable[_Uncertain],
) -> NoReturn: ...
@overload
def receiver_level_f32(
    sound_power_level: float,
    directivity_correction: float,
    attenuations: Iterable[float],
) -> float: ...
@overload
def receiver_level_f32(
    sound_power_level: _Number,
    directivity_correction: _Number,
    attenuations: Iterable[_Uncertain],
) -> NoReturn: ...
@overload
def relaxation_frequency_nitrogen(
    molar_concentration: float, temperature: float, pressure: float
) -> float: ...
@overload
def relaxation_frequency_nitrogen(
    molar_concentration: _Number, temperature: _Number, pressure: _Number
) -> _Value: ...
@overload
def relaxation_frequency_nitrogen_f32(
    molar_concentration: float, temperature: float, pressure: float
) -> float: ...
@overload
def relaxation_frequency_nitrogen_f32(
    molar_concentration: _Number, temperature: _Number, pressure: _Number
) -> _Value: ...
@overload
def relaxation_frequency_oxygen(
    molar_concentration: float, pressure: float
) -> float: ...
@overload
def relaxation_frequency_oxygen(
    molar_concentration: _Number, pressure: _Number
) -> _Value: ...
@overload
def relaxation_frequency_oxygen_f32(
    molar_concentration: float, pressure: float
) -> float: ...
@overload
def relaxation_frequency_oxygen_f32(
    molar_concentration: _Number, pressure: _Number
) -> _Value: ...
@overload
def saturation_pressure_ratio(temperature: float) -> float: ...
@overload
def saturation_pressure_ratio(temperature: _Number) -> _Value: ...
@overload
def saturation_pressure_ratio_f32(temperature: float) -> float: ...
@overload
def saturation_pressure_ratio_f32(temperature: _Number) -> _Value: ...
@overload
def shadow_zone_distance(
    source_height: float, receiver_height: float, sound_speed: float, gradient: float
) -> float: ...
@overload
def shadow_zone_distance(
    source_height: _Real, receiver_height: _Real, sound_speed: _Real, gradient: _Real
) -> float: ...
@overload
def shadow_zone_distance(
    source_height: _Number,
    receiver_height: _Number,
    sound_speed: _Number,
    gradient: _Number,
) -> _Value: ...
@overload
def shadow_zone_distance_f32(
    source_height: float, receiver_height: float, sound_speed: float, gradient: float
) -> float: ...
@overload
def shadow_zone_distance_f32(
    source_height: _Number,
    receiver_height: _Number,
    sound_speed: _Number,
    gradient: _Number,
) -> _Value: ...
@overload
def specular_cos_angle(
    source_height: float, receiver_height: float, distance: float
) -> float: ...
@overload
def specular_cos_angle(
    source_height: _Real, receiver_height: _Real, distance: _Real
) -> float: ...
@overload
def specular_cos_angle(
    source_height: _Number, receiver_height: _Number, distance: _Number
) -> _Value: ...
@overload
def specular_cos_angle_f32(
    source_height: float, receiver_height: float, distance: float
) -> float: ...
@overload
def specular_cos_angle_f32(
    source_height: _Number, receiver_height: _Number, distance: _Number
) -> _Value: ...
@overload
def two_ray_excess_attenuation(
    source_height: float,
    receiver_height: float,
    distance: float,
    wavenumber: float,
    reflection: complex,
) -> float: ...
@overload
def two_ray_excess_attenuation(
    source_height: _Real,
    receiver_height: _Real,
    distance: _Real,
    wavenumber: _Real,
    reflection: complex,
) -> float: ...
@overload
def two_ray_excess_attenuation(
    source_height: _Number,
    receiver_height: _Number,
    distance: _Number,
    wavenumber: _Number,
    reflection: _Number | complex,
) -> _Value: ...
@overload
def two_ray_excess_attenuation_f32(
    source_height: float,
    receiver_height: float,
    distance: float,
    wavenumber: float,
    reflection: complex,
) -> float: ...
@overload
def two_ray_excess_attenuation_f32(
    source_height: _Number,
    receiver_height: _Number,
    distance: _Number,
    wavenumber: _Number,
    reflection: _Number | complex,
) -> _Value: ...
