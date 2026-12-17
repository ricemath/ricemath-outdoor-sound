function test_part1()
%TEST_PART1  Octave tests of the MEX gateway: bits, broadcast, errors, version, wrappers.
%   The expected bits come from one run of the Rust C library on the stated inputs.
%
%   Copyright (c) 2026 Kevin J. Rice

    disp('run with test(''test_part1'')');
end

%!function bits = u64(x)
%!  bits = dec2hex(typecast(x, 'uint64'), 16);
%!endfunction

%!test
%! % saturation_pressure_ratio(293.15): bits from one Rust run (module absorption)
%! assert(u64(ricemath.outdoorsound.saturation_pressure_ratio(293.15)), '3F979D3CB55F236E');

%!test
%! % fresnel_number(0.5, 0.25): bits from one Rust run (module barrier)
%! assert(u64(ricemath.outdoorsound.fresnel_number(0.5, 0.25)), '4010000000000000');

%!test
%! % point_source_level(100, 1, 10): bits from one Rust run (module propagation)
%! assert(u64(ricemath.outdoorsound.point_source_level(100, 1, 10)), '4051408174B47613');

%!test
%! % single input calls the _f32 export: bits from one Rust run
%! r = ricemath.outdoorsound.saturation_pressure_ratio(single(293.15));
%! assert(class(r), 'single');
%! assert(dec2hex(typecast(r, 'uint32'), 8), '3CBCE9DB');

%!test
%! r = ricemath.outdoorsound.fresnel_number(ones(2, 3), 0.25);
%! assert(size(r), [2 3]);
%! r = ricemath.outdoorsound.fresnel_number(ones(2, 3, 2), 0.25);
%! assert(size(r), [2 3 2]);

%!test
%! z = ricemath.outdoorsound.delany_bazley_impedance([100 200; 300 400], 1e4);
%! assert(isstruct(z) && isequal(sort(fieldnames(z)), {'im'; 're'}));
%! assert(size(z.re), [2 2]);

%!error <must be greater than 0> ricemath.outdoorsound.saturation_pressure_ratio(-1)

%!test
%! try
%!   ricemath.outdoorsound.saturation_pressure_ratio(-1);
%!   assert(false);
%! catch err
%!   assert(err.identifier, 'ricemath:outdoorsound:invalid_input');
%!   assert(! isempty(strfind(err.message, 'temperature')));
%! end

%!test
%! % which(), not mfilename: Octave test() runs the block as __test__.
%! text = fileread(fullfile(fileparts(which('test_part1')), '..', '..', 'Cargo.toml'));
%! tok = regexp(text, 'version = "([^"]+)"', 'tokens', 'once');
%! assert(ricemath.outdoorsound.version(), tok{1});

%!test
%! names = ricemath_outdoorsound_mex('functions');
%! assert(numel(names), 25);
%! for k = 1:numel(names)
%!   assert(exist(['ricemath.outdoorsound.' names{k}]) > 0 || ...
%!          ! isempty(which(['ricemath.outdoorsound.' names{k}])));
%! end
