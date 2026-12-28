//! A knowledge base's bus over its gateway's HTTP transport
//! (protocol/contract/TRANSPORT-HTTP.md), as `xynolog::transport::Transport`: one
//! stream, `POST /bus/subscribe`, naming the client's global channels and an
//! entry per resource scope it holds, and `POST /bus/emit` for what it sends.
//! The gateway's own operations ride plain request and response.
//!
//! The stream is `crate::actor`'s. What crosses the wire is observed here, as
//! every Xynolog transport observes it: each emit is logged (`[bus EMIT]`),
//! counted (`xynolog.bus.sent`) and sent in a `bus.emit` span whose trace
//! context travels as `traceparent`; each frame received is logged
//! (`[bus RECV]`), its trace lifted off the payload (`TRACE_FIELD`), and
//! marked by a `bus.recv` span in the trace it was sent under.

use crate::actor::{self, Command};
use rand_core::Rng;
use serde::Deserialize;
use serde::de::DeserializeOwned;
use serde_json::{Map, Value};
use std::collections::HashMap;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex, MutexGuard};
use std::time::Duration;
use tokio::sync::{broadcast, mpsc, oneshot, watch};
use xynolog::bus_log::bus_log;
use xynolog::channels::RESOURCE_SCOPED_CHANNELS;
use xynolog::errors::{BusRequestError, TransportError, TransportErrorCode};
use xynolog::event_bus::EventBus;
use xynolog::gateway_http::{
    self, EMIT_ON_BUS, GET_CURRENT_USER, Method, REQUEST_HEADER_IDEMPOTENCY_KEY, Route,
    representation_target_with_media_token,
};
use xynolog::retry::{self, RetryFacts, retry_after, retry_with_backoff};
use xynolog::timing;
use xynolog::transport::{
    BoxFuture, Events, FailureListener, FailureStream, Failures, FrameHub, Frames,
    GatewayOperations, PendingReply, ReplyRouter, ResourceHold, Transport, unsubscribed,
};
use xynolog::types::ServiceTelemetryLogLinesBusOpsItem;
use xynolog::types::TraceCarrier;
use xynolog::types::{
    BusEmitAccepted, BusEmitRequest, ErrorResponse, HealthResponse, LimitRefusal, LimitRefusalCode,
    MediaTokenRequest, MediaTokenResponse, MediaUrl, ProtectedResourceMetadata, StatusResponse,
    UserResponse,
};
use xynolog::types::{ConnectionState, Envelope};
use xynolog::types::{Fault, FrameRefusalReason};
use xynolog::types::{ResourceId, Schema};

pub use xynolog::timing::TransportTiming;

/// A key for one emit or one upload, made before its first attempt: sent as
/// its `Idempotency-Key`, the same on every attempt at it, so a request sent
/// again is not carried out twice.
pub(crate) fn idempotency_key() -> String {
    uuid::Uuid::new_v4().to_string()
}

/// What a request other than one whose credential was refused is sent again
/// on, once.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Resent {
    /// What `retry::TRANSPORT` says is worth it and safe: a status that
    /// promises recovery, or no answer at all.
    AsTheRuleSays,
    /// No answer at all, its connection failed or closed before any
    /// response, and never a status: a session's ask of who its token is,
    /// which a 503 answers (protocol/specs/src/session/cases.json `startup`).
    #[cfg(feature = "sign-in")]
    OnlyUnanswered,
}

/// A request the gateway did not answer by its deadline.
fn unanswered(method: &reqwest::Method, path: &str, deadline: Duration) -> TransportError {
    TransportError::without_response(
        format!(
            "{method} {path} got no answer within {}ms",
            deadline.as_millis()
        ),
        TransportErrorCode::Unavailable,
    )
}

/// What every SDK says of a declared body or a frame that is no JSON, or
/// that serde refuses with no fault the table states (`xynolog::fault_said`
/// says the rest): the value itself is malformed.
pub(crate) fn malformed() -> String {
    Fault {
        member: String::new(),
        reason: FrameRefusalReason::Malformed,
    }
    .to_string()
}

/// The body of an answer read as `T`, the generated type of its declared
/// schema, or what every SDK says of the first fault that keeps it from
/// being one.
pub(crate) fn declared<T: DeserializeOwned + Schema>(body: &[u8]) -> Result<T, String> {
    let mut value: Value = serde_json::from_slice(body).map_err(|_| malformed())?;
    if let Some(said) = xynolog::fault_said::<T>(&mut value) {
        return Err(said);
    }
    serde_json::from_value(value).map_err(|_| malformed())
}

