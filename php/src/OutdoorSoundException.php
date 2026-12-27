<?php

declare(strict_types=1);

namespace RiceMath\OutdoorSound;

use FFI\CData;

/** The one exception of the package: it carries the fields of the C error detail. */
final class OutdoorSoundException extends \RuntimeException
{
    public const EXPECTED = 1;
    public const FOUND = 2;
    public const INDEX = 4;
    public const EXPECTED_VALUE = 8;
    public const FOUND_VALUE = 16;

    public function __construct(
        public readonly ErrorKind $kind,
        public readonly string $field,
        public readonly string $reason,
        public readonly int $statusCode = 0,
        public readonly int $set = 0,
        public readonly int $expected = 0,
        public readonly int $found = 0,
        public readonly int $index = 0,
        public readonly float $expectedValue = 0.0,
        public readonly float $foundValue = 0.0,
    ) {
        $head = $kind->label() . ($field === '' ? '' : ': ' . $field);
        parent::__construct($head . ($reason === '' ? '' : ': ' . $reason));
    }

    /** Make an exception for a fault that does not come from a C call. */
    public static function of(ErrorKind $kind, string $field, string $reason): self
    {
        return new self($kind, $field, $reason);
    }

    /** Read the C error detail that a failed call filled. */
    public static function fromDetail(int $code, CData $detail): self
    {
        $set = (int) $detail->set;
        $has = static fn (int $bit, mixed $value, mixed $none): mixed => ($set & $bit) !== 0 ? $value : $none;
        return new self(
            ErrorKind::fromCode($code),
            Native::text($detail->field),
            Native::text($detail->reason),
            $code,
            $set,
            $has(self::EXPECTED, (int) $detail->expected, 0),
            $has(self::FOUND, (int) $detail->found, 0),
            $has(self::INDEX, (int) $detail->index, 0),
            $has(self::EXPECTED_VALUE, (float) $detail->expected_value, 0.0),
            $has(self::FOUND_VALUE, (float) $detail->found_value, 0.0),
        );
    }

    /** Return the one-based C parameter position, or 0 when it is not known. */
    public function parameterPosition(): int
    {
        return $this->statusCode >> 8;
    }

    public function hasExpected(): bool
    {
        return ($this->set & self::EXPECTED) !== 0;
    }

    public function hasFound(): bool
    {
        return ($this->set & self::FOUND) !== 0;
    }

    public function hasIndex(): bool
    {
        return ($this->set & self::INDEX) !== 0;
    }

    public function hasExpectedValue(): bool
    {
        return ($this->set & self::EXPECTED_VALUE) !== 0;
    }

    public function hasFoundValue(): bool
    {
        return ($this->set & self::FOUND_VALUE) !== 0;
    }
}
