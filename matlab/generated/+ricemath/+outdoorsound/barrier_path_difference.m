function result = barrier_path_difference(source, edge, receiver)
%BARRIER_PATH_DIFFERENCE  Signed path difference over a thin barrier edge.
%   RESULT = ricemath.outdoorsound.barrier_path_difference(source, edge, receiver)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     source: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%     edge: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%     receiver: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('barrier_path_difference', source, edge, receiver);
end
