with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Absorption is
   package H is new Float_Helpers (Real);
   function C (X : Long_Float) return Real renames H.From_F64;
   Good : constant Status := (Success, 0, 0, "");
   function Invalid (Name, Reason : String) return Status
   is (Invalid_Input, Name'Length, Reason'Length, Reason, Name);
   type Check_Kind is (Positive, Non_Negative, Percent);
   function Check (Name : String; X : Real; Rule : Check_Kind) return Status;
   function Failure (Fault : Status) return API.Result;
   function Value (Y : Real) return API.Result;
   function Saturation (Temperature : Real) return Real;
   function Oxygen (M, Pressure : Real) return Real;
   function Nitrogen (M, Temperature, Pressure : Real) return Real;
   function Debye (X, Fr, F : Real) return Real;
   function Check (Name : String; X : Real; Rule : Check_Kind) return Status is
   begin
      if not H.Is_Finite (X) then
         return Invalid (Name, "must be finite");
      elsif Rule = Percent then
         return
           (if X >= 0.0 and then X <= 100.0
            then Good
            else Invalid (Name, "must be in the stated closed range"));
      elsif Rule = Positive then
         return
           (if X > 0.0
            then Good
            else Invalid (Name, "must be greater than 0"));
      else
         return
           (if X >= 0.0 then Good else Invalid (Name, "must be at least 0"));
      end if;
   end Check;
   function First (Left, Right : Status) return Status
   is (if Left.Kind /= Success then Left else Right);
   function Failure (Fault : Status) return API.Result is
   begin
      case Fault.Kind is
         when Invalid_Input =>
            return
              (Invalid_Input, Fault.Name_Length, Fault.Reason_Length, Fault);

         when No_Value      =>
            return (No_Value, Fault.Name_Length, Fault.Reason_Length, Fault);

         when Success       =>
            return (Success, 0, 0, 0.0);
      end case;
   end Failure;
   function Value (Y : Real) return API.Result is
      Reason : constant String :=
        "the result is not a finite value of the type";
   begin
      if H.Is_Finite (Y) then
         return (Success, 0, 0, Y);
      else
         return Failure ((No_Value, 0, Reason'Length, Reason));
      end if;
   end Value;
   function Saturation (Temperature : Real) return Real is
      Exponent : constant Real :=
        C (4.6151)
        - C (6.8346)
          * H.Powf (API.Triple_Point_Temperature / Temperature, C (1.261));
   begin
      return H.Exp10 (Exponent);
   end Saturation;
   function Molar (Humidity, Temperature, Pressure : Real) return Real
   is ((Humidity * Saturation (Temperature))
       * (API.Reference_Pressure / Pressure));
   function Oxygen (M, Pressure : Real) return Real is
      Q : constant Real :=
        C (40_400.0) * M * ((C (0.02) + M) / (C (0.391) + M));
   begin
      return (Pressure / API.Reference_Pressure) * (24.0 + Q);
   end Oxygen;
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
   function Saturation_Pressure_Ratio (Temperature : Real) return API.Result is
      Fault : constant Status := Check ("temperature", Temperature, Positive);
   begin
      if Fault.Kind /= Success then
         return Failure (Fault);
      end if;
      return Value (Saturation (Temperature));
   end Saturation_Pressure_Ratio;
   function Molar_Concentration_Water_Vapour
     (Relative_Humidity, Temperature, Pressure : Real) return API.Result
   is
      Fault : constant Status :=
        First
          (Check ("relative_humidity", Relative_Humidity, Percent),
           First
             (Check ("temperature", Temperature, Positive),
              Check ("pressure", Pressure, Positive)));
   begin
      if Fault.Kind /= Success then
         return Failure (Fault);
      end if;
      return Value (Molar (Relative_Humidity, Temperature, Pressure));
   end Molar_Concentration_Water_Vapour;
   function Relaxation_Frequency_Oxygen
     (Molar_Concentration, Pressure : Real) return API.Result
   is
      Fault : constant Status :=
        First
          (Check ("molar_concentration", Molar_Concentration, Non_Negative),
           Check ("pressure", Pressure, Positive));
   begin
      if Fault.Kind /= Success then
         return Failure (Fault);
      end if;
      return Value (Oxygen (Molar_Concentration, Pressure));
   end Relaxation_Frequency_Oxygen;
   function Relaxation_Frequency_Nitrogen
     (Molar_Concentration, Temperature, Pressure : Real) return API.Result
   is
      Fault : constant Status :=
        First
          (Check ("molar_concentration", Molar_Concentration, Non_Negative),
           First
             (Check ("temperature", Temperature, Positive),
              Check ("pressure", Pressure, Positive)));
   begin
      if Fault.Kind /= Success then
         return Failure (Fault);
      end if;
      return Value (Nitrogen (Molar_Concentration, Temperature, Pressure));
   end Relaxation_Frequency_Nitrogen;
   function Attenuation_Coefficient
     (Frequency, Temperature, Relative_Humidity, Pressure : Real)
      return API.Result
   is
      Fault : constant Status :=
        First
          (Check ("frequency", Frequency, Positive),
           First
             (Check ("temperature", Temperature, Positive),
              First
                (Check ("relative_humidity", Relative_Humidity, Percent),
                 Check ("pressure", Pressure, Positive))));
   begin
      if Fault.Kind /= Success then
         return Failure (Fault);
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
end Ricemath_Outdoor_Sound.Absorption;
