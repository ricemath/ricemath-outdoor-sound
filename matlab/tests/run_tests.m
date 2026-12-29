function failures = run_tests()
%RUN_TESTS  Run test() on every matlab/tests/test_*.m file and return the failure count.
%
%   Copyright (c) 2026 Kevin J. Rice

    here = fileparts(mfilename('fullpath'));
    files = dir(fullfile(here, 'test_*.m'));
    failures = 0;
    for k = 1:numel(files)
        [~, name] = fileparts(files(k).name);
        [passed, total] = test(name, 'quiet');
        if total == 0
            printf('%s: no test ran (0 of 0)\n', name);
            failures = failures + 1;
        else
            printf('%s: %d of %d passed\n', name, passed, total);
            file_failures = total - passed;
            if file_failures > 0
                printf('FAIL: %s (%d failure(s))\n', name, file_failures);
                failures = failures + file_failures;
            end
        end
    end
end
