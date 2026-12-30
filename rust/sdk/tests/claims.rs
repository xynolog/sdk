//! `job.claim`: a worker's claims and the jobs it comes to hold.
//!
//! The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker
//! conformance suite (protocol/conformance/worker) holds them on the wire. These
//! are the same rules over a transport the test answers by hand, where a
//! moment between two frames can be chosen, and those the suite leaves to an
//! SDK's own tests: a client of several workers, an error cut to its longest,
//! and a commit under way when its attempt ends. The stand-in dispatcher below
//! keeps who holds what, and answers each claim with what a test offered,
//! refused, or with nothing pending; the stand-in record answers each commit.

mod protocol;

use opentelemetry::Context;
use opentelemetry::context::FutureExt;
use opentelemetry::trace::{SpanContext, SpanId, TraceContextExt, TraceFlags, TraceId, TraceState};
use serde_json::{Map, Value, json};
use std::collections::{HashMap, VecDeque};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::time::Instant;
use xynolog::bus::reply_channels_for;
use xynolog::claims::{Claims, HeldJob, JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, Worker};
use xynolog::client::{ClientTiming, XynologClient};
use xynolog::errors::{BusRequestError, BusRequestErrorCode, XynologError};
use xynolog::prelude::*;
use xynolog::retry::{FOLLOW, RetryFacts};
use xynolog::testing::{FaultAction, FaultyTransport, TestClientOptions, create_test_client};
use xynolog::timing::{ERRORS_KEPT_FOR_FIRST_READER_COUNT, JOB_CLAIM_TIMEOUT};
use xynolog::transport::{Events, Frame};
use xynolog::types::{
    Annotation, BusFrame, ClaimOptions, ClaimRefusal, ConnectionState, Engine, FailureClass,
    FrameRefusal, FrameRefusalReason, HeldJobStall, InferenceLimits, Instrument, Job,
    JobCheckpoint, JobFailure, JobFilter, JobProgress, JobReached, JobReply, JobType, JobYield,
    MarkJobDone, MarkJobParams, ResourceId, TraceCarrier, YieldJobParams, YieldJobResult,
};

/// The dispatcher and the record a test stands in for.
///
/// What a claim is offered is held by the worker that claimed it until its
/// end is said, and each list of a client's workers is answered with what is
/// held. The record acknowledges every commit a test gives it no failure to
/// answer with. Whether an answer arrives is the wire's: a reply the schedule
/// drops is one nobody got.
#[derive(Default)]
struct Peers {
    /// What the next claims are answered with.
    offered: Mutex<VecDeque<Value>>,
    /// The jobs that run.
    held: Mutex<Vec<Value>>,
    /// How each attempt's end was answered, by the job's id.
    over: Mutex<HashMap<String, Value>>,
    /// The failures the next requests of an operation are answered with.
    refusals: Mutex<HashMap<String, VecDeque<Value>>>,
}

impl Peers {
    fn hold(&self, job: Value) {
        self.held.lock().expect("the jobs that run").push(job);
    }

    fn refusal(&self, operation: &str) -> Option<Value> {
        let scripted = self
            .refusals
            .lock()
            .expect("the refusals")
            .get_mut(operation)
            .and_then(VecDeque::pop_front);
        let idle = operation == "job:claim" && self.offered.lock().expect("the queue").is_empty();
        scripted.or_else(|| {
            idle.then(|| json!({ "message": "No pending job matches", "code": "none-pending" }))
        })
    }

    fn answer(&self, operation: &str, payload: &Map<String, Value>) -> Result<Value, String> {
        let nothing = || format!("nothing is scripted to answer {operation}");
        let mut held = self.held.lock().expect("the jobs that run");
        let named = held
            .iter()
            .position(|job| Some(&job["metadata"]["id"]) == payload.get("jobId"));
        match operation {
            "job:register-workers" => {
                let shown = held.iter().map(|job| {
                    json!({
                        "jobId": job["metadata"]["id"],
                        "worker": job["worker"],
                        "attempt": job["attempt"],
                    })
                });
                Ok(json!({ "held": shown.collect::<Vec<_>>() }))
            }
            "job:claim" => {
                let mut offered = self.offered.lock().expect("the queue");
                let mut reply = offered.pop_front().ok_or_else(nothing)?;
                if let Some(job @ Value::Object(_)) = reply.get_mut("job") {
                    job["worker"] = payload["worker"].clone();
                    held.retain(|other| other["metadata"]["id"] != job["metadata"]["id"]);
                    held.push(job.clone());
                }
                Ok(reply)
            }
            "job:settle" => {
                // An end that was answered already is answered alike.
                let mut over = self.over.lock().expect("the attempts that are over");
                if let Some(at) = named {
                    let answer =
                        json!({ "accepted": true, "job": ended(held.remove(at), payload) });
                    over.insert(payload["jobId"].to_string(), answer);
                }
                over.get(&payload["jobId"].to_string())
                    .cloned()
                    .ok_or_else(nothing)
            }
            "job:status-requested" => Ok(held[named.ok_or_else(nothing)?].clone()),
            "mark:commit" => {
                let annotations = payload["annotations"].as_array().ok_or_else(nothing)?;
                let ids: Vec<&Value> = annotations.iter().map(|each| &each["id"]).collect();
                Ok(json!({ "persisted": ids.len(), "annotationIds": ids }))
            }
            _ => Err(nothing()),
        }
    }
}

/// The job as the queue has it once its attempt has `end`.
fn ended(mut job: Value, end: &Map<String, Value>) -> Value {
    let at = "2026-01-01T00:00:09.000Z";
    let revision = job["metadata"]["revision"].as_u64().expect("a revision");
    job["metadata"]["revision"] = json!(revision + 1);
    let fields = job.as_object_mut().expect("a job");
    fields.remove("heardAt");
    fields.remove("worker");
    let stop = fields.remove("cancelRequested");
    let status = match (end["outcome"].as_str(), stop) {
        (Some("completed"), _) => "complete",
        (Some("failed"), _) => "failed",
        (_, Some(stop)) => {
            fields.insert("cancelRequested".to_owned(), stop);
            "cancelled"
        }
        _ => {
            for of_the_attempt in ["startedAt", "progress"] {
                fields.remove(of_the_attempt);
            }
            let (attempt, holder) = (fields.remove("attempt"), fields.remove("holder"));
            let last = json!({ "attempt": attempt, "holder": holder, "endedAt": at });
            fields.insert("lastAttempt".to_owned(), last);
            "pending"
        }
    };
    fields.insert("status".to_owned(), json!(status));
    if status != "pending" {
        fields.insert("completedAt".to_owned(), json!(at));
    }
    for stated in ["result", "error", "failureClass"] {
        if let Some(value) = end.get(stated) {
            fields.insert(stated.to_owned(), value.clone());
        }
    }
    job
}

/// The context of code inside the span `span_id` of the trace `trace_id`.
fn inside(trace_id: &str, span_id: &str) -> Context {
    Context::new().with_remote_span_context(SpanContext::new(
        TraceId::from_hex(trace_id).expect("a trace id"),
        SpanId::from_hex(span_id).expect("a span id"),
        TraceFlags::SAMPLED,
        false,
        TraceState::default(),
    ))
}

/// The context of code inside a span of the trace `digit` names, which is
/// no job's: as a worker's code serving something else is.
fn in_span(digit: char) -> Context {
    let hex = |length: usize| digit.to_string().repeat(length);
    inside(&hex(32), &hex(16))
}

/// The span a worker's code opened for a job, in the job's trace.
const WORKERS_SPAN: &str = "5555555555555555";

/// The context of code inside the span a worker's code opened for `job`, as
/// it is when it does something for the job.
fn in_the_jobs_span(job: &HeldJob) -> Context {
    inside(&trace_id(job.trace()), WORKERS_SPAN)
}

/// The trace a reply arrives in, and its id.
const REPLY_TRACE: &str = "0af7651916cd43dd8448eb211c80319c";

fn reply_trace() -> TraceCarrier {
    TraceCarrier {
        traceparent: format!("00-{REPLY_TRACE}-b7ad6b7169203331-01"),
        tracestate: None,
    }
}

struct World {
    client: Arc<XynologClient>,
    transport: FaultyTransport,
    peers: Arc<Peers>,
}

/// An annotation as the wire carries one: already made, with its id.
fn annotated(id: &str) -> Value {
    json!({
        "@context": "http://www.w3.org/ns/anno.jsonld",
        "type": "Annotation",
        "id": id,
        "motivation": "highlighting",
        "target": {
            "source": "res-1",
            "selector": { "type": "TextQuoteSelector", "exact": format!("the words of {id}") },
        },
        "created": "2026-01-01T00:00:00.000Z",
    })
}

