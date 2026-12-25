//! Following a job (protocol/contract/JOBS.md § Following a job), through the two
//! methods that delegate one: `mark.delegate` and `yield_.delegate`. And a
//! client's end.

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
use xynolog::types::ConnectionState;
use xynolog::types::DelegationFailureCode;
use xynolog::types::Envelope;
use xynolog::types::FrameRefusal;
use xynolog::types::FrameRefusalReason;
use xynolog::types::{
    FailureClass, HighlightingJobParams, JobDeclinedReason, LinkingJobParams,
    MarkJobCompleteCommand, MarkJobDone, MarkJobResult, TaggingJobParams, YieldJobCompleteCommand,
    YieldJobResult,
};
use xynolog::types::{JobEvent, JobEventRefusedData};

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

/// A client whose `job:create` is answered with `job-1`.
fn world() -> (Arc<XynologClient>, FaultyTransport) {
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![]);
    transport.queue_reply("job:create", [Some(json!({ "jobId": "job-1" }))]);
    (client_over(&transport), transport)
}

/// Let what is ready run: replies are delivered and frames are read.
async fn settle() {
    tokio::time::sleep(Duration::from_millis(1)).await;
}

/// Everything a follower gives, on a task of its own.
fn collected<C: Send + 'static>(
    mut running: Delegation<C>,
) -> JoinHandle<Vec<Result<JobEvent<C>, DelegationFailure>>> {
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

fn highlighting(client: &XynologClient) -> Delegation<MarkJobCompleteCommand> {
    client
        .mark
        .delegate(&as_id("res-1"), HighlightingJobParams::new().into())
}

fn frame(job_id: &str, more: Value) -> Map<String, Value> {
    let mut frame = object(json!({
        "resourceId": "res-1",
        "jobId": job_id,
        "jobType": "mark",
    }));
    frame.extend(object(more));
    frame
}

fn say(client: &XynologClient, channel: &str, job_id: &str, more: Value) {
    client
        .bus()
        .emit(channel, frame(job_id, more), Envelope::default());
}

fn progress(percentage: f64) -> Value {
    json!({ "percentage": percentage, "progress": { "percentage": percentage } })
}

/// The queue's answer to an ask for the status of `job-1`, a `mark` job of
/// `res-1`: the job in the state `of`, with `more` of its members.
fn status(of: &str, more: Value) -> Option<Value> {
    status_of_a("mark", of, more)
}

/// `status`, of a job whose type is `verb`.
fn status_of_a(verb: &str, of: &str, more: Value) -> Option<Value> {
    let mut job = object(json!({
        "status": of,
        "metadata": {
            "id": "job-1",
            "type": verb,
            "userId": "did:web:example.org:users:alice",
            "created": "2026-10-01T00:00:00.000Z",
            "revision": 2,
            "retryCount": 0,
            "maxRetries": 1,
        },
        "params": { "resourceId": "res-1" },
    }));
    let (started, ended) = ("2026-10-01T00:00:01.000Z", "2026-10-01T00:00:05.000Z");
    job.extend(object(match of {
        "running" => json!({ "startedAt": started, "progress": {} }),
        // A job completed without a result is stored with an empty one.
        "complete" => json!({ "startedAt": started, "completedAt": ended, "result": {} }),
        "failed" | "cancelled" => json!({ "completedAt": ended }),
        other => panic!("no job here is {other}"),
    }));
    job.extend(object(more));
    Some(Value::Object(job))
}

fn asked(transport: &FaultyTransport, channel: &str) -> usize {
    transport
        .emitted()
        .iter()
        .filter(|frame| frame.bus_frame.channel == channel)
        .count()
}

fn kinds<C>(seen: &[Result<JobEvent<C>, DelegationFailure>]) -> Vec<String> {
    seen.iter()
        .map(|item| match item {
            Ok(JobEvent::Created { data: created }) => format!("created {}", created.job_id),
            Ok(JobEvent::Progress { data: progress }) => {
                format!("progress {}", progress.percentage)
            }
            Ok(JobEvent::Failed { .. }) => "failed".to_owned(),
            Ok(JobEvent::Refused {
                data:
                    JobEventRefusedData {
                        channel,
                        member,
                        reason,
                    },
            }) => format!("refused {channel} {member} {}", reason.as_str()),
            Ok(JobEvent::Complete { .. }) => "complete".to_owned(),
            Err(failure) => format!("error {}", failure.code().as_str()),
        })
        .collect()
}

#[tokio::test(start_paused = true)]
async fn a_job_reports_its_progress_and_ends_with_its_completion() {
    let (client, _transport) = world();
    let following = collected(highlighting(&client));
    settle().await;

    say(&client, "job:report-progress", "job-1", progress(25.0));
    // Another job's frames are nobody's here.
    say(&client, "job:report-progress", "job-2", progress(99.0));
    say(&client, "job:complete", "job-2", json!({}));
    say(&client, "job:report-progress", "job-1", progress(75.0));
    say(&client, "job:complete", "job-1", json!({}));

    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        ["created job-1", "progress 25", "progress 75", "complete"]
    );
}

