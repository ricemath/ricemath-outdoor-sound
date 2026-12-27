Imports System.Globalization
Imports System.IO
Imports System.Reflection
Imports System.Text.RegularExpressions
Imports RiceMath.OutdoorSound

' Plain test program: exit code 0 when every check passes, 1 otherwise.
Module Program
    Private failures As Integer

    Private Sub Check(condition As Boolean, message As String)
        If Not condition Then
            failures += 1
            Console.Error.WriteLine("FAIL: " & message)
        End If
    End Sub

    Private Function Root() As String
        Dim dir As String = Environment.GetEnvironmentVariable("RICEMATH_REPO_ROOT")
        If Not String.IsNullOrEmpty(dir) Then
            Return dir
        End If
        dir = Directory.GetCurrentDirectory()
        While dir IsNot Nothing AndAlso Not File.Exists(Path.Combine(dir, "capi/include/ricemath_outdoorsound.h"))
            dir = Path.GetDirectoryName(dir)
        End While
        If dir Is Nothing Then
            Throw New InvalidOperationException("run from inside the repository")
        End If
        Return dir
    End Function

    Private Function Num(s As String) As Double
        Select Case s
            Case "inf", "+inf"
                Return Double.PositiveInfinity
            Case "-inf"
                Return Double.NegativeInfinity
            Case "nan", "+nan", "-nan"
                Return Double.NaN
            Case Else
                Return Double.Parse(s, CultureInfo.InvariantCulture)
        End Select
    End Function

    ' Read the replay rows of one function: the columns by name.
    Private Function Rows(path As String, name As String) As List(Of Dictionary(Of String, String))
        Dim result As New List(Of Dictionary(Of String, String))()
        Dim head As String() = Nothing
        For Each line As String In File.ReadLines(path)
            If line.StartsWith("#", StringComparison.Ordinal) Then
                Continue For
            End If
            Dim cells As String() = line.Split(ControlChars.Tab)
            If head Is Nothing Then
                head = cells
                Continue For
            End If
            Dim row As New Dictionary(Of String, String)()
            For i As Integer = 0 To head.Length - 1
                row(head(i)) = cells(i)
            Next
            If row("function") = name Then
                result.Add(row)
            End If
        Next
        Return result
    End Function

    Private Function Args(row As Dictionary(Of String, String)) As Double()
        If row("args") = "-" Then
            Return New Double() {}
        End If
        Return row("args").Split(";"c).Select(Function(s) Num(s)).ToArray()
    End Function

    ' Compare a call with the oracle value at the bound of the C# test: k * scale * eps.
    Private Sub Compare(file As String, row As Dictionary(Of String, String), y As Double, eps As Double)
        Dim o As Double = Num(row("o"))
        Dim bound As Double = Num(row("k")) * eps * Num(row("scale"))
        Check(Math.Abs(y - o) <= bound, file & " " & row("function") & " " & row("args") & ": got " &
              y.ToString("R", CultureInfo.InvariantCulture) & ", oracle " & o.ToString("R", CultureInfo.InvariantCulture))
    End Sub

    Private Function Replayed(path As String, name As String, call64 As Func(Of Double(), String, Double),
                              eps As Double) As Integer
        Dim count As Integer = 0
        For Each row In Rows(path, name)
            If row("error") <> "-" Then
                Continue For
            End If
            Compare(Path.GetFileName(path), row, call64(Args(row), row("variant")), eps)
            count += 1
        Next
        Check(count > 0, path & " " & name & ": no rows replayed")
        Return count
    End Function

    Private Sub Replay(r As String)
        Dim v64 As String = Path.Combine(r, "tests/fixtures/values.tsv")
        Dim v32 As String = Path.Combine(r, "tests/fixtures/values_f32.tsv")
        Dim e64 As Double = Math.Pow(2, -52)
        Dim e32 As Double = Math.Pow(2, -23)
        Dim n As Integer = 0
        ' Form: numbers only.
        n += Replayed(v64, "point_source_level", Function(a, v) OutdoorSound.PointSourceLevel(a(0), a(1), a(2)), e64)
        ' Form: Single.
        n += Replayed(v32, "point_source_level",
                      Function(a, v) CDbl(OutdoorSound.PointSourceLevel(CSng(a(0)), CSng(a(1)), CSng(a(2)))), e32)
        ' Form: array.
        n += Replayed(v64, "a_weighted_level",
                      Function(a, v) OutdoorSound.AWeightedLevel(a.Take(a.Length \ 2).ToArray(), a.Skip(a.Length \ 2).ToArray()), e64)
        ' Form: structure (record with Re and Im).
        n += Replayed(v64, "delany_bazley_impedance",
                      Function(a, v)
                          Dim z As Complex = OutdoorSound.DelanyBazleyImpedance(a(0), a(1))
                          Return If(v = "re", z.Re, z.Im)
                      End Function, e64)
        Console.WriteLine("replay: " & n & " rows")
    End Sub

    Private Function Close(a As Double, b As Double, rel As Double) As Boolean
        Return Math.Abs(a - b) <= rel * Math.Max(Math.Abs(a), Math.Abs(b)) + 1.0E-300
    End Function

    ' Form: measured number with a standard deviation.
    Private Sub Uncertain(r As String)
        Dim rows As Integer = 0
        For Each line As String In File.ReadLines(Path.Combine(r, "tests/data/uncertain_reference.tsv"))
            If line.StartsWith("#", StringComparison.Ordinal) Then
                Continue For
            End If
            Dim c As String() = line.Split(ControlChars.Tab)
            If c(0) <> "fresnel_number" Then
                Continue For
            End If
            Dim v As Double() = c(1).Split(","c).Select(Function(s) Num(s)).ToArray()
            Dim s2 As Double() = c(2).Split(","c).Select(Function(s) Num(s)).ToArray()
            Dim g As Double() = c(3).Split(","c).Select(Function(s) Num(s)).ToArray()
            Dim sd As Double = Num(c(4))
            Dim res As UncertainResult = OutdoorSound.FresnelNumber(New Measured(v(0), s2(0)), New Measured(v(1), s2(1)))
            Check(res.Gradient.Count = g.Length, "gradient length")
            For i As Integer = 0 To g.Length - 1
                Check(Close(res.Gradient(i), g(i), 1.0E-9), "gradient " & i)
            Next
            Check(Close(res.StdDev, sd, 0.001), "std_dev " & res.StdDev & " vs " & sd)
            Check(res.Value = OutdoorSound.FresnelNumber(v(0), v(1)), "value equals the plain result")
            rows += 1
        Next
        Check(rows > 0, "no uncertain rows")
        Console.WriteLine("uncertain: " & rows & " rows")
    End Sub

    ' Form: one rejected input; the exception has the kind and the field.
    Private Sub Rejected()
        Dim caught As OutdoorSoundException = Nothing
        Try
            OutdoorSound.MolarConcentrationWaterVapour(150.0, 293.15, 101325.0)
        Catch ex As OutdoorSoundException
            caught = ex
        End Try
        Check(caught IsNot Nothing, "no exception")
        If caught IsNot Nothing Then
            Check(caught.Kind = ErrorKind.InvalidInput AndAlso caught.Field = "relative_humidity", "kind and field: " & caught.Message)
        End If
    End Sub

    ' Each function name of the page exists in the assembly.
    Private Sub PageNames(r As String)
        Dim text As String = File.ReadAllText(Path.Combine(r, "vb/README.md"))
        Dim names As HashSet(Of String) = GetType(OutdoorSound).GetMethods(BindingFlags.Public Or BindingFlags.Static).
            Select(Function(m) m.Name).ToHashSet()
        Dim count As Integer = 0
        For Each m As Match In Regex.Matches(text, "^### (\w+)", RegexOptions.Multiline)
            count += 1
            Check(names.Contains(m.Groups(1).Value), "page names a missing function: " & m.Groups(1).Value)
        Next
        Check(count > 20, "page has too few function sections: " & count)
    End Sub

    Function Main() As Integer
        Dim r As String = Root()
        Replay(r)
        Uncertain(r)
        Rejected()
        PageNames(r)
        Console.WriteLine(If(failures = 0, "vb tests: passed", "vb tests: " & failures & " failures"))
        Return If(failures = 0, 0, 1)
    End Function
End Module
