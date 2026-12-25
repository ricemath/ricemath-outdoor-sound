with Ricemath_Outdoor_Sound.Uncertain;

generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Budget with SPARK_Mode => Off is
   --  Measured overloads use inputs with a std_dev (package U).
   package U is new Ricemath_Outdoor_Sound.Uncertain (Real, API);
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  L = Lw + Dc - sum (A), dB. All inputs finite; the list may be empty.
   --  Errors in order: sound_power_level, directivity_correction,
   --  attenuations.
   function Receiver_Level
     (Sound_Power_Level, Directivity_Correction : Real;
      Attenuations                              : API.Real_Array)
      return API.Result;
   --  Cmet = 0 if d <= 10 (hs+hr), else c0 (1 - 10 (hs+hr)/d), dB; m.
   --  Errors in order: c0 < 0, source_height < 0, receiver_height < 0,
   --  distance <= 0.
   function Meteorological_Correction
     (C0, Source_Height, Receiver_Height, Distance : Real) return API.Result;
   --  LA = 10 log10 (sum 10^((L_j+A_j)/10)), dB, with the largest term
   --  removed first. Errors: band_levels (empty or not finite), then
   --  a_corrections (length or not finite).
   function A_Weighted_Level
     (Band_Levels, A_Corrections : API.Real_Array) return API.Result;
   --  Agr = max (0, 4.8 - (2 hm/d) (17 + 300/d)), dB; hm and d in m.
   --  Errors in order: mean_height < 0, distance <= 0.
   function Ground_Attenuation_Alternative
     (Mean_Height, Distance : Real) return API.Result;
   --  Measured overloads. The value has the bits of the plain call.
   --  Gradient order: the arguments. The seam rule applies at
   --  distance = 10 (hs + hr) and at the clamp at 0.
   function Meteorological_Correction
     (C0, Source_Height, Receiver_Height, Distance : U.Measured;
      Correlation                                  : U.Matrix :=
        U.Identity (4)) return U.Measured_Result;
   function Ground_Attenuation_Alternative
     (Mean_Height, Distance : U.Measured;
      Correlation           : U.Matrix := U.Identity (2))
      return U.Measured_Result;
end Ricemath_Outdoor_Sound.Budget;