#[tokio::test(start_paused = true)]
async fn awaited_a_job_gives_its_completion() {
    let (client, _transport) = world();
    let running = highlighting(&client);
    let following = tokio::spawn(running.into_future());
    settle().await;
    say(&client, "job:report-progress", "job-1", progress(50.0));
    say(&client, "job:complete", "job-1", json!({}));

    // The completion itself, and its verb's: nothing to tell from a job's
    // other events, or from another verb's completion.
    let done: MarkJobCompleteCommand = ended(following).await.expect("the job completes");
    assert_eq!(done.job_id, "job-1");
    assert_eq!(done.result, None);
}

/// What a `mark` job reports is its counts or a decline, and the completion's
/// type says so: each match below names every result there is, and a `yield`
/// job's resource is not among a `mark` job's.
#[tokio::test(start_paused = true)]
async fn awaited_a_job_gives_a_completion_whose_result_is_its_verbs() {
    let (client, _transport) = world();
    let following = tokio::spawn(highlighting(&client).into_future());
    settle().await;
    say(
        &client,
        "job:complete",
        "job-1",
        json!({ "result": { "declined": true, "reason": "no-text-layer" } }),
    );
    let done: MarkJobCompleteCommand = ended(following).await.expect("the job completes");
    let reason = match done.result {
        Some(MarkJobResult::JobDeclined(declined)) => Some(declined.reason),
        Some(MarkJobResult::MarkJobDone(_)) | None => None,
    };
    assert_eq!(reason, Some(JobDeclinedReason::NoTextLayer));

    let (client, _transport) = world();
    let following = tokio::spawn(
        client
            .yield_
            .delegate(generation(None), Some(5000))
            .into_future(),
    );
    settle().await;
    client.bus().emit(
        "job:complete",
        object(json!({
            "resourceId": "res-1", "jobId": "job-1", "jobType": "yield",
            "result": {
                "resourceId": "res-made", "resourceName": "Made", "truncated": true,
                "citations": 0, "citationsDropped": 0,
            },
        })),
        Envelope::default(),
    );
    let done: YieldJobCompleteCommand = ended(following).await.expect("the job completes");
    let made = match done.result {
        Some(YieldJobResult::YieldJobDone(made)) => Some((made.resource_id, made.truncated)),
        Some(YieldJobResult::JobDeclined(_)) | None => None,
    };
    assert_eq!(made, Some((as_id("res-made"), true)));
}

/// What a `yield` job reports it made.
fn made() -> Value {
    json!({
        "resourceId": "res-made", "resourceName": "Made", "truncated": false,
        "citations": 0, "citationsDropped": 0,
    })
}

/// A `job:complete` of the job that is another verb's is not this job's
/// completion. Nothing says the job failed, so the follower does not say so:
/// the knowledge base said something that is not the protocol's.
#[tokio::test(start_paused = true)]
async fn a_completion_frame_of_another_verb_ends_the_follower_and_not_as_a_failed_job() {
    for more in [
        json!({ "jobType": "yield" }),
        json!({ "jobType": "yield", "result": made() }),
    ] {
        let (client, _transport) = world();
        let following = collected(highlighting(&client));
        settle().await;
        say(&client, "job:report-progress", "job-1", progress(25.0));
        say(&client, "job:complete", "job-1", more);

        let seen = ended(following).await;
        assert_eq!(
            kinds(&seen),
            ["created job-1", "progress 25", "error error"]
        );
        let Some(Err(DelegationFailure::Transport(error))) = seen.last() else {
            panic!(
                "a transport error was expected, not {:?}",
                seen.last().map(|item| item.is_ok())
            );
        };
        assert_eq!(
            error.message,
            "A job:complete of job job-1 is not a completion of the verb that was delegated"
        );
    }

    // And a yield job's follower is given no mark job's completion.
    let (client, _transport) = world();
    let following = collected(client.yield_.delegate(generation(None), Some(5000)));
    settle().await;
    say(
        &client,
        "job:complete",
        "job-1",
        json!({ "result": { "found": 4, "persisted": 3 } }),
    );
    assert_eq!(
        kinds(&ended(following).await),
        ["created job-1", "error error"]
    );
}

