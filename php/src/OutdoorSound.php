<?php
// DO NOT EDIT: made by tools/gen_php.py from the C headers.
declare(strict_types=1);

namespace RiceMath\OutdoorSound;

use FFI;

/** Static calls of the C library. */
final class OutdoorSound
{
    private function __construct()
    {
    }

    /** Call `rm_outdoorsound_saturation_pressure_ratio`. */
    public static function saturationPressureRatio(float $temperature): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_saturation_pressure_ratio($temperature, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_saturation_pressure_ratio_f32`. */
    public static function saturationPressureRatioF32(float $temperature): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_saturation_pressure_ratio_f32($temperature, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_molar_concentration_water_vapour`. */
    public static function molarConcentrationWaterVapour(float $relativeHumidity, float $temperature, float $pressure): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_molar_concentration_water_vapour($relativeHumidity, $temperature, $pressure, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_molar_concentration_water_vapour_f32`. */
    public static function molarConcentrationWaterVapourF32(float $relativeHumidity, float $temperature, float $pressure): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_molar_concentration_water_vapour_f32($relativeHumidity, $temperature, $pressure, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_relaxation_frequency_oxygen`. */
    public static function relaxationFrequencyOxygen(float $molarConcentration, float $pressure): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_relaxation_frequency_oxygen($molarConcentration, $pressure, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_relaxation_frequency_oxygen_f32`. */
    public static function relaxationFrequencyOxygenF32(float $molarConcentration, float $pressure): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_relaxation_frequency_oxygen_f32($molarConcentration, $pressure, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_relaxation_frequency_nitrogen`. */
    public static function relaxationFrequencyNitrogen(float $molarConcentration, float $temperature, float $pressure): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_relaxation_frequency_nitrogen($molarConcentration, $temperature, $pressure, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_relaxation_frequency_nitrogen_f32`. */
    public static function relaxationFrequencyNitrogenF32(float $molarConcentration, float $temperature, float $pressure): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_relaxation_frequency_nitrogen_f32($molarConcentration, $temperature, $pressure, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_attenuation_coefficient`. */
    public static function attenuationCoefficient(float $frequency, float $temperature, float $relativeHumidity, float $pressure): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_attenuation_coefficient($frequency, $temperature, $relativeHumidity, $pressure, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_attenuation_coefficient_f32`. */
    public static function attenuationCoefficientF32(float $frequency, float $temperature, float $relativeHumidity, float $pressure): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_attenuation_coefficient_f32($frequency, $temperature, $relativeHumidity, $pressure, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_barrier_path_difference`. */
    public static function barrierPathDifference(array $source, array $edge, array $receiver): float
    {
        $ffi = Native::ffi();
        $sourceC = Native::array($ffi, 'double', $source, 2);
        $edgeC = Native::array($ffi, 'double', $edge, 2);
        $receiverC = Native::array($ffi, 'double', $receiver, 2);
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_barrier_path_difference($sourceC, $edgeC, $receiverC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_barrier_path_difference_f32`. */
    public static function barrierPathDifferenceF32(array $source, array $edge, array $receiver): float
    {
        $ffi = Native::ffi();
        $sourceC = Native::array($ffi, 'float', $source, 2);
        $edgeC = Native::array($ffi, 'float', $edge, 2);
        $receiverC = Native::array($ffi, 'float', $receiver, 2);
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_barrier_path_difference_f32($sourceC, $edgeC, $receiverC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_fresnel_number`. */
    public static function fresnelNumber(float $pathDifference, float $wavelength): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_fresnel_number($pathDifference, $wavelength, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_fresnel_number_f32`. */
    public static function fresnelNumberF32(float $pathDifference, float $wavelength): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_fresnel_number_f32($pathDifference, $wavelength, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_barrier_attenuation`. */
    public static function barrierAttenuation(float $pathDifference, float $wavelength, float $c2, float $c3, float $meteorologicalFactor): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_barrier_attenuation($pathDifference, $wavelength, $c2, $c3, $meteorologicalFactor, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_barrier_attenuation_f32`. */
    public static function barrierAttenuationF32(float $pathDifference, float $wavelength, float $c2, float $c3, float $meteorologicalFactor): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_barrier_attenuation_f32($pathDifference, $wavelength, $c2, $c3, $meteorologicalFactor, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_kurze_anderson_attenuation`. */
    public static function kurzeAndersonAttenuation(float $fresnelNumber): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_kurze_anderson_attenuation($fresnelNumber, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_kurze_anderson_attenuation_f32`. */
    public static function kurzeAndersonAttenuationF32(float $fresnelNumber): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_kurze_anderson_attenuation_f32($fresnelNumber, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_receiver_level`. */
    public static function receiverLevel(float $soundPowerLevel, float $directivityCorrection, array $attenuations): float
    {
        $ffi = Native::ffi();
        $attenuationsC = Native::array($ffi, 'double', $attenuations);
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_receiver_level($soundPowerLevel, $directivityCorrection, $attenuationsC, count($attenuations), FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_receiver_level_f32`. */
    public static function receiverLevelF32(float $soundPowerLevel, float $directivityCorrection, array $attenuations): float
    {
        $ffi = Native::ffi();
        $attenuationsC = Native::array($ffi, 'float', $attenuations);
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_receiver_level_f32($soundPowerLevel, $directivityCorrection, $attenuationsC, count($attenuations), FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_meteorological_correction`. */
    public static function meteorologicalCorrection(float $c0, float $sourceHeight, float $receiverHeight, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_meteorological_correction($c0, $sourceHeight, $receiverHeight, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_meteorological_correction_f32`. */
    public static function meteorologicalCorrectionF32(float $c0, float $sourceHeight, float $receiverHeight, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_meteorological_correction_f32($c0, $sourceHeight, $receiverHeight, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_a_weighted_level`. */
    public static function aWeightedLevel(array $bandLevels, array $aCorrections): float
    {
        $ffi = Native::ffi();
        $bandLevelsC = Native::array($ffi, 'double', $bandLevels);
        $aCorrectionsC = Native::array($ffi, 'double', $aCorrections);
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_a_weighted_level($bandLevelsC, count($bandLevels), $aCorrectionsC, count($aCorrections), FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_a_weighted_level_f32`. */
    public static function aWeightedLevelF32(array $bandLevels, array $aCorrections): float
    {
        $ffi = Native::ffi();
        $bandLevelsC = Native::array($ffi, 'float', $bandLevels);
        $aCorrectionsC = Native::array($ffi, 'float', $aCorrections);
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_a_weighted_level_f32($bandLevelsC, count($bandLevels), $aCorrectionsC, count($aCorrections), FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_ground_attenuation_alternative`. */
    public static function groundAttenuationAlternative(float $meanHeight, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ground_attenuation_alternative($meanHeight, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_ground_attenuation_alternative_f32`. */
    public static function groundAttenuationAlternativeF32(float $meanHeight, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ground_attenuation_alternative_f32($meanHeight, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_path_length_difference`. */
    public static function pathLengthDifference(float $sourceHeight, float $receiverHeight, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_path_length_difference($sourceHeight, $receiverHeight, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_path_length_difference_f32`. */
    public static function pathLengthDifferenceF32(float $sourceHeight, float $receiverHeight, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_path_length_difference_f32($sourceHeight, $receiverHeight, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_specular_cos_angle`. */
    public static function specularCosAngle(float $sourceHeight, float $receiverHeight, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_specular_cos_angle($sourceHeight, $receiverHeight, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_specular_cos_angle_f32`. */
    public static function specularCosAngleF32(float $sourceHeight, float $receiverHeight, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_specular_cos_angle_f32($sourceHeight, $receiverHeight, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_two_ray_excess_attenuation`. */
    public static function twoRayExcessAttenuation(float $sourceHeight, float $receiverHeight, float $distance, float $wavenumber, array $reflection): float
    {
        $ffi = Native::ffi();
        $reflectionC = Native::array($ffi, 'double', $reflection, 2);
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_two_ray_excess_attenuation($sourceHeight, $receiverHeight, $distance, $wavenumber, $reflectionC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_two_ray_excess_attenuation_f32`. */
    public static function twoRayExcessAttenuationF32(float $sourceHeight, float $receiverHeight, float $distance, float $wavenumber, array $reflection): float
    {
        $ffi = Native::ffi();
        $reflectionC = Native::array($ffi, 'float', $reflection, 2);
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_two_ray_excess_attenuation_f32($sourceHeight, $receiverHeight, $distance, $wavenumber, $reflectionC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_delany_bazley_impedance`. */
    public static function delanyBazleyImpedance(float $frequency, float $flowResistivity): Complex
    {
        $ffi = Native::ffi();
        $out = $ffi->new('rm_outdoorsound_complex');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_delany_bazley_impedance($frequency, $flowResistivity, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return new Complex($out->re, $out->im);
    }

    /** Call `rm_outdoorsound_delany_bazley_impedance_f32`. */
    public static function delanyBazleyImpedanceF32(float $frequency, float $flowResistivity): Complex
    {
        $ffi = Native::ffi();
        $out = $ffi->new('rm_outdoorsound_complex_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_delany_bazley_impedance_f32($frequency, $flowResistivity, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return new Complex($out->re, $out->im);
    }

    /** Call `rm_outdoorsound_plane_wave_reflection_coefficient`. */
    public static function planeWaveReflectionCoefficient(array $impedance, float $cosAngle): Complex
    {
        $ffi = Native::ffi();
        $impedanceC = Native::array($ffi, 'double', $impedance, 2);
        $out = $ffi->new('rm_outdoorsound_complex');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_plane_wave_reflection_coefficient($impedanceC, $cosAngle, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return new Complex($out->re, $out->im);
    }

    /** Call `rm_outdoorsound_plane_wave_reflection_coefficient_f32`. */
    public static function planeWaveReflectionCoefficientF32(array $impedance, float $cosAngle): Complex
    {
        $ffi = Native::ffi();
        $impedanceC = Native::array($ffi, 'float', $impedance, 2);
        $out = $ffi->new('rm_outdoorsound_complex_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_plane_wave_reflection_coefficient_f32($impedanceC, $cosAngle, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return new Complex($out->re, $out->im);
    }

    /** Call `rm_outdoorsound_ray_radius_of_curvature`. */
    public static function rayRadiusOfCurvature(float $soundSpeed, float $gradient, float $launchAngle): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ray_radius_of_curvature($soundSpeed, $gradient, $launchAngle, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_ray_radius_of_curvature_f32`. */
    public static function rayRadiusOfCurvatureF32(float $soundSpeed, float $gradient, float $launchAngle): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ray_radius_of_curvature_f32($soundSpeed, $gradient, $launchAngle, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_ray_height`. */
    public static function rayHeight(float $soundSpeed, float $gradient, float $launchAngle, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ray_height($soundSpeed, $gradient, $launchAngle, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_ray_height_f32`. */
    public static function rayHeightF32(float $soundSpeed, float $gradient, float $launchAngle, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ray_height_f32($soundSpeed, $gradient, $launchAngle, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_shadow_zone_distance`. */
    public static function shadowZoneDistance(float $sourceHeight, float $receiverHeight, float $soundSpeed, float $gradient): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_shadow_zone_distance($sourceHeight, $receiverHeight, $soundSpeed, $gradient, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_shadow_zone_distance_f32`. */
    public static function shadowZoneDistanceF32(float $sourceHeight, float $receiverHeight, float $soundSpeed, float $gradient): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_shadow_zone_distance_f32($sourceHeight, $receiverHeight, $soundSpeed, $gradient, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_point_source_level`. */
    public static function pointSourceLevel(float $soundPowerLevel, float $directivityFactor, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_point_source_level($soundPowerLevel, $directivityFactor, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_point_source_level_f32`. */
    public static function pointSourceLevelF32(float $soundPowerLevel, float $directivityFactor, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_point_source_level_f32($soundPowerLevel, $directivityFactor, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_divergence_between`. */
    public static function divergenceBetween(float $referenceDistance, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_divergence_between($referenceDistance, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_divergence_between_f32`. */
    public static function divergenceBetweenF32(float $referenceDistance, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_divergence_between_f32($referenceDistance, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_line_source_level`. */
    public static function lineSourceLevel(float $soundPowerLevel, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_line_source_level($soundPowerLevel, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_line_source_level_f32`. */
    public static function lineSourceLevelF32(float $soundPowerLevel, float $distance): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_line_source_level_f32($soundPowerLevel, $distance, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_finite_line_source_level`. */
    public static function finiteLineSourceLevel(float $soundPowerLevel, float $distance, float $start, float $end): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('double');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_finite_line_source_level($soundPowerLevel, $distance, $start, $end, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_finite_line_source_level_f32`. */
    public static function finiteLineSourceLevelF32(float $soundPowerLevel, float $distance, float $start, float $end): float
    {
        $ffi = Native::ffi();
        $out = $ffi->new('float');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_finite_line_source_level_f32($soundPowerLevel, $distance, $start, $end, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return $out->cdata;
    }

    /** Call `rm_outdoorsound_error_kind`. */
    public static function errorKind(int $code): ErrorKind
    {
        $ffi = Native::ffi();
        return ErrorKind::fromCode($ffi->rm_outdoorsound_error_kind($code));
    }

    /** Call `rm_outdoorsound_error_kind_name`. */
    public static function errorKindName(int $code): string
    {
        $ffi = Native::ffi();
        return Native::text($ffi->rm_outdoorsound_error_kind_name($code));
    }

    /** Call `rm_outdoorsound_version`. */
    public static function version(): string
    {
        $ffi = Native::ffi();
        return Native::text($ffi->rm_outdoorsound_version());
    }

    /** Call `rm_outdoorsound_saturation_pressure_ratio_propagate`. */
    public static function saturationPressureRatioPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 1);
        Native::checkLength('stdDevs', $stdDevs, 1);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 1);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[1]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_saturation_pressure_ratio_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 1));
    }

    /** Call `rm_outdoorsound_saturation_pressure_ratio_propagate_f32`. */
    public static function saturationPressureRatioPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 1);
        Native::checkLength('stdDevs', $stdDevs, 1);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 1);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[1]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_saturation_pressure_ratio_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 1));
    }

    /** Call `rm_outdoorsound_molar_concentration_water_vapour_propagate`. */
    public static function molarConcentrationWaterVapourPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_molar_concentration_water_vapour_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_molar_concentration_water_vapour_propagate_f32`. */
    public static function molarConcentrationWaterVapourPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_molar_concentration_water_vapour_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_relaxation_frequency_oxygen_propagate`. */
    public static function relaxationFrequencyOxygenPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_relaxation_frequency_oxygen_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_relaxation_frequency_oxygen_propagate_f32`. */
    public static function relaxationFrequencyOxygenPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_relaxation_frequency_oxygen_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_relaxation_frequency_nitrogen_propagate`. */
    public static function relaxationFrequencyNitrogenPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_relaxation_frequency_nitrogen_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_relaxation_frequency_nitrogen_propagate_f32`. */
    public static function relaxationFrequencyNitrogenPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_relaxation_frequency_nitrogen_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_attenuation_coefficient_propagate`. */
    public static function attenuationCoefficientPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_attenuation_coefficient_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoorsound_attenuation_coefficient_propagate_f32`. */
    public static function attenuationCoefficientPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_attenuation_coefficient_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoorsound_fresnel_number_propagate`. */
    public static function fresnelNumberPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_fresnel_number_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_fresnel_number_propagate_f32`. */
    public static function fresnelNumberPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_fresnel_number_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_barrier_attenuation_propagate`. */
    public static function barrierAttenuationPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 5);
        Native::checkLength('stdDevs', $stdDevs, 5);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 25);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[5]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_barrier_attenuation_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 5));
    }

    /** Call `rm_outdoorsound_barrier_attenuation_propagate_f32`. */
    public static function barrierAttenuationPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 5);
        Native::checkLength('stdDevs', $stdDevs, 5);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 25);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[5]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_barrier_attenuation_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 5));
    }

    /** Call `rm_outdoorsound_barrier_path_difference_propagate`. */
    public static function barrierPathDifferencePropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 6);
        Native::checkLength('stdDevs', $stdDevs, 6);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 36);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[6]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_barrier_path_difference_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 6));
    }

    /** Call `rm_outdoorsound_barrier_path_difference_propagate_f32`. */
    public static function barrierPathDifferencePropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 6);
        Native::checkLength('stdDevs', $stdDevs, 6);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 36);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[6]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_barrier_path_difference_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 6));
    }

    /** Call `rm_outdoorsound_kurze_anderson_attenuation_propagate`. */
    public static function kurzeAndersonAttenuationPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 1);
        Native::checkLength('stdDevs', $stdDevs, 1);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 1);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[1]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_kurze_anderson_attenuation_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 1));
    }

    /** Call `rm_outdoorsound_kurze_anderson_attenuation_propagate_f32`. */
    public static function kurzeAndersonAttenuationPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 1);
        Native::checkLength('stdDevs', $stdDevs, 1);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 1);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[1]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_kurze_anderson_attenuation_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 1));
    }

    /** Call `rm_outdoorsound_meteorological_correction_propagate`. */
    public static function meteorologicalCorrectionPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_meteorological_correction_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoorsound_meteorological_correction_propagate_f32`. */
    public static function meteorologicalCorrectionPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_meteorological_correction_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoorsound_ground_attenuation_alternative_propagate`. */
    public static function groundAttenuationAlternativePropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ground_attenuation_alternative_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_ground_attenuation_alternative_propagate_f32`. */
    public static function groundAttenuationAlternativePropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ground_attenuation_alternative_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_path_length_difference_propagate`. */
    public static function pathLengthDifferencePropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_path_length_difference_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_path_length_difference_propagate_f32`. */
    public static function pathLengthDifferencePropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_path_length_difference_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_specular_cos_angle_propagate`. */
    public static function specularCosAnglePropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_specular_cos_angle_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_specular_cos_angle_propagate_f32`. */
    public static function specularCosAnglePropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_specular_cos_angle_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_two_ray_excess_attenuation_propagate`. */
    public static function twoRayExcessAttenuationPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 6);
        Native::checkLength('stdDevs', $stdDevs, 6);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 36);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[6]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_two_ray_excess_attenuation_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 6));
    }

    /** Call `rm_outdoorsound_two_ray_excess_attenuation_propagate_f32`. */
    public static function twoRayExcessAttenuationPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 6);
        Native::checkLength('stdDevs', $stdDevs, 6);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 36);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[6]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_two_ray_excess_attenuation_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 6));
    }

    /** Call `rm_outdoorsound_delany_bazley_impedance_propagate`. */
    public static function delanyBazleyImpedancePropagate(array $values, array $stdDevs, ?array $correlation = null): ComplexUncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[2]');
        $gradient = $ffi->new('double[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_delany_bazley_impedance_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return new ComplexUncertainResult(UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2)), UncertainResult::fromNative($out[1], Native::list($gradient, 2, 2)));
    }

    /** Call `rm_outdoorsound_delany_bazley_impedance_propagate_f32`. */
    public static function delanyBazleyImpedancePropagateF32(array $values, array $stdDevs, ?array $correlation = null): ComplexUncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[2]');
        $gradient = $ffi->new('float[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_delany_bazley_impedance_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return new ComplexUncertainResult(UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2)), UncertainResult::fromNative($out[1], Native::list($gradient, 2, 2)));
    }

    /** Call `rm_outdoorsound_plane_wave_reflection_coefficient_propagate`. */
    public static function planeWaveReflectionCoefficientPropagate(array $values, array $stdDevs, ?array $correlation = null): ComplexUncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[2]');
        $gradient = $ffi->new('double[6]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_plane_wave_reflection_coefficient_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return new ComplexUncertainResult(UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3)), UncertainResult::fromNative($out[1], Native::list($gradient, 3, 3)));
    }

    /** Call `rm_outdoorsound_plane_wave_reflection_coefficient_propagate_f32`. */
    public static function planeWaveReflectionCoefficientPropagateF32(array $values, array $stdDevs, ?array $correlation = null): ComplexUncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[2]');
        $gradient = $ffi->new('float[6]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_plane_wave_reflection_coefficient_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return new ComplexUncertainResult(UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3)), UncertainResult::fromNative($out[1], Native::list($gradient, 3, 3)));
    }

    /** Call `rm_outdoorsound_ray_radius_of_curvature_propagate`. */
    public static function rayRadiusOfCurvaturePropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ray_radius_of_curvature_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_ray_radius_of_curvature_propagate_f32`. */
    public static function rayRadiusOfCurvaturePropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ray_radius_of_curvature_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_ray_height_propagate`. */
    public static function rayHeightPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ray_height_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoorsound_ray_height_propagate_f32`. */
    public static function rayHeightPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_ray_height_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoorsound_shadow_zone_distance_propagate`. */
    public static function shadowZoneDistancePropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_shadow_zone_distance_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoorsound_shadow_zone_distance_propagate_f32`. */
    public static function shadowZoneDistancePropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_shadow_zone_distance_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoorsound_point_source_level_propagate`. */
    public static function pointSourceLevelPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_point_source_level_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_point_source_level_propagate_f32`. */
    public static function pointSourceLevelPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 3);
        Native::checkLength('stdDevs', $stdDevs, 3);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 9);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[3]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_point_source_level_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 3));
    }

    /** Call `rm_outdoorsound_divergence_between_propagate`. */
    public static function divergenceBetweenPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_divergence_between_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_divergence_between_propagate_f32`. */
    public static function divergenceBetweenPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_divergence_between_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_line_source_level_propagate`. */
    public static function lineSourceLevelPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_line_source_level_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_line_source_level_propagate_f32`. */
    public static function lineSourceLevelPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 2);
        Native::checkLength('stdDevs', $stdDevs, 2);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 4);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[2]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_line_source_level_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 2));
    }

    /** Call `rm_outdoorsound_finite_line_source_level_propagate`. */
    public static function finiteLineSourceLevelPropagate(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'double', $values);
        $stdDevsC = Native::array($ffi, 'double', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'double', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain[1]');
        $gradient = $ffi->new('double[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_finite_line_source_level_propagate($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoorsound_finite_line_source_level_propagate_f32`. */
    public static function finiteLineSourceLevelPropagateF32(array $values, array $stdDevs, ?array $correlation = null): UncertainResult
    {
        $ffi = Native::ffi();
        Native::checkLength('values', $values, 4);
        Native::checkLength('stdDevs', $stdDevs, 4);
        if ($correlation !== null) {
            Native::checkLength('correlation', $correlation, 16);
        }
        $valuesC = Native::array($ffi, 'float', $values);
        $stdDevsC = Native::array($ffi, 'float', $stdDevs);
        $correlationC = $correlation === null
            ? null
            : Native::array($ffi, 'float', $correlation);
        $out = $ffi->new('rm_outdoorsound_uncertain_f32[1]');
        $gradient = $ffi->new('float[4]');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoorsound_finite_line_source_level_propagate_f32($valuesC, $stdDevsC, $correlationC, $out, $gradient, FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out[0], Native::list($gradient, 0, 4));
    }

    /** Call `rm_outdoor_sound_saturation_pressure_ratio_u`. */
    public static function saturationPressureRatioMeasured(Measured $temperature): UncertainResult
    {
        $ffi = Native::ffi();
        $temperatureC = $temperature->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_saturation_pressure_ratio_u($temperatureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_saturation_pressure_ratio_f32_u`. */
    public static function saturationPressureRatioMeasuredF32(Measured $temperature): UncertainResult
    {
        $ffi = Native::ffi();
        $temperatureC = $temperature->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_saturation_pressure_ratio_f32_u($temperatureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_molar_concentration_water_vapour_u`. */
    public static function molarConcentrationWaterVapourMeasured(Measured $relativeHumidity, Measured $temperature, Measured $pressure): UncertainResult
    {
        $ffi = Native::ffi();
        $relativeHumidityC = $relativeHumidity->toNative($ffi, 'rm_outdoorsound_measured');
        $temperatureC = $temperature->toNative($ffi, 'rm_outdoorsound_measured');
        $pressureC = $pressure->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_molar_concentration_water_vapour_u($relativeHumidityC, $temperatureC, $pressureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_molar_concentration_water_vapour_f32_u`. */
    public static function molarConcentrationWaterVapourMeasuredF32(Measured $relativeHumidity, Measured $temperature, Measured $pressure): UncertainResult
    {
        $ffi = Native::ffi();
        $relativeHumidityC = $relativeHumidity->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $temperatureC = $temperature->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $pressureC = $pressure->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_molar_concentration_water_vapour_f32_u($relativeHumidityC, $temperatureC, $pressureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_relaxation_frequency_oxygen_u`. */
    public static function relaxationFrequencyOxygenMeasured(Measured $molarConcentration, Measured $pressure): UncertainResult
    {
        $ffi = Native::ffi();
        $molarConcentrationC = $molarConcentration->toNative($ffi, 'rm_outdoorsound_measured');
        $pressureC = $pressure->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_relaxation_frequency_oxygen_u($molarConcentrationC, $pressureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_relaxation_frequency_oxygen_f32_u`. */
    public static function relaxationFrequencyOxygenMeasuredF32(Measured $molarConcentration, Measured $pressure): UncertainResult
    {
        $ffi = Native::ffi();
        $molarConcentrationC = $molarConcentration->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $pressureC = $pressure->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_relaxation_frequency_oxygen_f32_u($molarConcentrationC, $pressureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_relaxation_frequency_nitrogen_u`. */
    public static function relaxationFrequencyNitrogenMeasured(Measured $molarConcentration, Measured $temperature, Measured $pressure): UncertainResult
    {
        $ffi = Native::ffi();
        $molarConcentrationC = $molarConcentration->toNative($ffi, 'rm_outdoorsound_measured');
        $temperatureC = $temperature->toNative($ffi, 'rm_outdoorsound_measured');
        $pressureC = $pressure->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_relaxation_frequency_nitrogen_u($molarConcentrationC, $temperatureC, $pressureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_relaxation_frequency_nitrogen_f32_u`. */
    public static function relaxationFrequencyNitrogenMeasuredF32(Measured $molarConcentration, Measured $temperature, Measured $pressure): UncertainResult
    {
        $ffi = Native::ffi();
        $molarConcentrationC = $molarConcentration->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $temperatureC = $temperature->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $pressureC = $pressure->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_relaxation_frequency_nitrogen_f32_u($molarConcentrationC, $temperatureC, $pressureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_attenuation_coefficient_u`. */
    public static function attenuationCoefficientMeasured(Measured $frequency, Measured $temperature, Measured $relativeHumidity, Measured $pressure): UncertainResult
    {
        $ffi = Native::ffi();
        $frequencyC = $frequency->toNative($ffi, 'rm_outdoorsound_measured');
        $temperatureC = $temperature->toNative($ffi, 'rm_outdoorsound_measured');
        $relativeHumidityC = $relativeHumidity->toNative($ffi, 'rm_outdoorsound_measured');
        $pressureC = $pressure->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_attenuation_coefficient_u($frequencyC, $temperatureC, $relativeHumidityC, $pressureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_attenuation_coefficient_f32_u`. */
    public static function attenuationCoefficientMeasuredF32(Measured $frequency, Measured $temperature, Measured $relativeHumidity, Measured $pressure): UncertainResult
    {
        $ffi = Native::ffi();
        $frequencyC = $frequency->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $temperatureC = $temperature->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $relativeHumidityC = $relativeHumidity->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $pressureC = $pressure->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_attenuation_coefficient_f32_u($frequencyC, $temperatureC, $relativeHumidityC, $pressureC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_fresnel_number_u`. */
    public static function fresnelNumberMeasured(Measured $pathDifference, Measured $wavelength): UncertainResult
    {
        $ffi = Native::ffi();
        $pathDifferenceC = $pathDifference->toNative($ffi, 'rm_outdoorsound_measured');
        $wavelengthC = $wavelength->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_fresnel_number_u($pathDifferenceC, $wavelengthC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_fresnel_number_f32_u`. */
    public static function fresnelNumberMeasuredF32(Measured $pathDifference, Measured $wavelength): UncertainResult
    {
        $ffi = Native::ffi();
        $pathDifferenceC = $pathDifference->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $wavelengthC = $wavelength->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_fresnel_number_f32_u($pathDifferenceC, $wavelengthC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_barrier_attenuation_u`. */
    public static function barrierAttenuationMeasured(Measured $pathDifference, Measured $wavelength, Measured $c2, Measured $c3, Measured $meteorologicalFactor): UncertainResult
    {
        $ffi = Native::ffi();
        $pathDifferenceC = $pathDifference->toNative($ffi, 'rm_outdoorsound_measured');
        $wavelengthC = $wavelength->toNative($ffi, 'rm_outdoorsound_measured');
        $c2C = $c2->toNative($ffi, 'rm_outdoorsound_measured');
        $c3C = $c3->toNative($ffi, 'rm_outdoorsound_measured');
        $meteorologicalFactorC = $meteorologicalFactor->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_barrier_attenuation_u($pathDifferenceC, $wavelengthC, $c2C, $c3C, $meteorologicalFactorC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_barrier_attenuation_f32_u`. */
    public static function barrierAttenuationMeasuredF32(Measured $pathDifference, Measured $wavelength, Measured $c2, Measured $c3, Measured $meteorologicalFactor): UncertainResult
    {
        $ffi = Native::ffi();
        $pathDifferenceC = $pathDifference->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $wavelengthC = $wavelength->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $c2C = $c2->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $c3C = $c3->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $meteorologicalFactorC = $meteorologicalFactor->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_barrier_attenuation_f32_u($pathDifferenceC, $wavelengthC, $c2C, $c3C, $meteorologicalFactorC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_barrier_path_difference_u`. */
    public static function barrierPathDifferenceMeasured(MeasuredComplex $source, MeasuredComplex $edge, MeasuredComplex $receiver): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceC = $source->toNative($ffi, 'rm_outdoorsound_measured_complex');
        $edgeC = $edge->toNative($ffi, 'rm_outdoorsound_measured_complex');
        $receiverC = $receiver->toNative($ffi, 'rm_outdoorsound_measured_complex');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_barrier_path_difference_u(FFI::addr($sourceC), FFI::addr($edgeC), FFI::addr($receiverC), FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_barrier_path_difference_f32_u`. */
    public static function barrierPathDifferenceMeasuredF32(MeasuredComplex $source, MeasuredComplex $edge, MeasuredComplex $receiver): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceC = $source->toNative($ffi, 'rm_outdoorsound_measured_complex_f32');
        $edgeC = $edge->toNative($ffi, 'rm_outdoorsound_measured_complex_f32');
        $receiverC = $receiver->toNative($ffi, 'rm_outdoorsound_measured_complex_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_barrier_path_difference_f32_u(FFI::addr($sourceC), FFI::addr($edgeC), FFI::addr($receiverC), FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_kurze_anderson_attenuation_u`. */
    public static function kurzeAndersonAttenuationMeasured(Measured $fresnelNumber): UncertainResult
    {
        $ffi = Native::ffi();
        $fresnelNumberC = $fresnelNumber->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_kurze_anderson_attenuation_u($fresnelNumberC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_kurze_anderson_attenuation_f32_u`. */
    public static function kurzeAndersonAttenuationMeasuredF32(Measured $fresnelNumber): UncertainResult
    {
        $ffi = Native::ffi();
        $fresnelNumberC = $fresnelNumber->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_kurze_anderson_attenuation_f32_u($fresnelNumberC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_meteorological_correction_u`. */
    public static function meteorologicalCorrectionMeasured(Measured $c0, Measured $sourceHeight, Measured $receiverHeight, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $c0C = $c0->toNative($ffi, 'rm_outdoorsound_measured');
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_meteorological_correction_u($c0C, $sourceHeightC, $receiverHeightC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_meteorological_correction_f32_u`. */
    public static function meteorologicalCorrectionMeasuredF32(Measured $c0, Measured $sourceHeight, Measured $receiverHeight, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $c0C = $c0->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_meteorological_correction_f32_u($c0C, $sourceHeightC, $receiverHeightC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_ground_attenuation_alternative_u`. */
    public static function groundAttenuationAlternativeMeasured(Measured $meanHeight, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $meanHeightC = $meanHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_ground_attenuation_alternative_u($meanHeightC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_ground_attenuation_alternative_f32_u`. */
    public static function groundAttenuationAlternativeMeasuredF32(Measured $meanHeight, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $meanHeightC = $meanHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_ground_attenuation_alternative_f32_u($meanHeightC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_path_length_difference_u`. */
    public static function pathLengthDifferenceMeasured(Measured $sourceHeight, Measured $receiverHeight, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_path_length_difference_u($sourceHeightC, $receiverHeightC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_path_length_difference_f32_u`. */
    public static function pathLengthDifferenceMeasuredF32(Measured $sourceHeight, Measured $receiverHeight, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_path_length_difference_f32_u($sourceHeightC, $receiverHeightC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_specular_cos_angle_u`. */
    public static function specularCosAngleMeasured(Measured $sourceHeight, Measured $receiverHeight, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_specular_cos_angle_u($sourceHeightC, $receiverHeightC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_specular_cos_angle_f32_u`. */
    public static function specularCosAngleMeasuredF32(Measured $sourceHeight, Measured $receiverHeight, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_specular_cos_angle_f32_u($sourceHeightC, $receiverHeightC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_two_ray_excess_attenuation_u`. */
    public static function twoRayExcessAttenuationMeasured(Measured $sourceHeight, Measured $receiverHeight, Measured $distance, Measured $wavenumber, MeasuredComplex $reflection): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $wavenumberC = $wavenumber->toNative($ffi, 'rm_outdoorsound_measured');
        $reflectionC = $reflection->toNative($ffi, 'rm_outdoorsound_measured_complex');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_two_ray_excess_attenuation_u($sourceHeightC, $receiverHeightC, $distanceC, $wavenumberC, FFI::addr($reflectionC), FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_two_ray_excess_attenuation_f32_u`. */
    public static function twoRayExcessAttenuationMeasuredF32(Measured $sourceHeight, Measured $receiverHeight, Measured $distance, Measured $wavenumber, MeasuredComplex $reflection): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $wavenumberC = $wavenumber->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $reflectionC = $reflection->toNative($ffi, 'rm_outdoorsound_measured_complex_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_two_ray_excess_attenuation_f32_u($sourceHeightC, $receiverHeightC, $distanceC, $wavenumberC, FFI::addr($reflectionC), FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_delany_bazley_impedance_u`. */
    public static function delanyBazleyImpedanceMeasured(Measured $frequency, Measured $flowResistivity): ComplexUncertainResult
    {
        $ffi = Native::ffi();
        $frequencyC = $frequency->toNative($ffi, 'rm_outdoorsound_measured');
        $flowResistivityC = $flowResistivity->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain_complex');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_delany_bazley_impedance_u($frequencyC, $flowResistivityC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return ComplexUncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_delany_bazley_impedance_f32_u`. */
    public static function delanyBazleyImpedanceMeasuredF32(Measured $frequency, Measured $flowResistivity): ComplexUncertainResult
    {
        $ffi = Native::ffi();
        $frequencyC = $frequency->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $flowResistivityC = $flowResistivity->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_complex_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_delany_bazley_impedance_f32_u($frequencyC, $flowResistivityC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return ComplexUncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_plane_wave_reflection_coefficient_u`. */
    public static function planeWaveReflectionCoefficientMeasured(MeasuredComplex $impedance, Measured $cosAngle): ComplexUncertainResult
    {
        $ffi = Native::ffi();
        $impedanceC = $impedance->toNative($ffi, 'rm_outdoorsound_measured_complex');
        $cosAngleC = $cosAngle->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain_complex');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_plane_wave_reflection_coefficient_u(FFI::addr($impedanceC), $cosAngleC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return ComplexUncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_plane_wave_reflection_coefficient_f32_u`. */
    public static function planeWaveReflectionCoefficientMeasuredF32(MeasuredComplex $impedance, Measured $cosAngle): ComplexUncertainResult
    {
        $ffi = Native::ffi();
        $impedanceC = $impedance->toNative($ffi, 'rm_outdoorsound_measured_complex_f32');
        $cosAngleC = $cosAngle->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_complex_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_plane_wave_reflection_coefficient_f32_u(FFI::addr($impedanceC), $cosAngleC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return ComplexUncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_ray_radius_of_curvature_u`. */
    public static function rayRadiusOfCurvatureMeasured(Measured $soundSpeed, Measured $gradient, Measured $launchAngle): UncertainResult
    {
        $ffi = Native::ffi();
        $soundSpeedC = $soundSpeed->toNative($ffi, 'rm_outdoorsound_measured');
        $gradientC = $gradient->toNative($ffi, 'rm_outdoorsound_measured');
        $launchAngleC = $launchAngle->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_ray_radius_of_curvature_u($soundSpeedC, $gradientC, $launchAngleC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_ray_radius_of_curvature_f32_u`. */
    public static function rayRadiusOfCurvatureMeasuredF32(Measured $soundSpeed, Measured $gradient, Measured $launchAngle): UncertainResult
    {
        $ffi = Native::ffi();
        $soundSpeedC = $soundSpeed->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $gradientC = $gradient->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $launchAngleC = $launchAngle->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_ray_radius_of_curvature_f32_u($soundSpeedC, $gradientC, $launchAngleC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_ray_height_u`. */
    public static function rayHeightMeasured(Measured $soundSpeed, Measured $gradient, Measured $launchAngle, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $soundSpeedC = $soundSpeed->toNative($ffi, 'rm_outdoorsound_measured');
        $gradientC = $gradient->toNative($ffi, 'rm_outdoorsound_measured');
        $launchAngleC = $launchAngle->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_ray_height_u($soundSpeedC, $gradientC, $launchAngleC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_ray_height_f32_u`. */
    public static function rayHeightMeasuredF32(Measured $soundSpeed, Measured $gradient, Measured $launchAngle, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $soundSpeedC = $soundSpeed->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $gradientC = $gradient->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $launchAngleC = $launchAngle->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_ray_height_f32_u($soundSpeedC, $gradientC, $launchAngleC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_shadow_zone_distance_u`. */
    public static function shadowZoneDistanceMeasured(Measured $sourceHeight, Measured $receiverHeight, Measured $soundSpeed, Measured $gradient): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured');
        $soundSpeedC = $soundSpeed->toNative($ffi, 'rm_outdoorsound_measured');
        $gradientC = $gradient->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_shadow_zone_distance_u($sourceHeightC, $receiverHeightC, $soundSpeedC, $gradientC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_shadow_zone_distance_f32_u`. */
    public static function shadowZoneDistanceMeasuredF32(Measured $sourceHeight, Measured $receiverHeight, Measured $soundSpeed, Measured $gradient): UncertainResult
    {
        $ffi = Native::ffi();
        $sourceHeightC = $sourceHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $receiverHeightC = $receiverHeight->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $soundSpeedC = $soundSpeed->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $gradientC = $gradient->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_shadow_zone_distance_f32_u($sourceHeightC, $receiverHeightC, $soundSpeedC, $gradientC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_point_source_level_u`. */
    public static function pointSourceLevelMeasured(Measured $soundPowerLevel, Measured $directivityFactor, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $soundPowerLevelC = $soundPowerLevel->toNative($ffi, 'rm_outdoorsound_measured');
        $directivityFactorC = $directivityFactor->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_point_source_level_u($soundPowerLevelC, $directivityFactorC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_point_source_level_f32_u`. */
    public static function pointSourceLevelMeasuredF32(Measured $soundPowerLevel, Measured $directivityFactor, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $soundPowerLevelC = $soundPowerLevel->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $directivityFactorC = $directivityFactor->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_point_source_level_f32_u($soundPowerLevelC, $directivityFactorC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_divergence_between_u`. */
    public static function divergenceBetweenMeasured(Measured $referenceDistance, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $referenceDistanceC = $referenceDistance->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_divergence_between_u($referenceDistanceC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_divergence_between_f32_u`. */
    public static function divergenceBetweenMeasuredF32(Measured $referenceDistance, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $referenceDistanceC = $referenceDistance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_divergence_between_f32_u($referenceDistanceC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_line_source_level_u`. */
    public static function lineSourceLevelMeasured(Measured $soundPowerLevel, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $soundPowerLevelC = $soundPowerLevel->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_line_source_level_u($soundPowerLevelC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_line_source_level_f32_u`. */
    public static function lineSourceLevelMeasuredF32(Measured $soundPowerLevel, Measured $distance): UncertainResult
    {
        $ffi = Native::ffi();
        $soundPowerLevelC = $soundPowerLevel->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_line_source_level_f32_u($soundPowerLevelC, $distanceC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_finite_line_source_level_u`. */
    public static function finiteLineSourceLevelMeasured(Measured $soundPowerLevel, Measured $distance, Measured $start, Measured $end): UncertainResult
    {
        $ffi = Native::ffi();
        $soundPowerLevelC = $soundPowerLevel->toNative($ffi, 'rm_outdoorsound_measured');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured');
        $startC = $start->toNative($ffi, 'rm_outdoorsound_measured');
        $endC = $end->toNative($ffi, 'rm_outdoorsound_measured');
        $out = $ffi->new('rm_outdoorsound_uncertain');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_finite_line_source_level_u($soundPowerLevelC, $distanceC, $startC, $endC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_finite_line_source_level_f32_u`. */
    public static function finiteLineSourceLevelMeasuredF32(Measured $soundPowerLevel, Measured $distance, Measured $start, Measured $end): UncertainResult
    {
        $ffi = Native::ffi();
        $soundPowerLevelC = $soundPowerLevel->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $distanceC = $distance->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $startC = $start->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $endC = $end->toNative($ffi, 'rm_outdoorsound_measured_f32');
        $out = $ffi->new('rm_outdoorsound_uncertain_f32');
        $detail = $ffi->new('rm_outdoorsound_error_detail');
        $code = $ffi->rm_outdoor_sound_finite_line_source_level_f32_u($soundPowerLevelC, $distanceC, $startC, $endC, FFI::addr($out), FFI::addr($detail));
        if ($code !== 0) {
            throw OutdoorSoundException::fromDetail($code, $detail);
        }
        return UncertainResult::fromNative($out);
    }

    /** Call `rm_outdoor_sound_note_text`. */
    public static function noteText(int $note): string
    {
        $ffi = Native::ffi();
        return Native::text($ffi->rm_outdoor_sound_note_text($note));
    }
}
