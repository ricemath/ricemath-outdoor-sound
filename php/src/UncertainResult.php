<?php

declare(strict_types=1);

namespace RiceMath\OutdoorSound;

use FFI\CData;

/** A result with its standard deviation, its note and the gradient of the propagate calls. */
final readonly class UncertainResult
{
    /** @param list<float> $gradient */
    public function __construct(
        public float $value,
        public float $standardDeviation,
        public int $note,
        public array $gradient = [],
    ) {
    }

    /** Read a C result structure. */
    public static function fromNative(CData $native, array $gradient = []): self
    {
        return new self((float) $native->value, (float) $native->std_dev, (int) $native->note, $gradient);
    }

    /** Tell whether the standard deviation exists; the library can mark it unavailable. */
    public function isAvailable(): bool
    {
        return ($this->note & 0xFF) !== 2;
    }

    /** Return the standard deviation; an unavailable one throws the kind Unavailable. */
    public function stdDev(): float
    {
        if (!$this->isAvailable()) {
            throw OutdoorSoundException::of(
                ErrorKind::Unavailable,
                'std_dev',
                'the standard deviation is unavailable for this result',
            );
        }
        return $this->standardDeviation;
    }

    /** Return the text of the note, or an empty string when there is none. */
    public function noteText(): string
    {
        return $this->note === 0 ? '' : OutdoorSound::noteText($this->note);
    }
}
