//! What a service's answer to one request of an operation sends is one table,
//! protocol/specs/src/bus/answer-cases.json, which every SDK runs: each case's
//! frame is read as its operation's request channel's (`heard`), handed to
//! `Bus::answer` with a handler that does what the case says, and what is
//! sent is what the case says.

mod protocol;

use serde_json::{Map, Value};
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
use xynolog_protocol_data::{
    BusAnswerCasesBusFrame, BusAnswerCasesCasesItem, BusAnswerCasesHandled,
    BusAnswerCasesOperationName,
};

/// A frame as the table writes it, as the bus carries it.
fn bus_frame(frame: &BusAnswerCasesBusFrame) -> BusFrame {
    BusFrame {
        channel: frame.channel.clone(),
        payload: frame
            .payload
            .as_object()
            .cloned()
            .expect("a payload that is an object"),
        correlation_id: frame.correlation_id.clone(),
        scope: frame.scope.as_deref().map(|scope| {
            scope
                .parse()
                .unwrap_or_else(|refused| panic!("{scope} is no scope: {refused}"))
        }),
    }
}

/// The frame a case's transport carried, under `trace`.
fn carried(bus_frame: BusFrame, trace: Option<TraceCarrier>) -> Frame {
    Frame {
        bus_frame,
        trace,
        stream_id: None,
    }
}

/// A request's frame on `channel`, of the correlation id `c-1` and an empty
/// payload.
fn asking(channel: &str) -> BusFrame {
    BusFrame {
        channel: channel.to_owned(),
        payload: Map::new(),
        correlation_id: Some("c-1".to_owned()),
        scope: None,
    }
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
    handled: Option<&BusAnswerCasesHandled>,
) -> Result<<R::Result as Channel>::Payload, HandlerError> {
    match handled.unwrap_or_else(|| panic!("{why}: the handler was handed the request")) {
        BusAnswerCasesHandled::Answers(handled) => {
            Ok(serde_json::from_value(handled.answers.clone())
                .unwrap_or_else(|error| panic!("{why}: the answer is the result's: {error}")))
        }
        BusAnswerCasesHandled::Fails(handled) => {
            let error: CommandError = serde_json::from_value(handled.fails.clone())
                .unwrap_or_else(|error| panic!("{why}: the failure is a CommandError: {error}"));
            Err(error.into())
        }
        BusAnswerCasesHandled::Raises(handled) => Err(Raised(handled.raises.clone()).into()),
    }
}

async fn answered<R: Request>(case: &BusAnswerCasesCasesItem) {
    let why = case.why.as_str();
    let world = FaultyTransport::new(&[], vec![]);
    let bus = Bus::new(Arc::new(world.clone()), ClientTiming::default());
    let asked = match heard::<R>(Ok(carried(bus_frame(&case.frame), None))) {
        Ok(asked) => asked,
        Err(error) => panic!("{why}: the frame is on the request channel: {error}"),
    };
    let handled = case.handled.as_ref();
    bus.answer::<R, _>(asked, |_| async move { handling::<R>(why, handled) })
        .await
        .unwrap_or_else(|error| panic!("{why}: the answer is sent: {error}"));

    let sent: Vec<BusFrame> = world
        .emitted()
        .into_iter()
        .map(|frame| frame.bus_frame)
        .collect();
    let expected: Vec<BusFrame> = case.sends.iter().map(bus_frame).collect();
    assert_eq!(sent, expected, "{why}");
}

#[tokio::test]
async fn every_case_of_the_table_sends_what_it_says() {
    let table = xynolog_protocol_data::bus_answer_cases(&protocol::root())
        .expect("the table reads as its type");
    assert!(!table.cases.is_empty());
    for case in &table.cases {
        match case.operation {
            BusAnswerCasesOperationName::GatherLimitsRequested => {
                answered::<GatherLimitsRequested>(case).await
            }
            BusAnswerCasesOperationName::BrowseDirectoryRequested => {
                answered::<BrowseDirectoryRequested>(case).await
            }
            BusAnswerCasesOperationName::BrowseResourceRequested => {
                answered::<BrowseResourceRequested>(case).await
            }
            other => panic!(
                "{}: a case of an operation this test does not read",
                other.as_str()
            ),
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
    let asked = heard::<GatherLimitsRequested>(Ok(carried(
        asking(GatherLimitsRequested::NAME),
        Some(trace.clone()),
    )))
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
    let asked =
        heard::<GatherLimitsRequested>(Ok(carried(asking(GatherLimitsRequested::NAME), None)))
            .expect("a request");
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

    let asked =
        heard::<BrowseResourceRequested>(Ok(carried(asking(BrowseResourceRequested::NAME), None)))
            .expect("a refusal");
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
