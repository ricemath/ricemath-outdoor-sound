with Ada.Unchecked_Conversion;
with Interfaces;

package body Ricemath_Outdoor_Sound.Float_Helpers
  with SPARK_Mode => Off
is
   --  NaNs and infinities are valid IEEE inputs to these helpers.
   pragma Suppress (Validity_Check);
   function Single_Bits is new
     Ada.Unchecked_Conversion (Interfaces.Unsigned_32, Float);
   function Double_Bits is new
     Ada.Unchecked_Conversion (Interfaces.Unsigned_64, Long_Float);
   function Nan return Real is
   begin
      if Real'Machine_Mantissa = 24 then
         return Real (Single_Bits (16#7FC0_0000#));
      end if;
      return Real (Double_Bits (16#7FF8_0000_0000_0000#));
   end Nan;
   function Infinity return Real is
   begin
      if Real'Machine_Mantissa = 24 then
         return Real (Single_Bits (16#7F80_0000#));
      end if;
      return Real (Double_Bits (16#7FF0_0000_0000_0000#));
   end Infinity;
   function Is_Nan (X : Real) return Boolean
   is (X /= X);
   function Is_Finite (X : Real) return Boolean
   is (X >= Real'First and then X <= Real'Last);
   function Sqrt (X : Real) return Real is
   begin
      if X < 0.0 then
         return Nan;
      end if;
      return Math.Sqrt (X);
   end Sqrt;
   function Exp (X : Real) return Real is
   begin
      return Math.Exp (X);
   exception
      when Constraint_Error =>
         return (if X < 0.0 then 0.0 else Infinity);
   end Exp;
   function Exp_M1 (X : Real) return Real is
      Term : Real := X;
      Sum  : Real := X;
      Next : Real;
   begin
      if abs X > 0.5 then
         return Exp (X) - 1.0;
      end if;
      --  The series avoids subtraction near zero.
      for N in 2 .. 64 loop
         Term := Term * (X / Real (N));
         Next := Sum + Term;
         exit when Next = Sum;
         Sum := Next;
      end loop;
      return Sum;
   end Exp_M1;
   function Ln (X : Real) return Real is
   begin
      if X < 0.0 then
         return Nan;
      elsif X = 0.0 then
         return -Infinity;
      end if;
      return Math.Log (X);
   end Ln;
   function Ln_1p (X : Real) return Real is
      U : constant Real := 1.0 + X;
   begin
      if U = 1.0 then
         return X;
      elsif X <= -1.0 or else not Is_Finite (U) then
         return Ln (U);
      end if;
      --  Correct the rounding lost when forming 1 + X.
      return Ln (U) * (X / (U - 1.0));
   end Ln_1p;
   function Log10 (X : Real) return Real is
   begin
      if X <= 0.0 then
         return Ln (X);
      end if;
      return Math.Log (X, 10.0);
   end Log10;
   function Exp10 (X : Real) return Real
   is (Powf (10.0, X));
   function Powf (X, Y : Real) return Real is
      Odd       : Boolean := False;
      Magnitude : Real;
   begin
      if Y = 0.0 or else X = 1.0 then
         return 1.0;
      elsif Is_Nan (X) or else Is_Nan (Y) then
         return Nan;
      elsif not Is_Finite (Y) then
         if abs X = 1.0 then
            return 1.0;
         end if;
         return (if (abs X > 1.0) = (Y > 0.0) then Infinity else 0.0);
      end if;
      Odd :=
        Y - 2.0 * Real'Truncation (Y / 2.0) /= 0.0
        and then Real'Truncation (Y) = Y;
      if X = 0.0 or else not Is_Finite (X) then
         Magnitude := (if (X = 0.0) = (Y > 0.0) then 0.0 else Infinity);
      elsif X < 0.0 and then Real'Truncation (Y) /= Y then
         return Nan;
      else
         Magnitude := Math."**" (abs X, Y);
      end if;
      return (if Odd then Real'Copy_Sign (Magnitude, X) else Magnitude);
   exception
      when Constraint_Error =>
         Magnitude := (if (abs X > 1.0) = (Y > 0.0) then Infinity else 0.0);
         return (if Odd then Real'Copy_Sign (Magnitude, X) else Magnitude);
   end Powf;
   function Sin (X : Real) return Real is
   begin
      return (if Is_Finite (X) then Math.Sin (X) else Nan);
   end Sin;
   function Cos (X : Real) return Real is
   begin
      return (if Is_Finite (X) then Math.Cos (X) else Nan);
   end Cos;
   function Tanh (X : Real) return Real is
   begin
      if Is_Nan (X) then
         return Nan;
      elsif not Is_Finite (X) then
         return Real'Copy_Sign (1.0, X);
      end if;
      return Math.Tanh (X);
   end Tanh;
   function Atan2 (Y, X : Real) return Real is
   begin
      if Is_Nan (X) or else Is_Nan (Y) then
         return Nan;
      elsif not Is_Finite (Y) then
         if not Is_Finite (X) then
            return
              Real'Copy_Sign
                ((if X > 0.0 then Pi / 4.0 else 3.0 * Pi / 4.0), Y);
         end if;
         return Real'Copy_Sign (Pi / 2.0, Y);
      elsif not Is_Finite (X) then
         return Real'Copy_Sign ((if X > 0.0 then 0.0 else Pi), Y);
      elsif Y = 0.0 then
         return
           Real'Copy_Sign
             ((if Real'Copy_Sign (1.0, X) < 0.0 then Pi else 0.0), Y);
      end if;
      return Math.Arctan (Y, X);
   end Atan2;
   function Hypot (X, Y : Real) return Real is
      A : constant Real := Maximum (abs X, abs Y);
      B : constant Real := Minimum (abs X, abs Y);
   begin
      if A = Infinity or else B = Infinity then
         return Infinity;
      elsif Is_Nan (X) or else Is_Nan (Y) then
         return Nan;
      elsif A = 0.0 then
         return 0.0;
      end if;
      return A * Sqrt (1.0 + (B / A) * (B / A));
   end Hypot;
end Ricemath_Outdoor_Sound.Float_Helpers;
