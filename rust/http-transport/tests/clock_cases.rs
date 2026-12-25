//! The time a client keeps, against `protocol/specs/src/client/clock-cases.json`.
//!
//! Each case builds its subject at this SDK's timings, which are the table's,
//! on a runtime of its own whose clock starts paused, and with the lowest draw
//! the jitter's random source can give.
//!
//! Every case lets the paused clock run to each instant a timer falls due, in
//! turn, as `xynolog`'s `state_cases.rs` does: a `pass` sleeps, and what falls
//! due on the way runs where it falls due.
//!
//! A subject over the network meets a gateway in this process over a Unix
//! socket, which reqwest sends every request of a client on. A write to a
//! Unix socket is in its peer's queue when the write returns, and the
//! runtime polls its sockets before it moves a paused clock, so the clock
//! moves only once neither end has anything left to read: an answer on its
//! way is already there to be read. Over loopback TCP it may not be, and the
//! clock could pass a deadline before the answer that beats it arrived.
//!
//! What the table may say is held by its schema,
//! `protocol/specs/src/client/ClientClockCases.json`, which
//! Protocol's compiler, `protocol/compiler`, holds it to.

#[path = "../../sdk/tests/protocol/mod.rs"]
mod protocol;

use axum::Json;
use axum::Router;
use axum::body::Body;
use axum::extract::{Request, State};
use axum::http::{HeaderValue, StatusCode, header};
use axum::response::{IntoResponse, Response};
use base64::Engine;
use base64::engine::general_purpose::URL_SAFE_NO_PAD;
use bytes::Bytes;
use futures::FutureExt;
use futures::future::LocalBoxFuture;
use futures::stream::Stream;
use rand_core::{Rng, TryRng};
use serde_json::{Map, Value, json};
use std::any::Any;
use std::cell::Cell;
use std::collections::{BTreeSet, HashMap};
use std::convert::Infallible;
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::pin::{Pin, pin};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Arc, LazyLock, Mutex};
use std::task::{Context, Poll};
use std::time::{Duration, SystemTime, UNIX_EPOCH};
use tokio::sync::watch;
use xynolog::bus::{self, operation};
use xynolog::cache::{Cache, CachePersister};
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::claims::JOB_CLAIM_CHANNELS;
use xynolog::client::{ClientTiming, XynologClient};
use xynolog::discovery::{DiscoveryTransport, subscribe_discovery};
use xynolog::errors::{BusRequestErrorCode, RequestFailure, XynologError};
use xynolog::gateway_http::{
    EMIT_ON_BUS, GET_CURRENT_USER, GET_HEALTH, GET_PROTECTED_RESOURCE_METADATA, SUBSCRIBE_TO_BUS,
};
use xynolog::prelude::*;
use xynolog::protocol_data::{
    self, ClientClockCases, ClientClockCasesCasesItem, ClientClockCasesCounted,
    ClientClockCasesGiven, ClientClockCasesItemStepsItem, ClientClockCasesPassPass,
    ClientClockCasesStepsItem, ClientClockCasesSubject, ClientTimingItemValue,
};
use xynolog::session::{XynologSession, XynologSessionConfig, kept_in, store_session};
use xynolog::storage::InMemorySessionStorage;
use xynolog::testing::{FaultyTransport, TestClientOptions, as_id, create_test_client};
use xynolog::transport::{BoxFuture, Frame, GatewayOperations, ResourceHold, Transport};
use xynolog::types::{AccessToken, ClaimOptions, StoredSession};
use xynolog::types::{
    BusFrame, DiscoveredKB, HighlightingJobParams, HttpEndpoint, HttpEndpointProtocol, Job,
    JobFilter, JobProgress, KbTarget, UserResponse,
};
use xynolog::types::{ConnectionState, Envelope};
use xynolog::types::{DiscoveryManaged, DiscoveryRead, DiscoveryUnchanged};
use xynolog_http_transport::agent::AgentToken;
use xynolog_http_transport::oauth::sign_in_with_device_grant;
use xynolog_http_transport::service_account::{Credential, SecretCredential, ServiceToken};
use xynolog_http_transport::transport::{
    HttpTransport, HttpTransportConfig, TokenRefresher, TransportTiming,
};

static TABLE: LazyLock<ClientClockCases> = LazyLock::new(|| {
    protocol_data::client_clock_cases(&protocol::root()).expect("the clock table reads as its type")
});

static TIMING: LazyLock<protocol_data::ClientTiming> = LazyLock::new(|| {
    protocol_data::client_timing(&protocol::root()).expect("the timing table reads as its type")
});

/// How many turns of the runtime a settle lets pass: enough for what any case
/// sets going in this process to run as far as it can without the clock
/// moving.
const SETTLE_TURNS: usize = 200;

/// How many turns a piece of work that is to end without the clock moving is
/// given to end in: room for settles of its own.
const AT_ONCE_TURNS: usize = 10 * SETTLE_TURNS;

fn cases() -> &'static [ClientClockCasesCasesItem] {
    &TABLE.cases
}

// ── Durations ───────────────────────────────────────────────────────────

/// A duration `protocol/specs/src/client/timing.json` names, in
/// milliseconds. A retry budget's member follows its budget and a `.`.
fn timing_ms(name: &str) -> f64 {
    let (budget, member) = match name.split_once('.') {
        Some((budget, member)) => (budget, Some(member)),
        None => (name, None),
    };
    let entry = TIMING
        .timing
        .iter()
        .find(|entry| entry.name == budget)
        .unwrap_or_else(|| panic!("{name} is no timing of the timing table"));
    let ms = match (&entry.value, member) {
        (ClientTimingItemValue::Integer(ms), None) => *ms,
        (ClientTimingItemValue::Object(budget), Some("initialDelayMs")) => budget.initial_delay_ms,
        (ClientTimingItemValue::Object(budget), Some("maxDelayMs")) => budget.max_delay_ms,
        _ => panic!("{name} is no duration"),
    };
    ms as f64
}

/// A duration as the table states it, in milliseconds: a whole number of them.
fn duration_ms(stated: &ClientClockCasesPassPass) -> u64 {
    let timed = match stated {
        ClientClockCasesPassPass::Integer(ms) => {
            return u64::try_from(*ms).expect("a duration is not negative");
        }
        ClientClockCasesPassPass::Object(timed) => timed,
    };
    let times = timed.times.unwrap_or(1.0);
    let plus = timed.plus_ms.unwrap_or(0) as f64;
    let scaled = timing_ms(&timed.timing) * times + plus;
    assert!(
        scaled >= 0.0 && scaled.fract() == 0.0,
        "{stated:?} is not a whole number of milliseconds"
    );
    scaled as u64
}

// ── The clock ───────────────────────────────────────────────────────────

async fn turns(count: usize) {
    for _ in 0..count {
        tokio::task::yield_now().await;
    }
}

