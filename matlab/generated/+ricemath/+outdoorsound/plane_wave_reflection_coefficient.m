function [result, err] = plane_wave_reflection_coefficient(impedance, cos_angle)
%PLANE_WAVE_REFLECTION_COEFFICIENT  Plane-wave reflection coefficient; impedance is real part then imaginary part.
%   RESULT = ricemath.outdoorsound.plane_wave_reflection_coefficient(impedance, cos_angle)
%   [RESULT, ERR] = ricemath.outdoorsound.plane_wave_reflection_coefficient(impedance, cos_angle)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     impedance: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%     cos_angle: scalar or array; unit: see docs/c-api.md.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: struct with the C fields re and im (arrays of the input shape).
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('plane_wave_reflection_coefficient', impedance, cos_angle);
    else
        result = ricemath_outdoorsound_call('plane_wave_reflection_coefficient', impedance, cos_angle);
    end
end
