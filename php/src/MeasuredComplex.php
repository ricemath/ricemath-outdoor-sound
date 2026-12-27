<?php

declare(strict_types=1);

namespace RiceMath\OutdoorSound;

use FFI;
use FFI\CData;

/** A complex measured input, or a point (x, y): one measured number for each part. */
final readonly class MeasuredComplex
{
    public function __construct(public Measured $re, public Measured $im)
    {
    }

    /** Copy the two numbers into a new C structure of the given type. */
    public function toNative(FFI $ffi, string $type): CData
    {
        $native = $ffi->new($type);
        $native->re->value = $this->re->value;
        $native->re->std_dev = $this->re->stdDev;
        $native->im->value = $this->im->value;
        $native->im->std_dev = $this->im->stdDev;
        return $native;
    }
}
