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
with Support_Tests;

procedure Ada_Tests is
   package API_Tests is
      type Fixture is new AUnit.Test_Fixtures.Test_Fixture with null record;
      procedure Check_API (Test : in out Fixture);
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
   package Support_Caller is new AUnit.Test_Caller (Support_Tests.Fixture);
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
        (Support_Caller.Create
           ("Given fixtures, when read, then counts and fields agree",
            Support_Tests.Check_Reader'Access));
      Tests.Add_Test
        (Support_Caller.Create
           ("Given Go helper values, when Ada computes, then bounds hold",
            Support_Tests.Check_Math'Access));
      Tests.Add_Test
        (Support_Caller.Create
           ("Given replay rows, when results differ, then checks reject them",
            Support_Tests.Check_Replay'Access));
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