/// `work`, which is to end with what is ready, the clock not moving. A still
/// clock never ends a wait, so a `work` that waits for time fails here.
async fn at_once<T>(work: impl Future<Output = T>) -> Result<T, String> {
    let mut work = pin!(work);
    for _ in 0..AT_ONCE_TURNS {
        if let Some(done) = work.as_mut().now_or_never() {
            return Ok(done);
        }
        tokio::task::yield_now().await;
    }
    Err("it did not end without the clock moving".to_owned())
}

/// The host and port every network of a case is named by. A client of one
/// reaches it over its own socket, whatever its requests name.
const NETWORK_HOST: &str = "gateway.test";
const NETWORK_PORT: u16 = 4000;

/// A Unix socket of this process's own, removed when it is dropped.
struct Socket(std::path::PathBuf);

impl Socket {
    fn new() -> Socket {
        Socket(std::env::temp_dir().join(format!("xynolog-clock-{}.sock", uuid::Uuid::new_v4())))
    }

    /// A client of the network faked in this process, which sends every
    /// request on this socket.
    fn http(&self) -> reqwest::Client {
        reqwest::Client::builder()
            .unix_socket(self.0.clone())
            .build()
            .expect("a client")
    }

    fn listen(&self) -> tokio::net::UnixListener {
        tokio::net::UnixListener::bind(&self.0).expect("a socket")
    }
}

impl Drop for Socket {
    fn drop(&mut self) {
        let _ = std::fs::remove_file(&self.0);
    }
}

/// A gateway in this process, and the server that answers for it.
struct Network {
    ledger: Arc<Ledger>,
    origin: String,
    socket: Socket,
    server: tokio::task::JoinHandle<()>,
}

impl Drop for Network {
    fn drop(&mut self) {
        self.server.abort();
    }
}

impl Network {
    /// Serve `app` on a Unix socket of its own.
    async fn serve(ledger: Arc<Ledger>, app: impl FnOnce(String) -> Router) -> Network {
        // Already installed by another case of this process: one is enough.
        let _ = rustls::crypto::aws_lc_rs::default_provider().install_default();
        let socket = Socket::new();
        let listener = socket.listen();
        let origin = format!("http://{NETWORK_HOST}:{NETWORK_PORT}");
        let app = app(origin.clone());
        let server = tokio::spawn(async move {
            axum::serve(listener, app).await.expect("the server serves");
        });
        Network {
            ledger,
            origin,
            socket,
            server,
        }
    }

    fn http(&self) -> reqwest::Client {
        self.socket.http()
    }
}

/// Let what is ready run, and what that makes ready, without moving the
/// clock: each turn reads what a socket has been sent.
async fn settle() {
    turns(SETTLE_TURNS).await;
}

/// Settle, let the clock run `ms` ahead, and settle again.
async fn pass(ms: u64) {
    settle().await;
    tokio::time::sleep(Duration::from_millis(ms)).await;
    settle().await;
}

// ── What a case drives ──────────────────────────────────────────────────

/// What a case drives: what it counts, its action when it has one, the
/// gateway it meets when it is over the network, and what it holds until the
/// case is over.
struct Subject {
    counted: Box<dyn Fn() -> usize>,
    act: Option<Box<dyn Fn() -> LocalBoxFuture<'static, ()>>>,
    network: Option<Network>,
    _held: Vec<Box<dyn Any>>,
}

/// How a subject is built, from what the case's `given` states.
type Build = fn(Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject>;

/// A span of seconds the case's `given` states, when it states one.
fn given_seconds(stated: Option<i64>) -> Option<u64> {
    stated.map(|seconds| {
        u64::try_from(seconds).unwrap_or_else(|_| panic!("{seconds} is not a span of seconds"))
    })
}

/// How many of the values `watched` comes to hold `counts` counts, from now
/// on. Each count of a case comes after a settle, in which this reads every
/// change before it.
fn tally<T: Send + Sync + 'static>(
    mut watched: watch::Receiver<T>,
    counts: impl Fn(&T) -> bool + Send + 'static,
) -> Box<dyn Fn() -> usize> {
    let seen = Arc::new(AtomicUsize::new(0));
    let seeing = seen.clone();
    tokio::spawn(async move {
        watched.borrow_and_update();
        while watched.changed().await.is_ok() {
            if counts(&watched.borrow_and_update()) {
                seeing.fetch_add(1, Ordering::SeqCst);
            }
        }
    });
    Box::new(move || seen.load(Ordering::SeqCst))
}

// ── The gateway ─────────────────────────────────────────────────────────

/// What a gateway in this process has heard.
#[derive(Default)]
struct Ledger {
    /// How many requests of each path it has been asked.
    asked: Mutex<HashMap<String, usize>>,
    /// How many of the streams it held open their readers have closed.
    closed: AtomicUsize,
    /// The requests it was asked that its subject does not have it answer.
    strays: Mutex<Vec<String>>,
}

impl Ledger {
    fn ask(&self, path: &str) {
        *self
            .asked
            .lock()
            .expect("the ledger")
            .entry(path.to_owned())
            .or_default() += 1;
    }

    fn asked(&self, path: &str) -> usize {
        self.asked
            .lock()
            .expect("the ledger")
            .get(path)
            .copied()
            .unwrap_or(0)
    }

    fn close(&self) {
        self.closed.fetch_add(1, Ordering::SeqCst);
    }

    fn stray(&self, request: String) -> Response {
        self.strays.lock().expect("the ledger").push(request);
        StatusCode::NOT_FOUND.into_response()
    }
}

/// How a gateway answers a subscribe: with a stream it holds open, with a
/// 503, or not at all.
#[derive(Clone, Copy)]
enum StreamAnswer {
    Holds,
    Refuses,
    Never,
}

/// A gateway in this process. It answers each request at once, as the subject
/// has it answer: a subscribe as `stream` says, a request of the paths it
/// refuses with a 503, and one of the paths it leaves unanswered never. Its
/// refusals carry a `Retry-After` of `retry_after_seconds`, when it states
/// one.
struct Gateway {
    ledger: Arc<Ledger>,
    stream: StreamAnswer,
    retry_after_seconds: Option<u64>,
    refused: &'static [&'static str],
    unanswered: &'static [&'static str],
}

impl Gateway {
    fn refusal(&self) -> Response {
        let mut refused = (
            StatusCode::SERVICE_UNAVAILABLE,
            Json(json!({ "error": "The gateway is not ready" })),
        )
            .into_response();
        if let Some(seconds) = self.retry_after_seconds {
            refused
                .headers_mut()
                .insert(header::RETRY_AFTER, HeaderValue::from(seconds));
        }
        refused
    }
}

/// The body of a stream a gateway holds open and says nothing on. Its reader
/// closing the connection drops it.
struct HeldOpen(Arc<Ledger>);

impl Stream for HeldOpen {
    type Item = Result<Bytes, Infallible>;

