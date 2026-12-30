//! Following a job (protocol/contract/JOBS.md § Following a job), through the
//! methods that delegate one: `mark.delegate`, `yield_.delegate` and
//! `yield_.delegate_anchored_text`. And a client's end.

use serde_json::{Map, Value, json};
use std::future::IntoFuture;
use std::sync::Arc;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::time::Duration;
use tokio::task::JoinHandle;
use tokio::time::Instant;
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::client::{ClientTiming, XynologClient};
use xynolog::errors::{BusRequestErrorCode, DelegationFailure};
use xynolog::namespaces::Delegation;
use xynolog::prelude::*;
use xynolog::testing::as_id;
use xynolog::testing::{FaultAction, FaultyTransport, TestClientOptions, create_test_client};
use xynolog::types::{
    AnchoredTextJobParams, ConnectionState, DelegationFailureCode, DerivedTextMediaType, Envelope,
    FailureClass, FrameRefusal, FrameRefusalReason, GenerationJobParams, HighlightingJobParams,
    Job, LinkingJobParams,
};

fn object(value: Value) -> Map<String, Value> {
    value.as_object().cloned().expect("an object")
}

fn client_over(transport: &FaultyTransport) -> Arc<XynologClient> {
    create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client
}

/// The job `job_id` of `res-1` as the queue has it in the state `of` at
/// `revision`, with `more` of its members.
fn as_queued(job_id: &str, of: &str, revision: u64, more: Value) -> Value {
    let alice = "did:web:kb.example.org:users:alice";
    let mut job = object(json!({
        "status": of,
        "metadata": {
            "id": job_id,
            "type": "mark",
            "userId": alice,
            "created": "2026-10-01T00:00:00.000Z",
            "revision": revision,
            "retryCount": 0,
            "maxRetries": 1,
        },
        "params": { "resourceId": "res-1", "motivation": "highlighting" },
    }));
    let begun = json!({
        "attempt": 1, "holder": "did:web:kb.example.org:users:bob",
        "startedAt": "2026-10-01T00:00:01.000Z", "progress": {},
    });
    let ended = json!({ "completedAt": "2026-10-01T00:00:05.000Z" });
    for more in match of {
        "pending" => vec![],
        "running" => vec![begun, json!({ "heardAt": "2026-10-01T00:00:02.000Z" })],
        "complete" => vec![begun, ended],
        "failed" => vec![begun, ended, json!({ "error": "the model refused" })],
        "cancelled" => vec![
            ended,
            json!({ "cancelRequested": { "by": alice, "at": "2026-10-01T00:00:04.000Z" } }),
        ],
        other => panic!("no job here is {other}"),
    } {
        job.extend(object(more));
    }
    job.extend(object(more));
    Value::Object(job)
}

/// `job-1` as the queue has it.
fn job(of: &str, revision: u64) -> Value {
    as_queued("job-1", of, revision, json!({}))
}

/// A transport whose `job:create` is answered with `job-1`, and whose
/// `job:status-requested` with each of `statuses`.
fn answering(
    schedule: Vec<FaultAction>,
    statuses: impl IntoIterator<Item = Value>,
) -> FaultyTransport {
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, schedule);
    transport.queue_reply("job:create", [Some(job("pending", 1))]);
    transport.queue_reply("job:status-requested", statuses.into_iter().map(Some));
    transport
}

/// A client whose `job:create` is answered with `job-1`.
fn world() -> (Arc<XynologClient>, FaultyTransport) {
    let transport = answering(vec![], []);
    (client_over(&transport), transport)
}

/// Let what is ready run: replies are delivered and frames are read.
async fn settle() {
    tokio::time::sleep(Duration::from_millis(1)).await;
}

/// Everything a follower gives, on a task of its own.
fn collected(mut running: Delegation) -> JoinHandle<Vec<Result<Job, DelegationFailure>>> {
    tokio::spawn(async move {
        let mut seen = Vec::new();
        while let Some(item) = running.next().await {
            seen.push(item);
        }
        seen
    })
}