/// The SDK's deadline on one request to the gateway or an issuer: its
/// sending and the read of its answer together. It is kept on the SDK's own
/// timer and never handed to reqwest, so a timeout the caller's own client
/// keeps (its `timeout`, `connect_timeout` or `read_timeout`) fails as that
/// client's error, said as it is, and is never said to be this deadline.
#[derive(Clone, Copy)]
pub(crate) struct Deadline {
    within: Duration,
    due: tokio::time::Instant,
}

impl Deadline {
    /// The deadline `within` from now.
    pub(crate) fn from_now(within: Duration) -> Deadline {
        Deadline {
            within,
            due: tokio::time::Instant::now() + within,
        }
    }

    /// What `step`, a part of the request, came to before the deadline.
    pub(crate) async fn met<T>(
        self,
        step: impl Future<Output = Result<T, reqwest::Error>>,
    ) -> Result<T, Unanswered> {
        match tokio::time::timeout_at(self.due, step).await {
            Ok(done) => done.map_err(Unanswered::Failed),
            Err(_) => Err(Unanswered::Late(self.within)),
        }
    }
}

/// Why a request got no answer: the SDK's deadline passed, or what kept it
/// from being sent or answered, a timeout of the caller's own client among
/// it. Shown, it is how the sentence about that request ends.
#[derive(Debug)]
pub(crate) enum Unanswered {
    Late(Duration),
    Failed(reqwest::Error),
}

impl std::fmt::Display for Unanswered {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            Unanswered::Late(within) => write!(f, " within {}ms", within.as_millis()),
            Unanswered::Failed(error) => write!(f, ": {error}"),
        }
    }
}

/// How a transport renews its token when the gateway refuses the one it has:
/// renew it at its source, and say what it is now. `None` when it could not
/// be renewed. It is told `refused`, the token the refused request carried,
/// `None` when it carried none: a refresher that holds another token by then,
/// because a renewal already answered an earlier refusal of that one, says the
/// token it holds and renews nothing. Whoever implements this also feeds the
/// transport's token, so the token has one source.
pub trait TokenRefresher: Send + Sync + 'static {
    fn refresh<'a>(&'a self, refused: Option<&'a str>) -> BoxFuture<'a, Option<String>>;
}

pub struct HttpTransportConfig {
    /// The gateway's origin.
    pub base_url: String,
    /// The token every request carries: the current one, and each one after
    /// it. With none the transport sends nothing and waits for one.
    pub token: watch::Receiver<Option<String>>,
    /// Asked once per outage when the stream's credential is refused, and
    /// once per request whose credential is refused: a 401, or a 429
    /// `refusal-rate`. With none, a refused credential is final at once.
    pub refresher: Option<Arc<dyn TokenRefresher>>,
    /// The global channels the stream names: a full client names every
    /// channel a client hears (`xynolog::channels::BRIDGED_CHANNELS`); a
    /// process that awaits only some operations names their reply channels,
    /// and is not sent every other client's replies. Nothing is assumed: a
    /// transport hears what it is given.
    pub channels: Vec<String>,
    pub http: reqwest::Client,
    pub timing: TransportTiming,
    /// What the jitter of the stream's reconnects and of each emit's retries
    /// is drawn from; the system's source when none is given.
    pub random: Option<Arc<Mutex<dyn Rng + Send>>>,
}

pub(crate) fn locked<T>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    mutex
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner())
}

/// What the transport's handle and its stream both hold.
pub(crate) struct Shared {
    pub base_url: String,
    pub http: reqwest::Client,
    pub token: watch::Receiver<Option<String>>,
    pub refresher: Option<Arc<dyn TokenRefresher>>,
    /// This client's address for correlated replies: one per transport, not
    /// per connection, so both streams of a handoff present the same one.
    pub client_id: String,
    pub global: Vec<String>,
    pub timing: TransportTiming,
    pub random: Option<Arc<Mutex<dyn Rng + Send>>>,
    pub hub: FrameHub,
    pub router: Arc<ReplyRouter>,
    /// The error stream, open before `HttpTransport::new` returns, so a
    /// failure reported before anyone has asked to hear failures is kept for
    /// the first who does; `None` once closed.
    pub failures: Mutex<Option<FailureStream>>,
    pub bridges: Mutex<Vec<Arc<EventBus>>>,
}