    fn poll_next(self: Pin<&mut Self>, _: &mut Context<'_>) -> Poll<Option<Self::Item>> {
        Poll::Pending
    }
}

impl Drop for HeldOpen {
    fn drop(&mut self) {
        self.0.close();
    }
}

async fn gateway_answer(State(gateway): State<Arc<Gateway>>, request: Request) -> Response {
    let (method, path) = (request.method().clone(), request.uri().path().to_owned());
    gateway.ledger.ask(&path);
    // Read whole, so the server reads the connection on and sees its end.
    axum::body::to_bytes(request.into_body(), usize::MAX)
        .await
        .expect("the request's body");
    if gateway.unanswered.contains(&path.as_str()) {
        return std::future::pending().await;
    }
    if gateway.refused.contains(&path.as_str()) {
        return gateway.refusal();
    }
    if path != SUBSCRIBE_TO_BUS.path {
        return gateway.ledger.stray(format!("{method} {path}"));
    }
    match gateway.stream {
        StreamAnswer::Holds => (
            [(header::CONTENT_TYPE, "text/event-stream")],
            Body::from_stream(HeldOpen(gateway.ledger.clone())),
        )
            .into_response(),
        StreamAnswer::Refuses => gateway.refusal(),
        StreamAnswer::Never => std::future::pending().await,
    }
}

/// A random source whose every draw is the lowest it can give.
struct LowestDraw;

impl TryRng for LowestDraw {
    type Error = Infallible;

    fn try_next_u32(&mut self) -> Result<u32, Infallible> {
        Ok(0)
    }

    fn try_next_u64(&mut self) -> Result<u64, Infallible> {
        Ok(0)
    }

    fn try_fill_bytes(&mut self, dst: &mut [u8]) -> Result<(), Infallible> {
        dst.fill(0);
        Ok(())
    }
}

fn lowest() -> Arc<Mutex<dyn Rng + Send>> {
    Arc::new(Mutex::new(LowestDraw))
}

/// A gateway that answers as `stream`, `retry_after_seconds`, `refused` and
/// `unanswered` say, and a transport to it, open and holding a token, so its
/// stream is set going.
async fn over_a_gateway(
    stream: StreamAnswer,
    retry_after_seconds: Option<u64>,
    refused: &'static [&'static str],
    unanswered: &'static [&'static str],
) -> (Arc<HttpTransport>, Network) {
    let ledger = Arc::new(Ledger::default());
    let gateway = Arc::new(Gateway {
        ledger: ledger.clone(),
        stream,
        retry_after_seconds,
        refused,
        unanswered,
    });
    let network = Network::serve(ledger, |_| {
        Router::new().fallback(gateway_answer).with_state(gateway)
    })
    .await;
    let transport = Arc::new(HttpTransport::new(HttpTransportConfig {
        base_url: network.origin.clone(),
        token: watch::channel(Some("a-token".to_owned())).1,
        refresher: None,
        channels: BRIDGED_CHANNELS.iter().map(ToString::to_string).collect(),
        http: network.http(),
        timing: TransportTiming::default(),
        random: Some(lowest()),
    }));
    (transport, network)
}