/// What a follower's task gives. A follower that never ends is a failure,
/// not a wait: an hour of the test's clock is longer than any of these takes.
async fn ended<T>(following: JoinHandle<T>) -> T {
    tokio::time::timeout(Duration::from_secs(3600), following)
        .await
        .expect("the follower ends")
        .expect("the follower ran")
}

fn highlighting(client: &XynologClient) -> Delegation {
    client
        .mark
        .delegate(&as_id("res-1"), HighlightingJobParams::new().into(), None)
}

/// Announce `job` as the queue has it.
fn announce(client: &XynologClient, job: Value) {
    client.bus().emit(
        "job:announce",
        object(json!({ "jobId": job["metadata"]["id"], "job": job })),
        Envelope::default(),
    );
}

/// A drop of the stream that is over at once.
fn reopen(transport: &FaultyTransport) {
    transport.set_state(ConnectionState::Reconnecting);
    transport.set_state(ConnectionState::Open);
}

/// What was sent on `channel`, in order.
fn sent(transport: &FaultyTransport, channel: &str) -> Vec<Value> {
    transport
        .emitted()
        .into_iter()
        .filter(|frame| frame.bus_frame.channel == channel)
        .map(|frame| Value::Object(frame.bus_frame.payload))
        .collect()
}

fn asked(transport: &FaultyTransport, channel: &str) -> usize {
    sent(transport, channel).len()
}

/// Each copy given, as its state and its revision, and each failure's code.
fn said(seen: &[Result<Job, DelegationFailure>]) -> Vec<String> {
    seen.iter()
        .map(|item| match item {
            Ok(job) => {
                let job = serde_json::to_value(job).expect("a job is JSON");
                format!(
                    "{} {}",
                    job["status"].as_str().expect("a state"),
                    job["metadata"]["revision"]
                )
            }
            Err(failure) => failure.code().as_str().to_owned(),
        })
        .collect()
}

#[tokio::test(start_paused = true)]
async fn a_follower_gives_the_job_at_each_change_and_ends_with_it() {
    let (client, _transport) = world();
    let following = collected(highlighting(&client));
    settle().await;
    let held = as_queued(
        "job-1",
        "running",
        3,
        json!({ "progress": { "percentage": 40 } }),
    );
    let result = json!({ "result": { "found": 3 }, "made": { "annotations": 2 } });
    announce(&client, job("running", 2));
    announce(&client, held.clone());
    announce(&client, as_queued("job-1", "complete", 4, result));
    // Once it has ended, nothing more is given.
    announce(&client, job("running", 5));

    let seen = ended(following).await;
    assert_eq!(
        said(&seen),
        ["pending 1", "running 2", "running 3", "complete 4"]
    );
    assert_eq!(
        serde_json::to_value(seen[2].as_ref().expect("no failure")).expect("a job is JSON"),
        held,
        "it is given as the queue announced it"
    );
}

#[tokio::test(start_paused = true)]
async fn awaited_a_delegation_gives_the_job_once_it_is_complete() {
    let (client, _transport) = world();
    let following = tokio::spawn(highlighting(&client).into_future());
    settle().await;
    announce(&client, job("running", 2));
    let done = json!({ "result": { "found": 3 }, "made": { "annotations": 2 } });
    let complete = as_queued("job-1", "complete", 3, done);
    announce(&client, complete.clone());

    let done = ended(following).await.expect("the job completed");
    assert_eq!(serde_json::to_value(done).expect("a job is JSON"), complete);
}

