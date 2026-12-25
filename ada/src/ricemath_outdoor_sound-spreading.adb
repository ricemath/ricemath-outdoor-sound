with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Spreading is
   package H is new Float_Helpers (Real);
   use API;
   Four_Pi       : constant Real := H.Pi * 4.0;
   Log10_Four_64 : constant Long_Float := 2.0 * 0.3010299956639812;
   Log10_Four    : constant Real := Real (Log10_Four_64);
   function Level (Power, Angle, Distance, Factor : Real) return Result
   is (Value
         ((Power + 10.0 * H.Log10 (Angle / Four_Pi))
          - Factor * H.Log10 (Distance)));
   function Source_Check (Power, Distance : Real) return Result
   is (First
         (Check ("sound_power_level", Power),
          Check ("distance", Distance, API.Positive)));
   function Point_Source_Level
     (Sound_Power_Level, Directivity_Factor, Distance : Real) return Result
   is (declare
         Fault : constant Result :=
           First
             (Check ("sound_power_level", Sound_Power_Level),
              Check ("directivity_factor", Directivity_Factor, API.Positive),
              Check ("distance", Distance, API.Positive));
       begin
         (if Fault.Kind /= Success
          then Fault
          else Level (Sound_Power_Level, Directivity_Factor, Distance, 20.0)));
   function Divergence_Between
     (Reference_Distance, Distance : Real) return Result
   is
      Fault            : constant Result :=
        First
          (Check ("reference_distance", Reference_Distance, API.Positive),
           Check ("distance", Distance, API.Positive));
      Ratio, Logarithm : Real;
      Min_Positive     : constant Real :=
        Real'Scaling (1.0, Real'Machine_Emin - 1);
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      Ratio := Distance / Reference_Distance;
      if H.Is_Finite (Ratio) and then Ratio >= Min_Positive then
         Logarithm := H.Log10 (Ratio);
      else
         Logarithm := H.Log10 (Distance) - H.Log10 (Reference_Distance);
      end if;
      return Value (20.0 * Logarithm);
   end Divergence_Between;
   function Line_Source_Level
     (Sound_Power_Level, Distance : Real) return Result
   is (declare
         Fault : constant Result := Source_Check (Sound_Power_Level, Distance);
       begin
         (if Fault.Kind /= Success
          then Fault
          else
            Value
              (Sound_Power_Level - 10.0 * (H.Log10 (Distance) + Log10_Four))));
   function Finite_Line_Source_Level
     (Sound_Power_Level, Distance, Start, Endpoint : Real) return Result
   is
      Fault : constant Result :=
        First
          (Source_Check (Sound_Power_Level, Distance),
           Check ("start", Start),
           Check ("end", Endpoint));
      Angle : Real;
   begin
      if Fault.Kind /= Success then
         return Fault;
      elsif Endpoint <= Start then
         return Invalid ("end", "must be greater than start");
      end if;
      Angle :=
        H.Atan2 (Endpoint - Start, Distance + Start * (Endpoint / Distance));
      return Level (Sound_Power_Level, Angle, Distance, 10.0);
   end Finite_Line_Source_Level;
   Log10_E       : constant Real := Real (0.4342944819032518);
   function Point_Source_Level
     (Sound_Power_Level, Directivity_Factor, Distance : U.Measured;
      Correlation                                     : U.Matrix :=
        U.Identity (3)) return U.Measured_Result
   is (U.Propagate
         (Point_Source_Level
            (Sound_Power_Level.Value,
             Directivity_Factor.Value,
             Distance.Value),
          [Sound_Power_Level, Directivity_Factor, Distance],
          "sound_power_level,directivity_factor,distance",
          [1.0,
           10.0 * Log10_E / Directivity_Factor.Value,
           -20.0 * Log10_E / Distance.Value],
          [0.0, 1.0, 1.0],
          Correlation));
   function Divergence_Between
     (Reference_Distance, Distance : U.Measured;
      Correlation                  : U.Matrix := U.Identity (2))
      return U.Measured_Result
   is (U.Propagate
         (Divergence_Between (Reference_Distance.Value, Distance.Value),
          [Reference_Distance, Distance],
          "reference_distance,distance",
          [-20.0 * Log10_E / Reference_Distance.Value,
           20.0 * Log10_E / Distance.Value],
          [1.0, 1.0],
          Correlation));
   function Line_Source_Level
     (Sound_Power_Level, Distance : U.Measured;
      Correlation                 : U.Matrix := U.Identity (2))
      return U.Measured_Result
   is (U.Propagate
         (Line_Source_Level (Sound_Power_Level.Value, Distance.Value),
          [Sound_Power_Level, Distance],
          "sound_power_level,distance",
          [1.0, -10.0 * Log10_E / Distance.Value],
          [0.0, 1.0],
          Correlation));
   --  angle = atan2 (y, x), y = end - start, x = d + start end / d.
   function Finite_Line_Source_Level
     (Sound_Power_Level, Distance, Start, Endpoint : U.Measured;
      Correlation                                  : U.Matrix :=
        U.Identity (4)) return U.Measured_Result
   is
      D     : constant Real := Distance.Value;
      A     : constant Real := Start.Value;
      B     : constant Real := Endpoint.Value;
      Y     : constant Real := B - A;
      X     : constant Real := D + A * (B / D);
      N2    : constant Real := X * X + Y * Y;
      K     : constant Real := Real (10.0) * Log10_E;
      Angle : constant Real := H.Atan2 (Y, X);
      function Dangle (Dy, Dx : Real) return Real
      is ((X * Dy - Y * Dx) / N2);
   begin
      return
        U.Propagate
          (Finite_Line_Source_Level
             (Sound_Power_Level.Value, D, A, B),
           [Sound_Power_Level, Distance, Start, Endpoint],
           "sound_power_level,distance,start,end",
           [1.0,
            Dangle (0.0, 1.0 - A * B / (D * D)) * K / Angle - K / D,
            Dangle (-1.0, B / D) * K / Angle,
            Dangle (1.0, A / D) * K / Angle],
           [0.0, 1.0, 0.0, 0.0],
           Correlation);
   end Finite_Line_Source_Level;
end Ricemath_Outdoor_Sound.Spreading;
