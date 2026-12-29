//! What a client reports when something fails, under the codes every SDK
//! shares (protocol/specs/src/errors/codes.json, generated here): a transport's failure,
//! which is a server's refusal or a request the gateway never answered; a bus
//! request's, which is the peer's own failure or a fact only this side knows;
//! a followed job's, which failed for good or went silent; and the three
//! together, as a caller meets them. Beside them, what makes a session
//! unusable, a knowledge base a registry was asked for and does not hold,
//! what keeps a person from being signed in, why no annotation is built of a
//! span, and a rectangle that is on no page of a PDF.

use crate::types::{DelegationFailureCode, FailureClass, JobId, PdfCoordinate, RequestFailureCode};
use serde_json::{Map, Value};
use std::fmt;
use std::sync::Arc;
use std::time::Duration;

include!("generated/error_codes.rs");

/// A transport's failure. A server that answered states a status, and the
/// status decides the code; an exchange that ended with no answer has none,
/// and whoever saw it end says which ending it was.
#[derive(Debug, Clone)]
pub struct TransportError {
    pub code: TransportErrorCode,
    /// The HTTP status, when a server stated one.
    pub status: Option<u16>,
    pub message: String,
    /// The wait the refusal's `Retry-After` stated.
    pub retry_after: Option<Duration>,
    /// What an upload's source failed with, when its source failed and said
    /// why: the `TransportError` a produced source's stream gave, or the
    /// `std::io::Error` a held file was opened or read with.
    pub cause: Option<Arc<dyn std::error::Error + Send + Sync>>,
}

/// Failures are equal when they say the same, and their causes are the one
/// failure, or both are absent: a cause is shared by every copy of the
/// failure it caused, and is no value to compare.
impl PartialEq for TransportError {
    fn eq(&self, other: &TransportError) -> bool {
        self.code == other.code
            && self.status == other.status
            && self.message == other.message
            && self.retry_after == other.retry_after
            && match (&self.cause, &other.cause) {
                (Some(cause), Some(other)) => Arc::ptr_eq(cause, other),
                (None, None) => true,
                (Some(_), None) | (None, Some(_)) => false,
            }
    }
}

impl TransportError {
    /// The server answered, and its status decides the code.
    pub fn of_status(
        message: impl Into<String>,
        status: u16,
        retry_after: Option<Duration>,
    ) -> TransportError {
        TransportError {
            code: TransportErrorCode::of_status(status),
            status: Some(status),
            message: message.into(),
            retry_after,
            cause: None,
        }
    }

    /// The exchange ended with no response.
    pub fn without_response(
        message: impl Into<String>,
        code: TransportErrorCode,
    ) -> TransportError {
        TransportError {
            code,
            status: None,
            message: message.into(),
            retry_after: None,
            cause: None,
        }
    }

    /// An upload's source failed: it could not be opened or read, with
    /// `cause`, or it gave other than the bytes it states. Its code is
    /// `error`, and it is never sent again: a source that failed fails
    /// again.
    pub fn of_source(
        failed: impl fmt::Display,
        cause: Option<Arc<dyn std::error::Error + Send + Sync>>,
    ) -> TransportError {
        TransportError {
            code: TransportErrorCode::Error,
            status: None,
            message: format!("the upload's source failed: {failed}"),
            retry_after: None,
            cause,
        }
    }
}

impl fmt::Display for TransportError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.message)
    }
}

impl std::error::Error for TransportError {
    fn source(&self) -> Option<&(dyn std::error::Error + 'static)> {
        self.cause
            .as_deref()
            .map(|cause| cause as &(dyn std::error::Error + 'static))
    }
}

/// Why a bus request did not resolve.
#[derive(Debug, Clone, PartialEq)]
pub struct BusRequestError {
    pub code: BusRequestErrorCode,
    pub message: String,
    /// The failure the peer answered with, when it answered one: its
    /// channel's payload, held to that channel's schema. Every failure
    /// channel's carries `CommandError`'s members, which `code` and `message`
    /// are read from, and some carry more.
    pub failure: Option<Map<String, Value>>,
}

impl BusRequestError {
    pub fn new(code: BusRequestErrorCode, message: impl Into<String>) -> BusRequestError {
        BusRequestError {
            code,
            message: message.into(),
            failure: None,
        }
    }
}

impl fmt::Display for BusRequestError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.message)
    }
}

impl std::error::Error for BusRequestError {}

/// Why a job its client was following ended without a result.
#[derive(Debug, Clone, PartialEq)]
pub struct JobError {
    pub code: JobErrorCode,
    pub job_id: JobId,
    pub message: String,
    /// The failure's class, for a job that failed and whose failure has one,
    /// so that a caller tells "the provider would not answer" (`Withheld`)
    /// from "the job broke" (`Deterministic`) without reading the message.
    /// A cancellation and a stall have none.
    pub failure_class: Option<FailureClass>,
}

