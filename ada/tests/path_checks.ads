with Ricemath_Outdoor_Sound;

generic
   type Real is digits <>;
   with package API is new Ricemath_Outdoor_Sound.Numerics (Real);
package Path_Checks with SPARK_Mode => Off is
   --  IEEE arithmetic and fixture IO are outside SPARK proof.
   procedure Run (File : String);
end Path_Checks;
