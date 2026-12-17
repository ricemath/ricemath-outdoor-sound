function result = finite_line_source_level(sound_power_level, distance, start, end_)
%FINITE_LINE_SOURCE_LEVEL  Finite line source level in decibels.
%   RESULT = ricemath.outdoorsound.finite_line_source_level(sound_power_level, distance, start, end_)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     sound_power_level: scalar or array; unit: see docs/c-api.md.
%     distance: scalar or array; unit: metres.
%     start: scalar or array; unit: see docs/c-api.md.
%     end_: scalar or array; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('finite_line_source_level', sound_power_level, distance, start, end_);
end
