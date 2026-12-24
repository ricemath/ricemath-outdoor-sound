function [result, err] = finite_line_source_level(sound_power_level, distance, start, end_)
%FINITE_LINE_SOURCE_LEVEL  Finite line source level in decibels.
%   RESULT = ricemath.outdoorsound.finite_line_source_level(sound_power_level, distance, start, end_)
%   [RESULT, ERR] = ricemath.outdoorsound.finite_line_source_level(sound_power_level, distance, start, end_)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     sound_power_level: scalar or array; unit: see docs/c-api.md.
%     distance: scalar or array; unit: metres.
%     start: scalar or array; unit: see docs/c-api.md.
%     end_: scalar or array; unit: see docs/c-api.md.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('finite_line_source_level', sound_power_level, distance, start, end_);
    else
        result = ricemath_outdoorsound_call('finite_line_source_level', sound_power_level, distance, start, end_);
    end
end
