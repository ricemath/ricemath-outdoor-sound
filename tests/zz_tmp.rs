//! tmp
use ricemath_outdoor_sound::*;
#[test] fn p(){
 let z=barrier_path_difference([0.0_f64,1.0],[20.0,4.0],[50.0,1.5]).unwrap();
 let n=fresnel_number(z,0.343_f64).unwrap();
 let k=kurze_anderson_attenuation(n).unwrap();
 let b=barrier_attenuation(z,0.343_f64,1.0,1.0,1.0).unwrap();
 println!("Z {z:.4} N {n:.4} K {k:.2} B {b:.2}");
 println!("{:.2} {:.2} {:.2} {:.2}",point_source_level(100.0_f64,1.0,50.0).unwrap(),divergence_between(10.0_f64,40.0).unwrap(),point_source_level(100.0_f32,1.0,50.0).unwrap(),receiver_level(100.0_f64,3.0,&[20.0,5.0]).unwrap());
 println!("{:?}",point_source_level(100.0_f64,1.0,0.0));
 println!("{:?}",receiver_level(100.0_f64,3.0,&[f64::NAN]));
 println!("{:?}",divergence_between(10.0_f64,-1.0));
 println!("{:?}",fresnel_number(1.0_f64,0.0));
}
