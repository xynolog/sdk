//! The address that opens one file of a resource, against a stand-in gateway
//! in this process: how it is written when a checksum or a token holds what an
//! address reads as its own, which no gateway's does, so no wire case of the
//! SDK conformance suite stages it.

use axum::Router;
use axum::extract::State;
use axum::http::{HeaderMap, Method, StatusCode, Uri, header};
use axum::response::{IntoResponse, Response};
use bytes::Bytes;
use serde_json::{Value, json};
use std::collections::VecDeque;
use std::sync::{Arc, Mutex};
use tokio::sync::watch;
use xynolog::testing::as_id;
use xynolog::transport::GatewayOperations;
use xynolog::types::MediaUrl;
use xynolog_http_transport::transport::{HttpTransport, HttpTransportConfig, TransportTiming};

const CHECKSUM: &str = "9f+86/d0";

/// A request that arrived: its method and path, its credential, and its body
/// when it has one.
type Arrived = (String, Option<String>, Option<Value>);

#[derive(Default)]
struct Gateway {
    /// Each media token it has yet to mint, and how long it is good for.
    mints: VecDeque<(&'static str, u64)>,
    minted: Vec<&'static str>,
    arrived: Vec<Arrived>,
}

async fn gateway(
    State(gateway): State<Arc<Mutex<Gateway>>>,
    method: Method,
    uri: Uri,
    headers: HeaderMap,
    body: Bytes,
) -> Response {
    let mut gateway = gateway.lock().unwrap();
    let opens = match uri.path() {
        "/api/tokens/media" => false,
        "/api/resources/res-1" => true,
        _ => return StatusCode::NOT_FOUND.into_response(),
    };
    gateway.arrived.push((
        format!("{method} {}", uri.path()),
        headers
            .get(header::AUTHORIZATION)
            .map(|credential| credential.to_str().unwrap().to_owned()),
        serde_json::from_slice(&body).ok(),
    ));
    if opens {
        let asked = reqwest::Url::parse(&format!("http://gateway.test{uri}")).unwrap();
        let asked: Vec<_> = asked.query_pairs().into_owned().collect();
        return match &asked[..] {
            [(checksum, of), (token, minted)]
                if (&**checksum, &**of, &**token) == ("checksum", CHECKSUM, "token")
                    && gateway.minted.contains(&&**minted) =>
            {
                "the recording".into_response()
            }
            _ => StatusCode::UNAUTHORIZED.into_response(),
        };
    }
    let (token, seconds) = gateway.mints.pop_front().expect("a token to mint");
    gateway.minted.push(token);
    axum::Json(json!({ "token": token, "expiresInSeconds": seconds })).into_response()
}

#[tokio::test]
async fn each_address_is_of_a_token_of_its_own_and_opens_the_file_for_whoever_has_it() {
    let standing = Arc::new(Mutex::new(Gateway {
        mints: [("a&b=c+d", 90), ("e%f#g", 45)].into(),
        ..Gateway::default()
    }));
    let arrived = || std::mem::take(&mut standing.lock().unwrap().arrived);
    let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let origin = format!("http://{}", listener.local_addr().unwrap());
    let router = Router::new().fallback(gateway).with_state(standing.clone());
    let serving = tokio::spawn(async move { axum::serve(listener, router).await });
    let _ = rustls::crypto::aws_lc_rs::default_provider().install_default();
    let transport = HttpTransport::new(HttpTransportConfig {
        base_url: origin.clone(),
        token: watch::channel(Some("a-token".to_owned())).1,
        refresher: None,
        channels: vec![],
        http: reqwest::Client::new(),
        timing: TransportTiming::default(),
        random: None,
    });

    for (token, expires_in_seconds) in [("a%26b%3Dc%2Bd", 90), ("e%25f%23g", 45)] {
        let address = transport
            .get_media_url(&as_id("res-1"), CHECKSUM)
            .await
            .expect("the gateway mints a token");
        assert_eq!(
            address,
            MediaUrl {
                url: format!("{origin}/api/resources/res-1?checksum=9f%2B86%2Fd0&token={token}"),
                expires_in_seconds,
            }
        );
        assert_eq!(
            arrived(),
            [(
                "POST /api/tokens/media".to_owned(),
                Some("Bearer a-token".to_owned()),
                Some(json!({ "resourceId": "res-1", "checksum": CHECKSUM })),
            )]
        );

        let opened = reqwest::get(&address.url).await.expect("it is answered");
        assert_eq!(opened.status(), StatusCode::OK);
        assert_eq!(opened.text().await.expect("its bytes"), "the recording");
        assert_eq!(
            arrived(),
            [("GET /api/resources/res-1".to_owned(), None, None)]
        );
    }
    serving.abort();
}
