function result = divergence_between(reference_distance, distance)
%DIVERGENCE_BETWEEN  Geometric divergence between two distances in decibels.
%   RESULT = ricemath.outdoorsound.divergence_between(reference_distance, distance)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     reference_distance: scalar or array; unit: metres.
%     distance: scalar or array; unit: metres.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('divergence_between', reference_distance, distance);
end