impl fmt::Display for JobError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.message)
    }
}

impl std::error::Error for JobError {}

/// A session that is itself unusable: it could not be built, its stored
/// credential could not be validated, or it could not be renewed; or what
/// its client keeps could not be kept or written. What one request met
/// stays with whoever made it.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SessionError {
    pub code: SessionErrorCode,
    pub message: String,
    /// The knowledge base the session was for.
    pub kb_id: Option<String>,
}

impl SessionError {
    pub fn new(code: SessionErrorCode, message: impl Into<String>, kb_id: &str) -> SessionError {
        SessionError {
            code,
            message: message.into(),
            kb_id: Some(kb_id.to_owned()),
        }
    }
}

impl fmt::Display for SessionError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.message)
    }
}

impl std::error::Error for SessionError {}

/// Why a person could not be signed in at the issuer a knowledge base
/// trusts, or a session could not be renewed there.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SignInError {
    pub code: SignInErrorCode,
    pub message: String,
    /// The HTTP status the issuer answered with. None when there was no
    /// answer to read, which is not the issuer refusing: a renewal that got
    /// none is worth another attempt, and one that was refused is not.
    pub status: Option<u16>,
}

impl SignInError {
    pub fn new(code: SignInErrorCode, message: impl Into<String>) -> SignInError {
        SignInError {
            code,
            message: message.into(),
            status: None,
        }
    }

    pub fn answered(code: SignInErrorCode, message: impl Into<String>, status: u16) -> SignInError {
        SignInError {
            code,
            message: message.into(),
            status: Some(status),
        }
    }
}

impl fmt::Display for SignInError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.message)
    }
}

impl std::error::Error for SignInError {}

/// A sign-in succeeded, and the knowledge base it reached could not be
/// registered: it has to say who it is, and nothing stands in for its
/// answer. An identity made up from its address is the error this exists to
/// prevent.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct IdentityUnverifiable {
    pub reason: IdentityUnverifiableReason,
    pub detail: String,
}

impl fmt::Display for IdentityUnverifiable {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.detail)
    }
}

impl std::error::Error for IdentityUnverifiable {}

/// A refusal is the whole of the error: it reads as its code.
impl fmt::Display for SpanRefusal {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(self.as_str())
    }
}

impl std::error::Error for SpanRefusal {}

/// A rectangle [`pdf_fragment`](crate::annotations::pdf_fragment) writes no
/// selector of, since no reader would find it on a page of a PDF: its page is
/// not one from 1 to 9007199254740991, or one of its numbers is not finite. It
/// is the caller's mistake, and has no code.
#[derive(Debug, Clone, PartialEq)]
pub struct InvalidRectangle {
    pub rectangle: PdfCoordinate,
}

impl fmt::Display for InvalidRectangle {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let PdfCoordinate {
            page,
            x,
            y,
            width,
            height,
        } = &self.rectangle;
        write!(
            f,
            "{x},{y},{width},{height} on page {page} is no rectangle on a page of a PDF: \
             the first page is 1 and the last 9007199254740991, and its numbers are finite"
        )
    }
}

impl std::error::Error for InvalidRectangle {}

/// A knowledge base a registry was asked to activate or sign in to and holds
/// no entry of: an id is all it was given, and an entry is an address and a
/// session, which only a sign-in brings. Nothing it holds or keeps was
/// changed. It is the caller's mistake, and has no code.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct UnknownKbError {
    pub kb_id: String,
}

impl fmt::Display for UnknownKbError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "No knowledge base {} is registered: only a sign-in registers one",
            self.kb_id
        )
    }
}

impl std::error::Error for UnknownKbError {}

/// What a caller meets: a request's own failure, the transport's failure to
/// send it, or the failure of a job it was following; on a session's errors
/// stream, what the session says of its own; and a registry's refusal of a
/// knowledge base it does not hold. Each but the last carries its code, as
/// protocol/specs/src/errors/codes.json lists it.
#[derive(Debug, Clone, PartialEq)]
pub enum XynologError {
    Bus(BusRequestError),
    Transport(TransportError),
    Job(JobError),
    Session(SessionError),
    UnknownKb(UnknownKbError),
}

impl XynologError {
    /// The code a failed request's error carries: a bus request's own, or,
    /// for one its transport could not carry or one over HTTP, the
    /// transport's. None for a job's or a session's, which no request fails
    /// with.
    pub fn request_failure_code(&self) -> Option<RequestFailureCode> {
        match self {
            XynologError::Bus(error) => Some(error.code.into()),
            XynologError::Transport(error) => Some(error.code.into()),
            XynologError::Job(_) | XynologError::Session(_) | XynologError::UnknownKb(_) => None,
        }
    }