/// A resource as the wire describes one.
fn described(id: &str) -> Value {
    json!({
        "@context": "https://schema.org", "@id": id, "name": "A resource",
        "representations": [{ "mediaType": "text/plain", "checksum": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08", "rel": "display" }]
    })
}

/// A context gathered for `focus`, as a yield job's params carry one.
fn gathered(focus: Value) -> Value {
    json!({ "focus": focus, "graph": { "nodes": [], "edges": [] }, "metadata": {} })
}

/// A highlighting job's params.
fn highlighting() -> Value {
    json!({ "motivation": "highlighting" })
}

/// A tagging job's params, as the caller sent them.
fn tagging() -> Value {
    json!({ "motivation": "tagging", "schemaId": "legal-irac", "categories": ["Issue"] })
}

/// The params of a yield job that makes a resource, without the context it is
/// made from, which stands beside the job.
fn generation() -> Value {
    json!({ "yields": "resource", "title": "A summary", "storageUri": "file://summary.md" })
}

/// An annotation as a worker hands one to a commit.
fn annotation(id: &str) -> Annotation {
    serde_json::from_value(annotated(id)).expect("an annotation")
}

fn resource(id: &str) -> ResourceId {
    id.parse().expect("a resource id")
}

/// What a worker states it did something with: the model `name`.
fn used(name: &str) -> Option<Vec<Instrument>> {
    Some(vec![Instrument::new(name)])
}

/// What a yield job reports it made.
fn made() -> YieldJobResult {
    serde_json::from_value(json!({ "truncated": false, "citations": 2, "citationsDropped": 1 }))
        .expect("a result")
}

/// What a worker's stream names: the channels it claims by and those it
/// commits by.
fn a_workers_channels() -> Vec<&'static str> {
    JOB_CLAIM_CHANNELS
        .into_iter()
        .chain(JOB_COMMIT_CHANNELS)
        .collect()
}

/// A client's list of its workers and the requests after it, each met by one
/// of `schedule`, and every one after those delivered.
fn world_scheduling(channels: &[&str], mut schedule: Vec<FaultAction>) -> World {
    schedule.extend([FaultAction::Deliver; 64]);
    let peers = Arc::new(Peers::default());
    let answering = peers.clone();
    let transport = FaultyTransport::answering(channels, schedule, move |operation, payload| {
        answering.answer(operation, payload).map(Some)
    });
    let refusing = peers.clone();
    transport.refuse_when(move |operation, _| refusing.refusal(operation));
    let client = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client;
    World {
        client,
        transport,
        peers,
    }
}

/// A client whose list is answered, and what befalls the reply to each claim,
/// end and commit after it.
fn world_meeting(schedule: Vec<FaultAction>) -> World {
    let after_the_list = [vec![FaultAction::Deliver], schedule].concat();
    world_scheduling(&a_workers_channels(), after_the_list)
}

/// A world whose first claim is answered too, and what befalls the reply to
/// each sending of a commit after it.
fn world_replying(replies: &[FaultAction]) -> World {
    world_meeting([&[FaultAction::Deliver], replies].concat())
}

fn world() -> World {
    world_meeting(vec![])
}

fn object(value: Value) -> Map<String, Value> {
    value.as_object().cloned().expect("an object")
}

/// A job somebody holds, in its first attempt, as the queue has it.
fn running(id: &str, job_type: &str, metadata: Value, params: Value) -> Value {
    let mut job = json!({
        "status": "running",
        "metadata": {
            "id": id,
            "type": job_type,
            "userId": "did:web:kb.example:users:u",
            "created": "2026-01-01T00:00:00.000Z",
            "revision": 2,
            "retryCount": 0,
            "maxRetries": 1,
        },
        "params": { "resourceId": "res-1" },
        "attempt": 1,
        "holder": "did:web:kb.example:users:w",
        "startedAt": "2026-01-01T00:00:01.000Z",
        "progress": {},
        "heardAt": "2026-01-01T00:00:01.000Z",
    });
    for (part, more) in [("metadata", metadata), ("params", params)] {
        job[part]
            .as_object_mut()
            .expect("an object")
            .extend(object(more));
    }
    job
}

/// A `mark` job that waits for somebody, of `motivation`. It states less than
/// the spec has a tagging job state, on purpose: an announcement is compared
/// with what a worker takes as it came, so one this SDK could not type still
/// wakes a worker that takes it.
fn waiting(motivation: &str) -> Value {
    json!({
        "status": "pending",
        "metadata": {
            "id": "job-announced", "type": "mark", "userId": "did:web:kb.example:users:u",
            "created": "2026-01-01T00:00:00.000Z", "revision": 1,
            "retryCount": 0, "maxRetries": 1,
        },
        "params": { "resourceId": "res-9", "motivation": motivation },
    })
}

fn mark(motivation: &str) -> JobFilter {
    serde_json::from_value(json!({ "jobType": "mark", "params": { "motivation": motivation } }))
        .expect("a filter")
}

fn everything() -> Vec<JobFilter> {
    let mut accepts: Vec<JobFilter> = [
        "highlighting",
        "commenting",
        "assessing",
        "linking",
        "tagging",
    ]
    .into_iter()
    .map(mark)
    .collect();
    let resources = json!({ "jobType": "yield", "params": { "yields": "resource" } });
    accepts.push(serde_json::from_value(resources).expect("a filter"));
    accepts
}

/// A worker of no engine.
fn worker(accepts: Vec<JobFilter>) -> Worker {
    Worker::new(accepts, None, None)
}

impl World {
    /// The next claim is answered with `job`.
    fn offer(&self, job: Value) {
        self.offer_reply(json!({ "job": job }));
    }

    fn offer_reply(&self, reply: Value) {
        let mut offered = self.peers.offered.lock().expect("the queue");
        offered.push_back(reply);
    }

    /// The next requests of `operation` are answered with `failures`, each
    /// with one.
    fn refuse(&self, operation: &str, failures: impl IntoIterator<Item = Value>) {
        let mut refusals = self.peers.refusals.lock().expect("the refusals");
        refusals
            .entry(operation.to_owned())
            .or_default()
            .extend(failures);
    }

    fn claims(&self, accepts: Vec<JobFilter>) -> Claims {
        self.client.job.claim(&worker(accepts), None)
    }

    /// The queue says how `job` stands, to everyone.
    fn announce(&self, job: &Value) {
        let id = job["metadata"]["id"].clone();
        self.relay(json!({ "jobId": id, "job": job }));
    }

    fn relay(&self, announcement: Value) {
        self.transport.deliver(Frame {
            bus_frame: BusFrame {
                channel: "job:announce".to_owned(),
                payload: object(announcement),
                correlation_id: None,
                scope: None,
            },
            trace: None,
            stream_id: None,
        });
    }

    /// Every list of the client's workers sent so far.
    fn listed(&self) -> Vec<Value> {
        self.sent("job:register-workers")
    }

    /// Every `job:claim` sent so far.
    fn claimed(&self) -> Vec<Value> {
        self.sent("job:claim")
    }

    /// The trace id each frame sent on `channel` was sent in, in order: none
    /// for one sent in none.
    fn made_in(&self, channel: &str) -> Vec<Option<String>> {
        self.sent_under(channel)
            .into_iter()
            .map(|traceparent| traceparent?.split('-').nth(1).map(str::to_owned))
            .collect()
    }

    /// The `traceparent` each frame sent on `channel` was sent under, in
    /// order: the span it was sent in, or none.
    fn sent_under(&self, channel: &str) -> Vec<Option<String>> {
        self.requested(channel)
            .into_iter()
            .map(|frame| frame.trace.map(|trace| trace.traceparent))
            .collect()
    }

    fn sent(&self, channel: &str) -> Vec<Value> {
        self.requested(channel)
            .into_iter()
            .map(|frame| Value::Object(frame.bus_frame.payload))
            .collect()
    }

    /// Every frame sent on `channel` so far, in order, as it was sent.
    fn requested(&self, channel: &str) -> Vec<Frame> {
        self.transport
            .emitted()
            .into_iter()
            .filter(|frame| frame.bus_frame.channel == channel)
            .collect()
    }

    /// Answer the first `job:claim` by hand with `job`, in the trace
    /// `arrived_in`: the schedule dropped the dispatcher's own answer.
    fn answer_first_claim(&self, mut job: Value, arrived_in: TraceCarrier) {
        let claim = self.requested("job:claim").remove(0);
        job["worker"] = claim.bus_frame.payload["worker"].clone();
        self.peers.hold(job.clone());
        self.transport.deliver(Frame {
            bus_frame: BusFrame {
                channel: "job:claimed".to_owned(),
                payload: object(json!({ "response": { "job": job } })),
                correlation_id: claim.bus_frame.correlation_id,
                scope: None,
            },
            trace: Some(arrived_in),
            stream_id: None,
        });
    }

    /// A worker's claims whose commits wait `QUICK_COMMIT`, and are sent
    /// again `AGAIN` after they fail.
    fn quick_commits(&self) -> Claims {
        let options = ClaimOptions {
            mark_commit_timeout_ms: Some(millis(QUICK_COMMIT)),
            mark_commit_again_ms: Some(millis(AGAIN)),
            ..ClaimOptions::default()
        };
        self.client.job.claim(&worker(everything()), Some(options))
    }

    /// Everything said of a job, in order: what it reached, and its end.
    fn said(&self) -> Vec<(String, Value)> {
        self.transport
            .emitted()
            .into_iter()
            .map(|frame| frame.bus_frame)
            .filter(|sent| {
                ["job:report-progress", "job:checkpoint", "job:settle"]
                    .contains(&sent.channel.as_str())
            })
            .map(|sent| {
                assert_eq!(sent.scope, None, "{} is global", sent.channel);
                (sent.channel, Value::Object(sent.payload))
            })
            .collect()
    }
}

/// Let what is ready to run, run. The clock is paused, so this takes no time.
async fn turn() {
    tokio::time::sleep(Duration::from_millis(1)).await;
}

/// The job the claims hand out next.
async fn held(claims: &Claims) -> HeldJob {
    match claims.next().await {
        Some(Ok(job)) => job,
        Some(Err(refusal)) => panic!("the claim was refused: {refusal:?}"),
        None => panic!("the claiming has ended"),
    }
}

/// The refusal the claims hand out next.
async fn refused(claims: &Claims) -> ClaimRefusal {
    match claims.next().await {
        Some(Err(refusal)) => refusal,
        Some(Ok(job)) => panic!("{} was handed out", job.job_id()),
        None => panic!("the claiming has ended"),
    }
}

fn found(found: u64) -> xynolog::types::MarkJobResult {
    MarkJobDone::new(found).into()
}

/// Complete a held `mark` job that found nothing. A completion is its verb's,
/// so the verb is matched first.
async fn finish(job: HeldJob) -> JobReply {
    match job {
        HeldJob::Mark(job) => job.complete(found(0), None).await.expect("answered"),
        HeldJob::Yield(_) => panic!("not a mark job"),
    }
}

/// How long a sending of a commit waits, for a test that must not wait a
/// minute for the record.
const QUICK_COMMIT: Duration = Duration::from_millis(60);
/// How long after a sending failed it is sent again, beside it.
const AGAIN: Duration = Duration::from_millis(25);

/// `wait` as the milliseconds a `ClaimOptions` states it in.
fn millis(wait: Duration) -> u64 {
    u64::try_from(wait.as_millis()).expect("a test's wait is short")
}

/// The code `outcome` failed under.
fn code<T: std::fmt::Debug>(outcome: &Result<T, XynologError>) -> Option<&'static str> {
    let failed = outcome.as_ref().expect_err("it failed");
    failed.request_failure_code().map(|code| code.as_str())
}

/// What the gateway says while nobody who answers `operation` is connected.
fn nobody_connected(operation: &str) -> Value {
    json!({ "message": format!("nobody answers {operation}"), "code": "peer-unavailable" })
}

// ── A client says which workers it runs, and each claims when it is idle ──

#[tokio::test(start_paused = true)]
async fn says_nothing_until_its_claims_are_read() {
    let w = world();
    let _claims = w.claims(everything());
    turn().await;
    assert!(w.transport.emitted().is_empty());
}

