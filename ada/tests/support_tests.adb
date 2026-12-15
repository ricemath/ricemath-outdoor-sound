with Ada.Exceptions;
with Ada.Strings.Fixed;
with Ada.Text_IO;
with AUnit.Assertions;
with AUnit.Test_Caller;
with Fixtures;
with Ricemath_Outdoor_Sound.Float_Helpers;

package body Support_Tests
  with SPARK_Mode => Off
is
   use AUnit.Assertions;
   use Ricemath_Outdoor_Sound;
   package D is new Float_Helpers (Long_Float);
   package S is new Float_Helpers (Float);
   package Replay is new Fixtures.Replays (Long_Float, Double);
   generic
      type Real is digits <>;
      with package API is new Numerics (Real);
   procedure Check_Acceptance (File_Name : String);
   procedure Check_Acceptance (File_Name : String) is
      package R is new Fixtures.Replays (Real, API);
      T      : constant Fixtures.Table :=
        Fixtures.Read ("tests/fixtures/" & File_Name);
      Cursor : Positive := 1;
      function Oracle
        (Variant : String; Args : API.Real_Array) return API.Result;
      function Oracle
        (Variant : String; Args : API.Real_Array) return API.Result
      is
         pragma Unreferenced (Variant, Args);
         Row   : constant Fixtures.Row := T.Rows.Element (Cursor);
         Error : constant String := Row.Fields.Element (T.Column ("error"));
      begin
         Cursor := Cursor + 1;
         if Error = "-" then
            return
              (Success,
               0,
               0,
               Real (Fixtures.Number (Row.Fields.Element (T.Column ("o")))));
         end if;
         declare
            Name : constant String := Error (Error'First + 13 .. Error'Last);
         begin
            return
              (Invalid_Input,
               Name'Length,
               0,
               (Invalid_Input, Name'Length, 0, "", Name));
         end;
      end Oracle;
      Report : constant R.Report :=
        R.Run (T, "saturation_pressure_ratio", Oracle'Access);
   begin
      Assert
        (Report.Rows = 16
         and Report.Error_Rows = 4
         and Report.X_Rows = 12
         and Report.Failures = 0,
         "oracle replay "
         & File_Name
         & Natural'Image (Report.Rows)
         & Natural'Image (Report.Error_Rows)
         & Natural'Image (Report.X_Rows)
         & Natural'Image (Report.Failures));
      Assert
        (R.Value_OK (1.0 + 2.0**(-24), 1.0, 1.0, 1.0)
         = (Real'Machine_Mantissa = 24),
         "precision-specific bound");
   end Check_Acceptance;
   procedure Check_Reader (Test : in out Fixture) is
      pragma Unreferenced (Test);
      procedure Check_File (Name : String; Count : Natural);
      procedure Check_File (Name : String; Count : Natural) is
         T : constant Fixtures.Table :=
           Fixtures.Read ("tests/fixtures/" & Name);
      begin
         Assert (Natural (T.Rows.Length) = Count, "Go replay row counts");
         Assert (T.Column ("args") = 3, "column lookup");
         for R of T.Rows loop
            declare
               A : constant Double.Real_Array :=
                 Replay.Arguments (R.Fields.Element (3));
            begin
               Assert (A'Length < 100, "argument list parsed");
            end;
         end loop;
      end Check_File;
      F : Ada.Text_IO.File_Type;
   begin
      --  Sums of the per-function counts asserted by the Go replay tests.
      Check_File ("values.tsv", 958);
      Check_File ("values_f32.tsv", 957);
      Assert
        (Fixtures.Split ("a" & ASCII.HT).Last_Element = "",
         "trailing empty field");
      Assert (D.Is_Nan (Fixtures.Number ("nan")), "NaN field");
      Assert (not D.Is_Finite (Fixtures.Number ("inf")), "infinity field");
      Assert (Fixtures.Number ("-inf") < 0.0, "negative infinity");
      Ada.Text_IO.Create (F, Ada.Text_IO.Out_File, "target/ada/bad.tsv");
      Ada.Text_IO.Put_Line (F, "# comment");
      Ada.Text_IO.Put_Line (F, "a" & ASCII.HT & "b");
      Ada.Text_IO.Put_Line (F, "bad");
      Ada.Text_IO.Close (F);
      begin
         declare
            T : constant Fixtures.Table :=
              Fixtures.Read ("target/ada/bad.tsv");
         begin
            Assert (T.Rows.Is_Empty, "bad row must raise");
            Assert (False, "bad row accepted");
         end;
      exception
         when E : Fixtures.Format_Error =>
            Assert
              (Ada.Strings.Fixed.Index
                 (Ada.Exceptions.Exception_Message (E), "line 3")
               > 0,
               "bad row names line");
      end;
   end Check_Reader;
   generic
      type Real is digits <>;
   procedure Check;
   procedure Check is
      package H is new Float_Helpers (Real);
      procedure Near (Y, O : Real);
      procedure Near (Y, O : Real) is
      begin
         Assert
           (abs (Y - O) <= 16.0 * H.Epsilon * abs O,
            "Go helper value within 16 eps");
      end Near;
   begin
      Near (H.Sqrt (4.0), 2.0);
      Near (H.Log10 (1000.0), 3.0);
      Near (H.Exp10 (2.0), 100.0);
      Near (H.Powf (2.0, 10.0), 1024.0);
      Near (H.Hypot (3.0E30, 4.0E30), 5.0E30);
      Near (H.Atan2 (1.0, 0.0), H.Pi / 2.0);
      Near (H.Absolute (-2.5), 2.5);
      Near (H.Exp (0.0), 1.0);
      Near (H.Exp_M1 (0.0), 0.0);
      Near (H.Ln (1.0), 0.0);
      Near (H.Ln_1p (0.0), 0.0);
      Near (H.Sin (0.0), 0.0);
      Near (H.Cos (0.0), 1.0);
      Near (H.Tanh (0.0), 0.0);
      Near (H.Exp_M1 (H.Epsilon / 8.0), H.Epsilon / 8.0);
      Near (H.Ln_1p (H.Epsilon / 8.0), H.Epsilon / 8.0);
      Near (H.Powf (-2.0, 3.0), -8.0);
      Near (H.Powf (-2.0, 4.0), 16.0);
      Near (H.Powf (H.Nan, 0.0), 1.0);
      Near (H.Powf (1.0, H.Nan), 1.0);
      Near (H.Powf (0.5, H.Infinity), 0.0);
      Assert (not H.Is_Finite (H.Powf (10.0, 1000.0)), "power overflow");
      Near (H.Exp_M1 (0.4), H.Exp (0.4) - 1.0);
      Near (H.Ln_1p (0.4), H.Ln (1.4));
      Near (H.Atan2 (-1.0, -1.0), -3.0 * H.Pi / 4.0);
      Near (H.Hypot (0.0, 0.0), 0.0);
      Near (H.From_F64 (0.1), Real (Long_Float'(0.1)));
      Near (H.Minimum (1.0, 2.0), 1.0);
      Near (H.Maximum (1.0, 2.0), 2.0);
      Assert (H.Is_Nan (H.Sqrt (-1.0)), "negative root");
      Assert (H.Is_Nan (H.Powf (-2.0, 0.5)), "fractional power");
      Assert (H.Is_Nan (H.Atan2 (0.0, H.Nan)), "atan2 NaN");
      Assert (H.Is_Nan (H.Sin (H.Infinity)), "infinite sine");
      Assert (not H.Is_Finite (H.Ln (0.0)), "log zero");
      Near (H.Tanh (H.Infinity), 1.0);
      Near (H.Minimum (H.Nan, 1.0), 1.0);
      Near (H.Maximum (H.Nan, 1.0), 1.0);
      Assert (H.Is_Nan (H.Nan) and not H.Is_Nan (1.0), "NaN check");
      Assert
        (not H.Is_Finite (H.Infinity) and H.Is_Finite (1.0), "finite check");
   end Check;
   procedure Check_Math (Test : in out Fixture) is
      pragma Unreferenced (Test);
      procedure Check_Single is new Check (Float);
      procedure Check_Double is new Check (Long_Float);
   begin
      Check_Single;
      Check_Double;
      Assert (S.To_F64 (S.Epsilon) > D.To_F64 (D.Epsilon), "two precisions");
   end Check_Math;
   procedure Check_Replay (Test : in out Fixture) is
      pragma Unreferenced (Test);
      procedure Accept_Single is new Check_Acceptance (Float, Single);
      procedure Accept_Double is new Check_Acceptance (Long_Float, Double);
      T : constant Fixtures.Table :=
        Fixtures.Read ("tests/fixtures/values.tsv");
      function Wrong
        (Variant : String; Args : Double.Real_Array) return Double.Result;
      function Wrong
        (Variant : String; Args : Double.Real_Array) return Double.Result
      is
         pragma Unreferenced (Variant, Args);
      begin
         return (Success, 0, 0, 0.0);
      end Wrong;
      R : constant Replay.Report :=
        Replay.Run (T, "saturation_pressure_ratio", Wrong'Access);
   begin
      Accept_Single ("values_f32.tsv");
      Accept_Double ("values.tsv");
      Assert
        (R.Rows = 16 and R.Error_Rows = 4 and R.Failures > 0,
         "wrong values and errors rejected");
      Assert
        (Replay.Error_OK
           ("NoValue", Double.Result'(No_Value, 0, 0, (No_Value, 0, 0, ""))),
         "NoValue kind");
      Assert (Replay.Value_OK (1.0, 1.0, 0.0, 16.0), "zero scale exact");
      Assert (not Replay.Value_OK (1.1, 1.0, 0.0, 16.0), "zero scale wrong");
      Assert (not Replay.Value_OK (D.Nan, 1.0, 1.0, 16.0), "NaN rejected");
      Assert
        (Replay.Error_OK
           ("InvalidInput:x",
            Double.Result'
              (Invalid_Input, 1, 1, (Invalid_Input, 1, 1, "r", "x"))),
         "error name");
      Assert
        (not Replay.Error_OK
               ("InvalidInput:y",
                Double.Result'
                  (Invalid_Input, 1, 1, (Invalid_Input, 1, 1, "r", "x"))),
         "wrong error name");
   end Check_Replay;
   package Caller is new AUnit.Test_Caller (Fixture);
   procedure Add_To_Suite (Tests : AUnit.Test_Suites.Access_Test_Suite) is
   begin
      Tests.Add_Test
        (Caller.Create
           ("Given fixtures, when read, then counts and fields agree",
            Check_Reader'Access));
      Tests.Add_Test
        (Caller.Create
           ("Given Go helper values, when Ada computes, then bounds hold",
            Check_Math'Access));
      Tests.Add_Test
        (Caller.Create
           ("Given replay rows, when results differ, then checks reject them",
            Check_Replay'Access));
   end Add_To_Suite;
end Support_Tests;