#[tokio::test(start_paused = true)]
async fn each_delegation_asks_for_a_job_of_its_own_and_of_whom_it_is_told() {
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![]);
    let client = client_over(&transport);
    let linking = || LinkingJobParams {
        include_descriptive_references: Some(true),
        ..LinkingJobParams::new(vec!["Person".to_owned()])
    };
    let bob = as_id("did:web:kb.example.org:users:bob");
    for asked_of in [None, None, Some(&bob)] {
        let delegation = client
            .mark
            .delegate(&as_id("res-1"), linking().into(), asked_of);
        tokio::spawn(delegation.into_future());
    }
    let reading = AnchoredTextJobParams::new(DerivedTextMediaType::ApplicationPdf);
    let delegation = client
        .yield_
        .delegate_anchored_text(&as_id("res-2"), reading, Some(&bob));
    tokio::spawn(delegation.into_future());
    let writing: GenerationJobParams = serde_json::from_value(generation()).expect("params");
    tokio::spawn(client.yield_.delegate(writing, None).into_future());
    settle().await;

    let mut created = sent(&transport, "job:create");
    let keys: Vec<Value> = created
        .iter_mut()
        .map(|payload| {
            let payload = payload.as_object_mut().expect("an object");
            payload.remove("key").expect("each names a key")
        })
        .collect();
    for (at, key) in keys.iter().enumerate() {
        assert!(!keys[..at].contains(key), "{key} is another's");
    }
    let linking = json!({ "jobType": "mark", "resourceId": "res-1", "params": {
        "motivation": "linking", "entityTypes": ["Person"], "includeDescriptiveReferences": true,
    } });
    assert_eq!(
        created,
        [
            json!({ "job": linking }),
            json!({ "job": linking }),
            json!({ "job": linking, "askedOf": bob }),
            json!({
                "job": {
                    "jobType": "yield", "resourceId": "res-2",
                    "params": { "yields": "anchored-text", "mediaType": "application/pdf" },
                },
                "askedOf": bob,
            }),
            json!({ "job": { "jobType": "yield", "params": generation() } }),
        ]
    );
}

