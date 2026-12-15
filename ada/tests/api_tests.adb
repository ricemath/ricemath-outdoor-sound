with Ada.Command_Line;
with Ada.Unchecked_Conversion;
with Interfaces;
with AUnit.Assertions;
with Ricemath_Outdoor_Sound;
with Ricemath_Outdoor_Sound.Single;
with Ricemath_Outdoor_Sound.Double;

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
