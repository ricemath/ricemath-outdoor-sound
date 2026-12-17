function result = kurze_anderson_attenuation(fresnel_number)
%KURZE_ANDERSON_ATTENUATION  Kurze-Anderson attenuation in decibels.
%   RESULT = ricemath.outdoorsound.kurze_anderson_attenuation(fresnel_number)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     fresnel_number: scalar or array; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('kurze_anderson_attenuation', fresnel_number);
end