fn refused_stream(given: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network) = over_a_gateway(
            StreamAnswer::Refuses,
            given_seconds(given.and_then(|given| given.retry_after_seconds)),
            &[],
            &[],
        )
        .await;
        let ledger = network.ledger.clone();
        Subject {
            counted: Box::new(move || ledger.asked(SUBSCRIBE_TO_BUS.path)),
            act: None,
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

fn unanswered_stream(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network) = over_a_gateway(StreamAnswer::Never, None, &[], &[]).await;
        let ledger = network.ledger.clone();
        Subject {
            counted: Box::new(move || ledger.asked(SUBSCRIBE_TO_BUS.path)),
            act: None,
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

fn degraded_stream(given: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network) = over_a_gateway(
            StreamAnswer::Refuses,
            given_seconds(given.and_then(|given| given.retry_after_seconds)),
            &[],
            &[],
        )
        .await;
        Subject {
            counted: tally(transport.state(), |state| {
                *state == ConnectionState::Degraded
            }),
            act: None,
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

/// The action that takes the resource's scope, and keeps it until the case
/// is over.
fn taking(transport: &Arc<HttpTransport>) -> Box<dyn Fn() -> LocalBoxFuture<'static, ()>> {
    let (transport, holds) = (transport.clone(), Arc::new(Mutex::new(Vec::new())));
    Box::new(move || {
        let hold = transport.subscribe_to_resource(&as_id("res-1"));
        holds.lock().expect("the holds").push(hold);
        async {}.boxed_local()
    })
}

fn scope_taken(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network) = over_a_gateway(StreamAnswer::Holds, None, &[], &[]).await;
        let ledger = network.ledger.clone();
        Subject {
            counted: Box::new(move || ledger.asked(SUBSCRIBE_TO_BUS.path)),
            act: Some(taking(&transport)),
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

fn scope_let_go(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network) = over_a_gateway(StreamAnswer::Holds, None, &[], &[]).await;
        settle().await;
        assert_eq!(
            *transport.state().borrow(),
            ConnectionState::Open,
            "the stream opened"
        );
        let hold: Mutex<Option<ResourceHold>> =
            Mutex::new(Some(transport.subscribe_to_resource(&as_id("res-1"))));
        let ledger = network.ledger.clone();
        Subject {
            counted: Box::new(move || ledger.asked(SUBSCRIBE_TO_BUS.path)),
            act: Some(Box::new(move || {
                drop(hold.lock().expect("the hold").take());
                async {}.boxed_local()
            })),
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

fn handoff_linger(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network) = over_a_gateway(StreamAnswer::Holds, None, &[], &[]).await;
        let ledger = network.ledger.clone();
        Subject {
            counted: Box::new(move || ledger.closed.load(Ordering::SeqCst)),
            act: Some(taking(&transport)),
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

fn unanswered_request(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network) =
            over_a_gateway(StreamAnswer::Holds, None, &[], &[GET_HEALTH.path]).await;
        let failed = Arc::new(Mutex::new(None));
        let (asking, telling) = (transport.clone(), failed.clone());
        tokio::spawn(async move {
            let answered = asking.health_check().await;
            *telling.lock().expect("the outcome") = Some(answered);
        });
        Subject {
            counted: Box::new(move || match &*failed.lock().expect("the outcome") {
                None => 0,
                Some(Err(error)) => {
                    assert_eq!(error.status, None, "the health check was answered: {error}");
                    1
                }
                Some(Ok(answer)) => panic!("the health check was answered: {answer:?}"),
            }),
            act: None,
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

fn unanswered_emit(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network) =
            over_a_gateway(StreamAnswer::Holds, None, &[], &[EMIT_ON_BUS.path]).await;
        let emitting = transport.clone();
        tokio::spawn(async move {
            let payload = json!({ "annotationId": "ann-1" });
            let _ = emitting
                .emit(
                    "beckon:hover",
                    payload.as_object().cloned().expect("an object"),
                    Envelope::default(),
                )
                .await;
        });
        let ledger = network.ledger.clone();
        Subject {
            counted: Box::new(move || ledger.asked(EMIT_ON_BUS.path)),
            act: None,
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

/// How a bus request ended, once it has.
type Ended = Arc<Mutex<Option<Result<Option<Value>, RequestFailure>>>>;

/// A bus request of a resource's events, made as the case begins, over a
/// gateway that holds its stream open and refuses every emit; and how it
/// ended, once it has.
async fn refused_request(
    given: Option<ClientClockCasesGiven>,
) -> (Arc<HttpTransport>, Network, Ended) {
    let (transport, network) = over_a_gateway(
        StreamAnswer::Holds,
        given_seconds(given.and_then(|given| given.retry_after_seconds)),
        &[EMIT_ON_BUS.path],
        &[],
    )
    .await;
    let ended: Ended = Arc::new(Mutex::new(None));
    let (asking, telling) = (transport.clone(), ended.clone());
    tokio::spawn(async move {
        let events = operation("browse:events-requested").expect("an operation of the registry");
        let payload = json!({ "resourceId": "res-1" });
        let asked = bus::request(
            &*asking,
            events,
            payload.as_object().cloned().expect("an object"),
            xynolog::client::ClientTiming::default().bus_request_timeout,
        )
        .await;
        *telling.lock().expect("the outcome") = Some(asked);
    });
    (transport, network, ended)
}

fn refused_bus_request(given: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network, ended) = refused_request(given).await;
        let ledger = network.ledger.clone();
        Subject {
            counted: Box::new(move || {
                // How it fails is what timedOutBusRequest counts.
                if let Some(Ok(answer)) = &*ended.lock().expect("the outcome") {
                    panic!("the request was answered: {answer:?}");
                }
                ledger.asked(EMIT_ON_BUS.path)
            }),
            act: None,
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

fn timed_out_bus_request(given: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, network, ended) = refused_request(given).await;
        Subject {
            counted: Box::new(move || match &*ended.lock().expect("the outcome") {
                None => 0,
                Some(Err(RequestFailure::Bus(failed)))
                    if failed.code == BusRequestErrorCode::Timeout =>
                {
                    1
                }
                Some(other) => panic!("the request ended otherwise: {other:?}"),
            }),
            act: None,
            network: Some(network),
            _held: vec![Box::new(transport)],
        }
    }
    .boxed_local()
}

// ── The issuer ──────────────────────────────────────────────────────────

const REALM: &str = "/realms/xynolog";

/// A knowledge base that trusts an issuer, and the issuer, in this process:
/// what a device grant asks. It mints a code that lives 900 seconds, with the
/// interval the case states, and answers each ask of its token endpoint with
/// the next of `answers`, the last repeating.
struct Issuer {
    ledger: Arc<Ledger>,
    origin: String,
    interval_seconds: Option<u64>,
    answers: Vec<String>,
}

impl Issuer {
    fn token_asks(&self) -> usize {
        self.ledger.asked(&format!("{REALM}/token"))
    }
}

async fn issuer_answer(State(issuer): State<Arc<Issuer>>, request: Request) -> Response {
    let (method, path) = (request.method().clone(), request.uri().path().to_owned());
    issuer.ledger.ask(&path);
    axum::body::to_bytes(request.into_body(), usize::MAX)
        .await
        .expect("the request's body");
    let realm = format!("{}{REALM}", issuer.origin);
    match path.strip_prefix(REALM) {
        None if path == GET_PROTECTED_RESOURCE_METADATA.path => Json(json!({
            "resource": issuer.origin,
            "authorization_servers": [realm],
            "bearer_methods_supported": ["header"],
        }))
        .into_response(),
        Some("/.well-known/openid-configuration") => Json(json!({
            "issuer": realm,
            "authorization_endpoint": format!("{realm}/auth"),
            "token_endpoint": format!("{realm}/token"),
            "device_authorization_endpoint": format!("{realm}/device"),
        }))
        .into_response(),
        Some("/device") => {
            let mut minted = json!({
                "device_code": "the-device-code",
                "user_code": "WDJB-MJHT",
                "verification_uri": "http://issuer.test/device",
                "expires_in": 900,
            });
            if let Some(interval) = issuer.interval_seconds {
                minted["interval"] = json!(interval);
            }
            Json(minted).into_response()
        }
        Some("/token") => {
            let asked = issuer.token_asks() - 1;
            let said = &issuer.answers[asked.min(issuer.answers.len() - 1)];
            (StatusCode::BAD_REQUEST, Json(json!({ "error": said }))).into_response()
        }
        _ => issuer.ledger.stray(format!("{method} {path}")),
    }
}

fn device_grant(given: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let given = given.expect("a device grant's case states its given");
        let answers = given.answers.expect("given.answers");
        assert!(!answers.is_empty(), "the token endpoint has answers");
        let interval_seconds = given_seconds(given.interval_seconds);
        let ledger = Arc::new(Ledger::default());
        let issued = Arc::new(Mutex::new(None));
        let telling = issued.clone();
        let network = Network::serve(ledger.clone(), move |origin| {
            let issuer = Arc::new(Issuer {
                ledger,
                origin,
                interval_seconds,
                answers,
            });
            *telling.lock().expect("the issuer") = Some(issuer.clone());
            Router::new().fallback(issuer_answer).with_state(issuer)
        })
        .await;
        let issuer = issued
            .lock()
            .expect("the issuer")
            .take()
            .expect("the issuer is serving");
        let target = HttpEndpoint::new(NETWORK_HOST, NETWORK_PORT, HttpEndpointProtocol::Http);
        let http = network.http();
        tokio::spawn(async move {
            let _ = sign_in_with_device_grant(&target, |_| {}, &http, &TransportTiming::default())
                .await;
        });
        Subject {
            counted: Box::new(move || issuer.token_asks()),
            act: None,
            network: Some(network),
            _held: Vec::new(),
        }
    }
    .boxed_local()
}

// ── A session ───────────────────────────────────────────────────────────

const KB: &str = "kb-alpha";

/// A token issued now, by the wall clock, that lives `lifetime` seconds, told
/// from every other by `n`. Unsigned: nothing here verifies one.
fn token(lifetime: u64, n: usize) -> String {
    let issued = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .expect("after the epoch")
        .as_secs();
    let claims = json!({ "iat": issued, "exp": issued + lifetime, "n": n });
    format!(
        "{}.{}.sig",
        URL_SAFE_NO_PAD.encode(r#"{"alg":"none"}"#),
        URL_SAFE_NO_PAD.encode(claims.to_string())
    )
}

fn alice() -> UserResponse {
    serde_json::from_value(json!({
        "did": "did:web:example.org:users:alice", "email": "alice@example.org",
        "name": "Alice", "image": null, "domain": "example.org",
    }))
    .expect("a user")
}

fn renewal(given: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let lifetime = given_seconds(given.and_then(|given| given.lifetime_seconds))
            .expect("a renewal's case states how long its tokens live");
        let storage = Arc::new(InMemorySessionStorage::new());
        store_session(
            storage.as_ref(),
            KB,
            &StoredSession {
                access: AccessToken(token(lifetime, 0)),
                refresh: "a-refresh-token".to_owned(),
                client_id: "xynolog-cli".to_owned(),
                token_endpoint: "http://issuer.test/realms/xynolog/token".to_owned(),
                revocation_endpoint: None,
                person_key: None,
            },
        )
        .expect("the sign-in is kept");
        let renewals = Arc::new(AtomicUsize::new(0));
        let renewing = renewals.clone();
        let session = XynologSession::new(XynologSessionConfig {
            kb: KbTarget::http(KB, "Alpha", "localhost", 4000, HttpEndpointProtocol::Http),
            kept: kept_in(storage, KB),
            client: create_test_client(TestClientOptions::new(ClientTiming::default())).client,
            token: watch::channel(None).0,
            refresh: Some(Arc::new(move |_holding| {
                let n = renewing.fetch_add(1, Ordering::SeqCst) + 1;
                Box::pin(async move { Ok(Some(token(lifetime, n))) })
            })),
            validate: Some(Arc::new(|_token| Box::pin(async { Ok(alice()) }))),
            on_auth_failed: None,
            random: Some(lowest()),
            transport_timing: TransportTiming::default(),
        });
        Subject {
            counted: Box::new(move || renewals.load(Ordering::SeqCst)),
            act: None,
            network: None,
            _held: vec![Box::new(session)],
        }
    }
    .boxed_local()
}

// ── An agent's sign-in ──────────────────────────────────────────────────

/// What an agent's issuer and gateway in this process answer: the grant with
/// a token that lives an hour, another each time it is asked, or
/// `grant_status`; and the naming request with `naming_status`, or with the
/// agent's name.
struct AgentServers {
    ledger: Arc<Ledger>,
    origin: String,
    grant_status: Option<StatusCode>,
    naming_status: Option<StatusCode>,
}

async fn agent_answer(State(servers): State<Arc<AgentServers>>, request: Request) -> Response {
    let (method, path) = (request.method().clone(), request.uri().path().to_owned());
    servers.ledger.ask(&path);
    axum::body::to_bytes(request.into_body(), usize::MAX)
        .await
        .expect("the request's body");
    let realm = format!("{}{REALM}", servers.origin);
    if path == GET_CURRENT_USER.path {
        return match servers.naming_status {
            Some(status) => (status, Json(json!({}))).into_response(),
            None => Json(alice()).into_response(),
        };
    }
    match path.strip_prefix(REALM) {
        Some("/.well-known/openid-configuration") => Json(json!({
            "issuer": realm,
            "token_endpoint": format!("{realm}/token"),
        }))
        .into_response(),
        Some("/token") => match servers.grant_status {
            Some(status) => {
                (status, Json(json!({ "error": "temporarily_unavailable" }))).into_response()
            }
            None => Json(json!({
                "access_token": token(3600, servers.ledger.asked(&path)),
                "token_type": "Bearer",
                "expires_in": 3600,
            }))
            .into_response(),
        },
        _ => servers.ledger.stray(format!("{method} {path}")),
    }
}

/// A gateway every connection to which fails as it is made: each is closed
/// as it is accepted, and counted as `connection`. It holds its socket.
fn unreachable_gateway(ledger: Arc<Ledger>) -> (Socket, tokio::task::JoinHandle<()>) {
    let socket = Socket::new();
    let listener = socket.listen();
    let closing = tokio::spawn(async move {
        while let Ok((connection, _)) = listener.accept().await {
            ledger.ask("connection");
            drop(connection);
        }
    });
    (socket, closing)
}

/// Each request an agent's sign-in has sent, to the issuer and to the
/// gateway: its grants, its naming requests, and each connection to the
/// gateway it tried.
fn sign_in_requests(ledger: &Arc<Ledger>) -> Box<dyn Fn() -> usize> {
    let ledger = ledger.clone();
    Box::new(move || {
        ledger.asked(&format!("{REALM}/token"))
            + ledger.asked(GET_CURRENT_USER.path)
            + ledger.asked("connection")
    })
}

/// An agent's sign-in at an issuer that answers its grant with `grant_status`
/// when it states one, and at a gateway that answers its naming request with
/// `naming_status` when it states one, or that it cannot reach when
/// `unreachable`.
async fn agent_sign_in(
    grant_status: Option<StatusCode>,
    naming_status: Option<StatusCode>,
    unreachable: bool,
) -> Subject {
    let ledger = Arc::new(Ledger::default());
    let serving = ledger.clone();
    let network = Network::serve(ledger.clone(), move |origin| {
        Router::new()
            .fallback(agent_answer)
            .with_state(Arc::new(AgentServers {
                ledger: serving,
                origin,
                grant_status,
                naming_status,
            }))
    })
    .await;
    let mut held: Vec<Box<dyn Any>> = Vec::new();
    let gateway_http = if unreachable {
        let (socket, closing) = unreachable_gateway(ledger.clone());
        held.push(Box::new(AbortOnDrop(closing)));
        let http = socket.http();
        held.push(Box::new(socket));
        http
    } else {
        network.http()
    };
    let gateway = network.origin.clone();
    let service = smelter_account(&network);
    let signing_in = tokio::spawn(async move {
        let _ = AgentToken::sign_in(
            &gateway,
            service,
            gateway_http,
            &TransportTiming::default(),
            Some(lowest()),
        )
        .await;
    });
    held.push(Box::new(AbortOnDrop(signing_in)));
    Subject {
        counted: sign_in_requests(&ledger),
        act: None,
        network: Some(network),
        _held: held,
    }
}

/// A task that ends when the case that set it going is over.
struct AbortOnDrop(tokio::task::JoinHandle<()>);

impl Drop for AbortOnDrop {
    fn drop(&mut self) {
        self.0.abort();
    }
}

fn status_given(given: Option<ClientClockCasesGiven>) -> StatusCode {
    let status = given.and_then(|given| given.status).expect("given.status");
    StatusCode::from_u16(u16::try_from(status).expect("a status")).expect("a status")
}

fn refused_agent_sign_in(given: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move { agent_sign_in(None, Some(status_given(given)), false).await }.boxed_local()
}

fn unreachable_agent_sign_in(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move { agent_sign_in(None, None, true).await }.boxed_local()
}

fn refused_agent_grant(given: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move { agent_sign_in(Some(status_given(given)), None, false).await }.boxed_local()
}

/// The token of the account an agent of `network` signs in as.
fn smelter_account(network: &Network) -> Arc<ServiceToken> {
    Arc::new(ServiceToken::new(
        Credential::Secret(SecretCredential {
            issuer: format!("{}{REALM}", network.origin),
            client_id: "smelter".to_owned(),
            client_secret: "a-client-secret".to_owned(),
        }),
        network.http(),
        &TransportTiming::default(),
    ))
}

// ── One account's token ─────────────────────────────────────────────────

/// An agent signed in as the case begins, at an issuer that grants another
/// token that lives an hour each time it is asked and a gateway that names
/// the agent; and the account's `ServiceToken` it signed in with, which a
/// second client of the account shares
/// (protocol/contract/TRANSPORT-HTTP.md § An agent's sign-in).
async fn one_account() -> (Arc<AgentToken>, Arc<ServiceToken>, Network) {
    let ledger = Arc::new(Ledger::default());
    let serving = ledger.clone();
    let network = Network::serve(ledger, move |origin| {
        Router::new()
            .fallback(agent_answer)
            .with_state(Arc::new(AgentServers {
                ledger: serving,
                origin,
                grant_status: None,
                naming_status: None,
            }))
    })
    .await;
    let service = smelter_account(&network);
    let agent = at_once(AgentToken::sign_in(
        &network.origin,
        service.clone(),
        network.http(),
        &TransportTiming::default(),
        Some(lowest()),
    ))
    .await
    .expect("the sign-in ends at once")
    .expect("the agent signs in");
    (agent, service, network)
}

/// The grants the account's issuer has made.
fn grants(network: &Network) -> Box<dyn Fn() -> usize> {
    let ledger = network.ledger.clone();
    Box::new(move || ledger.asked(&format!("{REALM}/token")))
}

fn shared_account_token(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (agent, service, network) = one_account().await;
        Subject {
            counted: grants(&network),
            act: Some(Box::new(move || {
                let service = service.clone();
                async move {
                    service.token().await.expect("the account's token");
                }
                .boxed_local()
            })),
            network: Some(network),
            _held: vec![Box::new(agent)],
        }
    }
    .boxed_local()
}

fn refused_account_token(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (agent, service, network) = one_account().await;
        let holding = Arc::new(Mutex::new(
            at_once(service.token())
                .await
                .expect("the token is held")
                .expect("the account's token"),
        ));
        let refusing = agent.clone();
        Subject {
            counted: grants(&network),
            act: Some(Box::new(move || {
                let (agent, service, holding) =
                    (refusing.clone(), service.clone(), holding.clone());
                async move {
                    let refused = holding.lock().expect("the token held").clone();
                    let agents = agent.token().borrow().clone();
                    let (_, renewed) =
                        futures::join!(agent.refresh(agents.as_deref()), service.renew(&refused));
                    let renewed = renewed.expect("the token renewed");
                    service
                        .renew(&refused)
                        .await
                        .expect("the token renewed, named again");
                    *holding.lock().expect("the token held") = renewed;
                }
                .boxed_local()
            })),
            network: Some(network),
            _held: vec![Box::new(agent)],
        }
    }
    .boxed_local()
}

// ── A worker's claims ───────────────────────────────────────────────────

/// A dispatcher with one job: it answers `job:claim` with it.
fn dispatcher(operation: &str, _: &Map<String, Value>) -> Result<Option<Value>, String> {
    match operation {
        "job:claim" => Ok(Some(json!({
            "status": "running",
            "metadata": {
                "id": "job-1",
                "type": "mark",
                "userId": "did:web:example.org:users:alice",
                "created": "2026-10-01T00:00:00.000Z",
                "revision": 2,
                "retryCount": 0,
                "maxRetries": 1,
            },
            "params": { "resourceId": "res-1", "motivation": "highlighting" },
            "startedAt": "2026-10-01T00:00:01.000Z",
            "progress": {},
        }))),
        other => Err(format!(
            "the dispatcher was asked {other}, which it does not answer"
        )),
    }
}

fn held_job_stall(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let transport = FaultyTransport::answering(&JOB_CLAIM_CHANNELS, vec![], dispatcher);
        let client = create_test_client(TestClientOptions {
            transport: Some(transport),
            ..TestClientOptions::new(ClientTiming::default())
        })
        .client;
        let accepts: Vec<JobFilter> = serde_json::from_value(
            json!([{ "jobType": "mark", "params": { "motivation": "highlighting" } }]),
        )
        .expect("a filter");
        let claims = client.job.claim(ClaimOptions::new(accepts));
        let stalls = Arc::new(AtomicUsize::new(0));
        let counting = stalls.clone();
        let mut stalled = claims.stalled();
        tokio::spawn(async move {
            while let Some(Ok(_)) = stalled.next().await {
                counting.fetch_add(1, Ordering::SeqCst);
            }
        });
        let job = match at_once(claims.next()).await.expect("a claim") {
            Some(Ok(job)) => Arc::new(job),
            Some(Err(refusal)) => panic!("the claim was refused: {refusal:?}"),
            None => panic!("the claiming has ended"),
        };
        Subject {
            counted: Box::new(move || stalls.load(Ordering::SeqCst)),
            act: Some(Box::new(move || {
                let job = job.clone();
                async move {
                    job.progress(JobProgress::new(50.0))
                        .await
                        .expect("the progress is reported");
                }
                .boxed_local()
            })),
            network: None,
            _held: vec![Box::new(claims), Box::new(client)],
        }
    }
    .boxed_local()
}

// ── Discovery ───────────────────────────────────────────────────────────

/// A launcher's document: one managed knowledge base at the first read, and
/// unchanged at every read after it.
#[derive(Default)]
struct LauncherDocument {
    reads: AtomicUsize,
}

impl DiscoveryTransport for LauncherDocument {
    fn read(&self) -> BoxFuture<'_, DiscoveryRead> {
        let read = self.reads.fetch_add(1, Ordering::SeqCst) + 1;
        Box::pin(async move {
            if read > 1 {
                return DiscoveryUnchanged::new().into();
            }
            let managed: DiscoveredKB = serde_json::from_value(json!({
                "host": "localhost", "port": 4000, "placement": "local",
                "managedBy": "xynolog-launcher", "did": "did:web:example.org:kb-a",
            }))
            .expect("a managed knowledge base");
            DiscoveryManaged::new(vec![managed]).into()
        })
    }
}

fn discovery(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let document = Arc::new(LauncherDocument::default());
        let mut diffs = subscribe_discovery(document.clone(), xynolog::timing::DISCOVERY_INTERVAL);
        tokio::spawn(async move { while diffs.next().await.is_some() {} });
        Subject {
            counted: Box::new(move || document.reads.load(Ordering::SeqCst)),
            act: None,
            network: None,
            _held: Vec::new(),
        }
    }
    .boxed_local()
}

