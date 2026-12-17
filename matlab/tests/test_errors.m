function test_errors()
%TEST_ERRORS  Octave tests of the two error forms: throwing and [result, err].
%   One error per kind that the fixtures hold: InvalidInput (with the field) and NoValue.
%
%   Copyright (c) 2026 Kevin J. Rice

    disp('run with test(''test_errors'')');
end

%!test
%! % Given an invalid input, when the two-output form runs, then it does not throw.
%! [r, err] = ricemath.outdoorsound.saturation_pressure_ratio(-1);
%! assert(isempty(r) && isnumeric(r));
%! assert(err.status, 257);
%! assert(err.kind_name, 'invalid_input');
%! assert(err.field, 'temperature');
%! assert(! isempty(err.message));

%!test
%! % Given a valid input, when the two-output form runs, then err is empty.
%! [r, err] = ricemath.outdoorsound.saturation_pressure_ratio(293.15);
%! assert(isempty(err) && isnumeric(err));
%! assert(dec2hex(typecast(r, 'uint64'), 16), '3F979D3CB55F236E');

%!test
%! % Given a no-value input, when the two-output form runs, then status and kind name are set.
%! [r, err] = ricemath.outdoorsound.barrier_attenuation(-0.06, 0.343, 20, 1, 1);
%! assert(isempty(r));
%! assert(err.status, 2);
%! assert(err.kind_name, 'no_value');
%! assert(! isfield(err, 'field'));

%!test
%! % Given the same inputs, when the one-output form runs, then it throws with the kind name.
%! try
%!   ricemath.outdoorsound.barrier_attenuation(-0.06, 0.343, 20, 1, 1);
%!   assert(false);
%! catch e
%!   assert(e.identifier, 'ricemath:outdoorsound:no_value');
%! end

%!test
%! try
%!   ricemath.outdoorsound.saturation_pressure_ratio(-1);
%!   assert(false);
%! catch e
%!   assert(e.identifier, 'ricemath:outdoorsound:invalid_input');
%!   [~, err] = ricemath.outdoorsound.saturation_pressure_ratio(-1);
%!   assert(! isempty(strfind(e.message, err.message)));
%! end

%!test
%! % Given a single input, when the two-output form fails, then the same status holds.
%! [r, err] = ricemath.outdoorsound.saturation_pressure_ratio(single(-1));
%! assert(isempty(r));
%! assert(err.status, 257);
