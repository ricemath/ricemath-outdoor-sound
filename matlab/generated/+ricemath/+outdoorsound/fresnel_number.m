function result = fresnel_number(path_difference, wavelength)
%FRESNEL_NUMBER  Dimensionless Fresnel number.
%   RESULT = ricemath.outdoorsound.fresnel_number(path_difference, wavelength)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     path_difference: scalar or array; unit: metres.
%     wavelength: scalar or array; unit: metres.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('fresnel_number', path_difference, wavelength);
end