// ── A client's queries and caches ───────────────────────────────────────

/// A knowledge base that answers every `browse:events-requested`.
fn history(operation: &str, asked: &Map<String, Value>) -> Result<Option<Value>, String> {
    match operation {
        "browse:events-requested" => Ok(Some(
            json!({ "events": [], "total": 0, "resourceId": asked["resourceId"] }),
        )),
        other => Err(format!(
            "the knowledge base was asked {other}, which it does not answer"
        )),
    }
}

fn invalidation_window(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let transport = FaultyTransport::answering(BRIDGED_CHANNELS, vec![], history);
        let client = create_test_client(TestClientOptions {
            transport: Some(transport.clone()),
            ..TestClientOptions::new(ClientTiming::default())
        })
        .client;
        let watching = client.browse.events(&as_id("res-1")).watch();
        let hearing = client.clone();
        Subject {
            counted: Box::new(move || {
                transport
                    .request_log()
                    .iter()
                    .filter(|entry| entry.channel == "browse:events-requested")
                    .count()
            }),
            act: Some(Box::new(move || {
                let added = json!({
                    "id": "evt-1", "type": "mark:added", "timestamp": "2026-10-01T12:00:00.000Z",
                    "userId": "did:web:example.org:users:alice", "resourceId": "res-1",
                    "version": 1, "payload": {}, "metadata": { "sequenceNumber": 1 },
                });
                hearing.bus().emit(
                    "mark:added",
                    added.as_object().cloned().expect("an object"),
                    Envelope::default(),
                );
                async {}.boxed_local()
            })),
            network: None,
            _held: vec![Box::new(watching), Box::new(client)],
        }
    }
    .boxed_local()
}

