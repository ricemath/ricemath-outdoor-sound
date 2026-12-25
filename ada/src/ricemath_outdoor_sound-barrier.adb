with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Barrier is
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
   function Geometry (Source, Edge, Receiver : API.Point) return Real;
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
   function Check_Point (Name : String; P : API.Point) return Result
   is (First (Check (Name, P (1), Finite), Check (Name, P (2), Finite)));
   function Geometry (Source, Edge, Receiver : API.Point) return Real is
      Ux     : constant Real := Edge (1) - Source (1);
      Uy     : constant Real := Edge (2) - Source (2);
      Vx     : constant Real := Receiver (1) - Edge (1);
      Vy     : constant Real := Receiver (2) - Edge (2);
      A      : constant Real := H.Hypot (Ux, Uy);
      B      : constant Real := H.Hypot (Vx, Vy);
      D      : constant Real :=
        H.Hypot (Receiver (1) - Source (1), Receiver (2) - Source (2));
      Cr     : constant Real := Ux * Vy - Uy * Vx;
      Dt     : constant Real := Ux * Vx + Uy * Vy;
      Excess : constant Real :=
        (if Dt > 0.0
         then ((2.0 * Cr) * (Cr / (A * B + Dt))) / (A + B + D)
         else 2.0 * (A * B - Dt) / (A + B + D));
   begin
      return (if Cr < 0.0 then Excess else -Excess);
   end Geometry;
   function Path_Difference (Source, Edge, Receiver : API.Point) return Result
   is
      Fault : constant Result :=
        First
          (Check_Point ("source", Source),
           First
             (Check_Point ("edge", Edge), Check_Point ("receiver", Receiver)));
   begin
      if Fault.Kind /= Success then
         return Fault;
      elsif Receiver (1) <= Source (1) then
         return Invalid ("receiver", "must be to the right of source");
      end if;
      return Value (Geometry (Source, Edge, Receiver));
   end Path_Difference;
   function Fresnel_Number (Path_Difference, Wavelength : Real) return Result
   is
      Fault : constant Result :=
        First
          (Check ("path_difference", Path_Difference, Finite),
           Check ("wavelength", Wavelength, Positive));
   begin
      return
        (if Fault.Kind /= Success
         then Fault
         else Value ((2.0 * Path_Difference) / Wavelength));
   end Fresnel_Number;
   function Attenuation
     (Path_Difference, Wavelength, C2, C3, Meteorological_Factor : Real)
      return Result
   is
      Fault : constant Result :=
        First
          (Check ("path_difference", Path_Difference, Finite),
           First
             (Check ("wavelength", Wavelength, Positive),
              First
                (Check ("c2", C2, Positive),
                 First
                   (Check ("c3", C3, Positive),
                    Check
                      ("meteorological_factor",
                       Meteorological_Factor,
                       Positive)))));
      Text  : constant String := "the logarithm argument must be positive";
      Arg   : Real;
   begin
      if Fault.Kind /= Success then
         return Fault;
      elsif Meteorological_Factor > 1.0 then
         return Invalid ("meteorological_factor", "must be at most 1");
      end if;
      Arg :=
        H.From_F64 (3.0)
        + ((((C2 / Wavelength) * C3) * Path_Difference)
           * Meteorological_Factor);
      if Arg > 0.0 then
         return Value (10.0 * H.Log10 (Arg));
      end if;
      return (No_Value, 0, Text'Length, (No_Value, 0, Text'Length, Text));
   end Attenuation;
   function Kurze_Anderson_Attenuation (Fresnel_Number : Real) return Result is
      Fault : constant Result :=
        Check ("fresnel_number", Fresnel_Number, Non_Negative);
   begin
      if Fault.Kind /= Success then
         return Fault;
      elsif Fresnel_Number <= 0.0 then
         return Value (5.0);
      end if;
      declare
         S : constant Real := H.Sqrt ((2.0 * H.Pi) * Fresnel_Number);
      begin
         return Value (5.0 + 20.0 * H.Log10 (S / H.Tanh (S)));
      end;
   end Kurze_Anderson_Attenuation;
   --  N = 2 z / lambda: dN/dz = 2 / lambda, dN/dlambda = -2 z / lambda^2.
   function Fresnel_Number
     (Path_Difference, Wavelength : U.Measured;
      Correlation                 : U.Matrix := U.Identity (2))
      return U.Measured_Result
   is (U.Propagate
         (Fresnel_Number (Path_Difference.Value, Wavelength.Value),
          [Path_Difference, Wavelength],
          "path_difference,wavelength",
          [2.0 / Wavelength.Value,
           -2.0
           * Path_Difference.Value
           / (Wavelength.Value * Wavelength.Value)],
          [0.0, 1.0],
          Correlation));

   --  Dz = 10 log10 (3 + g), g = (c2/lambda) c3 z kmet.
   function Attenuation
     (Path_Difference,
      Wavelength,
      C2,
      C3,
      Meteorological_Factor : U.Measured;
      Correlation           : U.Matrix := U.Identity (5))
      return U.Measured_Result
   is
      Pd : constant Real := Path_Difference.Value;
      Wl : constant Real := Wavelength.Value;
      Cc : constant Real := C2.Value;
      Cd : constant Real := C3.Value;
      Mf : constant Real := Meteorological_Factor.Value;
      G  : constant Real := (((Cc / Wl) * Cd) * Pd) * Mf;
      K  : constant Real := 10.0 / (H.Ln_10 * (3.0 + G));
   begin
      return
        U.Propagate
          (Attenuation (Pd, Wl, Cc, Cd, Mf),
           [Path_Difference, Wavelength, C2, C3, Meteorological_Factor],
           "path_difference,wavelength,c2,c3,meteorological_factor",
           [K * Cc * Cd * Mf / Wl,
            -K * G / Wl,
            K * Cd * Pd * Mf / Wl,
            K * Cc * Pd * Mf / Wl,
            K * Cc * Cd * Pd / Wl],
           [0.0, 1.0, 1.0, 1.0, 4.0],
           Correlation);
   end Attenuation;

   --  d Dz / dN, with a series for 2 pi N below 0.01.
   function Kurze_Slope (N : Real) return Real;
   function Kurze_Slope (N : Real) return Real is
      W : constant Real := (2.0 * H.Pi) * N;
      K : constant Real := 20.0 / H.Ln_10;
   begin
      if W < 0.01 then
         declare
            Gs : constant Real :=
              1.0 + W / 3.0 - W * W / 45.0 + 2.0 * W * W * W / 945.0
              - W * W * W * W / 4725.0;
            Dg : constant Real :=
              1.0 / 3.0 - 2.0 * W / 45.0 + 6.0 * W * W / 945.0
              - 4.0 * W * W * W / 4725.0;
         begin
            return K * Dg / Gs * 2.0 * H.Pi;
         end;
      end if;
      declare
         X  : constant Real := H.Sqrt (W);
         C  : constant Real := 1.0 / H.Tanh (X);
         Sh : constant Real := (H.Exp (X) - H.Exp (-X)) / 2.0;
      begin
         return K * (C - X / (Sh * Sh)) / (X * C) * H.Pi / X;
      end;
   end Kurze_Slope;

   function Kurze_Anderson_Attenuation
     (Fresnel_Number : U.Measured) return U.Measured_Result
   is (U.Propagate
         (Kurze_Anderson_Attenuation (Fresnel_Number.Value),
          [Fresnel_Number],
          "fresnel_number",
          [Kurze_Slope (Fresnel_Number.Value)],
          [5.0],
          U.Identity (1)));

   function Attenuation
     (Path_Difference,
      Wavelength,
      C2,
      C3,
      Meteorological_Factor : U.Measured;
      Correlation           : U.Matrix := U.Identity (5))
      return U.Measured_Result
   is
      Pd : constant Real := Path_Difference.Value;
      Wl : constant Real := Wavelength.Value;
      K2 : constant Real := C2.Value;
      K3 : constant Real := C3.Value;
      Mf : constant Real := Meteorological_Factor.Value;
      G  : constant Real := (((K2 / Wl) * K3) * Pd) * Mf;
      K  : constant Real := 10.0 / (H.Ln_10 * (3.0 + G));
   begin
      return
        U.Propagate
          (Attenuation (Pd, Wl, K2, K3, Mf),
           [Path_Difference, Wavelength, C2, C3, Meteorological_Factor],
           "path_difference,wavelength,c2,c3,meteorological_factor",
           [K * K2 * K3 * Mf / Wl,
            -K * G / Wl,
            K * K3 * Pd * Mf / Wl,
            K * K2 * Pd * Mf / Wl,
            K * K2 * K3 * Pd / Wl],
           [0.0, 1.0, 1.0, 1.0, 4.0],
           Correlation);
   end Attenuation;

   function Path_Difference
     (Source_X, Source_Y, Edge_X, Edge_Y, Receiver_X, Receiver_Y : U.Measured;
      Correlation                                                : U.Matrix :=
        U.Identity (6)) return U.Measured_Result
   is
      Plain  : constant Result :=
        Path_Difference
          ([Source_X.Value, Source_Y.Value],
           [Edge_X.Value, Edge_Y.Value],
           [Receiver_X.Value, Receiver_Y.Value]);
      Inputs : constant U.Measured_Array :=
        [Source_X, Source_Y, Edge_X, Edge_Y, Receiver_X, Receiver_Y];
      Names  : constant String :=
        "source_x,source_y,edge_x,edge_y,receiver_x,receiver_y";
      Limits : constant U.Real_Array := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
      Zero   : constant U.Real_Array (1 .. 6) := [others => 0.0];
   begin
      if Plain.Kind /= Success or else Correlation'Length (1) /= 6
        or else Correlation'Length (2) /= 6
      then
         return U.Propagate (Plain, Inputs, Names, Zero, Limits, Correlation);
      end if;
      declare
         Ux : constant Real := Edge_X.Value - Source_X.Value;
         Uy : constant Real := Edge_Y.Value - Source_Y.Value;
         Vx : constant Real := Receiver_X.Value - Edge_X.Value;
         Vy : constant Real := Receiver_Y.Value - Edge_Y.Value;
         Wx : constant Real := Receiver_X.Value - Source_X.Value;
         Wy : constant Real := Receiver_Y.Value - Source_Y.Value;
         A  : constant Real := H.Hypot (Ux, Uy);
         B  : constant Real := H.Hypot (Vx, Vy);
         D  : constant Real := H.Hypot (Wx, Wy);
      begin
         if not (A > 0.0 and then B > 0.0 and then D > 0.0) then
            return
              U.Unavailable
                ("two of the three points are the same, so there is no"
                 & " single slope");
         end if;
         declare
            Ga : constant U.Real_Array :=
              [-Ux / A, -Uy / A, Ux / A, Uy / A, 0.0, 0.0];
            Gb : constant U.Real_Array :=
              [0.0, 0.0, -Vx / B, -Vy / B, Vx / B, Vy / B];
            Gd : constant U.Real_Array :=
              [-Wx / D, -Wy / D, 0.0, 0.0, Wx / D, Wy / D];
            Gcr : constant U.Real_Array :=
              [-Vy, Vx, Vy - 0.0 + Uy * 0.0 - Vy + Vy, 0.0, 0.0, 0.0];
            Pos : U.Real_Array (1 .. 6);
            Neg : U.Real_Array (1 .. 6);
            Gq  : U.Real_Array (1 .. 6);
            Grad : U.Real_Array (1 .. 6) := Zero;
            Cr  : constant Real := Ux * Vy - Uy * Vx;
            Delta : constant Real := A + B - D;
            Dt  : constant Real := Ux * Vx + Uy * Vy;
            Step : constant Real :=
              (if Dt > 0.0 then 0.0 else 2.0 * H.Absolute (Delta));
            Dwx : constant U.Real_Array := [-1.0, 0.0, 0.0, 0.0, 1.0, 0.0];
            Seam : Natural;
            Failed : Boolean;
            pragma Unreferenced (Gcr);
         begin
            for I in 1 .. 6 loop
               Pos (I) := Ga (I) + Gb (I) - Gd (I);
               Neg (I) := -Pos (I);
            end loop;
            --  Gradient of the cross product ux vy - uy vx.
            Gq :=
              [Vy * (-1.0) + (-Vx) * 0.0 + 0.0,
               0.0, 0.0, 0.0, 0.0, 0.0];
            Gq :=
              [-Vy + Vx * 0.0 - 0.0,
               Vx,
               Vy + Uy - Uy,
               0.0, 0.0, 0.0];
            --  d cr = vy dux + ux dvy - vx duy - uy dvx
            --  dux = (-1,0,1,0,0,0), duy = (0,-1,0,1,0,0),
            --  dvx = (0,0,-1,0,1,0), dvy = (0,0,0,-1,0,1).
            Gq :=
              [-Vy,
               Vx,
               Vy + Uy,
               -Ux - Vx,
               -Uy,
               Ux];
            U.Corner
              (Inputs, Correlation, Neg, Pos, Cr < 0.0 and then False
               or else Cr >= 0.0 and then True, Cr, Gq, Step, Grad, Seam,
               Failed);
            if Failed then
               return U.Unavailable ("the value jumps at the seam");
            end if;
            if Seam = 0 then
               Seam := U.Near_Edge (Inputs, Correlation, Wx, Dwx);
            end if;
            return
              U.Propagate
                (Plain, Inputs, Names, Grad, Limits, Correlation, Seam);
         end;
      end;
   end Path_Difference;
end Ricemath_Outdoor_Sound.Barrier;