/// A complete job does not type its result by verb. A completion learned from
/// its status is read as the verb's: the verb's own result reads, and a job of
/// another type, or with another verb's result, ends the follower as a frame
/// of another verb does.
#[tokio::test(start_paused = true)]
async fn a_completion_learned_from_the_status_is_read_as_the_verbs_or_ends_the_follower() {
    let learned = |verb: &'static str, result: Value| async move {
        let (client, transport) = world();
        transport.queue_reply(
            "job:status-requested",
            [status_of_a(verb, "complete", json!({ "result": result }))],
        );
        ended(collected(highlighting(&client))).await
    };

    let seen = learned("mark", json!({ "found": 4, "persisted": 3, "errors": 1 })).await;
    assert_eq!(kinds(&seen), ["created job-1", "complete"]);
    let Some(Ok(JobEvent::Complete { data: done })) = seen.last() else {
        panic!("a completion was expected");
    };
    assert_eq!(
        done.result,
        Some(MarkJobResult::MarkJobDone(MarkJobDone {
            errors: Some(1),
            ..MarkJobDone::new(4, 3)
        }))
    );
    let seen = learned("mark", json!({ "declined": true, "reason": "empty" })).await;
    assert_eq!(kinds(&seen), ["created job-1", "complete"]);

    for (why, verb, result) in [
        ("another verb's result", "mark", made()),
        ("another verb's type", "yield", json!({})),
        ("another verb's type and its result", "yield", made()),
    ] {
        let seen = learned(verb, result).await;
        assert_eq!(kinds(&seen), ["created job-1", "error error"], "{why}");
        let Some(Err(DelegationFailure::Transport(error))) = seen.last() else {
            panic!("{why}: a transport error was expected");
        };
        assert_eq!(
            error.message,
            "The status of job job-1 is not a completion of the verb that was delegated",
            "{why}"
        );
    }
}

#[tokio::test(start_paused = true)]
async fn awaited_a_mark_job_gives_its_counts_and_what_it_under_reported() {
    let (client, _transport) = world();
    let following = tokio::spawn(highlighting(&client).into_future());
    settle().await;
    say(
        &client,
        "job:complete",
        "job-1",
        json!({ "result": { "found": 7, "persisted": 5, "errors": 2, "underReportedPieces": 1 } }),
    );

    let done = ended(following).await.expect("the job completes");
    assert_eq!(
        done.result,
        Some(MarkJobResult::MarkJobDone(MarkJobDone {
            errors: Some(2),
            under_reported_pieces: Some(1),
            ..MarkJobDone::new(7, 5)
        }))
    );
}

#[tokio::test(start_paused = true)]
async fn a_delegated_job_is_created_with_the_parameters_it_was_given_its_motivation_among_them() {
    let (client, transport) = world();
    let sent = |transport: &FaultyTransport| {
        let created: Vec<Value> = transport
            .emitted()
            .iter()
            .filter(|frame| frame.bus_frame.channel == "job:create")
            .map(|frame| Value::Object(frame.bus_frame.payload.clone()))
            .collect();
        created.last().cloned().expect("a job:create was sent")
    };

    tokio::spawn(
        client
            .mark
            .delegate(
                &as_id("res-1"),
                LinkingJobParams {
                    include_descriptive_references: Some(true),
                    ..LinkingJobParams::new(vec!["Person".to_owned()])
                }
                .into(),
            )
            .into_future(),
    );
    settle().await;
    assert_eq!(
        sent(&transport),
        json!({ "jobType": "mark", "resourceId": "res-1", "params": {
            "motivation": "linking", "entityTypes": ["Person"], "includeDescriptiveReferences": true,
        } })
    );

    transport.queue_reply("job:create", [Some(json!({ "jobId": "job-2" }))]);
    tokio::spawn(
        client
            .mark
            .delegate(
                &as_id("res-2"),
                TaggingJobParams::new("irac", vec!["Issue".to_owned()]).into(),
            )
            .into_future(),
    );
    settle().await;
    assert_eq!(
        sent(&transport),
        json!({ "jobType": "mark", "resourceId": "res-2", "params": {
            "motivation": "tagging", "schemaId": "irac", "categories": ["Issue"],
        } })
    );
}

/// The id is what `job.cancel` names, so it is the first thing a follower
/// gives: the queue's answer to the job's creation, as it was sent.
#[tokio::test(start_paused = true)]
async fn a_job_is_named_before_anything_else_of_it_is_given() {
    let (client, _transport) = world();
    let following = collected(highlighting(&client));
    settle().await;
    say(&client, "job:complete", "job-1", json!({}));

    let seen = ended(following).await;
    let first = seen
        .first()
        .expect("an event")
        .as_ref()
        .expect("no failure");
    assert_eq!(
        serde_json::to_value(first).expect("an event is JSON"),
        json!({ "kind": "created", "data": { "jobId": "job-1" } })
    );
}