/// The parameters of a generation from what is gathered of `res-1`.
fn generation() -> Value {
    json!({
        "yields": "resource",
        "title": "A summary",
        "storageUri": "file://a-summary.md",
        "context": {
            "focus": { "kind": "resource", "resource": {
                "@context": "https://schema.org", "@id": "res-1", "name": "A resource",
                "representations": [{ "mediaType": "text/plain", "checksum": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08", "rel": "display" }]
            } },
            "graph": { "nodes": [], "edges": [] },
            "metadata": {}
        }
    })
}

#[tokio::test(start_paused = true)]
async fn what_is_announced_before_the_reply_that_names_the_job_is_given_after_it() {
    // The reply that names the job is a second behind what is said of it.
    let transport = answering(vec![FaultAction::Delay(Duration::from_secs(1))], []);
    let client = client_over(&transport);
    let following = collected(highlighting(&client));
    settle().await;
    announce(&client, as_queued("job-2", "complete", 9, json!({})));
    announce(&client, job("running", 2));
    announce(&client, job("complete", 3));

    assert_eq!(
        said(&ended(following).await),
        ["pending 1", "running 2", "complete 3"]
    );
}

#[tokio::test(start_paused = true)]
async fn a_copy_no_later_than_the_last_and_one_of_another_job_are_not_given() {
    let (client, _transport) = world();
    let following = collected(highlighting(&client));
    settle().await;
    announce(&client, job("running", 3));
    announce(&client, job("running", 2));
    announce(&client, job("cancelled", 3));
    announce(&client, as_queued("job-2", "failed", 9, json!({})));
    announce(&client, job("complete", 4));

    assert_eq!(
        said(&ended(following).await),
        ["pending 1", "running 3", "complete 4"]
    );
}

#[tokio::test(start_paused = true)]
async fn a_job_that_failed_is_given_and_then_its_follower_fails_with_its_error() {
    let (client, _transport) = world();
    let following = collected(highlighting(&client));
    settle().await;
    let why = json!({ "error": "the worker gave up", "failureClass": "transient" });
    announce(&client, as_queued("job-1", "failed", 3, why));

    let seen = ended(following).await;
    assert_eq!(said(&seen), ["pending 1", "failed 3", "job.failed"]);
    match &seen[2] {
        Err(DelegationFailure::Job(failure)) => {
            assert_eq!(failure.message, "the worker gave up");
            assert_eq!(failure.job_id, "job-1");
            assert_eq!(failure.failure_class, Some(FailureClass::Transient));
        }
        other => panic!("a job's failure was expected, not {other:?}"),
    }
}

#[tokio::test(start_paused = true)]
async fn a_job_that_was_cancelled_is_given_and_then_its_follower_fails() {
    let (client, _transport) = world();
    let following = collected(highlighting(&client));
    settle().await;
    announce(&client, job("cancelled", 2));
    assert_eq!(
        said(&ended(following).await),
        ["pending 1", "cancelled 2", "job.cancelled"]
    );
}

#[tokio::test(start_paused = true)]
async fn an_attempt_that_failed_and_is_tried_again_is_no_end() {
    let (client, _transport) = world();
    let following = collected(highlighting(&client));
    settle().await;
    let over = json!({ "lastAttempt": {
        "attempt": 1, "holder": "did:web:kb.example.org:users:bob",
        "endedAt": "2026-10-01T00:00:20.000Z", "error": "busy", "failureClass": "transient",
    } });
    announce(&client, job("running", 2));
    announce(&client, as_queued("job-1", "pending", 3, over));
    announce(&client, job("running", 4));
    announce(&client, job("complete", 5));
    assert_eq!(
        said(&ended(following).await),
        [
            "pending 1",
            "running 2",
            "pending 3",
            "running 4",
            "complete 5"
        ]
    );
}

/// Whoever has a job may need days for it, and one that waits may wait as
/// long for somebody to take it.
#[tokio::test(start_paused = true)]
async fn a_follower_waits_for_as_long_as_its_job_does_and_asks_for_nothing() {
    let (client, transport) = world();
    let following = collected(highlighting(&client));
    let month = Duration::from_secs(30 * 24 * 3600);
    tokio::time::sleep(month).await;
    announce(&client, job("running", 2));
    tokio::time::sleep(month).await;
    let sent: Vec<String> = transport
        .emitted()
        .into_iter()
        .map(|frame| frame.bus_frame.channel)
        .collect();
    assert_eq!(sent, ["job:create"]);

    announce(&client, job("complete", 3));
    assert_eq!(
        said(&ended(following).await),
        ["pending 1", "running 2", "complete 3"]
    );
}

/// The client's own bus is given a refusal in place of an announcement that
/// lacks its job's id.
fn refuse_an_announcement(client: &XynologClient) {
    client.bus().emit_refusal(FrameRefusal {
        channel: "job:announce".to_owned(),
        member: "payload.jobId".to_owned(),
        reason: FrameRefusalReason::Lacks,
        payload: Some(json!({ "job": job("complete", 9) })),
        scope: None,
        correlation_id: None,
    });
}

#[tokio::test(start_paused = true)]
async fn a_refused_announcement_has_the_status_asked_for_once_the_job_is_named() {
    // Each reply takes a second.
    let transport = answering(
        vec![FaultAction::Delay(Duration::from_secs(1))],
        [job("running", 2), job("complete", 3)],
    );
    let client = client_over(&transport);
    let following = collected(highlighting(&client));
    settle().await;

    refuse_an_announcement(&client);
    refuse_an_announcement(&client);
    settle().await;
    assert_eq!(asked(&transport, "job:status-requested"), 0);
    tokio::time::sleep(Duration::from_secs(5)).await;
    assert_eq!(asked(&transport, "job:status-requested"), 1);

    refuse_an_announcement(&client);
    assert_eq!(
        said(&ended(following).await),
        ["pending 1", "running 2", "complete 3"]
    );
    assert_eq!(asked(&transport, "job:status-requested"), 2);
}

/// Have the gateway refuse the first `refused` asks for the job's status,
/// each with `failure`, the payload of the ask's failure channel.
fn refuse_the_first_asks(transport: &FaultyTransport, refused: usize, failure: Value) {
    let asks = Arc::new(AtomicUsize::new(0));
    transport.refuse_when(move |operation, _| {
        (operation == "job:status-requested" && asks.fetch_add(1, Ordering::SeqCst) < refused)
            .then(|| failure.clone())
    });
}

/// The queue's refusal of an ask for a job it does not have.
fn no_such_job() -> Value {
    json!({ "code": "not-found", "message": "no such job: its record was deleted" })
}

#[tokio::test(start_paused = true)]
async fn an_ask_that_fails_with_a_code_the_follow_rule_names_is_made_again_after_the_clients_wait()
{
    let wait = Duration::from_secs(17);
    let transport = answering(vec![], [job("complete", 3)]);
    let client = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming {
            job_ask_again: wait,
            ..ClientTiming::default()
        })
    })
    .client;
    refuse_the_first_asks(
        &transport,
        1,
        json!({ "code": "peer-unavailable", "message": "the queue is not connected yet" }),
    );
    let following = collected(highlighting(&client));
    settle().await;
    let failed = Instant::now();
    reopen(&transport);

    assert_eq!(said(&ended(following).await), ["pending 1", "complete 3"]);
    assert_eq!(asked(&transport, "job:status-requested"), 2);
    assert_eq!(failed.elapsed(), wait);
}

