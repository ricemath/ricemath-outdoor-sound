with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Reflection is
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
   function Pair (Re, Im : Real) return API.Complex_Result;
   function Pair (Re, Im : Real) return API.Complex_Result is
      A     : constant Result := Value (Re);
      B     : constant Result := Value (Im);
      Fault : constant Result := First (A, B);
   begin
      if Fault.Kind /= Success then
         if Fault.Kind = Invalid_Input then
            return
              (Invalid_Input,
               Fault.Name_Length,
               Fault.Reason_Length,
               Fault.Fault);
         end if;
         return (No_Value, 0, Fault.Reason_Length, Fault.Fault);
      end if;
      return (Success, 0, 0, (Re, Im));
   end Pair;
   function Delany_Bazley_Impedance
     (Frequency, Flow_Resistivity : Real) return API.Complex_Result
   is
      Fault     : constant Result :=
        First
          (Check ("frequency", Frequency, Positive),
           Check ("flow_resistivity", Flow_Resistivity, Positive));
      X, Re, Im : Real;
   begin
      if Fault.Kind /= Success then
         if Fault.Kind = Invalid_Input then
            return
              (Invalid_Input,
               Fault.Name_Length,
               Fault.Reason_Length,
               Fault.Fault);
         end if;
         return (No_Value, 0, Fault.Reason_Length, Fault.Fault);
      end if;
      X := 1000.0 * (Frequency / Flow_Resistivity);
      Re := 1.0 + H.From_F64 (9.08) * H.Powf (X, H.From_F64 (-0.75));
      Im := -(H.From_F64 (11.9) * H.Powf (X, H.From_F64 (-0.73)));
      return Pair (Re, Im);
   end Delany_Bazley_Impedance;
   function Plane_Wave_Reflection_Coefficient
     (Impedance : API.Complex; Cos_Angle : Real) return API.Complex_Result
   is
      Fault            : constant Result :=
        First
          (Check ("impedance", Impedance.Re, Non_Negative),
           First
             (Check ("impedance", Impedance.Im, Finite),
              Check ("cos_angle", Cos_Angle, Finite)));
      A, B, P, C, R, T : Real;
      Closed           : constant Result :=
        Invalid ("cos_angle", "must be in the stated closed range");
   begin
      if Fault.Kind /= Success then
         if Fault.Kind = Invalid_Input then
            return
              (Invalid_Input,
               Fault.Name_Length,
               Fault.Reason_Length,
               Fault.Fault);
         end if;
         return (No_Value, 0, Fault.Reason_Length, Fault.Fault);
      elsif Cos_Angle < 0.0 or else Cos_Angle > 1.0 then
         return
           (Invalid_Input,
            Closed.Name_Length,
            Closed.Reason_Length,
            Closed.Fault);
      end if;
      A := Impedance.Re * Cos_Angle;
      B := Impedance.Im * Cos_Angle;
      P := A - 1.0;
      C := A + 1.0;
      if abs C >= abs B then
         R := B / C;
         T := C + B * R;
         return Pair ((P + B * R) / T, (B - P * R) / T);
      end if;
      R := C / B;
      T := C * R + B;
      return Pair ((P * R + B) / T, (B * R - P) / T);
   end Plane_Wave_Reflection_Coefficient;
end Ricemath_Outdoor_Sound.Reflection;
