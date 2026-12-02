//! A trace as the wire carries one (`TraceCarrier`), and as the context work
//! runs in: the trace a frame arrived in, which what is done for it
//! continues, and the active span's, which a transport puts on what it sends.
//! Each is read and written with whatever OpenTelemetry propagator the
//! process installed: with none installed, no trace context travels.

use crate::types::TraceCarrier;
use opentelemetry::context::FutureExt;
use opentelemetry::trace::{SpanContext, SpanId, TraceContextExt, TraceFlags, TraceId, TraceState};
use opentelemetry::{Context, global};
use std::collections::HashMap;
use std::future::Future;
use std::str::FromStr;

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

/// The parent of the span a frame is received in: the trace the frame
/// carried, read as W3C writes it (the wire carries W3C whatever propagator
/// the process installed), or no parent at all, never the active span, when
/// it carried none or one W3C does not read.
pub fn received(trace: Option<&TraceCarrier>) -> Context {
    match trace.and_then(w3c) {
        Some(sent) => Context::new().with_remote_span_context(sent),
        None => Context::new(),
    }
}

/// The span context a W3C `traceparent` and `tracestate` write, when they
/// read as one.
fn w3c(trace: &TraceCarrier) -> Option<SpanContext> {
    let [version, trace_id, span_id, flags] = trace
        .traceparent
        .split('-')
        .collect::<Vec<_>>()
        .try_into()
        .ok()?;
    if version != "00" || trace_id.len() != 32 || span_id.len() != 16 || flags.len() != 2 {
        return None;
    }
    let state = match &trace.tracestate {
        Some(state) => TraceState::from_str(state).ok()?,
        None => TraceState::default(),
    };
    let sent = SpanContext::new(
        TraceId::from_hex(trace_id).ok()?,
        SpanId::from_hex(span_id).ok()?,
        TraceFlags::new(u8::from_str_radix(flags, 16).ok()?),
        true,
        state,
    );
    sent.is_valid().then_some(sent)
}

/// `span` as W3C's `traceparent` and `tracestate` write it: the trace a
/// frame received in it is handed on in.
pub fn written(span: &SpanContext) -> TraceCarrier {
    let tracestate = span.trace_state().header();
    TraceCarrier {
        traceparent: format!(
            "00-{}-{}-{:02x}",
            span.trace_id(),
            span.span_id(),
            span.trace_flags() & TraceFlags::SAMPLED
        ),
        tracestate: (!tracestate.is_empty()).then_some(tracestate),
    }
}

/// A trace of its own, begun for what arrived in none and was received in
/// no span that recorded one: a new trace and a new span of it, their ids
/// drawn from the system's random source, unsampled (`-00`), since nothing
/// recorded it.
pub(crate) fn begun() -> TraceCarrier {
    let (trace, span) = (uuid::Uuid::new_v4(), uuid::Uuid::new_v4());
    let span = span.simple().to_string();
    TraceCarrier {
        traceparent: format!("00-{}-{}-00", trace.simple(), &span[..16]),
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
