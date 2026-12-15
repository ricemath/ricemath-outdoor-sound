with Ada.Numerics.Generic_Elementary_Functions;

generic
   type Real is digits <>;
package Ricemath_Outdoor_Sound.Float_Helpers with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   Epsilon  : constant Real := 2.0**(1 - Real'Machine_Mantissa);
   Pi_64    : constant Long_Float := 3.141592653589793;
   Ln_10_64 : constant Long_Float := 2.302585092994046;
   Pi       : constant Real := Real (Pi_64);
   Ln_10    : constant Real := Real (Ln_10_64);
   function Nan return Real;
   function Infinity return Real;
   function Is_Nan (X : Real) return Boolean;
   function Is_Finite (X : Real) return Boolean;
   function From_F64 (X : Long_Float) return Real
   is (Real (X));
   function To_F64 (X : Real) return Long_Float
   is (Long_Float (X));
   function Absolute (X : Real) return Real
   is (abs X);
   function Minimum (X, Y : Real) return Real
   is (if X < Y then X else Y);
   function Maximum (X, Y : Real) return Real
   is (if X > Y then X else Y);
   package Math is new Ada.Numerics.Generic_Elementary_Functions (Real);
   function Sqrt (X : Real) return Real;
   function Exp (X : Real) return Real;
   function Exp_M1 (X : Real) return Real;
   function Ln (X : Real) return Real;
   function Ln_1p (X : Real) return Real;
   function Log10 (X : Real) return Real;
   function Exp10 (X : Real) return Real;
   function Powf (X, Y : Real) return Real;
   function Sin (X : Real) return Real renames Math.Sin;
   function Cos (X : Real) return Real renames Math.Cos;
   function Tanh (X : Real) return Real renames Math.Tanh;
   function Atan2 (Y, X : Real) return Real;
   function Hypot (X, Y : Real) return Real;
end Ricemath_Outdoor_Sound.Float_Helpers;
