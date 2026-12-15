package body Ricemath_Outdoor_Sound
  with SPARK_Mode => On
is
   function Display (Fault : Status) return String is
   begin
      case Fault.Kind is
         when Success       =>
            return "";

         when Invalid_Input =>
            return "invalid input " & Fault.Name & ": " & Fault.Reason;

         when No_Value      =>
            return "no value: " & Fault.Reason;
      end case;
   end Display;
   function Display (Fault : Batch_Status) return String is
      Expected : constant String := Natural'Image (Fault.Expected);
      Found    : constant String := Natural'Image (Fault.Found);
   begin
      return
        "length mismatch: expected "
        & Expected (2 .. Expected'Last)
        & ", found "
        & Found (2 .. Found'Last);
   end Display;
end Ricemath_Outdoor_Sound;
