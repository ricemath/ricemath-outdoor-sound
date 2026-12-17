function result = ground_attenuation_alternative(mean_height, distance)
%GROUND_ATTENUATION_ALTERNATIVE  Alternative ground attenuation in decibels.
%   RESULT = ricemath.outdoorsound.ground_attenuation_alternative(mean_height, distance)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     mean_height: scalar or array; unit: metres.
%     distance: scalar or array; unit: metres.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('ground_attenuation_alternative', mean_height, distance);
end
