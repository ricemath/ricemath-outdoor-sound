<?php

declare(strict_types=1);

namespace RiceMath\OutdoorSound;

use FFI;
use FFI\CData;

/** Load the C library and copy numbers to and from C memory. */
final class Native
{
    public const ENVIRONMENT = 'RICEMATH_OUTDOOR_SOUND_LIB';

    private static ?FFI $ffi = null;

    /** @var list<string> */
    private static array $tried = [];

    private function __construct()
    {
    }

    /** Return the FFI object; the first call loads the library. */
    public static function ffi(): FFI
    {
        return self::$ffi ??= self::load();
    }

    /** Forget the loaded library, so that the next call loads it again. */
    public static function reset(): void
    {
        self::$ffi = null;
        self::$tried = [];
    }

    /** Return the file name of the library for this system. */
    public static function libraryName(): string
    {
        return match (PHP_OS_FAMILY) {
            'Darwin' => 'libricemath_outdoor_sound_capi.dylib',
            'Windows' => 'ricemath_outdoor_sound_capi.dll',
            default => 'libricemath_outdoor_sound_capi.so',
        };
    }

    /** Return the places that the loader tries, in order. */
    public static function candidates(): array
    {
        $found = [];
        $environment = getenv(self::ENVIRONMENT);
        if (is_string($environment) && $environment !== '') {
            $found[] = $environment;
        }
        $found[] = dirname(__DIR__) . '/lib/' . self::libraryName();
        $found[] = self::libraryName();
        return $found;
    }

    private static function load(): FFI
    {
        if (!extension_loaded('ffi')) {
            throw OutdoorSoundException::of(
                ErrorKind::Library,
                '',
                'the PHP extension ffi is not loaded; install it and set ffi.enable=1',
            );
        }
        $declarations = (string) file_get_contents(__DIR__ . '/declarations.h');
        self::$tried = [];
        foreach (self::candidates() as $place) {
            try {
                return FFI::cdef($declarations, $place);
            } catch (\Throwable $error) {
                self::$tried[] = $place . ' (' . $error->getMessage() . ')';
            }
        }
        throw OutdoorSoundException::of(
            ErrorKind::Library,
            self::ENVIRONMENT,
            'the C library was not loaded; tried, in order: ' . implode('; ', self::$tried),
        );
    }

    /** Copy numbers into a new C array of the given type; an empty list gives one unused cell. */
    public static function array(FFI $ffi, string $type, array $values, ?int $expected = null): CData
    {
        if ($expected !== null && count($values) !== $expected) {
            throw new \InvalidArgumentException("a list of {$expected} numbers is needed, got " . count($values));
        }
        $native = $ffi->new($type . '[' . max(1, count($values)) . ']');
        $index = 0;
        foreach ($values as $value) {
            $native[$index++] = (float) $value;
        }
        return $native;
    }

    /** Stop with an exception when a list has the wrong length. */
    public static function checkLength(string $name, array $values, int $expected): void
    {
        if (count($values) !== $expected) {
            throw new \InvalidArgumentException(
                "{$name} needs {$expected} numbers, got " . count($values),
            );
        }
    }

    /** Copy part of a C array into a PHP list. */
    public static function list(CData $native, int $from, int $count): array
    {
        $values = [];
        for ($i = 0; $i < $count; $i++) {
            $values[] = (float) $native[$from + $i];
        }
        return $values;
    }

    /** Read a C text: FFI gives a string for a returned char pointer and a CData for an array. */
    public static function text(mixed $value): string
    {
        return is_string($value) ? $value : FFI::string($value);
    }
}
