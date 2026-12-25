"""Write csharp/README.md; the function sections copy the plain words of docs/pages/functions.md.

Run from the repository root: python3 -I csharp/tools/readme.py
"""
import pathlib
import re
import sys

sys.path.insert(0, "tools")
import check_pages

text = pathlib.Path("docs/pages/functions.md").read_text(encoding="utf-8")
header = pathlib.Path("capi/include/ricemath_outdoorsound.h").read_text(encoding="utf-8")
exports = {m.group(1) for m in re.finditer(r"rm_outdoorsound_(\w+)\(", header)}


def pas(name: str) -> str:
    """Return the PascalCase form of a snake_case name."""
    return "".join(w.capitalize() for w in name.split("_"))


def cam(name: str) -> str:
    """Return the camelCase form of a snake_case name."""
    p = pas(name)
    return p[0].lower() + p[1:]


def field(body: str, label: str) -> str:
    """Return the labelled field of a function section, or an empty string."""
    m = re.search(rf"\*\*{re.escape(label)}:\*\*(.*?)(?=\n\*\*[A-Z]|\Z)", body, re.DOTALL)
    return f"**{label}:**{m.group(1).rstrip()}" if m else ""


out = []
for name, body in check_pages.sections(text):
    if name not in exports:
        continue
    inputs = field(body, "Inputs")
    inputs = re.sub(r"^- `(\w+)`", lambda m: f"- `{cam(m.group(1))}`", inputs, flags=re.MULTILINE)
    parts = [
        "**In plain words:** " + check_pages.plain_words(body),
        inputs,
        field(body, "Result"),
        field(body, "It fails when"),
    ]
    out.append(f"### {pas(name)}\n\n" + "\n\n".join(parts) + "\n")
omitted = [n for n, _ in check_pages.sections(text) if n not in exports]
assert len(out) == 25, len(out)

