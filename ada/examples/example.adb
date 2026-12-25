with Ada.Long_Float_Text_IO;
with Ada.Strings.Fixed;
with Ricemath_Outdoor_Sound.Absorption;
with Ricemath_Outdoor_Sound.Spreading;

package body Example is
   use Ricemath_Outdoor_Sound;
   package Air is new Absorption (Long_Float, Double);
   package Spread is new Spreading (Long_Float, Double);

   function Image (Item : Long_Float) return String;
   function Image (Item : Long_Float) return String is
      Text : String (1 .. 15);
   begin
      Ada.Long_Float_Text_IO.Put (Text, Item, Aft => 9, Exp => 2);
      return Ada.Strings.Fixed.Trim (Text, Ada.Strings.Left);
   end Image;

   function Image (Item : Double.Result) return String;
   function Image (Item : Double.Result) return String is
   begin
      if Item.Kind /= Success then
         return Display (Item.Fault);
      end if;
      return Image (Item.Value);
   end Image;

   function Output return String is
      Ratio : constant Double.Result := Air.Saturation_Pressure_Ratio (293.15);
      Loss  : constant Double.Result :=
        Air.Attenuation_Coefficient (1000.0, 293.15, 50.0, 101_325.0);
      Level : constant Double.Result :=
        Spread.Point_Source_Level (100.0, 2.0, 50.0);
      Unc   : constant Spread.U.Measured_Result :=
        Spread.Point_Source_Level ((100.0, 1.0), (2.0, 0.1), (50.0, 0.5));
      Bad   : constant Double.Result := Air.Saturation_Pressure_Ratio (0.0);
   begin
      return
        "Saturation pressure ratio: "
        & Image (Ratio)
        & ASCII.LF
        & "Air loss in dB/m: "
        & Image (Loss)
        & ASCII.LF
        & "Level in dB: "
        & Image (Level)
        & ASCII.LF
        & "Std dev of level in dB: "
        & (if Unc.Kind = Success then Image (Unc.Std_Dev) else "failed")
        & ASCII.LF
        & "Error: "
        & Image (Bad)
        & ASCII.LF;
   end Output;
end Example;
