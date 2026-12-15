with Ada.Characters.Handling;
with AUnit.Assertions;
with Fixtures;
with Ricemath_Outdoor_Sound.Ground;
with Ricemath_Outdoor_Sound.Reflection;
with Ricemath_Outdoor_Sound.Float_Helpers;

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
               return (Invalid_Input, Z.Name_Length, Z.Reason_Length, Z.Fault);
            end if;
            return (No_Value, 0, Z.Reason_Length, Z.Fault);
         end if;
         return
           (Success,
            0,
            0,
            (if Variant = "re" then Z.Value.Re else Z.Value.Im));
      end Part;
      function Evaluate (Op : Operation; Row : Fixtures.Row) return API.Result;
      function Evaluate (Op : Operation; Row : Fixtures.Row) return API.Result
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
           G.Two_Ray_Excess_Attenuation (2.0, 1.0, 50.0, K, (1.0, 0.0)).Value;
         Far       : constant Real :=
           G.Specular_Cos_Angle (2.0, 1.0, 1.0E8).Value;
      begin
         for D of Distances loop
            Assert
              (abs G.Two_Ray_Excess_Attenuation (2.0, 1.0, D, 3.0, (0.0, 0.0))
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
         Cosines : constant API.Real_Array := [-0.1, 1.5, H.Nan, H.Infinity];
      begin
         Invalid
           (G.Path_Length_Difference (-1.0, H.Nan, 0.0), "source_height");
         Invalid (G.Specular_Cos_Angle (-1.0, 1.0, 50.0), "source_height");
         Invalid
           (G.Two_Ray_Excess_Attenuation (-1.0, 1.0, 50.0, 0.0, (H.Nan, 0.0)),
            "source_height");
         Invalid
           (G.Two_Ray_Excess_Attenuation (2.0, 1.0, 50.0, 0.0, (H.Nan, 0.0)),
            "wavenumber");
         for C of Cosines loop
            Invalid
              (Part
                 (F.Plane_Wave_Reflection_Coefficient ((1.0, 0.0), C), "re"),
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
           (Counts = [18, 18, 71, 44, 88] and then Errors = [10, 10, 11, 8, 8],
            "all rows replayed");
         Reflection_Properties;
         Ground_Properties;
         Error_Order;
         return
           Long_Float
             (G.Two_Ray_Excess_Attenuation (2.0, 1.0, 50.0, 3.0, (-0.8, 0.1))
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
         Z64 := F64.Delany_Bazley_Impedance (Long_Float (Hz), 20_000.0).Value;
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
