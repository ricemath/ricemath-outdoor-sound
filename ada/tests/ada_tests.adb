with AUnit.Reporter.Text;
with AUnit.Run;
with AUnit.Test_Caller;
with AUnit.Test_Suites;

with Ada.Command_Line;
with Ada.Unchecked_Conversion;
with Interfaces;
with AUnit.Assertions;
with Ricemath_Outdoor_Sound;

with AUnit.Test_Fixtures;
with Ada.Exceptions;
with Ada.Strings.Fixed;
with Ada.Text_IO;
with Fixtures;
with Ricemath_Outdoor_Sound.Absorption;
with Ricemath_Outdoor_Sound.Float_Helpers;

--  IEEE arithmetic and fixture IO are outside SPARK proof.

procedure Ada_Tests with SPARK_Mode => Off is
   package API_Tests is
      type Fixture is new AUnit.Test_Fixtures.Test_Fixture with null record;
      procedure Check_API (Test : in out Fixture);
      procedure Check_Reader (Test : in out Fixture);
      procedure Check_Absorption (Test : in out Fixture);
   end API_Tests;
   package body API_Tests is
      use AUnit.Assertions;
      use type Interfaces.Unsigned_32;
      use type Interfaces.Unsigned_64;
      function Bits is new
        Ada.Unchecked_Conversion (Float, Interfaces.Unsigned_32);
      function Bits is new
        Ada.Unchecked_Conversion (Long_Float, Interfaces.Unsigned_64);
      use Ricemath_Outdoor_Sound;
      generic
         type Real is digits <>;
         with package API is new Numerics (Real);
      procedure Check (Name : String; Count : Natural);
      procedure Check (Name : String; Count : Natural) is
         package H is new Float_Helpers (Real);
         package R is new Fixtures.Replays (Real, API);
         T   : constant Fixtures.Table :=
           Fixtures.Read ("tests/fixtures/" & Name);
         Row : constant Fixtures.Row := T.Rows.First_Element;
         O   : constant Real :=
           Real (Fixtures.Number (Row.Element (T.Column ("o"))));
         procedure Near (Y, O : Real);
         procedure Near (Y, O : Real) is
         begin
            Assert
              (R.Value_OK
                 (Long_Float (Y), Long_Float (O), Long_Float (abs O), 16.0),
               "Go helper bound");
         end Near;
      begin
         Assert (Natural (T.Rows.Length) = Count, "Go reader count");
         Assert (H.Is_Nan (H.Powf (-1.0, H.Nan)), "NaN power");
         Near (H.Powf (-2.0, 3.0), -8.0);
         Near (H.Exp_M1 (0.4), H.Exp (0.4) - 1.0);
         Near (H.Ln_1p (0.4), H.Ln (1.4));
         Near (H.Sqrt (4.0), 2.0);
         Near (H.Log10 (1000.0), 3.0);
         Near (H.Exp10 (2.0), 100.0);
         Near (H.Powf (2.0, 10.0), 1024.0);
         Near (H.Hypot (3.0E30, 4.0E30), 5.0E30);
         Near (H.Atan2 (1.0, 0.0), H.Pi / 2.0);
         Near (H.Absolute (-2.5), 2.5);
         Near (H.Exp (0.0) + H.Cos (0.0), 2.0);
         Near (H.Exp_M1 (0.0) + H.Ln (1.0) + H.Ln_1p (0.0), 0.0);
         Near (H.Sin (0.0) + H.Tanh (0.0), 0.0);
         Near (H.Exp_M1 (H.Epsilon / 8.0), H.Epsilon / 8.0);
         Near (H.Ln_1p (H.Epsilon / 8.0), H.Epsilon / 8.0);
         Near (H.Minimum (H.Nan, 1.0) + H.Maximum (1.0, 2.0), 3.0);
         Near (H.From_F64 (H.To_F64 (Real'(0.1))), 0.1);
         Assert
           (H.Is_Nan (Real (Fixtures.Number ("nan")))
            and then not H.Is_Finite (Real (Fixtures.Number ("inf"))),
            "IEEE fields");
         Assert (R.Matches (T, Row, (Success, 0, 0, O)), "oracle accepted");
         Assert
           (not R.Matches (T, Row, (Success, 0, 0, 0.0)), "oracle rejected");
         Assert
           (not R.Value_OK (1.1, 1.0, 0.0, 16.0)
            and then not R.Value_OK (Long_Float (H.Nan), 1.0, 1.0, 16.0),
            "zero scale and NaN rejected");
      end Check;
      procedure Check_Reader (Test : in out Fixture) is
         pragma Unreferenced (Test);
         procedure Single_Check is new Check (Float, Single);
         procedure Double_Check is new Check (Long_Float, Double);
         F : Ada.Text_IO.File_Type;
      begin
         Single_Check ("values_f32.tsv", 957);
         Double_Check ("values.tsv", 958);
         Assert
           (Fixtures.Split ("a" & ASCII.HT).Last_Element = "", "empty field");
         Ada.Text_IO.Create (F, Ada.Text_IO.Out_File, "target/ada/bad.tsv");
         Ada.Text_IO.Put_Line (F, "# comment" & ASCII.CR);
         Ada.Text_IO.Put_Line (F, "a" & ASCII.HT & "b");
         Ada.Text_IO.Put_Line (F, "bad");
         Ada.Text_IO.Close (F);
         declare
            T : constant Fixtures.Table :=
              Fixtures.Read ("target/ada/bad.tsv");
         begin
            Assert (T.Rows.Is_Empty and then False, "bad row accepted");
         end;
      exception
         when E : Fixtures.Format_Error =>
            Assert
              (Ada.Strings.Fixed.Index
                 (Ada.Exceptions.Exception_Message (E), "line 3")
               > 0,
               "line diagnostic");
      end Check_Reader;
      procedure Absorption_Checks;
      procedure Absorption_Checks is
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
              (Index : Positive; Args : Fixtures.Fields.Vector)
               return API.Result;
            function Evaluate
              (Index : Positive; Args : Fixtures.Fields.Vector)
               return API.Result
            is
               function V (I : Positive) return Real
               is (Real (Fixtures.Number (Args.Element (I))));
            begin
               case Index is
                  when 1      =>
                     return A.Saturation_Pressure_Ratio (V (1));

                  when 2      =>
                     return
                       A.Molar_Concentration_Water_Vapour
                         (V (1), V (2), V (3));

                  when 3      =>
                     return A.Relaxation_Frequency_Oxygen (V (1), V (2));

                  when 4      =>
                     return
                       A.Relaxation_Frequency_Nitrogen (V (1), V (2), V (3));

                  when others =>
                     return
                       A.Attenuation_Coefficient (V (1), V (2), V (3), V (4));
               end case;
            end Evaluate;
            procedure Near (Y, O : Real);
            procedure Near (Y, O : Real) is
            begin
               Assert
                 (abs (Y - O) <= 4.0 * H.Epsilon * abs O, "property bound");
            end Near;
            procedure Check_Errors;
            procedure Check_Errors is
               procedure Invalid (Got : API.Result; Name, Reason : String);
               procedure Invalid (Got : API.Result; Name, Reason : String) is
               begin
                  Assert
                    (Got.Kind = Invalid_Input
                     and then Got.Fault.Name = Name
                     and then Got.Fault.Reason = Reason,
                     "error: " & Name);
               end Invalid;
               Overflow : constant API.Result :=
                 A.Attenuation_Coefficient
                   (Real'Last, 293.15, 50.0, 101_325.0);
            begin
               Invalid
                 (A.Saturation_Pressure_Ratio (0.0),
                  "temperature",
                  "must be greater than 0");
               Invalid
                 (A.Molar_Concentration_Water_Vapour (100.5, 0.0, 0.0),
                  "relative_humidity",
                  "must be in the stated closed range");
               Invalid
                 (A.Molar_Concentration_Water_Vapour (50.0, 0.0, 0.0),
                  "temperature",
                  "must be greater than 0");
               Invalid
                 (A.Relaxation_Frequency_Oxygen (-1.0, 0.0),
                  "molar_concentration",
                  "must be at least 0");
               Invalid
                 (A.Relaxation_Frequency_Nitrogen (0.0, 0.0, 0.0),
                  "temperature",
                  "must be greater than 0");
               Invalid
                 (A.Attenuation_Coefficient (0.0, 0.0, -1.0, 0.0),
                  "frequency",
                  "must be greater than 0");
               Invalid
                 (A.Attenuation_Coefficient (1000.0, 0.0, -1.0, 0.0),
                  "temperature",
                  "must be greater than 0");
               Invalid
                 (A.Attenuation_Coefficient (1000.0, 293.15, -1.0, 0.0),
                  "relative_humidity",
                  "must be in the stated closed range");
               Invalid
                 (A.Attenuation_Coefficient (1000.0, 293.15, 50.0, H.Nan),
                  "pressure",
                  "must be finite");
               Assert
                 (Overflow.Kind = No_Value
                  and then Overflow.Fault.Reason
                           = "the result is not a finite value of the type",
                  "overflow value");
            end Check_Errors;
            procedure Branches;
            procedure Branches is
               --  Dry air at reference pressure switches at 9 Hz and 24 Hz.
               Switches  : constant API.Real_Array := [9.0, 24.0];
               Delta_F   : constant Real := 8.0 * H.Epsilon;
               Far       : constant Real :=
                 (if Real'Machine_Mantissa = 24
                  then Real (Long_Float'(1.0E20))
                  else Real (Long_Float'(1.0E157)));
               Classical : constant Real :=
                 Real (Long_Float'(8.686))
                 * (Far * (Far * Real (Long_Float'(1.84E-11))));
            begin
               for F of Switches loop
                  declare
                     Below : constant Real :=
                       A.Attenuation_Coefficient
                         (F * (1.0 - Delta_F), 293.15, 0.0, 101_325.0)
                         .Value;
                     At_F  : constant Real :=
                       A.Attenuation_Coefficient (F, 293.15, 0.0, 101_325.0)
                         .Value;
                     Above : constant Real :=
                       A.Attenuation_Coefficient
                         (F * (1.0 + Delta_F), 293.15, 0.0, 101_325.0)
                         .Value;
                  begin
                     Assert
                       (Below <= At_F
                        and then At_F <= Above
                        and then abs (Above - Below) <= 8.0 * Delta_F * At_F,
                        "Debye switch continuity through public API");
                  end;
               end loop;
               Near
                 (A.Attenuation_Coefficient (Far, 293.15, 0.0, 101_325.0)
                    .Value,
                  Classical);
            end Branches;
            procedure Properties;
            procedure Properties is
               Last        : Real := 0.0;
               Frequencies : constant API.Real_Array :=
                 [10.0, 63.0, 125.0, 500.0, 1000.0, 4000.0, 16_000.0, 1.0E5];
               Humidities  : constant API.Real_Array := [0.0, 0.5, 2.3];
               H1          : constant Real :=
                 A.Molar_Concentration_Water_Vapour (20.0, 293.15, 101_325.0)
                   .Value;
            begin
               for F of Frequencies loop
                  declare
                     Y : constant Real :=
                       A.Attenuation_Coefficient (F, 283.15, 70.0, 101_325.0)
                         .Value;
                  begin
                     Assert (Y > Last, "attenuation rises");
                     Last := Y;
                  end;
               end loop;
               Assert
                 (abs (A.Attenuation_Coefficient
                         (1.0E7, 293.15, 50.0, 90_000.0)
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
                    (A.Relaxation_Frequency_Nitrogen (M, 300.0, 100_000.0)
                       .Value,
                     2.0
                     * A.Relaxation_Frequency_Nitrogen (M, 300.0, 50_000.0)
                         .Value);
               end loop;
               Near
                 (A.Relaxation_Frequency_Oxygen (0.0, 101_325.0).Value, 24.0);
               Near
                 (A.Relaxation_Frequency_Nitrogen
                    (0.0, 4.0 * API.Reference_Temperature, 101_325.0)
                    .Value,
                  4.5);
               Near
                 (A.Molar_Concentration_Water_Vapour (80.0, 293.15, 101_325.0)
                    .Value,
                  4.0 * H1);
               Near
                 (A.Molar_Concentration_Water_Vapour (20.0, 293.15, 50_662.5)
                    .Value,
                  2.0 * H1);
               Assert
                 (abs (A.Saturation_Pressure_Ratio (273.16).Value - 0.00603)
                  < 1.0E-5,
                  "triple point");
            end Properties;
         begin
            for Row of T.Rows loop
               declare
                  Name : constant String :=
                    Row.Element (T.Column ("function"));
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
                        File
                        & ": "
                        & Name
                        & " "
                        & Row.Element (T.Column ("args")));
                  end if;
               end;
            end loop;
            Assert
              (Counts (1) = 16
               and Counts (2) = 47
               and Counts (3) = 31
               and Counts (4) = 41
               and Counts (5)
                   = (if Real'Machine_Mantissa = 24 then 115 else 116),
               "row counts");
            Assert
              (Errors (1) = 4
               and Errors (2) = 11
               and Errors (3) = 7
               and Errors (4) = 11
               and Errors (5) = 15,
               "error counts");
            Properties;
            Check_Errors;
            Branches;
         end Check;
         procedure Check_Single is new Check (Float, Single);
         procedure Check_Double is new Check (Long_Float, Double);
         package A32 is new Absorption (Float, Single);
         package A64 is new Absorption (Long_Float, Double);
      begin
         Check_Single ("values_f32.tsv");
         Check_Double ("values.tsv");
         Assert
           (abs (Long_Float
                   (A32.Attenuation_Coefficient
                      (2000.0, 288.15, 60.0, 101_325.0)
                      .Value)
                 / A64.Attenuation_Coefficient
                     (2000.0, 288.15, 60.0, 101_325.0)
                     .Value
                 - 1.0)
            < 1.0E-5,
            "f32 agrees with f64");
      end Absorption_Checks;
      procedure Check_Absorption (Test : in out Fixture) is
         pragma Unreferenced (Test);
      begin
         Absorption_Checks;
      end Check_Absorption;
      procedure Check_API (Test : in out Fixture) is
         pragma Unreferenced (Test);
         Bad     : constant Status := (Invalid_Input, 8, 1, "x", "distance");
         Missing : constant Status := (No_Value, 0, 1, "r");
         Empty   : constant Status := (Invalid_Input, 0, 0, "", "");
         Good    : constant Double.Result := (Success, 0, 0, 1.5);
         Failed  : constant Double.Result := (No_Value, 0, 1, Missing);
         procedure Check_Result (Item : Double.Result);
         procedure Check_Single (Actual : Float; Expected : Long_Float);
         procedure Check_Double (Actual, Expected : Long_Float);
         procedure Check_Result (Item : Double.Result) is
         begin
            Assert (Item.Kind = Success, "successful result");
         end Check_Result;
         procedure Check_Single (Actual : Float; Expected : Long_Float) is
         begin
            Assert (Bits (Actual) = Bits (Float (Expected)), "Float constant");
         end Check_Single;
         procedure Check_Double (Actual, Expected : Long_Float) is
         begin
            Assert (Bits (Actual) = Bits (Expected), "Long_Float constant");
         end Check_Double;
      begin
         Assert (Version = Ada.Command_Line.Argument (1), "Cargo version");
         Assert (Display (Bad) = "invalid input distance: x", "invalid input");
         Assert (Display (Missing) = "no value: r", "no value");
         Assert (Display (Empty) = "invalid input : ", "empty error fields");
         Assert (Display (Status'(Success, 0, 0, "")) = "", "success text");
         Assert
           (Display (Batch_Status'(Length_Mismatch, 0, 12))
            = "length mismatch: expected 0, found 12",
            "batch error");
         Check_Result (Good);
         Assert (Failed.Fault = Missing, "failed result");
         Check_Single (Single.Reference_Pressure, 101_325.0);
         Check_Single (Single.Reference_Temperature, 293.15);
         Check_Single (Single.Triple_Point_Temperature, 273.16);
         Check_Double (Double.Reference_Pressure, 101_325.0);
         Check_Double (Double.Reference_Temperature, 293.15);
         Check_Double (Double.Triple_Point_Temperature, 273.16);
      end Check_API;
   end API_Tests;
   package Caller is new AUnit.Test_Caller (API_Tests.Fixture);
   function Suite return AUnit.Test_Suites.Access_Test_Suite;
   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      Tests : constant AUnit.Test_Suites.Access_Test_Suite :=
        new AUnit.Test_Suites.Test_Suite;
   begin
      Tests.Add_Test
        (Caller.Create
           ("Given Rust API, when Ada values are read, then they agree",
            API_Tests.Check_API'Access));
      Tests.Add_Test
        (Caller.Create
           ("Given fixtures and helpers, when replayed, then bounds hold",
            API_Tests.Check_Reader'Access));
      Tests.Add_Test
        (Caller.Create
           ("Given absorption fixtures, when replayed, then both types pass",
            API_Tests.Check_Absorption'Access));
      return Tests;
   end Suite;
   function Run is new AUnit.Run.Test_Runner_With_Status (Suite);
   Reporter : AUnit.Reporter.Text.Text_Reporter;
   Outcome  : AUnit.Status;
   use type AUnit.Status;
begin
   Outcome := Run (Reporter);
   if Outcome /= AUnit.Success then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Ada_Tests;
