//! Numbered WebAssembly calls for outdoor sound propagation.
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn bad_call_clears_results() {
        let mut out = vec![99.0];
        assert!(call::<f64>(0, &[], &mut out).is_err());
        assert!(out.is_empty());
        assert_eq!(run::<f64>(u32::MAX), RM_OUTDOORSOUND_WASM_BAD_CALL);
    }
}