#[tokio::test(start_paused = true)]
async fn frames_that_arrive_before_the_jobs_id_is_known_are_kept() {
    // The reply that names the job is a second behind the job's own frames.
    let transport = FaultyTransport::new(
        BRIDGED_CHANNELS,
        vec![FaultAction::Delay(Duration::from_secs(1))],
    );
    transport.queue_reply("job:create", [Some(json!({ "jobId": "job-1" }))]);
    let client = client_over(&transport);
    let following = collected(highlighting(&client));
    settle().await;

    say(&client, "job:report-progress", "job-2", progress(10.0));
    say(&client, "job:report-progress", "job-1", progress(40.0));
    say(&client, "job:complete", "job-1", json!({}));

    let seen = ended(following).await;
    assert_eq!(kinds(&seen), ["created job-1", "progress 40", "complete"]);
}

/// What the client's own bus is given in place of a frame on `channel` its
/// reading refused for lacking `member`: it names no job.
fn refused(client: &XynologClient, channel: &str, member: &str, payload: Value) {
    client.bus().emit_refusal(FrameRefusal {
        channel: channel.to_owned(),
        member: member.to_owned(),
        reason: FrameRefusalReason::Lacks,
        payload: Some(payload),
        scope: None,
        correlation_id: None,
    });
}

#[tokio::test(start_paused = true)]
async fn a_refused_frame_of_the_lifecycle_is_reported_once_the_job_is_named_in_the_order_it_came() {
    // The reply that names the job is a second behind what comes of it.
    let transport = FaultyTransport::new(
        BRIDGED_CHANNELS,
        vec![FaultAction::Delay(Duration::from_secs(1))],
    );
    transport.queue_reply("job:create", [Some(json!({ "jobId": "job-1" }))]);
    let client = client_over(&transport);
    let following = collected(highlighting(&client));
    settle().await;

    refused(
        &client,
        "job:fail",
        "payload.error",
        json!({ "jobId": "job-1" }),
    );
    settle().await;
    say(&client, "job:report-progress", "job-1", progress(40.0));
    tokio::time::sleep(Duration::from_secs(2)).await;
    refused(
        &client,
        "job:report-progress",
        "payload.jobId",
        json!({ "percentage": 10 }),
    );
    say(&client, "job:complete", "job-1", json!({}));
    // Once the follower has ended, nothing more is reported.
    refused(
        &client,
        "job:complete",
        "payload.jobId",
        json!({ "jobType": "mark" }),
    );

    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        [
            "created job-1",
            "refused job:fail payload.error lacks",
            "progress 40",
            "refused job:report-progress payload.jobId lacks",
            "complete"
        ]
    );
    assert_eq!(
        serde_json::to_value(seen[1].as_ref().expect("no failure")).expect("an event is JSON"),
        json!({
            "kind": "refused",
            "data": { "channel": "job:fail", "member": "payload.error", "reason": "lacks" }
        })
    );
}

#[tokio::test(start_paused = true)]
async fn a_refused_frame_does_not_start_the_silence_again() {
    let (client, transport) = world();
    let _following = collected(highlighting(&client));
    settle().await;

    tokio::time::sleep(ClientTiming::default().job_silence - Duration::from_secs(1)).await;
    refused(
        &client,
        "job:complete",
        "payload.jobId",
        json!({ "resourceId": "res-1", "jobType": "mark" }),
    );
    tokio::time::sleep(Duration::from_secs(2)).await;
    assert_eq!(
        asked(&transport, "job:status-requested"),
        1,
        "the job's end was refused, so its status is asked for"
    );
}

#[tokio::test(start_paused = true)]
async fn a_refused_frame_does_not_start_a_stall_deadline_again() {
    let (client, _transport) = world();
    let started = Instant::now();
    let following = collected(client.yield_.delegate(generation(None), Some(5000)));
    settle().await;

    tokio::time::sleep(Duration::from_secs(3)).await;
    refused(
        &client,
        "job:report-progress",
        "payload.jobId",
        json!({ "resourceId": "res-1", "jobType": "yield", "percentage": 5.0 }),
    );

    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        [
            "created job-1",
            "refused job:report-progress payload.jobId lacks",
            "error job.stalled"
        ]
    );
    let took = started.elapsed();
    assert!(
        took >= Duration::from_secs(5) && took < Duration::from_secs(6),
        "five seconds after it was delegated, not {took:?}"
    );
}