impl Shared {
    /// What a transport's requests are made with. No stream is opened by
    /// this: `HttpTransport::new` starts the task that holds one.
    pub fn new(config: HttpTransportConfig) -> Shared {
        Shared {
            base_url: config.base_url.trim_end_matches('/').to_owned(),
            http: config.http,
            token: config.token,
            refresher: config.refresher,
            client_id: uuid::Uuid::new_v4().to_string(),
            global: config.channels,
            timing: config.timing,
            random: config.random,
            hub: FrameHub::new(),
            router: ReplyRouter::new(),
            failures: Mutex::new(Some(FailureStream::new())),
            bridges: Mutex::new(Vec::new()),
        }
    }

    /// Who the gateway says this token is.
    pub async fn current_user(&self) -> Result<UserResponse, TransportError> {
        self.answer(
            method_of(&GET_CURRENT_USER),
            GET_CURRENT_USER.path,
            true,
            |request| request,
        )
        .await
    }

    /// Who the gateway says this token is, asked as a session asks it of the
    /// token it starts with: sent once more only when it got no answer at
    /// all, never on a status, so that the two are one ask.
    #[cfg(feature = "sign-in")]
    pub(crate) async fn whose_token(&self) -> Result<UserResponse, TransportError> {
        self.answered(
            method_of(&GET_CURRENT_USER),
            GET_CURRENT_USER.path,
            true,
            Some(self.timing.http_request_timeout),
            Resent::OnlyUnanswered,
            |builder| std::future::ready(Ok(builder)),
        )
        .await
    }

    pub fn current_token(&self) -> Option<String> {
        self.token
            .borrow()
            .clone()
            .filter(|token| !token.is_empty())
    }

    /// Report a failure on the error stream, and hand it back for its caller.
    pub fn failed(&self, error: TransportError) -> TransportError {
        if let Some(failures) = locked(&self.failures).as_ref() {
            failures.report(&error);
        }
        error
    }

    /// The token to send a request again with once `refused` was refused:
    /// the refresher's, asked once. None when there is no refresher, or it
    /// gives no token or the one refused.
    async fn renewal(&self, refused: Option<&str>) -> Option<String> {
        let refresher = self.refresher.as_ref()?;
        refresher
            .refresh(refused)
            .await
            .filter(|renewed| Some(renewed.as_str()) != refused)
    }

    /// One request and its answer. A request whose credential is refused is
    /// sent again once, at once, with a renewed token that is not the one
    /// refused, on any method; it is never retried. Any other request is
    /// made a second time when that is worth it and safe
    /// (`retry::TRANSPORT`): a status that promises recovery, or no answer
    /// at all, on a method that cannot cause a second effect or a request
    /// that carries an `Idempotency-Key`. A failure is reported on the error
    /// stream as it is returned.
    ///
    /// An attempt whose answer has not begun by the transport's deadline
    /// (`TransportTiming::http_request_timeout`) fails as one that got no
    /// answer, and is not made again: the gateway has the request, and may
    /// yet act on it.
    pub async fn send(
        &self,
        method: reqwest::Method,
        path: &str,
        authenticated: bool,
        build: impl Fn(reqwest::RequestBuilder) -> reqwest::RequestBuilder,
    ) -> Result<reqwest::Response, TransportError> {
        self.exchange(
            method,
            path,
            authenticated,
            Some(self.timing.http_request_timeout),
            Resent::AsTheRuleSays,
            |builder| std::future::ready(Ok(build(builder))),
        )
        .await
    }

    /// A read of what `path` holds in the one media type `accept`, sent as
    /// `send` sends one. Some of what the gateway refuses is an answer to it,
    /// so its caller is told what the gateway said, and reports what is none.
    pub async fn read_as(&self, path: &str, accept: &str) -> Result<reqwest::Response, Refused> {
        self.exchanged(
            reqwest::Method::GET,
            path,
            true,
            Some(self.timing.http_request_timeout),
            Resent::AsTheRuleSays,
            |builder| std::future::ready(Ok(builder.header(reqwest::header::ACCEPT, accept))),
        )
        .await
    }

    /// `send`, with the deadline stated, `None` waiting for as long as it
    /// takes, and each sending's request made by `build`, which may fail
    /// before anything is sent: its failure is reported and returned, and
    /// nothing is sent again.
    async fn exchange<Built>(
        &self,
        method: reqwest::Method,
        path: &str,
        authenticated: bool,
        deadline: Option<Duration>,
        resent: Resent,
        build: impl Fn(reqwest::RequestBuilder) -> Built,
    ) -> Result<reqwest::Response, TransportError>
    where
        Built: Future<Output = Result<reqwest::RequestBuilder, TransportError>>,
    {
        self.exchanged(method, path, authenticated, deadline, resent, build)
            .await
            .map_err(|refused| self.failed(refused.failure))
    }

