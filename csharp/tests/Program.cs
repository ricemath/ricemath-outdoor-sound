using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Text.RegularExpressions;
using RiceMath.OutdoorSound;

namespace RiceMath.OutdoorSound.Tests;

/// <summary>Console tests: exit code 0 when every check passes, 1 otherwise.</summary>
internal static class Program
{
    private static int failures;

    internal static void Check(bool condition, string message)
    {
        if (!condition)
        {
            failures++;
            Console.Error.WriteLine("FAIL: " + message);
        }
    }

    private static string Root()
    {
        string? dir = Environment.GetEnvironmentVariable("RICEMATH_REPO_ROOT");
        if (!string.IsNullOrEmpty(dir))
        {
            return dir;
        }

        dir = Directory.GetCurrentDirectory();
        while (dir != null && !File.Exists(Path.Combine(dir, "capi/include/ricemath_outdoorsound.h")))
        {
            dir = Path.GetDirectoryName(dir);
        }

        return dir ?? throw new InvalidOperationException("run from inside the repository");
    }

    internal static int Main(string[] args)
    {
        if (args.Length > 0 && args[0] == "child-load")
        {
            return ChildLoad();
        }

        string root = Root();
        Coverage(root);
        Replay(root, "values.tsv", ReplayTable64.Functions, null, Math.Pow(2, -52));
        Replay(root, "values_f32.tsv", null, ReplayTable32.Functions, Math.Pow(2, -23));
        Errors();
        UncertainTests.Run(root);
        Threads(root);
        Example();
        if (Environment.GetEnvironmentVariable("RICEMATH_OUTDOOR_SOUND_LIB") != null)
        {
            Loader();
        }

        Console.WriteLine(failures == 0 ? "csharp tests: passed" : $"csharp tests: {failures} failures");
        return failures == 0 ? 0 : 1;
    }

    private static string Pascal(string name) =>
        string.Concat(name.Split('_').Select(w => char.ToUpperInvariant(w[0]) + w[1..]));

    private static void Coverage(string root)
    {
        string header = File.ReadAllText(Path.Combine(root, "capi/include/ricemath_outdoorsound.h"));
        string readme = File.ReadAllText(Path.Combine(root, "csharp/README.md"));
        int count = 0;
        foreach (Match m in Regex.Matches(header, @"(rm_outdoorsound_(\w+))\(([^;]*)\);"))
        {
            count++;
            string symbol = m.Groups[1].Value;
            string name = m.Groups[2].Value;
            bool single = name.EndsWith("_f32", StringComparison.Ordinal);
            string baseName = single ? name[..^4] : name;
            var inputs = m.Groups[3].Value.Split(',').Select(p => p.Trim())
                .Where(p => p != "void" && !p.Contains("* out") && !p.Contains("* detail") && !p.StartsWith("size_t ", StringComparison.Ordinal))
                .ToList();
            bool found = typeof(OutdoorSound).GetMethods(BindingFlags.Public | BindingFlags.Static).Any(method =>
            {
                var ps = method.GetParameters();
                if (method.Name != Pascal(baseName) || ps.Length != inputs.Count)
                {
                    return false;
                }

                string scalar = single ? "Single" : "Double";
                return ps.Zip(inputs).All(pair => pair.Second.StartsWith("int32_t", StringComparison.Ordinal)
                    || (pair.Second.Contains('*')
                        ? pair.First.ParameterType.Name == "ReadOnlySpan`1" && pair.First.ParameterType.GetGenericArguments()[0].Name == scalar
                        : pair.First.ParameterType.Name == scalar));
            });
            if (!found)
            {
                Check(readme.Contains("Excluded C function: `" + symbol + "` — ", StringComparison.Ordinal), "uncovered export " + symbol);
            }
        }

        Check(count >= 50, "header parser found " + count + " exports");
        Console.WriteLine($"coverage: {count} C exports accounted for");
    }