/// A cache's storage: it keeps nothing to begin with, and counts each save.
#[derive(Default)]
struct Saves(AtomicUsize);

impl CachePersister<String, usize> for Saves {
    fn load(&self) -> Option<HashMap<String, usize>> {
        None
    }

    fn written(
        &self,
        _: &String,
        value: &usize,
    ) -> Result<String, Box<dyn std::error::Error + Send + Sync>> {
        Ok(value.to_string())
    }

    fn save<'a>(
        &'a self,
        _: &'a HashMap<String, String>,
    ) -> BoxFuture<'a, Result<(), Box<dyn std::error::Error + Send + Sync>>> {
        Box::pin(async move {
            self.0.fetch_add(1, Ordering::SeqCst);
            Ok(())
        })
    }
}

fn save_debounce(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let saves = Arc::new(Saves::default());
        let cache = Cache::persisted(
            |key: String| async move {
                Err(format!("a cache that is only written fetched {key}").into())
            },
            saves.clone(),
        );
        let changes = Cell::new(0);
        Subject {
            counted: Box::new(move || saves.0.load(Ordering::SeqCst)),
            act: Some(Box::new(move || {
                changes.set(changes.get() + 1);
                cache.set(&"a key".to_owned(), changes.get()).expect("set");
                async {}.boxed_local()
            })),
            network: None,
            _held: Vec::new(),
        }
    }
    .boxed_local()
}

