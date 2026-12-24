using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace RiceMath.OutdoorSound;

/// <summary>A complex number result in double precision: real part then imaginary part.</summary>
/// <param name="Re">The real part.</param>
/// <param name="Im">The imaginary part.</param>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct Complex(double Re, double Im);

/// <summary>A complex number result in single precision: real part then imaginary part.</summary>
/// <param name="Re">The real part.</param>
/// <param name="Im">The imaginary part.</param>
[StructLayout(LayoutKind.Sequential)]
public readonly record struct ComplexF32(float Re, float Im);

/// <summary>The kind of a rejected calculation.</summary>
public enum ErrorKind
{
    /// <summary>An input breaks a limit of the calculation.</summary>
    InvalidInput = 1,

    /// <summary>The inputs are valid but the result has no finite value.</summary>
    NoValue = 2,

    /// <summary>A required pointer was null.</summary>
    NullPointer = 3,

    /// <summary>The library stopped the calculation after an internal fault.</summary>
    Panic = 4,

    /// <summary>The library gave a kind that this binding does not know.</summary>
    UnknownError = 5,

    /// <summary>A standard deviation is negative, infinite or NaN.</summary>
    BadStdDev = 6,

    /// <summary>The correlation matrix is not valid.</summary>
    BadCorrelation = 7,

    /// <summary>An output is unavailable at a jump of the formula.</summary>
    Unavailable = 8,
}

[InlineArray(32)]
internal struct Bytes32
{
    private byte first;
}

[InlineArray(128)]
internal struct Bytes128
{
    private byte first;
}

[StructLayout(LayoutKind.Sequential)]
internal struct ErrorDetail
{
    public int Code;
    public uint Set;
    public ulong Expected;
    public ulong Found;
    public ulong Index;
    public double ExpectedValue;
    public double FoundValue;
    public Bytes32 Field;
    public Bytes128 Reason;
}

/// <summary>Thrown when the C library rejects a calculation.</summary>
public sealed class OutdoorSoundException : Exception
{
    private readonly uint set;

    private OutdoorSoundException(string message, ErrorKind kind, string field, string reason, int position,
        uint set, ulong expected, ulong found, ulong index, double expectedValue, double foundValue)
        : base(message)
    {
        Kind = kind;
        Field = field;
        Reason = reason;
        ParameterPosition = position;
        this.set = set;
        Expected = expected;
        Found = found;
        Index = index;
        ExpectedValue = expectedValue;
        FoundValue = foundValue;
    }

    /// <summary>The error kind.</summary>
    public ErrorKind Kind { get; }

    /// <summary>The name of the C input that was rejected; empty when unknown.</summary>
    public string Field { get; }

    /// <summary>The reason text of the C library; empty when none.</summary>
    public string Reason { get; }

    /// <summary>The one-based position of the C input, or zero when unknown.</summary>
    public int ParameterPosition { get; }

    /// <summary>The C presence mask of the numeric detail fields.</summary>
    public uint PresenceMask => set;

    /// <summary>True when <see cref="Expected"/> carries a value.</summary>
    public bool HasExpected => (set & 1) != 0;

    /// <summary>True when <see cref="Found"/> carries a value.</summary>
    public bool HasFound => (set & 2) != 0;

    /// <summary>True when <see cref="Index"/> carries a value.</summary>
    public bool HasIndex => (set & 4) != 0;

    /// <summary>True when <see cref="ExpectedValue"/> carries a value.</summary>
    public bool HasExpectedValue => (set & 8) != 0;

    /// <summary>True when <see cref="FoundValue"/> carries a value.</summary>
    public bool HasFoundValue => (set & 16) != 0;

    /// <summary>An expected count, for example a slice length.</summary>
    public ulong Expected { get; }

    /// <summary>A found count, for example a slice length.</summary>
    public ulong Found { get; }

    /// <summary>The index of the rejected slice element.</summary>
    public ulong Index { get; }

    /// <summary>An expected number.</summary>
    public double ExpectedValue { get; }

    /// <summary>A number that was found.</summary>
    public double FoundValue { get; }

    internal static OutdoorSoundException BadStdDev(int position) =>
        new("BadStdDev: std_dev: must be finite and not negative", ErrorKind.BadStdDev, "std_dev",
            "must be finite and not negative", position, 0, 0, 0, 0, 0, 0);

