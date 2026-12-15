with Ada.Containers.Indefinite_Vectors;
with Ada.Containers.Vectors;
with Ricemath_Outdoor_Sound;

package Fixtures
  with SPARK_Mode => Off
is
   --  The test reader uses IO, containers and IEEE arithmetic.
   package Fields is new Ada.Containers.Indefinite_Vectors (Positive, String);
   type Row is record
      Line   : Positive;
      Fields : Fixtures.Fields.Vector;
   end record;
   package Rows is new Ada.Containers.Vectors (Positive, Row);
   type Table is tagged record
      Columns : Fields.Vector;
      Rows    : Fixtures.Rows.Vector;
   end record;
   Format_Error : exception;
   function Split
     (Text : String; Separator : Character := ASCII.HT) return Fields.Vector;
   function Read (Path : String) return Table;
   function Column (T : Table; Name : String) return Positive;
   function Number (Field : String) return Long_Float;
   generic
      type Real is digits <>;
      with package API is new Ricemath_Outdoor_Sound.Numerics (Real);
   package Replays is
      type Report is record
         Rows, Error_Rows, X_Rows, Failures : Natural := 0;
         Worst                              : Long_Float := 0.0;
      end record;
      function Arguments (Field : String) return API.Real_Array;
      function Value_OK (Y, O, Scale, K : Long_Float) return Boolean;
      function Error_OK (Want : String; Got : API.Result) return Boolean;
      function Run
        (T        : Table;
         Name     : String;
         Evaluate :
           access function
             (Variant : String; Args : API.Real_Array) return API.Result)
         return Report;
   end Replays;
end Fixtures;
