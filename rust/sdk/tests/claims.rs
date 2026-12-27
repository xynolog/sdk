//! `job.claim`: a worker's claims and the jobs it comes to hold.
//!
//! The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker
//! conformance suite (protocol/conformance/worker) holds them on the wire. These
//! are the same rules over a transport the test answers by hand, where a
//! moment between two frames can be chosen: the stand-in dispatcher below
//! answers each `job:claim` with what a test offered, refused, or with
//! nothing pending, and the stand-in record answers each commit.

mod protocol;

use opentelemetry::Context;
use opentelemetry::context::FutureExt;
use opentelemetry::trace::{SpanContext, SpanId, TraceContextExt, TraceFlags, TraceId, TraceState};
use serde_json::{Map, Value, json};
use std::collections::VecDeque;
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::time::Instant;
use xynolog::bus::reply_channels_for;
use xynolog::claims::{Claims, HeldJob, JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS};
use xynolog::client::{ClientTiming, XynologClient};
use xynolog::errors::{BusRequestError, BusRequestErrorCode, XynologError};
use xynolog::prelude::*;
use xynolog::retry::{FOLLOW, RetryFacts};
use xynolog::testing::{FaultAction, FaultyTransport, TestClientOptions, create_test_client};
use xynolog::timing::ERRORS_KEPT_FOR_FIRST_READER_COUNT;
use xynolog::transport::{Events, Frame};
use xynolog::types::BusFrame;
use xynolog::types::ConnectionState;
use xynolog::types::FrameRefusal;
use xynolog::types::{
    Annotation, ClaimOptions, Engine, FailureClass, FrameRefusalReason, Instrument, JobFilter,
    JobProgress, JobType, JobYield, MarkJobDone, MarkJobParams, ResourceId,
    YieldJobCompleteCommand, YieldJobParams, YieldJobResult,
};
use xynolog::types::{
    ClaimRefusal, HeldJobStall, JobCheckpoint, JobFailCommand, JobFailure, JobReached,
    JobReportProgressCommand, JobStartCommand, TraceCarrier,
};

/// What the stand-in dispatcher answers the next claims with, and what the
/// stand-in record answers the next commits with.
///
/// The record acknowledges every commit a test gives it no failure to answer
/// with. Whether its answer arrives is the wire's: a reply the schedule drops
/// is one nobody got.
#[derive(Default)]
struct Queue {
    offered: Mutex<VecDeque<Value>>,
    refusals: Mutex<VecDeque<Value>>,
    /// The failures the record answers the next commits with.
    commits_refused: Mutex<VecDeque<Value>>,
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
    queue: Arc<Queue>,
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
        "representations": [{ "mediaType": "text/plain", "rel": "display" }]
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

/// A yield job's params: what it makes, and from `context`.
fn generation(context: Value) -> Value {
    json!({
        "yields": "resource", "title": "A summary", "storageUri": "file://summary.md",
        "context": context,
    })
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
    serde_json::from_value(json!({
        "resourceId": "res-new", "resourceName": "Ouranos", "truncated": false,
        "citations": 2, "citationsDropped": 1,
    }))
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

/// A client over a transport whose i-th request meets `schedule[i % len]`.
fn world_meeting(schedule: Vec<FaultAction>) -> World {
    world_naming(&a_workers_channels(), schedule)
}

/// The same, over a transport whose stream names `channels`.
fn world_naming(channels: &[&str], schedule: Vec<FaultAction>) -> World {
    let queue = Arc::new(Queue::default());
    let offered = queue.clone();
    let transport = FaultyTransport::answering(channels, schedule, move |operation, payload| {
        let nothing = || format!("nothing is scripted to answer {operation}");
        match operation {
            "job:claim" => offered
                .offered
                .lock()
                .expect("the queue")
                .pop_front()
                .map(Some)
                .ok_or_else(nothing),
            "mark:commit" => {
                let ids: Vec<Value> = payload
                    .get("annotations")
                    .and_then(Value::as_array)
                    .ok_or_else(nothing)?
                    .iter()
                    .map(|committed| committed["id"].clone())
                    .collect();
                Ok(Some(
                    json!({ "persisted": ids.len(), "annotationIds": ids }),
                ))
            }
            _ => Err(nothing()),
        }
    });
    let deciding = queue.clone();
    transport.refuse_when(move |operation, _| match operation {
        "job:claim" => {
            if let Some(refusal) = deciding.refusals.lock().expect("the queue").pop_front() {
                return Some(refusal);
            }
            deciding
                .offered
                .lock()
                .expect("the queue")
                .is_empty()
                .then(|| json!({ "message": "No pending job matches", "code": "none-pending" }))
        }
        "mark:commit" => deciding
            .commits_refused
            .lock()
            .expect("the record")
            .pop_front(),
        _ => None,
    });
    let client = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client;
    World {
        client,
        transport,
        queue,
    }
}

fn world() -> World {
    world_meeting(vec![])
}

fn object(value: Value) -> Map<String, Value> {
    value.as_object().cloned().expect("an object")
}

/// A running job as the dispatcher returns one from a claim.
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
        "startedAt": "2026-01-01T00:00:01.000Z",
        "progress": {},
    });
    for (part, more) in [("metadata", metadata), ("params", params)] {
        job[part]
            .as_object_mut()
            .expect("an object")
            .extend(object(more));
    }
    job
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

/// An announcement of a `mark` job of `motivation`. It states less than the
/// spec has a tagging job state, on purpose: an announcement is compared with
/// a claim as it came, so one this SDK could not type still wakes a worker
/// whose claim it matches.
fn queued(motivation: &str) -> Value {
    json!({
        "jobId": "job-announced", "jobType": "mark", "resourceId": "res-9",
        "userId": "did:web:kb.example:users:u", "params": { "motivation": motivation },
    })
}

impl World {
    fn offer(&self, job: Value) {
        self.queue.offered.lock().expect("the queue").push_back(job);
    }

    fn refuse(&self, failure: Value) {
        self.queue
            .refusals
            .lock()
            .expect("the queue")
            .push_back(failure);
    }