#[tokio::test(start_paused = true)]
async fn a_client_lists_a_worker_as_it_is_and_the_worker_claims_by_its_id() {
    let w = world();
    let cursor = json!({ "next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0 });
    let mut job = running(
        "job-1",
        "mark",
        json!({ "retryCount": 1, "maxRetries": 3, "completedUnits": ["Person"], "unitCursors": { "Place": cursor } }),
        json!({ "motivation": "highlighting", "density": 3 }),
    );
    job["attempt"] = json!(4);
    w.offer(job);
    let engine = json!({ "provider": "anthropic", "model": "a-model" });
    let limits = json!({ "contextTokens": 200000, "maxOutputTokens": 8000 });
    let worker = Worker::new(
        vec![mark("highlighting")],
        Some(serde_json::from_value(engine.clone()).expect("an engine")),
        Some(serde_json::from_value(limits.clone()).expect("limits")),
    );
    let claims = w.client.job.claim(&worker, None);

    let job = held(&claims).await;

    let listed = w.listed();
    let client = listed[0]["client"].clone();
    assert!(client.is_string());
    let accepts = json!([{ "jobType": "mark", "params": { "motivation": "highlighting" } }]);
    let id = worker.id().0.as_str();
    assert_eq!(
        listed,
        [json!({
            "client": client, "number": 1,
            "workers": [{ "id": id, "accepts": accepts, "engine": engine, "limits": limits }],
        })]
    );
    assert_eq!(w.claimed(), [json!({ "worker": id })]);
    assert_eq!(job.job_id().as_str(), "job-1");
    assert_eq!(job.job_type(), JobType::Mark);
    assert_eq!(job.resource_id().as_str(), "res-1");
    assert_eq!(
        serde_json::to_value(job.params()).expect("params"),
        json!({ "resourceId": "res-1", "motivation": "highlighting", "density": 3 })
    );
    assert_eq!(
        (job.retry_count(), job.max_retries(), job.attempt().0),
        (1, 3, 4)
    );
    assert_eq!(job.completed_units(), ["Person"]);
    assert_eq!(
        serde_json::to_value(job.unit_cursors()).expect("cursors"),
        json!({ "Place": cursor })
    );
    assert!(!*job.cancelled().borrow());
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn a_held_job_is_accepted_when_a_filter_of_its_worker_states_what_it_is() {
    let w = world();
    for params in [highlighting(), tagging()] {
        w.offer(running("job-1", "mark", json!({}), params));
    }
    let claims = w.claims(vec![mark("highlighting")]);

    let mut accepted = Vec::new();
    for _ in 0..2 {
        let job = held(&claims).await;
        accepted.push(job.accepted());
        finish(job).await;
    }

    assert_eq!(accepted, [true, false]);
}

/// WORKER-CONTRACT G1, G2: a client has one list, of every worker it was
/// given, and all of them wait for its answer.
#[tokio::test(start_paused = true)]
async fn the_workers_of_a_client_are_one_list_and_none_claims_before_it_is_answered() {
    let w = world_scheduling(
        &a_workers_channels(),
        vec![FaultAction::DropReply, FaultAction::DropReply],
    );
    let (first, second) = (worker(everything()), worker(vec![mark("tagging")]));
    let claims = [&first, &second].map(|worker| Arc::new(w.client.job.claim(worker, None)));
    let reading = claims.clone().map(|claims| {
        tokio::spawn(async move {
            let refusals = [refused(&claims).await, refused(&claims).await];
            claims.next().await;
            refusals
        })
    });
    turn().await;
    // The list that was said as the first was read is unanswered, and the
    // second worker is on the one after it.
    assert_eq!(w.listed().len(), 1);
    tokio::time::sleep(2 * JOB_CLAIM_TIMEOUT).await;
    assert!(w.claimed().is_empty(), "neither claims");
    let listed = w.listed();
    let number = |list: &Value| list["number"].as_u64().expect("a number");
    assert_eq!(listed.iter().map(number).collect::<Vec<_>>(), [1, 2]);
    assert_eq!(listed[0]["client"], listed[1]["client"]);
    let ids = |list: &Value| -> Vec<Value> {
        let workers = list["workers"].as_array().expect("workers");
        workers.iter().map(|worker| worker["id"].clone()).collect()
    };
    assert_eq!(
        ids(&listed[1]),
        [json!(first.id().0), json!(second.id().0)],
        "the last list is the whole of them"
    );

    // The third is answered, and each claims for itself.
    tokio::time::sleep(JOB_CLAIM_TIMEOUT).await;
    let mut claimed: Vec<Value> = w.claimed().iter().map(|c| c["worker"].clone()).collect();
    let mut each = ids(&listed[1]);
    claimed.sort_by_key(ToString::to_string);
    each.sort_by_key(ToString::to_string);
    assert_eq!(claimed, each);
    for claims in &claims {
        claims.stop().await;
    }
    for reading in reading {
        for refusal in reading.await.expect("read") {
            assert_eq!(refusal.code, Some(BusRequestErrorCode::Timeout));
        }
    }
}

#[tokio::test(start_paused = true)]
async fn an_engines_limits_are_said_in_a_list_when_they_become_known_and_when_they_change() {
    let w = world();
    let worker = worker(everything());
    let claims = w.client.job.claim(&worker, None);
    let reading = tokio::spawn(async move { claims.next().await.is_none() });
    turn().await;
    let limits = |tokens: u64| InferenceLimits::new(tokens, 8000);

    worker.set_limits(limits(200_000));
    turn().await;
    worker.set_limits(limits(200_000));
    turn().await;
    worker.set_limits(limits(100_000));
    turn().await;

    let said: Vec<Value> = w
        .listed()
        .iter()
        .map(|list| list["workers"][0]["limits"]["contextTokens"].clone())
        .collect();
    assert_eq!(said, [Value::Null, json!(200_000), json!(100_000)]);
    assert_eq!(worker.limits(), Some(limits(100_000)));
    reading.abort();
}

#[tokio::test(start_paused = true)]
async fn what_an_earlier_run_of_the_program_left_is_ended_before_anybody_claims() {
    let w = world();
    let mut left = running("job-1", "mark", json!({}), highlighting());
    left["worker"] = json!("6f1c1a52-6a2f-4a7e-9d1c-0d6c1f7c2b11");
    w.peers.hold(left);
    w.offer(running("job-2", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());

    let job = held(&claims).await;

    let order: Vec<String> = w
        .transport
        .emitted()
        .into_iter()
        .map(|frame| frame.bus_frame.channel)
        .collect();
    assert_eq!(order, ["job:register-workers", "job:settle", "job:claim"]);
    assert_eq!(
        w.sent("job:settle"),
        [json!({
            "jobId": "job-1", "attempt": 1, "outcome": "failed", "failureClass": "transient",
            "error": "The program that was doing this job ended without saying how it went.",
        })]
    );
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn waits_for_the_stream_to_open_before_it_says_anything() {
    let w = world();
    w.transport.set_state(ConnectionState::Connecting);
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let reading = tokio::spawn(async move { (held(&claims).await, claims) });
    turn().await;
    assert!(w.transport.emitted().is_empty());

    w.transport.set_state(ConnectionState::Open);
    let (job, _claims) = reading.await.expect("read");
    assert_eq!((w.listed().len(), w.claimed().len()), (1, 1));
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn claims_again_as_soon_as_an_end_is_answered_however_it_ended() {
    let w = world();
    for id in ["job-1", "job-2", "job-3"] {
        w.offer(running(id, "mark", json!({}), highlighting()));
    }
    let claims = w.claims(everything());

    let completed = finish(held(&claims).await).await;
    assert!(completed.accepted);
    assert!(matches!(completed.job, Job::JobComplete(_)));
    let second = held(&claims).await;
    assert_eq!((w.claimed().len(), second.job_id().as_str()), (2, "job-2"));

    let failed = second.fail("kaboom", JobFailure::default(), None).await;
    assert!(matches!(
        failed.expect("answered").job,
        Job::JobFailed(failed) if failed.error.0 == "kaboom"
    ));
    let third = held(&claims).await;
    assert_eq!(w.claimed().len(), 3);

    let released = third.release(None, None).await.expect("answered");
    assert!(
        matches!(released.job, Job::JobPending(job) if job.last_attempt.is_some()),
        "it waits for somebody again"
    );
    turn().await;
    assert_eq!(
        w.claimed().len(),
        4,
        "the end asks, and is told nothing is pending"
    );
}

/// An end that comes too late is answered all the same, and the worker goes
/// on: it is no failure.
#[tokio::test(start_paused = true)]
async fn an_end_the_queue_did_not_take_is_an_answer_and_counts_as_no_completion() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    let mut now = running("job-1", "mark", json!({ "revision": 5 }), highlighting());
    now["attempt"] = json!(2);
    let answer = json!({ "accepted": false, "job": now });
    w.transport.queue_reply("job:settle", [Some(answer)]);

    let reply = finish(job).await;

    assert!(!reply.accepted);
    assert!(matches!(reply.job, Job::JobRunning(job) if job.attempt.0 == 2));
    turn().await;
    assert_eq!(claims.vitals().jobs_completed, 0);
    assert_eq!(w.claimed().len(), 2);
}

#[tokio::test(start_paused = true)]
async fn an_announcement_of_a_job_it_takes_makes_an_idle_worker_claim_and_no_other_does() {
    let w = world();
    let worker = worker(vec![mark("tagging")]);
    let claims = w.client.job.claim(&worker, None);
    let reading = tokio::spawn(async move { held(&claims).await });
    turn().await;
    assert_eq!(
        w.claimed().len(),
        1,
        "the first claim, answered with nothing pending"
    );

    w.announce(&waiting("highlighting"));
    let mut somebodys = running("job-5", "mark", json!({}), tagging());
    w.announce(&somebodys);
    somebodys["worker"] = json!("somebody else's worker");
    w.announce(&somebodys);
    w.relay(json!({ "jobId": "job-5" }));
    turn().await;
    assert_eq!(
        w.claimed().len(),
        1,
        "no round trip for a job this worker does not take, or that is somebody's"
    );

    w.announce(&waiting("tagging"));
    turn().await;
    assert_eq!(w.claimed().len(), 2);

    // It is said to hold a job it never heard of: the claim's answer was lost.
    w.offer(running("job-1", "mark", json!({}), tagging()));
    let mut its_own = running("job-1", "mark", json!({}), tagging());
    its_own["worker"] = json!(worker.id().0);
    w.announce(&its_own);
    let job = reading.await.expect("read");
    assert_eq!(w.claimed().len(), 3);
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn an_announcement_while_a_job_is_held_causes_no_claim_and_the_end_does() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;

    w.announce(&waiting("highlighting"));
    turn().await;
    assert_eq!(w.claimed().len(), 1, "no claim while holding a job");

    finish(job).await;
    turn().await;
    assert_eq!(w.claimed().len(), 2);
}

#[tokio::test(start_paused = true)]
async fn an_announcement_during_a_claim_in_flight_earns_exactly_one_more() {
    // The first claim's answer takes a while; every later one is prompt.
    let w = world_meeting(vec![FaultAction::Delay(Duration::from_millis(50))]);
    let claims = w.claims(everything());
    tokio::spawn(async move { claims.next().await });
    turn().await;
    assert_eq!(w.claimed().len(), 1);

    // Two announcements land while it is in flight: one bit, not a counter.
    w.announce(&waiting("highlighting"));
    w.announce(&waiting("commenting"));
    turn().await;
    assert_eq!(w.claimed().len(), 1);

    tokio::time::sleep(Duration::from_millis(60)).await;
    assert_eq!(w.claimed().len(), 2, "exactly one more");
    tokio::time::sleep(Duration::from_millis(200)).await;
    assert_eq!(
        w.claimed().len(),
        2,
        "then nothing until the next idle moment"
    );
}

/// What the worker's transport delivers in place of an announcement it
/// could not read: one whose payload is no object.
fn refused_announcement() -> FrameRefusal {
    FrameRefusal {
        channel: "job:announce".to_owned(),
        member: "payload".to_owned(),
        reason: FrameRefusalReason::Malformed,
        payload: Some(json!("job-8")),
        scope: None,
        correlation_id: None,
    }
}

#[tokio::test(start_paused = true)]
async fn a_refused_announcement_is_stamped_as_heard_and_wakes_an_idle_worker() {
    let w = world();
    let claims = Arc::new(w.claims(vec![mark("tagging")]));
    let reading = tokio::spawn({
        let claims = claims.clone();
        async move { held(&claims).await }
    });
    turn().await;
    assert_eq!(
        w.claimed().len(),
        1,
        "the first claim, answered with nothing pending"
    );
    assert_eq!(claims.vitals().last_queued_event_at, None);

    // No filter can be compared with what cannot be read.
    w.offer(running("job-1", "mark", json!({}), tagging()));
    w.transport.deliver_refusal(refused_announcement());
    let job = reading.await.expect("read");
    assert_eq!(w.claimed().len(), 2, "it claims");
    assert!(
        claims.vitals().last_queued_event_at.is_some(),
        "it was received, and is stamped as heard"
    );

    // It may have been of the job held, which is asked for.
    w.transport.deliver_refusal(refused_announcement());
    turn().await;
    assert_eq!(w.claimed().len(), 2, "no claim while holding a job");
    assert_eq!(
        w.sent("job:status-requested"),
        [json!({ "jobId": "job-1" })]
    );
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn a_refused_announcement_during_a_claim_in_flight_earns_exactly_one_more() {
    let w = world_meeting(vec![FaultAction::Delay(Duration::from_millis(50))]);
    let claims = w.claims(everything());
    tokio::spawn(async move { claims.next().await });
    turn().await;
    assert_eq!(w.claimed().len(), 1);

    w.transport.deliver_refusal(refused_announcement());
    w.transport.deliver_refusal(refused_announcement());
    turn().await;
    assert_eq!(w.claimed().len(), 1);

    tokio::time::sleep(Duration::from_millis(60)).await;
    assert_eq!(w.claimed().len(), 2, "exactly one more");
    tokio::time::sleep(Duration::from_millis(200)).await;
    assert_eq!(
        w.claimed().len(),
        2,
        "then nothing until the next idle moment"
    );
}

#[tokio::test(start_paused = true)]
async fn the_list_is_said_again_when_the_stream_opens_again() {
    let w = world();
    let claims = w.claims(everything());
    tokio::spawn(async move { claims.next().await });
    turn().await;
    assert_eq!((w.listed().len(), w.claimed().len()), (1, 1));

    w.transport.set_state(ConnectionState::Reconnecting);
    turn().await;
    assert_eq!((w.listed().len(), w.claimed().len()), (1, 1));
    w.transport.set_state(ConnectionState::Open);
    turn().await;
    assert_eq!(
        (w.listed().len(), w.claimed().len()),
        (2, 2),
        "regaining it asks, once the list is answered"
    );
}

#[tokio::test(start_paused = true)]
async fn a_refusal_is_handed_out_with_its_code_and_nothing_pending_is_not_one() {
    let w = world();
    let claims = w.claims(everything());
    w.refuse(
        "job:claim",
        [json!({ "message": "the queue could not be read" })],
    );

    assert_eq!(
        refused(&claims).await,
        ClaimRefusal {
            code: Some(BusRequestErrorCode::Rejected),
            message: "the queue could not be read".to_owned(),
        },
        "one that states no code is a rejection"
    );
    assert_eq!(w.claimed().len(), 1, "it does not ask again by itself");

    // An empty queue is told to nobody.
    w.announce(&waiting("highlighting"));
    turn().await;
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.announce(&waiting("highlighting"));
    let job = held(&claims).await;
    assert_eq!(w.claimed().len(), 3, "the second said nothing");
    finish(job).await;
}

/// WORKER-CONTRACT C7: a queue that does not know the worker is told of it
/// again. One that does not know it straight after that says why.
#[tokio::test(start_paused = true)]
async fn a_queue_that_does_not_know_the_worker_is_told_again_and_a_second_time_is_a_refusal() {
    let w = world();
    let unknown = json!({ "message": "no such worker", "code": "not-registered" });
    w.refuse("job:claim", [unknown.clone()]);
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());

    let job = held(&claims).await;
    assert_eq!((w.listed().len(), w.claimed().len()), (2, 2));

    w.refuse("job:claim", [unknown.clone(), unknown]);
    finish(job).await;
    assert_eq!(
        refused(&claims).await.code,
        Some(BusRequestErrorCode::NotRegistered)
    );
    assert_eq!((w.listed().len(), w.claimed().len()), (3, 4));
}

// WORKER-CONTRACT C9. A worker must not run what it cannot read, and must
// not stop claiming because of it.
#[tokio::test(start_paused = true)]
async fn a_reply_that_names_no_job_is_refused_here_never_held_and_the_next_announcement_claims() {
    let whole = running("job-1", "mark", json!({}), highlighting());
    let mut no_id = whole.clone();
    no_id["metadata"]
        .as_object_mut()
        .expect("metadata")
        .remove("id");
    let mut no_verb = whole.clone();
    no_verb["metadata"]["type"] = json!("weave");
    let mut no_params = whole.clone();
    no_params.as_object_mut().expect("a job").remove("params");
    let mut no_attempt = whole.clone();
    no_attempt.as_object_mut().expect("a job").remove("attempt");
    for job in [
        json!({ "status": "running" }),
        no_id,
        no_verb,
        no_params,
        no_attempt,
    ] {
        let w = world();
        w.offer(job.clone());
        let claims = w.claims(everything());

        assert_eq!(
            refused(&claims).await.code,
            None,
            "a failure of this worker's own, under no bus code: {job}"
        );

        w.offer(whole.clone());
        w.announce(&waiting("highlighting"));
        let job = held(&claims).await;
        assert_eq!(
            w.claimed().len(),
            2,
            "the worker is not left with a claim in flight"
        );
        finish(job).await;
    }
}

// WORKER-CONTRACT C10. The table's wait is ten seconds; a caller that must
// not wait it out states its own.
#[tokio::test(start_paused = true)]
async fn a_claim_nobody_answers_is_given_up_after_its_timeout_reported_and_made_again() {
    let w = world_meeting(vec![FaultAction::DropReply]);
    let claims = w.client.job.claim(
        &worker(everything()),
        Some(ClaimOptions {
            job_claim_timeout_ms: Some(20),
            ..ClaimOptions::default()
        }),
    );
    let began = Instant::now();
    assert_eq!(
        refused(&claims).await.code,
        Some(BusRequestErrorCode::Timeout)
    );
    assert!(began.elapsed() < Duration::from_millis(30));

    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let job = held(&claims).await;
    let again = ClientTiming::default().job_ask_again;
    let waited = began.elapsed();
    assert!(
        waited >= again && waited < again + Duration::from_secs(1),
        "after the wait before a client asks again: {waited:?}"
    );
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn a_stream_that_does_not_name_what_claiming_reads_cannot_carry_a_workers_claims() {
    let mut read = reply_channels_for(&[
        "job:register-workers",
        "job:claim",
        "job:settle",
        "job:status-requested",
    ]);
    read.push("job:announce");
    let sorted = |mut channels: Vec<&'static str>| {
        channels.sort_unstable();
        channels
    };
    assert_eq!(sorted(JOB_CLAIM_CHANNELS.to_vec()), sorted(read));
    // A worker on such a stream would never be answered, woken or told of a
    // stop, with nothing to show for it.
    for channel in JOB_CLAIM_CHANNELS {
        let named: Vec<&str> = a_workers_channels()
            .into_iter()
            .filter(|named| *named != channel)
            .collect();
        let w = world_scheduling(&named, vec![]);
        let claims = w.claims(everything());

        let refusal = refused(&claims).await;
        assert_eq!(refusal.code, Some(BusRequestErrorCode::Unsubscribed));
        assert!(refusal.message.contains(channel), "{}", refusal.message);
        assert!(claims.next().await.is_none(), "and the claiming has ended");
        assert!(w.transport.emitted().is_empty());
    }
}

// ── The held job ────────────────────────────────────────────────────────

#[tokio::test(start_paused = true)]
async fn a_held_job_says_what_it_reached_and_its_end_by_its_job_and_its_attempt() {
    let w = world();
    let mut job = running("job-1", "mark", json!({ "retryCount": 1 }), highlighting());
    job["attempt"] = json!(2);
    w.offer(job);
    let claims = w.claims(everything());
    let job = held(&claims).await;
    let cursor = json!({ "next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0 });

    job.progress(JobProgress::new(40.0)).await.expect("sent");
    job.checkpoint(JobCheckpoint {
        unit_cursors: Some(serde_json::from_value(json!({ "Place": cursor })).expect("cursors")),
        ..JobCheckpoint::new(vec!["Person".to_owned()])
    })
    .await
    .expect("sent");
    job.commit(&resource("res-1"), vec![annotation("ann-1")], None)
        .await
        .expect("established");
    let HeldJob::Mark(job) = job else {
        panic!("the record says mark")
    };
    job.complete(found(9), None).await.expect("answered");

    assert_eq!(
        w.said(),
        [
            (
                "job:report-progress".to_owned(),
                json!({ "jobId": "job-1", "attempt": 2, "progress": { "percentage": 40 } })
            ),
            (
                "job:checkpoint".to_owned(),
                json!({ "jobId": "job-1", "attempt": 2, "completedUnits": ["Person"], "unitCursors": { "Place": cursor } })
            ),
            (
                "job:settle".to_owned(),
                json!({ "jobId": "job-1", "attempt": 2, "outcome": "completed", "result": { "found": 9 } })
            ),
        ]
    );
}

/// WORKER-CONTRACT R1: what a `yield` job makes its resource from stands
/// beside the job in the claim's answer, and is held with its params.
#[tokio::test(start_paused = true)]
async fn a_yield_job_is_held_with_the_context_that_came_beside_it() {
    let w = world();
    let context = gathered(json!({
        "kind": "annotation", "annotation": annotated("ann-7"), "sourceResource": described("res-1")
    }));
    w.offer_reply(json!({
        "job": running("job-1", "yield", json!({}), generation()), "context": context,
    }));
    let claims = w.claims(everything());
    let HeldJob::Yield(job) = held(&claims).await else {
        panic!("the record says yield")
    };

    assert_eq!(job.params().rest["context"], context);
    let YieldJobParams::GenerationJobParams(makes) = job.description() else {
        panic!("it makes a resource")
    };
    assert_eq!(
        serde_json::to_value(&makes.context).expect("a context"),
        context
    );
    job.complete(made(), None).await.expect("answered");
    assert_eq!(
        w.sent("job:settle")[0]["result"],
        json!({ "truncated": false, "citations": 2, "citationsDropped": 1 })
    );
}

// WORKER-CONTRACT R3.
#[tokio::test(start_paused = true)]
async fn a_job_whose_params_are_not_its_job_types_is_failed_at_once_and_never_handed_out() {
    let w = world();
    let context = gathered(json!({ "kind": "resource", "resource": described("res-1") }));
    let mut untitled = generation();
    untitled.as_object_mut().expect("an object").remove("title");
    w.offer_reply(
        json!({ "job": running("job-1", "yield", json!({}), untitled), "context": context }),
    );
    w.offer(running(
        "job-2",
        "mark",
        json!({}),
        json!({ "motivation": "highlighting", "density": "many" }),
    ));
    // The queue gives what it is made from, or it cannot be made.
    w.offer(running("job-3", "yield", json!({}), generation()));
    w.offer(running("job-4", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());

    let job = held(&claims).await;
    assert_eq!(job.job_id().as_str(), "job-4");
    assert_eq!(w.claimed().len(), 4, "it goes on claiming after each");
    let failed = |id: &str, error: &str| {
        json!({
            "jobId": id, "attempt": 1, "outcome": "failed", "error": error,
            "failureClass": "deterministic",
        })
    };
    assert_eq!(
        w.sent("job:settle"),
        [
            failed(
                "job-1",
                "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`"
            ),
            failed(
                "job-2",
                "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"
            ),
            failed(
                "job-3",
                "the params of a `yield` job are not `YieldJobParams`'s: it has no `context`"
            ),
        ]
    );
    finish(job).await;
}

// WORKER-CONTRACT L8.
#[tokio::test(start_paused = true)]
async fn each_call_of_a_held_job_says_the_instrument_it_was_given_and_the_job_keeps_none() {
    let w = world();
    for id in ["job-1", "job-2", "job-3", "job-4"] {
        w.offer(running(id, "mark", json!({}), highlighting()));
    }
    let claims = w.claims(everything());
    let on = resource("res-1");

    let job = held(&claims).await;
    job.progress(JobProgress::new(40.0)).await.expect("sent");
    job.checkpoint(JobCheckpoint::new(vec!["Person".to_owned()]))
        .await
        .expect("sent");
    for (id, instrument) in [
        ("ann-1", used("a")),
        ("ann-2", None),
        ("ann-3", Some(Vec::new())),
    ] {
        job.commit(&on, vec![annotation(id)], instrument)
            .await
            .expect("established");
    }
    finish(job).await;

    let HeldJob::Mark(job) = held(&claims).await else {
        panic!("the record says mark")
    };
    job.complete(found(0), used("b")).await.expect("answered");
    let job = held(&claims).await;
    job.fail("the model timed out", JobFailure::default(), used("c"))
        .await
        .expect("answered");
    let job = held(&claims).await;
    job.release(None, used("d")).await.expect("answered");

    let of_the_job = [
        "job:report-progress",
        "job:checkpoint",
        "mark:commit",
        "job:settle",
    ];
    let said: Vec<(String, Option<Value>)> = w
        .transport
        .emitted()
        .into_iter()
        .map(|frame| frame.bus_frame)
        .filter(|sent| of_the_job.contains(&sent.channel.as_str()))
        .map(|sent| (sent.channel, sent.payload.get("instrument").cloned()))
        .collect();
    let model = |name: &str| Some(json!([{ "name": name }]));
    assert_eq!(
        said,
        [
            ("job:report-progress", None),
            ("job:checkpoint", None),
            ("mark:commit", model("a")),
            ("mark:commit", None),
            ("mark:commit", Some(json!([]))),
            ("job:settle", None),
            ("job:settle", model("b")),
            ("job:settle", model("c")),
            ("job:settle", model("d")),
        ]
        .map(|(channel, instrument)| (channel.to_owned(), instrument))
    );
}

#[tokio::test(start_paused = true)]
async fn a_failure_and_a_release_say_what_was_reached() {
    let w = world();
    for id in ["job-1", "job-2"] {
        w.offer(running(id, "mark", json!({}), highlighting()));
    }
    let claims = w.claims(everything());
    let units = Some(vec!["Person".to_owned()]);

    let withheld = JobFailure {
        completed_units: units.clone(),
        failure_class: Some(FailureClass::Withheld),
        ..JobFailure::default()
    };
    held(&claims)
        .await
        .fail("the answer was withheld", withheld, None)
        .await
        .expect("answered");
    let reached = JobReached {
        completed_units: units,
        ..JobReached::default()
    };
    held(&claims)
        .await
        .release(Some(reached), None)
        .await
        .expect("answered");

    assert_eq!(
        w.sent("job:settle"),
        [
            json!({ "jobId": "job-1", "attempt": 1, "outcome": "failed", "error": "the answer was withheld", "completedUnits": ["Person"], "failureClass": "withheld" }),
            json!({ "jobId": "job-2", "attempt": 1, "outcome": "released", "completedUnits": ["Person"] }),
        ]
    );
}

/// WORKER-CONTRACT L4: an error is cut to the longest its schema allows, by
/// whole characters.
#[tokio::test(start_paused = true)]
async fn an_error_longer_than_its_schema_allows_is_cut_to_its_longest() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let longest = 2000;

    held(&claims)
        .await
        .fail("é".repeat(longest + 1), JobFailure::default(), None)
        .await
        .expect("answered");

    assert_eq!(w.sent("job:settle")[0]["error"], json!("é".repeat(longest)));
}

/// WORKER-CONTRACT L5: work that is done is not lost because nobody could
/// write that it is.
#[tokio::test(start_paused = true)]
async fn an_end_is_said_until_it_is_answered_and_the_job_is_held_until_then() {
    let w = world_replying(&[FaultAction::DropReply]);
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.refuse("job:settle", [nobody_connected("job:settle")]);
    let claims = Arc::new(w.claims(everything()));
    let job = held(&claims).await;
    w.refuse("job:settle", [nobody_connected("job:settle")]);

    let began = Instant::now();
    let ending = tokio::spawn(finish(job));
    turn().await;
    w.announce(&waiting("highlighting"));
    tokio::time::sleep(JOB_CLAIM_TIMEOUT).await;
    assert_eq!(w.claimed().len(), 1, "it holds the job still");
    assert!(claims.vitals().active_job.is_some());

    let reply = ending.await.expect("the end");
    assert!(reply.accepted);
    let again = ClientTiming::default().job_ask_again;
    let waited = began.elapsed();
    assert!(waited >= JOB_CLAIM_TIMEOUT + 2 * again, "{waited:?}");
    let ends = w.requested("job:settle");
    assert_eq!(ends.len(), 3);
    assert!(
        ends.iter()
            .all(|end| end.bus_frame.payload == ends[0].bus_frame.payload)
    );
    turn().await;
    assert_eq!(w.claimed().len(), 2);
}

/// WORKER-CONTRACT L6: an end the queue refuses as it was said is said once
/// more as a failure with an error alone, and its call is told of the refusal.
#[tokio::test(start_paused = true)]
async fn an_end_the_queue_refuses_is_said_once_more_as_a_failure() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.refuse("job:settle", [json!({ "message": "no such category" })]);
    let claims = w.claims(everything());
    let HeldJob::Mark(job) = held(&claims).await else {
        panic!("the record says mark")
    };

    let refused = job.complete(found(9), used("a")).await;

    assert_eq!(code(&refused), Some("bus.rejected"));
    assert_eq!(
        w.sent("job:settle")[1],
        json!({ "jobId": "job-1", "attempt": 1, "outcome": "failed", "error": "no such category" })
    );
    turn().await;
    assert_eq!(w.claimed().len(), 2, "the attempt is over");
}

/// How the queue says a job the worker holds stands now.
fn now(revision: u64, more: Value) -> Value {
    let mut job = running(
        "job-1",
        "mark",
        json!({ "revision": revision }),
        highlighting(),
    );
    job.as_object_mut().expect("a job").extend(object(more));
    job
}

/// That somebody asked for a stop.
fn stop_asked() -> Value {
    json!({ "cancelRequested": { "by": "did:web:kb.example:users:u", "at": "2026-01-01T00:00:05.000Z" } })
}

/// WORKER-CONTRACT X2, X3, X4.
#[tokio::test(start_paused = true)]
async fn the_work_is_signalled_when_a_stop_is_asked_for_or_its_attempt_is_over() {
    let over = ended(
        now(4, json!({})),
        &object(json!({ "outcome": "failed", "error": "it took too long" })),
    );
    let gone = json!({ "jobId": "job-1" });
    for said in [
        json!({ "jobId": "job-1", "job": now(4, stop_asked()) }),
        json!({ "jobId": "job-1", "job": now(4, json!({ "attempt": 2 })) }),
        json!({ "jobId": "job-1", "job": over }),
        gone,
    ] {
        let w = world();
        w.offer(running("job-1", "mark", json!({}), highlighting()));
        let claims = w.claims(everything());
        let job = held(&claims).await;
        let cancelled = job.cancelled();

        // Another job's stop, a report of its own, and a copy older than one
        // that was heard already.
        let mut anothers = now(4, stop_asked());
        anothers["metadata"]["id"] = json!("job-7");
        w.announce(&anothers);
        w.announce(&now(3, json!({ "progress": { "percentage": 5 } })));
        w.announce(&now(3, stop_asked()));
        turn().await;
        assert!(!*cancelled.borrow());

        w.relay(said.clone());
        turn().await;
        assert!(*cancelled.borrow(), "{said}");
        job.release(None, None).await.expect("answered");
    }
}

/// WORKER-CONTRACT X1: a worker that may have missed an announcement asks how
/// its job stands.
#[tokio::test(start_paused = true)]
async fn a_worker_whose_stream_opens_again_asks_how_the_job_it_holds_stands() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    let cancelled = job.cancelled();

    w.transport.set_state(ConnectionState::Reconnecting);
    turn().await;
    let mut asked_to_stop = now(4, stop_asked());
    asked_to_stop["worker"] = w.claimed()[0]["worker"].clone();
    *w.peers.held.lock().expect("the jobs that run") = vec![asked_to_stop];
    w.transport.set_state(ConnectionState::Open);
    turn().await;

    assert_eq!(
        w.sent("job:status-requested"),
        [json!({ "jobId": "job-1" })]
    );
    assert!(*cancelled.borrow());
    job.release(None, None).await.expect("answered");
}

// A handle let go of is a job nobody will end. It is failed, of no class, and
// the job's budget says whether it is tried again.
#[tokio::test(start_paused = true)]
async fn a_held_job_dropped_without_an_end_is_failed_and_the_worker_claims_again() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    tokio::spawn(async move { claims.next().await });

    drop(job);
    turn().await;

    assert_eq!(
        w.sent("job:settle"),
        [
            json!({ "jobId": "job-1", "attempt": 1, "outcome": "failed", "error": "The worker let go of the job without settling it" })
        ]
    );
    assert_eq!(w.claimed().len(), 2);
}

#[tokio::test(start_paused = true)]
async fn a_job_that_was_ended_says_nothing_more_when_its_handle_goes() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());

    finish(held(&claims).await).await;
    turn().await;

    let said: Vec<String> = w.said().into_iter().map(|(channel, _)| channel).collect();
    assert_eq!(said, ["job:settle"], "one end, and none after it");
}

/// A caller that no longer waits for the answer has ended its job all the
/// same: the worker says it.
#[tokio::test(start_paused = true)]
async fn an_end_whose_caller_waits_no_longer_is_said_all_the_same() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.refuse("job:settle", [nobody_connected("job:settle")]);
    let claims = w.claims(everything());
    let job = held(&claims).await;

    tokio::time::timeout(Duration::from_millis(5), finish(job))
        .await
        .expect_err("nobody has answered");
    tokio::time::sleep(2 * ClientTiming::default().job_ask_again).await;

    let ends = w.sent("job:settle");
    assert_eq!(ends.len(), 2);
    assert_eq!(
        (&ends[1]["outcome"], w.claimed().len()),
        (&json!("completed"), 2)
    );
}

// ── A worker that stops ─────────────────────────────────────────────────

/// The end of a job that was given back.
fn given_back(id: &str) -> Value {
    json!({ "jobId": id, "attempt": 1, "outcome": "released" })
}

/// WORKER-CONTRACT Q1.
#[tokio::test(start_paused = true)]
async fn a_worker_that_stops_is_listed_as_taking_none_and_gives_back_the_job_it_holds() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.offer(running("job-2", "mark", json!({}), highlighting()));
    let claims = w.claims(vec![mark("highlighting")]);
    let job = held(&claims).await;

    claims.stop().await;

    let listed = &w.listed()[1];
    assert_eq!(
        (&listed["number"], &listed["workers"]),
        (
            &json!(2),
            &json!([{ "accepts": [{ "jobType": "mark", "params": { "motivation": "highlighting" } }] }])
        ),
        "it is listed without the id it claims by"
    );
    assert_eq!(w.sent("job:settle"), [given_back("job-1")]);
    assert!(claims.next().await.is_none(), "the claiming has ended");
    // The work went on, and learns the job is no longer its to end.
    let too_late = job.fail("too late", JobFailure::default(), None).await;
    assert!(
        too_late
            .expect_err("it was given back")
            .to_string()
            .contains("already settled")
    );
    turn().await;
    assert_eq!((w.sent("job:settle").len(), w.claimed().len()), (1, 1));
}

