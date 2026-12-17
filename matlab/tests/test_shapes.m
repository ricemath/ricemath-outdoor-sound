function test_shapes()
%TEST_SHAPES  Octave tests of the wrappers with slice arguments: bits, empty slice, bad length.
%   The expected bits come from one run of the Rust C library on the stated inputs.
%
%   Copyright (c) 2026 Kevin J. Rice

    disp('run with test(''test_shapes'')');
end

%!function bits = u64(x)
%!  bits = dec2hex(typecast(x, 'uint64'), 16);
%!endfunction

%!test
%! % receiver_level(100, 3, [10 20.5 3]): bits from one Rust run (module budget)
%! assert(u64(ricemath.outdoorsound.receiver_level(100, 3, [10 20.5 3])), '4051600000000000');

%!test
%! % receiver_level(100, 3, []): an empty slice is valid; bits from one Rust run
%! assert(u64(ricemath.outdoorsound.receiver_level(100, 3, [])), '4059C00000000000');

%!test
%! % a_weighted_level([60 70 65], [-26.2 -16.1 -8.6]): bits from one Rust run (module budget)
%! assert(u64(ricemath.outdoorsound.a_weighted_level([60 70 65], [-26.2 -16.1 -8.6])), '404D2D2F60B87254');

%!test
%! % a column vector gives the same bits as a row vector
%! assert(ricemath.outdoorsound.a_weighted_level([60; 70], [-3; -3]), ...
%!        ricemath.outdoorsound.a_weighted_level([60 70], [-3 -3]));

%!test
%! % single input calls the single precision export
%! assert(class(ricemath.outdoorsound.receiver_level(single(100), 3, single([1 2]))), 'single');

%!test
%! try
%!   ricemath.outdoorsound.a_weighted_level([60 70], 1);
%!   assert(false);
%! catch err
%!   assert(err.identifier, 'ricemath:outdoorsound:invalid_input');
%!   assert(! isempty(strfind(err.message, 'a_corrections')));
%! end

%!test
%! % an empty band list is rejected by the C library
%! try
%!   ricemath.outdoorsound.a_weighted_level([], []);
%!   assert(false);
%! catch err
%!   assert(err.identifier, 'ricemath:outdoorsound:invalid_input');
%! end

%!error <real vector> ricemath.outdoorsound.receiver_level(100, 3, ones(2, 2))
