<?php

declare(strict_types=1);

use RiceMath\OutdoorSound\ErrorKind;
use RiceMath\OutdoorSound\OutdoorSound;
use RiceMath\OutdoorSound\OutdoorSoundException;

require __DIR__ . '/support.php';

/** Cut the numbers of a replay row into the arguments of the PHP call. */
function callArguments(string $method, array $values): array
{
    $parameters = (new ReflectionMethod(OutdoorSound::class, $method))->getParameters();
    $arguments = [];
    $at = 0;
    foreach ($parameters as $parameter) {
        if ($parameter->getType()?->getName() !== 'array') {
            $arguments[] = $values[$at++];
            continue;
        }
        $count = match (true) {
            $method === 'receiverLevel' || $method === 'receiverLevelF32' => count($values) - 2,
            str_starts_with($method, 'aWeightedLevel') => intdiv(count($values), 2),
            default => 2,
        };
        $arguments[] = array_slice($values, $at, $count);
        $at += $count;
    }
    check($at === count($values), "unused replay inputs: {$method}");
    return $arguments;
}

/** Compare one row with the call; return true when it was a value row. */
function replayRow(string $method, array $c, array $values, bool $single): void
{
    $context = $method . ' ' . implode("\t", $c);
    try {
        $result = OutdoorSound::$method(...callArguments($method, $values));
        check($c[3] === '-', "missing error: {$context}");
        $actual = is_float($result) ? $result : ($c[1] === 're' ? $result->re : $result->im);
        $oracle = number($c[4]);
        $bound = number($c[7]) * 2.0 ** ($single ? -23 : -52) * number($c[6]);
        check(abs($actual - $oracle) <= $bound, "oracle mismatch: {$actual} {$context}");
        if ($c[8] !== '-') {
            $mirror = number($c[8]);
            check(abs($actual - $mirror) <= $bound + abs($mirror - $oracle), "second value mismatch: {$context}");
        }
    } catch (OutdoorSoundException $error) {
        check($c[3] !== '-', "unexpected error: {$context} {$error->getMessage()}");
        if (str_starts_with($c[3], 'InvalidInput:')) {
            check($error->kind === ErrorKind::InvalidInput, "kind: {$context}");
            check($error->field === substr($c[3], 13), "wrong field: {$context}");
        } else {
            check($error->kind === ErrorKind::NoValue, "kind: {$context}");
        }
        check($error->reason !== '', "missing error reason: {$context}");
    }
}

run(static function (): void {
    $start = microtime(true);
    $withdrawn = [];
    foreach (file(ROOT . '/docs/withdrawn.txt', FILE_IGNORE_NEW_LINES) ?: [] as $line) {
        if (trim($line) !== '') {
            $withdrawn[explode("\t", $line)[0]] = true;
        }
    }
    $seen = [];
    foreach ([false, true] as $single) {
        $path = ROOT . '/tests/fixtures/' . ($single ? 'values_f32.tsv' : 'values.tsv');
        $rows = 0;
        foreach (file($path, FILE_IGNORE_NEW_LINES) ?: [] as $line) {
            if ($line === '' || $line[0] === '#' || str_starts_with($line, "function\t")) {
                continue;
            }
            $c = explode("\t", $line);
            if (isset($withdrawn[$c[0]])) {
                continue;
            }
            $values = $c[2] === '-' ? [] : array_map('number', explode(';', $c[2]));
            $method = camelCase($c[0]) . ($single ? 'F32' : '');
            replayRow($method, $c, $values, $single);
            $seen[$method] = true;
            $rows++;
        }
        check($rows > 0, "no row was replayed from {$path}");
        echo "replay: {$path}: {$rows} rows\n";
    }
    foreach (headerFunctions(headerText()) as $name) {
        $method = camelCase(preg_replace('/^rm_outdoor_?sound_/', '', $name));
        $plain = preg_replace('/(_f32)?(_propagate|_u)?(_f32)?$/', '', $name);
        if (isset($seen[camelCase(preg_replace('/^rm_outdoor_?sound_/', '', $name))])) {
            continue;
        }
        $reason = match (true) {
            isset($withdrawn[preg_replace('/^rm_outdoor_?sound_/', '', (string) $plain)]) => 'withdrawn',
            (bool) preg_match('/(_propagate|_u)(_f32)?$|_f32_u$/', $name) => 'uncertain call: no replay rows, see errors_test.php',
            default => 'no row in the replay data',
        };
        echo "no replay data: {$name}: {$reason}\n";
    }
    check(microtime(true) - $start < 60.0, 'the replay takes under one minute');
    echo "REPLAY OK\n";
});
