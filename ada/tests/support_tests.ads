with AUnit.Test_Fixtures;
with AUnit.Test_Suites;

package Support_Tests
  with SPARK_Mode => Off
is
   --  Tests exercise IEEE arithmetic and file IO.
   type Fixture is new AUnit.Test_Fixtures.Test_Fixture with null record;
   procedure Check_Reader (Test : in out Fixture);
   procedure Check_Math (Test : in out Fixture);
   procedure Check_Replay (Test : in out Fixture);
   procedure Add_To_Suite (Tests : AUnit.Test_Suites.Access_Test_Suite);
end Support_Tests;