    /// `exchange`, whose failure is not reported yet.
    async fn exchanged<Built>(
        &self,
        method: reqwest::Method,
        path: &str,
        authenticated: bool,
        deadline: Option<Duration>,
        resent: Resent,
        build: impl Fn(reqwest::RequestBuilder) -> Built,
    ) -> Result<reqwest::Response, Refused>
    where
        Built: Future<Output = Result<reqwest::RequestBuilder, TransportError>>,
    {
        let url = format!("{}{path}", self.base_url);
        let mut token = self.current_token();
        let mut retried = false;
        let mut renewed = false;
        loop {
            let mut request = build(self.http.request(method.clone(), &url)).await?;
            if authenticated && let Some(token) = &token {
                request = request.bearer_auth(token);
            }
            if let Some(TraceCarrier {
                traceparent,
                tracestate,
            }) = xynolog::trace::active_trace()
            {
                request = request.header("traceparent", traceparent);
                if let Some(tracestate) = tracestate {
                    request = request.header("tracestate", tracestate);
                }
            }
            let request = request.build();
            let keyed = request.as_ref().is_ok_and(|request| {
                request
                    .headers()
                    .contains_key(REQUEST_HEADER_IDEMPOTENCY_KEY)
            });
            let sending = async {
                match request {
                    Ok(request) => self.http.execute(request).await,
                    Err(error) => Err(error),
                }
            };
            let sent = match deadline {
                Some(deadline) => match tokio::time::timeout(deadline, sending).await {
                    Ok(sent) => sent,
                    Err(_) => return Err(unanswered(&method, path, deadline).into()),
                },
                None => sending.await,
            };
            let response = match sent {
                Ok(response) => response,
                Err(error) => {
                    // What the body failed with is its source's, never the
                    // network's, and a source that failed fails again.
                    if let Some(failed) = body_failure(&error) {
                        return Err(failed.into());
                    }
                    if !retried
                        && retry::TRANSPORT.retryable(&RetryFacts {
                            status: Some(503),
                            method: Some(method.as_str()),
                            keyed,
                            code: None,
                        })
                    {
                        retried = true;
                        tokio::time::sleep(timing::REQUEST_RETRY_PAUSE).await;
                        continue;
                    }
                    return Err(TransportError::without_response(
                        format!("{method} {path} got no answer: {error}"),
                        TransportErrorCode::Unavailable,
                    )
                    .into());
                }
            };
            if response.status().is_success() {
                return Ok(response);
            }
            let status = response.status().as_u16();
            let stated_wait = stated_wait(&response);
            // A refusal's body is read within the deadline too: one not read
            // by then is a refusal that says nothing.
            let body = match deadline {
                Some(deadline) => tokio::time::timeout(deadline, response.json::<Value>())
                    .await
                    .ok()
                    .and_then(Result::ok),
                None => response.json::<Value>().await.ok(),
            };
            let message = gateway_words(body.as_ref()).unwrap_or_else(|| {
                // Worded as the TypeScript transport words it.
                let reason = reqwest::StatusCode::from_u16(status)
                    .ok()
                    .and_then(|code| code.canonical_reason())
                    .unwrap_or_default();
                format!("HTTP {status}: {reason}")
            });
            let failure = refusal(message, status, stated_wait, body.as_ref());
            if failure.code == TransportErrorCode::Unauthorized {
                if !renewed && let Some(fresh) = self.renewal(token.as_deref()).await {
                    token = Some(fresh);
                    renewed = true;
                    continue;
                }
            } else if !retried
                && resent == Resent::AsTheRuleSays
                && retry::TRANSPORT.retryable(&RetryFacts {
                    status: Some(status),
                    method: Some(method.as_str()),
                    keyed,
                    code: None,
                })
            {
                retried = true;
                tokio::time::sleep(
                    timing::REQUEST_RETRY_PAUSE.max(stated_wait.unwrap_or_default()),
                )
                .await;
                continue;
            }
            return Err(Refused {
                failure,
                said: body,
            });
        }
    }

    /// The same, read as the JSON the operation answers. The answer, once
    /// begun, is read within the same deadline.
    pub async fn answer<T: DeserializeOwned + Schema>(
        &self,
        method: reqwest::Method,
        path: &str,
        authenticated: bool,
        build: impl Fn(reqwest::RequestBuilder) -> reqwest::RequestBuilder,
    ) -> Result<T, TransportError> {
        self.answered(
            method,
            path,
            authenticated,
            Some(self.timing.http_request_timeout),
            Resent::AsTheRuleSays,
            |builder| std::future::ready(Ok(build(builder))),
        )
        .await
    }

