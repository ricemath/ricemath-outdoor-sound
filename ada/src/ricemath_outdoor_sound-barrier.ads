with Ricemath_Outdoor_Sound.Uncertain;

generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Barrier with SPARK_Mode => Off is
   --  Measured overloads use inputs with a std_dev (package U).
   package U is new Ricemath_Outdoor_Sound.Uncertain (Real, API);
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  z = +-(|SE|+|ER|-|SR|) over a thin edge, points (x, y), y up, in one
   --  length unit; + above the source-receiver line. Errors in order:
   --  non-finite source, edge, receiver; receiver x <= source x.
   function Path_Difference
     (Source, Edge, Receiver : API.Point) return API.Result;
   --  N = 2 z / lambda, no unit. z finite, lambda > 0, same length unit.
   --  Errors in order: path_difference, wavelength.
   function Fresnel_Number
     (Path_Difference, Wavelength : Real) return API.Result;
   --  Dz = 10 log10 (3 + (c2/lambda) c3 z kmet), dB. kmet in (0, 1].
   --  Errors in order: z, lambda, c2, c3, kmet; no value if 3 + g <= 0.
   function Attenuation
     (Path_Difference, Wavelength, C2, C3, Meteorological_Factor : Real)
      return API.Result;
   --  Dz = 5 + 20 log10 (s / tanh s), dB; s = sqrt (2 pi N); 5 at N = 0.
   --  N finite and at least 0. Error: fresnel_number.
   function Kurze_Anderson_Attenuation
     (Fresnel_Number : Real) return API.Result;
   --  Measured overload. The value has the bits of the plain call.
   --  Gradient order: the arguments. Wavelength must be greater than 0.
   function Fresnel_Number
     (Path_Difference, Wavelength : U.Measured;
      Correlation                 : U.Matrix := U.Identity (2))
      return U.Measured_Result;
   function Attenuation
     (Path_Difference, Wavelength, C2, C3, Meteorological_Factor : U.Measured;
      Correlation                                                : U.Matrix :=
        U.Identity (5)) return U.Measured_Result;
   function Kurze_Anderson_Attenuation
     (Fresnel_Number : U.Measured) return U.Measured_Result;
   --  The six coordinates are the x and y of source, edge and receiver.
   --  Seam at the cross product 0 (edge on the line source to receiver).
   function Path_Difference
     (Source_X, Source_Y, Edge_X, Edge_Y, Receiver_X, Receiver_Y : U.Measured;
      Correlation                                                : U.Matrix :=
        U.Identity (6)) return U.Measured_Result;
end Ricemath_Outdoor_Sound.Barrier;
