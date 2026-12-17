function result = meteorological_correction(c0, source_height, receiver_height, distance)
%METEOROLOGICAL_CORRECTION  Meteorological correction in decibels.
%   RESULT = ricemath.outdoorsound.meteorological_correction(c0, source_height, receiver_height, distance)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     c0: scalar or array; unit: see docs/c-api.md.
%     source_height: scalar or array; unit: metres.
%     receiver_height: scalar or array; unit: metres.
%     distance: scalar or array; unit: metres.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('meteorological_correction', c0, source_height, receiver_height, distance);
end
