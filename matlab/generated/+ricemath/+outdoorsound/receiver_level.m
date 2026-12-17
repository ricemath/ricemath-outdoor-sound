function [result, err] = receiver_level(sound_power_level, directivity_correction, attenuations)
%RECEIVER_LEVEL  Receiver level in decibels.
%   RESULT = ricemath.outdoorsound.receiver_level(sound_power_level, directivity_correction, attenuations)
%   [RESULT, ERR] = ricemath.outdoorsound.receiver_level(sound_power_level, directivity_correction, attenuations)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     sound_power_level: scalar or array; unit: see docs/c-api.md.
%     directivity_correction: scalar or array; unit: see docs/c-api.md.
%     attenuations: real vector (empty only where the C library allows it), not broadcast; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('receiver_level', sound_power_level, directivity_correction, attenuations);
    else
        result = ricemath_outdoorsound_call('receiver_level', sound_power_level, directivity_correction, attenuations);
    end
end
