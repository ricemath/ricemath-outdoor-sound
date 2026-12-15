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

--  IEEE arithmetic and fixture IO are outside SPARK proof.

procedure Ada_Tests with SPARK_Mode => Off is
   package Ground_Reflection_Tests is
      procedure Run (Test : in out AUnit.Test_Fixtures.Test_Fixture'Class);
   end Ground_Reflection_Tests;
   package body Ground_Reflection_Tests is
      use AUnit.Assertions;
      use Ricemath_Outdoor_Sound;
      generic
         type Real is digits <>;
         with package API is new Numerics (Real);
         File : String;
      package Checks is
         function Run return Long_Float;
      end Checks;
      package body Checks is
         package G is new Ground (Real, API);
         package F is new Reflection (Real, API);
         package H is new Float_Helpers (Real);
         package R is new Fixtures.Replays (Real, API);
         type Operation is
           (Path_Length_Difference,
            Specular_Cos_Angle,
            Two_Ray_Excess_Attenuation,
            Delany_Bazley_Impedance,
            Plane_Wave_Reflection_Coefficient);
         type Counts_Array is array (Operation) of Natural;
         Counts, Errors : Counts_Array := [others => 0];
         T              : constant Fixtures.Table :=
           Fixtures.Read ("tests/fixtures/" & File);
         function Part
           (Z : API.Complex_Result; Variant : String) return API.Result;
         function Part
           (Z : API.Complex_Result; Variant : String) return API.Result is
         begin
            if Z.Kind /= Success then
               if Z.Kind = Invalid_Input then
                  return
                    (Invalid_Input, Z.Name_Length, Z.Reason_Length, Z.Fault);
               end if;
               return (No_Value, 0, Z.Reason_Length, Z.Fault);
            end if;
            return
              (Success,
               0,
               0,
               (if Variant = "re" then Z.Value.Re else Z.Value.Im));
         end Part;
         function Evaluate
           (Op : Operation; Row : Fixtures.Row) return API.Result;
         function Evaluate
           (Op : Operation; Row : Fixtures.Row) return API.Result
         is
            Args : constant Fixtures.Fields.Vector :=
              Fixtures.Split (Row.Element (T.Column ("args")), ';');
            function V (I : Positive) return Real
            is (Real (Fixtures.Number (Args.Element (I))));
         begin
            case Op is
               when Path_Length_Difference            =>
                  return G.Path_Length_Difference (V (1), V (2), V (3));

               when Specular_Cos_Angle                =>
                  return G.Specular_Cos_Angle (V (1), V (2), V (3));

               when Two_Ray_Excess_Attenuation        =>
                  return
                    G.Two_Ray_Excess_Attenuation
                      (V (1), V (2), V (3), V (4), (V (5), V (6)));

               when Delany_Bazley_Impedance           =>
                  return
                    Part
                      (F.Delany_Bazley_Impedance (V (1), V (2)),
                       Row.Element (T.Column ("variant")));

               when Plane_Wave_Reflection_Coefficient =>
                  return
                    Part
                      (F.Plane_Wave_Reflection_Coefficient
                         ((V (1), V (2)), V (3)),
                       Row.Element (T.Column ("variant")));
            end case;
         end Evaluate;
         procedure Reflection_Properties;
         procedure Reflection_Properties is
            Last        : API.Complex :=
              F.Delany_Bazley_Impedance (10.0, 20_000.0).Value;
            Frequencies : constant API.Real_Array :=
              [100.0, 1000.0, 1.0E4, 1.0E6, 1.0E9];
            Cosines     : constant API.Real_Array := [0.0, 0.01, 0.5, 1.0];
            Z, Q        : API.Complex;
         begin
            for Hz of Frequencies loop
               Z := F.Delany_Bazley_Impedance (Hz, 20_000.0).Value;
               Assert
                 (Z.Re < Last.Re
                  and then Z.Re >= 1.0
                  and then Z.Im > Last.Im
                  and then Z.Im < 0.0,
                  "air trend");
               Last := Z;
            end loop;
            Assert
              (abs (Last.Re - 1.0) < 1.0E-4 and then abs Last.Im < 1.0E-4,
               "air limit");
            for I in 0 .. 19 loop
               Z := (Real (I) / 4.0, Real (I) - 10.0);
               for C of Cosines loop
                  Q := F.Plane_Wave_Reflection_Coefficient (Z, C).Value;
                  Assert
                    (H.Hypot (Q.Re, Q.Im) <= 1.0 + 4.0 * H.Epsilon,
                     "passive surface");
               end loop;
            end loop;
            for I in 0 .. 2 loop
               Z :=
                 (case I is
                    when 0      => (0.0, 0.0),
                    when 1      => (2.0, -3.0),
                    when others => (1.0E6, 1.0E6));
               Q := F.Plane_Wave_Reflection_Coefficient (Z, 0.0).Value;
               Assert
                 (abs (Q.Re + 1.0) <= 0.0 and then abs Q.Im <= 0.0, "grazing");
            end loop;
            Q := F.Plane_Wave_Reflection_Coefficient ((1.0, 0.0), 1.0).Value;
            Assert (abs Q.Re + abs Q.Im <= 0.0, "matched incidence");
         end Reflection_Properties;
         procedure Ground_Properties;
         procedure Ground_Properties is
            Distances : constant API.Real_Array := [1.0, 50.0, 1.0E8];
            R1        : constant Real := H.Hypot (50.0, 1.0);
            R2        : constant Real := H.Hypot (50.0, 3.0);
            K         : constant Real := 2.0 * H.Pi / (R2 - R1);
            Y         : constant Real :=
              G.Two_Ray_Excess_Attenuation (2.0, 1.0, 50.0, K, (1.0, 0.0))
                .Value;
            Far       : constant Real :=
              G.Specular_Cos_Angle (2.0, 1.0, 1.0E8).Value;
         begin
            for D of Distances loop
               Assert
                 (abs G.Two_Ray_Excess_Attenuation
                        (2.0, 1.0, D, 3.0, (0.0, 0.0))
                        .Value
                  <= 0.0,
                  "free field");
            end loop;
            Assert
              (abs (Y + 20.0 * H.Log10 (1.0 + R1 / R2)) <= 32.0 * H.Epsilon,
               "constructive phase");
            Assert
              (abs (G.Path_Length_Difference (2.0, 1.0, 1.0E4).Value
                    / (4.0 / 1.0E4)
                    - 1.0)
               <= 1.0E-6,
               "far path");
            Assert
              (Far > 0.0
               and then Far < G.Specular_Cos_Angle (2.0, 1.0, 1.0).Value
               and then abs (Far - H.From_F64 (3.0E-8)) <= H.Epsilon,
               "far angle");
            Assert
              (abs G.Path_Length_Difference (0.0, 1.0, 50.0).Value <= 0.0
               and then abs G.Specular_Cos_Angle (0.0, 0.0, 50.0).Value <= 0.0,
               "ground heights");
            Assert
              (G.Two_Ray_Excess_Attenuation (2.0, 1.0, 1.0E8, 3.0, (-1.0, 0.0))
                 .Value
               > 100.0,
               "deep minimum");
            Assert
              (G.Two_Ray_Excess_Attenuation (0.0, 1.0, 50.0, 3.0, (-1.0, 0.0))
                 .Kind
               = No_Value,
               "exact null");
         end Ground_Properties;
         procedure Error_Order;
         procedure Error_Order is
            procedure Invalid (Got : API.Result; Name : String);
            procedure Invalid (Got : API.Result; Name : String) is
            begin
               Assert
                 (Got.Kind = Invalid_Input and then Got.Fault.Name = Name,
                  "error order " & Name);
            end Invalid;
            Cosines : constant API.Real_Array :=
              [-0.1, 1.5, H.Nan, H.Infinity];
         begin
            Invalid
              (G.Path_Length_Difference (-1.0, H.Nan, 0.0), "source_height");
            Invalid (G.Specular_Cos_Angle (-1.0, 1.0, 50.0), "source_height");
            Invalid
              (G.Two_Ray_Excess_Attenuation
                 (-1.0, 1.0, 50.0, 0.0, (H.Nan, 0.0)),
               "source_height");
            Invalid
              (G.Two_Ray_Excess_Attenuation
                 (2.0, 1.0, 50.0, 0.0, (H.Nan, 0.0)),
               "wavenumber");
            for C of Cosines loop
               Invalid
                 (Part
                    (F.Plane_Wave_Reflection_Coefficient ((1.0, 0.0), C),
                     "re"),
                  "cos_angle");
            end loop;
            for I in 0 .. 2 loop
               declare
                  Z : constant API.Complex :=
                    (case I is
                       when 0      => (-1.0, 0.0),
                       when 1      => (H.Nan, 0.0),
                       when others => (1.0, H.Infinity));
               begin
                  Invalid
                    (Part (F.Plane_Wave_Reflection_Coefficient (Z, 1.5), "re"),
                     "impedance");
               end;
            end loop;
            Invalid
              (Part (F.Delany_Bazley_Impedance (0.0, 0.0), "re"), "frequency");
            Invalid
              (Part (F.Delany_Bazley_Impedance (1.0, 0.0), "re"),
               "flow_resistivity");
         end Error_Order;
         function Run return Long_Float is
         begin
            for Op in Operation loop
               for Row of T.Rows loop
                  if Row.Element (T.Column ("function"))
                    = Ada.Characters.Handling.To_Lower (Operation'Image (Op))
                  then
                     Counts (Op) := Counts (Op) + 1;
                     if Row.Element (T.Column ("error")) /= "-" then
                        Errors (Op) := Errors (Op) + 1;
                     end if;
                     Assert
                       (R.Matches (T, Row, Evaluate (Op, Row)),
                        Operation'Image (Op)
                        & " "
                        & Row.Element (T.Column ("args")));
                  end if;
               end loop;
            end loop;
            Assert
              (Counts = [18, 18, 71, 44, 88]
               and then Errors = [10, 10, 11, 8, 8],
               "all rows replayed");
            Reflection_Properties;
            Ground_Properties;
            Error_Order;
            return
              Long_Float
                (G.Two_Ray_Excess_Attenuation
                   (2.0, 1.0, 50.0, 3.0, (-0.8, 0.1))
                   .Value);
         end Run;
      end Checks;
      procedure Run (Test : in out AUnit.Test_Fixtures.Test_Fixture'Class) is
         pragma Unreferenced (Test);
         package Single_Check is new Checks (Float, Single, "values_f32.tsv");
         package Double_Check is new Checks (Long_Float, Double, "values.tsv");
         package F32 is new Reflection (Float, Single);
         package F64 is new Reflection (Long_Float, Double);
         Frequencies : constant Single.Real_Array :=
           [20.0, 100.0, 1000.0, 20_000.0];
         Cosines     : constant Single.Real_Array := [0.01, 0.5, 1.0];
         Z32, R32    : Single.Complex;
         Z64, R64    : Double.Complex;
         procedure Near (X : Float; Y : Long_Float);
         procedure Near (X : Float; Y : Long_Float) is
         begin
            Assert
              (abs (Long_Float (X) / Y - 1.0) < 1.0E-5,
               "reflection precision agreement");
         end Near;
         S           : constant Long_Float := Single_Check.Run;
         D           : constant Long_Float := Double_Check.Run;
      begin
         Assert (abs (S - D) <= 1.0E-3, "ground precision agreement");
         for Hz of Frequencies loop
            Z32 := F32.Delany_Bazley_Impedance (Hz, 20_000.0).Value;
            Z64 :=
              F64.Delany_Bazley_Impedance (Long_Float (Hz), 20_000.0).Value;
            Near (Z32.Re, Z64.Re);
            Near (Z32.Im, Z64.Im);
            for C of Cosines loop
               R32 := F32.Plane_Wave_Reflection_Coefficient (Z32, C).Value;
               R64 :=
                 F64.Plane_Wave_Reflection_Coefficient (Z64, Long_Float (C))
                   .Value;
               Near (R32.Re, R64.Re);
               Near (R32.Im, R64.Im);
            end loop;
         end loop;
      end Run;
   end Ground_Reflection_Tests;
   package API_Tests is
      type Fixture is new AUnit.Test_Fixtures.Test_Fixture with null record;
      procedure Check_API (Test : in out Fixture);
      procedure Check_Ground_Reflection (Test : in out Fixture);
      procedure Check_Reader (Test : in out Fixture);
      procedure Check_Absorption (Test : in out Fixture);
      procedure Check_Barrier_Budget (Test : in out Fixture);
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
         subtype Result is API.Result;
         T     : constant Fixtures.Table :=
           Fixtures.Read ("tests/fixtures/" & File);
         Count : Natural := 0;
         function Evaluate (Name : String; Args : String) return Result;
         function Evaluate (Name : String; Args : String) return Result is
            F : constant Fixtures.Fields.Vector :=
              (if Args = "-"
               then Fixtures.Fields.Empty_Vector
               else Fixtures.Split (Args, ';'));
            N : constant Natural := Natural (F.Length);
            function V (I : Positive) return Real
            is (Real (Fixtures.Number (F.Element (I))));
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
            if Name = "barrier_path_difference" then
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
               then
                  Count := Count + 1;
                  Assert
                    (R.Matches (T, Row, Evaluate (Name, Args)),
                     File & ": " & Name & " " & Args);
               end if;
            end;
         end loop;
         Assert (Count = Want or else Want = 0, "barrier budget row count");
         return Count;
      end Barrier_Budget_Replay;
      procedure Check_Barrier_Budget (Test : in out Fixture) is
         pragma Unreferenced (Test);
         function Replay32 is new Barrier_Budget_Replay (Float, Single);
         function Replay64 is new Barrier_Budget_Replay (Long_Float, Double);
         Rows64 : constant Natural := Replay64 ("values.tsv", 171);
         Rows32 : constant Natural := Replay32 ("values_f32.tsv", 0);
         package B is new Barrier (Long_Float, Double);
         package U is new Budget (Long_Float, Double);
         Empty  : constant Double.Real_Array (1 .. 0) := [];
         function Bad (Got : Double.Result; Name : String) return Boolean
         is (Got.Kind = Invalid_Input and then Got.Fault.Name = Name);
      begin
         Assert (Rows32 > 0 and then Rows64 = 171, "rows replayed");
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
      begin
         Ground_Reflection_Tests.Run (Test);
      end Check_Ground_Reflection;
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
           ("Given barrier and budget fixtures, when replayed, then they pass",
            API_Tests.Check_Barrier_Budget'Access));
      Tests.Add_Test
        (Caller.Create
           ("Given ground rows, when replayed, then both types pass",
            API_Tests.Check_Ground_Reflection'Access));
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
