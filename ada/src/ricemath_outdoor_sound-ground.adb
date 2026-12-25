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
          (Specular_Cos_Angle
             (Source_Height.Value, Receiver_Height.Value, D),
           [Source_Height, Receiver_Height, Distance],
           "source_height,receiver_height,distance",
           [D * D / R3, D * D / R3, -Sum * D / R3],
           [2.0, 2.0, 1.0],
           Correlation);
   end Specular_Cos_Angle;
end Ricemath_Outdoor_Sound.Ground;
