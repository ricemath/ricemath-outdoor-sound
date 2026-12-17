function result = ray_radius_of_curvature(sound_speed, gradient, launch_angle)
%RAY_RADIUS_OF_CURVATURE  Ray radius of curvature in metres.
%   RESULT = ricemath.outdoorsound.ray_radius_of_curvature(sound_speed, gradient, launch_angle)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     sound_speed: scalar or array; unit: see docs/c-api.md.
%     gradient: scalar or array; unit: see docs/c-api.md.
%     launch_angle: scalar or array; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('ray_radius_of_curvature', sound_speed, gradient, launch_angle);
end
