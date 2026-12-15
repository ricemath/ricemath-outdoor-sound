generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Reflection with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  Z = 1 + 9.08 x**(-0.75) - i 11.9 x**(-0.73), x = 1000 f/sigma.
   --  Frequency is Hz, flow resistivity is Pa s/m**2, Z is dimensionless.
   --  Time convention: exp (+i omega t). The model range is not enforced.
   --  Invalid_Input names frequency, then flow_resistivity if not finite
   --  and positive. No_Value means either result part is not finite.
   function Delany_Bazley_Impedance
     (Frequency, Flow_Resistivity : Real) return API.Complex_Result;
   --  R = (Z cos_angle - 1) / (Z cos_angle + 1), dimensionless.
   --  Smith division avoids squared magnitudes. Angle is from the normal.
   --  Checks: impedance real finite and >= 0, imaginary finite, then
   --  cos_angle finite and in [0, 1]. Invalid_Input names the first failure.
   --  No_Value means either result part is not finite.
   function Plane_Wave_Reflection_Coefficient
     (Impedance : API.Complex; Cos_Angle : Real) return API.Complex_Result;
end Ricemath_Outdoor_Sound.Reflection;
