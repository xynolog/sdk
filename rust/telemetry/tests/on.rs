//! A process that installed its own OpenTelemetry. Every row of the SDK
//! telemetry table (protocol/specs/src/sdk-telemetry/telemetry.json) is what one of
//! this crate's functions, or the SDK's `bus_recv`, records, of the row's kind and with its attributes,
//! and nothing else is recorded under a row's name: a row added to the table
//! with no function here fails this. It installs no propagator: a trace
//! travels as W3C trace context all the same. Its own binary, because what
//! a process installed is the process's.

use opentelemetry::global;
use opentelemetry::trace::{SpanId, SpanKind, TraceContextExt};
use opentelemetry_sdk::metrics::data::{AggregatedMetrics, MetricData};
use opentelemetry_sdk::metrics::{InMemoryMetricExporter, SdkMeterProvider};
use opentelemetry_sdk::trace::{InMemorySpanExporter, SdkTracerProvider, SpanData};
use xynolog::protocol_data;
use xynolog::telemetry::bus_recv;
use xynolog::testing::examples::assert_readme_shows;
use xynolog::trace::{active_trace, continued, continuing};
use xynolog::types::{
    SdkTelemetryTelemetry, ServiceTelemetryTelemetryMetricsItemInstrument,
    ServiceTelemetryTelemetrySpansItemKind, TraceCarrier,
};
use xynolog_telemetry::{
    bus_emit, content_get, content_get_anchored_text, content_get_annotations, content_get_graph,
    content_put, in_span_now,
};

/// The active span's trace id, when a span is active.
fn active_trace_id() -> Option<String> {
    let context = opentelemetry::Context::current();
    let span = context.span();
    let span_context = span.span_context();
    span_context
        .is_valid()
        .then(|| span_context.trace_id().to_string())
}

const SENDER: &str = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01";
const SENDERS_TRACE: &str = "0af7651916cd43dd8448eb211c80319c";
const SENDERS_SPAN: &str = "b7ad6b7169203331";
const SCOPE: &str = "res-1";

#[path = "../../sdk/tests/protocol/mod.rs"]
mod protocol;

fn table() -> SdkTelemetryTelemetry {
    protocol_data::sdk_telemetry_telemetry(&protocol::root())
        .expect("the SDK telemetry table reads as its type")
}

/// Whether `name` is the row named `pattern`'s: `{channel}` stands for any
/// channel.
fn named(pattern: &str, name: &str) -> bool {
    match pattern.strip_suffix("{channel}") {
        Some(prefix) => name.starts_with(prefix),
        None => name == pattern,
    }
}

/// `keys` against the attributes a row lists, each by its key and whether it
/// is carried every time: every attribute the row always carries, and none it
/// does not list.
fn held_to(listed: &[(&str, bool)], what: &str, keys: &[String]) {
    for (key, always) in listed {
        if *always {
            assert!(keys.iter().any(|k| k == key), "{what} carries no {key}");
        }
    }
    for key in keys {
        assert!(
            listed.iter().any(|(listed, _)| listed == key),
            "{what} carries {key}, which its row does not list"
        );
    }
}

fn keys(span: &SpanData) -> Vec<String> {
    span.attributes
        .iter()
        .map(|attribute| attribute.key.to_string())
        .collect()
}