#[tokio::test(start_paused = true)]
async fn a_worker_that_stops_while_it_claims_gives_back_what_it_was_given() {
    let w = world_meeting(vec![FaultAction::Delay(Duration::from_millis(50))]);
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    tokio::select! {
        handed = claims.next() => panic!("handed out before the answer: {}", handed.is_some()),
        _ = tokio::time::sleep(Duration::from_millis(10)) => {}
    }

    claims.stop().await;

    tokio::time::sleep(Duration::from_millis(100)).await;
    assert_eq!(w.sent("job:settle"), [given_back("job-1")]);
}

#[tokio::test(start_paused = true)]
async fn a_job_that_ends_as_its_worker_stops_is_not_given_back_after_it() {
    let list_late = FaultAction::Delay(Duration::from_millis(50));
    let w = world_replying(&[list_late]);
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;

    // The list shows the job as held, and is answered once it is over.
    let ending = async {
        tokio::time::sleep(Duration::from_millis(10)).await;
        job.release(None, None).await
    };
    let ((), ended) = tokio::join!(claims.stop(), ending);

    assert!(ended.expect("answered").accepted);
    tokio::time::sleep(Duration::from_millis(100)).await;
    assert_eq!(w.sent("job:settle"), [given_back("job-1")]);
}

#[tokio::test(start_paused = true)]
async fn a_worker_whose_claims_are_let_go_of_leaves_the_job_in_hand_to_its_code() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.offer(running("job-2", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;

    drop(claims);
    turn().await;
    assert!(w.said().is_empty());

    assert!(finish(job).await.accepted);
    turn().await;
    assert_eq!(w.claimed().len(), 1, "and no other is claimed");
}

#[tokio::test(start_paused = true)]
async fn a_worker_that_takes_no_more_says_so_at_once_and_its_code_ends_the_job_in_hand() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.offer(running("job-2", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;

    claims.take_no_more();
    turn().await;
    let listed = &w.listed()[1];
    assert_eq!(listed["workers"][0]["id"], Value::Null, "it takes none");
    assert!(w.said().is_empty());

    assert!(finish(job).await.accepted);
    assert!(claims.next().await.is_none(), "the claiming is over");
    claims.stop().await;
    assert_eq!(w.said().len(), 1, "nothing is given back after it");
    assert_eq!(w.claimed().len(), 1, "and no other is claimed");
}

#[tokio::test(start_paused = true)]
async fn a_worker_that_took_no_more_and_then_stops_gives_back_the_job_in_hand() {
    let list_late = FaultAction::Delay(Duration::from_millis(50));
    for replies in [&[][..], &[list_late]] {
        let w = world_replying(replies);
        w.offer(running("job-1", "mark", json!({}), highlighting()));
        let claims = w.claims(everything());
        let job = held(&claims).await;

        claims.take_no_more();
        turn().await;
        claims.stop().await;

        assert_eq!(w.sent("job:settle"), [given_back("job-1")]);
        assert!(job.release(None, None).await.is_err(), "it was given back");
    }
}

/// WORKER-CONTRACT L7: the job in hand is its worker's, and not its client's.
#[tokio::test(start_paused = true)]
async fn an_end_a_closed_client_could_not_say_is_said_by_the_next_the_worker_is_given_to() {
    let first = world();
    first.offer(running("job-1", "mark", json!({}), highlighting()));
    first.refuse("job:settle", [nobody_connected("job:settle")]);
    let worker = worker(everything());
    let claims = first.client.job.claim(&worker, None);
    let job = held(&claims).await;
    let HeldJob::Mark(job) = job else {
        panic!("the record says mark")
    };
    let ending = tokio::spawn(async move { job.complete(found(9), None).await });
    turn().await;

    first.client.close().await;

    let unanswered = ending.await.expect("the end");
    assert_eq!(code(&unanswered), Some("bus.closed"));
    assert!(claims.next().await.is_none());

    let second = world();
    let mut still_running = running("job-1", "mark", json!({}), highlighting());
    still_running["worker"] = json!(worker.id().0);
    second.peers.hold(still_running);
    second.offer(running("job-2", "mark", json!({}), highlighting()));
    let claims = second.client.job.claim(&worker, None);
    let job = held(&claims).await;
    assert_eq!(job.job_id().as_str(), "job-2");
    let order: Vec<String> = second
        .transport
        .emitted()
        .into_iter()
        .map(|frame| frame.bus_frame.channel)
        .collect();
    assert_eq!(order, ["job:register-workers", "job:settle", "job:claim"]);
    assert_eq!(
        second.sent("job:settle")[0]["result"],
        json!({ "found": 9 })
    );
    finish(job).await;
}

// ── A held job commits for itself ───────────────────────────────────────
//
// WORKER-CONTRACT § Committing annotations (A1, A4, A5), and L9.

/// Hold the one job a world offers, its commits quick (`quick_commits`).
async fn holding(w: &World) -> (Claims, HeldJob) {
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.quick_commits();
    let job = held(&claims).await;
    (claims, job)
}

#[test]
fn job_commit_channels_are_what_a_workers_stream_names_for_its_commits() {
    assert_eq!(
        JOB_COMMIT_CHANNELS,
        ["mark:commit-ok", "mark:commit-failed"]
    );
    // The replies of a commit, as the registry has them.
    assert_eq!(
        JOB_COMMIT_CHANNELS.to_vec(),
        reply_channels_for(&["mark:commit"])
    );
}

#[tokio::test(start_paused = true)]
async fn a_commit_is_a_request_that_cites_the_job_and_is_established_when_the_record_acknowledges_it_and_not_before()
 {
    // The claim is answered at once, and the commit after a while.
    let w = world_meeting(vec![
        FaultAction::Deliver,
        FaultAction::Delay(Duration::from_millis(50)),
    ]);
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;

    {
        // A job commits on more than one resource: here, on one that is not
        // its own.
        let elsewhere = resource("res-new");
        let committing = job.commit(
            &elsewhere,
            vec![annotation("ann-1"), annotation("ann-2")],
            None,
        );
        tokio::pin!(committing);
        tokio::select! {
            established = &mut committing => panic!("established before the record acknowledged it: {established:?}"),
            _ = tokio::time::sleep(Duration::from_millis(30)) => {}
        }
        let commits = w.requested("mark:commit");
        assert_eq!(
            commits
                .iter()
                .map(|commit| Value::Object(commit.bus_frame.payload.clone()))
                .collect::<Vec<_>>(),
            [
                json!({ "resourceId": "res-new", "annotations": [annotated("ann-1"), annotated("ann-2")], "jobId": "job-1", "attempt": 1 })
            ]
        );
        assert!(
            commits[0].bus_frame.correlation_id.is_some(),
            "a request, answered at its correlation id"
        );

        committing.await.expect("established");
    }

    finish(job).await;
    assert_eq!(w.requested("mark:commit").len(), 1);
}

#[tokio::test(start_paused = true)]
async fn a_batch_of_no_annotations_is_no_commit() {
    let w = world();
    let (_claims, job) = holding(&w).await;

    job.commit(&resource("res-1"), vec![], None)
        .await
        .expect("nothing to establish");
    assert!(w.requested("mark:commit").is_empty());
}

#[tokio::test(start_paused = true)]
async fn a_commit_the_record_refuses_fails_with_the_records_reason_and_is_not_sent_again() {
    let w = world();
    let refusal = json!({ "message": "the record could not append" });
    w.refuse("mark:commit", [refusal.clone()]);
    let (_claims, job) = holding(&w).await;

    let refused = job
        .commit(&resource("res-1"), vec![annotation("ann-1")], None)
        .await;

    assert_eq!(
        refused,
        Err(XynologError::Bus(BusRequestError {
            code: BusRequestErrorCode::Rejected,
            message: "the record could not append".to_owned(),
            failure: Some(object(refusal)),
        }))
    );
    tokio::time::sleep(3 * QUICK_COMMIT).await;
    assert_eq!(w.requested("mark:commit").len(), 1);
}

#[tokio::test(start_paused = true)]
async fn a_commit_nobody_answers_is_sent_again_at_once_as_a_request_of_its_own() {
    let w = world_replying(&[FaultAction::DropReply, FaultAction::Deliver]);
    let (_claims, job) = holding(&w).await;

    let began = Instant::now();
    job.commit(
        &resource("res-new"),
        vec![annotation("ann-1"), annotation("ann-2")],
        used("a"),
    )
    .await
    .expect("established by the second");

    let waited = began.elapsed();
    assert!(
        waited >= QUICK_COMMIT && waited < QUICK_COMMIT + AGAIN,
        "{waited:?}"
    );
    let [first, second] = &w.requested("mark:commit")[..] else {
        panic!("sent twice")
    };
    assert_eq!(first.bus_frame.payload, second.bus_frame.payload);
    assert!(first.bus_frame.correlation_id.is_some());
    assert_ne!(
        first.bus_frame.correlation_id,
        second.bus_frame.correlation_id
    );
}

#[tokio::test(start_paused = true)]
async fn a_commit_nobody_ever_answers_fails_as_its_second_sending_did() {
    let w = world_replying(&[FaultAction::DropReply, FaultAction::DropReply]);
    let (_claims, job) = holding(&w).await;

    let began = Instant::now();
    let failed = job
        .commit(&resource("res-1"), vec![annotation("ann-1")], None)
        .await;

    assert_eq!(code(&failed), Some("bus.timeout"));
    assert!(began.elapsed() >= 2 * QUICK_COMMIT - Duration::from_millis(2));
    assert_eq!(w.requested("mark:commit").len(), 2);
}

/// An answer that cannot be read is no yes, and no refusal either.
#[tokio::test(start_paused = true)]
async fn a_commit_answered_with_what_cannot_be_read_is_sent_again_once() {
    for (unread, sent, outcome) in [(1, 2, Ok(())), (2, 2, Err("error"))] {
        let w = world();
        w.transport.queue_reply("mark:commit", vec![None; unread]);
        let (_claims, job) = holding(&w).await;

        let began = Instant::now();
        let committed = job
            .commit(&resource("res-1"), vec![annotation("ann-1")], None)
            .await;

        assert!(began.elapsed() >= AGAIN);
        assert_eq!(w.requested("mark:commit").len(), sent);
        match outcome {
            Ok(()) => assert_eq!(committed, Ok(())),
            Err(expected) => assert_eq!(code(&committed), Some(expected)),
        }
    }
}

#[tokio::test(start_paused = true)]
async fn a_commit_is_sent_again_after_a_failure_the_follow_rule_names_and_after_no_other() {
    for refused in BusRequestErrorCode::ALL {
        let Some(stated) = refused.wire() else {
            continue;
        };
        let w = world();
        w.refuse(
            "mark:commit",
            [json!({ "message": "refused", "code": stated })],
        );
        let (_claims, job) = holding(&w).await;

        let committed = job
            .commit(&resource("res-1"), vec![annotation("ann-1")], None)
            .await;

        let again = FOLLOW.retryable(&RetryFacts {
            code: Some(refused.into()),
            ..RetryFacts::default()
        });
        assert_eq!(committed.is_ok(), again, "{stated:?}");
        assert_eq!(
            w.requested("mark:commit").len(),
            if again { 2 } else { 1 },
            "{stated:?}"
        );
    }
}

#[tokio::test(start_paused = true)]
async fn a_commit_is_over_when_its_next_sending_would_begin_after_its_time() {
    let w = world();
    w.refuse("mark:commit", vec![nobody_connected("mark:commit"); 10]);
    let (_claims, job) = holding(&w).await;

    let began = Instant::now();
    let failed = job
        .commit(&resource("res-1"), vec![annotation("ann-1")], None)
        .await;

    // Sent at 0, 25, 50, 75 and 100 of its 120 ms, and over at once then.
    assert_eq!(code(&failed), Some("bus.peer-unavailable"));
    assert_eq!(w.requested("mark:commit").len(), 5);
    assert!(began.elapsed() < 2 * QUICK_COMMIT);
}

#[tokio::test(start_paused = true)]
async fn a_commit_whose_wait_ends_after_its_time_is_not_sent_again() {
    let w = world();
    w.refuse("mark:commit", vec![nobody_connected("mark:commit"); 2]);
    let (_claims, job) = holding(&w).await;

    let resource = resource("res-1");
    let (failed, ()) = tokio::join!(
        job.commit(&resource, vec![annotation("ann-1")], None),
        async {
            tokio::time::sleep(AGAIN / 2).await;
            assert_eq!(w.requested("mark:commit").len(), 1);
            // In one step, past the next sending and the commit's end.
            tokio::time::advance(3 * QUICK_COMMIT).await;
        }
    );

    assert_eq!(code(&failed), Some("bus.peer-unavailable"));
    assert_eq!(w.requested("mark:commit").len(), 1);
}

#[tokio::test(start_paused = true)]
async fn a_sending_waits_no_longer_than_its_commits_time() {
    let mut replies = vec![FaultAction::Deliver; 3];
    replies.push(FaultAction::DropReply);
    let w = world_replying(&replies);
    w.refuse("mark:commit", vec![nobody_connected("mark:commit"); 3]);
    let (_claims, job) = holding(&w).await;

    let began = Instant::now();
    let failed = job
        .commit(&resource("res-1"), vec![annotation("ann-1")], None)
        .await;

    // The fourth is sent at 75 of its 120 ms, and is given what is left.
    assert_eq!(code(&failed), Some("bus.timeout"));
    assert_eq!(w.requested("mark:commit").len(), 4);
    let waited = began.elapsed();
    assert!(waited < 2 * QUICK_COMMIT + AGAIN, "{waited:?}");
}

/// L9. An end takes the job, which a commit still borrows, so of the two only
/// a stop can come while one waits.
#[tokio::test(start_paused = true)]
async fn a_worker_that_stops_does_not_wait_for_a_commit_which_fails_as_closed() {
    // It waits for an answer, and then between two sendings.
    for (reply, refused) in [
        (FaultAction::DropReply, vec![]),
        (FaultAction::Deliver, vec![nobody_connected("mark:commit")]),
    ] {
        let w = world_replying(&[reply]);
        w.refuse("mark:commit", refused);
        let (claims, job) = holding(&w).await;

        let (on, batch) = (resource("res-1"), vec![annotation("ann-1")]);
        let began = Instant::now();
        let stopping = async {
            tokio::time::sleep(AGAIN / 2).await;
            claims.stop().await;
        };
        let (committed, ()) = tokio::join!(job.commit(&on, batch, None), stopping);

        assert_eq!(code(&committed), Some("bus.closed"));
        assert!(began.elapsed() < AGAIN);
        tokio::time::sleep(3 * QUICK_COMMIT).await;
        assert_eq!(w.requested("mark:commit").len(), 1, "it is not sent again");
        assert_eq!(w.sent("job:settle"), [given_back("job-1")]);
    }
}

#[tokio::test(start_paused = true)]
async fn a_commit_whose_future_is_dropped_between_two_sendings_is_not_sent_again() {
    let w = world();
    w.refuse("mark:commit", [nobody_connected("mark:commit")]);
    let (_claims, job) = holding(&w).await;

    let (on, batch) = (resource("res-1"), vec![annotation("ann-1")]);
    tokio::time::timeout(AGAIN / 2, job.commit(&on, batch, None))
        .await
        .expect_err("it waits to send the batch again");
    tokio::time::sleep(3 * QUICK_COMMIT).await;

    assert_eq!(w.requested("mark:commit").len(), 1);
    assert!(w.said().is_empty(), "the job is still held");
}

#[tokio::test(start_paused = true)]
async fn a_worker_whose_stream_does_not_name_the_commit_channels_claims_as_any_other_and_its_commit_fails_as_a_request_on_an_unnamed_reply_channel_does()
 {
    // A worker that never commits names nothing more.
    let w = world_scheduling(&JOB_CLAIM_CHANNELS, vec![]);
    let (_claims, job) = holding(&w).await;

    let failed = job
        .commit(&resource("res-1"), vec![annotation("ann-1")], None)
        .await
        .expect_err("no reply could arrive");

    assert_eq!(
        failed.request_failure_code().map(|code| code.as_str()),
        Some("bus.unsubscribed")
    );
    assert!(w.requested("mark:commit").is_empty());
}

// An end takes the job, so a job its holder ended cannot be asked to commit.
// One its worker's stop ended can, and commits nothing.
#[tokio::test(start_paused = true)]
async fn a_settled_job_commits_nothing() {
    let w = world();
    let (claims, job) = holding(&w).await;
    claims.stop().await;

    for batch in [vec![annotation("ann-1")], vec![]] {
        let refused = job
            .commit(&resource("res-1"), batch, None)
            .await
            .expect_err("the job is settled");
        assert!(
            refused
                .to_string()
                .contains("already settled: it cannot say mark:commit"),
            "{refused}"
        );
    }
    assert!(w.requested("mark:commit").is_empty());
}

// ── Vitals and the stall rule ───────────────────────────────────────────

#[tokio::test(start_paused = true)]
async fn vitals_say_what_the_worker_heard_holds_and_has_done() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let empty = claims.vitals();
    assert_eq!(
        (
            empty.last_queued_event_at,
            empty.last_claim_at,
            empty.last_finished_at,
            empty.last_activity_at,
            empty.active_job,
            empty.jobs_completed
        ),
        (None, None, None, None, None, 0)
    );

    let job = held(&claims).await;
    let holding = claims.vitals();
    let active = holding.active_job.expect("a job is held");
    assert_eq!(
        (active.job_id.as_str(), active.r#type),
        ("job-1", JobType::Mark)
    );
    assert_eq!(Some(active.since), holding.last_claim_at);
    assert_eq!(holding.last_activity_at, holding.last_claim_at);
    assert_eq!(
        (holding.last_queued_event_at, holding.last_finished_at),
        (None, None)
    );

    // Every announcement of a job that waits is stamped, and no other is.
    w.announce(&now(3, json!({})));
    turn().await;
    assert_eq!(claims.vitals().last_queued_event_at, None);
    w.announce(&waiting("highlighting"));
    turn().await;
    assert!(claims.vitals().last_queued_event_at.is_some());

    finish(job).await;
    let done = claims.vitals();
    assert_eq!((done.active_job, done.jobs_completed), (None, 1));
    assert!(done.last_finished_at.is_some());

    // A failure stamps the finish and counts no completion.
    turn().await;
    w.offer(running("job-2", "mark", json!({}), highlighting()));
    w.announce(&waiting("highlighting"));
    held(&claims)
        .await
        .fail("kaboom", JobFailure::default(), None)
        .await
        .expect("sent");
    assert_eq!(claims.vitals().jobs_completed, 1);
}

#[tokio::test(start_paused = true)]
async fn health_is_the_workers_engine_the_jobs_it_takes_and_its_vitals_as_wire_times() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let engine: Engine =
        serde_json::from_value(json!({ "provider": "anthropic", "model": "a-model" }))
            .expect("an engine");
    let claiming = Worker::new(everything(), Some(engine.clone()), None);
    let claims = w.client.job.claim(&claiming, None);
    let _job = held(&claims).await;
    let vitals = claims.vitals();
    // One that reads files for their text has no model to name.
    assert_eq!(w.claims(everything()).health().engine, None);
    let health = claims.health();
    assert_eq!((health.engine, health.jobs), (Some(engine), everything()));
    let claimed = health.last_claim_at.as_deref().expect("a claim");
    assert!(claimed.ends_with('Z') && claimed.len() == "2026-01-01T00:00:00.000Z".len());
    assert_eq!(health.last_activity_at.as_deref(), Some(claimed));
    assert_eq!(
        (health.last_queued_event_at, health.last_finished_at),
        (None, None)
    );
    let active = health.active_job.expect("a job is held");
    assert_eq!(
        (active.job_id.as_str(), active.r#type, active.since.as_str()),
        ("job-1", JobType::Mark, claimed)
    );
    assert_eq!(health.jobs_completed, vitals.jobs_completed);
}

/// Longer than `quick_claims`'s stall threshold, and its next check after it.
const PAST_THE_STALL: Duration = Duration::from_millis(600);

fn quick_claims(w: &World) -> Claims {
    let options = ClaimOptions {
        held_job_stall_ms: Some(400),
        held_job_stall_check_ms: Some(100),
        ..ClaimOptions::default()
    };
    w.client.job.claim(&worker(everything()), Some(options))
}

/// Each stall `stalled` reports, to its end.
async fn stalls_to_the_end(mut stalled: Events<HeldJobStall>) -> Vec<HeldJobStall> {
    let mut stalls = Vec::new();
    while let Some(stall) = stalled.next().await {
        stalls.push(stall.expect("no stall was missed"));
    }
    stalls
}

fn stalled_jobs(stalls: &[HeldJobStall]) -> Vec<&str> {
    stalls.iter().map(|stall| stall.job_id.as_str()).collect()
}

/// Hold the next job past the stall threshold, then settle it.
async fn hold_silent(claims: &Claims) {
    let job = held(claims).await;
    tokio::time::sleep(PAST_THE_STALL).await;
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn a_held_job_that_shows_no_activity_is_stalled_and_one_that_keeps_reporting_is_not() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.offer(running("job-2", "mark", json!({}), highlighting()));
    let claims = quick_claims(&w);
    let stalled = claims.stalled();

    // It reports for a second, well past the threshold, and is never stalled.
    let job = held(&claims).await;
    for step in 0..10 {
        tokio::time::sleep(Duration::from_millis(100)).await;
        job.progress(JobProgress::new(f64::from(step)))
            .await
            .expect("sent");
    }
    finish(job).await;
    hold_silent(&claims).await;
    claims.stop().await;

    let stalls = stalls_to_the_end(stalled).await;
    assert_eq!(stalled_jobs(&stalls), ["job-2"], "however long job-1 ran");
    let stall = &stalls[0];
    assert_eq!(stall.job_type, JobType::Mark);
    assert!(stall.silent_for_ms > 400);
    assert_eq!(stall.threshold_ms, 400);
}

// WORKER-CONTRACT V2: a job that keeps committing shows that it is worked on.
#[tokio::test(start_paused = true)]
async fn a_held_job_that_only_commits_is_not_stalled() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = quick_claims(&w);
    let stalled = claims.stalled();
    let job = held(&claims).await;

    for step in 0..10 {
        tokio::time::sleep(Duration::from_millis(100)).await;
        job.commit(
            &resource("res-1"),
            vec![annotation(&format!("ann-{step}"))],
            None,
        )
        .await
        .expect("established");
    }
    finish(job).await;
    claims.stop().await;

    assert_eq!(stalls_to_the_end(stalled).await, Vec::<HeldJobStall>::new());
}

#[tokio::test(start_paused = true)]
async fn a_job_whose_end_waits_for_its_answer_is_never_stalled() {
    let w = world_replying(&[FaultAction::DropReply]);
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = quick_claims(&w);
    let stalled = claims.stalled();

    finish(held(&claims).await).await;
    claims.stop().await;

    assert_eq!(stalls_to_the_end(stalled).await, Vec::<HeldJobStall>::new());
}

#[tokio::test(start_paused = true)]
async fn an_idle_worker_is_never_stalled() {
    let w = world();
    let claims = Arc::new(quick_claims(&w));
    let stalled = claims.stalled();
    let reading = claims.clone();
    tokio::spawn(async move { reading.next().await });

    tokio::time::sleep(Duration::from_secs(5)).await;
    claims.stop().await;
    assert_eq!(stalls_to_the_end(stalled).await, Vec::<HeldJobStall>::new());
}

#[tokio::test(start_paused = true)]
async fn a_first_reader_of_stalls_hears_the_latest_before_it_and_a_later_one_only_what_follows() {
    let w = world();
    let beyond = 5;
    let before = ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond;
    let ids: Vec<String> = (0..=before).map(|n| format!("job-{n}")).collect();
    for id in &ids {
        w.offer(running(id, "mark", json!({}), highlighting()));
    }
    let claims = quick_claims(&w);
    // Each is stalled while nobody reads the stalls.
    for _ in 0..before {
        hold_silent(&claims).await;
    }

    let first = claims.stalled();
    let later = claims.stalled();
    hold_silent(&claims).await;
    claims.stop().await;

    assert_eq!(stalled_jobs(&stalls_to_the_end(first).await), ids[beyond..]);
    assert_eq!(
        stalled_jobs(&stalls_to_the_end(later).await),
        [ids[before].as_str()]
    );
}

#[tokio::test(start_paused = true)]
async fn a_first_reader_of_stalls_who_comes_after_the_claiming_has_ended_hears_nothing() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = quick_claims(&w);
    // Kept for a first reader, until the claiming ends.
    hold_silent(&claims).await;
    claims.stop().await;

    assert_eq!(
        stalls_to_the_end(claims.stalled()).await,
        Vec::<HeldJobStall>::new()
    );
}