#[tokio::test(start_paused = true)]
async fn a_silent_job_is_asked_for_its_status_until_its_status_is_an_end() {
    let (client, transport) = world();
    transport.queue_reply(
        "job:status-requested",
        [status("running", json!({})), status("complete", json!({}))],
    );
    let timing = ClientTiming::default();
    let started = Instant::now();
    let following = collected(highlighting(&client));

    tokio::time::sleep(timing.job_silence - Duration::from_millis(100)).await;
    assert_eq!(asked(&transport, "job:status-requested"), 0);

    let seen = ended(following).await;
    assert_eq!(kinds(&seen), ["created job-1", "complete"]);
    assert_eq!(asked(&transport, "job:status-requested"), 2);
    let took = started.elapsed();
    assert!(
        took >= timing.job_silence + timing.job_status_poll
            && took < timing.job_silence + timing.job_status_poll * 2,
        "the first ask comes after the silence and the second a poll later, not {took:?}"
    );
    match &seen[1] {
        // What the stream did not carry, from the status: which job it was,
        // and what it was about.
        Ok(JobEvent::Complete { data: complete }) => {
            assert_eq!(complete.job_id, "job-1");
            assert_eq!(complete.resource_id, "res-1");
            assert_eq!(complete.result, None);
        }
        other => panic!("a completion was expected, not {other:?}"),
    }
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

#[tokio::test(start_paused = true)]
async fn an_ask_that_fails_with_a_code_the_follow_rule_names_is_asked_again_at_the_next_poll() {
    let (client, transport) = world();
    refuse_the_first_asks(
        &transport,
        1,
        json!({ "code": "peer-unavailable", "message": "the queue is not connected yet" }),
    );
    transport.queue_reply("job:status-requested", [status("complete", json!({}))]);
    let started = Instant::now();
    let seen = ended(collected(highlighting(&client))).await;

    assert_eq!(kinds(&seen), ["created job-1", "complete"]);
    assert_eq!(asked(&transport, "job:status-requested"), 2);
    let took = started.elapsed();
    let timing = ClientTiming::default();
    let (silence, poll) = (timing.job_silence, timing.job_status_poll);
    assert!(
        took >= silence + poll && took < silence + poll * 2,
        "the failed ask is asked again a poll later, not {took:?}"
    );
}

#[tokio::test(start_paused = true)]
async fn an_ask_that_fails_with_any_other_code_ends_the_follower_with_it_and_not_the_job() {
    let (client, transport) = world();
    refuse_the_first_asks(
        &transport,
        1,
        json!({ "message": "no such job: its record was deleted" }),
    );
    let seen = ended(collected(highlighting(&client))).await;

    assert_eq!(kinds(&seen), ["created job-1", "error bus.rejected"]);
    let failure = seen[1]
        .as_ref()
        .expect_err("the follower ends with a failure");
    assert_eq!(
        failure.code(),
        DelegationFailureCode::BusRequest(BusRequestErrorCode::Rejected)
    );
    assert_eq!(asked(&transport, "job:status-requested"), 1);
    settle().await;
    assert_eq!(asked(&transport, "job:cancel-requested"), 0);
}

#[tokio::test(start_paused = true)]
async fn every_frame_of_the_job_starts_the_silence_again() {
    let (client, transport) = world();
    let _following = collected(highlighting(&client));
    settle().await;

    tokio::time::sleep(ClientTiming::default().job_silence - Duration::from_secs(1)).await;
    say(&client, "job:report-progress", "job-1", progress(10.0));
    tokio::time::sleep(ClientTiming::default().job_silence - Duration::from_secs(1)).await;
    assert_eq!(asked(&transport, "job:status-requested"), 0);
    tokio::time::sleep(Duration::from_secs(2)).await;
    assert_eq!(asked(&transport, "job:status-requested"), 1);
}

#[tokio::test(start_paused = true)]
async fn a_status_of_failed_ends_the_follower_as_a_failed_job() {
    let (client, transport) = world();
    transport.queue_reply(
        "job:status-requested",
        [status("failed", json!({ "error": "the worker gave up" }))],
    );
    let seen = ended(collected(highlighting(&client))).await;

    assert_eq!(kinds(&seen), ["created job-1", "error job.failed"]);
    match &seen[1] {
        Err(DelegationFailure::Job(failure)) => {
            assert_eq!(failure.message, "the worker gave up");
            assert_eq!(failure.job_id.as_deref(), Some("job-1"));
        }
        other => panic!("a job's failure was expected, not {other:?}"),
    }
}

#[tokio::test(start_paused = true)]
async fn a_failure_the_queue_will_retry_is_reported_and_followed_past() {
    let (client, transport) = world();
    let following = collected(highlighting(&client));
    settle().await;

    say(
        &client,
        "job:fail",
        "job-1",
        json!({ "error": "a blip", "willRetry": true }),
    );
    // The attempt that died is not asked about, however long the next takes.
    tokio::time::sleep(ClientTiming::default().job_silence * 3).await;
    assert_eq!(asked(&transport, "job:status-requested"), 0);

    say(&client, "job:report-progress", "job-1", progress(60.0));
    say(&client, "job:complete", "job-1", json!({}));
    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        ["created job-1", "failed", "progress 60", "complete"]
    );
}

