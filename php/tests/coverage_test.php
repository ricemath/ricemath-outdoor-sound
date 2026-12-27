<?php

declare(strict_types=1);

require __DIR__ . '/support.php';

run(static function (): void {
    $header = headerText();
    $names = headerFunctions($header);
    check($names !== [], 'the test found no function in the C headers');
    $wrapper = (string) file_get_contents(ROOT . '/php/src/OutdoorSound.php');
    $excluded = exclusions(ROOT . '/php/not-in-this-package.tsv');
    $missing = uncovered($header, $wrapper, $excluded);
    check($missing === [], 'C functions with no PHP call and no reason: ' . implode(', ', $missing));
    foreach (array_keys($excluded) as $name) {
        check(in_array($name, $names, true), "not-in-this-package.tsv names no C function: {$name}");
    }
    // A function that has no call and no line must make the check fail and be named.
    $extra = $header . "\nint32_t rm_outdoorsound_invented_bulk_call(double x);\n";
    $found = uncovered($extra, $wrapper, $excluded);
    check($found === ['rm_outdoorsound_invented_bulk_call'], 'a function with no call was not named');
    echo 'coverage: ', count($names), " C functions: each has a call or a reason\n";
});
