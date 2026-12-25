generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Uncertain with SPARK_Mode => Off is
   --  IEEE arithmetic is outside SPARK proof.
   --  A measured number is a value and a standard deviation (std_dev).
   --  A result holds the value, the std_dev, the gradient of the output
   --  for each input (in argument order) and a note.
   Max_Inputs : constant := 6;
   type Measured is record
      Value   : Real;
      Std_Dev : Real := 0.0;
   end record;
   function Exact (Value : Real) return Measured
   is (Value => Value, Std_Dev => 0.0);
   type Measured_Array is array (Positive range <>) of Measured;
   type Real_Array is array (Positive range <>) of Real;
   type Matrix is array (Positive range <>, Positive range <>) of Real;
   function Identity (N : Positive) return Matrix;
   --  The note lists the inputs that are near a limit of their range.
   type Note is private;
   function Image (Item : Note) return String;
   function Near_Limit (Item : Note) return Boolean;
   type Measured_Result
     (Kind          : Status_Kind;
      Count         : Natural;
      Name_Length   : Natural;
      Reason_Length : Natural)
   is record
      case Kind is
         when Success =>
            Value    : Real;
            Std_Dev  : Real;
            Gradient : Real_Array (1 .. Count);
            Remark   : Note;

         when Invalid_Input | No_Value =>
            Fault : Status (Kind, Name_Length, Reason_Length);
      end case;
   end record;
   --  Reading Value, Std_Dev, Gradient or Remark of a failed result raises
   --  Constraint_Error.
   --  Build a result. Nominal is the plain result at the values; Grad holds
   --  the partial derivatives in argument order. Names are the input names
   --  separated by commas. Positive_Only (I) > 0 marks an input that must be
   --  greater than 0: it is near_limit when 2 std_dev reach 0.
   --  Other codes: 2 = at least 0, 3 = in [0, 100], 4 = in (0, 1],
   --  5 = at least 0 with a seam at 0 (also near_limit when the value is
   --  within 2 std_dev of 0, ends included).
   --  6 = in the open range (-pi/2, pi/2), 7 = below 0 (open), 0 = free.
   --  8 = in [0, 1].
   --  Variance = sum g(i) g(j) r(i,j) s(i) s(j); r is the identity by default.
   function Propagate
     (Nominal       : API.Result;
      Inputs        : Measured_Array;
      Names         : String;
      Grad          : Real_Array;
      Positive_Only : Real_Array;
      Correlation   : Matrix;
      Seam_Input    : Natural := 0) return Measured_Result
   with
     Pre =>
       Inputs'First = 1
       and then Grad'First = 1
       and then Positive_Only'First = 1
       and then Inputs'Length <= Max_Inputs
       and then Grad'Length = Inputs'Length
       and then Positive_Only'Length = Inputs'Length;
   --  A complex output has a real and an imaginary part; each has a value,
   --  a std_dev, a gradient (same inputs) and a note.
   type Part (Count : Natural) is record
      Value    : Real;
      Std_Dev  : Real;
      Gradient : Real_Array (1 .. Count);
      Remark   : Note;
   end record;
   type Complex_Measured_Result
     (Kind          : Status_Kind;
      Count         : Natural;
      Name_Length   : Natural;
      Reason_Length : Natural)
   is record
      case Kind is
         when Success =>
            Re : Part (Count);
            Im : Part (Count);

         when Invalid_Input | No_Value =>
            Fault : Status (Kind, Name_Length, Reason_Length);
      end case;
   end record;
   --  Join the results of the two parts; the first failure wins.
   function Combine (Re, Im : Measured_Result) return Complex_Measured_Result;
   --  The real or imaginary part of a plain complex result, as a result.
   function Part_Of (R : API.Complex_Result; Imag : Boolean) return API.Result;
   --  Seam_Input > 0 names the input that is near a seam; it gives the note
   --  when no input is near a limit.
   --  Std is the std_dev of the linear form with gradient Grad.
   function Std
     (Grad : Real_Array; Inputs : Measured_Array; Correlation : Matrix)
      return Real
   with
     Pre =>
       Inputs'First = 1
       and then Grad'First = 1
       and then Grad'Length = Inputs'Length
       and then Correlation'Length (1) = Inputs'Length
       and then Correlation'Length (2) = Inputs'Length;
   --  The output is unavailable (No_Value) for the stated reason.
   function Unavailable (Reason : String) return Measured_Result;
   --  The seam rule of the Rust core. Q decides the branch (Gq is its
   --  gradient), Step is the step of the value across the seam. Outside 2
   --  std_dev of Q the gradient is the active side. Near the seam it is the
   --  side with the larger std_dev, scaled by the step; Seam is then the
   --  input that moves Q most, else 0. Failed is True for a jump.
   procedure Corner
     (Inputs       :     Measured_Array;
      Correlation  :     Matrix;
      Left, Right  :     Real_Array;
      Active_Right :     Boolean;
      Q            :     Real;
      Gq           :     Real_Array;
      Step         :     Real;
      Grad         : out Real_Array;
      Seam         : out Natural;
      Failed       : out Boolean)
   with
     Pre =>
       Inputs'First = 1
       and then Left'First = 1
       and then Right'First = 1
       and then Gq'First = 1
       and then Grad'First = 1
       and then Left'Length = Inputs'Length
       and then Right'Length = Inputs'Length
       and then Gq'Length = Inputs'Length
       and then Grad'Length = Inputs'Length
       and then Correlation'Length (1) = Inputs'Length
       and then Correlation'Length (2) = Inputs'Length;
   --  The input that moves Q most when 0 < Q <= 2 std_dev of Q, else 0.
   function Near_Edge
     (Inputs      : Measured_Array;
      Correlation : Matrix;
      Q           : Real;
      Gq          : Real_Array) return Natural
   with
     Pre =>
       Inputs'First = 1
       and then Gq'First = 1
       and then Gq'Length = Inputs'Length
       and then Correlation'Length (1) = Inputs'Length
       and then Correlation'Length (2) = Inputs'Length;
private
   Text_Size : constant := 192;
   type Note is record
      Length : Natural := 0;
      Text   : String (1 .. Text_Size) := [others => ' '];
   end record;
end Ricemath_Outdoor_Sound.Uncertain;