/// A job queue with one job, `job-1`, which it creates when asked and says is
/// running whenever it is asked.
fn job_queue(operation: &str, _: &Map<String, Value>) -> Result<Option<Value>, String> {
    match operation {
        "job:create" => Ok(Some(json!({ "jobId": "job-1" }))),
        "job:status-requested" => Ok(Some(json!({
            "status": "running",
            "metadata": {
                "id": "job-1",
                "type": "mark",
                "userId": "did:web:example.org:users:alice",
                "created": "2026-10-01T00:00:00.000Z",
                "revision": 2,
                "retryCount": 0,
                "maxRetries": 1,
            },
            "params": { "resourceId": "res-1" },
            "startedAt": "2026-10-01T00:00:01.000Z",
            "progress": {},
        }))),
        other => Err(format!(
            "the job queue was asked {other}, which it does not answer"
        )),
    }
}

fn job_follower(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let transport = FaultyTransport::answering(BRIDGED_CHANNELS, vec![], job_queue);
        let client = create_test_client(TestClientOptions {
            transport: Some(transport.clone()),
            ..TestClientOptions::new(ClientTiming::default())
        })
        .client;
        let mut following = client
            .mark
            .delegate(&as_id("res-1"), HighlightingJobParams::new().into());
        tokio::spawn(async move { while following.next().await.is_some() {} });
        let (counting, delivering) = (transport.clone(), transport);
        Subject {
            counted: Box::new(move || {
                counting
                    .emitted()
                    .iter()
                    .filter(|frame| frame.bus_frame.channel == "job:status-requested")
                    .count()
            }),
            act: Some(Box::new(move || {
                let report = json!({
                    "resourceId": "res-1", "jobId": "job-1", "jobType": "mark",
                    "percentage": 10, "progress": { "percentage": 10 },
                });
                delivering.deliver(Frame {
                    bus_frame: BusFrame {
                        channel: "job:report-progress".to_owned(),
                        payload: report.as_object().cloned().expect("an object"),
                        correlation_id: None,
                        scope: None,
                    },
                    trace: None,
                    stream_id: None,
                });
                async {}.boxed_local()
            })),
            network: None,
            _held: vec![Box::new(client)],
        }
    }
    .boxed_local()
}

/// How a poll ended, once it has.
type Polled = Arc<Mutex<Option<Result<Job, XynologError>>>>;

/// A client's `job.poll_until_complete` of `job-1`, naming no interval and no
/// limit of its own, set going as the case begins, over a job queue that
/// says the job is running whenever it is asked: the transport it asks over,
/// the client, and how the poll ended, once it has.
fn polling() -> (FaultyTransport, Arc<XynologClient>, Polled) {
    let transport = FaultyTransport::answering(BRIDGED_CHANNELS, vec![], job_queue);
    let client = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client;
    let ended: Polled = Arc::new(Mutex::new(None));
    let (asking, telling) = (client.clone(), ended.clone());
    tokio::spawn(async move {
        let polled = asking
            .job
            .poll_until_complete(&as_id("job-1"), None, None)
            .await;
        *telling.lock().expect("the outcome") = Some(polled);
    });
    (transport, client, ended)
}

fn job_poll(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (transport, client, ended) = polling();
        Subject {
            counted: Box::new(move || {
                // How it fails is what jobPollTimeout counts.
                if let Some(Ok(answer)) = &*ended.lock().expect("the outcome") {
                    panic!("the poll ended: {answer:?}");
                }
                transport
                    .emitted()
                    .iter()
                    .filter(|frame| frame.bus_frame.channel == "job:status-requested")
                    .count()
            }),
            act: None,
            network: None,
            _held: vec![Box::new(client)],
        }
    }
    .boxed_local()
}

