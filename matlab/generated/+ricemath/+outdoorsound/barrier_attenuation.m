function [result, err] = barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)
%BARRIER_ATTENUATION  Barrier attenuation with caller coefficients in decibels.
%   RESULT = ricemath.outdoorsound.barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)
%   [RESULT, ERR] = ricemath.outdoorsound.barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     path_difference: scalar or array; unit: metres.
%     wavelength: scalar or array; unit: metres.
%     c2: scalar or array; unit: see docs/c-api.md.
%     c3: scalar or array; unit: see docs/c-api.md.
%     meteorological_factor: scalar or array; unit: see docs/c-api.md.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('barrier_attenuation', path_difference, wavelength, c2, c3, meteorological_factor);
    else
        result = ricemath_outdoorsound_call('barrier_attenuation', path_difference, wavelength, c2, c3, meteorological_factor);
    end
end