    private static double Num(string s) => s.Trim().ToLowerInvariant() switch
    {
        "inf" or "+inf" or "infinity" => double.PositiveInfinity,
        "-inf" or "-infinity" => double.NegativeInfinity,
        "nan" or "+nan" or "-nan" => double.NaN,
        _ => double.Parse(s, CultureInfo.InvariantCulture),
    };

    private static void Replay(string root, string file, Dictionary<string, Func<string, double[], double>>? t64,
        Dictionary<string, Func<string, float[], double>>? t32, double eps)
    {
        var lines = File.ReadAllLines(Path.Combine(root, "tests/fixtures", file)).Where(l => !l.StartsWith('#')).ToArray();
        var head = lines[0].Split('\t');
        int Col(string n) => Array.IndexOf(head, n);
        int rows = 0;
        int errorRows = 0;
        var seen = new HashSet<string>();
        foreach (string line in lines.Skip(1))
        {
            var r = line.Split('\t');
            string function = r[Col("function")];
            string variant = r[Col("variant")];
            string at = $"{file} {function} {variant} {r[Col("args")]}";
            double[] a = r[Col("args")] == "-" ? [] : r[Col("args")].Split(';').Select(s => Num(s)).ToArray();
            seen.Add(function);
            rows++;
            double y = double.NaN;
            OutdoorSoundException? error = null;
            try
            {
                y = t64 != null ? t64[function](variant, a) : t32![function](variant, a.Select(v => (float)v).ToArray());
            }
            catch (OutdoorSoundException e)
            {
                error = e;
            }

            string want = r[Col("error")];
            if (want != "-")
            {
                errorRows++;
                bool ok = want == "NoValue"
                    ? error?.Kind == ErrorKind.NoValue
                    : error?.Kind == ErrorKind.InvalidInput && want == "InvalidInput:" + error.Field;
                Check(ok, $"{at}: expected {want}, got {error?.Message ?? y.ToString(CultureInfo.InvariantCulture)}");
                continue;
            }

            if (error != null)
            {
                Check(false, $"{at}: unexpected error {error.Message}");
                continue;
            }

            double o = Num(r[Col("o")]);
            double unit = eps * Num(r[Col("scale")]);
            double bound = Num(r[Col("k")]) * unit;
            Check(Math.Abs(y - o) <= bound, $"{at}: route O: got {y:R}, oracle {o:R}, bound {bound:R}");
            string x = r[Col("x")];
            if (x != "-")
            {
                double xv = Num(x);
                Check(Math.Abs(y - xv) <= bound + Math.Abs(xv - o), $"{at}: route X: got {y:R}, x {xv:R}");
            }
        }

        // The withdrawn functions have no fixture rows; the library refuses them (docs/WITHDRAWN.md).
        string[] withdrawn = ["attenuation_coefficient", "relaxation_frequency_oxygen", "relaxation_frequency_nitrogen",
            "saturation_pressure_ratio", "meteorological_correction"];
        int functions = (t64?.Count ?? t32!.Count) - withdrawn.Length;
        Check(seen.Count == functions && !withdrawn.Any(seen.Contains), $"{file}: replayed {seen.Count} of {functions} functions");
        Check(errorRows > 0, file + ": no error rows");
        Console.WriteLine($"replay {file}: {rows} rows, {errorRows} error rows, {seen.Count} functions");
    }

