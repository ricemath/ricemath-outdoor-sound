with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Refraction is
   package H is new Float_Helpers (Real);
   subtype Result is API.Result;
   function Invalid (Name, Reason : String) return Result
   is (Invalid_Input,
       Name'Length,
       Reason'Length,
       (Invalid_Input, Name'Length, Reason'Length, Reason, Name));
   function Missing (Reason : String) return Result
   is (No_Value, 0, Reason'Length, (No_Value, 0, Reason'Length, Reason));
   function Value (Y : Real) return Result
   is (if H.Is_Finite (Y)
       then (Success, 0, 0, Y)
       else Missing ("the result is not a finite value of the type"));
   type Check_Kind is (Finite, Positive, Non_Negative, Angle);
   function Check (Name : String; X : Real; Rule : Check_Kind) return Result
   is (if not H.Is_Finite (X)
       then Invalid (Name, "must be finite")
       elsif Rule = Positive and then X <= 0.0
       then Invalid (Name, "must be greater than 0")
       elsif Rule = Non_Negative and then X < 0.0
       then Invalid (Name, "must be at least 0")
       elsif Rule = Angle and then abs X >= H.Pi * 0.5
       then Invalid (Name, "absolute value must be less than pi/2")
       else (Success, 0, 0, 0.0));
   function First (Left, Right : Result) return Result
   is (if Left.Kind /= Success then Left else Right);
   function Ray_Check (C, G, Theta : Real) return Result
   is (First
         (Check ("sound_speed", C, Positive),
          First
            (Check ("gradient", G, Finite),
             Check ("launch_angle", Theta, Angle))));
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
   --  Normalize positive finite inputs so partial products cannot overflow.
   procedure Normalize (X : in out Real; Exponent : out Integer);
   procedure Normalize (X : in out Real; Exponent : out Integer) is
   begin
      Exponent := 0;
      while X >= 2.0 loop
         X := X * 0.5;
         Exponent := Exponent + 1;
      end loop;
      while X < 1.0 loop
         X := X * 2.0;
         Exponent := Exponent - 1;
      end loop;
   end Normalize;
   function Exceeds_Radius (Gradient, Distance, Speed : Real) return Boolean;
   function Exceeds_Radius (Gradient, Distance, Speed : Real) return Boolean is
      G                               : Real := Gradient;
      X                               : Real := Distance;
      C                               : Real := Speed;
      Ge, Xe, Ce, Exponent            : Integer;
      Product, Gs, Gh, Gl, Xs, Xh, Xl : Real;
      Splitter_64                     : constant Long_Float :=
        (if Real'Machine_Mantissa = 24 then 4097.0 else 134_217_729.0);
      Splitter                        : constant Real := Real (Splitter_64);
   begin
      Normalize (G, Ge);
      Normalize (X, Xe);
      Normalize (C, Ce);
      Exponent := Ge + Xe;
      if Exponent > Ce then
         return True;
      elsif Exponent < Ce - 1 then
         return False;
      elsif Exponent < Ce then
         C := C * 2.0;
      end if;
      Product := G * X;
      if Product /= C then
         return Product > C;
      end if;
      Gs := Splitter * G;
      Gh := Gs - (Gs - G);
      Gl := G - Gh;
      Xs := Splitter * X;
      Xh := Xs - (Xs - X);
      Xl := X - Xh;
      return (((Gh * Xh - Product) + Gh * Xl) + Gl * Xh) + Gl * Xl > 0.0;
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
           First
             (Check ("receiver_height", Receiver_Height, Non_Negative),
              First
                (Check ("sound_speed", Sound_Speed, Positive),
                 Check ("gradient", Gradient, Finite))));
      Hh    : Real;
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
      return
        Value
          (H.Sqrt (Source_Height)
           * H.Sqrt (2.0 * Hh - Source_Height)
           + H.Sqrt (Receiver_Height) * H.Sqrt (2.0 * Hh - Receiver_Height));
   end Shadow_Zone_Distance;
end Ricemath_Outdoor_Sound.Refraction;
