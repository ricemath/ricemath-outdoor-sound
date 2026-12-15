generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Ground with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  Delta = 4 hs (hr / (r1 + r2)), reflected minus direct length.
   --  One length unit. Check finite heights >= 0, then finite distance > 0.
   --  Invalid_Input names the first failure; No_Value: non-finite output.
   function Path_Length_Difference
     (Source_Height, Receiver_Height, Distance : Real) return API.Result;
   --  (hs + hr) / hypot (d, hs + hr), no unit; same checks and errors.
   function Specular_Cos_Angle
     (Source_Height, Receiver_Height, Distance : Real) return API.Result;
   --  A = -10 log10 |1 + Q (r1/r2) exp (-i k delta)|**2, dB.
   --  Q: exp (+i omega t), no unit; k: rad/length. Same geometry checks,
   --  then finite k > 0, then finite Q parts (argument name reflection).
   --  Invalid_Input: first bad argument; No_Value: null or non-finite result.
   function Two_Ray_Excess_Attenuation
     (Source_Height, Receiver_Height, Distance, Wavenumber : Real;
      Reflection                                           : API.Complex)
      return API.Result;
end Ricemath_Outdoor_Sound.Ground;
