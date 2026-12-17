function result = shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)
%SHADOW_ZONE_DISTANCE  Shadow zone distance in metres.
%   RESULT = ricemath.outdoorsound.shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     source_height: scalar or array; unit: metres.
%     receiver_height: scalar or array; unit: metres.
%     sound_speed: scalar or array; unit: see docs/c-api.md.
%     gradient: scalar or array; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('shadow_zone_distance', source_height, receiver_height, sound_speed, gradient);
end
