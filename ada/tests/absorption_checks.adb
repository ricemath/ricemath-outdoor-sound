with AUnit.Assertions;
with Fixtures;
with Ricemath_Outdoor_Sound.Absorption;
with Ricemath_Outdoor_Sound.Float_Helpers;

--  Fixture IO and IEEE arithmetic are outside SPARK proof.

procedure Absorption_Checks with SPARK_Mode => Off is
   use AUnit.Assertions;
   use Ricemath_Outdoor_Sound;
   generic
      type Real is digits <>;
      with package API is new Numerics (Real);
   procedure Check (File : String);
   procedure Check (File : String) is
      package A is new Absorption (Real, API);
      package H is new Float_Helpers (Real);
      package R is new Fixtures.Replays (Real, API);
      T      : constant Fixtures.Table :=
        Fixtures.Read ("tests/fixtures/" & File);
      Counts : array (1 .. 5) of Natural := [others => 0];
      Errors : array (1 .. 5) of Natural := [others => 0];
      function Evaluate
        (Index : Positive; Args : Fixtures.Fields.Vector) return API.Result;
      function Evaluate
        (Index : Positive; Args : Fixtures.Fields.Vector) return API.Result
      is
         function V (I : Positive) return Real
         is (Real (Fixtures.Number (Args.Element (I))));
      begin
         case Index is
            when 1      =>
               return A.Saturation_Pressure_Ratio (V (1));

            when 2      =>
               return A.Molar_Concentration_Water_Vapour (V (1), V (2), V (3));

            when 3      =>
               return A.Relaxation_Frequency_Oxygen (V (1), V (2));

            when 4      =>
               return A.Relaxation_Frequency_Nitrogen (V (1), V (2), V (3));

            when others =>
               return A.Attenuation_Coefficient (V (1), V (2), V (3), V (4));
         end case;
      end Evaluate;
      procedure Near (Y, O : Real);
      procedure Near (Y, O : Real) is
      begin
         Assert (abs (Y - O) <= 4.0 * H.Epsilon * abs O, "property bound");
      end Near;
      procedure Properties;
      procedure Properties is
         Last        : Real := 0.0;
         Frequencies : constant API.Real_Array :=
           [10.0, 63.0, 125.0, 500.0, 1000.0, 4000.0, 16_000.0, 1.0E5];
         Humidities  : constant API.Real_Array := [0.0, 0.5, 2.3];
         H1          : constant Real :=
           A.Molar_Concentration_Water_Vapour (20.0, 293.15, 101_325.0).Value;
      begin
         for F of Frequencies loop
            declare
               Y : constant Real :=
                 A.Attenuation_Coefficient (F, 283.15, 70.0, 101_325.0).Value;
            begin
               Assert (Y > Last, "attenuation rises");
               Last := Y;
            end;
         end loop;
         Assert
           (abs (A.Attenuation_Coefficient (1.0E7, 293.15, 50.0, 90_000.0)
                   .Value
                 / (Real (Long_Float'(8.686))
                    * 1.0E7
                    * 1.0E7
                    * Real (Long_Float'(1.84E-11))
                    * (101_325.0 / 90_000.0))
                 - 1.0)
            < 1.0E-3,
            "classical limit");
         for M of Humidities loop
            Near
              (A.Relaxation_Frequency_Oxygen (M, 100_000.0).Value,
               2.0 * A.Relaxation_Frequency_Oxygen (M, 50_000.0).Value);
            Near
              (A.Relaxation_Frequency_Nitrogen (M, 300.0, 100_000.0).Value,
               2.0
               * A.Relaxation_Frequency_Nitrogen (M, 300.0, 50_000.0).Value);
         end loop;
         Near (A.Relaxation_Frequency_Oxygen (0.0, 101_325.0).Value, 24.0);
         Near
           (A.Relaxation_Frequency_Nitrogen
              (0.0, 4.0 * API.Reference_Temperature, 101_325.0)
              .Value,
            4.5);
         Near
           (A.Molar_Concentration_Water_Vapour (80.0, 293.15, 101_325.0).Value,
            4.0 * H1);
         Near
           (A.Molar_Concentration_Water_Vapour (20.0, 293.15, 50_662.5).Value,
            2.0 * H1);
         Assert
           (abs (A.Saturation_Pressure_Ratio (273.16).Value - 0.00603)
            < 1.0E-5,
            "triple point");
      end Properties;
   begin
      for Row of T.Rows loop
         declare
            Name : constant String := Row.Element (T.Column ("function"));
            I    : constant Natural :=
              (if Name = "saturation_pressure_ratio"
               then 1
               elsif Name = "molar_concentration_water_vapour"
               then 2
               elsif Name = "relaxation_frequency_oxygen"
               then 3
               elsif Name = "relaxation_frequency_nitrogen"
               then 4
               elsif Name = "attenuation_coefficient"
               then 5
               else 0);
         begin
            if I /= 0 then
               Counts (I) := Counts (I) + 1;
               if Row.Element (T.Column ("error")) /= "-" then
                  Errors (I) := Errors (I) + 1;
               end if;
               Assert
                 (R.Matches
                    (T,
                     Row,
                     Evaluate
                       (I,
                        Fixtures.Split
                          (Row.Element (T.Column ("args")), ';'))),
                  File & ": " & Name & " " & Row.Element (T.Column ("args")));
            end if;
         end;
      end loop;
      Assert
        (Counts (1) = 16
         and Counts (2) = 47
         and Counts (3) = 31
         and Counts (4) = 41
         and Counts (5) = (if Real'Machine_Mantissa = 24 then 115 else 116),
         "row counts");
      Assert
        (Errors (1) = 4
         and Errors (2) = 11
         and Errors (3) = 7
         and Errors (4) = 11
         and Errors (5) = 15,
         "error counts");
      Properties;
   end Check;
   procedure Check_Single is new Check (Float, Single);
   procedure Check_Double is new Check (Long_Float, Double);
begin
   Check_Single ("values_f32.tsv");
   Check_Double ("values.tsv");
end Absorption_Checks;