    fn claims(&self, accepts: Vec<JobFilter>) -> Claims {
        self.client.job.claim(ClaimOptions::new(accepts))
    }

    /// A broadcast the gateway relays to this worker.
    fn relay(&self, channel: &str, payload: Value) {
        self.transport.deliver(Frame {
            bus_frame: BusFrame {
                channel: channel.to_owned(),
                payload: object(payload),
                correlation_id: None,
                scope: None,
            },
            trace: None,
            stream_id: None,
        });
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
        self.transport
            .emitted()
            .into_iter()
            .filter(|frame| frame.bus_frame.channel == channel)
            .map(|frame| Value::Object(frame.bus_frame.payload))
            .collect()
    }

    /// Every request sent on `channel` so far, in order, as it was sent.
    fn requested(&self, channel: &str) -> Vec<Frame> {
        self.transport
            .emitted()
            .into_iter()
            .filter(|frame| frame.bus_frame.channel == channel)
            .collect()
    }

    /// Answer the first `job:claim` by hand with `job`, in the trace
    /// `arrived_in`: the schedule dropped the dispatcher's own answer.
    fn answer_first_claim(&self, job: Value, arrived_in: TraceCarrier) {
        let claim = self.requested("job:claim").remove(0);
        self.transport.deliver(Frame {
            bus_frame: BusFrame {
                channel: "job:claimed".to_owned(),
                payload: object(json!({ "response": job })),
                correlation_id: claim.bus_frame.correlation_id,
                scope: None,
            },
            trace: Some(arrived_in),
            stream_id: None,
        });
    }

    /// The next commits are answered with `failures`, each with one.
    fn refuse_commits(&self, failures: impl IntoIterator<Item = Value>) {
        let mut refused = self.queue.commits_refused.lock().expect("the record");
        refused.extend(failures);
    }

    /// A worker's claims whose commits wait `QUICK_COMMIT`, and are sent
    /// again `AGAIN` after they fail.
    fn quick_claims(&self) -> Claims {
        self.client.job.claim(ClaimOptions {
            mark_commit_timeout_ms: Some(millis(QUICK_COMMIT)),
            mark_commit_again_ms: Some(millis(AGAIN)),
            ..ClaimOptions::new(everything())
        })
    }

