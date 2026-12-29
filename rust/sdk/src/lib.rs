//! Xynolog's Rust SDK: a client of a knowledge base (`client`), with a
//! namespace per flow of the protocol (`namespaces`), each called through its
//! trait (`prelude`), over any transport.
//! Under it: the protocol's types, channels, error codes and timing, as
//! protocol/specs/ states them; the transport contract and the bus client over it; a
//! client's own bus; the shapes a namespace's methods return (`running`,
//! `cached`), the cache its queries answer from and what refreshes it
//! (`cache`, `refresh`), where a client keeps what must outlive it
//! (`storage`), and the stream's place kept with the caches (`resume`); the flows held as state a consumer reads and watches
//! (`state`); a session with a knowledge base and the registry of the ones
//! an application has signed in to (`session`); the sign-ins `xynolog login`
//! keeps, each as a sign-in kept (`sign_in_store`); the media types a knowledge base
//! admits (`media_types`); the readers of a resource's description, and of
//! its bytes as text (`resources`); the views of a knowledge graph's main
//! resource (`knowledge_graph_views`); the launcher's control API
//! (`control`); the languages
//! Xynolog supports (`locales`); the tables the
//! services keep to (`service_tables`), each of their texts filled
//! (`service_texts`), the Archivist's routes and waits
//! (`archivist_http`), and the texts a service or the launcher validates
//! against (`schema_texts`); the tools `xynolog mcp` serves (`mcp_tools`);
//! when a failure is worth another attempt; whether a
//! job is one a claim takes (`job_filter`); where the job queue keeps its
//! jobs (`job_storage`); a worker's side of the job queue: its claims
//! and the jobs it holds (`claims`); what a job is, as whoever asks for one
//! describes it (`job_description`); the readers of an annotation, and the builders of the ones a
//! worker commits (`annotations`); the file that holds the text of another
//! with the place of each word, unpacked, and the text under a rectangle on a
//! page (`anchored_text`);
//! how a knowledge base names its principals and the realm's roles; the bus
//! log; a trace as the wire carries one and as the OpenTelemetry API
//! runs work in it (`trace`); a JSON number as every Xynolog SDK writes
//! it (`json_number`); and where an offset into a text, in code points, meets
//! the text's string (`text_offsets`). It does no HTTP and records no span:
//! `xynolog-http-transport` carries it over a gateway.

// No unsafe code, but on Windows the one call that gives the sign-in store's
// directory its access list (`sign_in_store`), which the system offers only
// as foreign functions.
// On docs.rs, each item a feature adds is labelled with the feature.
#![cfg_attr(docsrs, feature(doc_cfg))]
#![cfg_attr(not(windows), forbid(unsafe_code))]
#![cfg_attr(windows, deny(unsafe_code))]
// What arrives off the wire is never assumed to be what was expected, and
// neither is anything else: the library has no `unwrap` and no `expect`.
#![cfg_attr(not(test), deny(clippy::unwrap_used, clippy::expect_used))]

pub mod anchored_text;
pub mod annotations;
pub mod archivist_http;
mod binary_text;
pub mod bus;
pub mod bus_log;
pub mod cache;
pub mod cached;
pub mod channels;
pub mod claims;
pub mod client;
pub mod control;
pub mod errors;
pub mod event_bus;
pub mod gateway_http;
pub mod identity;
pub mod job_description;
pub mod job_filter;
pub mod job_storage;
pub mod json_number;
mod kept_for_first_reader;
pub mod knowledge_graph_views;
pub mod locales;
pub mod mcp_tools;
pub mod media_types;
pub mod namespaces;
pub mod option_defaults;
pub mod prelude;
// Where this crate's own tests find Protocol's printed tree.
#[cfg(test)]
#[path = "../tests/protocol/mod.rs"]
mod protocol;
// The tree's reader (`xynolog-protocol-data`), compiled in, so that what these
// tests read is of this build's types: the crate's own are of the library its
// dependency builds. The reader names this crate `xynolog`.
#[cfg(test)]
extern crate self as xynolog;
#[cfg(test)]
#[path = "../../protocol-data/src/lib.rs"]
#[allow(dead_code)]
mod protocol_data;
pub mod refresh;
mod required;
pub mod resources;
pub mod resume;
pub mod retry;
mod rfc3339;
pub mod roles;
pub mod running;
pub mod schema_texts;
pub mod service_environment;
pub mod service_groups;
pub mod service_tables;
pub mod service_texts;
pub mod session;
pub mod sign_in_store;
pub mod state;
pub mod state_unit;
pub mod storage;
pub mod telemetry;
#[cfg(feature = "testing")]
pub mod testing;
pub mod text_offsets;
pub mod timing;
pub mod trace;
pub mod transport;
pub mod types;

pub use required::{Bounds, Held, bounds_of, fault_said, read_as};

use std::sync::{Mutex, MutexGuard};

/// What `mutex` guards. A holder that panicked left it as it was, and it is
/// read as it is: nothing here is left half-written across a panic.
pub(crate) fn locked<T: ?Sized>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    mutex
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner())
}
