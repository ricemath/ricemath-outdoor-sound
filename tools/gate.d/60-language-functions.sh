# Gate steps of OUTSOUND-LANGUAGE-PARITY-AND-C-NAMES: each language has the functions of the C header.
step "language functions: self-test, check, and the names of the C library"
python3 -I tools/check_language_functions.py --self-test
python3 -I tools/check_language_functions.py
python3 -I tools/check_language_functions.py --exports target/release/libricemath_outdoor_sound_capi.so
