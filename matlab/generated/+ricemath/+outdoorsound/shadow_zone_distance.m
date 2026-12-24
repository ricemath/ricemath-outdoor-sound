function [result, err] = shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)
%SHADOW_ZONE_DISTANCE  Shadow zone distance in metres.
%   RESULT = ricemath.outdoorsound.shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)
%   [RESULT, ERR] = ricemath.outdoorsound.shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     source_height: scalar or array; unit: metres.
%     receiver_height: scalar or array; unit: metres.
%     sound_speed: scalar or array; unit: see docs/c-api.md.
%     gradient: scalar or array; unit: see docs/c-api.md.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('shadow_zone_distance', source_height, receiver_height, sound_speed, gradient);
    else
        result = ricemath_outdoorsound_call('shadow_zone_distance', source_height, receiver_height, sound_speed, gradient);
    end
end
