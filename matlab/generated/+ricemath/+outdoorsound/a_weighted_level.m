function [result, err] = a_weighted_level(band_levels, a_corrections)
%A_WEIGHTED_LEVEL  A-weighted band energy sum in decibels.
%   RESULT = ricemath.outdoorsound.a_weighted_level(band_levels, a_corrections)
%   [RESULT, ERR] = ricemath.outdoorsound.a_weighted_level(band_levels, a_corrections)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     band_levels: real vector (empty only where the C library allows it), not broadcast; unit: see docs/c-api.md.
%     a_corrections: real vector (empty only where the C library allows it), not broadcast; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('a_weighted_level', band_levels, a_corrections);
    else
        result = ricemath_outdoorsound_call('a_weighted_level', band_levels, a_corrections);
    end
end
