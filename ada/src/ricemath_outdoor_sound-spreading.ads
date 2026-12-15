generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Spreading with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  Lw + 10 log10 (Q / (4 pi)) - 20 log10 r, dB; r in metres.
   --  Power re 1 pW, pressure re 20 micropascal, air impedance 400 rayl.
   --  Invalid_Input: first bad Lw (finite), Q and r (finite, > 0).
   --  No_Value: non-finite output. Q has no unit.
   function Point_Source_Level
     (Sound_Power_Level, Directivity_Factor, Distance : Real)
      return API.Result;
   --  20 log10 (r / r0), dB; both lengths in metres, finite and > 0.
   --  Invalid_Input: first bad distance. No_Value: non-finite output.
   function Divergence_Between
     (Reference_Distance, Distance : Real) return API.Result;
   --  Lw' - 10 log10 (4 d), dB; d in metres; power re 1 pW per metre.
   --  Pressure re 20 micropascal; air impedance 400 rayl.
   --  Invalid_Input: first bad Lw' (finite), d (finite, > 0).
   --  No_Value: non-finite output.
   function Line_Source_Level
     (Sound_Power_Level, Distance : Real) return API.Result;
   --  Lw' + 10 log10 (dtheta / (4 pi)) - 10 log10 d, dB; lengths in metres.
   --  dtheta = atan2 (end-start, d + start (end/d)); same level references.
   --  Invalid_Input: first bad Lw', d, start, end; all finite, d > 0,
   --  end > start. No_Value: non-finite output.
   function Finite_Line_Source_Level
     (Sound_Power_Level, Distance, Start, Endpoint : Real) return API.Result;
end Ricemath_Outdoor_Sound.Spreading;
