# Methods: uncertain (src/uncertain.rs)

## Measured

`Measured::new(value, std_dev)` builds a number with a standard deviation. It checks that `std_dev` is finite and not
negative (else `UncertainError::BadStdDev`) and does not check the value; the function that gets it checks its range.
`Measured::exact(value)` has the standard deviation 0. `value()` and `std_dev()` return the two fields. Definition only;
no equation.