page = """# Outdoor sound for C# and .NET

%(languages)s

This library estimates how much sound reaches a place outdoors.
It calculates air loss, spreading, ground reflection, barriers and bent sound rays.
You supply air conditions, distances and the coefficients required by your model.
Use .NET 10 or later. No other package is needed.

## Install and run

Add the NuGet package. It holds the C library, so you install nothing else:

```sh
dotnet add package RiceMath.OutdoorSound
```

The package holds the C library in `runtimes/<rid>/native/` for these platforms:
linux-x64, linux-arm64, osx-x64, osx-arm64 and win-x64.
The package has no library for win-arm64, because the release workflow does not build that platform.
On that platform, build the C library yourself and set `RICEMATH_OUTDOOR_SOUND_LIB`.

To use the C# source and build the C library from source, install Rust and run:

```sh
cargo build --release -p ricemath-outdoor-sound-capi
```

Then reference the project in your own project file:

```xml
<ItemGroup>
  <ProjectReference Include="csharp/src/RiceMath.OutdoorSound.csproj" />
</ItemGroup>
```

The assembly loads the C library in this order:

1. The file named by the environment variable `RICEMATH_OUTDOOR_SOUND_LIB`.
2. The library of the package, in `runtimes/<rid>/native/` or beside the assembly.
3. The system library search.

The file is `libricemath_outdoor_sound_capi.so` on Linux,
`libricemath_outdoor_sound_capi.dylib` on macOS, or `ricemath_outdoor_sound_capi.dll` on Windows.
When no library loads, a `DllNotFoundException` names the variable and the expected file name.

## Example

This complete program prints a sound level and then shows a rejected input:

```csharp
using System.Globalization;
using RiceMath.OutdoorSound;

double level = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0);
Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Receiver: {level:F3} dB"));
try
{
    OutdoorSound.AttenuationCoefficient(1000.0, 293.15, 150.0, 101325.0);
}
catch (OutdoorSoundException error)
{
    Console.WriteLine($"{error.Kind}: {error.Field}");
}
```

Output:

```text
Receiver: 55.029 dB
InvalidInput: relative_humidity
```

The same assembly works from F#:

```fsharp
open RiceMath.OutdoorSound

let level = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0)
printfn "Receiver: %%.3f dB" level
```

And from Visual Basic:

```vb
Imports RiceMath.OutdoorSound

Module Example
    Sub Main()
        Dim level As Double = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0)
        Console.WriteLine("Receiver: " & level.ToString("F3", \
Globalization.CultureInfo.InvariantCulture) & " dB")
    End Sub
End Module
```

## Read an error

A rejected calculation throws `OutdoorSoundException`.
`Kind` is an `ErrorKind`: `InvalidInput`, `NoValue`, `NullPointer`, `Panic`, \
`UnknownError`, `BadStdDev`, `BadCorrelation` or `Unavailable`.
`Field` names the C input and `Reason` explains the failure.
`ParameterPosition` is its one-based C position, or zero when unknown.
The message holds the kind, the field and the reason. A C status number never reaches you.

`PresenceMask` is the C detail presence mask. Check `HasExpected`, `HasFound`, `HasIndex`,
`HasExpectedValue` and `HasFoundValue` before you read `Expected`, `Found`, `Index`,
`ExpectedValue` or `FoundValue`. A zero in an absent field carries no meaning.
A point or complex input whose span does not hold two values throws \
`ArgumentException` before the C call.

## Functions

Call the static methods of `RiceMath.OutdoorSound.OutdoorSound`.
Each calculation has a `double` form and a `float` overload with the same name.
A whole-number literal such as `100` picks the `float` form; write `100.0` for `double`.
Slices are `ReadOnlySpan<double>` or `ReadOnlySpan<float>`; an array converts to a span.
A point is a span of two values. A complex input is a span of the real part then the imaginary part.
`DelanyBazleyImpedance` and `PlaneWaveReflectionCoefficient` return `Complex` or `ComplexF32`,
`readonly record struct` values with `Re` and `Im`.
Calls can run at the same time on many threads.

Lengths use metres, temperatures kelvin, pressure pascals and angles radians.
Relative humidity and molar concentration use percent. Levels and losses use decibels.
The spreading functions assume air impedance of 400 pascal seconds per metre.
A passive ground impedance has a negative imaginary part.
The input limits are numerical checks; you must check the physical model's range.
Supply table coefficients and limits yourself. The equations do not replace engineering judgement.

%(functions)s
### Version

**In plain words:** Tells you which version of the core library is loaded.

**Result:** The version text of the loaded C library.

### ErrorKindName

**In plain words:** Gives the name that the C library uses for an error kind.

**Inputs:**

- `kind` (no unit): an `ErrorKind` value.

**Result:** The kind name as text, for example `INVALID_INPUT`.

## C coverage and exclusions

Every C function has a C# method, except the function below.
The header declares no callback or solver function, so this API needs no callback interface.

Excluded C function: `rm_outdoorsound_error_kind` — it takes a raw status code, \
and a status code never reaches the caller; \
the `Kind` property of the exception gives the kind as an `ErrorKind`.

The Rust float trait and its constructor have no corresponding C functions:

Not in this language: %(omitted)s

Use the numeric operations of .NET for those Rust float trait operations.

## Numbers with an uncertainty

You can give a call a measured number for each input: a value and its standard deviation.
The method has the same name as the plain method. The plain call does not change.
Each real argument becomes a `Measured`; `Measured.Exact(x)` is an exact input.
The inputs are independent. For linked inputs, call the method with the ending `Propagate`.
It takes spans of values and standard deviations and a correlation matrix.

```csharp
using System.Globalization;
using RiceMath.OutdoorSound;

double plain = OutdoorSound.AttenuationCoefficient(1000.0, 293.15, 99.0, 101325.0);
Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Plain: {plain:F6} dB per metre"));
var result = OutdoorSound.AttenuationCoefficient(Measured.Exact(1000.0), Measured.Exact(293.15),
    new Measured(99.0, 2.0), Measured.Exact(101325.0));
Console.WriteLine(string.Create(CultureInfo.InvariantCulture,
    $"Uncertain: {result.Value:F6} +/- {result.StdDev:F6} dB per metre"));
foreach (string warning in result.Warnings)
{
    Console.WriteLine(warning);
}
```

Output:

```text
Plain: 0.005411 dB per metre
Uncertain: 0.005411 +/- 0.000022 dB per metre
near_limit (input relative_humidity): the point is within 2 standard deviations of a limit \
or near a corner
```

`Value` has the bits of the plain result. `Gradient` holds the partial derivatives.
A `near_limit` warning means that the input, plus or minus 2 standard deviations, leaves its range.
You get the full result and `Warnings` names the input; `ToString` shows it. It is not a failure.
Plain calls do not change: same signature, result and error messages.
A standard deviation that is negative, infinite or NaN throws `OutdoorSoundException` with kind
`BadStdDev` and the field `std_dev`. Other new kinds are `BadCorrelation` and `Unavailable`.
When an output is unavailable at a jump of the formula, read it with `IsAvailable` first;
`Value` and `StdDev` of an unavailable output throw `OutdoorSoundException` with the reason.
A call with one output that is unavailable throws at once.

## Release notes

Version 0.1.2: C# bindings for all 25 calculations in both precisions and the C queries.
Includes structured errors, span arguments and complex result records.

%(footer)s
"""
body = page % {
    "languages": check_pages.LANGUAGES,
    "functions": "\n".join(out),
    "omitted": ", ".join(omitted),
    "footer": check_pages.FOOTER,
}
pathlib.Path("csharp/README.md").write_text(body, encoding="utf-8")
print("wrote csharp/README.md", len(out), "functions")
