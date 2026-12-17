function result = point_source_level(sound_power_level, directivity_factor, distance)
%POINT_SOURCE_LEVEL  Point source sound level in decibels.
%   RESULT = ricemath.outdoorsound.point_source_level(sound_power_level, directivity_factor, distance)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     sound_power_level: scalar or array; unit: see docs/c-api.md.
%     directivity_factor: scalar or array; unit: see docs/c-api.md.
%     distance: scalar or array; unit: metres.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('point_source_level', sound_power_level, directivity_factor, distance);
end
