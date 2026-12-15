with AUnit.Reporter.Text;
with AUnit.Run;
with AUnit.Test_Caller;
with AUnit.Test_Suites;

with Ada.Characters.Handling;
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
with Ricemath_Outdoor_Sound.Barrier;
with Ricemath_Outdoor_Sound.Budget;
with Ricemath_Outdoor_Sound.Float_Helpers;
with Ricemath_Outdoor_Sound.Ground;
with Ricemath_Outdoor_Sound.Reflection;
with Ricemath_Outdoor_Sound.Refraction;
with Ricemath_Outdoor_Sound.Spreading;

--  IEEE arithmetic and fixture IO are outside SPARK proof.

procedure Ada_Tests with SPARK_Mode => Off is
   use AUnit.Assertions;
   use Ricemath_Outdoor_Sound;
   generic
      type Real is digits <>;
      with package API is new Numerics (Real);
   function Surface_Sample return Long_Float;
   function Surface_Sample return Long_Float is
      package G is new Ground (Real, API);
      package F is new Reflection (Real, API);
      package H is new Float_Helpers (Real);
      function Path_Excess (Hs, Hr, D : Real) return API.Result
      renames G.Path_Length_Difference;
      function Cosine (Hs, Hr, D : Real) return API.Result
      renames G.Specular_Cos_Angle;
      function Excess (Hs, Hr, D, K : Real; Q : API.Complex) return API.Result
      renames G.Two_Ray_Excess_Attenuation;
      function Impedance (Hz, Sigma : Real) return API.Complex_Result
      renames F.Delany_Bazley_Impedance;
      function Reflect (Z : API.Complex; C : Real) return API.Complex_Result
      renames F.Plane_Wave_Reflection_Coefficient;
      type Complex_Array is array (Natural range <>) of API.Complex;
      function Exact (Q : API.Complex; Re : Real) return Boolean
      is (abs (Q.Re - Re) + abs Q.Im <= 0.0);
      procedure Reflection_Check;
      procedure Reflection_Check is
         Last    : API.Complex := Impedance (10.0, 20_000.0).Value;
         Cosines : constant API.Real_Array := [0.0, 0.01, 0.5, 1.0];
         Z, Q    : API.Complex;
      begin
         for Hz of API.Real_Array'[100.0, 1000.0, 1.0E4, 1.0E6, 1.0E9] loop
            Z := Impedance (Hz, 20_000.0).Value;
            Assert
              (Z.Re < Last.Re
               and then Z.Re >= 1.0
               and then Z.Im > Last.Im
               and then Z.Im < 0.0,
               "air trend");
            Last := Z;
         end loop;
         Assert (abs (Last.Re - 1.0) + abs Last.Im < 1.0E-4, "air limit");
         for I in 0 .. 19 loop
            Z := (Real (I) / 4.0, Real (I) - 10.0);
            for C of Cosines loop
               Q := Reflect (Z, C).Value;
               Assert
                 (H.Hypot (Q.Re, Q.Im) <= 1.0 + 4.0 * H.Epsilon,
                  "passive surface");
            end loop;
         end loop;
         for Z of Complex_Array'[(0.0, 0.0), (2.0, -3.0), (1.0E6, 1.0E6)] loop
            Q := Reflect (Z, 0.0).Value;
            Assert (Exact (Q, -1.0), "grazing");
         end loop;
         Q := Reflect ((1.0, 0.0), 1.0).Value;
         Assert (Exact (Q, 0.0), "matched incidence");
      end Reflection_Check;
      procedure Ground_Check;
      procedure Ground_Check is
         R1  : constant Real := H.Hypot (50.0, 1.0);
         R2  : constant Real := H.Hypot (50.0, 3.0);
         K   : constant Real := 2.0 * H.Pi / (R2 - R1);
         Y   : constant Real := Excess (2.0, 1.0, 50.0, K, (1.0, 0.0)).Value;
         Far : constant Real := Cosine (2.0, 1.0, 1.0E8).Value;
      begin
         for D of API.Real_Array'[1.0, 50.0, 1.0E8] loop
            Assert
              (abs Excess (2.0, 1.0, D, 3.0, (0.0, 0.0)).Value <= 0.0,
               "free field");
         end loop;
         Assert
           (abs (Y + 20.0 * H.Log10 (1.0 + R1 / R2)) <= 32.0 * H.Epsilon
            and then abs (Path_Excess (2.0, 1.0, 1.0E4).Value
                          / (4.0 / 1.0E4)
                          - 1.0)
                     <= 1.0E-6
            and then Far > 0.0
            and then Far < Cosine (2.0, 1.0, 1.0).Value
            and then abs (Far - H.From_F64 (3.0E-8)) <= H.Epsilon
            and then abs Path_Excess (0.0, 1.0, 50.0).Value <= 0.0
            and then abs Cosine (0.0, 0.0, 50.0).Value <= 0.0
            and then Excess (2.0, 1.0, 1.0E8, 3.0, (-1.0, 0.0)).Value > 100.0
            and then Excess (0.0, 1.0, 50.0, 3.0, (-1.0, 0.0)).Kind = No_Value,
            "ground limits and interference");
      end Ground_Check;
      function Bad (Fault : Status; Name : String) return Boolean
      is (Fault.Kind = Invalid_Input and then Fault.Name = Name);
      Cosines : constant API.Real_Array := [-0.1, 1.5, H.Nan, H.Infinity];
   begin
      Reflection_Check;
      Ground_Check;
      Assert
        (Bad (Path_Excess (-1.0, H.Nan, 0.0).Fault, "source_height")
         and then Bad (Cosine (-1.0, 1.0, 50.0).Fault, "source_height")
         and then Bad
                    (Excess (-1.0, 1.0, 50.0, 0.0, (H.Nan, 0.0)).Fault,
                     "source_height")
         and then Bad
                    (Excess (2.0, 1.0, 50.0, 0.0, (H.Nan, 0.0)).Fault,
                     "wavenumber"),
         "ground argument order");
      for C of Cosines loop
         Assert (Bad (Reflect ((1.0, 0.0), C).Fault, "cos_angle"), "angle");
      end loop;
      for Z of Complex_Array'[(-1.0, 0.0), (H.Nan, 0.0), (1.0, H.Infinity)]
      loop
         Assert (Bad (Reflect (Z, 1.5).Fault, "impedance"), "impedance");
      end loop;
      Assert
        (Bad (Impedance (0.0, 0.0).Fault, "frequency")
         and then Bad (Impedance (1.0, 0.0).Fault, "flow_resistivity"),
         "impedance order");
      return Long_Float (Excess (2.0, 1.0, 50.0, 3.0, (-0.8, 0.1)).Value);
   end Surface_Sample;
   generic
      type Real is digits <>;
      with package API is new Ricemath_Outdoor_Sound.Numerics (Real);
   package Path_Checks with SPARK_Mode => Off is
      --  IEEE arithmetic and fixture IO are outside SPARK proof.
      procedure Run (File : String);
   end Path_Checks;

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
              when Line_Source_Level        =>
                S.Line_Source_Level (V (1), V (2)),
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
               X :=
                 R.Shadow_Zone_Distance (Height, 0.0, 340.0, Gradient).Value;
               Near
                 (R.Ray_Height (340.0, Gradient, 0.0, X).Value / Height, 1.0);
            end loop;
         end loop;
         for Gradient of API.Real_Array'[-0.1, 0.1] loop
            for Angle of API.Real_Array'[-0.2, 0.0, 0.3] loop
               Radius :=
                 R.Ray_Radius_Of_Curvature (340.0, Gradient, Angle).Value;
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
               and then R.Ray_Height
                          (1.0, G, 0.0, 10.0 * (1.0 + 2.0 * H.Epsilon))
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
                 (S.Finite_Line_Source_Level (90.0, 1.0, -1.0, Endpoint),
                  "end"),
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
                       (R.Ray_Radius_Of_Curvature (0.0, 0.0, 2.0),
                        "sound_speed")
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
   package API_Tests is
      type Fixture is new AUnit.Test_Fixtures.Test_Fixture with null record;
      procedure Check_API (Test : in out Fixture);
      procedure Check_Paths (Test : in out Fixture);
      procedure Check_Ground_Reflection (Test : in out Fixture);
      procedure Check_Reader (Test : in out Fixture);
      procedure Check_Absorption (Test : in out Fixture);
      procedure Check_Barrier_Budget (Test : in out Fixture);
   end API_Tests;
   package body API_Tests is
      use type Interfaces.Unsigned_32;
      use type Interfaces.Unsigned_64;
      function Bits is new
        Ada.Unchecked_Conversion (Float, Interfaces.Unsigned_32);
      function Bits is new
        Ada.Unchecked_Conversion (Long_Float, Interfaces.Unsigned_64);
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
      generic
         type Real is digits <>;
         with package API is new Numerics (Real);
      function Absorption_Sample (File : String) return Long_Float;
      function Absorption_Sample (File : String) return Long_Float is
         package A is new Absorption (Real, API);
         subtype Result is API.Result;
         package H is new Float_Helpers (Real);
         package R is new Fixtures.Replays (Real, API);
         function S (T : Real) return Result
         renames A.Saturation_Pressure_Ratio;
         function M (H, T, P : Real) return Result
         renames A.Molar_Concentration_Water_Vapour;
         function O (H, P : Real) return Result
         renames A.Relaxation_Frequency_Oxygen;
         function N (H, T, P : Real) return Result
         renames A.Relaxation_Frequency_Nitrogen;
         function Alpha (F, T, H, P : Real) return Result
         renames A.Attenuation_Coefficient;
         function C (X : Long_Float) return Real renames H.From_F64;
         T              : constant Fixtures.Table :=
           Fixtures.Read ("tests/fixtures/" & File);
         type Operation is
           (Saturation_Pressure_Ratio,
            Molar_Concentration_Water_Vapour,
            Relaxation_Frequency_Oxygen,
            Relaxation_Frequency_Nitrogen,
            Attenuation_Coefficient);
         type Counts_Array is array (Operation) of Natural;
         Counts, Errors : Counts_Array := [others => 0];
         Want           : Counts_Array := [16, 47, 31, 41, 116];
         function Evaluate
           (Op : Operation; Args : Fixtures.Fields.Vector) return Result;
         function Evaluate
           (Op : Operation; Args : Fixtures.Fields.Vector) return Result
         is
            function V (I : Positive) return Real
            is (Real (Fixtures.Number (Args.Element (I))));
         begin
            return
              (case Op is
                 when Saturation_Pressure_Ratio        => S (V (1)),
                 when Molar_Concentration_Water_Vapour =>
                   M (V (1), V (2), V (3)),
                 when Relaxation_Frequency_Oxygen      => O (V (1), V (2)),
                 when Relaxation_Frequency_Nitrogen    =>
                   N (V (1), V (2), V (3)),
                 when Attenuation_Coefficient          =>
                   Alpha (V (1), V (2), V (3), V (4)));
         end Evaluate;
         procedure Near (Y, O : Real);
         procedure Near (Y, O : Real) is
         begin
            Assert (abs (Y - O) <= 4.0 * H.Epsilon * abs O, "property bound");
         end Near;
         procedure Check_Errors;
         procedure Check_Errors is
            procedure Invalid (Got : Result; Name, Reason : String);
            procedure Invalid (Got : Result; Name, Reason : String) is
            begin
               Assert
                 (Got.Kind = Invalid_Input
                  and then Got.Fault.Name = Name
                  and then Got.Fault.Reason = Reason,
                  "error: " & Name);
            end Invalid;
            Positive : constant String := "must be greater than 0";
            Percent  : constant String := "must be in the stated closed range";
            Overflow : constant Result :=
              Alpha (Real'Last, 293.15, 50.0, 101_325.0);
         begin
            Invalid (S (0.0), "temperature", Positive);
            Invalid (M (100.5, 0.0, 0.0), "relative_humidity", Percent);
            Invalid
              (O (-1.0, 0.0), "molar_concentration", "must be at least 0");
            Invalid (Alpha (0.0, 0.0, -1.0, 0.0), "frequency", Positive);
            Invalid
              (Alpha (1000.0, 293.15, 50.0, H.Nan),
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
            function Dry (F : Real) return Real
            is (Alpha (F, 293.15, 0.0, 101_325.0).Value);
            --  Dry air at reference pressure switches at 9 Hz and 24 Hz.
            Switches  : constant API.Real_Array := [9.0, 24.0];
            Delta_F   : constant Real := 8.0 * H.Epsilon;
            Far       : constant Real :=
              (if Real'Machine_Mantissa = 24 then C (1.0E20) else C (1.0E157));
            Classical : constant Real :=
              C (8.686) * (Far * (Far * C (1.84E-11)));
         begin
            for F of Switches loop
               declare
                  Below : constant Real := Dry (F * (1.0 - Delta_F));
                  At_F  : constant Real := Dry (F);
                  Above : constant Real := Dry (F * (1.0 + Delta_F));
               begin
                  Assert
                    (Below <= At_F
                     and then At_F <= Above
                     and then abs (Above - Below) <= 8.0 * Delta_F * At_F,
                     "Debye switch continuity through public API");
               end;
            end loop;
            Near (Dry (Far), Classical);
         end Branches;
         procedure Properties;
         procedure Properties is
            Last        : Real := 0.0;
            Frequencies : constant API.Real_Array :=
              [10.0, 63.0, 125.0, 500.0, 1000.0, 4000.0, 16_000.0, 1.0E5];
            Humidities  : constant API.Real_Array := [0.0, 0.5, 2.3];
            H1          : constant Real := M (20.0, 293.15, 101_325.0).Value;
            F           : constant Real := 1.0E7;
            Classical   : constant Real :=
              C (8.686) * F * F * C (1.84E-11) * (101_325.0 / 90_000.0);
         begin
            for F of Frequencies loop
               declare
                  Y : constant Real :=
                    Alpha (F, 283.15, 70.0, 101_325.0).Value;
               begin
                  Assert (Y > Last, "attenuation rises");
                  Last := Y;
               end;
            end loop;
            Assert
              (abs (Alpha (F, 293.15, 50.0, 90_000.0).Value / Classical - 1.0)
               < 1.0E-3,
               "classical limit");
            for Hum of Humidities loop
               Near (O (Hum, 100_000.0).Value, 2.0 * O (Hum, 50_000.0).Value);
               Near
                 (N (Hum, 300.0, 100_000.0).Value,
                  2.0 * N (Hum, 300.0, 50_000.0).Value);
            end loop;
            Near (O (0.0, 101_325.0).Value, 24.0);
            Near
              (N (0.0, 4.0 * API.Reference_Temperature, 101_325.0).Value, 4.5);
            Near (M (80.0, 293.15, 101_325.0).Value, 4.0 * H1);
            Near (M (20.0, 293.15, 50_662.5).Value, 2.0 * H1);
            Assert (abs (S (273.16).Value - 0.00603) < 1.0E-5, "triple point");
         end Properties;
      begin
         for Op in Operation loop
            for Row of T.Rows loop
               if Row.Element (T.Column ("function"))
                 = Ada.Characters.Handling.To_Lower (Operation'Image (Op))
               then
                  declare
                     Args : constant String := Row.Element (T.Column ("args"));
                  begin
                     Counts (Op) := Counts (Op) + 1;
                     if Row.Element (T.Column ("error")) /= "-" then
                        Errors (Op) := Errors (Op) + 1;
                     end if;
                     Assert
                       (R.Matches
                          (T, Row, Evaluate (Op, Fixtures.Split (Args, ';'))),
                        File & ": " & Operation'Image (Op) & " " & Args);
                  end;
               end if;
            end loop;
         end loop;
         if Real'Machine_Mantissa = 24 then
            Want (Attenuation_Coefficient) := 115;
         end if;
         Assert (Counts = Want, "row counts");
         Assert (Errors = [4, 11, 7, 11, 15], "error counts");
         Properties;
         Check_Errors;
         Branches;
         return Long_Float (Alpha (2000.0, 288.15, 60.0, 101_325.0).Value);
      end Absorption_Sample;
      procedure Check_Absorption (Test : in out Fixture) is
         pragma Unreferenced (Test);
         function Sample32 is new Absorption_Sample (Float, Single);
         function Sample64 is new Absorption_Sample (Long_Float, Double);
      begin
         Assert
           (abs (Sample32 ("values_f32.tsv") / Sample64 ("values.tsv") - 1.0)
            < 1.0E-5,
            "f32 agrees with f64");
      end Check_Absorption;
      generic
         type Real is digits <>;
         with package API is new Numerics (Real);
      function Barrier_Budget_Replay
        (File : String; Want : Natural) return Natural;
      function Barrier_Budget_Replay
        (File : String; Want : Natural) return Natural
      is
         package B is new Barrier (Real, API);
         package U is new Budget (Real, API);
         package R is new Fixtures.Replays (Real, API);
         package G is new Ground (Real, API);
         package Z is new Reflection (Real, API);
         subtype Result is API.Result;
         T     : constant Fixtures.Table :=
           Fixtures.Read ("tests/fixtures/" & File);
         Count : Natural := 0;
         function Evaluate (Name, Args, Variant : String) return Result;
         function Evaluate (Name, Args, Variant : String) return Result is
            F : constant Fixtures.Fields.Vector :=
              (if Args = "-"
               then Fixtures.Fields.Empty_Vector
               else Fixtures.Split (Args, ';'));
            N : constant Natural := Natural (F.Length);
            function V (I : Positive) return Real
            is (Real (Fixtures.Number (F.Element (I))));
            function Part (Z : API.Complex_Result) return Result
            is (if Z.Kind = Invalid_Input
                then (Invalid_Input, Z.Name_Length, Z.Reason_Length, Z.Fault)
                elsif Z.Kind = No_Value
                then (No_Value, 0, Z.Reason_Length, Z.Fault)
                else
                  (Success,
                   0,
                   0,
                   (if Variant = "re" then Z.Value.Re else Z.Value.Im)));
            function Slice (From, To : Natural) return API.Real_Array;
            function Slice (From, To : Natural) return API.Real_Array is
               Items : API.Real_Array (1 .. To - From + 1);
            begin
               for K in From .. To loop
                  Items (K - From + 1) := V (K);
               end loop;
               return Items;
            end Slice;
         begin
            if Name = "path_length_difference" then
               return G.Path_Length_Difference (V (1), V (2), V (3));
            elsif Name = "specular_cos_angle" then
               return G.Specular_Cos_Angle (V (1), V (2), V (3));
            elsif Name = "two_ray_excess_attenuation" then
               return
                 G.Two_Ray_Excess_Attenuation
                   (V (1), V (2), V (3), V (4), (V (5), V (6)));
            elsif Name = "delany_bazley_impedance" then
               return Part (Z.Delany_Bazley_Impedance (V (1), V (2)));
            elsif Name = "plane_wave_reflection_coefficient" then
               return
                 Part
                   (Z.Plane_Wave_Reflection_Coefficient
                      ((V (1), V (2)), V (3)));
            elsif Name = "barrier_path_difference" then
               return
                 B.Path_Difference
                   ([V (1), V (2)], [V (3), V (4)], [V (5), V (6)]);
            elsif Name = "fresnel_number" then
               return B.Fresnel_Number (V (1), V (2));
            elsif Name = "barrier_attenuation" then
               return B.Attenuation (V (1), V (2), V (3), V (4), V (5));
            elsif Name = "kurze_anderson_attenuation" then
               return B.Kurze_Anderson_Attenuation (V (1));
            elsif Name = "receiver_level" then
               return U.Receiver_Level (V (1), V (2), Slice (3, N));
            elsif Name = "meteorological_correction" then
               return U.Meteorological_Correction (V (1), V (2), V (3), V (4));
            elsif Name = "a_weighted_level" then
               return
                 U.A_Weighted_Level (Slice (1, N / 2), Slice (N / 2 + 1, N));
            end if;
            return U.Ground_Attenuation_Alternative (V (1), V (2));
         end Evaluate;
      begin
         for Row of T.Rows loop
            declare
               Name : constant String := Row.Element (T.Column ("function"));
               Args : constant String := Row.Element (T.Column ("args"));
               Part : constant String := Row.Element (T.Column ("variant"));
            begin
               if Name
                  in "barrier_path_difference"
                   | "fresnel_number"
                   | "barrier_attenuation"
                   | "kurze_anderson_attenuation"
                   | "receiver_level"
                   | "meteorological_correction"
                   | "a_weighted_level"
                   | "ground_attenuation_alternative"
                   | "path_length_difference"
                   | "specular_cos_angle"
                   | "two_ray_excess_attenuation"
                   | "delany_bazley_impedance"
                   | "plane_wave_reflection_coefficient"
               then
                  Count := Count + 1;
                  Assert
                    (R.Matches (T, Row, Evaluate (Name, Args, Part)),
                     File & ": " & Name & " " & Args);
               end if;
            end;
         end loop;
         Assert (Count = Want or else Want = 0, "propagation row count");
         return Count;
      end Barrier_Budget_Replay;
      procedure Check_Barrier_Budget (Test : in out Fixture) is
         pragma Unreferenced (Test);
         function Replay32 is new Barrier_Budget_Replay (Float, Single);
         function Replay64 is new Barrier_Budget_Replay (Long_Float, Double);
         Rows64 : constant Natural := Replay64 ("values.tsv", 410);
         Rows32 : constant Natural := Replay32 ("values_f32.tsv", 410);
         package B is new Barrier (Long_Float, Double);
         package U is new Budget (Long_Float, Double);
         Empty  : constant Double.Real_Array (1 .. 0) := [];
         function Bad (Got : Double.Result; Name : String) return Boolean
         is (Got.Kind = Invalid_Input and then Got.Fault.Name = Name);
      begin
         Assert (Rows32 > 0 and then Rows64 = 410, "rows replayed");
         Assert
           (Bad
              (B.Path_Difference ([1.0, 0.0], [0.0, 1.0], [1.0, 0.0]),
               "receiver")
            and then Bad
                       (B.Attenuation (1.0, 1.0, 1.0, 1.0, 1.5),
                        "meteorological_factor")
            and then Bad (U.A_Weighted_Level (Empty, Empty), "band_levels")
            and then Bad
                       (U.A_Weighted_Level ([1.0, 2.0], [1.0]),
                        "a_corrections"),
            "ported error tests");
         Assert
           (U.Receiver_Level (100.0, 3.0, [20.0, 5.0]).Value = 78.0
            and then U.Receiver_Level (1.0, 2.0, Empty).Value = 3.0
            and then B.Kurze_Anderson_Attenuation (0.0).Value = 5.0
            and then U.Meteorological_Correction (3.0, 2.0, 3.0, 100.0).Value
                     = 1.5
            and then B.Attenuation (-10.0, 1.0, 1.0, 1.0, 1.0).Kind = No_Value,
            "ported value tests");
      end Check_Barrier_Budget;
      procedure Check_Ground_Reflection (Test : in out Fixture) is
         pragma Unreferenced (Test);
         function Sample32 is new Surface_Sample (Float, Single);
         function Sample64 is new Surface_Sample (Long_Float, Double);
         package F32 is new Reflection (Float, Single);
         package F64 is new Reflection (Long_Float, Double);
         Frequencies : constant Single.Real_Array :=
           [20.0, 100.0, 1000.0, 20_000.0];
         Cosines     : constant Single.Real_Array := [0.01, 0.5, 1.0];
         Z32, R32    : Single.Complex;
         Z64, R64    : Double.Complex;
         function Near (X : Single.Complex; Y : Double.Complex) return Boolean
         is (abs (Long_Float (X.Re) / Y.Re - 1.0) < 1.0E-5
             and then abs (Long_Float (X.Im) / Y.Im - 1.0) < 1.0E-5);
         S           : constant Long_Float := Sample32;
         D           : constant Long_Float := Sample64;
      begin
         Assert (abs (S - D) <= 1.0E-3, "ground precision agreement");
         for Hz of Frequencies loop
            Z32 := F32.Delany_Bazley_Impedance (Hz, 20_000.0).Value;
            Z64 :=
              F64.Delany_Bazley_Impedance (Long_Float (Hz), 20_000.0).Value;
            Assert (Near (Z32, Z64), "impedance precision");
            for C of Cosines loop
               R32 := F32.Plane_Wave_Reflection_Coefficient (Z32, C).Value;
               R64 :=
                 F64.Plane_Wave_Reflection_Coefficient (Z64, Long_Float (C))
                   .Value;
               Assert (Near (R32, R64), "reflection precision");
            end loop;
         end loop;
      end Check_Ground_Reflection;
      procedure Check_Paths (Test : in out Fixture) is
         pragma Unreferenced (Test);
         package Single_Check is new Path_Checks (Float, Single);
         package Double_Check is new Path_Checks (Long_Float, Double);
         package R32 is new Refraction (Float, Single);
         package R64 is new Refraction (Long_Float, Double);
         package S32 is new Spreading (Float, Single);
         package S64 is new Spreading (Long_Float, Double);
         procedure Near (X : Float; Y : Long_Float; Bound : Long_Float);
         procedure Near (X : Float; Y : Long_Float; Bound : Long_Float) is
         begin
            Assert
              (abs (Long_Float (X) / Y - 1.0) <= Bound,
               "single and double agree");
         end Near;
      begin
         Single_Check.Run ("values_f32.tsv");
         Double_Check.Run ("values.tsv");
         for G of Single.Real_Array'[-0.1, 0.1, 1.0E-9] loop
            Near
              (R32.Ray_Radius_Of_Curvature (340.0, G, 0.3).Value,
               R64.Ray_Radius_Of_Curvature (340.0, Long_Float (G), 0.3).Value,
               1.0E-4);
            Near
              (R32.Ray_Height (340.0, G, 0.3, 100.0).Value,
               R64.Ray_Height (340.0, Long_Float (G), 0.3, 100.0).Value,
               1.0E-4);
            Near
              (R32.Shadow_Zone_Distance (2.0, 1.0, 340.0, -abs G).Value,
               R64.Shadow_Zone_Distance (2.0, 1.0, 340.0, -abs Long_Float (G))
                 .Value,
               1.0E-4);
         end loop;
         for D of Single.Real_Array'[0.5, 1.0, 10.0, 100.0] loop
            Near
              (S32.Point_Source_Level (90.0, 2.0, D).Value,
               S64.Point_Source_Level (90.0, 2.0, Long_Float (D)).Value,
               1.0E-5);
            Near
              (S32.Divergence_Between (2.0, D).Value,
               S64.Divergence_Between (2.0, Long_Float (D)).Value,
               1.0E-5);
            Near
              (S32.Line_Source_Level (90.0, D).Value,
               S64.Line_Source_Level (90.0, Long_Float (D)).Value,
               1.0E-5);
            Near
              (S32.Finite_Line_Source_Level (90.0, D, -3.0, 7.0).Value,
               S64.Finite_Line_Source_Level (90.0, Long_Float (D), -3.0, 7.0)
                 .Value,
               1.0E-5);
         end loop;
      end Check_Paths;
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
      Tests.Add_Test
        (Caller.Create
           ("Given propagation fixtures, when replayed, then both types pass",
            API_Tests.Check_Barrier_Budget'Access));
      Tests.Add_Test
        (Caller.Create
           ("Given ground and reflection, when checked, then properties hold",
            API_Tests.Check_Ground_Reflection'Access));
      Tests.Add_Test
        (Caller.Create
           ("Given rays and spreading, when replayed, then both types pass",
            API_Tests.Check_Paths'Access));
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
