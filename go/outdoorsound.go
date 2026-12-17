package outdoorsound

// Version is the version of the ported crate.
const Version = "0.1.1"

// Float is the set of float types the functions accept, as the Float trait of the Rust crate.
type Float interface{ ~float32 | ~float64 }
