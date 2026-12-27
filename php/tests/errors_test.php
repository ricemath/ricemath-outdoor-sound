<?php

declare(strict_types=1);

use RiceMath\OutdoorSound\ComplexUncertainResult;
use RiceMath\OutdoorSound\ErrorKind;
use RiceMath\OutdoorSound\Measured;
use RiceMath\OutdoorSound\MeasuredComplex;
use RiceMath\OutdoorSound\OutdoorSound;
use RiceMath\OutdoorSound\OutdoorSoundException;
use RiceMath\OutdoorSound\UncertainResult;

require __DIR__ . '/support.php';

function failure(callable $call): OutdoorSoundException
{
    try {
        $call();
    } catch (OutdoorSoundException $error) {
        return $error;
    }
    throw new RuntimeException('the call did not throw');
}

function errorChecks(): void
{
    $error = failure(static fn () => OutdoorSound::kurzeAndersonAttenuation(-1.0));
    check($error->kind === ErrorKind::InvalidInput, 'kind');
    check($error->field === 'fresnel_number' && $error->reason !== '', 'field and reason');
    check(str_contains($error->getMessage(), 'INVALID_INPUT'), 'message');
    $error = failure(static fn () => OutdoorSound::aWeightedLevel([60.0, 70.0], [0.0]));
    check($error->parameterPosition() === 3 && $error->field === 'a_corrections', 'C position');
    check(!$error->hasExpected() && !$error->hasFound() && !$error->hasIndex(), 'absent fields');
    check($error->expected === 0 && $error->found === 0, 'cleared numeric detail');
    check(is_finite(OutdoorSound::pointSourceLevel(100.0, 1.0, 50.0)), 'the process recovers');
    check(OutdoorSound::errorKind(769) === ErrorKind::InvalidInput, 'kind query');
    check(OutdoorSound::errorKindName(769) === 'invalid_input', 'kind name');
    check(OutdoorSound::errorKind(255) === ErrorKind::UnknownError, 'unknown kind');
    check(OutdoorSound::version() !== '', 'version');
    $threw = false;
    try {
        OutdoorSound::barrierPathDifference([0.0], [1.0, 1.0], [2.0, 0.0]);
    } catch (InvalidArgumentException) {
        $threw = true;
    }
    check($threw, 'a point with one number is refused before the C call');
    echo "errors: kind, fields, presence bits and recovery passed\n";
}

function measuredChecks(): void
{
    foreach ([-1.0, INF, NAN, -INF] as $bad) {
        $error = failure(static fn () => new Measured(1.0, $bad));
        check($error->kind === ErrorKind::BadStdDev && $error->field === 'std_dev', 'bad deviation');
    }
    $plain = OutdoorSound::pointSourceLevel(100.0, 1.0, 50.0);
    $measured = OutdoorSound::pointSourceLevelMeasured(
        new Measured(100.0, 1.0),
        Measured::exact(1.0),
        new Measured(50.0, 0.5),
    );
    check(pack('E', $plain) === pack('E', $measured->value), 'the measured value is the plain value');
    check($measured->stdDev() > 0.0 && $measured->isAvailable(), 'standard deviation');
    $single = OutdoorSound::pointSourceLevelMeasuredF32(
        new Measured(100.0, 1.0),
        Measured::exact(1.0),
        new Measured(50.0, 0.5),
    );
    check(abs($single->value - $plain) < 1e-4, 'single precision measured call');
    $point = static fn (float $x, float $y): MeasuredComplex => new MeasuredComplex(
        new Measured($x, 0.1),
        new Measured($y, 0.1),
    );
    $path = OutdoorSound::barrierPathDifferenceMeasured($point(0.0, 0.0), $point(10.0, 2.0), $point(30.0, 1.0));
    $plainPath = OutdoorSound::barrierPathDifference([0.0, 0.0], [10.0, 2.0], [30.0, 1.0]);
    check(pack('E', $path->value) === pack('E', $plainPath), 'point input');
    $pair = OutdoorSound::delanyBazleyImpedanceMeasured(new Measured(1000.0, 1.0), new Measured(20000.0, 10.0));
    check($pair instanceof ComplexUncertainResult && $pair->re->stdDev() > 0.0, 'complex measured result');
    echo "measured: construction, plain value, single precision and points passed\n";
}

