step "Number forms: f64, f32, uncertain, ratio and integer"
python3 -I tools/gen_number_forms.py --check --complete
python3 -I tools/gen_capi_number_forms.py --check
node --test tests/capi-number-forms.test.mjs
python3 -I tools/gen_wasm_number_forms.py --check
# The focused wasm contract test is run after the module is built by the WebAssembly step.