#[tokio::test]
async fn every_row_of_the_sdk_telemetry_table_is_what_a_function_here_records() {
    let spans = InMemorySpanExporter::default();
    let metrics = InMemoryMetricExporter::default();
    let meter_provider = SdkMeterProvider::builder()
        .with_periodic_exporter(metrics.clone())
        .build();
    let tracer_provider = SdkTracerProvider::builder()
        .with_simple_exporter(spans.clone())
        .build();
    // <readme:install>
    // A tracer provider and a meter provider, as the process's: what this
    // crate, and so the transport, reports to.
    global::set_tracer_provider(tracer_provider);
    global::set_meter_provider(meter_provider.clone());
    // </readme:install>

    // Each function, with and without what its row lists as conditional.
    let leaving = bus_emit("beckon:sparkle", None, async { active_trace() })
        .await
        .expect("an emit runs in a span");
    bus_emit("mark:added", Some(SCOPE), async {}).await;
    let handed_on = bus_recv(
        "beckon:focus",
        None,
        Some(TraceCarrier {
            traceparent: SENDER.to_owned(),
            tracestate: None,
        }),
    )
    .expect("a frame's trace is handed on");
    // A frame sent under no trace is received in a span of no parent, though
    // a span is active as it arrives, and is handed on in that span's trace.
    let untraced = {
        let _within = continued(Some(SENDER), None).attach();
        bus_recv("mark:added", Some(SCOPE), None).expect("a recorded span's trace")
    };
    let upload = async { "res-2" };
    // <readme:row>
    // The span's name, its kind and its attributes are the table's.
    let created = content_put("image/png", Some(256), upload).await;
    // </readme:row>
    assert_eq!(created, "res-2");
    content_get(SCOPE, false, async {}).await;
    content_get(SCOPE, true, async {}).await;
    content_get_graph(SCOPE, async {}).await;
    content_get_annotations(SCOPE, async {}).await;
    content_get_anchored_text(SCOPE, async {}).await;

    let table = table();
    let finished = spans.get_finished_spans().expect("the spans exported");
    for row in &table.spans {
        let name = &row.name;
        let of_row: Vec<&SpanData> = finished
            .iter()
            .filter(|span| named(name, &span.name))
            .collect();
        assert!(!of_row.is_empty(), "no function here records {name}");
        let kind = match row.kind {
            ServiceTelemetryTelemetrySpansItemKind::Producer => SpanKind::Producer,
            ServiceTelemetryTelemetrySpansItemKind::Consumer => SpanKind::Consumer,
            ServiceTelemetryTelemetrySpansItemKind::Client => SpanKind::Client,
            other => panic!(
                "{name} is of kind {}, which no function here records",
                other.as_str()
            ),
        };
        let listed: Vec<(&str, bool)> = row
            .attributes
            .iter()
            .map(|attribute| (attribute.key.as_str(), attribute.only.is_none()))
            .collect();
        for span in of_row {
            assert_eq!(span.span_kind, kind, "{}", span.name);
            held_to(&listed, &span.name, &keys(span));
        }
    }
    for span in &finished {
        assert!(
            table.spans.iter().any(|row| named(&row.name, &span.name)),
            "{} is no row of the table",
            span.name
        );
    }

    meter_provider.force_flush().expect("the metrics exported");
    let exported = metrics.get_finished_metrics().expect("the metrics");
    let latest = exported.last().expect("an export");
    let counted: Vec<_> = latest
        .scope_metrics()
        .flat_map(|scope| scope.metrics())
        .collect();
    for row in &table.metrics {
        let name = row.name.as_str();
        assert_eq!(
            row.instrument,
            ServiceTelemetryTelemetryMetricsItemInstrument::Counter,
            "{name}"
        );
        let listed: Vec<(&str, bool)> = row
            .attributes
            .iter()
            .map(|attribute| (attribute.key.as_str(), attribute.only.is_none()))
            .collect();
        let of_row: Vec<_> = counted
            .iter()
            .filter(|metric| metric.name() == name)
            .collect();
        assert_eq!(of_row.len(), 1, "one {name} stream");
        let AggregatedMetrics::U64(MetricData::Sum(sum)) = of_row[0].data() else {
            panic!("{name} is not a count: {:?}", of_row[0].data());
        };
        assert!(sum.is_monotonic(), "{name}");
        // One emit on each of two channels: two points, of one each.
        let points: Vec<_> = sum.data_points().collect();
        assert_eq!(points.len(), 2, "{name}");
        for point in points {
            assert_eq!(point.value(), 1, "{name}");
            let keys: Vec<String> = point.attributes().map(|a| a.key.to_string()).collect();
            held_to(&listed, name, &keys);
        }
    }
    for metric in &counted {
        assert!(
            table.metrics.iter().any(|row| row.name == metric.name()),
            "{} is no row of the table",
            metric.name()
        );
    }

    // An emit leaves under its own span's trace.
    let emitted = finished
        .iter()
        .find(|span| span.name == "bus.emit:beckon:sparkle")
        .expect("the emit's span");
    assert_eq!(
        leaving.traceparent,
        format!(
            "00-{}-{}-01",
            emitted.span_context.trace_id(),
            emitted.span_context.span_id()
        )
    );

    // A frame's span continues its sender's trace, and is what is handed on.
    let received = finished
        .iter()
        .find(|span| span.name == "bus.recv:beckon:focus")
        .expect("the frame's span");
    assert_eq!(received.span_context.trace_id().to_string(), SENDERS_TRACE);
    assert_eq!(received.parent_span_id.to_string(), SENDERS_SPAN);
    assert_eq!(
        handed_on.traceparent,
        format!("00-{SENDERS_TRACE}-{}-01", received.span_context.span_id())
    );

    let rooted = finished
        .iter()
        .find(|span| span.name == "bus.recv:mark:added")
        .expect("the untraced frame's span");
    assert_eq!(rooted.parent_span_id, SpanId::INVALID, "a root");
    assert_ne!(rooted.span_context.trace_id().to_string(), SENDERS_TRACE);
    assert_eq!(
        untraced.traceparent,
        format!(
            "00-{}-{}-01",
            rooted.span_context.trace_id(),
            rooted.span_context.span_id()
        )
    );

    // What is done for a frame, or for a caller, is in the trace it came in.
    let sent_under = TraceCarrier {
        traceparent: SENDER.to_owned(),
        tracestate: None,
    };
    assert_eq!(
        continuing(Some(&sent_under), async { active_trace_id() }).await,
        Some(SENDERS_TRACE.to_owned())
    );
    let caller = continued(Some(SENDER), None);
    assert_eq!(
        caller.span().span_context().span_id().to_string(),
        SENDERS_SPAN
    );
    let within = in_span_now(
        "a service's own".to_owned(),
        SpanKind::Server,
        Vec::new(),
        &caller,
        active_trace_id,
    );
    assert_eq!(within, Some(SENDERS_TRACE.to_owned()));
    // With no propagator installed, the span is a child of the caller's.
    let finished = spans.get_finished_spans().expect("the spans exported");
    let services = finished
        .iter()
        .find(|span| span.name == "a service's own")
        .expect("the service's span");
    assert_eq!(services.span_context.trace_id().to_string(), SENDERS_TRACE);
    assert_eq!(services.parent_span_id.to_string(), SENDERS_SPAN);
}

#[test]
fn the_readmes_examples_are_this_files() {
    assert_readme_shows(include_str!("../README.md"), &[include_str!("on.rs")])
        .expect("the README shows what runs here");
}
