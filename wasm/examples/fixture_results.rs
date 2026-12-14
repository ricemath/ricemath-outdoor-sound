//! Native results for every fixture row, for language binding replay.
use ricemath_outdoor_sound::Float;
use ricemath_outdoor_sound_wasm::{FUNCTION_NAMES, Fault, call};
use std::io::{self, Write};

fn bits(values: &[f64]) -> String {
    if values.is_empty() {
        return "-".into();
    }
    values
        .iter()
        .map(|v| format!("{:016x}", v.to_bits()))
        .collect::<Vec<_>>()
        .join(";")
}

fn replay<T: Float>(
    source: &str,
    precision: &str,
    output: &mut impl Write,
) -> Result<usize, Box<dyn core::error::Error>> {
    let mut count = 0;
    for line in source.lines().filter(|s| !s.starts_with('#')).skip(1) {
        let columns: Vec<_> = line.split('\t').collect();
        let [name, variant, arguments, error, ..] = columns.as_slice() else {
            return Err(format!("invalid fixture row: {line}").into());
        };
        let number = FUNCTION_NAMES
            .iter()
            .position(|n| n.to_bytes() == name.as_bytes())
            .ok_or("unknown fixture function")?;
        let mut args = if *arguments == "-" {
            Vec::new()
        } else {
            arguments
                .split(';')
                .map(str::parse::<f64>)
                .collect::<Result<Vec<_>, _>>()?
        };
        if number == 11 {
            args.insert(0, f64::from(u32::try_from(args.len() / 2)?));
        }
        let mut results = Vec::new();
        let (status, field) = match call::<T>(u32::try_from(number)?, &args, &mut results) {
            Ok(()) if *error == "-" => (0, String::new()),
            Err(Fault::Core(fault)) => {
                let detail = fault.detail();
                let field: String = detail
                    .field
                    .iter()
                    .take_while(|c| **c != 0)
                    .map(|c| char::from(c.to_ne_bytes()[0]))
                    .collect();
                let expected = if detail.code & 255 == 1 {
                    format!("InvalidInput:{field}")
                } else if detail.code & 255 == 2 {
                    "NoValue".into()
                } else {
                    return Err(format!("unexpected status {}", detail.code).into());
                };
                if expected != *error {
                    return Err(format!("{name}: expected {error}, got {expected}").into());
                }
                (detail.code, field)
            }
            other => return Err(format!("{name}: expected {error}, got {other:?}").into()),
        };
        count += 1;
        writeln!(
            output,
            "R\t{precision}\t{number}\t{count}:{variant}\t{}\t{}\t{status}\t{}",
            bits(&args),
            bits(&results),
            if field.is_empty() { "-" } else { &field }
        )?;
    }
    Ok(count)
}

fn main() -> Result<(), Box<dyn core::error::Error>> {
    let mut output = io::BufWriter::new(io::stdout().lock());
    let count = replay::<f64>(
        include_str!("../../tests/fixtures/values.tsv"),
        "f64",
        &mut output,
    )? + replay::<f32>(
        include_str!("../../tests/fixtures/values_f32.tsv"),
        "f32",
        &mut output,
    )?;
    writeln!(output, "END {count}")?;
    output.flush()?;
    Ok(())
}
