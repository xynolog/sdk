//! A bus request over a transport that misbehaves on a schedule: what it
//! sends, when, and how it settles (protocol/contract/TRANSPORT-CONTRACT.md
//! § Requests).

use serde_json::{Map, Value, json};
use std::path::Path;
use std::time::Duration;
use xynolog::bus::{self, Operation, operation};
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::errors::{RequestFailure, TransportErrorCode};
use xynolog::testing::{FaultAction, FaultyTransport};
use xynolog::transport::{Frame, STREAM_BACKLOG, Transport};
use xynolog::types::BusFrame;
use xynolog::types::ConnectionState;

const WITHIN: Duration = Duration::from_secs(5);

fn read() -> &'static Operation {
    operation("browse:resource-requested").expect("a registry operation")
}

fn asking(resource: &str) -> Map<String, Value> {
    json!({ "resourceId": resource })
        .as_object()
        .cloned()
        .expect("an object")
}

fn faulty(schedule: Vec<FaultAction>) -> FaultyTransport {
    FaultyTransport::new(BRIDGED_CHANNELS, schedule)
}

fn code(outcome: Result<Option<Value>, RequestFailure>) -> &'static str {
    outcome.expect_err("the request fails").code().as_str()
}

#[tokio::test(start_paused = true)]
async fn a_request_resolves_with_its_replys_response() {
    let transport = faulty(vec![]);
    transport.queue_reply(read().request, [Some(json!({ "name": "r" })), None]);
    assert_eq!(
        bus::request(&transport, read(), asking("r1"), WITHIN).await,
        Ok(Some(json!({ "name": "r" })))
    );
    // A reply that carries no response resolves with none.
    assert_eq!(
        bus::request(&transport, read(), asking("r1"), WITHIN).await,
        Ok(None)
    );
    let log = transport.request_log();
    assert_eq!(log.len(), 2);
    assert!(log[0].correlation_id.is_some());
    assert_ne!(log[0].correlation_id, log[1].correlation_id);
    assert_eq!(log[0].payload, asking("r1"));
    assert!(transport.pending_replies().is_empty());
}

#[tokio::test(start_paused = true)]
async fn a_request_nobody_answers_times_out_and_is_tracked_no_more() {
    let transport = faulty(vec![FaultAction::DropReply]);
    transport.queue_reply(read().request, [None]);
    assert_eq!(
        code(bus::request(&transport, read(), asking("r1"), WITHIN).await),
        "bus.timeout"
    );
    assert!(transport.pending_replies().is_empty());
}

#[tokio::test(start_paused = true)]
async fn a_failure_reply_fails_under_the_code_its_own_code_becomes() {
    // The code the failure is read with, as errors/codes.json's `busRequest`
    // states it: a code CommandError lists is the member whose `wire` it is,
    // and a code none of CommandError's is read as absent.
    let codes: Value = serde_json::from_str(include_str!("../specs/errors/codes.json"))
        .expect("the codes are JSON");
    let vocabulary = &codes["busRequest"];
    let unrecognized = vocabulary["unrecognizedFailure"]
        .as_str()
        .expect("the code an unrecognized failure is read as");
    let mut cases: Vec<(Option<&str>, &str, Option<&str>)> = vocabulary["codes"]
        .as_array()
        .expect("the vocabulary's codes")
        .iter()
        .filter_map(|entry| {
            let wire = entry["wire"].as_str()?;
            Some((
                Some(wire),
                entry["code"].as_str().expect("a code"),
                Some(wire),
            ))
        })
        .collect();
    cases.push((Some("not-invented-yet"), unrecognized, None));
    cases.push((None, unrecognized, None));
    for (stated, expected, kept) in cases {
        let transport = faulty(vec![FaultAction::DropReply]);
        transport.queue_reply(read().request, [None]);
        let asked = tokio::spawn({
            let transport = transport.clone();
            async move { bus::request(&transport, read(), asking("r1"), WITHIN).await }
        });
        tokio::time::sleep(Duration::from_millis(1)).await;
        let correlation_id = transport.request_log()[0].correlation_id.clone();
        let mut payload = json!({ "message": "refused" })
            .as_object()
            .cloned()
            .expect("an object");
        if let Some(stated) = stated {
            payload.insert("code".to_owned(), json!(stated));
        }
        transport.deliver(Frame {
            bus_frame: BusFrame {
                channel: read().failure.to_owned(),
                payload: payload.clone(),
                correlation_id,
                scope: None,
            },
            trace: None,
            stream_id: None,
        });
        let error = asked.await.expect("the request ran").expect_err("it fails");
        assert_eq!(error.code().as_str(), expected);
        let RequestFailure::Bus(error) = error else {
            panic!("a failure reply is the request's own failure");
        };
        assert_eq!(error.message, "refused");
        payload.remove("code");
        if let Some(kept) = kept {
            payload.insert("code".to_owned(), json!(kept));
        }
        assert_eq!(error.failure, Some(payload));
    }
}

