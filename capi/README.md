# C library

## Number types

The plain functions take `double`. The `_f32` functions take and return `float` (or
pointers to floats for arrays). Their existing results do not change.

For whole numbers use `_i64`: each real input is `int64_t`. An `int32_t` fits with
no loss. This form is necessary because C converts an `int64_t` to `double` with
no message, even above 2^53. A rounded form rejects an integer that a `double`
cannot represent exactly; it does not silently round 9007199254740993.

For fractions use `_ratio`: each real input is `rm_ratio`, defined as
`struct { int64_t num; int64_t den; }`. Its denominator must be nonzero. Negative
denominators and unreduced fractions are accepted. An integer ratio is checked
as an integer. Other ratios are rounded once to `double` for a rounded formula.
The exact Fresnel formula returns a reduced `rm_ratio`; both its numerator and
its positive denominator must fit in `int64_t`, otherwise the call gives an error.
Rounded formulas return `double`, or the existing complex struct with two doubles.
A complex input is a pointer to two ratios or integers, real part then imaginary
part. Outputs and error detail follow the same pointer rules as the plain calls.
No library allocation is needed.

```c
float single;
rm_ratio fraction;
double rounded;
rm_outdoorsound_fresnel_number_f32(0.5f, 0.25f, &single, NULL); /* single = 4 */
rm_outdoorsound_fresnel_number_ratio((rm_ratio){1, 2}, (rm_ratio){1, 4},
                                    &fraction, NULL); /* fraction = {4, 1} */
rm_outdoorsound_fresnel_number_i64(3, 2, &fraction, NULL); /* fraction = {3, 1} */
rm_outdoorsound_divergence_between_ratio((rm_ratio){1, 1}, (rm_ratio){1, 1},
                                        &rounded, NULL); /* rounded = 0 */
```

The [number-form index](../docs/number-forms.tsv) determines which forms exist. A `-`
in that index never adds a new C form. Ratio and integer forms are absent for
withdrawn formulas and for the barrier point-array function, as stated in the
index. Existing float declarations remain available. These further omissions
come from the present C binding:

- `rm_outdoorsound_path_length_difference_batch_f32`: the present C binding has no batch-array call.
- `rm_outdoorsound_specular_cos_angle_batch_f32`: the present C binding has no batch-array call.
- `rm_outdoorsound_fresnel_number_batch_f32`: the present C binding has no batch-array call.
- `rm_outdoorsound_receiver_level_ratio`: converting an unbounded input array needs caller work storage that the present binding does not carry.
- `rm_outdoorsound_receiver_level_i64`: converting an unbounded input array needs caller work storage that the present binding does not carry.
- `rm_outdoorsound_a_weighted_level_ratio`: converting an unbounded input array needs caller work storage that the present binding does not carry.
- `rm_outdoorsound_a_weighted_level_i64`: converting an unbounded input array needs caller work storage that the present binding does not carry.

See the [C API page](../docs/c-api.md) for build instructions, plain functions, and error details.
