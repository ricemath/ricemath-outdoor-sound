<?php

declare(strict_types=1);

namespace RiceMath\OutdoorSound;

use FFI;
use FFI\CData;

/** A measured number: a value and its standard deviation. */
final readonly class Measured
{
    /** Keep a value and a standard deviation; the deviation is finite and not negative. */
    public function __construct(public float $value, public float $stdDev = 0.0)
    {
        if (!is_finite($stdDev) || $stdDev < 0.0) {
            throw OutdoorSoundException::of(
                ErrorKind::BadStdDev,
                'std_dev',
                'the standard deviation must be finite and not negative',
            );
        }
    }

    /** Make a number with no uncertainty. */
    public static function exact(float $value): self
    {
        return new self($value, 0.0);
    }

    /** Copy the pair into a new C structure of the given type. */
    public function toNative(FFI $ffi, string $type): CData
    {
        $native = $ffi->new($type);
        $native->value = $this->value;
        $native->std_dev = $this->stdDev;
        return $native;
    }
}
