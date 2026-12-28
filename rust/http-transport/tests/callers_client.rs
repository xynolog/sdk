//! The transport makes every request with the `reqwest::Client` the
//! application gives it: its stream, its emits, the gateway's own operations
//! and content. The application's client here is one that marks each request
//! it sends, and the stand-in gateway keeps which requests carried the mark.

use axum::Json;
use axum::Router;
use axum::body::Body;
use axum::extract::State;
use axum::http::{HeaderMap, StatusCode, Uri, header};
use axum::response::{IntoResponse, Response};
use axum::routing::get;
use bytes::Bytes;
use serde_json::json;
use std::convert::Infallible;
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::sync::watch;
use xynolog::gateway_http::{
    EMIT_ON_BUS, GET_CURRENT_USER, GET_RESOURCE_REPRESENTATION, SUBSCRIBE_TO_BUS,
};
use xynolog::testing::as_id;
use xynolog::transport::{ContentTransport, GatewayOperations, Transport};
use xynolog::types::{ConnectionState, Envelope};
use xynolog_http_transport::content::HttpContentTransport;
use xynolog_http_transport::transport::{HttpTransport, HttpTransportConfig, TransportTiming};

const MARK: &str = "x-callers-client";

/// Each request that arrived: its path, and whether it carried the mark.
type Arrived = Arc<Mutex<Vec<(String, bool)>>>;

async fn gateway(State(arrived): State<Arrived>, uri: Uri, headers: HeaderMap) -> Response {
    let path = uri.path().to_owned();
    arrived
        .lock()
        .unwrap()
        .push((path.clone(), headers.contains_key(MARK)));
    match path.as_str() {
        path if path == SUBSCRIBE_TO_BUS.path => (
            [(header::CONTENT_TYPE, "text/event-stream")],
            Body::from_stream(futures::stream::pending::<Result<Bytes, Infallible>>()),
        )
            .into_response(),
        path if path == EMIT_ON_BUS.path => (StatusCode::ACCEPTED, Json(json!({}))).into_response(),
        path if path == GET_CURRENT_USER.path => Json(json!({
            "did": "did:web:example.org:users:alice", "email": "alice@example.org",
            "name": "Alice", "image": null, "domain": "example.org",
        }))
        .into_response(),
        path if path == GET_RESOURCE_REPRESENTATION.path_for(&as_id("res-1")) => {
            ([(header::CONTENT_TYPE, "text/plain")], "hello").into_response()
        }
        _ => StatusCode::NOT_FOUND.into_response(),
    }
}

/// A transport to `origin`, made with a client of the application's that puts
/// `name: value` on each request that says nothing of `name` itself.
fn with_a_client_that_says(
    name: &'static str,
    value: &'static str,
    origin: String,
) -> HttpTransport {
    let _ = rustls::crypto::aws_lc_rs::default_provider().install_default();
    let mut headers = reqwest::header::HeaderMap::new();
    headers.insert(name, reqwest::header::HeaderValue::from_static(value));
    HttpTransport::new(HttpTransportConfig {
        base_url: origin,
        token: watch::channel(Some("a-token".to_owned())).1,
        refresher: None,
        channels: vec!["beckon:focus".to_owned()],
        http: reqwest::Client::builder()
            .default_headers(headers)
            .build()
            .unwrap(),
        timing: TransportTiming::default(),
        random: None,
    })
}

#[tokio::test]
async fn a_transport_makes_its_stream_its_emits_its_requests_and_its_content_with_its_callers_client()
 {
    let arrived = Arrived::default();
    let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let origin = format!("http://{}", listener.local_addr().unwrap());
    let router = Router::new().fallback(gateway).with_state(arrived.clone());
    let serving = tokio::spawn(async move { axum::serve(listener, router).await });

    let transport = with_a_client_that_says(MARK, "yes", origin);

    let mut states = transport.state();
    tokio::time::timeout(
        Duration::from_secs(10),
        states.wait_for(|state| *state == ConnectionState::Open),
    )
    .await
    .expect("the stream opens")
    .expect("the transport is still there");
    transport
        .emit("beckon:focus", serde_json::Map::new(), Envelope::default())
        .await
        .expect("the emit is accepted");
    transport
        .get_current_user()
        .await
        .expect("the gateway says who the token is");
    HttpContentTransport::new(&transport)
        .get_binary(&as_id("res-1"), None)
        .await
        .expect("the content is read");

    let arrived = arrived.lock().unwrap().clone();
    for path in [
        SUBSCRIBE_TO_BUS.path.to_owned(),
        EMIT_ON_BUS.path.to_owned(),
        GET_CURRENT_USER.path.to_owned(),
        GET_RESOURCE_REPRESENTATION.path_for(&as_id("res-1")),
    ] {
        assert!(
            arrived.iter().any(|(made, _)| *made == path),
            "{path} never arrived: {arrived:?}"
        );
    }
    assert!(
        arrived.iter().all(|(_, marked)| *marked),
        "a request was not made with the caller's client: {arrived:?}"
    );
    serving.abort();
}

/// Which of a resource's files a read of its bytes gives is never the
/// client's to choose: the media type it asks for by default is on neither
/// read.
#[tokio::test]
async fn a_read_of_bytes_does_not_ask_for_the_media_type_its_callers_client_asks_for() {
    let resource = as_id("res-1");
    let asked = Arc::new(Mutex::new(Vec::new()));
    let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let origin = format!("http://{}", listener.local_addr().unwrap());
    let reads = get({
        let asked = asked.clone();
        move |headers: HeaderMap| async move {
            let accept: Vec<_> = headers.get_all(header::ACCEPT).iter().cloned().collect();
            asked.lock().unwrap().push(accept);
            "hello"
        }
    });
    let router = Router::new().route(&GET_RESOURCE_REPRESENTATION.path_for(&resource), reads);
    let serving = tokio::spawn(async move { axum::serve(listener, router).await });
    let transport = with_a_client_that_says("accept", "application/json", origin);
    let content = HttpContentTransport::new(&transport);
    for checksum in [None, Some("0a")] {
        content
            .get_binary(&resource, checksum)
            .await
            .expect("the bytes are read");
        content
            .get_binary_stream(&resource, checksum)
            .await
            .expect("the bytes arrive");
    }
    assert_eq!(*asked.lock().unwrap(), vec![vec!["*/*"]; 4]);
    serving.abort();
}
