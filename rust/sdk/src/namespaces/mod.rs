//! The namespaces of a client (`crate::client::XynologClient`), one per flow
//! of the protocol and four beside them: `frame`, `browse`, `mark`, `bind`,
//! `gather`, `match_`, `yield_` and `beckon`; and `job`, `conversation`,
//! `auth` and `system`.
//!
//! Each is the crate's own type, implementing its namespace's trait of
//! `crate::prelude`, which protocol/specs/src/client/surface.json states: a
//! caller reaches a namespace's methods through its trait. Every method
//! returns one of nine shapes, and its name, its parameters, its shape and
//! what calling it does first are a row of the table, which every SDK is
//! held to:
//!
//! - a `Future` of a `Result`: asked once, answered once;
//! - a `Running`: a long-running operation, its reports and its final value;
//! - a `Delegation`: a job another party does, its events and its completion;
//! - an `Upload`: an upload's progress and what the knowledge base answered it
//!   with;
//! - a `Cached`: a query, sent when its `fresh` is called;
//! - a `Claims`: a worker's claims, and each job it comes to hold;
//! - a `Result` of `()`: a signal, fire-and-forget, whose payload that
//!   cannot be written is refused in the call;
//! - a `Future` of an `Option<u64>`: a drive at the other participants, and
//!   how many the gateway reached;
//! - a typed stream: one channel's events, from now on.

mod auth;
mod beckon;
mod bind;
mod browse;
mod conversation;
mod follow;
mod frame;
mod gather;
mod job;
mod mark;
mod match_;
mod refresher;
mod system;
mod yield_;

pub(crate) use auth::Auth;
pub(crate) use beckon::Beckon;
pub(crate) use bind::Bind;
pub(crate) use browse::Browse;
pub use browse::WholeKey;
pub(crate) use conversation::Conversation;
pub use follow::Delegation;
pub(crate) use frame::Frame;
pub(crate) use gather::Gather;
pub(crate) use job::Job;
pub(crate) use mark::Mark;
pub(crate) use match_::Match;
pub(crate) use refresher::Refresher;
pub(crate) use system::System;
pub(crate) use yield_::Yield;