/// What the dispatcher's `job:conclude` says of a job whose `outcome` it is,
/// beside what every frame of a job does.
fn concluded(outcome: &str, more: Value) -> Value {
    let mut said = object(json!({
        "outcome": outcome,
        "requester": "did:web:example.org:users:alice",
    }));
    said.extend(object(more));
    Value::Object(said)
}

/// The conclusion of a job whose worker went silent on its `attempt`.
fn swept(attempt: u64, will_retry: bool) -> Value {
    concluded(
        "failed",
        json!({
            "_userId": "did:web:example.org:services:dispatcher",
            "attempt": attempt,
            "error": "worker presumed dead",
            "failureClass": "transient",
            "willRetry": will_retry,
        }),
    )
}

#[tokio::test(start_paused = true)]
async fn a_cancellation_the_dispatcher_announces_ends_the_follower_of_its_job_alone() {
    let (client, transport) = world();
    let following = collected(highlighting(&client));
    settle().await;

    let cancelled = concluded(
        "cancelled",
        json!({ "cancelledBy": "did:web:example.org:users:alice" }),
    );
    say(&client, "job:conclude", "job-2", cancelled.clone());
    say(&client, "job:report-progress", "job-1", progress(10.0));
    say(&client, "job:conclude", "job-1", cancelled);

    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        ["created job-1", "progress 10", "error job.cancelled"]
    );
    match &seen[2] {
        // The error a status of `cancelled` gives.
        Err(DelegationFailure::Job(cancelled)) => {
            assert_eq!(cancelled.message, "The job was cancelled");
            assert_eq!(cancelled.job_id.as_deref(), Some("job-1"));
            assert_eq!(cancelled.failure_class, None);
        }
        other => panic!("a cancelled job was expected, not {other:?}"),
    }
    assert_eq!(asked(&transport, "job:status-requested"), 0);
}

/// A setback says what a `job:fail` names and nothing else, and a final one
/// ends the follower with its class.
#[tokio::test(start_paused = true)]
async fn the_conclusion_of_a_silent_workers_job_is_read_as_the_failure_it_stands_for() {
    let (client, transport) = world();
    let following = collected(highlighting(&client));
    settle().await;

    say(&client, "job:conclude", "job-1", swept(1, true));
    // The attempt that died is not asked about, however long the next takes.
    tokio::time::sleep(ClientTiming::default().job_silence * 3).await;
    assert_eq!(asked(&transport, "job:status-requested"), 0);
    say(&client, "job:conclude", "job-1", swept(2, false));

    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        ["created job-1", "failed", "error job.failed"]
    );
    assert_eq!(
        serde_json::to_value(seen[1].as_ref().expect("no failure")).expect("an event is JSON"),
        json!({
            "kind": "failed",
            "data": {
                "_userId": "did:web:example.org:services:dispatcher",
                "resourceId": "res-1",
                "jobId": "job-1",
                "jobType": "mark",
                "attempt": 1,
                "error": "worker presumed dead",
                "failureClass": "transient",
                "willRetry": true,
            }
        })
    );
    match &seen[2] {
        Err(DelegationFailure::Job(failure)) => {
            assert_eq!(failure.message, "worker presumed dead");
            assert_eq!(failure.job_id.as_deref(), Some("job-1"));
            assert_eq!(failure.failure_class, Some(FailureClass::Transient));
        }
        other => panic!("a job's failure was expected, not {other:?}"),
    }
    assert_eq!(asked(&transport, "job:status-requested"), 0);
}

#[tokio::test(start_paused = true)]
async fn a_swept_generations_stall_deadline_starts_again() {
    let (client, transport) = world();
    let started = Instant::now();
    let following = collected(client.yield_.delegate(generation(None), Some(5000)));
    settle().await;

    tokio::time::sleep(Duration::from_secs(3)).await;
    let mut setback = swept(1, true);
    setback["jobType"] = json!("yield");
    say(&client, "job:conclude", "job-1", setback);

    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        ["created job-1", "failed", "error job.stalled"]
    );
    let took = started.elapsed();
    assert!(
        took >= Duration::from_secs(8) && took < Duration::from_secs(9),
        "five seconds after the setback, not {took:?}"
    );
    assert_eq!(asked(&transport, "job:status-requested"), 0);
}

