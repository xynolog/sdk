//! The transport in a process that installed no telemetry: no trace context
//! leaves it, on an emit or an upload, and a frame's own is handed on as it came, to the transport's
//! readers and to the client's own bus alike. Its own binary, because what a
//! process installed is the process's.

mod telemetry_gateway;

use serde_json::json;
use telemetry_gateway::{Gateway, SENT, an_upload, sparkle};
use xynolog::transport::{ContentTransport, Transport};
use xynolog::types::{Envelope, TraceCarrier};
use xynolog_http_transport::content::HttpContentTransport;

const SENDER: &str = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01";

#[tokio::test]
async fn with_no_telemetry_installed_no_trace_leaves_and_a_frames_own_is_handed_on() {
    let gateway = Gateway::start().await;
    let transport = gateway.client().await;

    transport
        .emit(SENT, sparkle(), Envelope::default())
        .await
        .expect("the emit is accepted");
    assert_eq!(gateway.traceparents(), [None]);
    HttpContentTransport::new(&transport)
        .put_binary(an_upload())
        .await
        .expect("the upload is accepted");
    assert_eq!(gateway.upload_traceparents(), [None]);

    let heard = gateway
        .deliver(&transport, Some(json!({ "traceparent": SENDER })))
        .await;
    let senders = Some(TraceCarrier {
        traceparent: SENDER.to_owned(),
        tracestate: None,
    });
    assert_eq!(heard.delivered.trace, senders);
    assert_eq!(
        heard.bridged.trace, senders,
        "the client's own bus is given the frame's trace"
    );
    assert!(
        !heard.delivered.bus_frame.payload.contains_key("_trace"),
        "the payload carries no trace"
    );
    // One sent under none is handed on in none: nothing recorded a span.
    let untraced = gateway.deliver(&transport, None).await;
    assert_eq!(untraced.delivered.trace, None);
    assert_eq!(untraced.bridged.trace, None, "the client's own bus too");
}

#[tokio::test]
async fn a_trace_the_required_table_refuses_is_no_trace_and_is_taken_off_the_payload_all_the_same()
{
    let gateway = Gateway::start().await;
    let transport = gateway.client().await;

    let heard = gateway
        .deliver(
            &transport,
            Some(json!({ "traceparent": SENDER, "tracestate": "" })),
        )
        .await;
    assert_eq!(heard.delivered.trace, None);
    assert_eq!(heard.bridged.trace, None, "the client's own bus too");
    assert!(
        !heard.delivered.bus_frame.payload.contains_key("_trace"),
        "the payload carries no trace"
    );
}
