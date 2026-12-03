//! The texts of the tables the services keep to (`service_tables`) that are
//! filled, each a function: its placeholders are its parameters, in the order
//! they appear, and it answers the text filled
//! (`archivist_messages_refusals_unassigned_job(channel, job_id, resource_id)`).
//! A number a table states the digits of, as an event file's, is written in
//! them, with leading zeros.

include!("generated/service_texts.rs");
