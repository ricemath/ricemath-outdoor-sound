function [result, err] = point_source_level(sound_power_level, directivity_factor, distance)
%POINT_SOURCE_LEVEL  Point source sound level in decibels.
%   RESULT = ricemath.outdoorsound.point_source_level(sound_power_level, directivity_factor, distance)
%   [RESULT, ERR] = ricemath.outdoorsound.point_source_level(sound_power_level, directivity_factor, distance)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     sound_power_level: scalar or array; unit: see docs/c-api.md.
%     directivity_factor: scalar or array; unit: see docs/c-api.md.
%     distance: scalar or array; unit: metres.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('point_source_level', sound_power_level, directivity_factor, distance);
    else
        result = ricemath_outdoorsound_call('point_source_level', sound_power_level, directivity_factor, distance);
    end
end
