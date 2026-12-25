with Ada.Command_Line;
with Ada.Text_IO;
with Fixtures;
with Ricemath_Outdoor_Sound;
with Ricemath_Outdoor_Sound.Barrier;
with Ricemath_Outdoor_Sound.Spreading;

--  Checks the measured overloads of the spreading functions against
--  tests/data/uncertain_reference.tsv, and the error and note rules.
--  IEEE arithmetic and IO are outside SPARK proof.

procedure Measured_Spreading_Test with SPARK_Mode => Off is
   use Ricemath_Outdoor_Sound;
   package S is new Spreading (Long_Float, Double);
   package B is new Barrier (Long_Float, Double);
   use S.U;
   Failures : Natural := 0;

   procedure Check (Ok : Boolean; Label : String);
   procedure Check (Ok : Boolean; Label : String) is
   begin
      if not Ok then
         Failures := Failures + 1;
         Ada.Text_IO.Put_Line ("FAIL: " & Label);
      end if;
   end Check;

   function Close (A, B : Long_Float) return Boolean
   is (abs (A - B) <= 1.0E-12 * (1.0 + abs B));

   procedure Compare
     (Name : String;
      Got  : Measured_Result;
      G    : Fixtures.Fields.Vector;
      Sd   : Long_Float);
   procedure Compare
     (Name : String;
      Got  : Measured_Result;
      G    : Fixtures.Fields.Vector;
      Sd   : Long_Float) is
   begin
      Check (Got.Kind = Success, Name);
      if Got.Kind = Success then
         Check (Close (Got.Std_Dev, Sd), Name & " std_dev");
         for I in 1 .. Got.Count loop
            Check
              (Close (Got.Gradient (I), Fixtures.Number (G (I))),
               Name & " gradient");
         end loop;
      end if;
   end Compare;

   procedure Compare_B
     (Name : String;
      Got  : B.U.Measured_Result;
      G    : Fixtures.Fields.Vector;
      Sd   : Long_Float);
   procedure Compare_B
     (Name : String;
      Got  : B.U.Measured_Result;
      G    : Fixtures.Fields.Vector;
      Sd   : Long_Float) is
   begin
      Check (Got.Kind = Success, Name);
      if Got.Kind = Success then
         Check (Close (Got.Std_Dev, Sd), Name & " std_dev");
         for I in 1 .. Got.Count loop
            Check
              (Close (Got.Gradient (I), Fixtures.Number (G (I))),
               Name & " gradient");
         end loop;
      end if;
   end Compare_B;

   procedure Reference;
   procedure Reference is
      T    : constant Fixtures.Table :=
        Fixtures.Read ("tests/data/uncertain_reference.tsv");
      Seen : Natural := 0;
   begin
      for Row of T.Rows loop
         declare
            Name : constant String := Row (1);
            V    : constant Fixtures.Fields.Vector :=
              Fixtures.Split (Row (2), ',');
            D    : constant Fixtures.Fields.Vector :=
              Fixtures.Split (Row (3), ',');
            G    : constant Fixtures.Fields.Vector :=
              Fixtures.Split (Row (4), ',');
            Sd   : constant Long_Float := Fixtures.Number (Row (5));
            function M (K : Positive) return Measured
            is ((Fixtures.Number (V (K)), Fixtures.Number (D (K))));
            function MB (K : Positive) return B.U.Measured
            is ((Fixtures.Number (V (K)), Fixtures.Number (D (K))));
            function X (K : Positive) return Long_Float
            is (Fixtures.Number (V (K)));
         begin
            if Name = "point_source_level" then
               Seen := Seen + 1;
               Compare
                 (Name, S.Point_Source_Level (M (1), M (2), M (3)), G, Sd);
               Check
                 (S.Point_Source_Level (M (1), M (2), M (3)).Value
                  = S.Point_Source_Level (X (1), X (2), X (3)).Value,
                  Name & " nominal bits");
            elsif Name = "divergence_between" then
               Seen := Seen + 1;
               Compare (Name, S.Divergence_Between (M (1), M (2)), G, Sd);
            elsif Name = "line_source_level" then
               Seen := Seen + 1;
               Compare (Name, S.Line_Source_Level (M (1), M (2)), G, Sd);
            elsif Name = "finite_line_source_level" then
               Seen := Seen + 1;
               Compare
                 (Name,
                  S.Finite_Line_Source_Level (M (1), M (2), M (3), M (4)),
                  G,
                  Sd);
               Check
                 (S.Finite_Line_Source_Level
                    (M (1), M (2), M (3), M (4)).Value
                  = S.Finite_Line_Source_Level
                      (X (1), X (2), X (3), X (4)).Value,
                  Name & " nominal bits");
            elsif Name = "fresnel_number" then
               Seen := Seen + 1;
               Compare_B (Name, B.Fresnel_Number (MB (1), MB (2)), G, Sd);
               Check
                 (B.Fresnel_Number (MB (1), MB (2)).Value
                  = B.Fresnel_Number (X (1), X (2)).Value,
                  Name & " nominal bits");
            end if;
         end;
      end loop;
      Check (Seen >= 15, "reference rows seen");
   end Reference;

   procedure Rules;
   procedure Rules is
      Zero : constant Long_Float := Long_Float'Value ("0.0");
      Inf  : constant Long_Float := 1.0 / Zero;
   begin
      --  Exact inputs give a zero std_dev.
      Check
        (S.Point_Source_Level (Exact (100.0), Exact (2.0), Exact (50.0))
           .Std_Dev
         = 0.0,
         "all exact");
      --  Plain literals still resolve without qualification.
      Check
        (S.Point_Source_Level (100.0, 2.0, 50.0).Kind = Success,
         "plain literals");
      --  Full gradient covariance sum with a correlation of 1.
      declare
         C : Matrix := Identity (2);
      begin
         C (1, 2) := 1.0;
         C (2, 1) := 1.0;
         declare
            A : constant Measured_Result :=
              S.Line_Source_Level ((100.0, 1.0), (50.0, 0.5), C);
         begin
            Check
              (Close
                 (A.Std_Dev,
                  abs (A.Gradient (1) * 1.0 + A.Gradient (2) * 0.5)),
               "correlated std_dev");
         end;
      end;
      for Bad in 1 .. 3 loop
         declare
            Sd  : constant Long_Float :=
              (if Bad = 1 then -1.0 elsif Bad = 2 then Inf else Inf - Inf);
            Res : constant Measured_Result :=
              S.Line_Source_Level ((100.0, Sd), (50.0, 0.5));
         begin
            Check
              (Res.Kind = Invalid_Input and then Res.Fault.Name = "std_dev",
               "invalid std_dev");
         end;
      end loop;
      --  A core error keeps its reason.
      Check
        (S.Line_Source_Level ((100.0, 0.1), (-1.0, 0.1)).Fault.Name
         = "distance",
         "core error");
      --  Near limit: 2 std_dev reach 0.
      declare
         Res : constant Measured_Result :=
           S.Line_Source_Level ((100.0, 0.1), (1.0, 0.8));
      begin
         Check (Res.Kind = Success, "near limit succeeds");
         Check
           (Image (Res.Remark) = "near_limit: distance", "near_limit note");
         Check
           (Image (S.Line_Source_Level ((100.0, 0.1), (50.0, 0.1)).Remark)
            = "",
            "no note");
      end;
      --  A failed result raises on reading a value.
      declare
         Res : constant Measured_Result :=
           S.Line_Source_Level ((100.0, 0.1), (-1.0, 0.1));
         X   : Long_Float;
      begin
         X := Res.Value;
         Check (X /= X, "failed result must raise");
      exception
         when Constraint_Error =>
            null;
      end;
   end Rules;
begin
   Reference;
   Rules;
   if Failures > 0 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   else
      Ada.Text_IO.Put_Line ("measured spreading: ok");
   end if;
end Measured_Spreading_Test;