// ── Each job has a trace of its own (WORKER-CONTRACT T1) ────────────────

#[tokio::test(start_paused = true)]
async fn a_claim_is_made_in_no_trace_whatever_span_the_job_before_it_was_settled_in() {
    let w = world();
    for id in ["job-1", "job-2", "job-3"] {
        w.offer(running(id, "mark", json!({}), highlighting()));
    }
    let claims = w.claims(everything());

    // A worker's code does what it does for a job inside the span it opened
    // for it: a commit, which is the job's own request, and the settle.
    let first = held(&claims).await;
    let (span, own) = (in_the_jobs_span(&first), trace_id(first.trace()));
    first
        .commit(&resource("res-1"), vec![annotation("ann-1")], None)
        .with_context(span.clone())
        .await
        .expect("established");
    finish(first).with_context(span).await;
    let second = held(&claims).await;
    second
        .fail("kaboom", JobFailure::default(), None)
        .with_context(in_span('8'))
        .await
        .expect("answered");
    let third = held(&claims).await;
    third
        .release(None, None)
        .with_context(in_span('9'))
        .await
        .expect("answered");
    turn().await;

    assert_eq!(
        w.made_in("mark:commit"),
        [Some(own)],
        "a request made inside the job's span is seen in the job's trace"
    );
    assert_eq!(w.made_in("job:claim"), [None, None, None, None]);
}

