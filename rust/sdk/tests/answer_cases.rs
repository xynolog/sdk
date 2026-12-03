//! What a service's answer to one request of an operation sends is one table,
//! protocol/specs/src/bus/answer-cases.json, which every SDK runs: each case's
//! frame is read as its operation's request channel's (`heard`), handed to
//! `Bus::answer` with a handler that does what the case says, and what is
//! sent is what the case says.

use serde_json::{Map, Value, json};
use std::sync::Arc;
use tokio::sync::watch;
use xynolog::bus::{Bus, HandlerError, heard};
use xynolog::channels::{
    BrowseDirectoryRequested, BrowseResourceRequested, Channel, GatherLimitsRequested, Request,
};
use xynolog::client::ClientTiming;
use xynolog::errors::{BusRequestError, TransportError, TransportErrorCode};
use xynolog::event_bus::EventBus;
use xynolog::testing::FaultyTransport;
use xynolog::trace::active_trace;
use xynolog::transport::{
    BoxFuture, FailureListener, Failures, Frame, Frames, PendingReply, ResourceHold, Transport,
};
use xynolog::types::{BusFrame, CommandError, ConnectionState, Envelope, ResourceId, TraceCarrier};

fn table() -> Value {
    serde_json::from_str(include_str!("../specs/bus/answer-cases.json")).expect("the table is JSON")
}

/// The frame a case's transport carried, under `trace`.
fn carried(frame: &Value, trace: Option<TraceCarrier>) -> Frame {
    Frame {
        bus_frame: BusFrame {
            channel: frame["channel"].as_str().expect("a channel").to_owned(),
            payload: frame["payload"]
                .as_object()
                .cloned()
                .expect("a payload that is an object"),
            correlation_id: frame["correlationId"].as_str().map(str::to_owned),
            scope: None,
        },
        trace,
        stream_id: None,
    }
}

/// What was sent, as the table writes it: the channel, the correlation id
/// when there is one, and the payload.
fn written(frame: &Frame) -> Value {
    let mut sent = Map::new();
    sent.insert(
        "channel".to_owned(),
        Value::String(frame.bus_frame.channel.clone()),
    );
    if let Some(correlation_id) = &frame.bus_frame.correlation_id {
        sent.insert(
            "correlationId".to_owned(),
            Value::String(correlation_id.clone()),
        );
    }
    sent.insert(
        "payload".to_owned(),
        Value::Object(frame.bus_frame.payload.clone()),
    );
    Value::Object(sent)
}

/// An error of Rust's own, which is no `CommandError`, saying `message`.
#[derive(Debug)]
struct Raised(String);

impl std::fmt::Display for Raised {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.0)
    }
}

impl std::error::Error for Raised {}

/// What the case's handler does with the request it is handed, as `handled`
/// says; a case that says nothing is never handed one.
fn handling<R: Request>(
    why: &str,
    handled: Option<&Value>,
) -> Result<<R::Result as Channel>::Payload, HandlerError> {
    let handled = handled.unwrap_or_else(|| panic!("{why}: the handler was handed the request"));
    if let Some(answers) = handled.get("answers") {
        return Ok(serde_json::from_value(answers.clone())
            .unwrap_or_else(|error| panic!("{why}: the answer is the result's: {error}")));
    }
    if let Some(fails) = handled.get("fails") {
        let error: CommandError = serde_json::from_value(fails.clone())
            .unwrap_or_else(|error| panic!("{why}: the failure is a CommandError: {error}"));
        return Err(error.into());
    }
    let raised = handled["raises"]
        .as_str()
        .unwrap_or_else(|| panic!("{why}: a handler answers, fails or raises"));
    Err(Raised(raised.to_owned()).into())
}

async fn answered<R: Request>(case: &Value) {
    let why = case["why"].as_str().expect("why");
    let world = FaultyTransport::new(&[], vec![]);
    let bus = Bus::new(Arc::new(world.clone()), ClientTiming::default());
    let asked = match heard::<R>(Ok(carried(&case["frame"], None))) {
        Ok(asked) => asked,
        Err(error) => panic!("{why}: the frame is on the request channel: {error}"),
    };
    let handled = case.get("handled");
    bus.answer::<R, _>(asked, |_| async move { handling::<R>(why, handled) })
        .await
        .unwrap_or_else(|error| panic!("{why}: the answer is sent: {error}"));

    let sent: Vec<Value> = world.emitted().iter().map(written).collect();
    let sends = &case["sends"];
    let expected: Vec<Value> = if sends.is_null() {
        vec![]
    } else {
        vec![sends.clone()]
    };
    assert_eq!(sent, expected, "{why}");
}

