with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Ground is
   package H is new Float_Helpers (Real);
   subtype Result is API.Result;
   function Invalid (Name, Reason : String) return Result
   is (Invalid_Input,
       Name'Length,
       Reason'Length,
       (Invalid_Input, Name'Length, Reason'Length, Reason, Name));
   type Check_Kind is (Finite, Positive, Non_Negative);
   function Check (Name : String; X : Real; Rule : Check_Kind) return Result
   is (if not H.Is_Finite (X)
       then Invalid (Name, "must be finite")
       elsif Rule = Positive and then X <= 0.0
       then Invalid (Name, "must be greater than 0")
       elsif Rule = Non_Negative and then X < 0.0
       then Invalid (Name, "must be at least 0")
       else (Success, 0, 0, 0.0));
   function First (Left, Right : Result) return Result
   is (if Left.Kind /= Success then Left else Right);
   Reason  : constant String := "the result is not a finite value of the type";
   Missing : constant Status := (No_Value, 0, Reason'Length, Reason);
   function Value (Y : Real) return Result
   is (if H.Is_Finite (Y)
       then (Success, 0, 0, Y)
       else (No_Value, 0, Missing.Reason_Length, Missing));
   function Heights (Hs, Hr, D : Real) return Result
   is (First
         (Check ("source_height", Hs, Non_Negative),
          First
            (Check ("receiver_height", Hr, Non_Negative),
             Check ("distance", D, Positive))));
   function Geometry (Hs, Hr, D : Real; Angle : Boolean) return Result;
   function Geometry (Hs, Hr, D : Real; Angle : Boolean) return Result is
      Fault : constant Result := Heights (Hs, Hr, D);
      Sum   : Real;
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      Sum := Hs + Hr;
      return
        Value
          ((if Angle
            then Sum / H.Hypot (D, Sum)
            else
              (4.0 * Hs) * (Hr / (H.Hypot (D, Hs - Hr) + H.Hypot (D, Sum)))));
   end Geometry;
   function Path_Length_Difference
     (Source_Height, Receiver_Height, Distance : Real) return Result
   is (Geometry (Source_Height, Receiver_Height, Distance, False));
   function Specular_Cos_Angle
     (Source_Height, Receiver_Height, Distance : Real) return Result
   is (Geometry (Source_Height, Receiver_Height, Distance, True));
   function Two_Ray_Excess_Attenuation
     (Source_Height, Receiver_Height, Distance, Wavenumber : Real;
      Reflection                                           : API.Complex)
      return Result
   is
      Fault                                            : constant Result :=
        First
          (Heights (Source_Height, Receiver_Height, Distance),
           First
             (Check ("wavenumber", Wavenumber, Positive),
              First
                (Check ("reflection", Reflection.Re, Finite),
                 Check ("reflection", Reflection.Im, Finite))));
      R1, R2, Path_Delta, Rho, Phi, C, S, Wr, Wi, U, M : Real;
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      R1 := H.Hypot (Distance, Source_Height - Receiver_Height);
      R2 := H.Hypot (Distance, Source_Height + Receiver_Height);
      Path_Delta := (4.0 * Source_Height) * (Receiver_Height / (R1 + R2));
      Rho := R1 / R2;
      Phi := Wavenumber * Path_Delta;
      C := H.Cos (Phi);
      S := H.Sin (Phi);
      Wr := Rho * (Reflection.Re * C + Reflection.Im * S);
      Wi := Rho * (Reflection.Im * C - Reflection.Re * S);
      U := 2.0 * Wr + (Wr * Wr + Wi * Wi);
      if U > -0.5 then
         return Value (-(10.0 / H.Ln_10) * H.Ln_1p (U));
      end if;
      M := (1.0 + Wr) * (1.0 + Wr) + Wi * Wi;
      return Value (-10.0 * H.Log10 (M));
   end Two_Ray_Excess_Attenuation;

   function Path_Length_Difference
     (Source_Height, Receiver_Height, Distance : U.Measured;
      Correlation                              : U.Matrix := U.Identity (3))
      return U.Measured_Result
   is
      Hs : constant Real := Source_Height.Value;
      Hr : constant Real := Receiver_Height.Value;
      D  : constant Real := Distance.Value;
      A  : constant Real := Hs - Hr;
      B  : constant Real := Hs + Hr;
      R1 : constant Real := H.Hypot (D, A);
      R2 : constant Real := H.Hypot (D, B);
      S  : constant Real := R1 + R2;
      K  : constant Real := 4.0 * Hs * Hr / (S * S);
   begin
      return
        U.Propagate
          (Path_Length_Difference (Hs, Hr, D),
           [Source_Height, Receiver_Height, Distance],
           "source_height,receiver_height,distance",
           [4.0 * Hr / S - K * (A / R1 + B / R2),
            4.0 * Hs / S - K * (-A / R1 + B / R2),
            -K * D * (1.0 / R1 + 1.0 / R2)],
           [2.0, 2.0, 1.0],
           Correlation);
   end Path_Length_Difference;

   function Specular_Cos_Angle
     (Source_Height, Receiver_Height, Distance : U.Measured;
      Correlation                              : U.Matrix := U.Identity (3))
      return U.Measured_Result
   is
      Sum : constant Real := Source_Height.Value + Receiver_Height.Value;
      D   : constant Real := Distance.Value;
      R   : constant Real := H.Hypot (D, Sum);
      R3  : constant Real := R * R * R;
   begin
      return
        U.Propagate
          (Specular_Cos_Angle (Source_Height.Value, Receiver_Height.Value, D),
           [Source_Height, Receiver_Height, Distance],
           "source_height,receiver_height,distance",
           [D * D / R3, D * D / R3, -Sum * D / R3],
           [2.0, 2.0, 1.0],
           Correlation);
   end Specular_Cos_Angle;

   --  The derivative of the excess attenuation along the unit tangent of
   --  input K; V holds the six values.
   function Two_Ray_Dual (V : U.Real_Array; K : Natural) return Real;
   function Two_Ray_Dual (V : U.Real_Array; K : Natural) return Real is
      Hs    : constant Real := V (1);
      Hr    : constant Real := V (2);
      D     : constant Real := V (3);
      Wn    : constant Real := V (4);
      Qr    : constant Real := V (5);
      Qi    : constant Real := V (6);
      Dhs   : constant Real := (if K = 1 then 1.0 else 0.0);
      Dhr   : constant Real := (if K = 2 then 1.0 else 0.0);
      Dd    : constant Real := (if K = 3 then 1.0 else 0.0);
      Dk    : constant Real := (if K = 4 then 1.0 else 0.0);
      Dqr   : constant Real := (if K = 5 then 1.0 else 0.0);
      Dqi   : constant Real := (if K = 6 then 1.0 else 0.0);
      A     : constant Real := Hs - Hr;
      B     : constant Real := Hs + Hr;
      R1    : constant Real := H.Hypot (D, A);
      R2    : constant Real := H.Hypot (D, B);
      Dr1   : constant Real := (A * (Dhs - Dhr) + D * Dd) / R1;
      Dr2   : constant Real := (B * (Dhs + Dhr) + D * Dd) / R2;
      Rho   : constant Real := R1 / R2;
      Drho  : constant Real := (Dr1 - Rho * Dr2) / R2;
      Dlt   : constant Real := 4.0 * Hs * (Hr / (R1 + R2));
      Phi   : constant Real := Wn * Dlt;
      Slope : constant Real := Dlt * Dk + Wn * (Dr2 - Dr1);
      C     : constant Real := H.Cos (Phi);
      S     : constant Real := H.Sin (Phi);
      Aa    : constant Real := Qr * C + Qi * S;
      Bb    : constant Real := Qi * C - Qr * S;
      Daa   : constant Real := C * Dqr + S * Dqi + Bb * Slope;
      Dbb   : constant Real := C * Dqi - S * Dqr - Aa * Slope;
      Wr    : constant Real := Rho * Aa;
      Wi    : constant Real := Rho * Bb;
      Dwr   : constant Real := Drho * Aa + Rho * Daa;
      Dwi   : constant Real := Drho * Bb + Rho * Dbb;
      M     : constant Real := (1.0 + Wr) * (1.0 + Wr) + Wi * Wi;
   begin
      return -(10.0 / H.Ln_10) * (2.0 * (1.0 + Wr) * Dwr + 2.0 * Wi * Dwi) / M;
   end Two_Ray_Dual;

   function Two_Ray_Excess_Attenuation
     (Source_Height, Receiver_Height, Distance, Wavenumber : U.Measured;
      Reflection_Re, Reflection_Im                         : U.Measured;
      Correlation                                          : U.Matrix :=
        U.Identity (6)) return U.Measured_Result
   is
      Plain  : constant Result :=
        Two_Ray_Excess_Attenuation
          (Source_Height.Value,
           Receiver_Height.Value,
           Distance.Value,
           Wavenumber.Value,
           (Reflection_Re.Value, Reflection_Im.Value));
      Inputs : constant U.Measured_Array :=
        [Source_Height,
         Receiver_Height,
         Distance,
         Wavenumber,
         Reflection_Re,
         Reflection_Im];
      Names  : constant String :=
        "source_height,receiver_height,distance,wavenumber,"
        & "reflection_re,reflection_im";
      Limits : constant U.Real_Array := [2.0, 2.0, 1.0, 1.0, 0.0, 0.0];
      Grad   : U.Real_Array (1 .. 6) := [others => 0.0];
   begin
      if Plain.Kind = Success
        and then Correlation'Length (1) = 6
        and then Correlation'Length (2) = 6
      then
         declare
            V : constant U.Real_Array :=
              [Source_Height.Value,
               Receiver_Height.Value,
               Distance.Value,
               Wavenumber.Value,
               Reflection_Re.Value,
               Reflection_Im.Value];
         begin
            for K in 1 .. 6 loop
               Grad (K) := Two_Ray_Dual (V, K);
            end loop;
         end;
      end if;
      return U.Propagate (Plain, Inputs, Names, Grad, Limits, Correlation);
   end Two_Ray_Excess_Attenuation;
end Ricemath_Outdoor_Sound.Ground;