#[tokio::test(start_paused = true)]
async fn an_ask_that_fails_with_any_other_code_ends_the_follower_with_it_and_not_the_job() {
    let (client, transport) = world();
    refuse_the_first_asks(&transport, 1, no_such_job());
    let following = collected(highlighting(&client));
    settle().await;
    reopen(&transport);

    let seen = ended(following).await;
    let failure = seen[1]
        .as_ref()
        .expect_err("the follower ends with a failure");
    assert_eq!(
        failure.code(),
        DelegationFailureCode::BusRequest(BusRequestErrorCode::NotFound)
    );
    assert_eq!(asked(&transport, "job:status-requested"), 1);
    settle().await;
    assert_eq!(asked(&transport, "job:cancel-requested"), 0);
}

#[tokio::test(start_paused = true)]
async fn the_queue_letting_go_of_the_job_has_its_status_asked_for_which_ends_the_follower() {
    let (client, transport) = world();
    refuse_the_first_asks(&transport, 1, no_such_job());
    let following = collected(highlighting(&client));
    settle().await;
    let let_go = |job_id: &str| {
        let let_go = object(json!({ "jobId": job_id }));
        client
            .bus()
            .emit("job:announce", let_go, Envelope::default());
    };
    let_go("job-2");
    settle().await;
    assert_eq!(asked(&transport, "job:status-requested"), 0);
    let_go("job-1");
    assert_eq!(
        said(&ended(following).await),
        ["pending 1", "bus.not-found"]
    );
}

/// Announce more of another job than a reader may fall behind by, before it
/// reads any.
fn overrun(client: &XynologClient) {
    for _ in 0..(xynolog::transport::STREAM_BACKLOG + 10) {
        announce(client, as_queued("job-2", "running", 2, json!({})));
    }
}

#[tokio::test(start_paused = true)]
async fn a_reader_that_fell_behind_asks_at_once_for_what_it_missed() {
    let transport = answering(vec![], [job("complete", 3)]);
    let client = client_over(&transport);
    let following = collected(highlighting(&client));
    settle().await;

    let overran = Instant::now();
    overrun(&client);
    assert_eq!(said(&ended(following).await), ["pending 1", "complete 3"]);
    assert_eq!(overran.elapsed(), Duration::ZERO);
    assert_eq!(asked(&transport, "job:status-requested"), 1);
}

