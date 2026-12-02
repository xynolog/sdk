//! The transport in a process that installed a tracer and, in turn, no
//! propagator and one that writes no W3C trace context (baggage's): an emit
//! or an upload made in the trace a caller sent is a span of that trace, and
//! the gateway is sent that span's W3C `traceparent` and `tracestate` and no
//! other propagator's header; a frame is received in a span of the trace it
//! carries. Its own binary, because what a process installed is the
//! process's.

mod telemetry_gateway;

use opentelemetry::baggage::BaggageExt;
use opentelemetry::context::FutureExt;
use opentelemetry::{KeyValue, global};
use opentelemetry_sdk::propagation::BaggagePropagator;
use opentelemetry_sdk::trace::{InMemorySpanExporter, SdkTracerProvider};
use serde_json::json;
use telemetry_gateway::{Gateway, HEARD, SENT, an_upload, sparkle};
use xynolog::trace::{continued, written};
use xynolog::transport::{ContentTransport, Transport};
use xynolog::types::Envelope;
use xynolog_http_transport::content::HttpContentTransport;
use xynolog_http_transport::transport::HttpTransport;

const SENDER: &str = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01";
const SENDERS_TRACE: &str = "0af7651916cd43dd8448eb211c80319c";
const SENDERS_SPAN: &str = "b7ad6b7169203331";
const SENDERS_STATE: &str = "congo=t61rcWkgMzE";

#[tokio::test(flavor = "multi_thread")]
async fn a_trace_travels_as_w3c_trace_context_whatever_propagator_is_installed() {
    let gateway = Gateway::start().await;
    let transport = gateway.client().await;
    let spans = InMemorySpanExporter::default();
    global::set_tracer_provider(
        SdkTracerProvider::builder()
            .with_simple_exporter(spans.clone())
            .build(),
    );

    in_the_callers_trace(&gateway, &transport, &spans, "no propagator").await;
    global::set_text_map_propagator(BaggagePropagator::new());
    in_the_callers_trace(&gateway, &transport, &spans, "baggage's propagator").await;
}

/// An emit made in the trace a caller sent, among the caller's baggage, is a
/// child of the caller's span, and leaves with its own span's W3C trace
/// context, the caller's `tracestate` in it, and no `baggage` header; and so
/// does an upload. A frame
/// the caller sent is received in a child of the caller's span, and handed on
/// in that span's trace.
async fn in_the_callers_trace(
    gateway: &Gateway,
    transport: &HttpTransport,
    spans: &InMemorySpanExporter,
    installed: &str,
) {
    let callers =
        continued(Some(SENDER), Some(SENDERS_STATE)).with_baggage([KeyValue::new("tenant", "t-1")]);
    transport
        .emit(SENT, sparkle(), Envelope::default())
        .with_context(callers)
        .await
        .expect("the emit is accepted");

    let finished = spans.get_finished_spans().expect("the spans exported");
    let emitted = finished
        .iter()
        .rfind(|span| span.name == format!("bus.emit:{SENT}"))
        .expect("the emit's span");
    assert_eq!(
        emitted.span_context.trace_id().to_string(),
        SENDERS_TRACE,
        "with {installed}, the emit is in the caller's trace"
    );
    assert_eq!(
        emitted.parent_span_id.to_string(),
        SENDERS_SPAN,
        "with {installed}, the emit's span is a child of the caller's"
    );
    let left = written(&emitted.span_context);
    assert_eq!(
        left.tracestate.as_deref(),
        Some(SENDERS_STATE),
        "with {installed}, the emit's span holds the caller's tracestate"
    );
    assert_eq!(
        gateway.emitted("traceparent").last(),
        Some(&Some(left.traceparent)),
        "with {installed}, the emit carries its span's traceparent"
    );
    assert_eq!(
        gateway.emitted("tracestate").last(),
        Some(&left.tracestate),
        "with {installed}, the emit carries its span's tracestate"
    );
    assert_eq!(
        gateway.emitted("baggage").last(),
        Some(&None),
        "with {installed}, the emit carries no other propagator's header"
    );

    HttpContentTransport::new(transport)
        .put_binary(an_upload())
        .into_future()
        .with_context(
            continued(Some(SENDER), Some(SENDERS_STATE))
                .with_baggage([KeyValue::new("tenant", "t-1")]),
        )
        .await
        .expect("the upload is accepted");
    let finished = spans.get_finished_spans().expect("the spans exported");
    let put = finished
        .iter()
        .rfind(|span| span.name == "content.put")
        .expect("the upload's span");
    assert_eq!(
        put.parent_span_id.to_string(),
        SENDERS_SPAN,
        "with {installed}, the upload's span is a child of the caller's"
    );
    let put_left = written(&put.span_context);
    assert_eq!(
        gateway.uploaded("traceparent").last(),
        Some(&Some(put_left.traceparent)),
        "with {installed}, the upload carries its span's traceparent"
    );
    assert_eq!(
        gateway.uploaded("tracestate").last(),
        Some(&put_left.tracestate),
        "with {installed}, the upload carries its span's tracestate"
    );
    assert_eq!(
        gateway.uploaded("baggage").last(),
        Some(&None),
        "with {installed}, the upload carries no other propagator's header"
    );

    let heard = gateway
        .deliver(
            transport,
            Some(json!({ "traceparent": SENDER, "tracestate": SENDERS_STATE })),
        )
        .await;
    let finished = spans.get_finished_spans().expect("the spans exported");
    let received = finished
        .iter()
        .rfind(|span| span.name == format!("bus.recv:{HEARD}"))
        .expect("the frame's span");
    assert_eq!(
        received.parent_span_id.to_string(),
        SENDERS_SPAN,
        "with {installed}, the frame's span is a child of the caller's"
    );
    assert_eq!(
        heard.delivered.trace,
        Some(written(&received.span_context)),
        "with {installed}, the frame is handed on in its span's trace"
    );
    assert_eq!(
        heard.bridged.trace, heard.delivered.trace,
        "with {installed}, the client's own bus is given the frame's trace"
    );
}
