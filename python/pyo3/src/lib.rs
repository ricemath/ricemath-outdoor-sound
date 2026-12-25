//! The Python module `pyrmathoutdoorsound._native_pyo3`: the functions of the crate
//! `ricemath-outdoor-sound` and the exception classes of its errors.
#![forbid(unsafe_code)]

mod functions;
mod keep;
mod propagate;

use pyo3::prelude::*;
use ricemath_outdoor_sound::Error;

/// The exception classes, written in Python so that a class can have two bases (for example
/// `OutdoorSoundError` and `ValueError`).
const ERRORS: &core::ffi::CStr = cr#"
class OutdoorSoundError(Exception):
    """Base class of every error of the library."""

    def __init__(self, kind, kind_name, name, reason, message):
        """Keep the kind of the error, the name of the argument and the reason."""
        self.kind = kind
        self.kind_name = kind_name
        self.name = name
        self.reason = reason
        super().__init__(message)


class InvalidInputError(OutdoorSoundError, ValueError):
    """Kind 1: an argument is not valid."""


class NoValueError(OutdoorSoundError, ArithmeticError):
    """Kind 2: the arguments are valid, but the quantity has no finite value."""


for _class in (OutdoorSoundError, InvalidInputError, NoValueError):
    _class.__module__ = "pyrmathoutdoorsound"
del _class
"#;

/// The exception of an error of the crate. Its text is the text of the Rust error.
pub(crate) fn rust_error(module: &Bound<'_, PyModule>, error: &Error) -> PyErr {
    let (class, kind, kind_name, name, reason) = match *error {
        Error::InvalidInput { name, reason } => {
            ("InvalidInputError", 1, "invalid_input", name, reason)
        }
        Error::NoValue { reason } => ("NoValueError", 2, "no_value", "", reason),
        _ => ("OutdoorSoundError", 0, "unknown_error", "", ""),
    };
    module
        .getattr(class)
        .and_then(|class| class.call1((kind, kind_name, name, reason, error.to_string())))
        .map_or_else(|failure| failure, PyErr::from_value)
}

/// The module `pyrmathoutdoorsound._native_pyo3`.
#[cfg_attr(not(feature = "free-threaded"), pymodule(name = "_native_pyo3"))]
#[cfg_attr(
    feature = "free-threaded",
    pymodule(name = "_native_pyo3", gil_used = false)
)]
fn native_pyo3(module: &Bound<'_, PyModule>) -> PyResult<()> {
    module.py().run(ERRORS, Some(&module.dict()), None)?;
    module.add("__version__", ricemath_outdoor_sound::VERSION)?;
    module.add_function(wrap_pyfunction!(propagate::propagate_native, module)?)?;
    functions::register(module)
}
