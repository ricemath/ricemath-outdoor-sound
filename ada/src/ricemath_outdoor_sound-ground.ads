generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Ground with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  Delta = 4 hs (hr / (r1 + r2)), reflected minus direct path length.
   --  All lengths use one unit. Errors in order: source_height and
   --  receiver_height finite and >= 0, distance finite and > 0.
   --  No_Value means a non-finite result.
   function Path_Length_Difference
     (Source_Height, Receiver_Height, Distance : Real) return API.Result;
   --  Cosine = (hs + hr) / hypot (d, hs + hr), dimensionless.
   --  Lengths use one unit. Errors and checks match Path_Length_Difference.
   function Specular_Cos_Angle
     (Source_Height, Receiver_Height, Distance : Real) return API.Result;
   --  A = -10 log10 |1 + Q (r1/r2) exp (-i k delta)|**2, in dB.
   --  Q is dimensionless with time convention exp (+i omega t).
   --  k is radians per length unit. Checks: heights >= 0, d > 0, k > 0,
   --  then finite reflection parts. All inputs must be finite.
   --  Invalid_Input names the first failing argument. An exact null or
   --  a non-finite result gives No_Value.
   function Two_Ray_Excess_Attenuation
     (Source_Height, Receiver_Height, Distance, Wavenumber : Real;
      Reflection                                           : API.Complex)
      return API.Result;
end Ricemath_Outdoor_Sound.Ground;