function correlation(int $n, float $rho): array
{
    $matrix = [];
    for ($i = 0; $i < $n; $i++) {
        for ($j = 0; $j < $n; $j++) {
            $matrix[] = $rho ** abs($i - $j);
        }
    }
    return $matrix;
}

function propagateChecks(): void
{
    $values = [100.0, 1.0, 50.0];
    $stds = [1.0, 0.0, 0.5];
    foreach ([null, correlation(3, 0.0), correlation(3, 0.3)] as $matrix) {
        $result = OutdoorSound::pointSourceLevelPropagate($values, $stds, $matrix);
        check($result instanceof UncertainResult && count($result->gradient) === 3, 'gradient');
        $variance = 0.0;
        for ($i = 0; $i < 3; $i++) {
            for ($j = 0; $j < 3; $j++) {
                $r = $matrix === null ? ($i === $j ? 1.0 : 0.0) : $matrix[$i * 3 + $j];
                $variance += $result->gradient[$i] * $result->gradient[$j] * $r * $stds[$i] * $stds[$j];
            }
        }
        check(abs($result->stdDev() ** 2 - $variance) <= 1e-9 * $variance, 'variance equals the gradient sum');
        check($result->value === OutdoorSound::pointSourceLevel(...$values), 'value is the plain value');
    }
    $pair = OutdoorSound::delanyBazleyImpedancePropagate([1000.0, 20000.0], [1.0, 10.0]);
    check($pair instanceof ComplexUncertainResult && count($pair->im->gradient) === 2, 'two outputs');
    $single = OutdoorSound::pointSourceLevelPropagateF32($values, $stds);
    check(count($single->gradient) === 3, 'single precision propagate');
    $error = failure(static fn () => OutdoorSound::pointSourceLevelPropagate($values, [0.0, -1.0, 0.0]));
    check($error->kind === ErrorKind::BadStdDev && $error->field === 'directivity_factor', 'bad deviation input');
    check($error->parameterPosition() === 2, 'bad deviation position');
    $error = failure(static fn () => OutdoorSound::pointSourceLevelPropagate(
        $values,
        [1.0, 1.0, 1.0],
        [1.0, 0.5, 0.0, 0.2, 1.0, 0.0, 0.0, 0.0, 1.0],
    ));
    check($error->kind === ErrorKind::BadCorrelation && $error->field === 'correlation', 'bad matrix');
    $error = failure(static fn () => OutdoorSound::kurzeAndersonAttenuationPropagate([-5.0], [0.0]));
    check($error->kind === ErrorKind::InvalidInput && $error->field === 'fresnel_number', 'domain error');
    $threw = false;
    try {
        OutdoorSound::pointSourceLevelPropagate([1.0, 2.0], [0.0, 0.0]);
    } catch (InvalidArgumentException $short) {
        $threw = str_contains($short->getMessage(), 'values');
    }
    check($threw, 'a short list is refused and the list is named');
    $error = failure(static fn () => OutdoorSound::shadowZoneDistancePropagate(
        [0.0, 1.5, 340.0, -0.1],
        [0.1, 0.0, 0.0, 0.0],
    ));
    check($error->kind === ErrorKind::Unavailable && $error->reason !== '', 'unavailable result');
    echo "propagate: three correlation forms, two outputs, errors and unavailable results passed\n";
}

function noteChecks(): void
{
    $gone = new UncertainResult(1.0, NAN, 2, [0.5]);
    $fine = new UncertainResult(2.0, 0.1, 0, [0.25]);
    check(!$gone->isAvailable() && $fine->isAvailable(), 'availability flags');
    $error = failure(static fn () => $gone->stdDev());
    check($error->kind === ErrorKind::Unavailable, 'unavailable kind');
    check($fine->stdDev() === 0.1 && $fine->noteText() === '', 'the rest is usable');
    check($gone->noteText() !== '', 'note text of an unavailable result');
    echo "notes: availability and note text passed\n";
}

run(static function (): void {
    $start = microtime(true);
    errorChecks();
    measuredChecks();
    propagateChecks();
    noteChecks();
    check(microtime(true) - $start < 60.0, 'the tests take under one minute');
    echo "ERRORS OK\n";
});