#[tokio::test(start_paused = true)]
async fn the_first_claim_and_one_an_announcement_wakes_are_made_in_no_trace() {
    let w = world();
    let claims = Arc::new(w.claims(vec![mark("tagging")]));

    // The claims are first read inside a span.
    let reading = tokio::spawn({
        let claims = claims.clone();
        async move { held(&claims).await }.with_context(in_span('9'))
    });
    turn().await;
    assert_eq!(
        w.made_in("job:claim"),
        [None],
        "the first claim, answered with nothing pending"
    );
    assert_eq!(w.made_in("job:register-workers"), [None]);

    w.offer(running("job-1", "mark", json!({}), tagging()));
    w.announce(&waiting("tagging"));
    finish(reading.await.expect("the reader"))
        .with_context(in_span('7'))
        .await;
    turn().await;
    assert_eq!(
        w.made_in("job:claim"),
        [None, None, None],
        "the claim the announcement woke, and the one the settle made"
    );
}

/// The id of the trace `carrier` states.
fn trace_id(carrier: &TraceCarrier) -> String {
    let id = carrier.traceparent.split('-').nth(1);
    id.expect("a traceparent states a trace id").to_owned()
}

#[tokio::test(start_paused = true)]
async fn a_held_job_states_the_trace_its_reply_arrived_in_and_one_of_its_own_when_it_arrived_in_none()
 {
    // The first claim's own answer is lost on the wire, and the test answers
    // it by hand.
    let w = world_meeting(vec![
        FaultAction::DropReply,
        FaultAction::Deliver,
        FaultAction::Deliver,
    ]);
    let claims = Arc::new(w.claims(everything()));
    let reading = tokio::spawn({
        let claims = claims.clone();
        async move { held(&claims).await }
    });
    turn().await;
    let arrived_in = TraceCarrier {
        tracestate: Some("vendor=value".to_owned()),
        ..reply_trace()
    };
    w.answer_first_claim(
        running("job-1", "mark", json!({}), highlighting()),
        arrived_in.clone(),
    );
    let first = reading.await.expect("the reader");
    assert_eq!(first.trace(), &arrived_in);

    w.offer(running("job-2", "mark", json!({}), highlighting()));
    w.offer(running("job-3", "mark", json!({}), highlighting()));
    finish(first).with_context(in_span('7')).await;
    let second = held(&claims).await;
    let begun = second.trace().clone();
    let (version, rest) = begun.traceparent.split_at(3);
    assert_eq!(version, "00-", "a W3C traceparent: {}", begun.traceparent);
    assert!(
        rest.len() == 32 + 1 + 16 + 3 && rest.ends_with("-00"),
        "a trace and a span of it, unsampled where no tracer is installed: {}",
        begun.traceparent
    );
    assert!(
        ![REPLY_TRACE.to_owned(), "7".repeat(32)].contains(&trace_id(&begun)),
        "its reply arrived in no trace: it has one of its own, not that of a reply or of \
         the job settled before it"
    );
    finish(second).await;
    let third = held(&claims).await;
    assert_ne!(trace_id(third.trace()), trace_id(&begun), "each job's own");
    finish(third).await;
}

