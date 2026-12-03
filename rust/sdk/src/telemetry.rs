//! What every Xynolog transport marks a frame's arrival with, the wire's and
//! the test double's alike: the SDK telemetry table's names, the attributes a
//! span or a count of the bus carries, and the `bus.recv:{channel}` span
//! itself ([`bus_recv`]). The `xynolog-telemetry` crate reports the table's
//! other rows by the same names, under the same instrumentation scope.
//!
//! The tracer is taken from `opentelemetry::global` at each use, so a tracer
//! installed after a client opened is reported to all the same; with nothing
//! installed no span is recorded.

use crate::trace::{received, written};
use crate::types::TraceCarrier;
use opentelemetry::trace::{Span, SpanKind, Tracer};
use opentelemetry::{KeyValue, global};

/// The SDK telemetry table's names: each span's, each metric's and each
/// attribute key's, generated from protocol/specs/src/sdk-telemetry/telemetry.json.
pub mod table {
    include!("generated/telemetry_table.rs");
}

/// The instrumentation scope every span and count of a Xynolog transport is
/// made under.
pub const SCOPE: &str = "xynolog";

/// What a span or a count of the bus carries: the channel, and the scope
/// when there is one.
pub fn on_the_bus(channel: &str, scope: Option<&str>) -> Vec<KeyValue> {
    let mut attributes = vec![KeyValue::new(table::ATTR_BUS_CHANNEL, channel.to_owned())];
    if let Some(scope) = scope {
        attributes.push(KeyValue::new(table::ATTR_BUS_SCOPE, scope.to_owned()));
    }
    attributes
}

/// `bus.recv:{channel}`: a frame's arrival, in the trace it was sent under,
/// read as W3C writes it; a frame sent under none is received in a span of
/// no parent, never the active span's. Answers the trace that what is done
/// for the frame continues: the span's own, written as W3C writes it, when
/// it is recorded; else the one the frame came with, or none.
pub fn bus_recv(
    channel: &str,
    scope: Option<&str>,
    sent_under: Option<TraceCarrier>,
) -> Option<TraceCarrier> {
    let tracer = global::tracer(SCOPE);
    let mut span = tracer
        .span_builder(table::SPAN_BUS_RECV.replace(table::CHANNEL, channel))
        .with_kind(SpanKind::Consumer)
        .with_attributes(on_the_bus(channel, scope))
        .start_with_context(&tracer, &received(sent_under.as_ref()));
    let recorded = span.is_recording().then(|| written(span.span_context()));
    span.end();
    recorded.or(sent_under)
}
