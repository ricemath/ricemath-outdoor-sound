generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Reflection with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  Z = 1 + 9.08 x**(-0.75) - i 11.9 x**(-0.73), x = 1000 f/sigma.
   --  f: Hz; sigma: Pa s/m**2; Z: no unit, exp (+i wt). Model range unchecked.
   --  Invalid_Input: first non-positive or non-finite f, then sigma.
   --  No_Value: either output part not finite.
   function Delany_Bazley_Impedance
     (Frequency, Flow_Resistivity : Real) return API.Complex_Result;
   --  (Z cos_angle - 1) / (Z cos_angle + 1), no unit; Smith division.
   --  Invalid_Input: first non-finite or negative real Z, non-finite imaginary
   --  Z, then cos_angle outside [0, 1] or non-finite (angle from normal).
   --  No_Value: either output part not finite.
   function Plane_Wave_Reflection_Coefficient
     (Impedance : API.Complex; Cos_Angle : Real) return API.Complex_Result;
end Ricemath_Outdoor_Sound.Reflection;
