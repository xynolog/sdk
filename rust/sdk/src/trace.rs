//! A trace as the wire carries one (`TraceCarrier`), and as the context work
//! runs in: the trace a frame arrived in, which what is done for it
//! continues, and the active span's, which a transport puts on what it sends.
//! Each is read and written as W3C trace context, as the wire carries it,
//! whatever OpenTelemetry propagator the process installed, or none.

use crate::types::TraceCarrier;
use opentelemetry::Context;
use opentelemetry::context::FutureExt;
use opentelemetry::trace::{SpanContext, SpanId, TraceContextExt, TraceFlags, TraceId, TraceState};
use std::future::Future;
use std::str::FromStr;

/// The W3C trace context a caller sent (`traceparent`, `tracestate`), read
/// as W3C writes it, as the parent of what is done for it; the current
/// context when it sent none, or one W3C does not read.
pub fn continued(traceparent: Option<&str>, tracestate: Option<&str>) -> Context {
    match traceparent.and_then(|traceparent| w3c(traceparent, tracestate)) {
        Some(sent) => Context::current().with_remote_span_context(sent),
        None => Context::current(),
    }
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
    match trace.and_then(|trace| w3c(&trace.traceparent, trace.tracestate.as_deref())) {
        Some(sent) => Context::new().with_remote_span_context(sent),
        None => Context::new(),
    }
}

/// The span context a W3C `traceparent` and `tracestate` write, when the
/// `traceparent` reads as one, as W3C Trace Context reads it: its version,
/// trace-id, parent-id and flags are lowercase hex of 2, 32, 16 and 2 digits;
/// version `ff` is none; a `00` has exactly those four fields, and a higher
/// version is read as `00` for them when what follows its flags begins with
/// `-`; an all-zero trace-id or parent-id is none. Of the flags, `sampled`
/// and `random` are kept and the rest dropped. A `tracestate` that does not
/// parse is discarded, and never affects the `traceparent`.
fn w3c(traceparent: &str, tracestate: Option<&str>) -> Option<SpanContext> {
    let fields: Vec<&str> = traceparent.split('-').collect();
    let [version, trace_id, span_id, flags, after_flags @ ..] = fields.as_slice() else {
        return None;
    };
    let version_read = match *version {
        "00" => after_flags.is_empty(),
        "ff" => false,
        higher => lower_hex(higher, 2),
    };
    let fields_read =
        version_read && lower_hex(trace_id, 32) && lower_hex(span_id, 16) && lower_hex(flags, 2);
    if !fields_read {
        return None;
    }
    let state = tracestate
        .and_then(|state| TraceState::from_str(state).ok())
        .unwrap_or_default();
    let sent = SpanContext::new(
        TraceId::from_hex(trace_id).ok()?,
        SpanId::from_hex(span_id).ok()?,
        TraceFlags::new(u8::from_str_radix(flags, 16).ok()?) & (TraceFlags::SAMPLED | RANDOM),
        true,
        state,
    );
    sent.is_valid().then_some(sent)
}

/// W3C's `random` trace flag, which `opentelemetry` names no constant for.
const RANDOM: TraceFlags = TraceFlags::new(0x02);

