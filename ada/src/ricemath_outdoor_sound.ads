package Ricemath_Outdoor_Sound
  with SPARK_Mode => On
is
   Version : constant String := "0.1.1";

   type Status_Kind is (Success, Invalid_Input, No_Value);
   --  Length discriminants keep error text in the value without allocation.
   type Status
     (Kind          : Status_Kind;
      Name_Length   : Natural;
      Reason_Length : Natural)
   is record
      Reason : String (1 .. Reason_Length);
      case Kind is
         when Invalid_Input =>
            Name : String (1 .. Name_Length);

         when Success | No_Value =>
            null;
      end case;
   end record;

   function Display (Fault : Status) return String
   with
     Pre =>
       Fault.Name_Length <= Natural'Last - 16
       and then Fault.Reason_Length <= Natural'Last - 16 - Fault.Name_Length;

   type Batch_Status_Kind is (Length_Mismatch);
   type Batch_Status (Kind : Batch_Status_Kind := Length_Mismatch) is record
      Expected : Natural;
      Found    : Natural;
   end record;
   function Display (Fault : Batch_Status) return String;

   --  Float arithmetic uses IEEE values and is outside SPARK proof.
   generic
      type Real is digits <>;
   package Numerics with SPARK_Mode => Off is
      Reference_Pressure       : constant Real;
      Reference_Temperature    : constant Real;
      Triple_Point_Temperature : constant Real;

      type Complex is record
         Re : Real;
         Im : Real;
      end record;
      type Point is array (1 .. 2) of Real;
      type Real_Array is array (Natural range <>) of Real;
      type Result
        (Kind          : Status_Kind;
         Name_Length   : Natural;
         Reason_Length : Natural)
      is record
         case Kind is
            when Success =>
               Value : Real;

            when Invalid_Input | No_Value =>
               Fault : Status (Kind, Name_Length, Reason_Length);
         end case;
      end record;
      type Complex_Result
        (Kind          : Status_Kind;
         Name_Length   : Natural;
         Reason_Length : Natural)
      is record
         case Kind is
            when Success =>
               Value : Complex;

            when Invalid_Input | No_Value =>
               Fault : Status (Kind, Name_Length, Reason_Length);
         end case;
      end record;
      Pi_64 : constant Long_Float := 3.141592653589793;
      --  Input checks return the first fault in argument order.
      function Invalid (Name, Reason : String) return Result
      is (Invalid_Input,
          Name'Length,
          Reason'Length,
          (Invalid_Input, Name'Length, Reason'Length, Reason, Name));
      function Missing (Reason : String) return Result
      is (No_Value, 0, Reason'Length, (No_Value, 0, Reason'Length, Reason));
      function Value (Y : Real) return Result
      is (if Y >= Real'First and then Y <= Real'Last
          then (Success, 0, 0, Y)
          else Missing ("the result is not a finite value of the type"));
      type Check_Kind is (Finite, Positive, Non_Negative, Angle);
      function Check
        (Name : String; X : Real; Rule : Check_Kind := Finite) return Result
      is (if not (X >= Real'First and then X <= Real'Last)
          then Invalid (Name, "must be finite")
          elsif Rule = Positive and then X <= 0.0
          then Invalid (Name, "must be greater than 0")
          elsif Rule = Non_Negative and then X < 0.0
          then Invalid (Name, "must be at least 0")
          elsif Rule = Angle and then abs X >= Real (Pi_64) * 0.5
          then Invalid (Name, "absolute value must be less than pi/2")
          else (Success, 0, 0, 0.0));
      function First
        (A, B : Result; C, D : Result := (Success, 0, 0, 0.0)) return Result
      is (if A.Kind /= Success
          then A
          elsif B.Kind /= Success
          then B
          elsif C.Kind /= Success
          then C
          else D);
   private
      Reference_Pressure_64       : constant Long_Float := 101_325.0;
      Reference_Temperature_64    : constant Long_Float := 293.15;
      Triple_Point_Temperature_64 : constant Long_Float := 273.16;
      Reference_Pressure          : constant Real :=
        Real (Reference_Pressure_64);
      Reference_Temperature       : constant Real :=
        Real (Reference_Temperature_64);
      Triple_Point_Temperature    : constant Real :=
        Real (Triple_Point_Temperature_64);
   end Numerics;
   package Single is new Numerics (Float);
   package Double is new Numerics (Long_Float);
end Ricemath_Outdoor_Sound;