// A failure is held to its channel's schema as a result is: one with no
// words, or with a code that is no text, is not its channel's, and is refused
// as `error`, naming its first fault. It is given no words.
#[tokio::test(start_paused = true)]
async fn a_failure_reply_that_is_not_its_channels_is_refused_naming_its_fault() {
    for (payload, said) in [
        (json!({}), "it has no `message`"),
        (json!({ "code": "not-found" }), "it has no `message`"),
        (
            json!({ "message": "refused", "code": 7 }),
            "its `code` is malformed",
        ),
    ] {
        let transport = faulty(vec![FaultAction::DropReply]);
        transport.queue_reply(read().request, [None]);
        let asked = tokio::spawn({
            let transport = transport.clone();
            async move { bus::request(&transport, read(), asking("r1"), WITHIN).await }
        });
        tokio::time::sleep(Duration::from_millis(1)).await;
        let correlation_id = transport.request_log()[0].correlation_id.clone();
        transport.deliver(Frame {
            bus_frame: BusFrame {
                channel: read().failure.to_owned(),
                payload: payload.as_object().cloned().expect("an object"),
                correlation_id,
                scope: None,
            },
            trace: None,
            stream_id: None,
        });
        let error = asked.await.expect("the request ran").expect_err("it fails");
        let RequestFailure::Transport(refusal) = error else {
            panic!("a failure that is not its channel's is refused, not read: {error:?}");
        };
        assert_eq!(refusal.code, TransportErrorCode::Error);
        assert_eq!(
            refusal.message,
            format!(
                "a payload on {} is not that channel's: {said}",
                read().failure
            )
        );
        assert!(transport.pending_replies().is_empty());
    }
}

#[tokio::test(start_paused = true)]
async fn a_refused_emit_fails_the_request_as_the_transport_failed_it() {
    let transport = faulty(vec![FaultAction::RejectEmit]);
    let error = bus::request(&transport, read(), asking("r1"), WITHIN)
        .await
        .expect_err("the emit is refused");
    assert!(matches!(error, RequestFailure::Transport(_)), "{error:?}");
    assert!(transport.pending_replies().is_empty());
}

#[tokio::test(start_paused = true)]
async fn a_request_waits_for_the_stream_to_open_inside_its_own_deadline() {
    let transport = faulty(vec![]);
    transport.queue_reply(read().request, [None, None]);
    transport.set_state(ConnectionState::Connecting);
    let asked = tokio::spawn({
        let transport = transport.clone();
        async move { bus::request(&transport, read(), asking("r1"), WITHIN).await }
    });
    tokio::time::sleep(Duration::from_secs(1)).await;
    assert!(
        transport.request_log().is_empty(),
        "nothing is sent before the stream is open"
    );
    assert!(
        transport.pending_replies().is_empty(),
        "and nothing is tracked"
    );
    transport.set_state(ConnectionState::Open);
    assert_eq!(asked.await.expect("the request ran"), Ok(None));
    assert_eq!(transport.request_log().len(), 1);

    // A stream that never opens: the wait is the request's deadline.
    transport.set_state(ConnectionState::Reconnecting);
    assert_eq!(
        code(bus::request(&transport, read(), asking("r1"), WITHIN).await),
        "bus.timeout"
    );
    assert_eq!(transport.request_log().len(), 1, "it was never sent");
}

#[tokio::test(start_paused = true)]
async fn a_request_of_a_closed_bus_fails_at_once_and_sends_nothing() {
    let transport = faulty(vec![]);
    transport.close().await;
    let started = tokio::time::Instant::now();
    assert_eq!(
        code(bus::request(&transport, read(), asking("r1"), WITHIN).await),
        "bus.closed"
    );
    assert_eq!(started.elapsed(), Duration::ZERO);
    assert!(transport.request_log().is_empty());
}

#[tokio::test(start_paused = true)]
async fn a_bus_closed_while_a_request_waits_fails_it_as_closed() {
    let transport = faulty(vec![FaultAction::DropReply]);
    transport.queue_reply(read().request, [None]);
    let asked = tokio::spawn({
        let transport = transport.clone();
        async move { bus::request(&transport, read(), asking("r1"), WITHIN).await }
    });
    tokio::time::sleep(Duration::from_millis(1)).await;
    transport.close().await;
    assert_eq!(code(asked.await.expect("the request ran")), "bus.closed");
}

