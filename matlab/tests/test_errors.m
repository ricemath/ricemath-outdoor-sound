function test_errors()
%TEST_ERRORS  Octave tests of the two error forms: throwing and [result, err].
%   One error per kind that the fixtures hold: InvalidInput (with the field) and NoValue.
%
%   Copyright (c) 2026 Kevin J. Rice

    disp('run with test(''test_errors'')');
end

%!test
%! % Given an invalid input, when the two-output form runs, then it does not throw.
%! [r, err] = ricemath.outdoorsound.molar_concentration_water_vapour(-1, 293.15, 101325);
%! assert(isempty(r) && isnumeric(r));
%! assert(err.status, 257);
%! assert(err.kind_name, 'invalid_input');
%! assert(err.field, 'relative_humidity');
%! assert(err.message, 'invalid input relative_humidity: must be in the stated closed range');
%! assert(! isfield(err, 'expected') && ! isfield(err, 'found'));
%! assert(! isfield(err, 'index'));
%! assert(! isfield(err, 'expected_value') && ! isfield(err, 'found_value'));

%!test
%! % Given a valid input, when the two-output form runs, then err is empty.
%! [r, err] = ricemath.outdoorsound.molar_concentration_water_vapour(50, 293.15, 101325);
%! assert(isempty(err) && isnumeric(err));
%! assert(isfinite(r) && r > 0);

%!test
%! % Given a no-value input, when the two-output form runs, then status and kind name are set.
%! [r, err] = ricemath.outdoorsound.barrier_attenuation(-0.06, 0.343, 20, 1, 1);
%! assert(isempty(r));
%! assert(err.status, 2);
%! assert(err.kind_name, 'no_value');
%! assert(err.message, 'no value: the logarithm argument must be positive');
%! assert(! isfield(err, 'field'));

%!test
%! % Given the same inputs, when the one-output form runs, then it throws with the kind name.
%! try
%!   ricemath.outdoorsound.barrier_attenuation(-0.06, 0.343, 20, 1, 1);
%!   assert(false);
%! catch e
%!   assert(e.identifier, 'ricemath:outdoorsound:no_value');
%!   assert(e.message, 'no value: the logarithm argument must be positive');
%! end

%!test
%! try
%!   ricemath.outdoorsound.molar_concentration_water_vapour(-1, 293.15, 101325);
%!   assert(false);
%! catch e
%!   assert(e.identifier, 'ricemath:outdoorsound:invalid_input');
%!   assert(e.message, 'invalid input relative_humidity: must be in the stated closed range');
%!   [~, err] = ricemath.outdoorsound.molar_concentration_water_vapour(-1, 293.15, 101325);
%!   assert(e.message, err.message);
%! end

%!test
%! % Given a single input, when the two-output form fails, then the same status holds.
%! [r, err] = ricemath.outdoorsound.molar_concentration_water_vapour(single(-1), 293.15, 101325);
%! assert(isempty(r));
%! assert(err.status, 257);
