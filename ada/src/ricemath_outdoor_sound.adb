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
end Ricemath_Outdoor_Sound;
