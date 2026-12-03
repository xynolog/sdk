//! A process that installed no OpenTelemetry: the work is done, nothing is
//! recorded, and a trace that came in, with a frame or from a caller, travels
//! on as it came, read and written as W3C trace context. Its own binary,
//! because what a process installed is the process's.

use opentelemetry::trace::TraceContextExt;
use xynolog::telemetry::bus_recv;
use xynolog::trace::{active_trace, continued, continuing};
use xynolog::types::TraceCarrier;
use xynolog_telemetry::{
    bus_emit, content_get, content_get_anchored_text, content_get_annotations, content_get_graph,
    content_put,
};

const SENDER: &str = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01";
const SENDERS_SPAN: &str = "b7ad6b7169203331";
const SENDERS_STATE: &str = "congo=t61rcWkgMzE";

#[tokio::test]
async fn with_nothing_installed_the_work_is_done_and_only_a_trace_that_came_in_travels() {
    let sent_under = TraceCarrier {
        traceparent: SENDER.to_owned(),
        tracestate: Some(SENDERS_STATE.to_owned()),
    };

    assert_eq!(
        bus_emit("beckon:sparkle", None, async { active_trace() }).await,
        None
    );
    assert_eq!(
        content_put("image/png", Some(3), async { active_trace() }).await,
        None
    );
    assert_eq!(content_get("res-1", true, async { 7 }).await, 7);
    assert_eq!(content_get_graph("res-1", async { 7 }).await, 7);
    assert_eq!(content_get_annotations("res-1", async { 7 }).await, 7);
    assert_eq!(content_get_anchored_text("res-1", async { 7 }).await, 7);

    // A frame's own trace is handed on as it came, and is not a span here.
    assert_eq!(
        bus_recv("beckon:focus", None, Some(sent_under.clone())),
        Some(sent_under.clone())
    );
    assert_eq!(bus_recv("beckon:focus", None, None), None);

    // What is done for a caller or a frame is in the trace it came in, read
    // as W3C writes it with no propagator installed, and what is sent from
    // it, an emit's too, carries that trace as it came.
    let caller = continued(Some(SENDER), Some(SENDERS_STATE));
    assert_eq!(
        caller.span().span_context().span_id().to_string(),
        SENDERS_SPAN
    );
    assert_eq!(
        continuing(Some(&sent_under), async { active_trace() }).await,
        Some(sent_under.clone())
    );
    assert_eq!(
        continuing(
            Some(&sent_under),
            bus_emit("beckon:sparkle", None, async { active_trace() })
        )
        .await,
        Some(sent_under)
    );
}
