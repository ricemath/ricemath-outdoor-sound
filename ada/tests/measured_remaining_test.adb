with Ada.Command_Line;
with Ada.Text_IO;
with Fixtures;
with Ricemath_Outdoor_Sound;
with Ricemath_Outdoor_Sound.Absorption;
with Ricemath_Outdoor_Sound.Barrier;
with Ricemath_Outdoor_Sound.Budget;
with Ricemath_Outdoor_Sound.Ground;
with Ricemath_Outdoor_Sound.Reflection;
with Ricemath_Outdoor_Sound.Refraction;
with Ricemath_Outdoor_Sound.Spreading;

--  Checks the measured overloads of the absorption, barrier, budget, ground,
--  reflection and refraction functions that the first half did not cover,
--  against tests/data/uncertain_reference.tsv, the bits of the plain value,
--  and the correlated, seam and near-limit cases.
--  IEEE arithmetic and IO are outside SPARK proof.

procedure Measured_Remaining_Test with SPARK_Mode => Off is
   use Ricemath_Outdoor_Sound;
   package A is new Absorption (Long_Float, Double);
   package B is new Barrier (Long_Float, Double);
   package G is new Budget (Long_Float, Double);
   package T is new Ground (Long_Float, Double);
   package R is new Reflection (Long_Float, Double);
   package F is new Refraction (Long_Float, Double);
   Failures : Natural := 0;
   Seen     : Natural := 0;

   procedure Check (Ok : Boolean; Label : String);
   procedure Check (Ok : Boolean; Label : String) is
   begin
      if not Ok then
         Failures := Failures + 1;
         Ada.Text_IO.Put_Line ("FAIL: " & Label);
      end if;
   end Check;

   function Close (X, Y : Long_Float) return Boolean
   is (abs (X - Y) <= 1.0E-12 * (1.0 + abs Y));

   type Vec is array (Positive range <>) of Long_Float;
   function To_Vec (X : A.U.Real_Array) return Vec;
   function To_Vec (X : A.U.Real_Array) return Vec is
      Out_V : Vec (1 .. X'Length);
   begin
      for I in Out_V'Range loop
         Out_V (I) := X (X'First + I - 1);
      end loop;
      return Out_V;
   end To_Vec;
   function To_Vec (X : B.U.Real_Array) return Vec;
   function To_Vec (X : B.U.Real_Array) return Vec is
      Out_V : Vec (1 .. X'Length);
   begin
      for I in Out_V'Range loop
         Out_V (I) := X (X'First + I - 1);
      end loop;
      return Out_V;
   end To_Vec;
   function To_Vec (X : G.U.Real_Array) return Vec;
   function To_Vec (X : G.U.Real_Array) return Vec is
      Out_V : Vec (1 .. X'Length);
   begin
      for I in Out_V'Range loop
         Out_V (I) := X (X'First + I - 1);
      end loop;
      return Out_V;
   end To_Vec;
   function To_Vec (X : T.U.Real_Array) return Vec;
   function To_Vec (X : T.U.Real_Array) return Vec is
      Out_V : Vec (1 .. X'Length);
   begin
      for I in Out_V'Range loop
         Out_V (I) := X (X'First + I - 1);
      end loop;
      return Out_V;
   end To_Vec;
   function To_Vec (X : R.U.Real_Array) return Vec;
   function To_Vec (X : R.U.Real_Array) return Vec is
      Out_V : Vec (1 .. X'Length);
   begin
      for I in Out_V'Range loop
         Out_V (I) := X (X'First + I - 1);
      end loop;
      return Out_V;
   end To_Vec;
   function To_Vec (X : F.U.Real_Array) return Vec;
   function To_Vec (X : F.U.Real_Array) return Vec is
      Out_V : Vec (1 .. X'Length);
   begin
      for I in Out_V'Range loop
         Out_V (I) := X (X'First + I - 1);
      end loop;
      return Out_V;
   end To_Vec;

   procedure Compare
     (Name : String;
      Ok   : Boolean;
      Std  : Long_Float;
      Grad : Vec;
      Row  : Fixtures.Fields.Vector;
      Sd   : Long_Float);
   procedure Compare
     (Name : String;
      Ok   : Boolean;
      Std  : Long_Float;
      Grad : Vec;
      Row  : Fixtures.Fields.Vector;
      Sd   : Long_Float) is
   begin
      Seen := Seen + 1;
      Check (Ok, Name);
      if Ok then
         Check (Close (Std, Sd), Name & " std_dev");
         for I in Grad'Range loop
            Check
              (Close (Grad (I), Fixtures.Number (Row (I))),
               Name & " gradient" & Integer'Image (I));
         end loop;
      end if;
   end Compare;

   procedure Reference;
   procedure Reference is
      Tab      : constant Fixtures.Table :=
        Fixtures.Read ("tests/data/uncertain_reference.tsv");
      All_Rows : Fixtures.Rows.Vector;
   begin
      --  The reader takes the first data line as the column names (the
      --  header line is a comment), so that line is a row here.
      All_Rows.Append (Tab.Columns);
      for Line of Tab.Rows loop
         All_Rows.Append (Line);
      end loop;
      for Line of All_Rows loop
         declare
            Name : constant String := Line (1);
            V    : constant Fixtures.Fields.Vector :=
              Fixtures.Split (Line (2), ',');
            D    : constant Fixtures.Fields.Vector :=
              Fixtures.Split (Line (3), ',');
            Gr   : constant Fixtures.Fields.Vector :=
              Fixtures.Split (Line (4), ',');
            Sd   : constant Long_Float := Fixtures.Number (Line (5));
            function X (K : Positive) return Long_Float
            is (Fixtures.Number (V (K)));
            function S (K : Positive) return Long_Float
            is (Fixtures.Number (D (K)));
            function MA (K : Positive) return A.U.Measured
            is ((X (K), S (K)));
            function MB (K : Positive) return B.U.Measured
            is ((X (K), S (K)));
            function MG (K : Positive) return G.U.Measured
            is ((X (K), S (K)));
            function MT (K : Positive) return T.U.Measured
            is ((X (K), S (K)));
            function MR (K : Positive) return R.U.Measured
            is ((X (K), S (K)));
            function MF (K : Positive) return F.U.Measured
            is ((X (K), S (K)));
         begin
            if Name = "attenuation_coefficient" then
               declare
                  Res : constant A.U.Measured_Result :=
                    A.Attenuation_Coefficient (MA (1), MA (2), MA (3), MA (4));
               begin
                  Compare
                    (Name,
                     Res.Kind = Success,
                     Res.Std_Dev,
                     To_Vec (Res.Gradient),
                     Gr,
                     Sd);
                  Check
                    (Res.Value
                     = A.Attenuation_Coefficient (X (1), X (2), X (3), X (4))
                         .Value,
                     Name & " bits");
               end;
            elsif Name = "barrier_attenuation" then
               declare
                  Res : constant B.U.Measured_Result :=
                    B.Attenuation (MB (1), MB (2), MB (3), MB (4), MB (5));
               begin
                  Compare
                    (Name,
                     Res.Kind = Success,
                     Res.Std_Dev,
                     To_Vec (Res.Gradient),
                     Gr,
                     Sd);
                  Check
                    (Res.Value
                     = B.Attenuation (X (1), X (2), X (3), X (4), X (5)).Value,
                     Name & " bits");
               end;
            elsif Name = "barrier_path_difference" then
               declare
                  Res : constant B.U.Measured_Result :=
                    B.Path_Difference
                      (MB (1), MB (2), MB (3), MB (4), MB (5), MB (6));
               begin
                  Compare
                    (Name,
                     Res.Kind = Success,
                     Res.Std_Dev,
                     To_Vec (Res.Gradient),
                     Gr,
                     Sd);
                  Check
                    (Res.Value
                     = B.Path_Difference
                         ([X (1), X (2)], [X (3), X (4)], [X (5), X (6)])
                         .Value,
                     Name & " bits");
               end;
            elsif Name = "meteorological_correction" then
               declare
                  Res : constant G.U.Measured_Result :=
                    G.Meteorological_Correction
                      (MG (1), MG (2), MG (3), MG (4));
               begin
                  Compare
                    (Name,
                     Res.Kind = Success,
                     Res.Std_Dev,
                     To_Vec (Res.Gradient),
                     Gr,
                     Sd);
                  Check
                    (Res.Value
                     = G.Meteorological_Correction (X (1), X (2), X (3), X (4))
                         .Value,
                     Name & " bits");
               end;
            elsif Name = "ground_attenuation_alternative" then
               declare
                  Res : constant G.U.Measured_Result :=
                    G.Ground_Attenuation_Alternative (MG (1), MG (2));
               begin
                  Compare
                    (Name,
                     Res.Kind = Success,
                     Res.Std_Dev,
                     To_Vec (Res.Gradient),
                     Gr,
                     Sd);
                  Check
                    (Res.Value
                     = G.Ground_Attenuation_Alternative (X (1), X (2)).Value,
                     Name & " bits");
               end;
            elsif Name = "two_ray_excess_attenuation" then
               declare
                  Res : constant T.U.Measured_Result :=
                    T.Two_Ray_Excess_Attenuation
                      (MT (1), MT (2), MT (3), MT (4), MT (5), MT (6));
               begin
                  Compare
                    (Name,
                     Res.Kind = Success,
                     Res.Std_Dev,
                     To_Vec (Res.Gradient),
                     Gr,
                     Sd);
                  Check
                    (Res.Value
                     = T.Two_Ray_Excess_Attenuation
                         (X (1), X (2), X (3), X (4), (X (5), X (6)))
                         .Value,
                     Name & " bits");
               end;
            elsif Name = "ray_radius_of_curvature" then
               declare
                  Res : constant F.U.Measured_Result :=
                    F.Ray_Radius_Of_Curvature (MF (1), MF (2), MF (3));
               begin
                  Compare
                    (Name,
                     Res.Kind = Success,
                     Res.Std_Dev,
                     To_Vec (Res.Gradient),
                     Gr,
                     Sd);
                  Check
                    (Res.Value
                     = F.Ray_Radius_Of_Curvature (X (1), X (2), X (3)).Value,
                     Name & " bits");
               end;
            elsif Name = "ray_height" then
               declare
                  Res : constant F.U.Measured_Result :=
                    F.Ray_Height (MF (1), MF (2), MF (3), MF (4));
               begin
                  Compare
                    (Name,
                     Res.Kind = Success,
                     Res.Std_Dev,
                     To_Vec (Res.Gradient),
                     Gr,
                     Sd);
                  Check
                    (Res.Value
                     = F.Ray_Height (X (1), X (2), X (3), X (4)).Value,
                     Name & " bits");
               end;
            elsif Name = "shadow_zone_distance" then
               declare
                  Res : constant F.U.Measured_Result :=
                    F.Shadow_Zone_Distance (MF (1), MF (2), MF (3), MF (4));
               begin
                  Compare
                    (Name,
                     Res.Kind = Success,
                     Res.Std_Dev,
                     To_Vec (Res.Gradient),
                     Gr,
                     Sd);
                  Check
                    (Res.Value
                     = F.Shadow_Zone_Distance (X (1), X (2), X (3), X (4))
                         .Value,
                     Name & " bits");
               end;
            elsif Name = "delany_bazley_impedance.re"
              or else Name = "delany_bazley_impedance.im"
            then
               declare
                  Res : constant R.U.Complex_Measured_Result :=
                    R.Delany_Bazley_Impedance (MR (1), MR (2));
                  Re  : constant Boolean := Name (Name'Last) = 'e';
               begin
                  Check (Res.Kind = Success, Name);
                  if Res.Kind = Success then
                     if Re then
                        Compare
                          (Name,
                           True,
                           Res.Re.Std_Dev,
                           To_Vec (Res.Re.Gradient),
                           Gr,
                           Sd);
                        Check
                          (Res.Re.Value
                           = R.Delany_Bazley_Impedance (X (1), X (2)).Value.Re,
                           Name & " bits");
                     else
                        Compare
                          (Name,
                           True,
                           Res.Im.Std_Dev,
                           To_Vec (Res.Im.Gradient),
                           Gr,
                           Sd);
                        Check
                          (Res.Im.Value
                           = R.Delany_Bazley_Impedance (X (1), X (2)).Value.Im,
                           Name & " bits");
                     end if;
                  end if;
               end;
            elsif Name = "plane_wave_reflection_coefficient.re"
              or else Name = "plane_wave_reflection_coefficient.im"
            then
               declare
                  Res   : constant R.U.Complex_Measured_Result :=
                    R.Plane_Wave_Reflection_Coefficient
                      (MR (1), MR (2), MR (3));
                  Plain : constant Double.Complex_Result :=
                    R.Plane_Wave_Reflection_Coefficient
                      ((X (1), X (2)), X (3));
                  Re    : constant Boolean := Name (Name'Last) = 'e';
               begin
                  Check (Res.Kind = Success, Name);
                  if Res.Kind = Success then
                     if Re then
                        Compare
                          (Name,
                           True,
                           Res.Re.Std_Dev,
                           To_Vec (Res.Re.Gradient),
                           Gr,
                           Sd);
                        Check (Res.Re.Value = Plain.Value.Re, Name & " bits");
                     else
                        Compare
                          (Name,
                           True,
                           Res.Im.Std_Dev,
                           To_Vec (Res.Im.Gradient),
                           Gr,
                           Sd);
                        Check (Res.Im.Value = Plain.Value.Im, Name & " bits");
                     end if;
                  end if;
               end;
            end if;
         end;
      end loop;
      Check (Seen >= 37, "reference rows seen:" & Natural'Image (Seen));
   end Reference;

   procedure Cases;
   procedure Cases is
   begin
      --  Correlated: full correlation of two heights.
      declare
         function Corr return T.U.Matrix;
         function Corr return T.U.Matrix is
            C : T.U.Matrix := T.U.Identity (6);
         begin
            C (1, 2) := 1.0;
            C (2, 1) := 1.0;
            return C;
         end Corr;
         Res : constant T.U.Measured_Result :=
           T.Two_Ray_Excess_Attenuation
             ((2.0, 0.1),
              (1.0, 0.1),
              (50.0, 0.5),
              (3.0, 0.0),
              (0.5, 0.05),
              (-0.2, 0.05),
              Corr);
      begin
         Check (Res.Kind = Success, "correlated succeeds");
         declare
            Lin  : constant Long_Float :=
              abs (Res.Gradient (1) * 0.1 + Res.Gradient (2) * 0.1);
            Rest : constant Long_Float :=
              (Res.Gradient (3) * 0.5)
              **2
              + (Res.Gradient (5) * 0.05)**2
              + (Res.Gradient (6) * 0.05)**2;
         begin
            Check
              (Close (Res.Std_Dev**2, Lin**2 + Rest), "correlated std_dev");
         end;
      end;
      --  Seam: distance = 10 (hs + hr) is a corner; the note names the input
      --  that moves the distance limit most.
      declare
         Res : constant G.U.Measured_Result :=
           G.Meteorological_Correction
             ((2.0, 0.0), (2.0, 0.1), (1.5, 0.1), (35.0, 1.0));
      begin
         Check (Res.Kind = Success, "seam succeeds");
         Check
           (G.U.Image (Res.Remark) = "near_limit: source_height", "seam note");
         Check
           (Res.Value
            = G.Meteorological_Correction (2.0, 2.0, 1.5, 35.0).Value,
            "seam bits");
      end;
      --  Near limit: the gradient is within 2 std_dev of 0.
      declare
         Res : constant F.U.Measured_Result :=
           F.Ray_Radius_Of_Curvature
             ((340.0, 1.0), (0.001, 0.01), (0.1, 0.01));
      begin
         Check (Res.Kind = Success, "near limit succeeds");
         Check (F.U.Near_Limit (Res.Remark), "near_limit warning");
      end;
      --  Unavailable: a height of 0 with a std_dev has an infinite slope.
      declare
         Res : constant F.U.Measured_Result :=
           F.Shadow_Zone_Distance
             ((0.0, 0.1), (1.5, 0.1), (340.0, 2.0), (-0.1, 0.01));
      begin
         Check (Res.Kind = No_Value, "unavailable at height 0");
      end;
      --  Plain errors keep their reason.
      Check
        (G.Ground_Attenuation_Alternative ((-1.0, 0.1), (10.0, 0.1)).Fault.Name
         = "mean_height",
         "core error");
   end Cases;
   --  Spreading overloads against the reference data.
   procedure Spreading_Part with SPARK_Mode => Off is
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
                    (S.Finite_Line_Source_Level (M (1), M (2), M (3), M (4)).Value
                     = S.Finite_Line_Source_Level (X (1), X (2), X (3), X (4))
                         .Value,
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
   end Spreading_Part;
begin
   Spreading_Part;
   Reference;
   Cases;
   if Failures > 0 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   else
      Ada.Text_IO.Put_Line ("measured remaining: ok");
   end if;
end Measured_Remaining_Test;
