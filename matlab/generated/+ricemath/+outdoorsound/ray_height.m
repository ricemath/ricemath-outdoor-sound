function result = ray_height(sound_speed, gradient, launch_angle, distance)
%RAY_HEIGHT  Ray height in metres.
%   RESULT = ricemath.outdoorsound.ray_height(sound_speed, gradient, launch_angle, distance)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     sound_speed: scalar or array; unit: see docs/c-api.md.
%     gradient: scalar or array; unit: see docs/c-api.md.
%     launch_angle: scalar or array; unit: see docs/c-api.md.
%     distance: scalar or array; unit: metres.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('ray_height', sound_speed, gradient, launch_angle, distance);
end
