Imports System.Globalization
Imports RiceMath.OutdoorSound

Module Program
    Sub Main()
        Dim level As Double = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0)
        Console.WriteLine("Receiver: " & level.ToString("F3", CultureInfo.InvariantCulture) & " dB")
        Try
            OutdoorSound.MolarConcentrationWaterVapour(150.0, 293.15, 101325.0)
        Catch ex As OutdoorSoundException
            Console.WriteLine(ex.Kind.ToString() & ": " & ex.Field)
        End Try
        Dim result As UncertainResult = OutdoorSound.FresnelNumber(New Measured(0.5, 0.01), Measured.Exact(0.25))
        Console.WriteLine("Uncertain: " & result.Value.ToString("F6", CultureInfo.InvariantCulture) & " +/- " &
                          result.StdDev.ToString("F6", CultureInfo.InvariantCulture))
    End Sub
End Module
