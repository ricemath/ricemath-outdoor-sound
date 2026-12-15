with Ada.Text_IO;
with Ricemath_Outdoor_Sound.Float_Helpers;

package body Fixtures
  with SPARK_Mode => Off
is
   use type Ada.Containers.Count_Type;
   package H is new Ricemath_Outdoor_Sound.Float_Helpers (Long_Float);
   function Split
     (Text : String; Separator : Character := ASCII.HT) return Fields.Vector
   is
      Result : Fields.Vector;
      Start  : Positive := Text'First;
   begin
      for I in Text'Range loop
         if Text (I) = Separator then
            Result.Append (Text (Start .. I - 1));
            Start := I + 1;
         end if;
      end loop;
      Result.Append (Text (Start .. Text'Last));
      return Result;
   end Split;
   function Read (Path : String) return Table is
      File : Ada.Text_IO.File_Type;
      T    : Table;
      Line : Natural := 0;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, Path);
      while not Ada.Text_IO.End_Of_File (File) loop
         declare
            Raw   : constant String := Ada.Text_IO.Get_Line (File);
            Last  : constant Natural :=
              (if Raw'Length > 0 and then Raw (Raw'Last) = ASCII.CR
               then Raw'Last - 1
               else Raw'Last);
            Text  : constant String := Raw (Raw'First .. Last);
            Cells : Fields.Vector;
         begin
            Line := Line + 1;
            if Text'Length = 0 or else Text (Text'First) /= '#' then
               Cells := Split (Text);
               if T.Columns.Is_Empty then
                  T.Columns := Cells;
               elsif Cells.Length /= T.Columns.Length then
                  raise Format_Error
                    with
                      Path & " line" & Natural'Image (Line) & ": field count";
               else
                  T.Rows.Append (Row'(Line, Cells));
               end if;
            end if;
         end;
      end loop;
      Ada.Text_IO.Close (File);
      if T.Columns.Is_Empty then
         raise Format_Error with Path & ": no column line";
      end if;
      return T;
   exception
      when others =>
         if Ada.Text_IO.Is_Open (File) then
            Ada.Text_IO.Close (File);
         end if;
         raise;
   end Read;
   function Column (T : Table; Name : String) return Positive is
   begin
      for I in T.Columns.First_Index .. T.Columns.Last_Index loop
         if T.Columns.Element (I) = Name then
            return I;
         end if;
      end loop;
      raise Format_Error with "no column " & Name;
   end Column;
   function Number (Field : String) return Long_Float is
   begin
      if Field = "nan" then
         return H.Nan;
      elsif Field = "inf" then
         return H.Infinity;
      elsif Field = "-inf" then
         return -H.Infinity;
      end if;
      return Long_Float'Value (Field);
   exception
      when Constraint_Error =>
         raise Format_Error with "bad number: " & Field;
   end Number;
   package body Replays is
      Epsilon : constant Long_Float := 2.0**(1 - Real'Machine_Mantissa);
      function Arguments (Field : String) return API.Real_Array is
         Parts  : constant Fields.Vector := Split (Field, ';');
         Result : API.Real_Array (0 .. Natural (Parts.Length) - 1);
      begin
         if Field = "-" then
            return [1 .. 0 => 0.0];
         end if;
         for I in Result'Range loop
            Result (I) := Real (Number (Parts.Element (I + 1)));
         end loop;
         return Result;
      end Arguments;
      function Value_OK (Y, O, Scale, K : Long_Float) return Boolean
      is (abs (Y - O) <= K * (Epsilon * Scale));
      function Matches (T : Table; R : Row; Got : API.Result) return Boolean is
         use Ricemath_Outdoor_Sound;
         function Cell (Name : String) return String
         is (R.Fields.Element (T.Column (Name)));
         Error : constant String := Cell ("error");
      begin
         if Error /= "-" then
            return
              (if Error = "NoValue"
               then Got.Kind = No_Value
               else
                 Got.Kind = Invalid_Input
                 and then "InvalidInput:" & Got.Fault.Name = Error);
         elsif Got.Kind /= Success then
            return False;
         end if;
         declare
            Y     : constant Long_Float := Long_Float (Got.Value);
            O     : constant Long_Float := Number (Cell ("o"));
            Bound : constant Long_Float :=
              Number (Cell ("k")) * (Epsilon * Number (Cell ("scale")));
         begin
            return
              abs (Y - O) <= Bound
              and then (Cell ("x") = "-"
                        or else abs (Y - Number (Cell ("x")))
                                <= Bound + abs (Number (Cell ("x")) - O));
         end;
      end Matches;
   end Replays;
end Fixtures;