    internal static OutdoorSoundException Unavailable(string reason) =>
        new("Unavailable: " + reason, ErrorKind.Unavailable, string.Empty, reason, 0, 0, 0, 0, 0, 0, 0);

    internal static OutdoorSoundException From(int status, in ErrorDetail detail)
    {
        int code = detail.Code != 0 ? detail.Code : status;
        int low = code & 0xFF;
        var kind = low >= 1 && low <= 8 ? (ErrorKind)low : ErrorKind.UnknownError;
        string field = Text(detail.Field);
        string reason = Text(detail.Reason);
        string message = $"{kind}: {(field.Length > 0 ? field : "unknown input")}: {reason}";
        return new OutdoorSoundException(message, kind, field, reason, code >> 8, detail.Set, detail.Expected,
            detail.Found, detail.Index, detail.ExpectedValue, detail.FoundValue);
    }

    private static string Text(in Bytes32 bytes) =>
        Decode(MemoryMarshal.CreateReadOnlySpan(in Unsafe.As<Bytes32, byte>(ref Unsafe.AsRef(in bytes)), 32));

    private static string Text(in Bytes128 bytes) =>
        Decode(MemoryMarshal.CreateReadOnlySpan(in Unsafe.As<Bytes128, byte>(ref Unsafe.AsRef(in bytes)), 128));

    private static string Decode(ReadOnlySpan<byte> bytes)
    {
        int end = bytes.IndexOf((byte)0);
        return System.Text.Encoding.UTF8.GetString(end < 0 ? bytes : bytes[..end]);
    }
}

public static partial class OutdoorSound
{
    /// <summary>The environment variable that names the C library file.</summary>
    public const string LibraryVariable = "RICEMATH_OUTDOOR_SOUND_LIB";

    static OutdoorSound()
    {
        NativeLibrary.SetDllImportResolver(typeof(OutdoorSound).Assembly, Resolve);
    }

    /// <summary>The version text of the core library.</summary>
    /// <returns>The version.</returns>
    public static string Version() => Marshal.PtrToStringUTF8(Native.Version()) ?? string.Empty;

    /// <summary>The name of an error kind as the C library spells it.</summary>
    /// <param name="kind">The error kind.</param>
    /// <returns>The kind name.</returns>
    public static string ErrorKindName(ErrorKind kind) =>
        Marshal.PtrToStringUTF8(Native.ErrorKindName((int)kind)) ?? string.Empty;

    internal static string LibraryFileName =>
        OperatingSystem.IsWindows() ? "ricemath_outdoor_sound_capi.dll"
        : OperatingSystem.IsMacOS() ? "libricemath_outdoor_sound_capi.dylib"
        : "libricemath_outdoor_sound_capi.so";

    private static string Rid()
    {
        string os = OperatingSystem.IsWindows() ? "win" : OperatingSystem.IsMacOS() ? "osx" : "linux";
        string arch = RuntimeInformation.ProcessArchitecture == Architecture.Arm64 ? "arm64" : "x64";
        return os + "-" + arch;
    }

    private static IntPtr Resolve(string name, Assembly assembly, DllImportSearchPath? path)
    {
        if (name != Native.Lib)
        {
            return IntPtr.Zero;
        }

        string file = LibraryFileName;
        string? chosen = Environment.GetEnvironmentVariable(LibraryVariable);
        if (!string.IsNullOrEmpty(chosen))
        {
            if (NativeLibrary.TryLoad(chosen, out IntPtr handle))
            {
                return handle;
            }

            throw new DllNotFoundException(
                $"The file named by {LibraryVariable} ('{chosen}') cannot be loaded. Expected file name: {file}.");
        }

        string[] folders = [AppContext.BaseDirectory, Path.GetDirectoryName(assembly.Location) ?? string.Empty];
        foreach (string folder in folders)
        {
            foreach (string candidate in new[]
                     {
                         Path.Combine(folder, "runtimes", Rid(), "native", file),
                         Path.Combine(folder, file),
                     })
            {
                if (File.Exists(candidate) && NativeLibrary.TryLoad(candidate, out IntPtr handle))
                {
                    return handle;
                }
            }
        }

        if (NativeLibrary.TryLoad(Native.Lib, assembly, path, out IntPtr system))
        {
            return system;
        }

        throw new DllNotFoundException(
            $"The C library was not found. Set {LibraryVariable} to the file, or install the package "
            + $"library, or put the file on the system library path. Expected file name: {file}.");
    }
}