    /// `answer` with no deadline, for an upload: how long one takes is how
    /// large the resource is. Each sending's request is made by `build`,
    /// which opens what it sends, and may fail before anything is sent: its
    /// failure is reported and returned, and nothing is sent again.
    pub async fn answer_at_length<T: DeserializeOwned + Schema, Built>(
        &self,
        method: reqwest::Method,
        path: &str,
        authenticated: bool,
        build: impl Fn(reqwest::RequestBuilder) -> Built,
    ) -> Result<T, TransportError>
    where
        Built: Future<Output = Result<reqwest::RequestBuilder, TransportError>>,
    {
        self.answered(
            method,
            path,
            authenticated,
            None,
            Resent::AsTheRuleSays,
            build,
        )
        .await
    }

    async fn answered<T: DeserializeOwned + Schema, Built>(
        &self,
        method: reqwest::Method,
        path: &str,
        authenticated: bool,
        deadline: Option<Duration>,
        resent: Resent,
        build: impl Fn(reqwest::RequestBuilder) -> Built,
    ) -> Result<T, TransportError>
    where
        Built: Future<Output = Result<reqwest::RequestBuilder, TransportError>>,
    {
        let response = self
            .exchange(method.clone(), path, authenticated, deadline, resent, build)
            .await?;
        let status = response.status().as_u16();
        let read = match deadline {
            Some(deadline) => tokio::time::timeout(deadline, response.bytes())
                .await
                .map_err(|_| self.failed(unanswered(&method, path, deadline)))?,
            None => response.bytes().await,
        };
        let body = read.map_err(|error| {
            self.failed(TransportError::without_response(
                format!("{method} {path} got no answer: {error}"),
                TransportErrorCode::Unavailable,
            ))
        })?;
        declared(&body).map_err(|said| {
            self.failed(TransportError {
                code: TransportErrorCode::Error,
                status: Some(status),
                message: format!("{method} {path} answered what is not its declared body: {said}"),
                retry_after: None,
                cause: None,
            })
        })
    }

    /// One emit: `POST /bus/emit`, each attempt bounded by `EMIT_TIMEOUT`,
    /// made again inside the emit budget when a limit refused it, the
    /// gateway said it will recover, or nothing answered; no sooner than a
    /// refusal's `Retry-After`. An emit whose credential is refused is never
    /// retried: it is sent again once, at once, with a renewed token that is
    /// not the one refused, under a budget of its own. Any other refusal is
    /// final. Every attempt, the renewed one too, carries the emit's one
    /// `Idempotency-Key`. The body is written as `xynolog::json_number`
    /// writes JSON, each number as every Xynolog SDK writes it.
    async fn emit(&self, body: &BusEmitRequest) -> Result<Option<u64>, TransportError> {
        let body = match xynolog::json_number::to_string(body) {
            Ok(written) => bytes::Bytes::from(written),
            Err(error) => {
                return Err(self.failed(TransportError::without_response(
                    format!("an emit that does not serialize: {error}"),
                    TransportErrorCode::Error,
                )));
            }
        };
        let url = format!("{}{}", self.base_url, EMIT_ON_BUS.path);
        let trace = xynolog::trace::active_trace();
        let key = idempotency_key();
        let mut token = self.current_token();
        let mut renewed = false;
        loop {
            let sent = token.as_deref();
            let attempt = || async {
                let mut request = self
                    .http
                    .request(method_of(&EMIT_ON_BUS), &url)
                    .bearer_auth(sent.unwrap_or_default())
                    .header(REQUEST_HEADER_IDEMPOTENCY_KEY, key.as_str())
                    .timeout(timing::EMIT_TIMEOUT)
                    .header(reqwest::header::CONTENT_TYPE, "application/json")
                    .body(body.clone());
                if let Some(TraceCarrier {
                    traceparent,
                    tracestate,
                }) = &trace
                {
                    request = request.header("traceparent", traceparent);
                    if let Some(tracestate) = tracestate {
                        request = request.header("tracestate", tracestate);
                    }
                }
                let response = request.send().await.map_err(|error| {
                    TransportError::without_response(
                        format!("{} got no answer: {error}", EMIT_ON_BUS.path),
                        TransportErrorCode::Unavailable,
                    )
                })?;
                if !response.status().is_success() {
                    let status = response.status().as_u16();
                    let stated_wait = stated_wait(&response);
                    let answered = response.text().await.unwrap_or_default();
                    let detail: String = answered.chars().take(500).collect();
                    let message = if detail.is_empty() {
                        format!("{} {status}", EMIT_ON_BUS.path)
                    } else {
                        format!("{} {status}: {detail}", EMIT_ON_BUS.path)
                    };
                    let said = serde_json::from_str::<Value>(&answered).ok();
                    return Err(refusal(message, status, stated_wait, said.as_ref()));
                }
                // No count is reported as no count, never as a zero: an absent
                // `subscribers` is the gateway saying it could not count, and an
                // unreadable body says nothing at all.
                Ok(response
                    .json::<BusEmitAccepted>()
                    .await
                    .ok()
                    .and_then(|accepted| accepted.subscribers))
            };
            let emitted = retry_with_backoff(
                &self.timing.emit_retry,
                self.random.as_deref(),
                attempt,
                |error: &TransportError| {
                    error.code != TransportErrorCode::Unauthorized
                        && match error.status {
                            Some(status) => retry::BOOT.retryable(&RetryFacts {
                                status: Some(status),
                                method: Some("POST"),
                                keyed: true,
                                code: None,
                            }),
                            None => true,
                        }
                },
                |error| error.retry_after,
                std::future::pending(),
            )
            .await;
            match emitted {
                Err(refused) if refused.code == TransportErrorCode::Unauthorized && !renewed => {
                    let Some(fresh) = self.renewal(sent).await else {
                        return Err(self.failed(refused));
                    };
                    token = Some(fresh);
                    renewed = true;
                }
                emitted => return emitted.map_err(|error| self.failed(error)),
            }
        }
    }
}

