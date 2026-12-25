with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Reflection is
   package H is new Float_Helpers (Real);
   subtype Result is API.Complex_Result;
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
       else (Success, 0, 0, (0.0, 0.0)));
   function First (Left, Right : Result) return Result
   is (if Left.Kind /= Success then Left else Right);
   Reason : constant String := "the result is not a finite value of the type";
   function Pair (Re, Im : Real) return Result
   is (if H.Is_Finite (Re) and then H.Is_Finite (Im)
       then (Success, 0, 0, (Re, Im))
       else
         (No_Value, 0, Reason'Length, (No_Value, 0, Reason'Length, Reason)));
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
         return Fault;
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
         return Fault;
      elsif Cos_Angle < 0.0 or else Cos_Angle > 1.0 then
         return Closed;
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

   function Delany_Bazley_Impedance
     (Frequency, Flow_Resistivity : U.Measured;
      Correlation                 : U.Matrix := U.Identity (2))
      return U.Complex_Measured_Result
   is
      Plain  : constant API.Complex_Result :=
        Delany_Bazley_Impedance (Frequency.Value, Flow_Resistivity.Value);
      Inputs : constant U.Measured_Array := [Frequency, Flow_Resistivity];
      Names  : constant String := "frequency,flow_resistivity";
      Limits : constant U.Real_Array := [1.0, 1.0];
      X      : constant Real :=
        1000.0 * (Frequency.Value / Flow_Resistivity.Value);
      Pr     : constant Real :=
        H.From_F64 (9.08) * H.Powf (X, H.From_F64 (-0.75));
      Pi     : constant Real :=
        -(H.From_F64 (11.9) * H.Powf (X, H.From_F64 (-0.73)));
      F      : constant Real := Frequency.Value;
      S      : constant Real := Flow_Resistivity.Value;
   begin
      return
        U.Combine
          (U.Propagate
             (U.Part_Of (Plain, False),
              Inputs,
              Names,
              [-0.75 * Pr / F, 0.75 * Pr / S],
              Limits,
              Correlation),
           U.Propagate
             (U.Part_Of (Plain, True),
              Inputs,
              Names,
              [-0.73 * Pi / F, 0.73 * Pi / S],
              Limits,
              Correlation));
   end Delany_Bazley_Impedance;

   function Plane_Wave_Reflection_Coefficient
     (Impedance_Re, Impedance_Im, Cos_Angle : U.Measured;
      Correlation                           : U.Matrix := U.Identity (3))
      return U.Complex_Measured_Result
   is
      Zr     : constant Real := Impedance_Re.Value;
      Zi     : constant Real := Impedance_Im.Value;
      A      : constant Real := Cos_Angle.Value;
      Plain  : constant API.Complex_Result :=
        Plane_Wave_Reflection_Coefficient ((Zr, Zi), A);
      Inputs : constant U.Measured_Array :=
        [Impedance_Re, Impedance_Im, Cos_Angle];
      Names  : constant String := "impedance_re,impedance_im,cos_angle";
      Limits : constant U.Real_Array := [2.0, 0.0, 8.0];
      Dr     : constant Real := Zr * A + 1.0;
      Di     : constant Real := Zi * A;
      D2r    : constant Real := Dr * Dr - Di * Di;
      D2i    : constant Real := 2.0 * Dr * Di;
      N2     : constant Real := D2r * D2r + D2i * D2i;
      Inv_R  : constant Real := 2.0 * D2r / N2;
      Inv_I  : constant Real := -2.0 * D2i / N2;
      Tr     : constant U.Real_Array := [A, 0.0, Zr];
      Ti     : constant U.Real_Array := [0.0, A, Zi];
      Gr, Gi : U.Real_Array (1 .. 3) := [others => 0.0];
   begin
      if Plain.Kind = Success then
         for K in 1 .. 3 loop
            Gr (K) := Tr (K) * Inv_R - Ti (K) * Inv_I;
            Gi (K) := Tr (K) * Inv_I + Ti (K) * Inv_R;
         end loop;
      end if;
      return
        U.Combine
          (U.Propagate
             (U.Part_Of (Plain, False),
              Inputs,
              Names,
              Gr,
              Limits,
              Correlation),
           U.Propagate
             (U.Part_Of (Plain, True),
              Inputs,
              Names,
              Gi,
              Limits,
              Correlation));
   end Plane_Wave_Reflection_Coefficient;
end Ricemath_Outdoor_Sound.Reflection;
