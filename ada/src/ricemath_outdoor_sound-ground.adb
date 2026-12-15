with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Ground is
   package H is new Float_Helpers (Real);
   subtype Result is API.Result;
   Good    : constant Result := (Success, 0, 0, 0.0);
   function Invalid (Name, Reason : String) return Result
   is (Invalid_Input,
       Name'Length,
       Reason'Length,
       (Invalid_Input, Name'Length, Reason'Length, Reason, Name));
   type Check_Kind is (Finite, Positive, Non_Negative);
   function Check (Name : String; X : Real; Rule : Check_Kind) return Result;
   function Check (Name : String; X : Real; Rule : Check_Kind) return Result is
      Reason : constant String :=
        (if not H.Is_Finite (X)
         then "must be finite"
         elsif Rule = Positive and then X <= 0.0
         then "must be greater than 0"
         elsif Rule = Non_Negative and then X < 0.0
         then "must be at least 0"
         else "");
   begin
      return (if Reason'Length = 0 then Good else Invalid (Name, Reason));
   end Check;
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
   function Path_Excess (Hs, Hr, D : Real) return Real;
   function Path_Excess (Hs, Hr, D : Real) return Real is
      R1 : constant Real := H.Hypot (D, Hs - Hr);
      R2 : constant Real := H.Hypot (D, Hs + Hr);
   begin
      return (4.0 * Hs) * (Hr / (R1 + R2));
   end Path_Excess;
   function Path_Length_Difference
     (Source_Height, Receiver_Height, Distance : Real) return Result
   is
      Fault : constant Result :=
        Heights (Source_Height, Receiver_Height, Distance);
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      return Value (Path_Excess (Source_Height, Receiver_Height, Distance));
   end Path_Length_Difference;
   function Specular_Cos_Angle
     (Source_Height, Receiver_Height, Distance : Real) return Result
   is
      Fault : constant Result :=
        Heights (Source_Height, Receiver_Height, Distance);
      Sum   : Real;
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      Sum := Source_Height + Receiver_Height;
      return Value (Sum / H.Hypot (Distance, Sum));
   end Specular_Cos_Angle;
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
end Ricemath_Outdoor_Sound.Ground;
