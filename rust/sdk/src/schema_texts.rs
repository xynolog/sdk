//! The texts a service or the launcher validates against, each JSON as
//! Protocol states it: the gateway's and the Archivist's OpenAPI documents, the
//! component schemas as JSON Schema draft 7, and the schemas of the control
//! API's messages and of the stack's documents by their `$id`. Generated from
//! protocol/specs/src.

include!("generated/schema_texts.rs");
