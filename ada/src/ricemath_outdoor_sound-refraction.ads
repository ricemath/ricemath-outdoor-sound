generic
   type Real is digits <>;
   with package API is new Numerics (Real);
package Ricemath_Outdoor_Sound.Refraction with SPARK_Mode => Off is
   --  IEEE arithmetic and elementary functions are outside SPARK proof.
   --  c0 / (abs g cos theta), m; c0: m/s > 0, g: 1/s, theta: rad.
   --  Invalid_Input: first nonfinite or abs theta >= pi/2; No_Value: g=0,
   --  nonfinite output. The height function adds distance (m, >= 0).
   function Ray_Radius_Of_Curvature
     (Sound_Speed, Gradient, Launch_Angle : Real) return API.Result;
   --  x (2 sin theta - a x) / (cos theta + sqrt ((1-t)(1+t))), metres.
   --  a = g cos theta / c0; t = a x - sin theta; x in metres, >= 0.
   --  Invalid_Input as above; No_Value: vertical turn or nonfinite output.
   function Ray_Height
     (Sound_Speed, Gradient, Launch_Angle, Distance : Real) return API.Result;
   --  sqrt hs sqrt (2 H - hs) + sqrt hr sqrt (2 H - hr), metres; H = c0/-g.
   --  Invalid_Input: first bad hs, hr (metres, >= 0), c0 (m/s, > 0), g (1/s).
   --  All inputs are finite. No_Value: g >= 0, height >= H, non-finite output.
   function Shadow_Zone_Distance
     (Source_Height, Receiver_Height, Sound_Speed, Gradient : Real)
      return API.Result;
end Ricemath_Outdoor_Sound.Refraction;