#[tokio::test(start_paused = true)]
async fn a_job_whose_params_are_not_its_job_types_is_failed_in_the_trace_its_reply_arrived_in() {
    let w = world_meeting(vec![FaultAction::DropReply, FaultAction::Deliver]);
    let claims = Arc::new(w.claims(everything()));
    let reading = tokio::spawn({
        let claims = claims.clone();
        async move { held(&claims).await }
    });
    turn().await;
    w.offer(running("job-2", "mark", json!({}), highlighting()));
    w.answer_first_claim(
        running(
            "job-1",
            "mark",
            json!({}),
            json!({ "motivation": "highlighting", "density": "many" }),
        ),
        reply_trace(),
    );

    let job = reading.await.expect("the reader");
    assert_eq!(job.record().job_id.as_str(), "job-2");
    assert_eq!(w.made_in("job:settle"), [Some(REPLY_TRACE.to_owned())]);
    assert_eq!(
        w.made_in("job:claim"),
        [None, None],
        "the claim after the failure is in no trace"
    );
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn a_job_its_worker_stops_holding_is_given_back_in_its_own_trace_not_the_stoppers() {
    let w = world_meeting(vec![FaultAction::DropReply]);
    let claims = Arc::new(w.claims(everything()));
    let reading = tokio::spawn({
        let claims = claims.clone();
        async move { held(&claims).await }
    });
    turn().await;
    w.answer_first_claim(
        running("job-1", "mark", json!({}), highlighting()),
        reply_trace(),
    );
    let _job = reading.await.expect("the reader");

    claims.stop().with_context(in_span('9')).await;

    assert_eq!(w.made_in("job:settle"), [Some(REPLY_TRACE.to_owned())]);
}

#[tokio::test(start_paused = true)]
async fn a_job_whose_reply_arrived_in_no_trace_is_given_back_at_a_stop_in_its_own_not_the_stoppers()
{
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    let own = trace_id(job.trace());

    claims.stop().with_context(in_span('9')).await;

    assert_eq!(w.made_in("job:settle"), [Some(own)]);
}

/// What a job sends from code that is in no trace is sent in the job's
/// trace: a job never sends under none (WORKER-CONTRACT T1).
#[tokio::test(start_paused = true)]
async fn what_a_job_sends_from_code_in_no_trace_is_sent_in_the_jobs_own() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    let own = trace_id(job.trace());

    job.progress(JobProgress::new(50.0)).await.expect("sent");
    job.fail("kaboom", JobFailure::default(), None)
        .await
        .expect("sent");
    turn().await;

    for channel in ["job:report-progress", "job:settle"] {
        assert_eq!(w.made_in(channel), [Some(own.clone())], "{channel}");
    }
}

