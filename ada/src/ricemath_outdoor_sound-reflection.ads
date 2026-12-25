with Ricemath_Outdoor_Sound.Uncertain;

generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Reflection with SPARK_Mode => Off is
   --  Measured overloads use inputs with a std_dev (package U).
   package U is new Ricemath_Outdoor_Sound.Uncertain (Real, API);
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  Z = 1 + 9.08 x**(-0.75) - i 11.9 x**(-0.73), x = 1000 f/sigma.
   --  f: Hz; sigma: Pa s/m**2; Z: no unit, exp (+i wt). Model range unchecked.
   --  Invalid_Input: bad f, then sigma (finite > 0); No_Value: bad output.
   function Delany_Bazley_Impedance
     (Frequency, Flow_Resistivity : Real) return API.Complex_Result;
   --  (Z cos_angle - 1) / (Z cos_angle + 1), no unit; Smith division.
   --  Invalid_Input: first non-finite or negative real Z, non-finite imaginary
   --  Z, then cos_angle outside [0, 1] or non-finite (angle from normal).
   --  No_Value: either output part not finite.
   function Plane_Wave_Reflection_Coefficient
     (Impedance : API.Complex; Cos_Angle : Real) return API.Complex_Result;
   --  Measured overloads. The value has the bits of the plain call. The
   --  real and the imaginary part each have a value, std_dev, gradient and
   --  note (Re and Im of the result). The impedance is two inputs: its real
   --  and imaginary part.
   function Delany_Bazley_Impedance
     (Frequency, Flow_Resistivity : U.Measured;
      Correlation                 : U.Matrix := U.Identity (2))
      return U.Complex_Measured_Result;
   function Plane_Wave_Reflection_Coefficient
     (Impedance_Re, Impedance_Im, Cos_Angle : U.Measured;
      Correlation                           : U.Matrix := U.Identity (3))
      return U.Complex_Measured_Result;
end Ricemath_Outdoor_Sound.Reflection;