    /// The HTTP status, when a server stated one.
    pub fn status(&self) -> Option<u16> {
        match self {
            XynologError::Bus(_)
            | XynologError::Job(_)
            | XynologError::Session(_)
            | XynologError::UnknownKb(_) => None,
            XynologError::Transport(error) => error.status,
        }
    }
}

impl fmt::Display for XynologError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            XynologError::Bus(error) => error.fmt(f),
            XynologError::Transport(error) => error.fmt(f),
            XynologError::Job(error) => error.fmt(f),
            XynologError::Session(error) => error.fmt(f),
            XynologError::UnknownKb(error) => error.fmt(f),
        }
    }
}

impl std::error::Error for XynologError {}

/// What a session says on its errors stream: one of its own, or a failure
/// its transport met.
#[derive(Debug, Clone, PartialEq)]
pub enum SessionSaid {
    Session(SessionError),
    Transport(TransportError),
}

impl fmt::Display for SessionSaid {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            SessionSaid::Session(error) => error.fmt(f),
            SessionSaid::Transport(error) => error.fmt(f),
        }
    }
}

impl std::error::Error for SessionSaid {}

/// Why a request did not resolve: the peer's failure or a fact only this
/// side knows, or a failure of the transport that carried it.
#[derive(Debug, Clone, PartialEq)]
pub enum RequestFailure {
    Bus(BusRequestError),
    Transport(TransportError),
}

impl RequestFailure {
    pub fn code(&self) -> RequestFailureCode {
        match self {
            RequestFailure::Bus(error) => error.code.into(),
            RequestFailure::Transport(error) => error.code.into(),
        }
    }
}

impl fmt::Display for RequestFailure {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            RequestFailure::Bus(error) => error.fmt(f),
            RequestFailure::Transport(error) => error.fmt(f),
        }
    }
}

impl std::error::Error for RequestFailure {}

impl From<BusRequestError> for RequestFailure {
    fn from(error: BusRequestError) -> RequestFailure {
        RequestFailure::Bus(error)
    }
}

impl From<TransportError> for RequestFailure {
    fn from(error: TransportError) -> RequestFailure {
        RequestFailure::Transport(error)
    }
}

/// Why a delegated job's follower ended without its result: how the job
/// ended, or why a request of the follower failed (protocol/contract/JOBS.md
/// § Following a job).
#[derive(Debug, Clone, PartialEq)]
pub enum DelegationFailure {
    Job(JobError),
    Bus(BusRequestError),
    Transport(TransportError),
}

impl DelegationFailure {
    pub fn code(&self) -> DelegationFailureCode {
        match self {
            DelegationFailure::Job(error) => error.code.into(),
            DelegationFailure::Bus(error) => error.code.into(),
            DelegationFailure::Transport(error) => error.code.into(),
        }
    }
}

impl fmt::Display for DelegationFailure {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            DelegationFailure::Job(error) => error.fmt(f),
            DelegationFailure::Bus(error) => error.fmt(f),
            DelegationFailure::Transport(error) => error.fmt(f),
        }
    }
}

impl std::error::Error for DelegationFailure {}

impl From<JobError> for DelegationFailure {
    fn from(error: JobError) -> DelegationFailure {
        DelegationFailure::Job(error)
    }
}

impl From<BusRequestError> for DelegationFailure {
    fn from(error: BusRequestError) -> DelegationFailure {
        DelegationFailure::Bus(error)
    }
}

impl From<TransportError> for DelegationFailure {
    fn from(error: TransportError) -> DelegationFailure {
        DelegationFailure::Transport(error)
    }
}

impl From<RequestFailure> for DelegationFailure {
    fn from(failure: RequestFailure) -> DelegationFailure {
        match failure {
            RequestFailure::Bus(error) => DelegationFailure::Bus(error),
            RequestFailure::Transport(error) => DelegationFailure::Transport(error),
        }
    }
}

impl From<DelegationFailure> for XynologError {
    fn from(failure: DelegationFailure) -> XynologError {
        match failure {
            DelegationFailure::Job(error) => XynologError::Job(error),
            DelegationFailure::Bus(error) => XynologError::Bus(error),
            DelegationFailure::Transport(error) => XynologError::Transport(error),
        }
    }
}

impl From<RequestFailure> for XynologError {
    fn from(failure: RequestFailure) -> XynologError {
        match failure {
            RequestFailure::Bus(error) => XynologError::Bus(error),
            RequestFailure::Transport(error) => XynologError::Transport(error),
        }
    }
}

impl From<JobError> for XynologError {
    fn from(error: JobError) -> XynologError {
        XynologError::Job(error)
    }
}

