//! A stand-in gateway for the telemetry tests: it keeps the headers each emit
//! and each upload arrived with, and writes a frame to the stream a client holds, which the
//! client's transport delivers to its readers and to the client's own bus.

use axum::Json;
use axum::Router;
use axum::body::Body;
use axum::extract::State;
use axum::http::{HeaderMap, StatusCode, header};
use axum::response::{IntoResponse, Response};
use axum::routing::post;
use bytes::Bytes;
use serde_json::{Value, json};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::sync::{mpsc, watch};
use tokio_stream::StreamExt;
use tokio_stream::wrappers::UnboundedReceiverStream;
use xynolog::channels::BeckonFocus;
use xynolog::event_bus::EventBus;
use xynolog::gateway_http::{EMIT_ON_BUS, SUBSCRIBE_TO_BUS, UPLOAD_RESOURCE};
use xynolog::transport::{Frame, Transport};
use xynolog::types::{
    BeckonFocusEvent, ConnectionState, Delivered, PutBinaryRequest, byte_source_of,
};
use xynolog_http_transport::transport::{HttpTransport, HttpTransportConfig, TransportTiming};

/// The channel the client's stream carries.
pub const HEARD: &str = "beckon:focus";
/// The channel the client emits on.
pub const SENT: &str = "beckon:sparkle";

#[derive(Default)]
struct Staged {
    streams: Mutex<Vec<mpsc::UnboundedSender<Bytes>>>,
    emits: Mutex<Vec<HeaderMap>>,
    uploads: Mutex<Vec<HeaderMap>>,
    /// How many frames were written: each is given an id of its own, since
    /// the transport delivers a frame whose id it has seen only once.
    written: Mutex<usize>,
}

async fn subscribe(State(staged): State<Arc<Staged>>) -> Response {
    let (events, stream) = mpsc::unbounded_channel();
    staged.streams.lock().unwrap().push(events);
    let body = UnboundedReceiverStream::new(stream).map(Ok::<Bytes, std::convert::Infallible>);
    (
        [(header::CONTENT_TYPE, "text/event-stream")],
        Body::from_stream(body),
    )
        .into_response()
}

async fn emit(State(staged): State<Arc<Staged>>, headers: HeaderMap) -> Response {
    staged.emits.lock().unwrap().push(headers);
    (StatusCode::ACCEPTED, Json(json!({}))).into_response()
}

async fn upload(State(staged): State<Arc<Staged>>, headers: HeaderMap) -> Response {
    staged.uploads.lock().unwrap().push(headers);
    (
        StatusCode::ACCEPTED,
        Json(json!({ "resourceId": "uploaded" })),
    )
        .into_response()
}

/// The `header` each request arrived with, in the order they came.
fn arrived_with(arrived: &Mutex<Vec<HeaderMap>>, header: &str) -> Vec<Option<String>> {
    arrived
        .lock()
        .unwrap()
        .iter()
        .map(|headers| {
            headers
                .get(header)
                .and_then(|value| value.to_str().ok())
                .map(str::to_owned)
        })
        .collect()
}

pub struct Gateway {
    origin: String,
    staged: Arc<Staged>,
    /// The client's own bus, which each transport it opens is bridged into.
    own: Arc<EventBus>,
    server: tokio::task::JoinHandle<()>,
}

/// A frame the stream carried, as the transport delivers it to its readers
/// and as a subscriber of the client's own bus is given it.
pub struct Heard {
    pub delivered: Frame,
    pub bridged: Delivered<BeckonFocusEvent>,
}

impl Drop for Gateway {
    fn drop(&mut self) {
        self.server.abort();
    }
}

impl Gateway {
    pub async fn start() -> Gateway {
        let staged = Arc::new(Staged::default());
        let app = Router::new()
            .route(SUBSCRIBE_TO_BUS.path, post(subscribe))
            .route(EMIT_ON_BUS.path, post(emit))
            .route(UPLOAD_RESOURCE.path, post(upload))
            .with_state(staged.clone());
        let listener = tokio::net::TcpListener::bind("127.0.0.1:0")
            .await
            .expect("a port");
        let origin = format!("http://{}", listener.local_addr().expect("an address"));
        let server = tokio::spawn(async move {
            let _ = axum::serve(listener, app).await;
        });
        Gateway {
            origin,
            staged,
            own: Arc::new(EventBus::new()),
            server,
        }
    }

    /// A transport to this gateway whose stream is open, bridged into the
    /// client's own bus.
    pub async fn client(&self) -> HttpTransport {
        let _ = rustls::crypto::aws_lc_rs::default_provider().install_default();
        let transport = HttpTransport::new(HttpTransportConfig {
            base_url: self.origin.clone(),
            token: watch::channel(Some("a-token".to_owned())).1,
            refresher: None,
            channels: vec![HEARD.to_owned()],
            http: reqwest::Client::new(),
            timing: TransportTiming::default(),
            random: None,
        });
        transport.bridge_into(self.own.clone());
        let mut states = transport.state();
        tokio::time::timeout(
            Duration::from_secs(10),
            states.wait_for(|state| *state == ConnectionState::Open),
        )
        .await
        .expect("the stream opens")
        .expect("the transport is still there");
        transport
    }

    /// The `header` each emit arrived with, in the order they came.
    pub fn emitted(&self, header: &str) -> Vec<Option<String>> {
        arrived_with(&self.staged.emits, header)
    }

    /// The `header` each upload arrived with, in the order they came.
    pub fn uploaded(&self, header: &str) -> Vec<Option<String>> {
        arrived_with(&self.staged.uploads, header)
    }

    /// Write a frame on `HEARD`, its `_trace` `trace` or none, under an id no
    /// frame before it had, to the client's stream, and answer it as
    /// `transport` delivers it and as the client's own bus is given it.
    pub async fn deliver(&self, transport: &HttpTransport, trace: Option<Value>) -> Heard {
        let mut frames = transport.frames(HEARD).expect("frames");
        let mut bridged = self.own.stream::<BeckonFocus>();
        let mut frame = json!({
            "channel": HEARD,
            "payload": { "resourceId": "res-1", "annotationId": "a-1" },
        });
        if let Some(trace) = trace {
            frame["payload"]["_trace"] = trace;
        }
        let id = {
            let mut written = self.staged.written.lock().unwrap();
            *written += 1;
            *written
        };
        let event = Bytes::from(format!("event: bus-event\nid: e-{id}\ndata: {frame}\n\n"));
        for stream in self.staged.streams.lock().unwrap().iter() {
            let _ = stream.send(event.clone());
        }
        let delivered = tokio::time::timeout(Duration::from_secs(10), frames.next())
            .await
            .expect("the frame is delivered")
            .expect("the stream is still there")
            .expect("nothing was missed")
            .expect("it is no refusal");
        let bridged = tokio::time::timeout(Duration::from_secs(10), bridged.next())
            .await
            .expect("the client's own bus is given the frame")
            .expect("the bus is still there")
            .expect("it reads as beckon:focus");
        Heard { delivered, bridged }
    }
}

/// An upload of sixteen bytes of text.
pub fn an_upload() -> PutBinaryRequest {
    PutBinaryRequest::new(
        "A name",
        byte_source_of(Bytes::from_static(b"sixteen bytes!!!")),
        "text/plain",
        "file://uploads/a-name.txt",
    )
}

/// A payload for an emit on `SENT`.
pub fn sparkle() -> serde_json::Map<String, Value> {
    serde_json::Map::from_iter([("annotationId".to_owned(), json!("a-2"))])
}
