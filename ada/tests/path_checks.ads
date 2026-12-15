with Ricemath_Outdoor_Sound;

generic
   type Real is digits <>;
   with package API is new Ricemath_Outdoor_Sound.Numerics (Real);
   --  IEEE arithmetic and fixture IO are outside SPARK proof.
procedure Path_Checks (File : String)
with SPARK_Mode => Off;