/// A request that came to no success: what it fails as, and what the gateway
/// said in refusing it, when it answered in JSON. It is not on the error
/// stream yet.
pub(crate) struct Refused {
    pub failure: TransportError,
    pub said: Option<Value>,
}

impl From<TransportError> for Refused {
    fn from(failure: TransportError) -> Refused {
        Refused {
            failure,
            said: None,
        }
    }
}

/// The failure a request's body gave while it was sent: an upload's source's,
/// which reqwest holds among the causes of its own error.
fn body_failure(error: &reqwest::Error) -> Option<TransportError> {
    let mut cause = std::error::Error::source(error);
    while let Some(error) = cause {
        if let Some(failed) = error.downcast_ref::<TransportError>() {
            return Some(failed.clone());
        }
        cause = error.source();
    }
    None
}

/// A refusal, as the transport reports it. A refused credential
/// (protocol/contract/TRANSPORT-CONTRACT.md § A refused credential) is
/// `unauthorized` with the status the gateway answered, whatever that was.
/// It keeps the wait the gateway stated, which nothing waits out: it is
/// renewed, never retried. Any other refusal's status decides its code.
pub(crate) fn refusal(
    message: String,
    status: u16,
    stated_wait: Option<Duration>,
    body: Option<&Value>,
) -> TransportError {
    if refuses_credential(status, body) {
        TransportError {
            code: TransportErrorCode::Unauthorized,
            status: Some(status),
            message,
            retry_after: stated_wait,
            cause: None,
        }
    } else {
        TransportError::of_status(message, status, stated_wait)
    }
}

/// What a refusal's body says when it is an ErrorResponse: its `error`.
pub(crate) fn gateway_words(body: Option<&Value>) -> Option<String> {
    body.and_then(|body| ErrorResponse::deserialize(body).ok())
        .map(|said| said.error)
}

/// Whether the gateway refused the request's credential: a 401, or a 429
/// whose body is a LimitRefusal naming `refusal-rate`. A 429 whose body is
/// not one is a limit's, as its status says.
pub(crate) fn refuses_credential(status: u16, body: Option<&Value>) -> bool {
    match status {
        401 => true,
        429 => body.is_some_and(|body| {
            LimitRefusal::deserialize(body)
                .is_ok_and(|refusal| refusal.code == LimitRefusalCode::RefusalRate)
        }),
        _ => false,
    }
}

/// The method a route is sent with.
pub(crate) fn method_of(route: &Route) -> reqwest::Method {
    match route.method {
        Method::Get => reqwest::Method::GET,
        Method::Put => reqwest::Method::PUT,
        Method::Post => reqwest::Method::POST,
    }
}

/// `request`, asking for the media type `route` answers in.
pub(crate) fn accepting(
    request: reqwest::RequestBuilder,
    route: &Route,
) -> reqwest::RequestBuilder {
    match route.answers {
        Some(media) => request.header(reqwest::header::ACCEPT, media),
        None => request,
    }
}

