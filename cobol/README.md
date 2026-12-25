# ricemath-outdoorsound for COBOL

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library helps you estimate how much sound reaches a place outdoors.
You write COBOL (GnuCOBOL). A compiled C library does the calculation.

## A plain call

The program `example/traffic.cob` calls the C library with `CALL`. Numbers go `BY VALUE`, results
and the error record come back `BY REFERENCE`, and the status is the return value.

```cobol
COPY "rm-constants.cpy".
COPY "rm-detail.cpy".
CALL "rm_outdoorsound_point_source_level"
    USING BY VALUE power-level directivity distance
          BY REFERENCE level rm-error-detail
    RETURNING call-status
END-CALL.
```

Build with `cobc -x -free -fstatic-call -I cobol/copy -A "-include cobol/include/rm_call.h"`, and link
`libricemath_outdoor_sound_capi.a` with `-lm -ldl -lpthread`.

## Measured inputs

A measured input has a value and a standard deviation (`std_dev`). The copybook `rm-uncertain.cpy`
has one `-U` name for each function, for example `rm-point-source-level-u`, and an `-F32-U` name for
the single precision form. The name is the C `_propagate` routine. Pass the values and the standard
deviations as arrays `BY REFERENCE`, in the order of the plain call. Use `BY VALUE NULL` for the
correlation (independent inputs) and for the gradient if you do not need it.

Plain call and measured call side by side:

```cobol
*> plain
CALL "rm_outdoorsound_point_source_level"
    USING BY VALUE power-level directivity distance
          BY REFERENCE level rm-error-detail RETURNING call-status.
*> measured: values in v3, standard deviations in d3
CALL rm-point-source-level-u
    USING BY REFERENCE values-3 devs-3 BY VALUE null-ptr
          BY REFERENCE rm-uncertain BY VALUE null-ptr rm-error-detail
    RETURNING call-status.
```

The result `rm-uncertain` holds `rm-u-value`, `rm-u-std-dev` and `rm-u-note`. An exact input has a
standard deviation of 0. A negative, infinite or NaN standard deviation gives the status
`rm-outdoorsound-bad-std-dev` plus 256 times the input position, and the reason says so.

## Tests

`tools/gate.sh` builds each file of `cobol/tests/` with the command above plus `-Wall`, and runs it
against `target/release/libricemath_outdoor_sound_capi.a`. `cobc` (GnuCOBOL 3 or later) is required; a
missing `cobc` stops the gate. The replay test prints `cobol replay: 1915 fixture rows with equal bits`.

### Notes

Always read the note of each result. The low byte of `rm-u-note` is the kind
(`rm-note-near-limit`, `rm-note-unavailable`); the rest divided by 256 is the 1-based input that
caused it. `CALL "rm_outdoor_sound_note_text" USING BY VALUE rm-u-note RETURNING note-ptr` gives the
text. `example/notes.cob` shows a valid result with a `near_limit` note, a core error and a bad
standard deviation.

The plain calls do not change: their signatures, types, errors and result bits stay as before.