/// The four channels are heard as one: a conclusion held until the job is
/// named keeps its place among the job's other frames, and one that is
/// refused is reported in its own.
#[tokio::test(start_paused = true)]
async fn what_is_said_of_a_job_on_its_four_channels_is_given_in_the_order_it_was_said() {
    // The reply that names the job is a second behind what is said of it.
    let transport = FaultyTransport::new(
        BRIDGED_CHANNELS,
        vec![FaultAction::Delay(Duration::from_secs(1))],
    );
    transport.queue_reply("job:create", [Some(json!({ "jobId": "job-1" }))]);
    let client = client_over(&transport);
    let following = collected(highlighting(&client));
    settle().await;

    say(&client, "job:conclude", "job-1", swept(1, true));
    say(&client, "job:report-progress", "job-1", progress(40.0));
    refused(
        &client,
        "job:conclude",
        "payload.outcome",
        json!({ "jobId": "job-1" }),
    );
    say(
        &client,
        "job:fail",
        "job-1",
        json!({ "error": "a blip", "willRetry": true }),
    );
    say(&client, "job:report-progress", "job-1", progress(60.0));
    say(&client, "job:complete", "job-1", json!({}));

    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        [
            "created job-1",
            "failed",
            "progress 40",
            "refused job:conclude payload.outcome lacks",
            "failed",
            "progress 60",
            "complete"
        ]
    );
}

#[tokio::test(start_paused = true)]
async fn a_failure_that_is_final_ends_the_follower_and_one_that_does_not_say_is_final() {
    for said in [json!({ "willRetry": false }), json!({})] {
        let (client, _transport) = world();
        let following = collected(highlighting(&client));
        settle().await;
        let mut failure = object(json!({ "error": "the budget is spent" }));
        failure.extend(object(said));
        say(&client, "job:fail", "job-1", Value::Object(failure));

        let seen = ended(following).await;
        assert_eq!(kinds(&seen), ["created job-1", "error job.failed"]);
        assert_eq!(
            seen[1].as_ref().expect_err("a failure").to_string(),
            "the budget is spent"
        );
    }
}

#[tokio::test(start_paused = true)]
async fn a_reader_that_fell_behind_asks_at_once_for_what_it_missed() {
    let (client, transport) = world();
    transport.queue_reply("job:status-requested", [status("complete", json!({}))]);
    let started = Instant::now();
    let following = collected(highlighting(&client));
    settle().await;

    // More frames than a reader may fall behind by, before it reads any.
    for _ in 0..(xynolog::transport::STREAM_BACKLOG + 10) {
        say(&client, "job:report-progress", "job-2", progress(1.0));
    }
    let seen = ended(following).await;
    assert_eq!(kinds(&seen), ["created job-1", "complete"]);
    assert!(
        started.elapsed() < ClientTiming::default().job_silence,
        "it asks without waiting out the silence"
    );
}

fn generation(max_tokens: Option<u64>) -> xynolog::types::GenerationJobParams {
    let mut params = object(json!({
        "title": "A summary",
        "storageUri": "file://a-summary.md",
        "context": {
            "focus": { "kind": "resource", "resource": {
                "@context": "https://schema.org", "@id": "res-1", "name": "A resource",
                "representations": [{ "mediaType": "text/plain", "rel": "display" }]
            } },
            "graph": { "nodes": [], "edges": [] },
            "metadata": {}
        }
    }));
    if let Some(max_tokens) = max_tokens {
        params.insert("maxTokens".to_owned(), json!(max_tokens));
    }
    serde_json::from_value(Value::Object(params)).expect("generation params")
}

#[tokio::test(start_paused = true)]
async fn a_generation_that_says_nothing_is_cancelled_and_given_up_on() {
    let (client, transport) = world();
    let started = Instant::now();
    let following = collected(client.yield_.delegate(generation(None), Some(5000)));
    settle().await;

    // A frame of the job starts the wait again.
    tokio::time::sleep(Duration::from_secs(3)).await;
    client.bus().emit(
        "job:report-progress",
        object(json!({
            "resourceId": "res-1", "jobId": "job-1", "jobType": "yield",
            "percentage": 5.0, "progress": { "percentage": 5.0 }
        })),
        Envelope::default(),
    );

    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        ["created job-1", "progress 5", "error job.stalled"]
    );
    let took = started.elapsed();
    assert!(
        took >= Duration::from_secs(8) && took < Duration::from_secs(9),
        "five seconds after the last frame, not {took:?}"
    );
    match &seen[2] {
        Err(DelegationFailure::Job(stalled)) => {
            assert_eq!(stalled.job_id.as_deref(), Some("job-1"))
        }
        other => panic!("a stalled job was expected, not {other:?}"),
    }

    settle().await;
    let cancel = transport
        .emitted()
        .into_iter()
        .find(|frame| frame.bus_frame.channel == "job:cancel-requested")
        .expect("the cancellation was asked for");
    // The job that stalled, by its id: no other generation is touched.
    assert_eq!(
        cancel.bus_frame.payload,
        object(json!({ "jobId": "job-1" }))
    );
}

