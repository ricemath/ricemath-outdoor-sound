<?php

declare(strict_types=1);

// Shared helpers of the plain test programs. A failed check prints a line and exits with 1.

error_reporting(E_ALL);
set_error_handler(static function (int $level, string $message, string $file, int $line): bool {
    throw new ErrorException($message, 0, $level, $file, $line);
});

const ROOT = __DIR__ . '/../..';

require_once __DIR__ . '/../src/autoload.php';

if (getenv('RICEMATH_OUTDOOR_SOUND_LIB') === false) {
    putenv('RICEMATH_OUTDOOR_SOUND_LIB=' . ROOT . '/target/release/libricemath_outdoor_sound_capi.so');
}

/** Run a test body; any failed check or uncaught error ends the program with exit code 1. */
function run(callable $body): never
{
    try {
        $body();
    } catch (Throwable $error) {
        fwrite(STDERR, 'FAIL: ' . get_class($error) . ': ' . $error->getMessage() . "\n");
        exit(1);
    }
    exit(0);
}

function check(bool $condition, string $message): void
{
    if (!$condition) {
        throw new RuntimeException($message);
    }
}

/** Return the C names of the two headers, read when the test runs. */
function headerFunctions(string $text): array
{
    preg_match_all('/\b(rm_outdoor_?sound_\w+)\(([^;]*)\);/', $text, $found);
    return $found[1];
}

function headerText(): string
{
    return (string) file_get_contents(ROOT . '/capi/include/ricemath_outdoorsound.h')
        . (string) file_get_contents(ROOT . '/capi/include/ricemath_outdoor_sound_uncertain.h');
}

/** Read the lines of `php/not-in-this-package.tsv` as a map from function to reason. */
function exclusions(string $path): array
{
    $result = [];
    foreach (file($path, FILE_IGNORE_NEW_LINES) ?: [] as $line) {
        if (trim($line) === '' || $line[0] === '#') {
            continue;
        }
        [$name, $reason] = array_pad(explode("\t", $line, 2), 2, '');
        check(trim($reason) !== '', "no reason for {$name} in not-in-this-package.tsv");
        $result[$name] = $reason;
    }
    return $result;
}

/** Return the C functions that have no call in the wrapper and no line in the list of reasons. */
function uncovered(string $header, string $wrapper, array $excluded): array
{
    $missing = [];
    foreach (headerFunctions($header) as $name) {
        if (!str_contains($wrapper, '$ffi->' . $name . '(') && !isset($excluded[$name])) {
            $missing[] = $name;
        }
    }
    return $missing;
}

function number(string $text): float
{
    return match ($text) {
        'nan' => NAN,
        'inf' => INF,
        '-inf' => -INF,
        default => (float) $text,
    };
}

function camelCase(string $name): string
{
    return lcfirst(str_replace('_', '', ucwords($name, '_')));
}
