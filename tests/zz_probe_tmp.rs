//! Temporary probe of values for the docs; removed after use.
use ricemath_outdoor_sound::absorption::molar_concentration_water_vapour;
use ricemath_outdoor_sound::spreading::point_source_level;
#[test]
fn probe() {
    println!("MCWV(50,293.15,101325)={:?}", molar_concentration_water_vapour(50.0_f64, 293.15, 101_325.0));
    println!("MCWV(-5,293.15,101325)={:?}", molar_concentration_water_vapour(-5.0_f64, 293.15, 101_325.0));
    println!("MCWV(150,293.15,101325)={:?}", molar_concentration_water_vapour(150.0_f64, 293.15, 101_325.0));
    println!("PSL(100,2,50)={:?}", point_source_level(100.0_f64, 2.0, 50.0));
    println!("PSL(100,1,10)={:?}", point_source_level(100.0_f64, 1.0, 10.0));
}
