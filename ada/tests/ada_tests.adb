with Ada.Command_Line;
with AUnit.Assertions;
with AUnit.Reporter.Text;
with AUnit.Run;
with AUnit.Test_Caller;
with AUnit.Test_Fixtures;
with AUnit.Test_Suites;
with Ricemath_Outdoor_Sound;
with Ricemath_Outdoor_Sound.Single;
with Ricemath_Outdoor_Sound.Double;

procedure Ada_Tests is
   use AUnit.Assertions;
   use Ricemath_Outdoor_Sound;
   type Fixture is new AUnit.Test_Fixtures.Test_Fixture with null record;
   procedure Check_API (Test : in out Fixture);
   procedure Check_API (Test : in out Fixture) is
      pragma Unreferenced (Test);
      Bad : constant Status :=
        (Invalid_Input, 8, 1, "x", "distance");
      Missing : constant Status := (No_Value, 0, 1, "r");
      Empty : constant Status := (Invalid_Input, 0, 0, "", "");
      Good : constant Double.Result := (Success, 0, 0, 1.5);
      Failed : constant Double.Result := (No_Value, 0, 1, Missing);
   begin
      Assert (Version = Ada.Command_Line.Argument (1), "Cargo version");
      Assert (Display (Bad) = "invalid input distance: x", "invalid input");
      Assert (Display (Missing) = "no value: r", "no value");
      Assert (Display (Empty) = "invalid input : ", "empty error fields");
      Assert (Display ((Success, 0, 0, "")) = "", "success text");
      Assert (Good.Kind = Success, "successful result");
      Assert (Failed.Fault = Missing, "failed result");
      Assert (Single.Reference_Pressure = 101_325.0, "Float pressure");
      Assert (Single.Reference_Temperature = 293.15, "Float temperature");
      Assert (Single.Triple_Point_Temperature = 273.16, "Float triple point");
      Assert (Double.Reference_Pressure = 101_325.0, "Long_Float pressure");
      Assert (Double.Reference_Temperature = 293.15, "Long_Float temperature");
      Assert (Double.Triple_Point_Temperature = 273.16,
              "Long_Float triple point");
   end Check_API;
   package Caller is new AUnit.Test_Caller (Fixture);
   function Suite return AUnit.Test_Suites.Access_Test_Suite;
   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      Tests : constant AUnit.Test_Suites.Access_Test_Suite :=
        new AUnit.Test_Suites.Test_Suite;
   begin
      Tests.Add_Test (Caller.Create
        ("Given Rust API, when Ada values are read, then they agree",
         Check_API'Access));
      return Tests;
   end Suite;
   function Run is new AUnit.Run.Test_Runner_With_Status (Suite);
   Reporter : AUnit.Reporter.Text.Text_Reporter;
   Outcome : AUnit.Status;
   use type AUnit.Status;
begin
   Outcome := Run (Reporter);
   if Outcome /= AUnit.Success then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Ada_Tests;