impl From<BusRequestError> for XynologError {
    fn from(error: BusRequestError) -> XynologError {
        XynologError::Bus(error)
    }
}

impl From<TransportError> for XynologError {
    fn from(error: TransportError) -> XynologError {
        XynologError::Transport(error)
    }
}

impl From<SessionError> for XynologError {
    fn from(error: SessionError) -> XynologError {
        XynologError::Session(error)
    }
}

impl From<UnknownKbError> for XynologError {
    fn from(error: UnknownKbError) -> XynologError {
        XynologError::UnknownKb(error)
    }
}

/// The wire code a failed request's peer stated, for a service that answers
/// its own caller with that failure: `peer-unavailable` from a read it
/// depended on reaches the caller as `peer-unavailable`. A failure only this
/// side knows — a timeout, a closed bus, an emit the gateway refused — states
/// none.
pub fn relayed_failure_code(error: &XynologError) -> Option<crate::types::CommandErrorCode> {
    match error {
        XynologError::Bus(error) => error.code.wire(),
        XynologError::Transport(_)
        | XynologError::Job(_)
        | XynologError::Session(_)
        | XynologError::UnknownKb(_) => None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::testing::as_id;
    use serde_json::json;

    /// Each code of a vocabulary is its variant of a code of several, read
    /// from its text and written as it.
    fn round_trips<C, V>(codes: &[V], text: impl Fn(V) -> &'static str)
    where
        C: From<V> + serde::Serialize + serde::de::DeserializeOwned + PartialEq + fmt::Debug,
        V: Copy,
    {
        for &code in codes {
            let said = json!(text(code));
            let read: C = serde_json::from_value(said.clone()).expect("a code reads");
            assert_eq!(read, C::from(code));
            assert_eq!(serde_json::to_value(&read).expect("a code writes"), said);
        }
    }

    #[test]
    fn a_code_of_several_vocabularies_reads_and_writes_as_its_text() {
        round_trips::<RequestFailureCode, _>(
            &BusRequestErrorCode::ALL,
            BusRequestErrorCode::as_str,
        );
        round_trips::<RequestFailureCode, _>(&TransportErrorCode::ALL, TransportErrorCode::as_str);
        round_trips::<DelegationFailureCode, _>(&JobErrorCode::ALL, JobErrorCode::as_str);
        round_trips::<DelegationFailureCode, _>(
            &BusRequestErrorCode::ALL,
            BusRequestErrorCode::as_str,
        );
        round_trips::<DelegationFailureCode, _>(
            &TransportErrorCode::ALL,
            TransportErrorCode::as_str,
        );
    }

    /// The failure that carries `code`: one arm for each vocabulary the union
    /// is made of, so a vocabulary Protocol adds to it fails the build here.
    fn request_failure_carrying(code: RequestFailureCode) -> RequestFailure {
        match code {
            RequestFailureCode::BusRequest(code) => BusRequestError::new(code, "").into(),
            RequestFailureCode::Transport(code) => {
                TransportError::without_response("", code).into()
            }
        }
    }

    /// As `request_failure_carrying`, for the delegation's union.
    fn delegation_failure_carrying(code: DelegationFailureCode) -> DelegationFailure {
        match code {
            DelegationFailureCode::Job(code) => JobError {
                code,
                job_id: as_id("job-1"),
                message: String::new(),
                failure_class: None,
            }
            .into(),
            DelegationFailureCode::BusRequest(code) => BusRequestError::new(code, "").into(),
            DelegationFailureCode::Transport(code) => {
                TransportError::without_response("", code).into()
            }
        }
    }

    #[test]
    fn every_code_of_a_failure_union_is_carried_by_the_failure_of_its_vocabulary() {
        let requests = BusRequestErrorCode::ALL
            .map(RequestFailureCode::from)
            .into_iter()
            .chain(TransportErrorCode::ALL.map(RequestFailureCode::from));
        for code in requests {
            assert_eq!(request_failure_carrying(code).code(), code);
        }
        let delegations = JobErrorCode::ALL
            .map(DelegationFailureCode::from)
            .into_iter()
            .chain(BusRequestErrorCode::ALL.map(DelegationFailureCode::from))
            .chain(TransportErrorCode::ALL.map(DelegationFailureCode::from));
        for code in delegations {
            assert_eq!(delegation_failure_carrying(code).code(), code);
        }
    }

    #[test]
    fn a_code_of_no_vocabulary_it_holds_is_refused() {
        assert!(serde_json::from_value::<RequestFailureCode>(json!("job.failed")).is_err());
        assert!(
            serde_json::from_value::<DelegationFailureCode>(json!("session.construct-failed"))
                .is_err()
        );
    }
}
