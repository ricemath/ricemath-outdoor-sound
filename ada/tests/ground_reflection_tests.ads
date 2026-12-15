with AUnit.Test_Fixtures;

package Ground_Reflection_Tests
  with SPARK_Mode => Off
is
   --  Fixture IO and IEEE arithmetic are outside SPARK proof.
   procedure Run (Test : in out AUnit.Test_Fixtures.Test_Fixture'Class);
end Ground_Reflection_Tests;