#[tokio::test(start_paused = true)]
async fn a_generation_that_stalls_before_its_job_is_known_has_nothing_to_cancel() {
    // The knowledge base never answers the job's creation.
    let transport =
        FaultyTransport::answering(BRIDGED_CHANNELS, vec![FaultAction::DropReply], |_, _| {
            Ok(None)
        });
    let client = client_over(&transport);

    let seen = ended(collected(
        client.yield_.delegate(generation(None), Some(5000)),
    ))
    .await;

    assert_eq!(kinds(&seen), ["error job.stalled"]);
    settle().await;
    assert_eq!(asked(&transport, "job:cancel-requested"), 0);
}

#[tokio::test(start_paused = true)]
async fn a_status_of_cancelled_ends_the_follower_as_a_cancelled_job() {
    let (client, transport) = world();
    transport.queue_reply("job:status-requested", [status("cancelled", json!({}))]);
    let seen = ended(collected(highlighting(&client))).await;

    assert_eq!(kinds(&seen), ["created job-1", "error job.cancelled"]);
    match &seen[1] {
        Err(DelegationFailure::Job(cancelled)) => {
            assert_eq!(cancelled.message, "The job was cancelled");
            assert_eq!(cancelled.job_id.as_deref(), Some("job-1"));
        }
        other => panic!("a cancelled job was expected, not {other:?}"),
    }
    // It is asked about once: a cancelled job is over.
    assert_eq!(asked(&transport, "job:status-requested"), 1);
}

#[tokio::test(start_paused = true)]
async fn a_generations_setback_starts_its_stall_deadline_again_and_is_followed_past() {
    let (client, transport) = world();
    let started = Instant::now();
    let following = collected(client.yield_.delegate(generation(None), Some(5000)));
    settle().await;

    // The attempt dies three seconds in, and the queue will try again.
    tokio::time::sleep(Duration::from_secs(3)).await;
    client.bus().emit(
        "job:fail",
        object(json!({
            "resourceId": "res-1", "jobId": "job-1", "jobType": "yield",
            "error": "a blip", "willRetry": true
        })),
        Envelope::default(),
    );

    // Past where the deadline would have fallen had the setback not been
    // heard: the next attempt has its whole deadline to say something, and
    // generation is not cancelled under it.
    tokio::time::sleep(Duration::from_secs(4)).await;
    assert_eq!(asked(&transport, "job:cancel-requested"), 0);
    assert_eq!(asked(&transport, "job:status-requested"), 0);

    let seen = ended(following).await;
    assert_eq!(
        kinds(&seen),
        ["created job-1", "failed", "error job.stalled"]
    );
    let took = started.elapsed();
    assert!(
        took >= Duration::from_secs(8) && took < Duration::from_secs(9),
        "five seconds after the setback, not {took:?}"
    );
}

#[tokio::test(start_paused = true)]
async fn a_generation_that_ends_in_time_is_not_cancelled() {
    let (client, transport) = world();
    let following = collected(client.yield_.delegate(generation(None), Some(5000)));
    settle().await;
    client.bus().emit(
        "job:complete",
        object(json!({ "resourceId": "res-1", "jobId": "job-1", "jobType": "yield" })),
        Envelope::default(),
    );
    let seen = ended(following).await;
    assert_eq!(kinds(&seen), ["created job-1", "complete"]);

    tokio::time::sleep(Duration::from_secs(60)).await;
    assert_eq!(asked(&transport, "job:cancel-requested"), 0);
}

#[tokio::test(start_paused = true)]
async fn a_generation_waits_as_long_as_its_length_allows_when_no_deadline_is_stated() {
    // Its status says it is running at every ask, and nothing else is heard.
    let transport =
        FaultyTransport::answering(BRIDGED_CHANNELS, vec![], |operation, _| match operation {
            "job:create" => Ok(Some(json!({ "jobId": "job-1" }))),
            "job:status-requested" => Ok(status_of_a("yield", "running", json!({}))),
            other => Err(format!("{other} is not answered here")),
        });
    let client = client_over(&transport);
    let started = Instant::now();
    let seen = ended(collected(
        client.yield_.delegate(generation(Some(4000)), None),
    ))
    .await;
    assert_eq!(
        kinds(&seen).last().map(String::as_str),
        Some("error job.stalled")
    );
    assert_eq!(started.elapsed().as_secs(), 300);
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
