with Ricemath_Outdoor_Sound.Uncertain;

generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Refraction with SPARK_Mode => Off is
   --  Measured overloads use inputs with a std_dev (package U).
   package U is new Ricemath_Outdoor_Sound.Uncertain (Real, API);
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  c0/(abs g cos theta), m; c0: m/s > 0, g: 1/s, theta: rad, abs < pi/2.
   --  Invalid_Input: first bad input. No_Value: g=0 or nonfinite output.
   function Ray_Radius_Of_Curvature
     (Sound_Speed, Gradient, Launch_Angle : Real) return API.Result;
   --  x(2 sin theta-a x)/(cos theta+sqrt((1-t)(1+t))), m; a=g cos theta/c0,
   --  t=a x-sin theta. Same checks plus x>=0 m; No_Value: turn/nonfinite.
   function Ray_Height
     (Sound_Speed, Gradient, Launch_Angle, Distance : Real) return API.Result;
   --  sqrt hs sqrt(2 H-hs)+sqrt hr sqrt(2 H-hr), m; H=c0/-g.
   --  Invalid_Input: hs,hr>=0 m, c0>0 m/s, g: 1/s; No_Value: g>=0,
   --  height>=H/nonfinite. All inputs are finite; check in argument order.
   function Shadow_Zone_Distance
     (Source_Height, Receiver_Height, Sound_Speed, Gradient : Real)
      return API.Result;
   --  Measured overloads. The value has the bits of the plain call.
   --  Gradient order: the arguments. An exact input (std_dev 0) never makes
   --  the output unavailable.
   function Ray_Radius_Of_Curvature
     (Sound_Speed, Gradient, Launch_Angle : U.Measured;
      Correlation                         : U.Matrix := U.Identity (3))
      return U.Measured_Result;
   function Ray_Height
     (Sound_Speed, Gradient, Launch_Angle, Distance : U.Measured;
      Correlation                                   : U.Matrix :=
        U.Identity (4)) return U.Measured_Result;
   function Shadow_Zone_Distance
     (Source_Height, Receiver_Height, Sound_Speed, Gradient : U.Measured;
      Correlation                                           : U.Matrix :=
        U.Identity (4)) return U.Measured_Result;
end Ricemath_Outdoor_Sound.Refraction;
