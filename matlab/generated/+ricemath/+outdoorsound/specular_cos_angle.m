function result = specular_cos_angle(source_height, receiver_height, distance)
%SPECULAR_COS_ANGLE  Cosine of the specular grazing angle.
%   RESULT = ricemath.outdoorsound.specular_cos_angle(source_height, receiver_height, distance)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     source_height: scalar or array; unit: metres.
%     receiver_height: scalar or array; unit: metres.
%     distance: scalar or array; unit: metres.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('specular_cos_angle', source_height, receiver_height, distance);
end