#[tokio::test(start_paused = true)]
async fn a_reader_that_fell_behind_before_the_job_was_named_asks_once_it_is() {
    // Each reply takes a second.
    let transport = answering(
        vec![FaultAction::Delay(Duration::from_secs(1))],
        [job("complete", 3)],
    );
    let client = client_over(&transport);
    let following = collected(highlighting(&client));
    settle().await;

    overrun(&client);
    settle().await;
    assert_eq!(asked(&transport, "job:status-requested"), 0);
    assert_eq!(said(&ended(following).await), ["pending 1", "complete 3"]);
    assert_eq!(asked(&transport, "job:status-requested"), 1);
}

/// A drop is noticed though it was over before the follower could see it,
/// when its stream was not open as it began as when it was: what was published
/// meanwhile never comes. A stream's first opening follows no drop.
#[tokio::test(start_paused = true)]
async fn a_drop_that_is_over_at_once_has_the_status_asked_for_and_the_first_opening_does_not() {
    for began in [ConnectionState::Open, ConnectionState::Connecting] {
        let transport = answering(vec![], [job("running", 2), job("complete", 3)]);
        let client = client_over(&transport);
        transport.set_state(began);
        let following = collected(highlighting(&client));
        settle().await;
        if began != ConnectionState::Open {
            assert_eq!(asked(&transport, "job:create"), 0);
            transport.set_state(ConnectionState::Open);
            settle().await;
        }
        assert_eq!(asked(&transport, "job:create"), 1);
        assert_eq!(asked(&transport, "job:status-requested"), 0, "{began:?}");

        reopen(&transport);
        settle().await;
        assert_eq!(
            sent(&transport, "job:status-requested"),
            [json!({ "jobId": "job-1" })],
            "{began:?}"
        );

        reopen(&transport);
        assert_eq!(
            said(&ended(following).await),
            ["pending 1", "running 2", "complete 3"],
            "{began:?}"
        );
    }
}

/// A follower dropped asks nothing more, whatever comes, and awaits no reply.
#[tokio::test(start_paused = true)]
async fn a_follower_dropped_asks_nothing_more_and_leaves_no_reply_awaited() {
    // The ask for the job's status is refused for now: the refusal is lost, or
    // it arrives and the follower waits to ask again.
    for (answered, awaited) in [(FaultAction::DropReply, 1), (FaultAction::Deliver, 0)] {
        let transport = answering(vec![FaultAction::Deliver, answered], []);
        refuse_the_first_asks(
            &transport,
            1,
            json!({ "code": "peer-unavailable", "message": "the queue is not connected yet" }),
        );
        let client = client_over(&transport);
        let mut following = highlighting(&client);
        assert!(matches!(
            following.next().await,
            Some(Ok(Job::JobPending(_)))
        ));
        reopen(&transport);
        // Read on, it asks, and has nothing to give.
        let read = tokio::time::timeout(Duration::from_millis(1), following.next()).await;
        assert!(read.is_err(), "nothing was to be given, not {read:?}");
        assert_eq!(asked(&transport, "job:status-requested"), 1);
        assert_eq!(transport.pending_replies().len(), awaited);

        drop(following);
        assert_eq!(transport.pending_replies(), Vec::<String>::new());
        reopen(&transport);
        tokio::time::sleep(Duration::from_secs(3600)).await;
        assert_eq!(asked(&transport, "job:status-requested"), 1);
        assert_eq!(asked(&transport, "job:cancel-requested"), 0);
    }
}

#[tokio::test]
async fn a_closed_client_delivers_nothing_and_refuses_what_is_asked_of_it() {
    let (client, _transport) = world();
    let mut signals = client.bus().frames("beckon:hover");
    client.close().await;
    client.close().await;

    assert_eq!(*client.state().borrow(), ConnectionState::Closed);
    assert!(client.bus().destroyed());
    assert_eq!(signals.next().await, None);

    client
        .beckon
        .hover(Some(&as_id("ann-1")))
        .expect("a closed client's signal is written, and published nowhere");
    let refusal = client
        .frame
        .add_entity_type("Person", None)
        .await
        .expect_err("a closed client asks nothing");
    assert_eq!(
        refusal.request_failure_code().map(|code| code.as_str()),
        Some("bus.closed")
    );
}
