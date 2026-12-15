with Ricemath_Outdoor_Sound;

generic
   type Real is digits <>;
   with package API is new Ricemath_Outdoor_Sound.Numerics (Real);
procedure Path_Checks (File : String);
