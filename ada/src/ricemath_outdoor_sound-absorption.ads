generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Absorption with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  psat/pr = 10^(4.6151 - 6.8346 (273.16/T)^1.261), dimensionless.
   --  T is in kelvin. Errors: invalid temperature (finite and > 0 required),
   --  or No_Value for a nonfinite result.
   function Saturation_Pressure_Ratio (Temperature : Real) return API.Result;

   --  h = hr (psat/pr) (pr/pa), in percent; hr in percent, T in K, pa in Pa.
   --  Errors in order: relative_humidity outside [0,100], nonpositive
   --  temperature, nonpositive pressure; all must be finite. Result: No_Value
   --  if nonfinite. The caller checks the standard's range of validity.
   function Molar_Concentration_Water_Vapour
     (Relative_Humidity, Temperature, Pressure : Real) return API.Result;

   --  frO = (pa/pr) (24 + 40400 h (0.02+h)/(0.391+h)), in Hz.
   --  h is in percent; pa in Pa. Errors: negative molar_concentration, then
   --  nonpositive pressure; both must be finite. Nonfinite result: No_Value.
   function Relaxation_Frequency_Oxygen
     (Molar_Concentration, Pressure : Real) return API.Result;

   --  frN = (pa/pr) (9+280 h exp(-4.17 (tau^(-1/3)-1)))/sqrt(tau), Hz.
   --  tau = T/293.15; h in percent, T in K, pa in Pa. Errors in order:
   --  negative molar_concentration, nonpositive temperature, nonpositive
   --  pressure; all must be finite. Nonfinite result: No_Value.
   function Relaxation_Frequency_Nitrogen
     (Molar_Concentration, Temperature, Pressure : Real) return API.Result;

   --  alpha = 8.686 (f (f K) + tau^(-2.5) (Do + Dn)), in dB/m.
   --  K = 1.84e-11 (pr/pa) sqrt(tau); D = X f^2/(fr+f^2/fr).
   --  Xo = 0.01275 exp(-2239.1/T); Xn = 0.1068 exp(-3352/T).
   --  f in Hz, T in K, hr in percent, pa in Pa. Errors in argument order:
   --  nonpositive frequency, nonpositive temperature, relative_humidity
   --  outside [0,100], nonpositive pressure; all must be finite.
   --  Nonfinite result: No_Value. Debye branches avoid squaring large f.
   function Attenuation_Coefficient
     (Frequency, Temperature, Relative_Humidity, Pressure : Real)
      return API.Result;
end Ricemath_Outdoor_Sound.Absorption;