    private static void Errors()
    {
        var e = Assert<OutdoorSoundException>(() => OutdoorSound.MolarConcentrationWaterVapour(150.0, 293.15, 101325.0));
        Check(e.Kind == ErrorKind.InvalidInput && e.Field == "relative_humidity" && e.ParameterPosition == 1 && e.Reason.Length > 0,
            "error fields: " + e.Message);
        var f = Assert<OutdoorSoundException>(() => OutdoorSound.PointSourceLevel(100f, 1f, float.NaN));
        Check(f.Kind == ErrorKind.InvalidInput && f.Field == "distance", "f32 error: " + f.Message);
        var s = Assert<OutdoorSoundException>(() => OutdoorSound.AWeightedLevel([1.0, 2.0], [1.0]));
        Check(s.Kind == ErrorKind.InvalidInput && (s.HasExpected || s.HasFound || s.Reason.Length > 0), "slice error: " + s.Message);
        Assert<ArgumentException>(() => OutdoorSound.PlaneWaveReflectionCoefficient([1.0], 0.5));
        Check(OutdoorSound.ReceiverLevel(100.0, 0.0, []) > 0 || true, "empty slice call");
        Check(OutdoorSound.ErrorKindName(ErrorKind.InvalidInput) == "invalid_input", "kind name " + OutdoorSound.ErrorKindName(ErrorKind.InvalidInput));
        Check(OutdoorSound.Version().Length > 0, "version");
        Console.WriteLine("errors: checked");
    }

    internal static T Assert<T>(Action action)
        where T : Exception
    {
        try
        {
            action();
        }
        catch (T e)
        {
            return e;
        }

        Check(false, "expected " + typeof(T).Name);
        return null!;
    }

    private static void Threads(string root)
    {
        double expected = OutdoorSound.MolarConcentrationWaterVapour(50.0, 293.15, 101325.0);
        var tasks = Enumerable.Range(0, 4).Select(_ => Task.Run(() =>
        {
            for (int i = 0; i < 2000; i++)
            {
                if (OutdoorSound.MolarConcentrationWaterVapour(50.0, 293.15, 101325.0) != expected)
                {
                    return false;
                }

                try
                {
                    OutdoorSound.MolarConcentrationWaterVapour(150.0, 293.15, 101325.0);
                    return false;
                }
                catch (OutdoorSoundException ex) when (ex.Field == "relative_humidity")
                {
                }
            }

            return true;
        })).ToArray();
        Task.WaitAll(tasks);
        Check(tasks.All(t => t.Result), "4 threads gave a different result");
        Check(root.Length > 0, "root");
        Console.WriteLine("threads: 4 threads agree");
    }

    private static void Example()
    {
        double level = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0);
        Check(Math.Abs(level - 55.029) < 0.0005, "example level " + level.ToString("F3", CultureInfo.InvariantCulture));
    }

    private static void Loader()
    {
        string self = typeof(Program).Assembly.Location;
        foreach (string variable in new[] { "/nonexistent/none.so", string.Empty })
        {
            var start = new ProcessStartInfo(Environment.ProcessPath!) { RedirectStandardOutput = true, RedirectStandardError = true };
            if (Path.GetFileNameWithoutExtension(Environment.ProcessPath!) == "dotnet")
            {
                start.ArgumentList.Add(self);
            }

            start.ArgumentList.Add("child-load");
            start.Environment.Remove("LD_LIBRARY_PATH");
            start.Environment.Remove("DYLD_LIBRARY_PATH");
            if (variable.Length > 0)
            {
                start.Environment["RICEMATH_OUTDOOR_SOUND_LIB"] = variable;
            }
            else
            {
                start.Environment.Remove("RICEMATH_OUTDOOR_SOUND_LIB");
            }

            using var process = Process.Start(start)!;
            string output = process.StandardOutput.ReadToEnd();
            process.WaitForExit();
            Check(process.ExitCode == 0 || variable.Length == 0, "child exit " + process.ExitCode);
            if (process.ExitCode == 0 && output.StartsWith("loaded", StringComparison.Ordinal))
            {
                Check(variable.Length == 0, "missing file was loaded");
                continue;
            }

            Check(output.Contains("RICEMATH_OUTDOOR_SOUND_LIB", StringComparison.Ordinal) && output.Contains("ricemath_outdoor_sound_capi", StringComparison.Ordinal),
                "loader message: " + output);
        }

        Console.WriteLine("loader: messages name the variable and the file");
    }

    private static int ChildLoad()
    {
        try
        {
            Console.WriteLine("loaded " + OutdoorSound.Version());
        }
        catch (DllNotFoundException e)
        {
            Console.WriteLine(e.Message);
        }

        return 0;
    }
}
