generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Ground with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  4 hs (hr / (r1 + r2)): reflected minus direct length, one length unit.
   --  Invalid_Input: first bad height (finite, >= 0), then distance (finite,
   --  > 0). No_Value: non-finite output. Lengths use one unit.
   function Path_Length_Difference
     (Source_Height, Receiver_Height, Distance : Real) return API.Result;
   --  (hs + hr) / hypot (d, hs + hr), no unit; same checks and errors.
   function Specular_Cos_Angle
     (Source_Height, Receiver_Height, Distance : Real) return API.Result;
   --  -10 log10 |1 + Q (r1/r2) exp (-i k delta)|**2, dB; Q uses exp (+i wt).
   --  Same geometry checks, then finite k > 0 (rad/length), finite Q (no unit).
   --  Invalid_Input: first bad argument; No_Value: null or non-finite result.
   function Two_Ray_Excess_Attenuation
     (Source_Height, Receiver_Height, Distance, Wavenumber : Real;
      Reflection                                           : API.Complex)
      return API.Result;
end Ricemath_Outdoor_Sound.Ground;
