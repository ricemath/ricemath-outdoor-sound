function [result, err] = barrier_path_difference(source, edge, receiver)
%BARRIER_PATH_DIFFERENCE  Signed path difference over a thin barrier edge.
%   RESULT = ricemath.outdoorsound.barrier_path_difference(source, edge, receiver)
%   [RESULT, ERR] = ricemath.outdoorsound.barrier_path_difference(source, edge, receiver)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     source: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%     edge: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%     receiver: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('barrier_path_difference', source, edge, receiver);
    else
        result = ricemath_outdoorsound_call('barrier_path_difference', source, edge, receiver);
    end
end
