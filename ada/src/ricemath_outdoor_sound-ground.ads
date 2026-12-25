with Ricemath_Outdoor_Sound.Uncertain;

generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Ground with SPARK_Mode => Off is
   --  Measured overloads use inputs with a std_dev (package U).
   package U is new Ricemath_Outdoor_Sound.Uncertain (Real, API);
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
   --  Same geometry checks, then finite k > 0 (rad/length), finite Q.
   --  Invalid_Input: first bad argument; No_Value: null or non-finite result.
   function Two_Ray_Excess_Attenuation
     (Source_Height, Receiver_Height, Distance, Wavenumber : Real;
      Reflection                                           : API.Complex)
      return API.Result;
   --  Measured overloads. The value has the bits of the plain call.
   --  Gradient order: the arguments.
   function Path_Length_Difference
     (Source_Height, Receiver_Height, Distance : U.Measured;
      Correlation                              : U.Matrix := U.Identity (3))
      return U.Measured_Result;
   function Specular_Cos_Angle
     (Source_Height, Receiver_Height, Distance : U.Measured;
      Correlation                              : U.Matrix := U.Identity (3))
      return U.Measured_Result;
   --  The reflection coefficient is two inputs: its real and imaginary part.
   function Two_Ray_Excess_Attenuation
     (Source_Height, Receiver_Height, Distance, Wavenumber : U.Measured;
      Reflection_Re, Reflection_Im                         : U.Measured;
      Correlation                                          : U.Matrix :=
        U.Identity (6)) return U.Measured_Result;
end Ricemath_Outdoor_Sound.Ground;
