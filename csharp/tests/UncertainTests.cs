using System.Globalization;
using RiceMath.OutdoorSound;

namespace RiceMath.OutdoorSound.Tests;

/// <summary>Tests of the Measured overloads and the Propagate methods.</summary>
internal static class UncertainTests
{
    private static double[] Nums(string text) =>
        text.Split(',').Select(t => double.Parse(t, CultureInfo.InvariantCulture)).ToArray();

    private static bool Close(double a, double b, double rel) =>
        Math.Abs(a - b) <= rel * Math.Max(Math.Abs(a), Math.Abs(b)) + 1e-300;

    internal static void Run(string root)
    {
        PlainCalls();
        Replay(root);
        Bits();
        Warnings();
        Errors();
        ReadmeExample(root);
        Console.WriteLine("uncertain: checked");
    }

    // Plain calls with double and float arguments compile without a cast: no overload is ambiguous.
    private static void PlainCalls()
    {
        double a = OutdoorSound.SaturationPressureRatio(293.15);
        float b = OutdoorSound.SaturationPressureRatio(293.15f);
        double c = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0);
        float d = OutdoorSound.PointSourceLevel(100f, 1f, 50f);
        Complex z = OutdoorSound.DelanyBazleyImpedance(1000.0, 20000.0);
        double e = OutdoorSound.BarrierPathDifference([0.0, 0.0], [10.0, 0.5], [30.0, 1.5]);
        Program.Check(a > 0 && b > 0 && Math.Abs(c - 55.029) < 0.0005 && d > 0 && z.Re > 0 && double.IsFinite(e),
            "plain calls");
    }

    private static void Replay(string root)
    {
        int rows = 0;
        foreach (string line in File.ReadLines(Path.Combine(root, "tests/data/uncertain_reference.tsv")))
        {
            if (line.StartsWith('#'))
            {
                continue;
            }

            string[] c = line.Split('\t');
            string[] name = c[0].Split('.');
            double[] v = Nums(c[1]);
            double[] s = Nums(c[2]);
            double[] g = Nums(c[3]);
            double sd = double.Parse(c[4], CultureInfo.InvariantCulture);
            if (!ReplayTableU.Functions.TryGetValue(name[0], out var f))
            {
                Program.Check(false, "no function " + name[0]);
                continue;
            }

            UncertainValue o = name.Length > 1 && name[1] == "im" ? f(v, s).Im : f(v, s).Re;
            Program.Check(o.Gradient.Count == g.Length, c[0] + " gradient length");
            for (int i = 0; i < g.Length && i < o.Gradient.Count; i++)
            {
                Program.Check(Close(o.Gradient[i], g[i], 1e-9), $"{c[0]} gradient {i}: {o.Gradient[i]:R} vs {g[i]:R}");
            }

            Program.Check(Close(o.StdDev, sd, 1e-3) || Math.Abs(o.StdDev - sd) < 1e-300 + 2e-3 * Math.Abs(sd),
                $"{c[0]} std_dev {o.StdDev:R} vs {sd:R}");
            rows++;
        }

        Program.Check(rows >= 70, "replayed rows " + rows);
        Console.WriteLine($"replay uncertain_reference.tsv: {rows} rows");
    }

    private static void Bits()
    {
        double plain = OutdoorSound.AttenuationCoefficient(1000.0, 293.15, 50.0, 101325.0);
        var r = OutdoorSound.AttenuationCoefficient(new Measured(1000.0, 1.0), new Measured(293.15, 0.5),
            new Measured(50.0, 2.0), new Measured(101325.0, 100.0));
        Program.Check(BitConverter.DoubleToInt64Bits(r.Value) == BitConverter.DoubleToInt64Bits(plain), "value bits");
        Program.Check(r.StdDev > 0 && r.Gradient.Count == 4 && r.Warnings.Count == 0, "std_dev and gradient");
        var x = OutdoorSound.AttenuationCoefficient(Measured.Exact(1000.0), Measured.Exact(293.15),
            Measured.Exact(50.0), Measured.Exact(101325.0));
        Program.Check(x.StdDev == 0 && x.Value == plain, "exact inputs give std_dev 0");
        var pair = OutdoorSound.DelanyBazleyImpedance(new Measured(1000.0, 10.0), new Measured(20000.0, 100.0));
        Complex z = OutdoorSound.DelanyBazleyImpedance(1000.0, 20000.0);
        Program.Check(pair.Re.Value == z.Re && pair.Im.Value == z.Im && pair.Outputs.Count == 2, "complex result");
    }

    private static void Warnings()
    {
        var r = OutdoorSound.AttenuationCoefficient(new Measured(1000.0, 1.0), new Measured(293.15, 0.5),
            new Measured(99.9, 0.1), new Measured(101325.0, 100.0));
        string text = r.ToString();
        Program.Check(r.Warnings.Count > 0 && r.Warnings[0].Contains("near_limit") && r.Warnings[0].Contains("relative_humidity"),
            "near_limit warning names the input: " + text);
        Program.Check(text.Contains("near_limit", StringComparison.Ordinal) && double.IsFinite(r.Value), "ToString shows it");
    }

    // The program of the README section, run here; its output must equal the page.
    private static string ReadmeProgram()
    {
        var writer = new StringWriter(CultureInfo.InvariantCulture);
        double plain = OutdoorSound.AttenuationCoefficient(1000.0, 293.15, 99.0, 101325.0);
        writer.WriteLine($"Plain: {plain:F6} dB per metre");
        var result = OutdoorSound.AttenuationCoefficient(Measured.Exact(1000.0), Measured.Exact(293.15),
            new Measured(99.0, 2.0), Measured.Exact(101325.0));
        writer.WriteLine($"Uncertain: {result.Value:F6} +/- {result.StdDev:F6} dB per metre");
        foreach (string warning in result.Warnings)
        {
            writer.WriteLine(warning);
        }

        return writer.ToString().ReplaceLineEndings("\n");
    }

    private static void ReadmeExample(string root)
    {
        string readme = File.ReadAllText(Path.Combine(root, "csharp/README.md"));
        string actual = ReadmeProgram();
        Console.WriteLine(actual);
        Program.Check(readme.Contains("```text\n" + actual + "```", StringComparison.Ordinal),
            "README uncertain output equals the program output");
    }

    private static void Errors()
    {
        var e = Program.Assert<OutdoorSoundException>(() => _ = new Measured(1.0, -1.0));
        Program.Check(e.Kind == ErrorKind.BadStdDev && e.Field == "std_dev", "Measured check");
        Program.Assert<OutdoorSoundException>(() => _ = new Measured(1.0, double.NaN));
        Program.Assert<OutdoorSoundException>(() => _ = new Measured(1.0, double.PositiveInfinity));
        var p = Program.Assert<OutdoorSoundException>(() =>
            OutdoorSound.PointSourceLevelPropagate([100.0, 1.0, 50.0], [0.0, -1.0, 0.0]));
        Program.Check(p.Kind == ErrorKind.BadStdDev && p.Field == "directivity_factor" && p.ParameterPosition == 2,
            "propagate std_dev error: " + p.Message);
        var m = Program.Assert<OutdoorSoundException>(() =>
            OutdoorSound.PointSourceLevelPropagate([100.0, 1.0, 50.0], [1.0, 1.0, 1.0], [1, 0.5, 0, 0.2, 1, 0, 0, 0, 1]));
        Program.Check(m.Kind == ErrorKind.BadCorrelation, "correlation error: " + m.Message);
        Program.Assert<ArgumentException>(() => OutdoorSound.PointSourceLevelPropagate([1.0, 2.0], [0.0, 0.0]));
        var d = Program.Assert<OutdoorSoundException>(() => OutdoorSound.PointSourceLevel(
            new Measured(100.0, 1.0), new Measured(1.0, 0.1), new Measured(-5.0, 0.1)));
        Program.Check(d.Kind == ErrorKind.InvalidInput && d.Field == "distance", "domain error: " + d.Message);
        var u = Program.Assert<OutdoorSoundException>(() => OutdoorSound.ShadowZoneDistancePropagate(
            [0.0, 1.5, 340.0, -0.1], [0.1, 0.0, 0.0, 0.0]));
        Program.Check(u.Kind == ErrorKind.Unavailable && u.Reason.Length > 0, "unavailable: " + u.Message);
        var unavailable = new UncertainValue(1.0, double.NaN, [0.5], [], "jump");
        Program.Check(!unavailable.IsAvailable, "IsAvailable");
        Program.Assert<OutdoorSoundException>(() => _ = unavailable.StdDev);
    }
}
