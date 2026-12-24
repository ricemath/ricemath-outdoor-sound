function [result, err] = two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)
%TWO_RAY_EXCESS_ATTENUATION  Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
%   RESULT = ricemath.outdoorsound.two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)
%   [RESULT, ERR] = ricemath.outdoorsound.two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     source_height: scalar or array; unit: metres.
%     receiver_height: scalar or array; unit: metres.
%     distance: scalar or array; unit: metres.
%     wavenumber: scalar or array; unit: see docs/c-api.md.
%     reflection: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('two_ray_excess_attenuation', source_height, receiver_height, distance, wavenumber, reflection);
    else
        result = ricemath_outdoorsound_call('two_ray_excess_attenuation', source_height, receiver_height, distance, wavenumber, reflection);
    end
end
