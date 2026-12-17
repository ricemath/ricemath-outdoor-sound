function result = plane_wave_reflection_coefficient(impedance, cos_angle)
%PLANE_WAVE_REFLECTION_COEFFICIENT  Plane-wave reflection coefficient; impedance is real part then imaginary part.
%   RESULT = ricemath.outdoorsound.plane_wave_reflection_coefficient(impedance, cos_angle)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     impedance: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%     cos_angle: scalar or array; unit: see docs/c-api.md.
%   Output: struct with the C fields re and im (arrays of the input shape).
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('plane_wave_reflection_coefficient', impedance, cos_angle);
end
