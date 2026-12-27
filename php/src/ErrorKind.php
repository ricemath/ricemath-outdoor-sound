<?php

declare(strict_types=1);

namespace RiceMath\OutdoorSound;

/** The kind of an error: the low byte of a C status code, or a loader fault. */
enum ErrorKind: int
{
    case Library = -1;
    case Ok = 0;
    case InvalidInput = 1;
    case NoValue = 2;
    case NullPointer = 3;
    case Panic = 4;
    case UnknownError = 5;
    case BadStdDev = 6;
    case BadCorrelation = 7;
    case Unavailable = 8;

    /** Return the kind of a C status code; an unknown number gives UnknownError. */
    public static function fromCode(int $code): self
    {
        return self::tryFrom($code & 0xFF) ?? self::UnknownError;
    }

    /** Return the C name of the kind, for example INVALID_INPUT. */
    public function label(): string
    {
        return strtoupper(preg_replace('/(?<!^)[A-Z]/', '_$0', $this->name) ?? $this->name);
    }
}