fn job_poll_timeout(_: Option<ClientClockCasesGiven>) -> LocalBoxFuture<'static, Subject> {
    async move {
        let (_, client, ended) = polling();
        Subject {
            counted: Box::new(move || match &*ended.lock().expect("the outcome") {
                None => 0,
                Some(Err(XynologError::Bus(failed)))
                    if failed.code == BusRequestErrorCode::Timeout =>
                {
                    1
                }
                Some(other) => panic!("the poll ended otherwise: {other:?}"),
            }),
            act: None,
            network: None,
            _held: vec![Box::new(client)],
        }
    }
    .boxed_local()
}

/// How this SDK builds each subject the table names.
const SUBJECTS: [(ClientClockCasesSubject, Build); 24] = [
    (ClientClockCasesSubject::RefusedStream, refused_stream),
    (ClientClockCasesSubject::UnansweredStream, unanswered_stream),
    (ClientClockCasesSubject::DegradedStream, degraded_stream),
    (ClientClockCasesSubject::ScopeTaken, scope_taken),
    (ClientClockCasesSubject::ScopeLetGo, scope_let_go),
    (ClientClockCasesSubject::HandoffLinger, handoff_linger),
    (ClientClockCasesSubject::Renewal, renewal),
    (ClientClockCasesSubject::DeviceGrant, device_grant),
    (ClientClockCasesSubject::HeldJobStall, held_job_stall),
    (ClientClockCasesSubject::Discovery, discovery),
    (
        ClientClockCasesSubject::InvalidationWindow,
        invalidation_window,
    ),
    (ClientClockCasesSubject::SaveDebounce, save_debounce),
    (ClientClockCasesSubject::JobFollower, job_follower),
    (
        ClientClockCasesSubject::UnansweredRequest,
        unanswered_request,
    ),
    (ClientClockCasesSubject::UnansweredEmit, unanswered_emit),
    (
        ClientClockCasesSubject::RefusedBusRequest,
        refused_bus_request,
    ),
    (
        ClientClockCasesSubject::TimedOutBusRequest,
        timed_out_bus_request,
    ),
    (ClientClockCasesSubject::JobPoll, job_poll),
    (ClientClockCasesSubject::JobPollTimeout, job_poll_timeout),
    (
        ClientClockCasesSubject::RefusedAgentSignIn,
        refused_agent_sign_in,
    ),
    (
        ClientClockCasesSubject::UnreachableAgentSignIn,
        unreachable_agent_sign_in,
    ),
    (
        ClientClockCasesSubject::RefusedAgentGrant,
        refused_agent_grant,
    ),
    (
        ClientClockCasesSubject::SharedAccountToken,
        shared_account_token,
    ),
    (
        ClientClockCasesSubject::RefusedAccountToken,
        refused_account_token,
    ),
];

// ── A case, played ──────────────────────────────────────────────────────

async fn perform(step: &ClientClockCasesStepsItem, subject: &Subject) -> Result<(), String> {
    match step {
        ClientClockCasesStepsItem::String(ClientClockCasesItemStepsItem::Settle) => {
            settle().await;
        }
        ClientClockCasesStepsItem::String(ClientClockCasesItemStepsItem::Act) => {
            let act = subject.act.as_ref().ok_or("the subject has no action")?;
            at_once(act()).await?;
            settle().await;
        }
        ClientClockCasesStepsItem::Pass(passed) => pass(duration_ms(&passed.pass)).await,
        ClientClockCasesStepsItem::Counted(stated) => {
            settle().await;
            if let Some(network) = subject.network.as_ref() {
                let strays = network.ledger.strays.lock().expect("the ledger").clone();
                if !strays.is_empty() {
                    return Err(format!(
                        "the gateway was asked what its subject does not have it answer: {strays:?}"
                    ));
                }
            }
            let counted = (subject.counted)();
            let stated = u64::try_from(stated.counted).map_err(|_| "a count is a whole number")?;
            if counted as u64 != stated {
                return Err(format!("counted {counted}, not {stated}"));
            }
        }
    }
    Ok(())
}

async fn play(case: &ClientClockCasesCasesItem) -> Result<(), String> {
    let (_, build) = SUBJECTS
        .iter()
        .find(|(subject, _)| *subject == case.subject)
        .ok_or_else(|| format!("no subject {} this runner builds", case.subject.as_str()))?;
    let subject = build(case.given.clone()).await;
    let mut at_ms = 0;
    for (at, step) in case.steps.iter().enumerate() {
        perform(step, &subject)
            .await
            .map_err(|broken| format!("steps[{at}] {step:?}, at {at_ms} ms: {broken}"))?;
        if let ClientClockCasesStepsItem::Pass(passed) = step {
            at_ms += duration_ms(&passed.pass);
        }
    }
    Ok(())
}

/// A case on a runtime of its own, whose clock starts paused: what it broke,
/// or what it panicked with.
fn played(case: &ClientClockCasesCasesItem) -> Result<(), String> {
    let runtime = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .start_paused(true)
        .build()
        .expect("a runtime");
    catch_unwind(AssertUnwindSafe(|| runtime.block_on(play(case)))).unwrap_or_else(|panic| {
        Err(panic
            .downcast_ref::<String>()
            .cloned()
            .or_else(|| panic.downcast_ref::<&str>().map(|said| (*said).to_owned()))
            .unwrap_or_else(|| "it panicked".to_owned()))
    })
}

// ── The tests ───────────────────────────────────────────────────────────

#[test]
fn this_runner_builds_every_subject_the_table_names_and_no_other() {
    let built: BTreeSet<ClientClockCasesSubject> =
        SUBJECTS.iter().map(|(subject, _)| *subject).collect();
    let named: BTreeSet<ClientClockCasesSubject> =
        cases().iter().map(|case| case.subject).collect();
    assert_eq!(built, named);
}

#[test]
fn a_wait_ends_when_its_case_says() {
    let broken: Vec<String> = cases()
        .iter()
        .filter_map(|case| {
            played(case)
                .err()
                .map(|broken| format!("{}: {}: {broken}", case.subject.as_str(), case.case))
        })
        .collect();
    assert!(broken.is_empty(), "{broken:#?}");
}

#[test]
fn the_runner_fails_a_case_whose_wait_ends_a_millisecond_early() {
    let mut told = cases()
        .iter()
        .find(|case| case.subject == ClientClockCasesSubject::RefusedStream)
        .expect("a case of a refused stream")
        .clone();
    // The last millisecond of the first wait: the case is told the stream
    // was opened again in it.
    assert_eq!(
        told.steps[2],
        ClientClockCasesStepsItem::Counted(ClientClockCasesCounted { counted: 1 })
    );
    told.steps[2] = ClientClockCasesStepsItem::Counted(ClientClockCasesCounted { counted: 2 });
    let broken = played(&told).expect_err("the case fails");
    assert!(broken.starts_with("steps[2]"), "{broken}");
}
