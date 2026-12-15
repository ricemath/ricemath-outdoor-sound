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
   generic
      type Real is digits <>;
      with package API is new Numerics (Real);
   procedure Check (Name : String; Count : Natural);
   procedure Check (Name : String; Count : Natural) is
      package H is new Float_Helpers (Real);
      package R is new Fixtures.Replays (Real, API);
      T : constant Fixtures.Table := Fixtures.Read ("tests/fixtures/" & Name);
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
      for Row of T.Rows loop
         declare
            A : constant API.Real_Array :=
              R.Arguments (Row.Fields.Element (3));
         begin
            Assert (A'Length < 100, "argument list");
         end;
      end loop;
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
      Assert
        (R.Matches
           (T,
            T.Rows.First_Element,
            (Success,
             0,
             0,
             Real
               (Fixtures.Number
                  (T.Rows.First_Element.Fields.Element (T.Column ("o")))))),
         "oracle accepted");
      Assert
        (not R.Matches (T, T.Rows.First_Element, (Success, 0, 0, 0.0)),
         "wrong oracle rejected");
      Assert
        (not R.Value_OK (1.1, 1.0, 0.0, 16.0)
         and then not R.Value_OK (Long_Float (H.Nan), 1.0, 1.0, 16.0),
         "zero scale and NaN rejected");
   end Check;
   procedure Check_Reader (Test : in out Fixture) is
      pragma Unreferenced (Test);
      F : Ada.Text_IO.File_Type;
   begin
      Ada.Text_IO.Create (F, Ada.Text_IO.Out_File, "target/ada/bad.tsv");
      Ada.Text_IO.Put_Line (F, "# comment" & ASCII.CR);
      Ada.Text_IO.Put_Line (F, "a" & ASCII.HT & "b");
      Ada.Text_IO.Put_Line (F, "bad");
      Ada.Text_IO.Close (F);
      declare
         T : constant Fixtures.Table := Fixtures.Read ("target/ada/bad.tsv");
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
   procedure Check_Math (Test : in out Fixture) is
      pragma Unreferenced (Test);
      procedure Single_Check is new Check (Float, Single);
      procedure Double_Check is new Check (Long_Float, Double);
   begin
      Single_Check ("values_f32.tsv", 957);
      Double_Check ("values.tsv", 958);
      Assert
        (Fixtures.Split ("a" & ASCII.HT).Last_Element = "", "empty field");
   end Check_Math;
   package Caller is new AUnit.Test_Caller (Fixture);
   procedure Add_To_Suite (Tests : AUnit.Test_Suites.Access_Test_Suite) is
   begin
      Tests.Add_Test
        (Caller.Create
           ("Given bad rows, then name the line", Check_Reader'Access));
      Tests.Add_Test
        (Caller.Create
           ("Given both precisions, then bounds hold", Check_Math'Access));
   end Add_To_Suite;
end Support_Tests;
