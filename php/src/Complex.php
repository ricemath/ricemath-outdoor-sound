<?php

declare(strict_types=1);

namespace RiceMath\OutdoorSound;

/** A complex result: the real part and the imaginary part. */
final readonly class Complex
{
    public function __construct(public float $re, public float $im)
    {
    }
}
