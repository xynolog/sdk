//! What a read of a resource's bytes asks the gateway for, against a stand-in
//! gateway in this process: the display's, or, by checksum, those of another
//! of the resource's representations, which no wire case of the SDK
//! conformance suite asks for. And what the bus log says of each read, of
//! bytes and of a conversation and its runs, which is this process's to
//! capture.

use axum::Router;
use axum::extract::State;
use axum::http::{StatusCode, Uri, header};
use axum::response::{IntoResponse, Response};
use futures::TryStreamExt;
use serde_json::{Value, json};
use std::sync::{Arc, Mutex};
use tokio::sync::watch;
use xynolog::bus_log::{capture, captured};
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::errors::TransportErrorCode;
use xynolog::service_tables::service_telemetry_log_lines;
use xynolog::testing::as_id;
use xynolog::transport::ContentTransport;
use xynolog::types::ServiceTelemetryLogLinesBusOpsItem;
use xynolog_http_transport::content::HttpContentTransport;
use xynolog_http_transport::transport::{HttpTransport, HttpTransportConfig, TransportTiming};

/// Each read of the resource that arrived: its path and query.
type Asked = Arc<Mutex<Vec<String>>>;

async fn gateway(State(asked): State<Asked>, uri: Uri) -> Response {
    if uri.path() != "/resources/res-1" {
        return StatusCode::NOT_FOUND.into_response();
    }
    asked.lock().unwrap().push(uri.to_string());
    match uri.query() {
        None => ([(header::CONTENT_TYPE, "image/png")], "the picture").into_response(),
        Some("checksum=9f86") => (
            [(header::CONTENT_TYPE, "application/vnd.apple.drawing")],
            "the strokes",
        )
            .into_response(),
        Some(_) => StatusCode::NOT_FOUND.into_response(),
    }
}

/// What each `GET` line of the bus log says, in the order they were written.
fn logged() -> Vec<Value> {
    let head = service_telemetry_log_lines()
        .expect("the log-lines table")
        .bus
        .line
        .replace("{op}", ServiceTelemetryLogLinesBusOpsItem::GET.as_str())
        .replace("{channel}", "content");
    captured()
        .iter()
        .filter_map(|line| line.strip_prefix(&head))
        .map(|payload| serde_json::from_str(payload).expect("the line's payload"))
        .collect()
}

#[tokio::test]
async fn a_read_asks_for_a_representation_by_its_checksum_and_for_the_display_without_one() {
    capture();
    let asked = Asked::default();
    let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let origin = format!("http://{}", listener.local_addr().unwrap());
    let router = Router::new().fallback(gateway).with_state(asked.clone());
    let serving = tokio::spawn(async move { axum::serve(listener, router).await });
    let _ = rustls::crypto::aws_lc_rs::default_provider().install_default();
    let transport = HttpTransport::new(HttpTransportConfig {
        base_url: origin,
        token: watch::channel(Some("a-token".to_owned())).1,
        refresher: None,
        channels: BRIDGED_CHANNELS.iter().map(ToString::to_string).collect(),
        http: reqwest::Client::new(),
        timing: TransportTiming::default(),
        random: None,
    });
    let content = HttpContentTransport::new(&transport);
    let resource_id = as_id("res-1");

    for (checksum, target, content_type, bytes) in [
        (None, "/resources/res-1", "image/png", "the picture"),
        (
            Some("9f86"),
            "/resources/res-1?checksum=9f86",
            "application/vnd.apple.drawing",
            "the strokes",
        ),
    ] {
        let whole = content
            .get_binary(&resource_id, checksum)
            .await
            .expect("it is read whole");
        let streamed = content
            .get_binary_stream(&resource_id, checksum)
            .await
            .expect("it is read as a stream");
        assert_eq!(
            std::mem::take(&mut *asked.lock().unwrap()),
            [target, target]
        );
        assert_eq!(
            (whole.content_type.as_str(), &whole.data.0[..]),
            (content_type, bytes.as_bytes())
        );
        assert_eq!(streamed.content_type, content_type);
        let pieces: Vec<bytes::Bytes> = streamed
            .stream
            .try_collect()
            .await
            .expect("its bytes arrive");
        assert_eq!(pieces.concat(), bytes.as_bytes());
    }

    let none_has_it = content
        .get_binary(&resource_id, Some("not one & no more"))
        .await
        .expect_err("no representation has it");
    assert_eq!(none_has_it.code, TransportErrorCode::NotFound);
    assert_eq!(
        *asked.lock().unwrap(),
        ["/resources/res-1?checksum=not%20one%20%26%20no%20more"]
    );
    let conversation_id = "c-1".parse().expect("a conversation's id");
    let no_conversation = content
        .get_conversation(&conversation_id)
        .await
        .expect_err("the gateway has none");
    assert_eq!(no_conversation.code, TransportErrorCode::NotFound);
    let no_run = content
        .get_conversation_run(&conversation_id, &"run-1".parse().expect("a run's id"))
        .await
        .expect_err("the gateway has none");
    assert_eq!(no_run.code, TransportErrorCode::NotFound);
    // A line says the checksum its read names, and only then.
    assert_eq!(
        logged(),
        [
            json!({ "resourceId": "res-1" }),
            json!({ "resourceId": "res-1", "stream": true }),
            json!({ "resourceId": "res-1", "checksum": "9f86" }),
            json!({ "resourceId": "res-1", "checksum": "9f86", "stream": true }),
            json!({ "resourceId": "res-1", "checksum": "not one & no more" }),
            json!({ "conversationId": "c-1" }),
            json!({ "conversationId": "c-1", "runId": "run-1" }),
        ]
    );
    serving.abort();
}
