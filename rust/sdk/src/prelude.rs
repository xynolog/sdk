//! What a caller of a client imports to call its namespaces: the trait of
//! each, as protocol/specs/src/client/surface.json states it.
//!
//! ```
//! use xynolog::prelude::*;
//! ```

// A method is named as Protocol names it (`yield.fromToken` is `from_token`),
// whatever clippy's conventions for such a name expect.
#![allow(clippy::wrong_self_convention)]

include!("generated/namespaces.rs");
