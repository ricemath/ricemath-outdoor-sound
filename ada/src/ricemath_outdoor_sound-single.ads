--  Float arithmetic uses IEEE values and is outside SPARK proof.
pragma SPARK_Mode (Off);

package Ricemath_Outdoor_Sound.Single is new
  Ricemath_Outdoor_Sound.Numerics (Float);
