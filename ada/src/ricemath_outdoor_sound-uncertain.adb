with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Uncertain is
   package H is new Float_Helpers (Real);
   use API;
   Prefix : constant String := "near_limit: ";

   function Identity (N : Positive) return Matrix is
      M : Matrix (1 .. N, 1 .. N) := [others => [others => 0.0]];
   begin
      for I in 1 .. N loop
         M (I, I) := 1.0;
      end loop;
      return M;
   end Identity;

   function Image (Item : Note) return String
   is (if Item.Length = 0 then "" else Item.Text (1 .. Item.Length));
   function Near_Limit (Item : Note) return Boolean
   is (Item.Length > 0);

   procedure Add (Item : in out Note; Name : String);
   procedure Add (Item : in out Note; Name : String) is
      Room : constant Natural := Text_Size - Item.Length;
      Sep  : constant String := (if Item.Length = 0 then Prefix else ", ");
      Full : constant String := Sep & Name;
   begin
      if Full'Length <= Room then
         Item.Text (Item.Length + 1 .. Item.Length + Full'Length) := Full;
         Item.Length := Item.Length + Full'Length;
      end if;
   end Add;

   function Name_Of (Names : String; K : Positive) return String;
   function Name_Of (Names : String; K : Positive) return String is
      First : Positive := Names'First;
      Count : Positive := 1;
   begin
      for I in Names'Range loop
         if Names (I) = ',' then
            if Count = K then
               return Names (First .. I - 1);
            end if;
            Count := Count + 1;
            First := I + 1;
         end if;
      end loop;
      return Names (First .. Names'Last);
   end Name_Of;

   function Left_By (Code, Low, High : Real) return Boolean;
   function Left_By (Code, Low, High : Real) return Boolean
   is (if Code = 1.0
       then Low <= 0.0
       elsif Code = 2.0
       then Low < 0.0
       elsif Code = 3.0
       then Low < 0.0 or else High > 100.0
       elsif Code = 4.0
       then Low <= 0.0 or else High > 1.0
       elsif Code = 5.0
       then Low <= 0.0
       elsif Code = 6.0
       then Low <= -H.Pi * 0.5 or else High >= H.Pi * 0.5
       elsif Code = 7.0
       then High >= 0.0
       elsif Code = 8.0
       then Low < 0.0 or else High > 1.0
       else False);

   function Failure (R : API.Result) return Measured_Result
   with Pre => R.Kind /= Success;
   function Failure (R : API.Result) return Measured_Result is
   begin
      if R.Kind = Invalid_Input then
         return
           (Invalid_Input,
            0,
            R.Name_Length,
            R.Reason_Length,
            (Invalid_Input,
             R.Name_Length,
             R.Reason_Length,
             R.Fault.Reason,
             R.Fault.Name));
      end if;
      return
        (No_Value,
         0,
         0,
         R.Reason_Length,
         (No_Value, 0, R.Reason_Length, R.Fault.Reason));
   end Failure;

   function Invalid_Result (Name, Reason : String) return Measured_Result
   is (Failure (API.Invalid (Name, Reason)));

   function Part_Of (R : API.Complex_Result; Imag : Boolean) return API.Result
   is
   begin
      case R.Kind is
         when Success =>
            return (Success, 0, 0, (if Imag then R.Value.Im else R.Value.Re));

         when Invalid_Input =>
            return
              (Invalid_Input,
               R.Name_Length,
               R.Reason_Length,
               (Invalid_Input,
                R.Name_Length,
                R.Reason_Length,
                R.Fault.Reason,
                R.Fault.Name));

         when No_Value =>
            return
              (No_Value,
               0,
               R.Reason_Length,
               (No_Value, 0, R.Reason_Length, R.Fault.Reason));
      end case;
   end Part_Of;

   function Combine (Re, Im : Measured_Result) return Complex_Measured_Result
   is
      Bad : constant Measured_Result :=
        (if Re.Kind /= Success then Re else Im);
   begin
      case Bad.Kind is
         when Success =>
            return
              (Success,
               Re.Count,
               0,
               0,
               (Re.Count, Re.Value, Re.Std_Dev, Re.Gradient, Re.Remark),
               (Re.Count, Im.Value, Im.Std_Dev, Im.Gradient, Im.Remark));

         when Invalid_Input =>
            return
              (Invalid_Input,
               0,
               Bad.Name_Length,
               Bad.Reason_Length,
               Bad.Fault);

         when No_Value =>
            return (No_Value, 0, 0, Bad.Reason_Length, Bad.Fault);
      end case;
   end Combine;

   function Std
     (Grad : Real_Array; Inputs : Measured_Array; Correlation : Matrix)
      return Real
   is
      Var : Real := 0.0;
   begin
      for I in 1 .. Inputs'Length loop
         for J in 1 .. Inputs'Length loop
            Var :=
              Var
              + Correlation
                  (Correlation'First (1) + I - 1,
                   Correlation'First (2) + J - 1)
                * (Grad (I)
                   * Inputs (I).Std_Dev
                   * (Grad (J) * Inputs (J).Std_Dev));
         end loop;
      end loop;
      return (if Var > 0.0 then H.Sqrt (Var) else 0.0);
   end Std;

   function Unavailable (Reason : String) return Measured_Result
   is (Failure (API.Missing (Reason)));

   function Near_Edge
     (Inputs      : Measured_Array;
      Correlation : Matrix;
      Q           : Real;
      Gq          : Real_Array) return Natural
   is
      Sd   : constant Real := Std (Gq, Inputs, Correlation);
      Idx  : Natural := 1;
      Best : Real := -1.0;
   begin
      if not (Sd > 0.0 and then Q <= 2.0 * Sd) then
         return 0;
      end if;
      for I in 1 .. Inputs'Length loop
         if H.Absolute (Gq (I) * Inputs (I).Std_Dev) > Best then
            Best := H.Absolute (Gq (I) * Inputs (I).Std_Dev);
            Idx := I;
         end if;
      end loop;
      return Idx;
   end Near_Edge;

   procedure Corner
     (Inputs       :     Measured_Array;
      Correlation  :     Matrix;
      Left, Right  :     Real_Array;
      Active_Right :     Boolean;
      Q            :     Real;
      Gq           :     Real_Array;
      Step         :     Real;
      Grad         : out Real_Array;
      Seam         : out Natural;
      Failed       : out Boolean)
   is
      Sd_Q  : constant Real := Std (Gq, Inputs, Correlation);
      S0    : constant Real := Std (Left, Inputs, Correlation);
      S1    : constant Real := Std (Right, Inputs, Correlation);
      U     : constant Real := (if S1 > S0 then S1 else S0);
      Best  : Real := -1.0;
      Scale : Real;
   begin
      Seam := 0;
      Failed := False;
      if not (Sd_Q > 0.0 and then H.Absolute (Q) <= 2.0 * Sd_Q) then
         Grad := (if Active_Right then Right else Left);
         return;
      end if;
      if Step > 0.01 * U then
         Grad := Left;
         Failed := True;
         return;
      end if;
      Grad := (if S1 > S0 then Right else Left);
      Scale := (if U > 0.0 then (U + Step) / U else 1.0);
      for I in Grad'Range loop
         Grad (I) := Grad (I) * Scale;
      end loop;
      Seam := 1;
      for I in 1 .. Inputs'Length loop
         if H.Absolute (Gq (I) * Inputs (I).Std_Dev) > Best then
            Best := H.Absolute (Gq (I) * Inputs (I).Std_Dev);
            Seam := I;
         end if;
      end loop;
   end Corner;

   function Propagate
     (Nominal       : API.Result;
      Inputs        : Measured_Array;
      Names         : String;
      Grad          : Real_Array;
      Positive_Only : Real_Array;
      Correlation   : Matrix;
      Seam_Input    : Natural := 0) return Measured_Result
   is
      N        : constant Natural := Inputs'Length;
      Variance : Real := 0.0;
      Remark   : Note;
   begin
      if Nominal.Kind /= Success then
         return Failure (Nominal);
      end if;
      for I in 1 .. N loop
         declare
            Fault : constant API.Result :=
              API.Check ("std_dev", Inputs (I).Std_Dev, API.Non_Negative);
         begin
            if Fault.Kind /= Success then
               return Failure (Fault);
            end if;
         end;
      end loop;
      if Correlation'Length (1) /= N or else Correlation'Length (2) /= N then
         return
           Invalid_Result
             ("correlation", "must have one row and column for each input");
      end if;
      for I in 1 .. N loop
         for J in 1 .. N loop
            declare
               R : constant Real :=
                 Correlation
                   (Correlation'First (1) + I - 1,
                    Correlation'First (2) + J - 1);
               S : constant Real :=
                 Correlation
                   (Correlation'First (1) + J - 1,
                    Correlation'First (2) + I - 1);
            begin
               if not (R >= -1.0 and then R <= 1.0) then
                  return
                    Invalid_Result
                      ("correlation", "entries must be in [-1, 1]");
               elsif I = J and then R /= 1.0 then
                  return Invalid_Result ("correlation", "diagonal must be 1");
               elsif R /= S then
                  return Invalid_Result ("correlation", "must be symmetric");
               end if;
               Variance :=
                 Variance
                 + R
                   * (Grad (I)
                      * Inputs (I).Std_Dev
                      * (Grad (J) * Inputs (J).Std_Dev));
            end;
         end loop;
      end loop;
      if Variance < 0.0 then
         return
           Invalid_Result ("correlation", "must be positive semidefinite");
      elsif not H.Is_Finite (Variance) then
         return Failure (API.Missing ("the std_dev is not a finite value"));
      end if;
      for I in 1 .. N loop
         if Inputs (I).Std_Dev > 0.0
           and then Left_By
                      (Positive_Only (I),
                       Inputs (I).Value - 2.0 * Inputs (I).Std_Dev,
                       Inputs (I).Value + 2.0 * Inputs (I).Std_Dev)
         then
            Add (Remark, Name_Of (Names, I));
         end if;
      end loop;
      if Remark.Length = 0 and then Seam_Input in 1 .. N then
         Add (Remark, Name_Of (Names, Seam_Input));
      end if;
      return
        (Success, N, 0, 0, Nominal.Value, H.Sqrt (Variance), Grad, Remark);
   end Propagate;
end Ricemath_Outdoor_Sound.Uncertain;
