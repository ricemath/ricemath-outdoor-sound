generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Absorption with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  All inputs must be finite. Nonfinite results return No_Value.
   --  psat/pr = 10^(4.6151 - 6.8346 (273.16/T)^1.261), dimensionless.
   --  T in K. Error: temperature <= 0.
   function Saturation_Pressure_Ratio (Temperature : Real) return API.Result;
   --  h = hr (psat/pr) (pr/pa), percent; hr in percent, T in K, pa in Pa.
   --  Errors in order: relative_humidity outside [0,100], temperature <= 0,
   --  pressure <= 0. The caller checks the standard's range of validity.
   function Molar_Concentration_Water_Vapour
     (Relative_Humidity, Temperature, Pressure : Real) return API.Result;
   --  frO = (pa/pr) (24 + 40400 h (0.02+h)/(0.391+h)), Hz; h in percent.
   --  pa in Pa. Errors in order: molar_concentration < 0, pressure <= 0.
   function Relaxation_Frequency_Oxygen
     (Molar_Concentration, Pressure : Real) return API.Result;
   --  frN = (pa/pr) (9+280 h exp(-4.17 (tau^(-1/3)-1)))/sqrt(tau), Hz.
   --  tau = T/293.15; h in percent, T in K, pa in Pa. Errors in order:
   --  molar_concentration < 0, temperature <= 0, pressure <= 0.
   function Relaxation_Frequency_Nitrogen
     (Molar_Concentration, Temperature, Pressure : Real) return API.Result;
   --  alpha = 8.686 (f (f K) + tau^(-2.5) (Do + Dn)), dB/m.
   --  K = 1.84e-11 (pr/pa) sqrt(tau); D = X f^2/(fr+f^2/fr).
   --  Xo = 0.01275 exp(-2239.1/T); Xn = 0.1068 exp(-3352/T).
   --  f in Hz, T in K, hr in percent, pa in Pa. Errors in argument order:
   --  frequency <= 0, temperature <= 0, relative_humidity outside [0,100],
   --  pressure <= 0. Debye branches avoid squaring large f.
   function Attenuation_Coefficient
     (Frequency, Temperature, Relative_Humidity, Pressure : Real)
      return API.Result;
end Ricemath_Outdoor_Sound.Absorption;
