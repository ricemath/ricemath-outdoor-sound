function [result, err] = meteorological_correction(c0, source_height, receiver_height, distance)
%METEOROLOGICAL_CORRECTION  Meteorological correction in decibels.
%   RESULT = ricemath.outdoorsound.meteorological_correction(c0, source_height, receiver_height, distance)
%   [RESULT, ERR] = ricemath.outdoorsound.meteorological_correction(c0, source_height, receiver_height, distance)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     c0: scalar or array; unit: see docs/c-api.md.
%     source_height: scalar or array; unit: metres.
%     receiver_height: scalar or array; unit: metres.
%     distance: scalar or array; unit: metres.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('meteorological_correction', c0, source_height, receiver_height, distance);
    else
        result = ricemath_outdoorsound_call('meteorological_correction', c0, source_height, receiver_height, distance);
    end
end
