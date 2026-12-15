with AUnit.Assertions;
with Ada.Characters.Handling;
with Fixtures;
with Ricemath_Outdoor_Sound.Float_Helpers;
with Ricemath_Outdoor_Sound.Refraction;
with Ricemath_Outdoor_Sound.Spreading;

--  IEEE arithmetic and fixture IO are outside SPARK proof.

package body Path_Checks is
   use AUnit.Assertions;
   use Ricemath_Outdoor_Sound;
   package H is new Float_Helpers (Real);
   package R is new Refraction (Real, API);
   package S is new Spreading (Real, API);
   package Replay is new Fixtures.Replays (Real, API);
   type Operation is
     (Ray_Radius_Of_Curvature,
      Ray_Height,
      Shadow_Zone_Distance,
      Point_Source_Level,
      Divergence_Between,
      Line_Source_Level,
      Finite_Line_Source_Level);
   type Counts is array (Operation) of Natural;
   Want     : constant Counts := [36, 86, 34, 73, 17, 21, 30];
   Bad_Rows : constant Counts := [11, 20, 20, 10, 8, 6, 12];
   function Evaluate (Op : Operation; Args : String) return API.Result;
   function Evaluate (Op : Operation; Args : String) return API.Result is
      F : constant Fixtures.Fields.Vector := Fixtures.Split (Args, ';');
      function V (I : Positive) return Real
      is (Real (Fixtures.Number (F.Element (I))));
   begin
      return
        (case Op is
           when Ray_Radius_Of_Curvature  =>
             R.Ray_Radius_Of_Curvature (V (1), V (2), V (3)),
           when Ray_Height               =>
             R.Ray_Height (V (1), V (2), V (3), V (4)),
           when Shadow_Zone_Distance     =>
             R.Shadow_Zone_Distance (V (1), V (2), V (3), V (4)),
           when Point_Source_Level       =>
             S.Point_Source_Level (V (1), V (2), V (3)),
           when Divergence_Between       =>
             S.Divergence_Between (V (1), V (2)),
           when Line_Source_Level        => S.Line_Source_Level (V (1), V (2)),
           when Finite_Line_Source_Level =>
             S.Finite_Line_Source_Level (V (1), V (2), V (3), V (4)));
   end Evaluate;
   procedure Near (Actual, Expected : Real; Factor : Real := 64.0);
   procedure Near (Actual, Expected : Real; Factor : Real := 64.0) is
   begin
      Assert
        (abs (Actual - Expected)
         <= Factor * H.Epsilon * H.Maximum (1.0, abs Expected),
         "property bound");
   end Near;
   function Bad (Got : API.Result; Name : String) return Boolean
   is (Got.Kind = Invalid_Input and then Got.Fault.Name = Name);
   procedure Rays;
   procedure Rays is
      Z, Straight, Radius, Cx, Cz, X, G : Real;
   begin
      for Angle of API.Real_Array'[-0.4, 0.0, 0.3] loop
         for D of API.Real_Array'[0.0, 1.0, 200.0] loop
            Straight := D * H.Sin (Angle) / H.Cos (Angle);
            Z := R.Ray_Height (340.0, 0.0, Angle, D).Value;
            Near (Z, Straight);
            if D > 0.0 then
               Assert
                 (R.Ray_Height (340.0, 0.1, Angle, D).Value < Z
                  and then R.Ray_Height (340.0, -0.1, Angle, D).Value > Z,
                  "gradient direction");
            end if;
         end loop;
      end loop;
      for Height of API.Real_Array'[0.1, 2.0, 100.0] loop
         for Gradient of API.Real_Array'[-0.1, -0.01, -1.0E-9] loop
            X := R.Shadow_Zone_Distance (Height, 0.0, 340.0, Gradient).Value;
            Near (R.Ray_Height (340.0, Gradient, 0.0, X).Value / Height, 1.0);
         end loop;
      end loop;
      for Gradient of API.Real_Array'[-0.1, 0.1] loop
         for Angle of API.Real_Array'[-0.2, 0.0, 0.3] loop
            Radius := R.Ray_Radius_Of_Curvature (340.0, Gradient, Angle).Value;
            Cx := 340.0 * H.Sin (Angle) / (Gradient * H.Cos (Angle));
            Cz := -340.0 / Gradient;
            for D of API.Real_Array'[0.0, 50.0, 200.0] loop
               Z := R.Ray_Height (340.0, Gradient, Angle, D).Value;
               Near (H.Hypot (D - Cx, Z - Cz) / Radius, 1.0);
            end loop;
         end loop;
      end loop;
      for Sign of API.Real_Array'[-1.0, 1.0] loop
         G := H.From_F64 (0.1) * Sign;
         Assert
           (R.Ray_Height (1.0, G, 0.0, 10.0).Kind = No_Value,
            "rounded endpoint rejected");
         Near (R.Ray_Height (1.0, Sign, 0.0, 1.0).Value, -Sign, 0.0);
         Assert
           (R.Ray_Height (1.0, G, 0.0, 10.0 * (1.0 - 2.0 * H.Epsilon)).Kind
            = Success
            and then R.Ray_Height (1.0, G, 0.0, 10.0 * (1.0 + 2.0 * H.Epsilon))
                       .Kind
                     = No_Value,
            "endpoint neighbors");
      end loop;
      Near (R.Ray_Height (340.0, -1.0, 0.0, 340.0).Value, 340.0);
      Assert
        (R.Ray_Height (340.0, -1.0, 0.0, 341.0).Kind = No_Value,
         "vertical endpoint");
      Near
        (R.Shadow_Zone_Distance (1.0, 5.0, 340.0, -0.1).Value,
         R.Shadow_Zone_Distance (5.0, 1.0, 340.0, -0.1).Value);
   end Rays;
   procedure Levels;
   procedure Levels is
      Point, Line, Gap : Real;
      Previous         : Real := H.Infinity;
      Log_Two          : constant Real := H.Log10 (2.0);
   begin
      for D of API.Real_Array'[0.125, 1.0, 10.0, 1.0E20] loop
         Point := S.Point_Source_Level (90.0, 1.0, D).Value;
         Line := S.Line_Source_Level (90.0, D).Value;
         Near
           ((Point - S.Point_Source_Level (90.0, 1.0, 2.0 * D).Value)
            / (20.0 * Log_Two),
            1.0);
         Near
           ((Line - S.Line_Source_Level (90.0, 2.0 * D).Value)
            / (10.0 * Log_Two),
            1.0);
         Near
           ((S.Point_Source_Level (90.0, 2.0, D).Value - Point)
            / (10.0 * Log_Two),
            1.0);
      end loop;
      Line := S.Line_Source_Level (90.0, 1.0).Value;
      for Length of API.Real_Array'[1.0, 10.0, 100.0, 1.0E4] loop
         Gap :=
           Line
           - S.Finite_Line_Source_Level (90.0, 1.0, -Length, Length).Value;
         Assert (Gap > 0.0 and then Gap < Previous, "line limit trend");
         Previous := Gap;
      end loop;
      Assert (Previous <= 1.0E-3, "infinite line limit");
      for D of API.Real_Array'[2.0, 1000.0, 1.0E30] loop
         Near
           (S.Divergence_Between (0.1, D).Value
            + S.Divergence_Between (D, 0.1).Value,
            0.0,
            1024.0);
      end loop;
      if Real'Machine_Mantissa = 53 then
         Near
           (S.Divergence_Between (Real (1.0E-300), Real (1.0E300)).Value
            + S.Divergence_Between (Real (1.0E300), Real (1.0E-300)).Value,
            0.0);
      end if;
      for Endpoint of API.Real_Array'[-2.0, -1.0] loop
         Assert
           (Bad
              (S.Finite_Line_Source_Level (90.0, 1.0, -1.0, Endpoint), "end"),
            "end follows start");
      end loop;
   end Levels;
   procedure Errors_First;
   procedure Errors_First is
   begin
      Assert
        (R.Ray_Radius_Of_Curvature (340.0, 0.0, 0.0).Kind = No_Value
         and then Bad (R.Ray_Height (340.0, 0.1, 2.0, 1.0), "launch_angle")
         and then Bad
                    (R.Ray_Radius_Of_Curvature (0.0, 0.0, 2.0), "sound_speed")
         and then Bad (R.Ray_Height (340.0, 1.0, 2.0, -1.0), "launch_angle")
         and then Bad
                    (R.Shadow_Zone_Distance (-1.0, -1.0, 0.0, 0.0),
                     "source_height")
         and then R.Shadow_Zone_Distance (340.0, 0.0, 340.0, -1.0).Kind
                  = No_Value,
         "input checks precede model errors");
   end Errors_First;
   procedure Run (File : String) is
      T            : constant Fixtures.Table :=
        Fixtures.Read ("tests/fixtures/" & File);
      Rows, Errors : Counts := [others => 0];
   begin
      for Row of T.Rows loop
         declare
            Name : constant String := Row.Element (T.Column ("function"));
         begin
            for Op in Operation loop
               if Ada.Characters.Handling.To_Lower (Operation'Image (Op))
                 = Name
               then
                  declare
                     Got : constant API.Result :=
                       Evaluate (Op, Row.Element (T.Column ("args")));
                  begin
                     Rows (Op) := Rows (Op) + 1;
                     if Got.Kind /= Success then
                        Errors (Op) := Errors (Op) + 1;
                     end if;
                     Assert
                       (Replay.Matches (T, Row, Got),
                        File
                        & ": "
                        & Name
                        & " "
                        & Row.Element (T.Column ("args")));
                  end;
               end if;
            end loop;
         end;
      end loop;
      Assert (Rows = Want and then Errors = Bad_Rows, "all fixture rows");
      Rays;
      Levels;
      Errors_First;
   end Run;
end Path_Checks;
