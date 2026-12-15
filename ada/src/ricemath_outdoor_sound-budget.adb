with Ricemath_Outdoor_Sound.Float_Helpers;

package body Ricemath_Outdoor_Sound.Budget is
   package H is new Float_Helpers (Real);
   subtype Result is API.Result;
   Good    : constant Result := (Success, 0, 0, 0.0);
   function Invalid (Name, Reason : String) return Result
   is (Invalid_Input,
       Name'Length,
       Reason'Length,
       (Invalid_Input, Name'Length, Reason'Length, Reason, Name));
   type Check_Kind is (Finite, Positive, Non_Negative);
   function Check (Name : String; X : Real; Rule : Check_Kind) return Result;
   function Check_All (Name : String; Items : API.Real_Array) return Result;
   function Check (Name : String; X : Real; Rule : Check_Kind) return Result is
      Reason : constant String :=
        (if not H.Is_Finite (X)
         then "must be finite"
         elsif Rule = Positive and then X <= 0.0
         then "must be greater than 0"
         elsif Rule = Non_Negative and then X < 0.0
         then "must be at least 0"
         else "");
   begin
      return (if Reason'Length = 0 then Good else Invalid (Name, Reason));
   end Check;
   function First (Left, Right : Result) return Result
   is (if Left.Kind /= Success then Left else Right);
   Reason  : constant String := "the result is not a finite value of the type";
   Missing : constant Status := (No_Value, 0, Reason'Length, Reason);
   function Value (Y : Real) return Result
   is (if H.Is_Finite (Y)
       then (Success, 0, 0, Y)
       else (No_Value, 0, Missing.Reason_Length, Missing));
   function Check_All (Name : String; Items : API.Real_Array) return Result is
   begin
      for X of Items loop
         declare
            Fault : constant Result := Check (Name, X, Finite);
         begin
            if Fault.Kind /= Success then
               return Fault;
            end if;
         end;
      end loop;
      return Good;
   end Check_All;
   function Receiver_Level
     (Sound_Power_Level, Directivity_Correction : Real;
      Attenuations                              : API.Real_Array) return Result
   is
      Fault : constant Result :=
        First
          (Check ("sound_power_level", Sound_Power_Level, Finite),
           First
             (Check ("directivity_correction", Directivity_Correction, Finite),
              Check_All ("attenuations", Attenuations)));
      Sum   : Real := 0.0;
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      for A of Attenuations loop
         Sum := Sum + A;
      end loop;
      return Value ((Sound_Power_Level + Directivity_Correction) - Sum);
   end Receiver_Level;
   function Meteorological_Correction
     (C0, Source_Height, Receiver_Height, Distance : Real) return Result
   is
      Fault : constant Result :=
        First
          (Check ("c0", C0, Non_Negative),
           First
             (Check ("source_height", Source_Height, Non_Negative),
              First
                (Check ("receiver_height", Receiver_Height, Non_Negative),
                 Check ("distance", Distance, Positive))));
      M     : constant Real := 10.0 * (Source_Height + Receiver_Height);
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      return Value (if Distance <= M then 0.0 else C0 * (1.0 - M / Distance));
   end Meteorological_Correction;
   function A_Weighted_Level
     (Band_Levels, A_Corrections : API.Real_Array) return Result
   is
      M     : Real := -H.Infinity;
      Sum   : Real := 0.0;
      Shift : constant Integer := A_Corrections'First - Band_Levels'First;
   begin
      if Band_Levels'Length = 0 then
         return Invalid ("band_levels", "must not be empty");
      end if;
      declare
         Fault : constant Result := Check_All ("band_levels", Band_Levels);
      begin
         if Fault.Kind /= Success then
            return Fault;
         end if;
      end;
      if A_Corrections'Length /= Band_Levels'Length then
         return
           Invalid ("a_corrections", "must match the number of band levels");
      end if;
      declare
         Fault : constant Result := Check_All ("a_corrections", A_Corrections);
      begin
         if Fault.Kind /= Success then
            return Fault;
         end if;
      end;
      for J in Band_Levels'Range loop
         M := H.Maximum (M, Band_Levels (J) + A_Corrections (J + Shift));
      end loop;
      for J in Band_Levels'Range loop
         Sum :=
           Sum
           + H.Exp10
               ((Band_Levels (J) + A_Corrections (J + Shift) - M) / 10.0);
      end loop;
      return Value (M + 10.0 * H.Log10 (Sum));
   end A_Weighted_Level;
   function Ground_Attenuation_Alternative
     (Mean_Height, Distance : Real) return Result
   is
      Fault : constant Result :=
        First
          (Check ("mean_height", Mean_Height, Non_Negative),
           Check ("distance", Distance, Positive));
      G     : Real;
   begin
      if Fault.Kind /= Success then
         return Fault;
      end if;
      G :=
        H.From_F64 (4.8)
        - ((2.0 * Mean_Height) / Distance) * (17.0 + 300.0 / Distance);
      return Value (if G > 0.0 then G else 0.0);
   end Ground_Attenuation_Alternative;
end Ricemath_Outdoor_Sound.Budget;
