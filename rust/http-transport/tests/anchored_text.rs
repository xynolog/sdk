//! A read of a resource's anchored text, against a stand-in gateway in this
//! process: what the bus log says of it, which is this process's to capture,
//! and the refusals that are no answer to it, which no gateway of the SDK
//! conformance suite gives. That suite holds the rest of it, in
//! `sdk/live/anchored-text-read`.

use axum::Router;
use axum::http::StatusCode;
use serde_json::Value;
use tokio::sync::watch;
use xynolog::bus_log::{capture, captured};
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::errors::{TransportError, TransportErrorCode};
use xynolog::service_tables::service_telemetry_log_lines;
use xynolog::testing::as_id;
use xynolog::transport::{ContentTransport, Transport};
use xynolog::types::{AnchoredTextAnswer, ServiceTelemetryLogLinesBusOpsItem};
use xynolog_http_transport::content::HttpContentTransport;
use xynolog_http_transport::transport::{HttpTransport, HttpTransportConfig, TransportTiming};

/// A read of `res-1`'s anchored text that a gateway answers with `status` and
/// `said`, and what the error stream tells of it first, if anything.
async fn read(
    status: u16,
    said: &'static str,
) -> (
    Result<AnchoredTextAnswer, TransportError>,
    Option<TransportError>,
) {
    let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let origin = format!("http://{}", listener.local_addr().unwrap());
    let answer = (StatusCode::from_u16(status).expect("a status"), said);
    let router = Router::new().fallback(move || async move { answer });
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
    let came = HttpContentTransport::new(&transport)
        .get_anchored_text(&as_id("res-1"))
        .await;
    let mut failures = transport.failures();
    transport.close().await;
    let reported = failures
        .next()
        .await
        .map(|told| told.expect("none was missed"));
    serving.abort();
    (came, reported)
}

/// The log's line says which media type the read asked for.
#[tokio::test]
async fn a_read_is_logged_with_the_media_type_it_asks_for() {
    capture();
    let (came, reported) = read(406, r#"{"error":"None yet","code":"not-yet"}"#).await;
    assert_eq!(
        serde_json::to_value(came.expect("it is an answer")).unwrap(),
        serde_json::json!({ "kind": "not-yet" })
    );
    assert_eq!(reported, None);
    let head = service_telemetry_log_lines()
        .expect("the log-lines table")
        .bus
        .line
        .replace("{op}", ServiceTelemetryLogLinesBusOpsItem::GET.as_str())
        .replace("{channel}", "content");
    let logged = captured()
        .iter()
        .filter_map(|line| line.strip_prefix(&head))
        .map(|payload| serde_json::from_str(payload).expect("the line's payload"))
        .find(|payload: &Value| payload["resourceId"] == "res-1");
    assert_eq!(
        logged,
        Some(serde_json::json!({
            "resourceId": "res-1",
            "accept": "application/vnd.xynolog.anchored-text+json",
        }))
    );
}

/// A refusal is an answer to a read only where it says that there is no text.
/// Whatever else refuses it, such as a proxy before the gateway, is a failure,
/// and is reported as any is.
#[tokio::test]
async fn a_refusal_that_does_not_say_there_is_no_text_is_a_failure() {
    for (status, said, code) in [
        (404, "no such page", TransportErrorCode::NotFound),
        (
            404,
            r#"{"error":"No such page"}"#,
            TransportErrorCode::NotFound,
        ),
        (
            404,
            r#"{"error":"No such page","code":"not-yet"}"#,
            TransportErrorCode::NotFound,
        ),
        (
            406,
            r#"{"error":"Not acceptable"}"#,
            TransportErrorCode::Error,
        ),
        (
            403,
            r#"{"error":"Not yours","code":"representation"}"#,
            TransportErrorCode::Forbidden,
        ),
    ] {
        let (came, reported) = read(status, said).await;
        let failed = came.expect_err(said);
        assert_eq!((failed.code, failed.status), (code, Some(status)), "{said}");
        assert_eq!(reported, Some(failed), "{said}");
    }
}