#[tokio::test(start_paused = true)]
async fn an_abandoned_request_is_tracked_no_more() {
    let transport = faulty(vec![FaultAction::DropReply]);
    transport.queue_reply(read().request, [None]);
    let asked = tokio::spawn({
        let transport = transport.clone();
        async move { bus::request(&transport, read(), asking("r1"), WITHIN).await }
    });
    tokio::time::sleep(Duration::from_millis(1)).await;
    assert_eq!(transport.pending_replies().len(), 1);
    asked.abort();
    let _ = asked.await;
    assert!(transport.pending_replies().is_empty());
    assert_eq!(transport.request_log().len(), 1, "what was sent stays sent");
}

/// A reply is not read off the stream its channel's other traffic rides. Here
/// the reply arrives and, before its request is next run, the reply's own
/// channel carries a burst larger than any reader's backlog: a request that
/// read the channel would find its reply evicted, and time out.
#[tokio::test(start_paused = true)]
async fn a_reply_buried_under_its_channels_traffic_is_still_delivered() {
    let transport = faulty(vec![FaultAction::DropReply]);
    transport.queue_reply(read().request, [None]);
    let asked = tokio::spawn({
        let transport = transport.clone();
        async move { bus::request(&transport, read(), asking("r1"), WITHIN).await }
    });
    tokio::time::sleep(Duration::from_millis(1)).await;
    let correlation_id = transport.request_log()[0].correlation_id.clone();
    let frame = |correlation_id: Option<String>, response: Value| Frame {
        bus_frame: BusFrame {
            channel: read().result.to_owned(),
            payload: json!({ "response": response })
                .as_object()
                .cloned()
                .expect("an object"),
            correlation_id,
            scope: None,
        },
        trace: None,
        stream_id: None,
    };
    transport.deliver(frame(correlation_id, json!("the reply")));
    for n in 0..(STREAM_BACKLOG * 3) {
        transport.deliver(frame(Some(format!("another-clients-{n}")), json!("not it")));
    }
    assert_eq!(
        asked.await.expect("the request ran"),
        Ok(Some(json!("the reply")))
    );
}

/// protocol/conformance/sdk/wire/job-cancel-outcomes.json, read here and run
/// as its wire driver runs it: a cancellation the dispatcher did not act on
/// resolves with `cancelled: false`, and one whose store failed, answered
/// with its message and no code, is rejected (errors/codes.json,
/// `busRequest`).
#[tokio::test(start_paused = true)]
async fn a_cancellation_resolves_as_it_was_answered_and_a_failure_with_no_code_is_rejected() {
    let path = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../../protocol/conformance/sdk/wire/job-cancel-outcomes.json");
    let text = std::fs::read_to_string(&path);
    let text = text.unwrap_or_else(|error| panic!("{}: {error}", path.display()));
    let case: Value = serde_json::from_str(&text).expect("the case is JSON");
    let transport = faulty(vec![FaultAction::DropReply]);
    let mut asked = None;
    let mut settled = 0;
    for step in case["steps"].as_array().expect("the case's steps") {
        let with = &step["with"];
        if step["driver"] == "request" {
            let name = with["operation"].as_str().expect("an operation");
            let operation = operation(name).expect("a registry operation");
            transport.queue_reply(operation.request, [None]);
            let payload = with["payload"].as_object().cloned().expect("a payload");
            let asking = transport.clone();
            asked = Some(tokio::spawn(async move {
                bus::request(&asking, operation, payload, WITHIN).await
            }));
            tokio::time::sleep(Duration::from_millis(1)).await;
        } else if step["backend"] == "emit" {
            let sent = transport.request_log();
            let correlation_id = sent.last().expect("a request sent").correlation_id.clone();
            transport.deliver(Frame {
                bus_frame: BusFrame {
                    channel: with["channel"].as_str().expect("a channel").to_owned(),
                    payload: with["payload"].as_object().cloned().expect("a payload"),
                    correlation_id,
                    scope: None,
                },
                trace: None,
                stream_id: None,
            });
        } else if step.get("settles").is_some() {
            let asked = asked.take().expect("a request is unsettled");
            let outcome = asked.await.expect("the request ran");
            match (step.get("returns"), step.get("fails")) {
                (Some(returns), None) => {
                    let response = outcome.expect("it resolves").expect("with a response");
                    assert_eq!(json!({ "response": response }), *returns);
                }
                (None, Some(fails)) => assert_eq!(code(outcome), fails["code"]),
                _ => panic!("a request settles by returning or failing"),
            }
            settled += 1;
        }
    }
    assert_eq!(settled, 2, "the case is read as it is written");
}