fn stated_wait(response: &reqwest::Response) -> Option<Duration> {
    retry_after(
        response
            .headers()
            .get(reqwest::header::RETRY_AFTER)
            .and_then(|value| value.to_str().ok()),
    )
}

struct Inner {
    shared: Arc<Shared>,
    commands: mpsc::UnboundedSender<Command>,
    state: watch::Receiver<ConnectionState>,
    /// How many holds each resource's scope has.
    holds: Arc<Mutex<HashMap<ResourceId, usize>>>,
    closed: AtomicBool,
}

/// See the module's documentation. A handle: cloning it gives another to the
/// same transport, and the transport stops when it is closed or the last one
/// is dropped.
#[derive(Clone)]
pub struct HttpTransport {
    inner: Arc<Inner>,
}

impl HttpTransport {
    /// A transport to the gateway at `config.base_url`. Its stream opens in
    /// the background, once there is a token. The first listener taken of its
    /// failures hears the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` of them
    /// from the transport's making.
    pub fn new(config: HttpTransportConfig) -> HttpTransport {
        let shared = Arc::new(Shared::new(config));
        let (commands, receiver) = mpsc::unbounded_channel();
        let (state, state_reader) = watch::channel(ConnectionState::Initial);
        tokio::spawn(actor::run(shared.clone(), state, receiver));
        HttpTransport {
            inner: Arc::new(Inner {
                shared,
                commands,
                state: state_reader,
                holds: Arc::new(Mutex::new(HashMap::new())),
                closed: AtomicBool::new(false),
            }),
        }
    }

    pub(crate) fn shared(&self) -> &Arc<Shared> {
        &self.inner.shared
    }

    /// Places kept elsewhere: each scope the stream holds no place for
    /// resumes from its place here the next time the stream opens with it.
    /// A place the stream holds already is its own, and newer.
    #[cfg(feature = "sign-in")]
    pub(crate) fn restore_places(&self, places: xynolog::types::LastEventIds) {
        let _ = self.inner.commands.send(Command::Restore(places));
    }
}

impl Transport for HttpTransport {
    fn base_url(&self) -> &str {
        &self.inner.shared.base_url
    }

    fn emit<'a>(
        &'a self,
        channel: &'a str,
        payload: Map<String, Value>,
        envelope: Envelope,
    ) -> BoxFuture<'a, Result<Option<u64>, TransportError>> {
        Box::pin(async move {
            let shared = &self.inner.shared;
            let scope = envelope.scope.filter(|scope| !scope.is_empty());
            let logged = Value::Object(payload.clone());
            let body = BusEmitRequest {
                channel: channel.to_owned(),
                payload,
                scope,
                client_id: Some(shared.client_id.clone()),
                correlation_id: envelope.correlation_id,
            };
            // Written in the emit's span: in the trace the emit is sent with.
            xynolog_telemetry::bus_emit(channel, body.scope.as_deref(), async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::EMIT,
                    channel,
                    &logged,
                    body.scope.as_deref(),
                    body.correlation_id.as_deref(),
                    xynolog::trace::active_trace().as_ref(),
                );
                shared.emit(&body).await
            })
            .await
        })
    }

    fn frames(&self, channel: &str) -> Result<Frames, BusRequestError> {
        // A channel this stream can never carry would be a stream that never
        // fires, which reads as a quiet system: refused at the call. A
        // resource-scoped channel passes with no scope held yet, since frames
        // flow the moment one is.
        if !self.is_subscribed(channel) && !RESOURCE_SCOPED_CHANNELS.contains(&channel) {
            return Err(unsubscribed(channel));
        }
        Ok(self.inner.shared.hub.frames(channel))
    }

    fn is_subscribed(&self, channel: &str) -> bool {
        self.inner.shared.global.iter().any(|c| c == channel)
    }

    fn subscribe_to_resource(&self, resource_id: &ResourceId) -> ResourceHold {
        let resource = resource_id.clone();
        let holds = self.inner.holds.clone();
        let commands = self.inner.commands.clone();
        {
            let mut holds = locked(&holds);
            let count = holds.entry(resource.clone()).or_insert(0);
            *count += 1;
            if *count == 1 {
                let _ = commands.send(Command::AddScope(resource.clone()));
            }
        }
        ResourceHold::new(move || {
            let mut holds = locked(&holds);
            let Some(count) = holds.get_mut(&resource) else {
                return;
            };
            *count -= 1;
            if *count == 0 {
                holds.remove(&resource);
                let _ = commands.send(Command::RemoveScope(resource));
            }
        })
    }

    fn state(&self) -> watch::Receiver<ConnectionState> {
        self.inner.state.clone()
    }

    fn failures(&self) -> Failures {
        match locked(&self.inner.shared.failures).as_ref() {
            Some(failures) => failures.listen(),
            None => Events::new(broadcast::channel(1).1),
        }
    }

    fn tell_failures_to(&self, listener: FailureListener) {
        if let Some(failures) = locked(&self.inner.shared.failures).as_mut() {
            failures.tell_to(listener);
        }
    }

    fn track_reply(&self, correlation_id: &str, reply_channels: &[&str]) -> PendingReply {
        self.inner
            .shared
            .router
            .track(correlation_id, reply_channels)
    }

    fn bridge_into(&self, bus: Arc<EventBus>) {
        locked(&self.inner.shared.bridges).push(bus);
    }

    fn close(&self) -> BoxFuture<'_, ()> {
        Box::pin(async move {
            if self.inner.closed.swap(true, Ordering::SeqCst) {
                return;
            }
            let (done, closed) = oneshot::channel();
            if self.inner.commands.send(Command::Close(done)).is_ok() {
                let _ = closed.await;
            }
        })
    }
}