/// Everything a held job sends up to its completion.
const A_JOBS_SENDING: [&str; 4] = [
    "job:report-progress",
    "job:checkpoint",
    "mark:commit",
    "job:settle",
];

/// Hold a job, and send each of `A_JOBS_SENDING` for it from code in the
/// context `code_in` gives for the job. The world, and the id of the job's
/// trace.
async fn send_everything_from(code_in: impl FnOnce(&HeldJob) -> Context) -> (World, String) {
    let w = world();
    let (_claims, job) = holding(&w).await;
    let own = trace_id(job.trace());
    let context = code_in(&job);

    job.progress(JobProgress::new(50.0))
        .with_context(context.clone())
        .await
        .expect("sent");
    job.checkpoint(JobCheckpoint::new(vec!["Person".to_owned()]))
        .with_context(context.clone())
        .await
        .expect("sent");
    job.commit(&resource("res-1"), vec![annotation("ann-1")], None)
        .with_context(context.clone())
        .await
        .expect("established");
    finish(job).with_context(context).await;
    turn().await;
    (w, own)
}

/// What a job sends from code inside a span of another trace, a worker's
/// code serving something else, is sent in the job's trace all the same
/// (WORKER-CONTRACT T1).
#[tokio::test(start_paused = true)]
async fn what_a_job_sends_from_code_in_another_trace_is_sent_in_the_jobs_own() {
    let (w, own) = send_everything_from(|_| in_span('9')).await;

    for channel in A_JOBS_SENDING {
        assert_eq!(w.made_in(channel), [Some(own.clone())], "{channel}");
    }
}

#[tokio::test(start_paused = true)]
async fn a_job_failed_or_released_from_code_in_another_trace_is_ended_in_its_own() {
    let w = world();
    for id in ["job-1", "job-2"] {
        w.offer(running(id, "mark", json!({}), highlighting()));
    }
    let claims = w.claims(everything());

    let failed = held(&claims).await;
    let failed_in = trace_id(failed.trace());
    failed
        .fail("kaboom", JobFailure::default(), None)
        .with_context(in_span('8'))
        .await
        .expect("sent");
    let released = held(&claims).await;
    let released_in = trace_id(released.trace());
    released
        .release(None, None)
        .with_context(in_span('9'))
        .await
        .expect("answered");

    assert_eq!(
        w.made_in("job:settle"),
        [Some(failed_in), Some(released_in)]
    );
}

/// What a job sends from inside the span its worker's code opened for it,
/// in the job's trace, is sent in that span, which stays the parent of what
/// the job sends: the worker's own spans for the job still nest.
#[tokio::test(start_paused = true)]
async fn what_a_job_sends_from_a_span_of_its_own_trace_is_sent_in_that_span() {
    let (w, own) = send_everything_from(in_the_jobs_span).await;

    let workers_span = format!("00-{own}-{WORKERS_SPAN}-01");
    for channel in A_JOBS_SENDING {
        assert_eq!(
            w.sent_under(channel),
            [Some(workers_span.clone())],
            "{channel}"
        );
    }
}

#[tokio::test(start_paused = true)]
async fn a_job_whose_reply_arrived_in_no_trace_and_whose_params_are_not_its_job_types_is_failed_in_one_of_its_own()
 {
    let w = world();
    for id in ["job-1", "job-2"] {
        w.offer(running(
            id,
            "mark",
            json!({}),
            json!({ "motivation": "highlighting", "density": "many" }),
        ));
    }
    w.offer(running("job-3", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;

    let failed = w.made_in("job:settle");
    assert_eq!(failed.len(), 2);
    let traces: Vec<String> = failed
        .into_iter()
        .map(|trace| trace.expect("a job never sends under no trace"))
        .collect();
    assert_ne!(traces[0], traces[1], "two jobs, two traces");
    assert!(
        !traces.contains(&trace_id(job.trace())),
        "nor the trace of the job held after them"
    );
    assert_eq!(
        w.made_in("job:claim"),
        [None, None, None],
        "a claim is in none"
    );
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn a_job_dropped_unsettled_is_failed_in_its_own_trace() {
    let w = world_meeting(vec![FaultAction::DropReply]);
    let claims = Arc::new(w.claims(everything()));
    let reading = tokio::spawn({
        let claims = claims.clone();
        async move { held(&claims).await }
    });
    turn().await;
    w.answer_first_claim(
        running("job-1", "mark", json!({}), highlighting()),
        reply_trace(),
    );
    let job = reading.await.expect("the reader");

    async move { drop(job) }.with_context(in_span('9')).await;
    turn().await;

    assert_eq!(w.made_in("job:settle"), [Some(REPLY_TRACE.to_owned())]);
}

/// What the SDK asks of the job itself is sent in the job's trace too.
#[tokio::test(start_paused = true)]
async fn the_question_how_a_held_job_stands_is_asked_in_the_jobs_trace() {
    let w = world();
    let (_claims, job) = holding(&w).await;

    w.transport.deliver_refusal(refused_announcement());
    turn().await;

    assert_eq!(
        w.made_in("job:status-requested"),
        [Some(trace_id(job.trace()))]
    );
    finish(job).await;
}

/// `value` with each `$var` resolved by `names`.
fn resolved(names: &Map<String, Value>, value: &Value) -> Value {
    match value {
        Value::Object(members) => match members.get("$var").and_then(Value::as_str) {
            Some(name) => names
                .get(name)
                .cloned()
                .unwrap_or_else(|| panic!("${name} is bound by nothing")),
            None => Value::Object(
                members
                    .iter()
                    .map(|(key, member)| (key.clone(), resolved(names, member)))
                    .collect(),
            ),
        },
        Value::Array(items) => {
            Value::Array(items.iter().map(|item| resolved(names, item)).collect())
        }
        other => other.clone(),
    }
}

/// The case of the worker suite named `name`, as JSON.
fn worker_case(name: &str) -> Value {
    xynolog_protocol_data::worker_suite(&protocol::root())
        .expect("the suite reads")
        .into_iter()
        .find(|case| case.name == name)
        .unwrap_or_else(|| panic!("the worker suite has no case {name}"))
        .json
}

/// The cases of protocol/conformance/worker/cases whose worker does a job of
/// each kind to its end: a `mark` job, and a `yield` job of a resource and of
/// a text. Each is read here and run as its worker driver runs it, over a
/// stand-in that keeps the answers: a held job is described by its params as
/// its verb's schema reads them, without the resource the dispatcher adds
/// (WORKER-CONTRACT R3), and says on the wire what the case states.
#[tokio::test(start_paused = true)]
async fn a_job_of_each_kind_is_described_and_done_as_its_case_states() {
    let mut yielded = Vec::new();
    for name in ["lifecycle", "resource-job", "text-job"] {
        yielded.push(done_as_its_case_states(name).await);
    }
    assert_eq!(
        yielded,
        [None, Some(JobYield::Resource), Some(JobYield::AnchoredText)]
    );
}

/// What the job of the case `name` yields, once it is done as the case has it.
async fn done_as_its_case_states(name: &str) -> Option<JobYield> {
    let case = worker_case(name);
    // What the suite binds before a case begins, and the worker's id.
    let names = object(json!({
        "r1": "res-1", "client": "did:web:kb.example:users:u", "worker": "a worker",
    }));
    let w = world();
    let mut claims = None;
    let mut job = None;
    let mut yields = None;
    let mut expected = Vec::new();
    for step in case["steps"].as_array().expect("the case's steps") {
        let with = &step["with"];
        match (step["driver"].as_str(), step["backend"].as_str()) {
            (Some("claim"), _) => {
                let accepts = serde_json::from_value(resolved(&names, &with["accepts"]));
                claims = Some(w.claims(accepts.expect("what the worker accepts")));
            }
            (_, Some("emit")) if with["channel"] == "job:claimed" => {
                w.offer_reply(resolved(&names, &with["payload"]["response"]));
                job = Some(held(claims.as_ref().expect("claiming")).await);
            }
            (Some("progress"), _) => {
                let progress = serde_json::from_value(resolved(&names, with));
                job.as_ref()
                    .expect("a job is held")
                    .progress(progress.expect("a report"))
                    .await
                    .expect("sent");
            }
            (Some("checkpoint"), _) => {
                let reached = serde_json::from_value(resolved(&names, with));
                job.as_ref()
                    .expect("a job is held")
                    .checkpoint(reached.expect("a checkpoint"))
                    .await
                    .expect("sent");
            }
            (Some("complete"), _) => {
                let result = with["result"].clone();
                let instrument = with.get("instrument").cloned();
                let instrument =
                    instrument.map(|used| serde_json::from_value(used).expect("instruments"));
                let answered = match job.take().expect("a job is held") {
                    HeldJob::Mark(job) => {
                        let result = serde_json::from_value(result).expect("a result");
                        job.complete(result, instrument).await
                    }
                    HeldJob::Yield(job) => {
                        let result = serde_json::from_value(result).expect("a result");
                        job.complete(result, instrument).await
                    }
                };
                assert!(answered.expect("answered").accepted);
            }
            (Some("fail"), _) => {
                let error = with["error"].as_str().expect("why it failed");
                let failure = JobFailure {
                    failure_class: with
                        .get("failureClass")
                        .map(|class| serde_json::from_value(class.clone()).expect("a class")),
                    ..JobFailure::default()
                };
                let answered = match job.take().expect("a job is held") {
                    HeldJob::Mark(job) => job.fail(error, failure, None).await,
                    HeldJob::Yield(job) => job.fail(error, failure, None).await,
                };
                assert!(answered.expect("answered").accepted);
            }
            _ => {}
        }
        if let Some(claimed) = step.get("claimed") {
            let stated = resolved(&names, &claimed["description"]);
            yields = match job.as_ref().expect("a job is held") {
                HeldJob::Mark(held) => {
                    let params: MarkJobParams =
                        serde_json::from_value(stated).expect("a mark job's params");
                    assert_eq!(held.description(), &params, "{name}");
                    None
                }
                HeldJob::Yield(held) => {
                    let params: YieldJobParams =
                        serde_json::from_value(stated).expect("a yield job's params");
                    assert_eq!(held.description(), &params, "{name}");
                    Some(match params {
                        YieldJobParams::GenerationJobParams(_) => JobYield::Resource,
                        YieldJobParams::AnchoredTextJobParams(_) => JobYield::AnchoredText,
                    })
                }
            };
        }
        // What the job says is its payload: the body's other members are bound
        // as the wire carries them, which no job decides.
        let body = &step["body"];
        let of_the_job = ["job:report-progress", "job:checkpoint", "job:settle"];
        if let Some(channel) = body["channel"]
            .as_str()
            .filter(|channel| of_the_job.contains(channel))
        {
            expected.push((channel.to_owned(), resolved(&names, &body["payload"])));
        }
    }
    assert!(expected.len() > 1, "{name} says how its job goes and ends");
    assert_eq!(w.said(), expected, "{name}");
    claims.expect("claiming").stop().await;
    yields
}
