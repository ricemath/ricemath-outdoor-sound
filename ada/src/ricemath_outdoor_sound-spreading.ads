generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Spreading with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  Levels: dB re 1 pW (line: per metre) and 20 micropascal; 400 rayl air.
   --  Lengths: metres. Inputs must be finite, checked in argument order.
   --  Invalid_Input names the first fault. No_Value means non-finite output.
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
end Ricemath_Outdoor_Sound.Spreading;