#[tokio::test]
async fn every_case_of_the_table_sends_what_it_says() {
    let table = table();
    let cases = table["cases"].as_array().expect("cases");
    assert!(!cases.is_empty());
    for case in cases {
        match case["operation"].as_str().expect("an operation") {
            "gather:limits-requested" => answered::<GatherLimitsRequested>(case).await,
            "browse:directory-requested" => answered::<BrowseDirectoryRequested>(case).await,
            "browse:resource-requested" => answered::<BrowseResourceRequested>(case).await,
            other => panic!("{other}: a case of an operation this test does not read"),
        }
    }
}

#[tokio::test]
async fn the_handler_runs_and_its_answer_is_sent_in_the_trace_the_request_was_delivered_in() {
    let trace = TraceCarrier {
        traceparent: "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01".to_owned(),
        tracestate: None,
    };
    let world = FaultyTransport::new(&[], vec![]);
    let bus = Bus::new(Arc::new(world.clone()), ClientTiming::default());
    let frame = json!({
        "channel": GatherLimitsRequested::NAME,
        "correlationId": "c-1",
        "payload": {},
    });
    let asked = heard::<GatherLimitsRequested>(Ok(carried(&frame, Some(trace.clone()))))
        .expect("the frame is on the request channel");

    let answering = async move {
        bus.answer::<GatherLimitsRequested, _>(asked, |_| async {
            Err(CommandError {
                details: active_trace().map(|handled_in| handled_in.traceparent),
                ..CommandError::new("handled")
            }
            .into())
        })
        .await
    };
    // A service spawns its answers: the future is `Send`.
    tokio::spawn(answering)
        .await
        .expect("the answer runs")
        .expect("the answer is sent");

    let sent = world.emitted();
    assert_eq!(sent.len(), 1);
    assert_eq!(
        sent[0].bus_frame.payload["details"],
        Value::String(trace.traceparent.clone()),
        "the handler runs in the request's trace"
    );
    assert_eq!(sent[0].trace, Some(trace), "the answer is sent in it");
}

/// A transport whose every emit fails, over one that carries nothing.
struct Unsent(FaultyTransport);

impl Unsent {
    fn refusal(channel: &str) -> TransportError {
        TransportError::without_response(
            format!("{channel} is not sent"),
            TransportErrorCode::Error,
        )
    }
}

impl Transport for Unsent {
    fn base_url(&self) -> &str {
        self.0.base_url()
    }

    fn emit<'a>(
        &'a self,
        channel: &'a str,
        _payload: Map<String, Value>,
        _envelope: Envelope,
    ) -> BoxFuture<'a, Result<Option<u64>, TransportError>> {
        Box::pin(async move { Err(Unsent::refusal(channel)) })
    }

    fn frames(&self, channel: &str) -> Result<Frames, BusRequestError> {
        self.0.frames(channel)
    }

    fn is_subscribed(&self, channel: &str) -> bool {
        self.0.is_subscribed(channel)
    }

    fn subscribe_to_resource(&self, resource_id: &ResourceId) -> ResourceHold {
        self.0.subscribe_to_resource(resource_id)
    }

    fn state(&self) -> watch::Receiver<ConnectionState> {
        self.0.state()
    }

    fn failures(&self) -> Failures {
        self.0.failures()
    }

    fn tell_failures_to(&self, listener: FailureListener) {
        self.0.tell_failures_to(listener);
    }

    fn track_reply(&self, correlation_id: &str, reply_channels: &[&str]) -> PendingReply {
        self.0.track_reply(correlation_id, reply_channels)
    }

    fn bridge_into(&self, bus: Arc<EventBus>) {
        self.0.bridge_into(bus);
    }

    fn close(&self) -> BoxFuture<'_, ()> {
        self.0.close()
    }
}

#[tokio::test]
async fn an_answer_that_is_not_sent_fails_with_the_sends_error_a_refusals_included() {
    let bus = Bus::new(
        Arc::new(Unsent(FaultyTransport::new(&[], vec![]))),
        ClientTiming::default(),
    );
    let request = json!({
        "channel": GatherLimitsRequested::NAME,
        "correlationId": "c-1",
        "payload": {},
    });
    let asked = heard::<GatherLimitsRequested>(Ok(carried(&request, None))).expect("a request");
    let unsent = bus
        .answer::<GatherLimitsRequested, _>(asked, |_| async {
            Err(CommandError::new("handled").into())
        })
        .await
        .expect_err("the answer is not sent");
    assert_eq!(
        unsent.message,
        Unsent::refusal("gather:limits-failed").message
    );

    let refused = json!({
        "channel": BrowseResourceRequested::NAME,
        "correlationId": "c-1",
        "payload": {},
    });
    let asked = heard::<BrowseResourceRequested>(Ok(carried(&refused, None))).expect("a refusal");
    let unsent = bus
        .answer::<BrowseResourceRequested, _>(asked, |_| async {
            handling::<BrowseResourceRequested>("a refusal", None)
        })
        .await
        .expect_err("the refusal's answer is not sent");
    assert_eq!(
        unsent.message,
        Unsent::refusal("browse:resource-failed").message
    );
}
