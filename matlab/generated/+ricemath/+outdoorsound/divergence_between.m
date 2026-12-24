function [result, err] = divergence_between(reference_distance, distance)
%DIVERGENCE_BETWEEN  Geometric divergence between two distances in decibels.
%   RESULT = ricemath.outdoorsound.divergence_between(reference_distance, distance)
%   [RESULT, ERR] = ricemath.outdoorsound.divergence_between(reference_distance, distance)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     reference_distance: scalar or array; unit: metres.
%     distance: scalar or array; unit: metres.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('divergence_between', reference_distance, distance);
    else
        result = ricemath_outdoorsound_call('divergence_between', reference_distance, distance);
    end
end
