<?php

declare(strict_types=1);

namespace RiceMath\OutdoorSound;

use FFI\CData;

/** A complex result with a standard deviation for each part. */
final readonly class ComplexUncertainResult
{
    public function __construct(public UncertainResult $re, public UncertainResult $im)
    {
    }

    /** Read a C structure that holds the real and the imaginary result. */
    public static function fromNative(CData $native): self
    {
        return new self(UncertainResult::fromNative($native->re), UncertainResult::fromNative($native->im));
    }
}
