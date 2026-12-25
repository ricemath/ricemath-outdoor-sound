with Ricemath_Outdoor_Sound.Uncertain;

generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Spreading with SPARK_Mode => Off is
   --  Measured overloads use inputs with a std_dev (package U).
   package U is new Ricemath_Outdoor_Sound.Uncertain (Real, API);
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  Levels: dB re 1 pW (line: /m) and 20 micropascal; 400 rayl air.
   --  Lengths: m; Invalid_Input: first bad input; No_Value: nonfinite output.
   --  Lw + 10 log10 (Q / (4 pi)) - 20 log10 r; Q and r > 0.
   function Point_Source_Level
     (Sound_Power_Level, Directivity_Factor, Distance : Real)
      return API.Result;
   --  20 log10 (r / r0); both distances > 0.
   function Divergence_Between
     (Reference_Distance, Distance : Real) return API.Result;
   --  Lw' - 10 log10 (4 d); perpendicular distance d > 0.
   function Line_Source_Level
     (Sound_Power_Level, Distance : Real) return API.Result;
   --  Lw' + 10 log10 (angle / (4 pi)) - 10 log10 d; d > 0, end > start.
   --  angle = atan2 (end - start, d + start (end / d)).
   function Finite_Line_Source_Level
     (Sound_Power_Level, Distance, Start, Endpoint : Real) return API.Result;
   --  Measured overloads. The value has the bits of the plain call.
   --  Gradient order: the arguments. Native derivatives; no jump, no seam.
   function Point_Source_Level
     (Sound_Power_Level, Directivity_Factor, Distance : U.Measured;
      Correlation                                     : U.Matrix :=
        U.Identity (3)) return U.Measured_Result;
   function Divergence_Between
     (Reference_Distance, Distance : U.Measured;
      Correlation                  : U.Matrix := U.Identity (2))
      return U.Measured_Result;
   function Line_Source_Level
     (Sound_Power_Level, Distance : U.Measured;
      Correlation                 : U.Matrix := U.Identity (2))
      return U.Measured_Result;
   function Finite_Line_Source_Level
     (Sound_Power_Level, Distance, Start, Endpoint : U.Measured;
      Correlation                                  : U.Matrix :=
        U.Identity (4)) return U.Measured_Result;
end Ricemath_Outdoor_Sound.Spreading;
