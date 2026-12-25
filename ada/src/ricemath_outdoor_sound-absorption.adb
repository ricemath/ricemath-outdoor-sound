with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Absorption is
   package H is new Float_Helpers (Real);
   subtype Result is API.Result;
   Good    : constant Result := (Success, 0, 0, 0.0);
   function C (X : Long_Float) return Real renames H.From_F64;
   function Invalid (Name, Reason : String) return Result
   is (Invalid_Input,
       Name'Length,
       Reason'Length,
       (Invalid_Input, Name'Length, Reason'Length, Reason, Name));
   type Check_Kind is (Positive, Non_Negative, Percent);
   function Check (Name : String; X : Real; Rule : Check_Kind) return Result;
   function Nitrogen (M, Temperature, Pressure : Real) return Real;
   function Debye (X, Fr, F : Real) return Real;
   function Check (Name : String; X : Real; Rule : Check_Kind) return Result is
      Reason : constant String :=
        (if not H.Is_Finite (X)
         then "must be finite"
         elsif Rule = Percent and then (X < 0.0 or else X > 100.0)
         then "must be in the stated closed range"
         elsif Rule = Positive and then X <= 0.0
         then "must be greater than 0"
         elsif Rule = Non_Negative and then X < 0.0
         then "must be at least 0"
         else "");
   begin
      return (if Reason'Length = 0 then Good else Invalid (Name, Reason));
   end Check;
   function First (Left, Right : Result) return Result
   is (if Left.Kind /= Success then Left else Right);
   Reason  : constant String := "the result is not a finite value of the type";
   Missing : constant Status := (No_Value, 0, Reason'Length, Reason);
   function Value (Y : Real) return Result
   is (if H.Is_Finite (Y)
       then (Success, 0, 0, Y)
       else (No_Value, 0, Missing.Reason_Length, Missing));
   function Saturation (Temperature : Real) return Real
   is (H.Exp10
         (C (4.6151)
          - C (6.8346)
            * H.Powf (API.Triple_Point_Temperature / Temperature, C (1.261))));
   function Molar (Humidity, Temperature, Pressure : Real) return Real
   is ((Humidity * Saturation (Temperature))
       * (API.Reference_Pressure / Pressure));
   function Oxygen (M, Pressure : Real) return Real
   is ((Pressure / API.Reference_Pressure)
       * (24.0 + C (40_400.0) * M * ((C (0.02) + M) / (C (0.391) + M))));
   function Nitrogen (M, Temperature, Pressure : Real) return Real is
      Tau : constant Real := Temperature / API.Reference_Temperature;
      E   : constant Real :=
        H.Exp (C (-4.17) * (H.Powf (Tau, C (-1.0 / 3.0)) - 1.0));
   begin
      return
        (Pressure / API.Reference_Pressure)
        * (9.0 + 280.0 * M * E)
        / H.Sqrt (Tau);
   end Nitrogen;
   function Debye (X, Fr, F : Real) return Real is
      R : constant Real := F / Fr;
   begin
      if R >= 1.0 then
         declare
            U : constant Real := 1.0 / R;
         begin
            return (X * Fr) / (1.0 + U * U);
         end;
      else
         return (X * F * R) / (1.0 + R * R);
      end if;
   end Debye;
   function Saturation_Pressure_Ratio (Temperature : Real) return Result is
      Fault : constant Result := Check ("temperature", Temperature, Positive);
   begin
      return
        (if Fault.Kind /= Success
         then Fault
         else Value (Saturation (Temperature)));
   end Saturation_Pressure_Ratio;
   function Molar_Concentration_Water_Vapour
     (Relative_Humidity, Temperature, Pressure : Real) return Result
   is
      Fault : constant Result :=
        First
          (Check ("relative_humidity", Relative_Humidity, Percent),
           First
             (Check ("temperature", Temperature, Positive),
              Check ("pressure", Pressure, Positive)));
   begin
      return
        (if Fault.Kind /= Success
         then Fault
         else Value (Molar (Relative_Humidity, Temperature, Pressure)));
   end Molar_Concentration_Water_Vapour;
   function Relaxation_Frequency_Oxygen
     (Molar_Concentration, Pressure : Real) return Result
   is
      Fault : constant Result :=
        First
          (Check ("molar_concentration", Molar_Concentration, Non_Negative),
           Check ("pressure", Pressure, Positive));
   begin
      return
        (if Fault.Kind /= Success
         then Fault
         else Value (Oxygen (Molar_Concentration, Pressure)));
   end Relaxation_Frequency_Oxygen;
   function Relaxation_Frequency_Nitrogen
     (Molar_Concentration, Temperature, Pressure : Real) return Result
   is
      Fault : constant Result :=
        First
          (Check ("molar_concentration", Molar_Concentration, Non_Negative),
           First
             (Check ("temperature", Temperature, Positive),
              Check ("pressure", Pressure, Positive)));
   begin
      return
        (if Fault.Kind /= Success
         then Fault
         else Value (Nitrogen (Molar_Concentration, Temperature, Pressure)));
   end Relaxation_Frequency_Nitrogen;
   function Attenuation_Coefficient
     (Frequency, Temperature, Relative_Humidity, Pressure : Real) return Result
   is
      Fault : constant Result :=
        First
          (Check ("frequency", Frequency, Positive),
           First
             (Check ("temperature", Temperature, Positive),
              First
                (Check ("relative_humidity", Relative_Humidity, Percent),
                 Check ("pressure", Pressure, Positive))));
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      declare
         M         : constant Real :=
           Molar (Relative_Humidity, Temperature, Pressure);
         Fro       : constant Real := Oxygen (M, Pressure);
         Frn       : constant Real := Nitrogen (M, Temperature, Pressure);
         Tau       : constant Real := Temperature / API.Reference_Temperature;
         Classical : constant Real :=
           C (1.84E-11) * (API.Reference_Pressure / Pressure) * H.Sqrt (Tau);
         Xo        : constant Real :=
           C (0.01275) * H.Exp (C (-2239.1) / Temperature);
         Xn        : constant Real :=
           C (0.1068) * H.Exp (C (-3352.0) / Temperature);
         Relax     : constant Real :=
           H.Powf (Tau, C (-2.5))
           * (Debye (Xo, Fro, Frequency) + Debye (Xn, Frn, Frequency));
      begin
         return
           Value (C (8.686) * (Frequency * (Frequency * Classical) + Relax));
      end;
   end Attenuation_Coefficient;

   --  d psat / dT; the value is Saturation (T).
   function Saturation_Slope (T : Real) return Real
   is (H.Ln_10
       * Saturation (T)
       * C (6.8346)
       * C (1.261)
       * H.Powf (API.Triple_Point_Temperature / T, C (1.261))
       / T);

   function Saturation_Pressure_Ratio
     (Temperature : U.Measured) return U.Measured_Result
   is (U.Propagate
         (Saturation_Pressure_Ratio (Temperature.Value),
          [Temperature],
          "temperature",
          [Saturation_Slope (Temperature.Value)],
          [1.0],
          U.Identity (1)));

   function Molar_Concentration_Water_Vapour
     (Relative_Humidity, Temperature, Pressure : U.Measured;
      Correlation                               : U.Matrix := U.Identity (3))
      return U.Measured_Result
   is
      Ps : constant Real := Saturation (Temperature.Value);
      K  : constant Real := API.Reference_Pressure / Pressure.Value;
      Hm : constant Real := (Relative_Humidity.Value * Ps) * K;
   begin
      return
        U.Propagate
          (Molar_Concentration_Water_Vapour
             (Relative_Humidity.Value, Temperature.Value, Pressure.Value),
           [Relative_Humidity, Temperature, Pressure],
           "relative_humidity,temperature,pressure",
           [Ps * K,
            (Relative_Humidity.Value * Saturation_Slope (Temperature.Value))
            * K,
            -Hm / Pressure.Value],
           [3.0, 1.0, 1.0],
           Correlation);
   end Molar_Concentration_Water_Vapour;

   function Relaxation_Frequency_Oxygen
     (Molar_Concentration, Pressure : U.Measured;
      Correlation                   : U.Matrix := U.Identity (2))
      return U.Measured_Result
   is
      M : constant Real := Molar_Concentration.Value;
      A : constant Real := C (0.02) + M;
      B : constant Real := C (0.391) + M;
      Q : constant Real := C (40_400.0) * M * A / B;
      Dq : constant Real :=
        C (40_400.0) * ((C (0.02) + 2.0 * M) * B - M * A) / (B * B);
      K : constant Real := Pressure.Value / API.Reference_Pressure;
   begin
      return
        U.Propagate
          (Relaxation_Frequency_Oxygen (M, Pressure.Value),
           [Molar_Concentration, Pressure],
           "molar_concentration,pressure",
           [K * Dq, (24.0 + Q) / API.Reference_Pressure],
           [2.0, 1.0],
           Correlation);
   end Relaxation_Frequency_Oxygen;

   function Relaxation_Frequency_Nitrogen
     (Molar_Concentration, Temperature, Pressure : U.Measured;
      Correlation                                : U.Matrix := U.Identity (3))
      return U.Measured_Result
   is
      M   : constant Real := Molar_Concentration.Value;
      Tau : constant Real := Temperature.Value / API.Reference_Temperature;
      E   : constant Real :=
        H.Exp (C (-4.17) * (H.Powf (Tau, C (-1.0 / 3.0)) - 1.0));
      De  : constant Real :=
        E
        * (C (4.17) / 3.0)
        * H.Powf (Tau, C (-4.0 / 3.0))
        / API.Reference_Temperature;
      A   : constant Real := 9.0 + 280.0 * M * E;
      K   : constant Real := Pressure.Value / API.Reference_Pressure;
      Ts  : constant Real := H.Powf (Tau, C (-0.5));
      Dt  : constant Real :=
        280.0 * M * De * Ts
        - C (0.5) * A * H.Powf (Tau, C (-1.5)) / API.Reference_Temperature;
   begin
      return
        U.Propagate
          (Relaxation_Frequency_Nitrogen
             (M, Temperature.Value, Pressure.Value),
           [Molar_Concentration, Temperature, Pressure],
           "molar_concentration,temperature,pressure",
           [K * 280.0 * E * Ts, K * Dt, A * Ts / API.Reference_Pressure],
           [2.0, 1.0, 1.0],
           Correlation);
   end Relaxation_Frequency_Nitrogen;
end Ricemath_Outdoor_Sound.Absorption;
