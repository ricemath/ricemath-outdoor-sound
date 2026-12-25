with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Refraction is
   package H is new Float_Helpers (Real);
   use API;
   function Ray_Check (C, G : Real; Theta : Real := 0.0) return Result
   is (First
         (Check ("sound_speed", C, API.Positive),
          Check ("gradient", G, Finite),
          Check ("launch_angle", Theta, Angle)));
   function Ray_Radius_Of_Curvature
     (Sound_Speed, Gradient, Launch_Angle : Real) return Result
   is
      Fault : constant Result :=
        Ray_Check (Sound_Speed, Gradient, Launch_Angle);
   begin
      if Fault.Kind /= Success then
         return Fault;
      elsif Gradient = 0.0 then
         return Missing ("a straight ray has no finite radius");
      end if;
      return Value (Sound_Speed / (abs Gradient * H.Cos (Launch_Angle)));
   end Ray_Radius_Of_Curvature;
   function Exceeds_Radius (G0, X0, C0 : Real) return Boolean;
   function Exceeds_Radius (G0, X0, C0 : Real) return Boolean is
      G                 : constant Real := Real'Fraction (G0);
      X                 : constant Real := Real'Fraction (X0);
      C                 : Real := Real'Fraction (C0);
      E                 : constant Integer :=
        Real'Exponent (G0) + Real'Exponent (X0) - Real'Exponent (C0);
      P, Gh, Gl, Xh, Xl : Real;
      Bits              : constant Positive := Real'Machine_Mantissa / 2;
   begin
      if E > 1 then
         return True;
      elsif E < 0 then
         return False;
      end if;
      C := Real'Scaling (C, -E);
      P := G * X;
      if P /= C then
         return P > C;
      end if;
      Gh := Real'Leading_Part (G, Bits);
      Gl := G - Gh;
      Xh := Real'Leading_Part (X, Bits);
      Xl := X - Xh;
      return (((Gh * Xh - P) + Gh * Xl) + Gl * Xh) + Gl * Xl > 0.0;
   end Exceeds_Radius;
   function Ray_Height
     (Sound_Speed, Gradient, Launch_Angle, Distance : Real) return Result
   is
      Fault         : constant Result :=
        First
          (Ray_Check (Sound_Speed, Gradient, Launch_Angle),
           Check ("distance", Distance, Non_Negative));
      S, C, A, T, Q : Real;
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      S := H.Sin (Launch_Angle);
      C := H.Cos (Launch_Angle);
      A := (Gradient * C) / Sound_Speed;
      T := A * Distance - S;
      Q := (1.0 - T) * (1.0 + T);
      if Q < 0.0
        or else (Q = 0.0
                 and then S = 0.0
                 and then Exceeds_Radius (abs Gradient, Distance, Sound_Speed))
      then
         return Missing ("the ray turns vertical before the distance");
      end if;
      return Value ((Distance * (2.0 * S - A * Distance)) / (C + H.Sqrt (Q)));
   end Ray_Height;
   function Shadow_Zone_Distance
     (Source_Height, Receiver_Height, Sound_Speed, Gradient : Real)
      return Result
   is
      Fault : constant Result :=
        First
          (Check ("source_height", Source_Height, Non_Negative),
           Check ("receiver_height", Receiver_Height, Non_Negative),
           Ray_Check (Sound_Speed, Gradient));
      Hh    : Real;
      function Span (Height : Real) return Real
      is (H.Sqrt (Height) * H.Sqrt (2.0 * Hh - Height));
   begin
      if Fault.Kind /= Success then
         return Fault;
      elsif Gradient >= 0.0 then
         return Missing ("a shadow zone requires a negative gradient");
      end if;
      Hh := Sound_Speed / (-Gradient);
      if Source_Height >= Hh or else Receiver_Height >= Hh then
         return Missing ("heights must be below the zero sound speed height");
      end if;
      return Value (Span (Source_Height) + Span (Receiver_Height));
   end Shadow_Zone_Distance;

   function Ray_Radius_Of_Curvature
     (Sound_Speed, Gradient, Launch_Angle : U.Measured;
      Correlation                         : U.Matrix := U.Identity (3))
      return U.Measured_Result
   is
      Plain  : constant Result :=
        Ray_Radius_Of_Curvature
          (Sound_Speed.Value, Gradient.Value, Launch_Angle.Value);
      Inputs : constant U.Measured_Array :=
        [Sound_Speed, Gradient, Launch_Angle];
      Names  : constant String := "sound_speed,gradient,launch_angle";
      Limits : constant U.Real_Array := [1.0, 0.0, 6.0];
   begin
      if Plain.Kind /= Success
        or else Correlation'Length (1) /= 3
        or else Correlation'Length (2) /= 3
      then
         return
           U.Propagate
             (Plain, Inputs, Names, [0.0, 0.0, 0.0], Limits, Correlation);
      end if;
      declare
         C0  : constant Real := Sound_Speed.Value;
         G   : constant Real := Gradient.Value;
         Th  : constant Real := Launch_Angle.Value;
         Rad : constant Real := C0 / (abs G * H.Cos (Th));
         Sgn : constant Real := (if G > 0.0 then 1.0 else -1.0);
      begin
         return
           U.Propagate
             (Plain,
              Inputs,
              Names,
              [Rad / C0, -Rad / G, Rad * (H.Sin (Th) / H.Cos (Th))],
              Limits,
              Correlation,
              U.Near_Edge (Inputs, Correlation, abs G, [0.0, Sgn, 0.0]));
      end;
   end Ray_Radius_Of_Curvature;

   type Dual is record
      Q, Dq, Slope : Real;
      Finite       : Boolean;
   end record;

   --  The discriminant, its derivative along the unit tangent of input K
   --  and the derivative of the height (Finite is False when it is infinite).
   function Ray_Dual (V : U.Real_Array; K : Positive) return Dual;
   function Ray_Dual (V : U.Real_Array; K : Positive) return Dual is
      C0   : constant Real := V (1);
      G    : constant Real := V (2);
      Th   : constant Real := V (3);
      X    : constant Real := V (4);
      Dc0  : constant Real := (if K = 1 then 1.0 else 0.0);
      Dg   : constant Real := (if K = 2 then 1.0 else 0.0);
      Dth  : constant Real := (if K = 3 then 1.0 else 0.0);
      Dx   : constant Real := (if K = 4 then 1.0 else 0.0);
      S    : constant Real := H.Sin (Th);
      C    : constant Real := H.Cos (Th);
      Ds   : constant Real := C * Dth;
      Dc   : constant Real := -S * Dth;
      A    : constant Real := G * C / C0;
      Da   : constant Real :=
        Dg * C / C0 + G * Dc / C0 - G * C * Dc0 / (C0 * C0);
      Tt   : constant Real := A * X - S;
      Dt   : constant Real := Da * X + A * Dx - Ds;
      Q    : constant Real := (1.0 - Tt) * (1.0 + Tt);
      Dq   : constant Real := -2.0 * Tt * Dt;
      Num  : constant Real := X * (2.0 * S - A * X);
      Dnum : constant Real :=
        Dx * (2.0 * S - A * X) + X * (2.0 * Ds - Da * X - A * Dx);
      Ddn  : Real;
      Dn   : Real;
   begin
      if Q > 0.0 then
         Ddn := Dc + Dq / (2.0 * H.Sqrt (Q));
      elsif Dq = 0.0 then
         Ddn := Dc;
      else
         return (Q, Dq, 0.0, False);
      end if;
      Dn := C + H.Sqrt (if Q > 0.0 then Q else 0.0);
      return (Q, Dq, (Dnum * Dn - Num * Ddn) / (Dn * Dn), True);
   end Ray_Dual;

   function Ray_Height
     (Sound_Speed, Gradient, Launch_Angle, Distance : U.Measured;
      Correlation                                   : U.Matrix :=
        U.Identity (4)) return U.Measured_Result
   is
      Plain  : constant Result :=
        Ray_Height
          (Sound_Speed.Value,
           Gradient.Value,
           Launch_Angle.Value,
           Distance.Value);
      Inputs : constant U.Measured_Array :=
        [Sound_Speed, Gradient, Launch_Angle, Distance];
      Names  : constant String := "sound_speed,gradient,launch_angle,distance";
      Limits : constant U.Real_Array := [1.0, 0.0, 6.0, 2.0];
      Zero   : constant U.Real_Array (1 .. 4) := [others => 0.0];
   begin
      if Plain.Kind /= Success
        or else Correlation'Length (1) /= 4
        or else Correlation'Length (2) /= 4
      then
         return U.Propagate (Plain, Inputs, Names, Zero, Limits, Correlation);
      end if;
      declare
         V    : constant U.Real_Array :=
           [Sound_Speed.Value,
            Gradient.Value,
            Launch_Angle.Value,
            Distance.Value];
         Grad : U.Real_Array (1 .. 4) := Zero;
         Gq   : U.Real_Array (1 .. 4) := Zero;
         Q    : Real := 0.0;
      begin
         for I in 1 .. 4 loop
            declare
               D : constant Dual := Ray_Dual (V, I);
            begin
               Q := D.Q;
               Gq (I) := D.Dq;
               if D.Finite then
                  Grad (I) := D.Slope;
               elsif Inputs (I).Std_Dev > 0.0 then
                  return
                    U.Unavailable
                      ("the slope for "
                       & (case I is
                            when 1      => "sound_speed",
                            when 2      => "gradient",
                            when 3      => "launch_angle",
                            when others => "distance")
                       & " is infinite where the ray turns vertical");
               end if;
            end;
         end loop;
         return
           U.Propagate
             (Plain,
              Inputs,
              Names,
              Grad,
              Limits,
              Correlation,
              U.Near_Edge (Inputs, Correlation, Q, Gq));
      end;
   end Ray_Height;

   function Shadow_Zone_Distance
     (Source_Height, Receiver_Height, Sound_Speed, Gradient : U.Measured;
      Correlation                                           : U.Matrix :=
        U.Identity (4)) return U.Measured_Result
   is
      Plain  : constant Result :=
        Shadow_Zone_Distance
          (Source_Height.Value,
           Receiver_Height.Value,
           Sound_Speed.Value,
           Gradient.Value);
      Inputs : constant U.Measured_Array :=
        [Source_Height, Receiver_Height, Sound_Speed, Gradient];
      Names  : constant String :=
        "source_height,receiver_height,sound_speed,gradient";
      Limits : constant U.Real_Array := [2.0, 2.0, 1.0, 7.0];
      Zero   : constant U.Real_Array (1 .. 4) := [others => 0.0];
   begin
      if Plain.Kind /= Success
        or else Correlation'Length (1) /= 4
        or else Correlation'Length (2) /= 4
      then
         return U.Propagate (Plain, Inputs, Names, Zero, Limits, Correlation);
      end if;
      declare
         C0    : constant Real := Sound_Speed.Value;
         G     : constant Real := Gradient.Value;
         Hh    : constant Real := -C0 / G;
         Dh_C0 : constant Real := -1.0 / G;
         Dh_G  : constant Real := C0 / (G * G);
         Out_G : U.Real_Array (1 .. 4) := Zero;
         Seam  : Natural := 0;
         Hts   : constant U.Real_Array (1 .. 2) :=
           [Source_Height.Value, Receiver_Height.Value];
      begin
         for K in 1 .. 2 loop
            declare
               Ht  : constant Real := Hts (K);
               Sh  : constant Real := H.Sqrt (Ht);
               Sw  : constant Real := H.Sqrt (2.0 * Hh - Ht);
               Gq  : constant U.Real_Array (1 .. 4) :=
                 [(if K = 1 then -1.0 else 0.0),
                  (if K = 2 then -1.0 else 0.0),
                  Dh_C0,
                  Dh_G];
               Dhh : Real;
            begin
               if Ht = 0.0 then
                  if Inputs (K).Std_Dev > 0.0 then
                     return
                       U.Unavailable
                         ("the slope for "
                          & (if K = 1
                             then "source_height"
                             else "receiver_height")
                          & " is infinite at height 0");
                  end if;
               else
                  Out_G (K) := Sw / (2.0 * Sh) - Sh / (2.0 * Sw);
               end if;
               Dhh := Sh / Sw;
               Out_G (3) := Out_G (3) + Dhh * Dh_C0;
               Out_G (4) := Out_G (4) + Dhh * Dh_G;
               if Seam = 0 then
                  Seam := U.Near_Edge (Inputs, Correlation, Hh - Ht, Gq);
               end if;
            end;
         end loop;
         return
           U.Propagate
             (Plain, Inputs, Names, Out_G, Limits, Correlation, Seam);
      end;
   end Shadow_Zone_Distance;
end Ricemath_Outdoor_Sound.Refraction;
