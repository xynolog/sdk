//! A trace as the wire carries one (`TraceCarrier`), and as the context work
//! runs in: the trace a frame arrived in, which what is done for it
//! continues, and the active span's, which a transport puts on what it sends.
//! Each is read and written with whatever OpenTelemetry propagator the
//! process installed: with none installed, no trace context travels.

use crate::types::TraceCarrier;
use opentelemetry::context::FutureExt;
use opentelemetry::trace::TraceContextExt;
use opentelemetry::{Context, global};
use std::collections::HashMap;
use std::future::Future;

/// The W3C trace context a caller sent (`traceparent`, `tracestate`), as the
/// parent of what is done for it; the current context when it sent none, or
/// when the process installed no propagator.
pub fn continued(traceparent: Option<&str>, tracestate: Option<&str>) -> Context {
    let Some(traceparent) = traceparent else {
        return Context::current();
    };
    let mut carrier = HashMap::from([("traceparent".to_owned(), traceparent.to_owned())]);
    if let Some(state) = tracestate {
        carrier.insert("tracestate".to_owned(), state.to_owned());
    }
    global::get_text_map_propagator(|propagator| {
        propagator.extract_with_context(&Context::current(), &carrier)
    })
}

/// Run `work` in the trace a frame arrived in: what is done for it, and what
/// is sent in answer, belongs to the sender's trace.
pub async fn continuing<T>(trace: Option<&TraceCarrier>, work: impl Future<Output = T>) -> T {
    let context = continued(
        trace.map(|t| t.traceparent.as_str()),
        trace.and_then(|t| t.tracestate.as_deref()),
    );
    work.with_context(context).await
}

/// A trace of its own, begun for what arrived in none: a new trace and a new
/// span of it, sampled, as W3C's `traceparent` writes them.
pub(crate) fn begun() -> TraceCarrier {
    let (trace, span) = (uuid::Uuid::new_v4(), uuid::Uuid::new_v4());
    let span = span.simple().to_string();
    TraceCarrier {
        traceparent: format!("00-{}-{}-01", trace.simple(), &span[..16]),
        tracestate: None,
    }
}

/// The active span's W3C trace context, when a span is active: what a
/// transport puts on what it sends.
pub fn active_trace() -> Option<TraceCarrier> {
    let context = Context::current();
    if !context.span().span_context().is_valid() {
        return None;
    }
    let mut carrier: HashMap<String, String> = HashMap::new();
    global::get_text_map_propagator(|propagator| {
        propagator.inject_context(&context, &mut carrier);
    });
    Some(TraceCarrier {
        traceparent: carrier.remove("traceparent")?,
        tracestate: carrier.remove("tracestate").filter(|s| !s.is_empty()),
    })
}

/// The active span's trace id, when a span is active: what the bus log's
/// `trace=` field reads.
pub fn active_trace_id() -> Option<String> {
    let context = Context::current();
    let span = context.span();
    let span_context = span.span_context();
    span_context
        .is_valid()
        .then(|| span_context.trace_id().to_string())
}