/// Whether `field` is `digits` lowercase hex digits, as W3C writes each field
/// of a `traceparent`.
fn lower_hex(field: &str, digits: usize) -> bool {
    let lower_hex_digit = |byte: &u8| matches!(byte, b'0'..=b'9' | b'a'..=b'f');
    field.len() == digits && field.as_bytes().iter().all(lower_hex_digit)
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
            span.trace_flags() & (TraceFlags::SAMPLED | RANDOM)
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

/// The active span's trace context, written as W3C writes it, when a span
/// is active: what a transport puts on what it sends.
pub fn active_trace() -> Option<TraceCarrier> {
    let context = Context::current();
    let span = context.span();
    let span_context = span.span_context();
    span_context.is_valid().then(|| written(span_context))
}

/// Whether a span is active, and is of the trace `trace` states: the same
/// trace id.
pub(crate) fn active_in(trace: &TraceCarrier) -> bool {
    let context = Context::current();
    let span = context.span();
    let active = span.span_context();
    let stated = w3c(&trace.traceparent, trace.tracestate.as_deref());
    active.is_valid() && stated.is_some_and(|stated| stated.trace_id() == active.trace_id())
}

#[cfg(test)]
mod tests {
    use super::*;

    const TRACE_ID: &str = "4bf92f3577b34da6a3ce929d0e0e4736";
    const PARENT_ID: &str = "00f067aa0ba902b7";

    fn carrier(traceparent: &str, tracestate: Option<&str>) -> TraceCarrier {
        TraceCarrier {
            traceparent: traceparent.to_owned(),
            tracestate: tracestate.map(str::to_owned),
        }
    }

    /// The span context a `traceparent` and `tracestate` read as, which is
    /// the same received as continued.
    fn read(traceparent: &str, tracestate: Option<&str>) -> SpanContext {
        let sent = carrier(traceparent, tracestate);
        let on_receipt = received(Some(&sent)).span().span_context().clone();
        let carried_on = continued(Some(traceparent), tracestate)
            .span()
            .span_context()
            .clone();
        assert_eq!(on_receipt, carried_on, "{traceparent} {tracestate:?}");
        on_receipt
    }

    #[test]
    fn a_version_00_traceparent_reads_as_its_trace_with_its_tracestate() {
        let traceparent = format!("00-{TRACE_ID}-{PARENT_ID}-01");
        let sent = read(&traceparent, Some("vendor=value"));
        assert!(sent.is_remote());
        assert_eq!(written(&sent), carrier(&traceparent, Some("vendor=value")));
    }

    #[test]
    fn of_the_flags_sampled_and_random_are_kept_and_the_rest_dropped() {
        fn flags_read(flags: &str) -> TraceFlags {
            let sent = read(&format!("00-{TRACE_ID}-{PARENT_ID}-{flags}"), None);
            assert!(sent.is_valid(), "{flags}");
            sent.trace_flags()
        }
        assert_eq!(flags_read("00"), TraceFlags::NOT_SAMPLED);
        assert_eq!(flags_read("01"), TraceFlags::SAMPLED);
        assert_eq!(flags_read("02"), RANDOM);
        assert_eq!(flags_read("03"), TraceFlags::SAMPLED | RANDOM);
        assert_eq!(flags_read("ff"), TraceFlags::SAMPLED | RANDOM);
        assert_eq!(flags_read("fc"), TraceFlags::NOT_SAMPLED);
    }

    #[test]
    fn a_tracestate_that_does_not_parse_is_discarded_and_the_traceparent_still_reads() {
        let traceparent = format!("00-{TRACE_ID}-{PARENT_ID}-01");
        for unparsed in ["vendor", "Vendor=value", "vendor=value,other"] {
            let sent = read(&traceparent, Some(unparsed));
            assert_eq!(written(&sent), carrier(&traceparent, None), "{unparsed}");
        }
    }

    #[test]
    fn a_higher_version_reads_as_00_for_its_first_four_fields() {
        let as_00 = carrier(
            &format!("00-{TRACE_ID}-{PARENT_ID}-01"),
            Some("vendor=value"),
        );
        for traceparent in [
            format!("01-{TRACE_ID}-{PARENT_ID}-01"),
            format!("cc-{TRACE_ID}-{PARENT_ID}-01-what-a-later-version-adds"),
            format!("fe-{TRACE_ID}-{PARENT_ID}-01-"),
        ] {
            let sent = read(&traceparent, Some("vendor=value"));
            assert_eq!(written(&sent), as_00, "{traceparent}");
        }
    }

    #[test]
    fn a_higher_version_whose_flags_are_followed_by_other_than_a_dash_is_no_trace() {
        for traceparent in [
            format!("01-{TRACE_ID}-{PARENT_ID}-01x"),
            format!("01-{TRACE_ID}-{PARENT_ID}-01.later"),
            format!("01-{TRACE_ID}-{PARENT_ID}"),
        ] {
            assert!(!read(&traceparent, None).is_valid(), "{traceparent}");
        }
    }

    #[test]
    fn version_ff_is_no_trace() {
        let traceparent = format!("ff-{TRACE_ID}-{PARENT_ID}-01");
        assert!(!read(&traceparent, None).is_valid());
    }

    #[test]
    fn a_version_00_traceparent_of_other_than_four_fields_is_no_trace() {
        for traceparent in [
            format!("00-{TRACE_ID}-{PARENT_ID}-01-"),
            format!("00-{TRACE_ID}-{PARENT_ID}-01-later"),
            format!("00-{TRACE_ID}-{PARENT_ID}"),
        ] {
            assert!(!read(&traceparent, None).is_valid(), "{traceparent}");
        }
    }

    #[test]
    fn an_all_zero_trace_id_or_parent_id_is_no_trace() {
        for traceparent in [
            format!("00-{}-{PARENT_ID}-01", "0".repeat(32)),
            format!("00-{TRACE_ID}-{}-01", "0".repeat(16)),
        ] {
            assert!(!read(&traceparent, None).is_valid(), "{traceparent}");
        }
    }

    #[test]
    fn a_field_of_other_than_its_count_of_lowercase_hex_digits_is_no_trace() {
        for traceparent in [
            format!("0A-{TRACE_ID}-{PARENT_ID}-01"),
            format!("0g-{TRACE_ID}-{PARENT_ID}-01"),
            format!("0-{TRACE_ID}-{PARENT_ID}-01"),
            format!("00-{}-{PARENT_ID}-01", TRACE_ID.to_uppercase()),
            format!("00-+{}-{PARENT_ID}-01", &TRACE_ID[1..]),
            format!("00-{}-{PARENT_ID}-01", &TRACE_ID[1..]),
            format!("00-{TRACE_ID}-{}-01", PARENT_ID.to_uppercase()),
            format!("00-{TRACE_ID}-+{}-01", &PARENT_ID[1..]),
            format!("00-{TRACE_ID}-{PARENT_ID}0-01"),
            format!("00-{TRACE_ID}-{PARENT_ID}-0A"),
            format!("00-{TRACE_ID}-{PARENT_ID}-+1"),
            format!("00-{TRACE_ID}-{PARENT_ID}-1"),
        ] {
            assert!(!read(&traceparent, None).is_valid(), "{traceparent}");
        }
    }
}
