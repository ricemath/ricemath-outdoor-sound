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
with Absorption_Checks;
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