    /// Everything said that is not a request: the lifecycle, in order.
    fn said(&self) -> Vec<(String, Value)> {
        self.transport
            .emitted()
            .into_iter()
            .filter(|frame| {
                !["job:claim", "mark:commit"].contains(&frame.bus_frame.channel.as_str())
            })
            .map(|frame| {
                assert_eq!(
                    (frame.bus_frame.scope, frame.bus_frame.correlation_id),
                    (None, None),
                    "{} is global, and nobody's reply",
                    frame.bus_frame.channel
                );
                (
                    frame.bus_frame.channel,
                    Value::Object(frame.bus_frame.payload),
                )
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

fn found(found: u64, persisted: u64) -> xynolog::types::MarkJobResult {
    MarkJobDone::new(found, persisted).into()
}

/// Complete a held `mark` job that found nothing. A completion is its verb's,
/// so the verb is matched first.
async fn finish(job: HeldJob) {
    match job {
        HeldJob::Mark(job) => job
            .complete(found(0, 0), None)
            .await
            .expect("the completion is sent"),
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

/// A world whose first claim is answered, and what befalls the reply to each
/// sending of a commit after it: `replies`, in order.
fn world_replying(replies: &[FaultAction]) -> World {
    let mut schedule = vec![FaultAction::Deliver];
    schedule.extend(replies);
    world_meeting(schedule)
}

/// The code `outcome` failed under.
fn code(outcome: &Result<(), XynologError>) -> Option<&'static str> {
    let failed = outcome.as_ref().expect_err("the commit failed");
    failed.request_failure_code().map(|code| code.as_str())
}

// ── A worker claims when it becomes idle, and at no other time ──────────

#[tokio::test(start_paused = true)]
async fn claims_nothing_until_its_claims_are_read() {
    let w = world();
    let _claims = w.claims(everything());
    turn().await;
    assert!(w.claimed().is_empty());
}

#[tokio::test(start_paused = true)]
async fn claims_once_read_with_what_it_accepts_and_holds_the_job_as_the_record_states_it() {
    let w = world();
    let cursor = json!({ "next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0 });
    w.offer(running(
        "job-1",
        "mark",
        json!({ "retryCount": 1, "maxRetries": 3, "completedUnits": ["Person"], "unitCursors": { "Place": cursor } }),
        json!({ "motivation": "highlighting", "density": 3 }),
    ));
    let claims = w.claims(vec![mark("highlighting")]);

    let job = held(&claims).await;

    assert_eq!(
        w.claimed(),
        [json!({ "accepts": [{ "jobType": "mark", "params": { "motivation": "highlighting" } }] })]
    );
    assert_eq!(job.job_id().as_str(), "job-1");
    assert_eq!(job.job_type(), JobType::Mark);
    assert_eq!(job.resource_id().as_str(), "res-1");
    assert_eq!(
        serde_json::to_value(job.params()).expect("params"),
        json!({ "resourceId": "res-1", "motivation": "highlighting", "density": 3 })
    );
    assert_eq!(
        (job.retry_count(), job.max_retries(), job.attempt()),
        (1, 3, 2)
    );
    assert_eq!(job.completed_units(), ["Person"]);
    assert_eq!(
        serde_json::to_value(job.unit_cursors()).expect("cursors"),
        json!({ "Place": cursor })
    );
    assert_eq!(job.annotation_id(), None);
    assert!(!*job.cancelled().borrow());
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn a_held_job_is_accepted_when_a_filter_it_was_claimed_with_states_what_it_is() {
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

#[tokio::test(start_paused = true)]
async fn waits_for_the_stream_to_open_before_the_first_claim() {
    let w = world();
    w.transport.set_state(ConnectionState::Connecting);
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let reading = tokio::spawn(async move { held(&claims).await });
    turn().await;
    assert!(
        w.claimed().is_empty(),
        "a claim on a closed stream would only be refused here"
    );

    w.transport.set_state(ConnectionState::Open);
    let job = reading.await.expect("read");
    assert_eq!(w.claimed().len(), 1);
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn claims_again_as_soon_as_a_job_is_settled_however_it_is_settled() {
    let w = world();
    for id in ["job-1", "job-2", "job-3"] {
        w.offer(running(id, "mark", json!({}), highlighting()));
    }
    let claims = w.claims(everything());

    finish(held(&claims).await).await;
    let second = held(&claims).await;
    assert_eq!((w.claimed().len(), second.job_id().as_str()), (2, "job-2"));

    second
        .fail("kaboom", JobFailure::default(), None)
        .await
        .expect("sent");
    let third = held(&claims).await;
    assert_eq!(w.claimed().len(), 3);

    third.cancel(None).await.expect("sent");
    turn().await;
    assert_eq!(
        w.claimed().len(),
        4,
        "the settle asks, and is told nothing is pending"
    );
}

#[tokio::test(start_paused = true)]
async fn a_matching_announcement_claims_and_one_that_matches_no_filter_does_not() {
    let w = world();
    let claims = w.claims(vec![mark("tagging")]);
    let reading = tokio::spawn(async move { held(&claims).await });
    turn().await;
    assert_eq!(
        w.claimed().len(),
        1,
        "the first claim, answered with nothing pending"
    );

    w.relay("job:queued", queued("highlighting"));
    turn().await;
    assert_eq!(
        w.claimed().len(),
        1,
        "no round trip for a job this worker does not take"
    );

    w.offer(running("job-1", "mark", json!({}), tagging()));
    w.relay("job:queued", queued("tagging"));
    let job = reading.await.expect("read");
    assert_eq!(w.claimed().len(), 2);
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn an_announcement_while_a_job_is_held_is_ignored_and_the_settle_claims() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;

    w.relay("job:queued", queued("highlighting"));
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
    w.relay("job:queued", queued("highlighting"));
    w.relay("job:queued", queued("commenting"));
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
        channel: "job:queued".to_owned(),
        member: "payload".to_owned(),
        reason: FrameRefusalReason::Malformed,
        payload: Some(json!("job-8")),
        scope: None,
        correlation_id: None,
    }
}

#[tokio::test(start_paused = true)]
async fn a_refused_announcement_is_stamped_as_heard_and_wakes_an_idle_worker_as_a_matching_one_would()
 {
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

    w.transport.deliver_refusal(refused_announcement());
    turn().await;
    assert_eq!(w.claimed().len(), 2, "no claim while holding a job");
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
async fn claims_when_the_stream_opens_again_and_not_while_it_stays_open() {
    let w = world();
    let claims = w.claims(everything());
    tokio::spawn(async move { claims.next().await });
    turn().await;
    assert_eq!(w.claimed().len(), 1);

    w.transport.set_state(ConnectionState::Reconnecting);
    turn().await;
    assert_eq!(w.claimed().len(), 1, "losing the stream claims nothing");
    w.transport.set_state(ConnectionState::Open);
    turn().await;
    assert_eq!(w.claimed().len(), 2, "regaining it asks");

    w.transport.set_state(ConnectionState::Open);
    turn().await;
    assert_eq!(w.claimed().len(), 2, "open to open is not an edge");
}

#[tokio::test(start_paused = true)]
async fn a_refusal_is_handed_out_with_its_code_and_nothing_pending_is_not_one() {
    let w = world();
    w.refuse(json!({ "message": "the caller is not a worker for this knowledge base", "code": "unauthorized" }));
    let claims = w.claims(everything());

    assert_eq!(
        claims.next().await.map(|handed| handed.err()),
        Some(Some(ClaimRefusal {
            code: Some(BusRequestErrorCode::Unauthorized),
            message: "the caller is not a worker for this knowledge base".to_owned(),
        }))
    );
    assert_eq!(w.claimed().len(), 1, "it does not ask again by itself");

    // A refusal with no code is a rejection; and an empty queue is told to nobody.
    w.refuse(json!({ "message": "the queue could not be read" }));
    w.relay("job:queued", queued("highlighting"));
    assert_eq!(
        claims
            .next()
            .await
            .and_then(|handed| handed.err())
            .map(|refusal| refusal.code),
        Some(Some(BusRequestErrorCode::Rejected))
    );
    w.relay("job:queued", queued("highlighting"));
    turn().await;
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.relay("job:queued", queued("highlighting"));
    let job = held(&claims).await;
    assert_eq!(
        w.claimed().len(),
        4,
        "the third was answered with nothing pending, and said nothing"
    );
    finish(job).await;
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
    for reply in [json!({ "status": "running" }), no_id, no_verb, no_params] {
        let w = world();
        w.offer(reply.clone());
        let claims = w.claims(everything());

        let refusal = claims
            .next()
            .await
            .and_then(|handed| handed.err())
            .unwrap_or_else(|| panic!("{reply} was held"));
        assert_eq!(
            refusal.code, None,
            "a failure of this worker's own, under no bus code"
        );

        w.offer(whole.clone());
        w.relay("job:queued", queued("highlighting"));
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
async fn a_claim_nobody_answers_is_given_up_after_its_timeout_and_reported() {
    let w = world_meeting(vec![FaultAction::DropReply, FaultAction::Deliver]);
    let claims = w.client.job.claim(ClaimOptions {
        job_claim_timeout_ms: Some(20),
        ..ClaimOptions::new(everything())
    });

    let refusal = claims.next().await.and_then(|handed| handed.err());
    assert_eq!(
        refusal.map(|refusal| refusal.code),
        Some(Some(BusRequestErrorCode::Timeout))
    );

    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.relay("job:queued", queued("highlighting"));
    finish(held(&claims).await).await;
}

#[tokio::test(start_paused = true)]
async fn a_stream_that_does_not_name_what_claiming_reads_cannot_carry_a_workers_claims() {
    assert_eq!(
        JOB_CLAIM_CHANNELS,
        [
            "job:claimed",
            "job:claim-failed",
            "job:queued",
            "job:cancel-requested"
        ]
    );
    // A worker on such a stream would claim once and never be woken, or never
    // hear a cancellation, with nothing to show for it.
    for channel in JOB_CLAIM_CHANNELS {
        let named: Vec<&str> = a_workers_channels()
            .into_iter()
            .filter(|named| *named != channel)
            .collect();
        let w = world_naming(&named, vec![]);
        let claims = w.claims(everything());

        let refusal = claims
            .next()
            .await
            .and_then(|handed| handed.err())
            .expect("a refusal");
        assert_eq!(refusal.code, Some(BusRequestErrorCode::Unsubscribed));
        assert!(refusal.message.contains(channel), "{}", refusal.message);
        assert!(claims.next().await.is_none(), "and the claiming has ended");
        assert!(w.claimed().is_empty());
    }
}

// ── The held job ────────────────────────────────────────────────────────

#[tokio::test(start_paused = true)]
async fn a_held_job_says_its_whole_lifecycle_itself() {
    let w = world();
    w.offer(running(
        "job-1",
        "mark",
        json!({ "retryCount": 1 }),
        highlighting(),
    ));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    let cursor = json!({ "next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0 });

    job.start(None).await.expect("sent");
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
    job.complete(found(9, 7), None).await.expect("sent");

    let identity =
        json!({ "resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 2 });
    let with = |more: Value| {
        let mut said = object(identity.clone());
        said.extend(object(more));
        Value::Object(said)
    };
    assert_eq!(
        w.said(),
        [
            ("job:start".to_owned(), identity.clone()),
            (
                "job:report-progress".to_owned(),
                with(json!({ "percentage": 40, "progress": { "percentage": 40 } }))
            ),
            (
                "job:checkpoint".to_owned(),
                json!({ "jobId": "job-1", "completedUnits": ["Person"], "unitCursors": { "Place": cursor } })
            ),
            (
                "job:complete".to_owned(),
                with(json!({ "result": { "found": 9, "persisted": 7 } }))
            ),
        ]
    );
}

#[tokio::test(start_paused = true)]
async fn a_yield_job_focused_on_an_annotation_is_anchored_to_it_and_says_so() {
    let w = world();
    w.offer(running(
        "job-1",
        "yield",
        json!({ "maxRetries": 0 }),
        generation(gathered(json!({
            "kind": "annotation", "annotation": annotated("ann-7"), "sourceResource": described("res-1")
        }))),
    ));
    w.offer(running(
        "job-2",
        "yield",
        json!({}),
        generation(gathered(
            json!({ "kind": "resource", "resource": described("res-1") }),
        )),
    ));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    assert_eq!(job.annotation_id().map(|id| id.as_str()), Some("ann-7"));

    job.start(None).await.expect("sent");
    job.progress(JobProgress::new(5.0)).await.expect("sent");
    let HeldJob::Yield(job) = job else {
        panic!("the record says yield")
    };
    job.complete(made(), None).await.expect("sent");

    let identity = json!({ "resourceId": "res-1", "jobId": "job-1", "jobType": "yield", "attempt": 1, "annotationId": "ann-7" });
    let said = w.said();
    // What it yields is said as it starts, and in no message after.
    let mut started = identity.clone();
    started["yields"] = json!("resource");
    assert_eq!(said[0].1, started);
    let after = said[1..]
        .iter()
        .filter(|(_, said)| said.get("yields").is_some());
    assert_eq!(after.count(), 0);
    assert_eq!(
        said[1].1["progress"],
        json!({ "percentage": 5, "annotationId": "ann-7" })
    );
    assert_eq!(said[2].1["annotationId"], json!("ann-7"));
    assert_eq!(
        said[2].1["result"],
        json!({ "resourceId": "res-new", "resourceName": "Ouranos", "truncated": false, "citations": 2, "citationsDropped": 1 })
    );

    // One focused on a resource is anchored to none.
    let other = held(&claims).await;
    assert_eq!(other.annotation_id(), None);
    other.cancel(None).await.expect("sent");
}

#[tokio::test(start_paused = true)]
async fn a_job_whose_params_are_not_its_job_types_is_failed_at_once_and_never_handed_out() {
    let w = world();
    let mut untitled = generation(gathered(
        json!({ "kind": "resource", "resource": described("res-1") }),
    ));
    untitled.as_object_mut().expect("an object").remove("title");
    w.offer(running(
        "job-1",
        "yield",
        json!({ "maxRetries": 3 }),
        untitled,
    ));
    w.offer(running(
        "job-2",
        "mark",
        json!({ "retryCount": 1, "maxRetries": 3 }),
        json!({ "motivation": "highlighting", "density": "many" }),
    ));
    // A null where the context allows none is a fault, not an absence.
    let mut context = gathered(json!({
        "kind": "annotation", "annotation": annotated("ann-7"), "sourceResource": described("res-1")
    }));
    context["semanticContext"] = Value::Null;
    w.offer(running("job-3", "yield", json!({}), generation(context)));
    w.offer(running("job-4", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());

    let job = held(&claims).await;
    assert_eq!(job.record().job_id.as_str(), "job-4");
    assert_eq!(w.claimed().len(), 4, "it goes on claiming after each");
    let failed = |id: &str, job_type: &str, attempt: u64, error: &str| {
        (
            "job:fail".to_owned(),
            json!({
                "resourceId": "res-1", "jobId": id, "jobType": job_type, "attempt": attempt,
                "error": error, "failureClass": "deterministic", "willRetry": false
            }),
        )
    };
    assert_eq!(
        w.said(),
        [
            failed(
                "job-1",
                "yield",
                1,
                "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`"
            ),
            failed(
                "job-2",
                "mark",
                2,
                "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"
            ),
            failed(
                "job-3",
                "yield",
                1,
                "the params of a `yield` job are not `YieldJobParams`'s: its `context.semanticContext` is malformed"
            ),
        ],
        "no job:start for any"
    );
    finish(job).await;
}

// WORKER-CONTRACT L9.
#[tokio::test(start_paused = true)]
async fn each_call_of_a_held_job_says_the_instrument_it_was_given_and_the_job_keeps_none() {
    let w = world();
    let context = gathered(json!({ "kind": "resource", "resource": described("res-1") }));
    for (id, job_type, params) in [
        ("job-1", "mark", highlighting()),
        ("job-2", "mark", highlighting()),
        ("job-3", "mark", highlighting()),
        ("job-4", "yield", generation(context)),
    ] {
        w.offer(running(id, job_type, json!({}), params));
    }
    let claims = w.claims(everything());
    let on = resource("res-1");

    let job = held(&claims).await;
    job.start(used("a")).await.expect("sent");
    job.progress(JobProgress::new(40.0)).await.expect("sent");
    job.checkpoint(JobCheckpoint::new(vec!["Person".to_owned()]))
        .await
        .expect("sent");
    for (id, instrument) in [
        ("ann-1", None),
        ("ann-2", used("b")),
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
    job.start(None).await.expect("sent");
    job.complete(found(0, 0), used("c")).await.expect("sent");

    let job = held(&claims).await;
    job.fail("the model timed out", JobFailure::default(), used("d"))
        .await
        .expect("sent");

    let HeldJob::Yield(job) = held(&claims).await else {
        panic!("the record says yield")
    };
    job.complete(made(), used("e")).await.expect("sent");

    let said: Vec<(String, Option<Value>)> = w
        .transport
        .emitted()
        .into_iter()
        .map(|frame| frame.bus_frame)
        .filter(|sent| sent.channel != "job:claim")
        .map(|sent| (sent.channel, sent.payload.get("instrument").cloned()))
        .collect();
    let model = |name: &str| Some(json!([{ "name": name }]));
    assert_eq!(
        said,
        [
            ("job:start", model("a")),
            ("job:report-progress", None),
            ("job:checkpoint", None),
            ("mark:commit", None),
            ("mark:commit", model("b")),
            ("mark:commit", Some(json!([]))),
            ("job:complete", None),
            ("job:start", None),
            ("job:complete", model("c")),
            ("job:fail", model("d")),
            ("job:complete", model("e")),
        ]
        .map(|(channel, instrument)| (channel.to_owned(), instrument))
    );
}

// WORKER-CONTRACT L9. The failure of a job whose worker stopped, or let go of
// it, is the SDK's own.
#[tokio::test(start_paused = true)]
async fn a_failure_the_sdk_says_of_itself_says_no_instrument() {
    let stopped = world();
    let (claims, job) = holding(&stopped).await;
    job.start(used("a")).await.expect("sent");
    claims.stop().await;
    assert_eq!(settle(&stopped, "job:fail").get("instrument"), None);

    let let_go = world();
    let (_claims, job) = holding(&let_go).await;
    job.start(used("a")).await.expect("sent");
    drop(job);
    turn().await;
    assert_eq!(settle(&let_go, "job:fail").get("instrument"), None);
}

#[tokio::test(start_paused = true)]
async fn job_start_is_a_held_jobs_first_message_said_once() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    w.offer(running("job-2", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());

    let job = held(&claims).await;
    job.start(None).await.expect("sent");
    assert!(job.start(None).await.is_err(), "said twice");
    finish(job).await;

    let late = held(&claims).await;
    late.progress(JobProgress::new(1.0)).await.expect("sent");
    assert!(
        late.start(None).await.is_err(),
        "said after another message"
    );
    finish(late).await;
    assert_eq!(w.sent("job:start").len(), 1);
}

#[tokio::test(start_paused = true)]
async fn a_failure_says_whether_it_will_be_retried_from_the_records_budget_and_its_class() {
    let w = world();
    w.offer(running(
        "job-1",
        "mark",
        json!({ "retryCount": 0, "maxRetries": 1 }),
        highlighting(),
    ));
    w.offer(running(
        "job-3",
        "mark",
        json!({ "retryCount": 1, "maxRetries": 1 }),
        highlighting(),
    ));
    let claims = w.claims(everything());

    held(&claims)
        .await
        .fail(
            "the model timed out",
            JobFailure {
                completed_units: Some(vec!["Person".to_owned()]),
                ..JobFailure::default()
            },
            None,
        )
        .await
        .expect("sent");
    held(&claims)
        .await
        .fail("the model timed out", JobFailure::default(), None)
        .await
        .expect("sent");

    assert_eq!(
        w.sent("job:fail"),
        [
            // A class the worker does not know is not stated.
            json!({ "resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 1, "error": "the model timed out", "completedUnits": ["Person"], "willRetry": true }),
            json!({ "resourceId": "res-1", "jobId": "job-3", "jobType": "mark", "attempt": 2, "error": "the model timed out", "willRetry": false }),
        ]
    );

    // A failure known to be deterministic is not retried, whatever budget is
    // left.
    let known = world();
    known.offer(running(
        "job-2",
        "mark",
        json!({ "retryCount": 0, "maxRetries": 1 }),
        highlighting(),
    ));
    let claims = known.claims(everything());
    let job = held(&claims).await;
    job.fail(
        "the resource has no text",
        JobFailure {
            failure_class: Some(FailureClass::Deterministic),
            ..JobFailure::default()
        },
        None,
    )
    .await
    .expect("sent");
    assert_eq!(
        known.sent("job:fail"),
        [
            json!({ "resourceId": "res-1", "jobId": "job-2", "jobType": "mark", "attempt": 1, "error": "the resource has no text", "failureClass": "deterministic", "willRetry": false })
        ]
    );
}

#[tokio::test(start_paused = true)]
async fn a_cancel_says_the_units_finished_and_nothing_the_command_does_not_name() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());

    held(&claims)
        .await
        .cancel(Some(JobReached {
            completed_units: Some(vec!["Person".to_owned()]),
            ..JobReached::default()
        }))
        .await
        .expect("sent");

    assert_eq!(
        w.said(),
        [(
            "job:cancel".to_owned(),
            json!({ "resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "completedUnits": ["Person"] })
        )]
    );
}

#[tokio::test(start_paused = true)]
async fn a_cancellation_that_names_the_held_job_is_signalled_and_any_other_is_not() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    let cancelled = job.cancelled();

    w.relay("job:cancel-requested", json!({ "jobId": "job-7" }));
    turn().await;
    assert!(!*cancelled.borrow());

    w.relay("job:cancel-requested", json!({ "jobId": "job-1" }));
    turn().await;
    assert!(*cancelled.borrow());
    job.cancel(None).await.expect("sent");
}

// A handle let go of is a job nobody will settle. It is failed, so the queue
// retries it at once, where a job nobody answered for would stay `running`
// until the dispatcher's sweep.
#[tokio::test(start_paused = true)]
async fn a_held_job_dropped_unsettled_is_failed_and_the_worker_claims_again() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    tokio::spawn(async move { claims.next().await });

    drop(job);
    turn().await;

    assert_eq!(
        w.said(),
        [(
            "job:fail".to_owned(),
            json!({ "resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 1, "error": "The worker let go of the job without settling it", "willRetry": true })
        )]
    );
    assert_eq!(w.claimed().len(), 2);
}

#[tokio::test(start_paused = true)]
async fn a_settled_job_says_nothing_more_when_its_handle_goes() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());

    finish(held(&claims).await).await;
    turn().await;

    let said: Vec<String> = w.said().into_iter().map(|(channel, _)| channel).collect();
    assert_eq!(
        said,
        ["job:complete"],
        "one settle, and no failure after it"
    );
}

// WORKER-CONTRACT L8.
#[tokio::test(start_paused = true)]
async fn a_worker_that_stops_while_it_holds_a_job_fails_it_first_and_claims_nothing_more() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;

    claims.stop().await;

    assert_eq!(
        w.said(),
        [(
            "job:fail".to_owned(),
            json!({ "resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 1, "error": "The worker stopped while it held the job", "willRetry": true })
        )]
    );
    assert!(claims.next().await.is_none(), "the claiming has ended");
    // The work went on, and learns the job is no longer its to settle.
    assert!(
        job.fail("too late", JobFailure::default(), None)
            .await
            .is_err()
    );
    turn().await;
    assert_eq!((w.sent("job:fail").len(), w.claimed().len()), (1, 1));
}

#[tokio::test(start_paused = true)]
async fn a_claim_answered_after_the_worker_stopped_is_failed_and_not_left_held_by_nobody() {
    let w = world_meeting(vec![FaultAction::Delay(Duration::from_millis(50))]);
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    tokio::select! {
        handed = claims.next() => panic!("handed out before the answer: {}", handed.is_some()),
        _ = tokio::time::sleep(Duration::from_millis(10)) => {}
    }
    claims.stop().await;

    tokio::time::sleep(Duration::from_millis(100)).await;
    let failed = w.sent("job:fail");
    assert_eq!(failed.len(), 1);
    assert_eq!(
        failed[0]["error"],
        json!("The worker stopped while it held the job")
    );
}

// ── A held job commits for itself ───────────────────────────────────────
//
// WORKER-CONTRACT § Committing annotations (A1, A4, A5), and L10.

/// Hold the one job a world offers, its commits quick (`quick_claims`).
async fn holding(w: &World) -> (Claims, HeldJob) {
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.quick_claims();
    let job = held(&claims).await;
    (claims, job)
}

/// The one settle a world's worker has said on `channel`.
fn settle(w: &World, channel: &str) -> Value {
    let mut settles = w.sent(channel);
    assert_eq!(settles.len(), 1, "one {channel}");
    settles.remove(0)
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
                json!({ "resourceId": "res-new", "annotations": [annotated("ann-1"), annotated("ann-2")], "jobId": "job-1" })
            ]
        );
        assert!(
            commits[0].bus_frame.correlation_id.is_some(),
            "a request, answered at its correlation id"
        );

        committing.await.expect("established");
    }

    assert!(w.said().is_empty(), "a commit is no lifecycle message");
    job.start(None)
        .await
        .expect("the start is still the job's first message");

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
    w.refuse_commits([refusal.clone()]);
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
        w.refuse_commits([json!({ "message": "refused", "code": stated })]);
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

/// What the gateway says while nobody who records annotations is connected.
fn nobody_connected() -> Value {
    json!({ "message": "nobody answers mark:commit", "code": "peer-unavailable" })
}

#[tokio::test(start_paused = true)]
async fn a_commit_is_over_when_its_next_sending_would_begin_after_its_time() {
    let w = world();
    w.refuse_commits(vec![nobody_connected(); 10]);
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
    w.refuse_commits(vec![nobody_connected(); 2]);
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
    w.refuse_commits(vec![nobody_connected(); 3]);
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

/// L10. A settle takes the job, which a commit still borrows, so of the two
/// only a stop can come while one waits.
#[tokio::test(start_paused = true)]
async fn a_worker_that_stops_does_not_wait_for_a_commit_which_fails_as_closed() {
    // It waits for an answer, and then between two sendings.
    for (reply, refused) in [
        (FaultAction::DropReply, vec![]),
        (FaultAction::Deliver, vec![nobody_connected()]),
    ] {
        let w = world_replying(&[reply]);
        w.refuse_commits(refused);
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
        assert_eq!(
            settle(&w, "job:fail"),
            json!({ "resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 1, "error": "The worker stopped while it held the job", "willRetry": true })
        );
    }
}

#[tokio::test(start_paused = true)]
async fn a_commit_whose_future_is_dropped_between_two_sendings_is_not_sent_again() {
    let w = world();
    w.refuse_commits([nobody_connected()]);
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
    let w = world_naming(&JOB_CLAIM_CHANNELS, vec![]);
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

// A settle takes the job, so a job its holder settled cannot be asked to
// commit. One its worker's stop settled can, and commits nothing.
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

    // Every announcement received is stamped, matching or not.
    w.relay("job:queued", queued("highlighting"));
    turn().await;
    assert!(claims.vitals().last_queued_event_at.is_some());

    finish(job).await;
    let done = claims.vitals();
    assert_eq!((done.active_job, done.jobs_completed), (None, 1));
    assert!(done.last_finished_at.is_some());

    // A failure stamps the finish and counts no completion.
    turn().await;
    w.offer(running("job-2", "mark", json!({}), highlighting()));
    w.relay("job:queued", queued("highlighting"));
    held(&claims)
        .await
        .fail("kaboom", JobFailure::default(), None)
        .await
        .expect("sent");
    assert_eq!(claims.vitals().jobs_completed, 1);
}

#[tokio::test(start_paused = true)]
async fn health_is_the_engine_the_jobs_it_claims_and_its_vitals_as_wire_times() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let engine: Engine =
        serde_json::from_value(json!({ "provider": "anthropic", "model": "a-model" }))
            .expect("an engine");
    let _job = held(&claims).await;
    let vitals = claims.vitals();
    // One that reads files for their text has no model to name.
    assert_eq!(claims.health(None).engine, None);
    let health = claims.health(Some(engine.clone()));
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
    w.client.job.claim(ClaimOptions {
        held_job_stall_ms: Some(400),
        held_job_stall_check_ms: Some(100),
        ..ClaimOptions::new(everything())
    })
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

// A commit is no lifecycle message, and is not activity.
#[tokio::test(start_paused = true)]
async fn a_held_job_that_only_commits_is_stalled_all_the_same() {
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

    assert_eq!(stalled_jobs(&stalls_to_the_end(stalled).await), ["job-1"]);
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
        .expect("the failure is sent");
    let third = held(&claims).await;
    third
        .cancel(None)
        .with_context(in_span('9'))
        .await
        .expect("the cancel is sent");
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

    w.offer(running("job-1", "mark", json!({}), tagging()));
    w.relay("job:queued", queued("tagging"));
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
    assert_eq!(w.made_in("job:fail"), [Some(REPLY_TRACE.to_owned())]);
    assert_eq!(
        w.made_in("job:claim"),
        [None, None],
        "the claim after the failure is in no trace"
    );
    finish(job).await;
}

#[tokio::test(start_paused = true)]
async fn a_job_its_worker_stops_holding_is_failed_in_its_own_trace_not_the_stoppers() {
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

    assert_eq!(w.made_in("job:fail"), [Some(REPLY_TRACE.to_owned())]);
}

#[tokio::test(start_paused = true)]
async fn a_job_whose_reply_arrived_in_no_trace_is_failed_at_a_stop_in_its_own_not_the_stoppers() {
    let w = world();
    w.offer(running("job-1", "mark", json!({}), highlighting()));
    let claims = w.claims(everything());
    let job = held(&claims).await;
    let own = trace_id(job.trace());

    claims.stop().with_context(in_span('9')).await;

    assert_eq!(w.made_in("job:fail"), [Some(own)]);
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

    job.start(None).await.expect("sent");
    job.progress(JobProgress::new(50.0)).await.expect("sent");
    job.fail("kaboom", JobFailure::default(), None)
        .await
        .expect("sent");
    turn().await;

    for channel in ["job:start", "job:report-progress", "job:fail"] {
        assert_eq!(w.made_in(channel), [Some(own.clone())], "{channel}");
    }
}

/// Everything a held job sends up to its completion.
const A_JOBS_SENDING: [&str; 5] = [
    "job:start",
    "job:report-progress",
    "job:checkpoint",
    "mark:commit",
    "job:complete",
];

/// Hold a job, and send each of `A_JOBS_SENDING` for it from code in the
/// context `code_in` gives for the job. The world, and the id of the job's
/// trace.
async fn send_everything_from(code_in: impl FnOnce(&HeldJob) -> Context) -> (World, String) {
    let w = world();
    let (_claims, job) = holding(&w).await;
    let own = trace_id(job.trace());
    let context = code_in(&job);

    job.start(None)
        .with_context(context.clone())
        .await
        .expect("sent");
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
async fn a_job_failed_or_cancelled_from_code_in_another_trace_is_settled_in_its_own() {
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
    let cancelled = held(&claims).await;
    let cancelled_in = trace_id(cancelled.trace());
    cancelled
        .cancel(None)
        .with_context(in_span('9'))
        .await
        .expect("sent");
    turn().await;

    assert_eq!(w.made_in("job:fail"), [Some(failed_in)]);
    assert_eq!(w.made_in("job:cancel"), [Some(cancelled_in)]);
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

    let failed = w.made_in("job:fail");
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

    assert_eq!(w.made_in("job:fail"), [Some(REPLY_TRACE.to_owned())]);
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

/// A `yield` job whose context is focused on an annotation names it on its
/// `job:start`, on its progress and the progress record that carries, and on
/// its settling (WORKER-CONTRACT L1, L2).
#[tokio::test(start_paused = true)]
async fn a_job_anchored_to_an_annotation_names_it_on_every_lifecycle_message_as_the_case_states() {
    says_what_the_case_states("anchored-job").await;
}

/// A job for a text says on its `job:start` that a text is what it yields, and
/// completes with what became of it.
#[tokio::test(start_paused = true)]
async fn a_job_for_a_text_says_so_as_it_starts_and_what_became_of_it_as_the_case_states() {
    says_what_the_case_states("text-job").await;
}

/// The case of protocol/conformance/worker/cases named `name`, read here and
/// run as its worker driver runs it: the job it hands out says on the wire
/// what the case states, from its `job:start` to its settling.
async fn says_what_the_case_states(name: &str) {
    let case = worker_case(name);
    // What the suite binds before a case begins.
    let mut names = Map::new();
    names.insert("r1".to_owned(), json!("res-1"));
    names.insert("client".to_owned(), json!("did:web:kb.example:users:u"));
    let w = world();
    let mut claims = None;
    let mut job = None;
    let mut expected = Vec::new();
    for step in case["steps"].as_array().expect("the case's steps") {
        if let Some(Value::Object(bindings)) = step.get("let") {
            for (name, value) in bindings {
                let value = resolved(&names, value);
                names.insert(name.clone(), value);
            }
        }
        // Only what the job reads is resolved: a frame's `correlationId` is
        // the one the wire carried, which the stand-in answers by itself.
        let with = &step["with"];
        match (step["driver"].as_str(), step["backend"].as_str()) {
            (Some("claim"), _) => {
                let accepts = serde_json::from_value(resolved(&names, &with["accepts"]));
                claims = Some(w.claims(accepts.expect("what the worker accepts")));
            }
            (_, Some("emit")) if with["channel"] == "job:claimed" => {
                w.offer(resolved(&names, &with["payload"]["response"]));
                job = Some(held(claims.as_ref().expect("claiming")).await);
            }
            (Some("start"), _) => {
                let holding = job.as_ref().expect("a job held");
                holding.start(None).await.expect("sent");
            }
            (Some("progress"), _) => {
                let percentage = with["percentage"].as_f64().expect("a percentage");
                let holding = job.as_ref().expect("a job held");
                holding
                    .progress(JobProgress::new(percentage))
                    .await
                    .expect("sent");
            }
            (Some("fail"), _) => {
                let class = serde_json::from_value(with["failureClass"].clone());
                let failure = JobFailure {
                    failure_class: Some(class.expect("a failure class")),
                    ..JobFailure::default()
                };
                let error = with["error"].as_str().expect("an error");
                let holding = job.take().expect("a job held");
                holding.fail(error, failure, None).await.expect("sent");
            }
            (Some("complete"), _) => {
                let result = serde_json::from_value(with["result"].clone());
                let Some(HeldJob::Yield(holding)) = job.take() else {
                    panic!("a yield job is held")
                };
                let result = result.expect("a yield job's result");
                holding.complete(result, None).await.expect("sent");
            }
            _ => {}
        }
        // What the job says is its payload: the body's other members, the
        // stream's `clientId` and a claim's `correlationId`, are bound as
        // the wire carries them, which no job decides.
        let body = &step["body"];
        if step["wire"] == "POST /bus/emit" && body["channel"] != "job:claim" {
            let channel = body["channel"].as_str().expect("a channel").to_owned();
            expected.push((channel, resolved(&names, &body["payload"])));
        }
    }
    let said = w.said();
    assert_eq!(said.len(), 3, "{said:?}");
    assert_eq!(said.len(), expected.len());
    for ((channel, payload), (stated, body)) in said.into_iter().zip(expected) {
        assert_eq!(channel, stated);
        match channel.as_str() {
            "job:start" => assert_eq!(
                serde_json::from_value::<JobStartCommand>(payload).expect("a start"),
                serde_json::from_value::<JobStartCommand>(body).expect("a start"),
            ),
            "job:report-progress" => assert_eq!(
                serde_json::from_value::<JobReportProgressCommand>(payload).expect("a report"),
                serde_json::from_value::<JobReportProgressCommand>(body).expect("a report"),
            ),
            "job:fail" => assert_eq!(
                serde_json::from_value::<JobFailCommand>(payload).expect("a failure"),
                serde_json::from_value::<JobFailCommand>(body).expect("a failure"),
            ),
            "job:complete" => assert_eq!(
                serde_json::from_value::<YieldJobCompleteCommand>(payload).expect("a completion"),
                serde_json::from_value::<YieldJobCompleteCommand>(body).expect("a completion"),
            ),
            other => panic!("{other} is said: {payload}"),
        }
    }
    if let Some(claims) = claims {
        claims.stop().await;
    }
}

/// What a protocol/conformance/worker/cases file does up to the job its
/// worker comes to hold, run as its worker driver runs it: the claims made,
/// the job they hand out, and the params the case's `claimed` step states
/// it was held with.
async fn held_as_the_case_states(w: &World, name: &str) -> (Claims, HeldJob, Value) {
    let case = worker_case(name);
    // What the suite binds before a case begins.
    let mut names = Map::new();
    names.insert("r1".to_owned(), json!("res-1"));
    names.insert("client".to_owned(), json!("did:web:kb.example:users:u"));
    let mut claims = None;
    let mut job = None;
    for step in case["steps"].as_array().expect("the case's steps") {
        if let Some(Value::Object(bindings)) = step.get("let") {
            for (name, value) in bindings {
                let value = resolved(&names, value);
                names.insert(name.clone(), value);
            }
        }
        let with = &step["with"];
        match (step["driver"].as_str(), step["backend"].as_str()) {
            (Some("claim"), _) => {
                let accepts = serde_json::from_value(resolved(&names, &with["accepts"]));
                claims = Some(w.claims(accepts.expect("what the worker accepts")));
            }
            (_, Some("emit")) if with["channel"] == "job:claimed" => {
                w.offer(resolved(&names, &with["payload"]["response"]));
                job = Some(held(claims.as_ref().expect("claiming")).await);
            }
            _ => {}
        }
        if let Some(claimed) = step.get("claimed") {
            return (
                claims.expect("claiming"),
                job.expect("a job held"),
                resolved(&names, &claimed["params"]),
            );
        }
    }
    panic!("{name} holds no job")
}

/// protocol/conformance/worker/cases/lifecycle.json, anchored-job.json and
/// text-job.json: a held job is described by its params as its verb's schema
/// reads them, `MarkJobParams` for a `mark` job and `YieldJobParams` for a
/// `yield` job, whatever it yields, without the resource the dispatcher adds
/// (WORKER-CONTRACT R3).
#[tokio::test(start_paused = true)]
async fn a_held_job_is_described_by_its_params_as_its_verbs_schema_reads_them_as_each_case_states()
{
    let mut yielded = Vec::new();
    for case in ["lifecycle", "anchored-job", "text-job"] {
        let w = world();
        let (claims, job, mut stated) = held_as_the_case_states(&w, case).await;
        let members = stated.as_object_mut().expect("the params stated");
        members
            .remove("resourceId")
            .expect("the resource the dispatcher adds");
        yielded.push(match &job {
            HeldJob::Mark(held) => {
                let params: MarkJobParams =
                    serde_json::from_value(stated).expect("a mark job's params");
                assert_eq!(held.description(), &params, "{case}");
                None
            }
            HeldJob::Yield(held) => {
                let params: YieldJobParams =
                    serde_json::from_value(stated).expect("a yield job's params");
                assert_eq!(held.description(), &params, "{case}");
                Some(match params {
                    YieldJobParams::GenerationJobParams(_) => JobYield::Resource,
                    YieldJobParams::AnchoredTextJobParams(_) => JobYield::AnchoredText,
                })
            }
        });
        job.fail("the case is read", JobFailure::default(), None)
            .await
            .expect("the failure is sent");
        claims.stop().await;
    }
    assert_eq!(
        yielded,
        [None, Some(JobYield::Resource), Some(JobYield::AnchoredText)]
    );
}
