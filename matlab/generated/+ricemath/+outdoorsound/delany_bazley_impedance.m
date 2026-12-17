function result = delany_bazley_impedance(frequency, flow_resistivity)
%DELANY_BAZLEY_IMPEDANCE  Delany-Bazley normalised impedance.
%   RESULT = ricemath.outdoorsound.delany_bazley_impedance(frequency, flow_resistivity)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     frequency: scalar or array; unit: hertz.
%     flow_resistivity: scalar or array; unit: see docs/c-api.md.
%   Output: struct with the C fields re and im (arrays of the input shape).
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('delany_bazley_impedance', frequency, flow_resistivity);
end
