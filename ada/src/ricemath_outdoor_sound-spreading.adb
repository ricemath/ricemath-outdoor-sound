with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Spreading is
   package H is new Float_Helpers (Real);
   subtype Result is API.Result;
   function Invalid (Name, Reason : String) return Result
   is (Invalid_Input,
       Name'Length,
       Reason'Length,
       (Invalid_Input, Name'Length, Reason'Length, Reason, Name));
   function Check
     (Name : String; X : Real; Positive : Boolean := False) return Result
   is (if not H.Is_Finite (X)
       then Invalid (Name, "must be finite")
       elsif Positive and then X <= 0.0
       then Invalid (Name, "must be greater than 0")
       else (Success, 0, 0, 0.0));
   function First (Left, Right : Result) return Result
   is (if Left.Kind /= Success then Left else Right);
   Reason : constant String := "the result is not a finite value of the type";
   function Value (Y : Real) return Result
   is (if H.Is_Finite (Y)
       then (Success, 0, 0, Y)
       else
         (No_Value, 0, Reason'Length, (No_Value, 0, Reason'Length, Reason)));
   function Point_Source_Level
     (Sound_Power_Level, Directivity_Factor, Distance : Real) return Result
   is
      Fault   : constant Result :=
        First
          (Check ("sound_power_level", Sound_Power_Level),
           First
             (Check ("directivity_factor", Directivity_Factor, True),
              Check ("distance", Distance, True)));
      Four_Pi : constant Real := H.Pi * 4.0;
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      return
        Value
          ((Sound_Power_Level + 10.0 * H.Log10 (Directivity_Factor / Four_Pi))
           - 20.0 * H.Log10 (Distance));
   end Point_Source_Level;
   function Divergence_Between
     (Reference_Distance, Distance : Real) return Result
   is
      Fault            : constant Result :=
        First
          (Check ("reference_distance", Reference_Distance, True),
           Check ("distance", Distance, True));
      Ratio, Logarithm : Real;
      Min_Positive     : constant Real :=
        Real'Scaling (1.0, Real'Machine_Emin - 1);
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      Ratio := Distance / Reference_Distance;
      if H.Is_Finite (Ratio) and then Ratio >= Min_Positive then
         Logarithm := H.Log10 (Ratio);
      else
         Logarithm := H.Log10 (Distance) - H.Log10 (Reference_Distance);
      end if;
      return Value (20.0 * Logarithm);
   end Divergence_Between;
   function Line_Source_Level
     (Sound_Power_Level, Distance : Real) return Result
   is
      Fault         : constant Result :=
        First
          (Check ("sound_power_level", Sound_Power_Level),
           Check ("distance", Distance, True));
      Log10_Four_64 : constant Long_Float := 2.0 * 0.3010299956639812;
      Log10_Four    : constant Real := Real (Log10_Four_64);
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      return
        Value (Sound_Power_Level - 10.0 * (H.Log10 (Distance) + Log10_Four));
   end Line_Source_Level;
   function Finite_Line_Source_Level
     (Sound_Power_Level, Distance, Start, Endpoint : Real) return Result
   is
      Fault   : constant Result :=
        First
          (Check ("sound_power_level", Sound_Power_Level),
           First
             (Check ("distance", Distance, True),
              First (Check ("start", Start), Check ("end", Endpoint))));
      Four_Pi : constant Real := H.Pi * 4.0;
      Angle   : Real;
   begin
      if Fault.Kind /= Success then
         return Fault;
      elsif Endpoint <= Start then
         return Invalid ("end", "must be greater than start");
      end if;
      Angle :=
        H.Atan2 (Endpoint - Start, Distance + Start * (Endpoint / Distance));
      return
        Value
          ((Sound_Power_Level + 10.0 * H.Log10 (Angle / Four_Pi))
           - 10.0 * H.Log10 (Distance));
   end Finite_Line_Source_Level;
end Ricemath_Outdoor_Sound.Spreading;
