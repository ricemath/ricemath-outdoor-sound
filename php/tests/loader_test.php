<?php

declare(strict_types=1);

use RiceMath\OutdoorSound\ErrorKind;
use RiceMath\OutdoorSound\Native;
use RiceMath\OutdoorSound\OutdoorSound;
use RiceMath\OutdoorSound\OutdoorSoundException;

require __DIR__ . '/support.php';

run(static function (): void {
    $good = (string) getenv(Native::ENVIRONMENT);
    check(is_file($good), "the built library is missing: {$good}");
    $places = Native::candidates();
    check($places[0] === $good, 'the environment variable is tried first');
    check(str_ends_with($places[1], '/lib/' . Native::libraryName()), 'the folder php/lib is second');
    check($places[2] === Native::libraryName(), 'the system search is last');
    Native::reset();
    check(OutdoorSound::version() !== '', 'the library loads from the environment variable');

    $bad = ROOT . '/target/php/no-such-library.so';
    putenv(Native::ENVIRONMENT . '=' . $bad);
    Native::reset();
    if (is_file(dirname(__DIR__) . '/lib/' . Native::libraryName())) {
        echo "loader: php/lib holds a library, the fault case is skipped\n";
    } else {
        try {
            Native::ffi();
            throw new RuntimeException('a missing library did not throw');
        } catch (OutdoorSoundException $error) {
            check($error->kind === ErrorKind::Library, 'loader fault kind');
            $text = $error->getMessage();
            $first = strpos($text, $bad);
            $second = strpos($text, '/lib/' . Native::libraryName());
            check($first !== false && $second !== false && $first < $second, 'the message names each place in order');
        }
    }
    putenv(Native::ENVIRONMENT . '=' . $good);
    Native::reset();
    check(OutdoorSound::version() !== '', 'the library loads again after a fault');
    echo "LOADER OK\n";
});
