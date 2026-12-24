using System.Runtime.InteropServices;

namespace RiceMath.OutdoorSound;

/// <summary>One measured number: a value and its standard deviation (the unit of the value; for a temperature a difference).</summary>
public readonly record struct Measured
{
    /// <summary>Make a measured number. The standard deviation must be finite and not negative.</summary>
    /// <param name="value">The nominal value.</param>
    /// <param name="stdDev">The standard deviation; 0 is an exact input.</param>
    /// <exception cref="OutdoorSoundException">The standard deviation is negative, infinite or NaN.</exception>
    public Measured(double value, double stdDev)
    {
        if (!double.IsFinite(stdDev) || stdDev < 0)
        {
            throw OutdoorSoundException.BadStdDev(0);
        }

        Value = value;
        StdDev = stdDev;
    }

    /// <summary>The nominal value.</summary>
    public double Value { get; }

    /// <summary>The standard deviation.</summary>
    public double StdDev { get; }

    /// <summary>An exact input: the standard deviation is 0.</summary>
    /// <param name="value">The value.</param>
    /// <returns>The measured number.</returns>
    public static Measured Exact(double value) => new(value, 0);
}

/// <summary>One output of an uncertain call: value, standard deviation, gradient and warnings.</summary>
public sealed record UncertainValue
{
    private readonly double value;
    private readonly double stdDev;
    private readonly double[] gradient;
    private readonly string unavailableReason;

    internal UncertainValue(double value, double stdDev, double[] gradient, IReadOnlyList<string> warnings,
        string unavailableReason)
    {
        this.value = value;
        this.stdDev = stdDev;
        this.gradient = gradient;
        Warnings = warnings;
        this.unavailableReason = unavailableReason;
    }

    /// <summary>True when the output can be read. A jump at a seam makes it unavailable.</summary>
    public bool IsAvailable => unavailableReason.Length == 0;

    /// <summary>The value; it has the bits of the plain result.</summary>
    /// <exception cref="OutdoorSoundException">The output is unavailable; the reason names why.</exception>
    public double Value => IsAvailable ? value : throw OutdoorSoundException.Unavailable(unavailableReason);

    /// <summary>The standard deviation of the value.</summary>
    /// <exception cref="OutdoorSoundException">The output is unavailable; the reason names why.</exception>
    public double StdDev => IsAvailable ? stdDev : throw OutdoorSoundException.Unavailable(unavailableReason);

    /// <summary>The partial derivatives of this output for each input, in the order of the plain function.</summary>
    public IReadOnlyList<double> Gradient => gradient;

    /// <summary>The near_limit warnings; each names the input.</summary>
    public IReadOnlyList<string> Warnings { get; }

    /// <inheritdoc />
    public override string ToString()
    {
        if (!IsAvailable)
        {
            return "unavailable: " + unavailableReason;
        }

        string text = FormattableString.Invariant($"{value:R} +/- {stdDev:R}");
        return Warnings.Count == 0 ? text : text + " [" + string.Join("; ", Warnings) + "]";
    }
}

/// <summary>The result of an uncertain call: one output, or two (real then imaginary) for a complex result.</summary>
public sealed record UncertainResult
{
    internal UncertainResult(IReadOnlyList<UncertainValue> outputs)
    {
        Outputs = outputs;
    }

    /// <summary>The outputs in the order of the plain result.</summary>
    public IReadOnlyList<UncertainValue> Outputs { get; }

    /// <summary>The first output (the real part of a complex result).</summary>
    public UncertainValue First => Outputs[0];

    /// <summary>The real part of a complex result.</summary>
    public UncertainValue Re => Outputs[0];

    /// <summary>The imaginary part of a complex result.</summary>
    /// <exception cref="InvalidOperationException">The result has one output.</exception>
    public UncertainValue Im => Outputs.Count > 1 ? Outputs[1] : throw new InvalidOperationException("The result has one output.");

    /// <summary>The value of the first output.</summary>
    public double Value => First.Value;

    /// <summary>The standard deviation of the first output.</summary>
    public double StdDev => First.StdDev;

    /// <summary>The gradient of the first output.</summary>
    public IReadOnlyList<double> Gradient => First.Gradient;

    /// <summary>True when the first output can be read.</summary>
    public bool IsAvailable => First.IsAvailable;

    /// <summary>The warnings of all outputs.</summary>
    public IReadOnlyList<string> Warnings => Outputs.SelectMany(o => o.Warnings).Distinct().ToArray();

    /// <inheritdoc />
    public override string ToString() => string.Join(", ", Outputs.Select(o => o.ToString()));
}

[StructLayout(LayoutKind.Sequential)]
internal struct UncertainRaw
{
    public double Value;
    public double StdDev;
    public uint Note;
    public uint Reserved;
}

public static partial class OutdoorSound
{
    internal static double[] Flatten(ReadOnlySpan<Measured> inputs, bool values)
    {
        var r = new double[inputs.Length];
        for (int i = 0; i < r.Length; i++)
        {
            r[i] = values ? inputs[i].Value : inputs[i].StdDev;
        }

        return r;
    }

    internal static UncertainResult Build(UncertainRaw[] raw, double[] grad, int inputs, string[] names)
    {
        var outs = new UncertainValue[raw.Length];
        for (int k = 0; k < raw.Length; k++)
        {
            uint note = raw[k].Note;
            var warnings = new List<string>();
            string reason = string.Empty;
            string text = Marshal.PtrToStringUTF8(Native.NoteText(note)) ?? string.Empty;
            if ((note & 0xFF) == 1)
            {
                text = text.StartsWith("near_limit: ", StringComparison.Ordinal) ? text["near_limit: ".Length..] : text;
                int at = (int)((note >> 8) & 0xFF);
                string who = at >= 1 && at <= names.Length ? $" (input {names[at - 1]})" : string.Empty;
                warnings.Add("near_limit" + who + ": " + text);
            }
            else if ((note & 0xFF) == 2)
            {
                reason = text.Length > 0 ? text : "unavailable";
            }

            outs[k] = new UncertainValue(raw[k].Value, raw[k].StdDev, grad[(k * inputs)..((k + 1) * inputs)],
                warnings, reason);
        }

        return new UncertainResult(outs);
    }

    internal static void CheckLengths(int n, int values, int stdDevs, int correlation)
    {
        if (values != n || stdDevs != n)
        {
            throw new ArgumentException($"values and stdDevs must each hold exactly {n} numbers.");
        }

        if (correlation != 0 && correlation != n * n)
        {
            throw new ArgumentException($"correlation must be empty or hold {n * n} numbers, row-major.");
        }
    }
}