impl GatewayOperations for HttpTransport {
    fn get_current_user(&self) -> BoxFuture<'_, Result<UserResponse, TransportError>> {
        Box::pin(self.inner.shared.current_user())
    }

    fn get_media_url<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: &'a str,
    ) -> BoxFuture<'a, Result<MediaUrl, TransportError>> {
        Box::pin(async move {
            let body = MediaTokenRequest {
                resource_id: resource_id.clone(),
                checksum: checksum.to_owned(),
            };
            let route = gateway_http::CREATE_MEDIA_TOKEN;
            let shared = &self.inner.shared;
            let minted: MediaTokenResponse = shared
                .answer(method_of(&route), route.path, true, |request| {
                    request.json(&body)
                })
                .await?;
            let target =
                representation_target_with_media_token(resource_id, checksum, &minted.token);
            Ok(MediaUrl {
                url: format!("{}{target}", shared.base_url),
                expires_in_seconds: minted.expires_in_seconds,
            })
        })
    }

    fn get_protected_resource_metadata(
        &self,
    ) -> BoxFuture<'_, Result<ProtectedResourceMetadata, TransportError>> {
        let route = gateway_http::GET_PROTECTED_RESOURCE_METADATA;
        Box::pin(
            self.inner
                .shared
                .answer(method_of(&route), route.path, false, |request| request),
        )
    }

    fn health_check(&self) -> BoxFuture<'_, Result<HealthResponse, TransportError>> {
        let route = gateway_http::GET_HEALTH;
        Box::pin(
            self.inner
                .shared
                .answer(method_of(&route), route.path, true, |request| request),
        )
    }

    fn get_status(&self) -> BoxFuture<'_, Result<StatusResponse, TransportError>> {
        let route = gateway_http::GET_STATUS;
        Box::pin(
            self.inner
                .shared
                .answer(method_of(&route), route.path, true, |request| request),
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn a_credential_is_refused_by_a_401_or_a_429_refusal_rate_and_by_nothing_else() {
        let limit = |code: &str| json!({ "error": "a limit was met", "code": code });
        let wait = Some(Duration::from_secs(1));

        let refused = refusal(
            "refused".to_owned(),
            429,
            wait,
            Some(&limit("refusal-rate")),
        );
        assert_eq!(
            (refused.code, refused.status, refused.retry_after),
            (TransportErrorCode::Unauthorized, Some(429), wait),
            "a refused credential keeps the wait it was told, and is still unauthorized"
        );
        let refused = refusal("refused".to_owned(), 401, None, None);
        assert_eq!(
            (refused.code, refused.status),
            (TransportErrorCode::Unauthorized, Some(401))
        );

        for body in [
            Some(limit("emit-rate")),
            Some(json!({ "error": "a limit with no code" })),
            Some(limit("a-code-from-the-future")),
            None,
        ] {
            let limited = refusal("limited".to_owned(), 429, wait, body.as_ref());
            assert_eq!(
                (limited.code, limited.retry_after),
                (TransportErrorCode::RateLimited, wait),
                "{body:?}"
            );
        }
        let forbidden = refusal(
            "forbidden".to_owned(),
            403,
            None,
            Some(&limit("refusal-rate")),
        );
        assert_eq!(forbidden.code, TransportErrorCode::Forbidden);
    }
}
