//! Protocol's printed tree, read into this crate's types (generated/protocol_data.rs,
//! which codegen/lib/loaders/rust.ml writes): each table as its type, each
//! schema by its `$id` and each OpenAPI document as JSON, and each suite of
//! the conformance corpus as its cases, each by name, as JSON.
//!
//! Each loader takes the tree's root, a Protocol checkout the printed tree is
//! laid over, and reads its file there when it is called: a test reads
//! Protocol so, and building against the crate reads none of it. A table's
//! type is the one `types` declares where it declares one; else it is
//! generated here from the table's model, beside its loader. Every table is
//! listed by its loader (`TABLES`), every schema by its `$id`
//! (`schema_ids`), and every case of a suite is in what its loader reads.

#![allow(clippy::enum_variant_names, clippy::large_enum_variant)]

use crate::types;
use crate::types::{Kind, Literal, Signature};
use crate::{constant, union};
use serde_json::Value;
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

/// Why an item of the printed tree was not read.
#[derive(Debug)]
pub enum Error {
    /// Its file could not be read: the tree is not laid at the root, or
    /// lacks it.
    Read {
        file: PathBuf,
        error: std::io::Error,
    },
    /// Its file is not what its type admits.
    Decode {
        file: PathBuf,
        error: serde_json::Error,
    },
    /// The tree has no schema of this `$id`.
    NoSchema(String),
}

impl std::fmt::Display for Error {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            Error::Read { file, error } => {
                write!(f, "{} could not be read: {error}", file.display())
            }
            Error::Decode { file, error } => {
                write!(f, "{} is not read as its type: {error}", file.display())
            }
            Error::NoSchema(id) => write!(f, "the printed tree has no schema {id}"),
        }
    }
}

impl std::error::Error for Error {
    fn source(&self) -> Option<&(dyn std::error::Error + 'static)> {
        match self {
            Error::Read { error, .. } => Some(error),
            Error::Decode { error, .. } => Some(error),
            Error::NoSchema(_) => None,
        }
    }
}

/// A case of a suite of the conformance corpus: its name, and its JSON.
#[derive(Debug, Clone, PartialEq)]
pub struct Case {
    pub name: &'static str,
    pub json: Value,
}

/// The file `file` of the tree laid at `root`, read as a `T`.
fn read<T: serde::de::DeserializeOwned>(root: &Path, file: &str) -> Result<T, Error> {
    let file = root.join(file);
    let text = std::fs::read_to_string(&file).map_err(|error| Error::Read {
        file: file.clone(),
        error,
    })?;
    serde_json::from_str(&text).map_err(|error| Error::Decode { file, error })
}

/// Each of `cases`, a suite's, by name, as JSON.
fn suite(root: &Path, cases: &[(&'static str, &'static str)]) -> Result<Vec<Case>, Error> {
    cases
        .iter()
        .map(|(name, file)| {
            Ok(Case {
                name,
                json: read(root, file)?,
            })
        })
        .collect()
}

/// A member that may be left out, read as stated where it is stated: `null`
/// is `Some` where its type admits `null`, and refused where it does not.
fn stated<'de, D, T>(deserializer: D) -> Result<Option<T>, D::Error>
where
    D: serde::Deserializer<'de>,
    T: serde::Deserialize<'de>,
{
    T::deserialize(deserializer).map(Some)
}

/// A member that may be null and may not be left out, read as stated: `null`
/// is `None`, and the member left out is refused.
fn nullable<'de, D, T>(deserializer: D) -> Result<Option<T>, D::Error>
where
    D: serde::Deserializer<'de>,
    T: serde::Deserialize<'de>,
{
    <Option<T> as serde::Deserialize>::deserialize(deserializer)
}

/// The schema whose `$id` is `id`, as JSON.
pub fn schema(root: &Path, id: &str) -> Result<Value, Error> {
    let (_, file) = SCHEMAS
        .iter()
        .find(|(stated, _)| *stated == id)
        .ok_or_else(|| Error::NoSchema(id.to_owned()))?;
    read(root, file)
}

/// Every schema's `$id`.
pub fn schema_ids() -> impl Iterator<Item = &'static str> {
    SCHEMAS.iter().map(|(id, _)| *id)
}

include!("generated/protocol_data.rs");
