//! Where the Rust crates' tests find Protocol's printed tree, which they read
//! through `xynolog::protocol_data`: the protocol checkout sdk lays it over
//! (scripts/print-protocol.sh), beside rust/, of which each crate that reads
//! it is a directory. The crate's own tests, and those of the crates beside
//! it, take this module by its path.

use std::path::PathBuf;

/// The printed tree's root.
pub fn root() -> PathBuf {
    PathBuf::from(concat!(env!("CARGO_MANIFEST_DIR"), "/../../protocol"))
}
