//! An upload against a stand-in gateway in this process: what the wire cases
//! of the SDK conformance suite cannot stage, because they need a client
//! whose token is renewed while its upload is refused, or one whose upload
//! is cancelled; when an upload is sent once more, and when it is not; and an
//! upload of several files, of one more file of a resource, of a message and
//! of a text a model is given.

use axum::Json;
use axum::Router;
use axum::http::{HeaderMap, StatusCode, header};
use axum::response::{IntoResponse, Response};
use axum::routing::post;
use bytes::Bytes;
use futures::StreamExt;
use serde_json::json;
use std::collections::VecDeque;
use std::future::IntoFuture;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::io::{AsyncBufReadExt, AsyncReadExt, AsyncWriteExt, BufReader};
use tokio::net::TcpStream;
use tokio::sync::{Notify, watch};
use xynolog::bus_log::{capture, captured};
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::errors::{TransportError, TransportErrorCode};
use xynolog::gateway_http::UPLOAD_RESOURCE;
use xynolog::service_tables::service_telemetry_log_lines;
use xynolog::testing::as_id;
use xynolog::timing::REQUEST_RETRY_PAUSE;
use xynolog::transport::{BoxFuture, ContentTransport, Failures, Transport, Upload};
use xynolog::types::{
    AddRepresentationResponse, AddedRepresentationRole, ByteSource, ByteStream, GivenTextKind,
    Instrument, InstrumentSettingsValue, JobAttempt, PutAnchoredTextRequest, PutBinaryRequest,
    PutGivenTextRequest, PutMessageRequest, PutRepresentationRequest, ResourceId,
    ServiceTelemetryLogLinesBusOpsItem, UploadProgress, UploadProgressFinished,
    UploadProgressProgress, UploadProgressStarted, byte_source_of,
};
use xynolog_http_transport::content::HttpContentTransport;
use xynolog_http_transport::transport::{
    HttpTransport, HttpTransportConfig, TokenRefresher, TransportTiming,
};

/// Each upload that arrived: the credential it carried, its key, and its
/// body.
type Arrived = Arc<Mutex<Vec<(String, String, Bytes)>>>;

/// Refuses the first upload as one whose token has expired, and accepts
/// every one after it.
async fn upload(
    axum::extract::State(arrived): axum::extract::State<Arrived>,
    headers: HeaderMap,
    body: Bytes,
) -> Response {
    let credential = headers
        .get(header::AUTHORIZATION)
        .and_then(|value| value.to_str().ok())
        .unwrap_or_default()
        .to_owned();
    let key = headers
        .get("idempotency-key")
        .and_then(|value| value.to_str().ok())
        .unwrap_or_default()
        .to_owned();
    let nth = {
        let mut arrived = arrived.lock().unwrap();
        arrived.push((credential, key, body));
        arrived.len()
    };
    if nth == 1 {
        return (
            StatusCode::UNAUTHORIZED,
            Json(json!({ "error": "The token has expired" })),
        )
            .into_response();
    }
    (
        StatusCode::ACCEPTED,
        Json(json!({ "resourceId": "uploaded" })),
    )
        .into_response()
}

/// Renews to `second`, and keeps the token each ask said was refused.
#[derive(Default)]
struct Renews(Mutex<Vec<Option<String>>>);

impl TokenRefresher for Renews {
    fn refresh<'a>(&'a self, refused: Option<&'a str>) -> BoxFuture<'a, Option<String>> {
        self.0.lock().unwrap().push(refused.map(str::to_owned));
        Box::pin(async { Some("second".to_owned()) })
    }
}

#[tokio::test]
async fn an_upload_sent_again_with_a_renewed_token_never_reports_less_than_it_last_said() {
    let arrived = Arrived::default();
    let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let origin = format!("http://{}", listener.local_addr().unwrap());
    let router = Router::new()
        .route(UPLOAD_RESOURCE.path, post(upload))
        .layer(axum::extract::DefaultBodyLimit::disable())
        .with_state(arrived.clone());
    let serving = tokio::spawn(async move { axum::serve(listener, router).await });

    let renews = Arc::new(Renews::default());
    let transport = transport(origin, Some(renews.clone()));
    let bytes: Bytes = (0..300 * 1024).map(|i| (i % 251) as u8).collect();
    let content = HttpContentTransport::new(&transport);
    let mut sending = content.put_binary(PutBinaryRequest::new(
        "Every byte",
        byte_source_of(bytes.clone()),
        "image/png",
        "file://uploads/every-byte.png",
    ));

    let mut reports: Vec<UploadProgress> = Vec::new();
    while let Some(report) = sending.next().await {
        reports.push(report);
    }
    let created = sending.await.expect("the second sending is accepted");

    assert_eq!(created.resource_id, "uploaded");
    content
        .put_binary(PutBinaryRequest::new(
            "Another",
            byte_source_of(bytes),
            "image/png",
            "file://uploads/another.png",
        ))
        .await
        .expect("a second upload is accepted");
    let arrived = arrived.lock().unwrap();
    assert_eq!(
        arrived
            .iter()
            .map(|(credential, _, _)| credential.as_str())
            .collect::<Vec<_>>(),
        ["Bearer first", "Bearer second", "Bearer first"]
    );
    assert_eq!(
        *renews.0.lock().unwrap(),
        [arrived[0].0.strip_prefix("Bearer ").map(str::to_owned)],
        "the refresher is told the token the refused upload carried"
    );
    assert!(!arrived[0].1.is_empty(), "an upload carries a key");
    assert_eq!(
        arrived[0].1, arrived[1].1,
        "an upload sent again carries the key it was first sent with"
    );
    assert_ne!(
        arrived[1].1, arrived[2].1,
        "a second upload carries a key of its own"
    );
    assert_eq!(arrived[0].2.len(), arrived[1].2.len());
    // Its size once, for both sendings; then what is sent, never less than
    // it last said; then the resource made.
    let total = 300 * 1024;
    assert_eq!(
        sent_of(&reports, Some(total), &created.resource_id),
        total,
        "the last report is of all of it"
    );
    serving.abort();
}

/// A transport whose token is `first`.
fn transport(origin: String, refresher: Option<Arc<dyn TokenRefresher>>) -> HttpTransport {
    let _ = rustls::crypto::aws_lc_rs::default_provider().install_default();
    HttpTransport::new(HttpTransportConfig {
        base_url: origin,
        token: watch::channel(Some("first".to_owned())).1,
        refresher,
        channels: BRIDGED_CHANNELS.iter().map(ToString::to_string).collect(),
        http: reqwest::Client::new(),
        timing: TransportTiming::default(),
        random: None,
    })
}

fn every_byte() -> PutBinaryRequest {
    let bytes: Bytes = (0..100 * 1024).map(|i| (i % 251) as u8).collect();
    PutBinaryRequest::new(
        "Every byte",
        byte_source_of(bytes),
        "image/png",
        "file://uploads/every-byte.png",
    )
}

/// How often a source was opened and how often an opening was released, and
/// a signal for each time an opening gives bytes.
#[derive(Default)]
struct Openings {
    opened: AtomicUsize,
    released: AtomicUsize,
    gave: Notify,
}

impl Openings {
    /// Waits for every opening to be released, and says how many there were.
    async fn all_released(&self) -> usize {
        tokio::time::timeout(Duration::from_secs(5), async {
            while self.released.load(Ordering::SeqCst) < self.opened.load(Ordering::SeqCst) {
                tokio::time::sleep(Duration::from_millis(10)).await;
            }
        })
        .await
        .unwrap_or_else(|_| {
            panic!(
                "{} of {} openings released",
                self.released.load(Ordering::SeqCst),
                self.opened.load(Ordering::SeqCst)
            )
        });
        self.opened.load(Ordering::SeqCst)
    }
}

/// An opening, counted released when it is dropped.
struct Counted {
    opened: ByteStream,
    openings: Arc<Openings>,
}

impl futures::Stream for Counted {
    type Item = Result<Bytes, TransportError>;

    fn poll_next(
        mut self: std::pin::Pin<&mut Self>,
        cx: &mut std::task::Context<'_>,
    ) -> std::task::Poll<Option<Self::Item>> {
        let read = self.opened.as_mut().poll_next(cx);
        if let std::task::Poll::Ready(Some(_)) = read {
            self.openings.gave.notify_one();
        }
        read
    }
}

impl Drop for Counted {
    fn drop(&mut self) {
        self.openings.released.fetch_add(1, Ordering::SeqCst);
    }
}

/// A source each of whose openings is `open`'s, stating `length`, and what
/// was opened of it.
fn counted(
    length: Option<u64>,
    open: impl Fn() -> ByteStream + Send + Sync + 'static,
) -> (ByteSource, Arc<Openings>) {
    let openings = Arc::new(Openings::default());
    let source = ByteSource::Produced {
        open: Arc::new({
            let openings = openings.clone();
            move || {
                openings.opened.fetch_add(1, Ordering::SeqCst);
                Box::pin(Counted {
                    opened: open(),
                    openings: openings.clone(),
                })
            }
        }),
        length,
    };
    (source, openings)
}

/// `bytes` as a source that states no length, given a piece at a time.
fn unsized_source(bytes: Bytes) -> (ByteSource, Arc<Openings>) {
    counted(None, move || {
        let pieces: Vec<Result<Bytes, TransportError>> = bytes
            .chunks(7)
            .map(|piece| Ok(Bytes::copy_from_slice(piece)))
            .collect();
        Box::pin(futures::stream::iter(pieces))
    })
}

/// A source that gives some bytes and then fails as a disk would.
fn failing_source(length: Option<u64>) -> (ByteSource, Arc<Openings>) {
    counted(length, || {
        Box::pin(futures::stream::iter([
            Ok(Bytes::from_static(b"the first bytes")),
            Err(disk_failed()),
        ]))
    })
}

fn disk_failed() -> TransportError {
    TransportError::without_response("the disk failed", TransportErrorCode::Error)
}

/// An upload of `source`.
fn upload_of(source: ByteSource) -> PutBinaryRequest {
    PutBinaryRequest::new(
        "Of a source",
        source,
        "text/plain",
        "file://uploads/of-a-source.txt",
    )
}

/// What the scripted gateway does with one upload.
enum Answer {
    /// 202, and the id of the resource made, or the representation added.
    Accepted,
    /// This status, and an ErrorResponse.
    Refused(u16),
    /// Nothing: it reads the upload whole and closes its connection.
    Unanswered,
    /// Nothing, as `Unanswered`, once it has made this change: what comes
    /// between a sending and the next.
    UnansweredAfter(Box<dyn FnOnce() + Send>),
}

/// A request as it arrived.
#[derive(Clone, Debug, PartialEq)]
struct Sending {
    /// Its method and path.
    target: String,
    credential: Option<String>,
    /// Its `Idempotency-Key`.
    key: Option<String>,
    /// Its `Content-Length`, when it stated one.
    length: Option<usize>,
    body: Bytes,
}

/// An upload of a resource.
const OF_A_RESOURCE: &str = "POST /resources";

/// An upload of one more file of the resource `res-1`.
const OF_A_REPRESENTATION: &str = "POST /resources/res-1/representations";

/// An upload of a message, as the turn `t-1` of the conversation `c-1`.
const OF_A_MESSAGE: &str = "PUT /conversations/c-1/turns/t-1";

/// An upload of a text a model is given.
const OF_A_GIVEN_TEXT: &str = "POST /given-texts";

/// Each upload the scripted gateway answers as its script says.
const UPLOADS: [&str; 4] = [
    OF_A_RESOURCE,
    OF_A_REPRESENTATION,
    OF_A_MESSAGE,
    OF_A_GIVEN_TEXT,
];

/// The representation the scripted gateway answers a file added with: one the
/// resource held before it, which is not as the upload states.
fn held_before() -> serde_json::Value {
    json!({
        "@id": "rep-7", "mediaType": "application/vnd.apple.drawing", "checksum": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08", "rel": "other",
        "storageUri": "file://uploads/held-before.drawing", "checksum": "9f86", "byteSize": 7,
    })
}

/// A stand-in gateway that does with each upload, in turn, what its script
/// says, and answers anything else 404. It speaks HTTP/1.1 by hand, so that
/// it can close a connection without answering.
struct Scripted {
    origin: String,
    arrived: Arc<Mutex<Vec<Sending>>>,
    /// Told of each upload once it has been read whole.
    arrival: Arc<Notify>,
    /// How many uploads began to arrive, whole or not.
    began: Arc<AtomicUsize>,
    serving: tokio::task::JoinHandle<()>,
}

impl Scripted {
    async fn start(script: Vec<Answer>) -> Scripted {
        let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
        let origin = format!("http://{}", listener.local_addr().unwrap());
        let arrived = Arc::new(Mutex::new(Vec::new()));
        let arrival = Arc::new(Notify::new());
        let script = Arc::new(Mutex::new(VecDeque::from(script)));
        let began = Arc::new(AtomicUsize::new(0));
        let serving = tokio::spawn({
            let arrived = arrived.clone();
            let arrival = arrival.clone();
            let began = began.clone();
            async move {
                while let Ok((connection, _)) = listener.accept().await {
                    tokio::spawn(serve(
                        connection,
                        script.clone(),
                        arrived.clone(),
                        arrival.clone(),
                        began.clone(),
                    ));
                }
            }
        });
        Scripted {
            origin,
            arrived,
            arrival,
            began,
            serving,
        }
    }

    fn began(&self) -> usize {
        self.began.load(Ordering::SeqCst)
    }

    fn arrived(&self) -> Vec<Sending> {
        self.arrived.lock().unwrap().clone()
    }
}

impl Drop for Scripted {
    fn drop(&mut self) {
        self.serving.abort();
    }
}

async fn serve(
    connection: TcpStream,
    script: Arc<Mutex<VecDeque<Answer>>>,
    arrived: Arc<Mutex<Vec<Sending>>>,
    arrival: Arc<Notify>,
    began: Arc<AtomicUsize>,
) {
    let mut connection = BufReader::new(connection);
    while let Some(sending) = read_request(&mut connection, &began).await {
        let accepted = match sending.target.as_str() {
            OF_A_RESOURCE | OF_A_MESSAGE | OF_A_GIVEN_TEXT => {
                Some(json!({ "resourceId": "uploaded" }))
            }
            OF_A_REPRESENTATION => Some(json!({ "representation": held_before() })),
            _ => None,
        };
        let answer = if accepted.is_some() {
            arrived.lock().unwrap().push(sending);
            arrival.notify_one();
            script
                .lock()
                .unwrap()
                .pop_front()
                .expect("the script has an answer for every upload")
        } else {
            Answer::Refused(404)
        };
        let (status, said) = match answer {
            Answer::Accepted => (202, accepted.expect("an upload")),
            Answer::Refused(status) => (status, json!({ "error": format!("refused {status}") })),
            Answer::Unanswered => return,
            Answer::UnansweredAfter(change) => {
                change();
                return;
            }
        };
        let said = said.to_string();
        let reason = reqwest::StatusCode::from_u16(status)
            .unwrap()
            .canonical_reason()
            .expect("a status with a reason");
        let response = format!(
            "HTTP/1.1 {status} {reason}\r\ncontent-type: application/json\r\ncontent-length: {}\r\n\r\n{said}",
            said.len()
        );
        if connection.write_all(response.as_bytes()).await.is_err() {
            return;
        }
    }
}

/// One request off `connection`, its body read by its `Content-Length` or,
/// sent chunked, to its last chunk, counting in `began` each upload whose
/// head arrived. None once the client has closed the connection.
async fn read_request(
    connection: &mut BufReader<TcpStream>,
    began: &AtomicUsize,
) -> Option<Sending> {
    let mut line = String::new();
    if connection.read_line(&mut line).await.ok()? == 0 {
        return None;
    }
    let (target, _version) = line.trim_end().rsplit_once(' ')?;
    let target = target.to_owned();
    if UPLOADS.contains(&target.as_str()) {
        began.fetch_add(1, Ordering::SeqCst);
    }
    let mut credential = None;
    let mut key = None;
    let mut length = None;
    let mut chunked = false;
    loop {
        let mut header = String::new();
        if connection.read_line(&mut header).await.ok()? == 0 {
            return None;
        }
        let Some((name, value)) = header.trim_end().split_once(':') else {
            break;
        };
        match name.to_ascii_lowercase().as_str() {
            "content-length" => length = Some(value.trim().parse().expect("a length")),
            "authorization" => credential = Some(value.trim().to_owned()),
            "idempotency-key" => key = Some(value.trim().to_owned()),
            "transfer-encoding" => chunked = value.trim().eq_ignore_ascii_case("chunked"),
            _ => {}
        }
    }
    let body = if chunked {
        let mut body = Vec::new();
        loop {
            let mut size = String::new();
            connection.read_line(&mut size).await.ok()?;
            let size = usize::from_str_radix(size.trim_end(), 16).expect("a chunk's size");
            let mut chunk = vec![0; size + 2];
            connection.read_exact(&mut chunk).await.ok()?;
            if size == 0 {
                break body;
            }
            body.extend_from_slice(&chunk[..size]);
        }
    } else {
        let mut body = vec![0; length.unwrap_or(0)];
        connection.read_exact(&mut body).await.ok()?;
        body
    };
    Some(Sending {
        target,
        credential,
        key,
        length,
        body: Bytes::from(body),
    })
}

/// The two sendings of one upload carry its one key, and the same fields
/// and bytes.
fn sent_once_more(arrived: &[Sending]) {
    assert_eq!(arrived.len(), 2, "the upload is sent once more");
    assert!(arrived[0].key.is_some(), "an upload carries a key");
    assert_eq!(
        arrived[0], arrived[1],
        "the upload is sent again with its key, fields and bytes"
    );
}

#[tokio::test]
async fn an_upload_answered_with_a_status_that_promises_recovery_is_sent_once_more() {
    let gateway = Scripted::start(vec![Answer::Refused(503), Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);

    let created = HttpContentTransport::new(&transport)
        .put_binary(every_byte())
        .await
        .expect("the second sending is accepted");

    assert_eq!(created.resource_id, "uploaded");
    sent_once_more(&gateway.arrived());
}

#[tokio::test]
async fn an_upload_that_got_no_answer_is_sent_once_more() {
    let gateway = Scripted::start(vec![Answer::Unanswered, Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);

    let created = HttpContentTransport::new(&transport)
        .put_binary(every_byte())
        .await
        .expect("the second sending is accepted");

    assert_eq!(created.resource_id, "uploaded");
    sent_once_more(&gateway.arrived());
}

#[tokio::test]
async fn an_upload_refused_as_malformed_or_unprocessable_is_not_sent_again() {
    for (status, code) in [(400, "bad-request"), (422, "unprocessable")] {
        let gateway = Scripted::start(vec![Answer::Refused(status)]).await;
        let transport = transport(gateway.origin.clone(), None);

        let refused = HttpContentTransport::new(&transport)
            .put_binary(every_byte())
            .await
            .expect_err("the upload is refused");

        assert_eq!(refused.status, Some(status));
        assert_eq!(refused.code.as_str(), code);
        assert_eq!(gateway.arrived().len(), 1, "a {status} is not sent again");
    }
}

#[tokio::test]
async fn a_cancelled_upload_is_not_sent_again() {
    let gateway = Scripted::start(vec![Answer::Refused(503), Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);
    let sending = HttpContentTransport::new(&transport).put_binary(every_byte());

    // Leaving the select drops the upload: that is its cancelling.
    tokio::select! {
        _ = IntoFuture::into_future(sending) => panic!("the upload ended before it was cancelled"),
        () = gateway.arrival.notified() => {}
    }
    tokio::time::sleep(REQUEST_RETRY_PAUSE * 3).await;

    assert_eq!(
        gateway.arrived().len(),
        1,
        "a cancelled upload is not sent again"
    );
}

/// The case `upload-unsized-progress.json` of Protocol's SDK conformance
/// suite holds, here: an upload whose source states no length is sent with
/// none, reports no total, and reports every byte of its source by the time
/// it resolves.
#[tokio::test]
async fn an_upload_whose_source_states_no_length_reports_no_total_and_sends_every_byte() {
    let gateway = Scripted::start(vec![Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);
    let bytes = Bytes::from_static(b"no length stated, every byte sent");
    let (source, openings) = unsized_source(bytes.clone());

    let (reports, created) =
        reported(HttpContentTransport::new(&transport).put_binary(upload_of(source))).await;
    let created = created.expect("the upload is accepted");

    assert_eq!(openings.all_released().await, 1);
    let [sending] = gateway.arrived().try_into().expect("one sending");
    assert_eq!(sending.length, None, "no length is stated");
    assert!(sends(&sending, &bytes), "every byte is sent");
    assert_eq!(
        sent_of(&reports, None, &created.resource_id),
        bytes.len() as u64,
        "the last report is every byte of the source"
    );
}

/// The case `upload-unsized-unanswered.json` holds, here: an upload whose
/// source states no length, and which got no answer, opens its source again
/// and sends every byte once more, with its key; each opening is released.
#[tokio::test]
async fn an_upload_whose_source_states_no_length_opens_it_again_to_send_it_once_more() {
    let gateway = Scripted::start(vec![Answer::Unanswered, Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);
    let bytes = Bytes::from_static(b"opened again, sent whole, recorded once");
    let (source, openings) = unsized_source(bytes.clone());

    let created = HttpContentTransport::new(&transport)
        .put_binary(upload_of(source))
        .await
        .expect("the second sending is accepted");

    assert_eq!(created.resource_id, "uploaded");
    assert_eq!(
        openings.all_released().await,
        2,
        "each sending opens it afresh, and releases what it opened"
    );
    let arrived = gateway.arrived();
    sent_once_more(&arrived);
    assert!(
        sends(&arrived[1], &bytes),
        "the sending again has every byte"
    );
}

/// Whether `bytes` are in the body of `sending`, unchanged and unbroken.
fn sends(sending: &Sending, bytes: &[u8]) -> bool {
    sending
        .body
        .windows(bytes.len())
        .any(|window| window == bytes)
}

/// An upload's reports, to its end, and what it resolved with.
async fn reported<T: Send + Unpin + 'static>(
    mut upload: Upload<T>,
) -> (Vec<UploadProgress>, Result<T, TransportError>) {
    let mut reports = Vec::new();
    while let Some(report) = upload.next().await {
        reports.push(report);
    }
    (reports, upload.await)
}

/// What an upload that ended with `resource_id` reported: that it began,
/// stating `total`, once; then how many of its sources' bytes had gone, each
/// report with that total and none of fewer than the one before; and that it
/// finished. The most it said had gone.
fn sent_of(reports: &[UploadProgress], total: Option<u64>, resource_id: &ResourceId) -> u64 {
    let (started, rest) = reports.split_first().expect("a report");
    let (finished, sent) = rest.split_last().expect("a last report");
    assert_eq!(
        started,
        &UploadProgress::Started(UploadProgressStarted {
            total_bytes: total,
            ..UploadProgressStarted::new()
        })
    );
    assert_eq!(
        finished,
        &UploadProgress::Finished(UploadProgressFinished::new(resource_id.clone()))
    );
    let mut before = 0;
    for report in sent {
        let UploadProgress::Progress(report) = report else {
            panic!("between its start and its end, an upload reports what is sent: {report:?}");
        };
        assert_eq!(report.total_bytes, total);
        assert!(
            report.bytes_uploaded >= before,
            "reported {} after {before}",
            report.bytes_uploaded
        );
        before = report.bytes_uploaded;
    }
    before
}

/// Reads `failures` until the upload's own, `failed`, is told. The scripted
/// gateway serves no event stream, so the transport's failures to connect
/// to it are told beside an upload's, in either order; any other fails the
/// test.
async fn told_its_failure(failures: &mut Failures, failed: &TransportError) {
    loop {
        let told = tokio::time::timeout(Duration::from_secs(5), failures.next())
            .await
            .expect("the failure is reported")
            .expect("a failure")
            .expect("not lagged");
        if told == *failed {
            return;
        }
        assert!(
            told.message.starts_with("SSE connect failed"),
            "told another failure: {told:?}"
        );
    }
}

/// A source whose read fails ends the upload as its own failure: `error`,
/// saying the source failed, its cause the source's, reported on the error
/// stream, never sent again, and the opening released.
#[tokio::test]
async fn an_upload_whose_source_fails_to_read_ends_with_the_sources_failure_and_is_not_sent_again()
{
    let gateway = Scripted::start(Vec::new()).await;
    let transport = transport(gateway.origin.clone(), None);
    let mut failures = transport.failures();
    let (source, openings) = failing_source(None);

    let failed = HttpContentTransport::new(&transport)
        .put_binary(upload_of(source))
        .await
        .expect_err("the upload fails");

    assert_eq!(failed.code, TransportErrorCode::Error);
    assert_eq!(failed.status, None);
    assert!(
        failed.message.starts_with("the upload's source failed"),
        "{}",
        failed.message
    );
    assert_eq!(
        failed
            .cause
            .as_deref()
            .and_then(|cause| cause.downcast_ref::<TransportError>()),
        Some(&disk_failed())
    );
    assert_eq!(
        std::error::Error::source(&failed).map(ToString::to_string),
        Some("the disk failed".to_owned())
    );
    told_its_failure(&mut failures, &failed).await;
    assert_eq!(openings.all_released().await, 1, "it is not sent again");
    assert!(gateway.arrived().is_empty(), "no upload arrived whole");
}

/// The SDK holds a source to the length it states: one that gives fewer or
/// more ends the upload as a source that failed, and is not sent again.
#[tokio::test]
async fn an_upload_whose_source_gives_other_than_the_length_it_states_ends_as_its_failure() {
    let bytes = Bytes::from_static(b"ten bytes!");
    for (stated, said) in [
        (11, "it gave 10 of the 11 bytes it states"),
        (9, "it gave more than the 9 bytes it states"),
    ] {
        let gateway = Scripted::start(Vec::new()).await;
        let transport = transport(gateway.origin.clone(), None);
        let (source, openings) = counted(Some(stated), {
            let bytes = bytes.clone();
            move || Box::pin(futures::stream::iter([Ok(bytes.clone())]))
        });

        let failed = HttpContentTransport::new(&transport)
            .put_binary(upload_of(source))
            .await
            .expect_err("the upload fails");

        assert_eq!(failed.code, TransportErrorCode::Error);
        assert_eq!(
            failed.message,
            format!("the upload's source failed: {said}")
        );
        assert!(failed.cause.is_none());
        assert_eq!(openings.all_released().await, 1, "it is not sent again");
        assert!(gateway.arrived().is_empty());
    }
}

/// A network that fails stays as it is: the upload is sent once more, then
/// fails `unavailable`, and every opening is released.
#[tokio::test]
async fn an_upload_the_network_fails_twice_releases_both_openings() {
    let gateway = Scripted::start(vec![Answer::Unanswered, Answer::Unanswered]).await;
    let transport = transport(gateway.origin.clone(), None);
    let (source, openings) = unsized_source(Bytes::from_static(b"never answered"));

    let failed = HttpContentTransport::new(&transport)
        .put_binary(upload_of(source))
        .await
        .expect_err("the upload fails");

    assert_eq!(failed.code, TransportErrorCode::Unavailable);
    assert_eq!(openings.all_released().await, 2);
}

/// An upload cancelled while its body is being sent releases what it opened.
#[tokio::test]
async fn an_upload_cancelled_mid_body_releases_its_opening() {
    let gateway = Scripted::start(Vec::new()).await;
    let transport = transport(gateway.origin.clone(), None);
    let (source, openings) = counted(None, || {
        Box::pin(
            futures::stream::iter([Ok(Bytes::from_static(b"the first bytes"))])
                .chain(futures::stream::pending()),
        )
    });
    let sending = HttpContentTransport::new(&transport).put_binary(upload_of(source));

    // Leaving the select drops the upload: that is its cancelling.
    tokio::select! {
        _ = IntoFuture::into_future(sending) => panic!("the upload ended before it was cancelled"),
        () = openings.gave.notified() => {}
    }

    assert_eq!(openings.all_released().await, 1);
    assert!(gateway.arrived().is_empty(), "nothing arrived whole");
}

/// An empty source reports its start and then that none of its bytes are
/// left to send, before the upload resolves.
#[tokio::test]
async fn an_empty_source_reports_its_start_and_then_a_bytes_report_of_none() {
    let gateway = Scripted::start(vec![Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);

    let (reports, created) = reported(
        HttpContentTransport::new(&transport).put_binary(upload_of(byte_source_of(Bytes::new()))),
    )
    .await;
    let created = created.expect("the upload is accepted");

    assert_eq!(
        reports,
        [
            UploadProgress::Started(UploadProgressStarted {
                total_bytes: Some(0),
                ..UploadProgressStarted::new()
            }),
            UploadProgress::Progress(UploadProgressProgress {
                total_bytes: Some(0),
                ..UploadProgressProgress::new(0)
            }),
            UploadProgress::Finished(UploadProgressFinished::new(created.resource_id)),
        ]
    );
}

/// A file of this test's own, removed when it is dropped.
struct Scratch(PathBuf);

impl Scratch {
    fn new() -> Scratch {
        Scratch(std::env::temp_dir().join(format!("xynolog-upload-{}", uuid::Uuid::new_v4())))
    }

    /// A file holding `bytes`.
    fn holding(bytes: &[u8]) -> Scratch {
        let scratch = Scratch::new();
        std::fs::write(&scratch.0, bytes).expect("the file is written");
        scratch
    }
}

impl Drop for Scratch {
    fn drop(&mut self) {
        let _ = std::fs::remove_file(&self.0).or_else(|_| std::fs::remove_dir(&self.0));
    }
}

/// How many of this process's open files are `path`, by `/proc/self/fd`.
#[cfg(target_os = "linux")]
fn opened(path: &Path) -> usize {
    std::fs::read_dir("/proc/self/fd")
        .expect("this process's open files are listed")
        .filter_map(Result::ok)
        .filter(|open| std::fs::read_link(open.path()).is_ok_and(|open| open == path))
        .count()
}

/// Waits for every opening of `path` to be closed. A file is closed once
/// the read it was lent to has ended, which may be after the upload has.
#[cfg(target_os = "linux")]
async fn all_closed(path: &Path) {
    tokio::time::timeout(Duration::from_secs(5), async {
        while opened(path) > 0 {
            tokio::time::sleep(Duration::from_millis(10)).await;
        }
    })
    .await
    .unwrap_or_else(|_| panic!("{} of its openings still open", opened(path)));
}

/// A held file is sent with its size as its length and as the upload's
/// total, and a sending again opens it afresh and reads it from its first
/// byte; what the SDK opened is closed once the upload has succeeded.
#[tokio::test]
async fn a_held_file_is_sent_at_its_size_and_read_from_its_first_byte_when_sent_again() {
    let gateway = Scripted::start(vec![Answer::Unanswered, Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);
    let bytes: Bytes = (0..300 * 1024).map(|i| (i % 251) as u8).collect();
    let file = Scratch::holding(&bytes);

    let (reports, created) = reported(
        HttpContentTransport::new(&transport)
            .put_binary(upload_of(ByteSource::Held(file.0.clone()))),
    )
    .await;
    let created = created.expect("the second sending is accepted");

    assert_eq!(created.resource_id, "uploaded");
    let arrived = gateway.arrived();
    sent_once_more(&arrived);
    assert_eq!(
        arrived[1].length,
        Some(arrived[1].body.len()),
        "its length is stated"
    );
    assert!(
        sends(&arrived[1], &bytes),
        "every byte is sent, from the first"
    );
    let size = bytes.len() as u64;
    assert_eq!(
        sent_of(&reports, Some(size), &created.resource_id),
        size,
        "its total is its size, and the last report is every byte"
    );
    #[cfg(target_os = "linux")]
    all_closed(&file.0).await;
}

/// One upload has one length, the size its held file has as it begins: a
/// file resized after a sending that went unanswered is another size when
/// it is to be sent again, so the upload fails as its source's failure,
/// `error`, reported on the error stream and not sent again, and every
/// total it reported is the size it began with.
#[tokio::test]
async fn a_held_file_resized_after_an_unanswered_sending_fails_the_upload_and_is_not_sent_again() {
    let began_with: &[u8] = b"held, then resized under its upload";
    let resized_to: &[u8] = b"held, then resized under its upload, and longer for it";
    let file = Scratch::holding(began_with);
    let resized = file.0.clone();
    let gateway = Scripted::start(vec![Answer::UnansweredAfter(Box::new(move || {
        std::fs::write(&resized, resized_to).expect("the file is rewritten");
    }))])
    .await;
    let transport = transport(gateway.origin.clone(), None);
    let mut failures = transport.failures();

    let (reports, failed) = reported(
        HttpContentTransport::new(&transport)
            .put_binary(upload_of(ByteSource::Held(file.0.clone()))),
    )
    .await;
    let failed = failed.expect_err("the upload fails");

    let size = began_with.len() as u64;
    assert_eq!(failed.code, TransportErrorCode::Error);
    assert_eq!(failed.status, None);
    assert_eq!(
        failed.message,
        format!(
            "the upload's source failed: it is {} bytes, not the {size} it states",
            resized_to.len()
        )
    );
    assert!(failed.cause.is_none());
    told_its_failure(&mut failures, &failed).await;
    tokio::time::sleep(REQUEST_RETRY_PAUSE * 3).await;
    assert_eq!(gateway.began(), 1, "it is not sent again");
    assert_eq!(
        reports.first(),
        Some(&UploadProgress::Started(UploadProgressStarted {
            total_bytes: Some(size),
            ..UploadProgressStarted::new()
        })),
        "its total is the size it began with"
    );
    assert!(reports.len() > 1, "the first sending reports what it sent");
    for report in &reports[1..] {
        let UploadProgress::Progress(report) = report else {
            panic!("an upload that fails reports only what is sent after its start: {report:?}");
        };
        assert_eq!(report.total_bytes, Some(size), "every total is the first");
    }
    #[cfg(target_os = "linux")]
    all_closed(&file.0).await;
}

/// A held file that cannot be opened fails the upload before anything is
/// sent: it begins stating no length, then fails as `error`, its cause the
/// file's own `std::io::Error`, reported on the error stream, and is not
/// sent again.
#[tokio::test]
async fn a_held_file_that_cannot_be_opened_fails_as_error_with_its_cause_and_nothing_is_sent() {
    let gateway = Scripted::start(Vec::new()).await;
    let transport = transport(gateway.origin.clone(), None);
    let mut failures = transport.failures();
    let missing = Scratch::new();

    let (reports, failed) = reported(
        HttpContentTransport::new(&transport)
            .put_binary(upload_of(ByteSource::Held(missing.0.clone()))),
    )
    .await;
    let failed = failed.expect_err("the upload fails");

    assert_eq!(failed.code, TransportErrorCode::Error);
    assert_eq!(failed.status, None);
    assert!(
        failed.message.starts_with(&format!(
            "the upload's source failed: {} could not be opened",
            missing.0.display()
        )),
        "{}",
        failed.message
    );
    let cause = failed
        .cause
        .as_deref()
        .and_then(|cause| cause.downcast_ref::<std::io::Error>())
        .expect("its cause is the file's error");
    assert_eq!(cause.kind(), std::io::ErrorKind::NotFound);
    assert!(std::error::Error::source(&failed).is_some_and(|source| source.is::<std::io::Error>()));
    told_its_failure(&mut failures, &failed).await;
    assert_eq!(
        reports,
        vec![UploadProgress::Started(UploadProgressStarted::new())],
        "it begins stating no length"
    );
    tokio::time::sleep(REQUEST_RETRY_PAUSE * 3).await;
    assert_eq!(gateway.began(), 0, "nothing is sent");
}

/// A held file that opens and is not a regular file, here a directory,
/// cannot be opened as one, on every platform alike: the upload begins
/// stating no length, then fails as `error` with no cause, reported on the
/// error stream, and nothing is sent. What was opened is closed.
#[tokio::test]
async fn a_held_directory_is_not_a_regular_file_and_nothing_is_sent() {
    let gateway = Scripted::start(Vec::new()).await;
    let transport = transport(gateway.origin.clone(), None);
    let mut failures = transport.failures();
    let directory = Scratch::new();
    std::fs::create_dir(&directory.0).expect("the directory is made");

    let (reports, failed) = reported(
        HttpContentTransport::new(&transport)
            .put_binary(upload_of(ByteSource::Held(directory.0.clone()))),
    )
    .await;
    let failed = failed.expect_err("the upload fails");

    assert_eq!(failed.code, TransportErrorCode::Error);
    assert_eq!(failed.status, None);
    assert_eq!(
        failed.message,
        format!(
            "the upload's source failed: {} could not be opened: it is not a regular file",
            directory.0.display()
        )
    );
    assert!(failed.cause.is_none(), "{:?}", failed.cause);
    told_its_failure(&mut failures, &failed).await;
    assert_eq!(
        reports,
        vec![UploadProgress::Started(UploadProgressStarted::new())],
        "it begins stating no length"
    );
    tokio::time::sleep(REQUEST_RETRY_PAUSE * 3).await;
    assert_eq!(gateway.began(), 0, "nothing is sent");
    #[cfg(target_os = "linux")]
    all_closed(&directory.0).await;
}

/// A stand-in gateway that reads an upload's head and the first `first`
/// bytes of its body, says so, and reads no more of it until it is let go
/// on; then it reads to the end of the connection and answers nothing. A
/// body it holds back stays where the client is sending it. Anything else
/// it reads to the end, answering nothing.
struct Stalling {
    origin: String,
    began: Arc<Notify>,
    go_on: Arc<Notify>,
    /// How many uploads began to arrive.
    uploads: Arc<AtomicUsize>,
    serving: tokio::task::JoinHandle<()>,
}

impl Stalling {
    async fn start(first: usize) -> Stalling {
        // A receive buffer set before the gateway listens is each accepted
        // connection's, and the kernel no longer grows it.
        let socket = tokio::net::TcpSocket::new_v4().unwrap();
        socket
            .set_recv_buffer_size(GATEWAY_RECEIVE_BUFFER as u32)
            .unwrap();
        socket.bind("127.0.0.1:0".parse().unwrap()).unwrap();
        let listener = socket.listen(16).unwrap();
        let origin = format!("http://{}", listener.local_addr().unwrap());
        let began = Arc::new(Notify::new());
        let go_on = Arc::new(Notify::new());
        let uploads = Arc::new(AtomicUsize::new(0));
        let serving = tokio::spawn({
            let (began, go_on, uploads) = (began.clone(), go_on.clone(), uploads.clone());
            async move {
                while let Ok((connection, _)) = listener.accept().await {
                    let (began, go_on, uploads) = (began.clone(), go_on.clone(), uploads.clone());
                    tokio::spawn(async move {
                        let mut connection = BufReader::new(connection);
                        let mut target = String::new();
                        if connection.read_line(&mut target).await.unwrap_or(0) == 0 {
                            return;
                        }
                        if !target.starts_with("POST /resources ") {
                            let _ = tokio::io::copy(&mut connection, &mut tokio::io::sink()).await;
                            return;
                        }
                        uploads.fetch_add(1, Ordering::SeqCst);
                        loop {
                            let mut line = String::new();
                            match connection.read_line(&mut line).await {
                                Ok(0) | Err(_) => return,
                                Ok(_) if line == "\r\n" => break,
                                Ok(_) => {}
                            }
                        }
                        let mut body = vec![0; first];
                        if connection.read_exact(&mut body).await.is_err() {
                            return;
                        }
                        began.notify_one();
                        go_on.notified().await;
                        let _ = tokio::io::copy(&mut connection, &mut tokio::io::sink()).await;
                    });
                }
            }
        });
        Stalling {
            origin,
            began,
            go_on,
            uploads,
            serving,
        }
    }
}

impl Drop for Stalling {
    fn drop(&mut self) {
        self.serving.abort();
    }
}

/// What `Stalling` asks the kernel to give each connection it accepts to
/// receive into.
const GATEWAY_RECEIVE_BUFFER: usize = 64 * 1024;

/// How much of an upload's body `Stalling` reads before it stalls.
const STALLED_AT: usize = 64 * 1024;

/// Larger than all that can lie between a sending and a gateway that reads
/// no more of it, so a sending is still reading it when it stalls, however
/// slowly the host runs: hyper takes the next piece of a body only once its
/// write buffer has room, so what is drawn ahead of the gateway is what the
/// buffers on the way hold (`between_a_sending_and_a_stalled_gateway`).
const STALLED_FILE: usize = 32 * 1024 * 1024;

/// The most that can lie between a sending and a `Stalling` gateway that
/// reads no more of it: the client's send buffer, which the kernel grows to
/// at most the greatest `tcp_wmem` states; the gateway's receive buffer,
/// which the kernel doubles; the `read` bytes the gateway has read; and a
/// mebibyte for hyper's write buffer (at most 408 KiB, and 16 pieces, before
/// it takes another), the piece on its way to it, and the file's read ahead.
#[cfg(target_os = "linux")]
fn between_a_sending_and_a_stalled_gateway(read: usize) -> usize {
    let tcp_wmem = std::fs::read_to_string("/proc/sys/net/ipv4/tcp_wmem")
        .expect("the kernel states its send buffers");
    let greatest_send_buffer: usize = tcp_wmem
        .split_whitespace()
        .nth(2)
        .and_then(|greatest| greatest.parse().ok())
        .unwrap_or_else(|| panic!("tcp_wmem states no greatest size: {tcp_wmem}"));
    greatest_send_buffer + 2 * GATEWAY_RECEIVE_BUFFER + read + 1024 * 1024
}

/// Where each of this process's openings of `path` is reading, by
/// `/proc/self/fdinfo`.
#[cfg(target_os = "linux")]
fn read_to(path: &Path) -> Vec<u64> {
    std::fs::read_dir("/proc/self/fd")
        .expect("this process's open files are listed")
        .filter_map(Result::ok)
        .filter(|open| std::fs::read_link(open.path()).is_ok_and(|open| open == path))
        .filter_map(|open| {
            let info =
                std::fs::read_to_string(Path::new("/proc/self/fdinfo").join(open.file_name()))
                    .ok()?;
            info.lines()
                .find_map(|line| line.strip_prefix("pos:"))
                .map(|pos| pos.trim().parse().expect("a file position is a number"))
        })
        .collect()
}

/// An upload cancelled while its connection is stalled mid-body, the
/// gateway reading no more of it, releases its source's opening when it is
/// cancelled, not when the connection lets the body go.
#[tokio::test]
async fn an_upload_cancelled_while_its_connection_is_stalled_releases_its_opening() {
    let gateway = Stalling::start(STALLED_AT).await;
    let transport = transport(gateway.origin.clone(), None);
    let bytes = Bytes::from(vec![5u8; STALLED_FILE]);
    let (source, openings) = counted(Some(STALLED_FILE as u64), move || {
        Box::pin(pieces_of(bytes.clone()))
    });
    let mut sending = Box::pin(IntoFuture::into_future(
        HttpContentTransport::new(&transport).put_binary(upload_of(source)),
    ));

    tokio::select! {
        _ = &mut sending => panic!("the upload ended before it was cancelled"),
        () = gateway.began.notified() => {}
    }
    assert_eq!(
        openings.opened.load(Ordering::SeqCst),
        1,
        "the source is opened once"
    );
    assert_eq!(
        openings.released.load(Ordering::SeqCst),
        0,
        "its opening is held"
    );
    // Dropping the upload is its cancelling. The gateway is never let go
    // on, so it holds the connection still.
    drop(sending);

    assert_eq!(openings.all_released().await, 1);
    assert_eq!(openings.released.load(Ordering::SeqCst), 1);
}

/// `bytes` a piece of 64 KiB at a time.
fn pieces_of(bytes: Bytes) -> impl futures::Stream<Item = Result<Bytes, TransportError>> {
    futures::stream::iter(
        (0..bytes.len())
            .step_by(64 * 1024)
            .map(move |start| Ok(bytes.slice(start..bytes.len().min(start + 64 * 1024)))),
    )
}

/// A held file whose size changes while it is being sent gives other than
/// the length its sending opened it at, and the upload fails as that
/// source's failure, `error`, not sent again; what was opened is closed.
#[tokio::test]
async fn a_held_file_whose_size_changes_mid_send_fails_as_a_length_mismatch() {
    for (change, said) in [("truncated", "of the"), ("grown", "it gave more than the")] {
        let gateway = Stalling::start(STALLED_AT).await;
        let transport = transport(gateway.origin.clone(), None);
        let file = Scratch::holding(&vec![5u8; STALLED_FILE]);
        let sending = tokio::spawn(IntoFuture::into_future(
            HttpContentTransport::new(&transport)
                .put_binary(upload_of(ByteSource::Held(file.0.clone()))),
        ));

        gateway.began.notified().await;
        // The gateway has read the head, at most a line buffer's 8 KiB past
        // it, and STALLED_AT of the body.
        #[cfg(target_os = "linux")]
        {
            let between = between_a_sending_and_a_stalled_gateway(STALLED_AT + 8 * 1024);
            assert!(
                STALLED_FILE > between,
                "{STALLED_FILE} bytes is no more than the {between} that can lie between a sending and its gateway"
            );
            let reading = read_to(&file.0);
            assert!(
                reading.len() == 1 && reading[0] < STALLED_FILE as u64,
                "{change}: the sending is to be still reading the file, and reads it at {reading:?}"
            );
        }
        let changed = std::fs::OpenOptions::new()
            .append(true)
            .open(&file.0)
            .expect("the file opens to be changed");
        match change {
            "truncated" => changed.set_len(0),
            _ => std::io::Write::write_all(&mut &changed, b"one byte more"),
        }
        .expect("the file is changed");
        drop(changed);
        gateway.go_on.notify_one();
        let failed = tokio::time::timeout(Duration::from_secs(30), sending)
            .await
            .expect("the upload ends")
            .expect("the upload's task ends")
            .expect_err("the upload fails");

        assert_eq!(failed.code, TransportErrorCode::Error, "{change}");
        assert!(
            failed.message.starts_with("the upload's source failed: ")
                && failed.message.contains(said)
                && failed
                    .message
                    .contains(&format!("{STALLED_FILE} bytes it states")),
            "{change}: {}",
            failed.message
        );
        // The upload ended on its first sending's failure, which states
        // that sending's length: nothing sends it again.
        assert_eq!(
            gateway.uploads.load(Ordering::SeqCst),
            1,
            "{change}: it is not sent again"
        );
        #[cfg(target_os = "linux")]
        all_closed(&file.0).await;
    }
}

/// An upload of a held file cancelled while its body is being sent closes
/// what it opened.
#[tokio::test]
async fn an_upload_of_a_held_file_cancelled_mid_body_closes_what_it_opened() {
    let gateway = Stalling::start(STALLED_AT).await;
    let transport = transport(gateway.origin.clone(), None);
    let file = Scratch::holding(&vec![5u8; STALLED_FILE]);
    let mut sending = Box::pin(IntoFuture::into_future(
        HttpContentTransport::new(&transport)
            .put_binary(upload_of(ByteSource::Held(file.0.clone()))),
    ));

    tokio::select! {
        _ = &mut sending => panic!("the upload ended before it was cancelled"),
        () = gateway.began.notified() => {}
    }
    #[cfg(target_os = "linux")]
    assert_eq!(opened(&file.0), 1, "the sending holds the file open");
    // Dropping the upload is its cancelling.
    drop(sending);

    #[cfg(target_os = "linux")]
    all_closed(&file.0).await;
}

/// A further file whose bytes are `source`'s.
fn further(source: ByteSource) -> PutRepresentationRequest {
    PutRepresentationRequest::new(
        source,
        "application/vnd.apple.drawing",
        AddedRepresentationRole::Source,
        "file://uploads/of-a-source.drawing",
    )
}

/// An upload of `source` as a resource's display, and of `others` as its
/// further files.
fn upload_with(
    source: ByteSource,
    others: impl IntoIterator<Item = ByteSource>,
) -> PutBinaryRequest {
    PutBinaryRequest {
        representations: Some(others.into_iter().map(further).collect()),
        ..upload_of(source)
    }
}

/// `bytes` as a source that states their length, given a piece at a time.
fn sized_source(bytes: &Bytes) -> (ByteSource, Arc<Openings>) {
    counted(Some(bytes.len() as u64), {
        let bytes = bytes.clone();
        move || Box::pin(pieces_of(bytes.clone()))
    })
}

/// An upload of several files sends each one's bytes unchanged, in their
/// order, and counts them as one: its total is all of theirs, and what it
/// reports never falls, though it is sent twice, each file opened afresh for
/// each sending and released.
#[tokio::test]
async fn an_upload_of_several_files_sends_each_and_counts_them_as_one_over_both_sendings() {
    let gateway = Scripted::start(vec![Answer::Unanswered, Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);
    let files = [
        Bytes::from(vec![1u8; 150 * 1024]),
        Bytes::from(vec![2u8; 100 * 1024]),
        Bytes::from_static(b"the last file"),
    ];
    let total: usize = files.iter().map(Bytes::len).sum();
    let [display, first, second] = files.each_ref().map(sized_source);

    let (reports, created) = reported(
        HttpContentTransport::new(&transport)
            .put_binary(upload_with(display.0, [first.0, second.0])),
    )
    .await;
    let created = created.expect("the second sending is accepted");

    for openings in [display.1, first.1, second.1] {
        assert_eq!(openings.all_released().await, 2);
    }
    let arrived = gateway.arrived();
    sent_once_more(&arrived);
    assert_eq!(
        arrived[1].length,
        Some(arrived[1].body.len()),
        "the whole body's length is stated"
    );
    let places = files.each_ref().map(|file| {
        arrived[1]
            .body
            .windows(file.len())
            .position(|window| window == file)
            .expect("every byte of each file is sent")
    });
    assert!(places.is_sorted(), "in the order given: {places:?}");
    let total = total as u64;
    assert_eq!(
        sent_of(&reports, Some(total), &created.resource_id),
        total,
        "the last report is every byte of every file"
    );
}

/// One file whose source states no length leaves the whole upload without
/// one: no total is reported, and the body states no length.
#[tokio::test]
async fn an_upload_of_several_files_one_of_no_stated_length_reports_no_total() {
    let gateway = Scripted::start(vec![Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);
    let (stated, unstated) = (
        Bytes::from_static(b"of a stated length"),
        Bytes::from_static(b"of none that is known"),
    );
    let (source, openings) = unsized_source(unstated.clone());

    let (reports, created) = reported(
        HttpContentTransport::new(&transport)
            .put_binary(upload_with(byte_source_of(stated.clone()), [source])),
    )
    .await;
    let created = created.expect("the upload is accepted");

    assert_eq!(openings.all_released().await, 1);
    let [sending] = gateway.arrived().try_into().expect("one sending");
    assert_eq!(sending.length, None, "no length is stated");
    assert!(sends(&sending, &stated) && sends(&sending, &unstated));
    assert_eq!(
        sent_of(&reports, None, &created.resource_id),
        (stated.len() + unstated.len()) as u64
    );
}

/// A further file's source that fails as it is read ends the upload as a
/// display's does, and releases what was opened of every file.
#[tokio::test]
async fn a_further_file_whose_source_fails_ends_the_upload_and_every_opening_is_released() {
    let gateway = Scripted::start(Vec::new()).await;
    let transport = transport(gateway.origin.clone(), None);
    let mut failures = transport.failures();
    let bytes = Bytes::from_static(b"read whole");
    let (display, of_display) = sized_source(&bytes);
    let (fails, of_failing) = failing_source(None);
    let (never_read, of_never_read) = sized_source(&bytes);

    let failed = HttpContentTransport::new(&transport)
        .put_binary(upload_with(display, [fails, never_read]))
        .await
        .expect_err("the upload fails");

    assert_eq!(failed.code, TransportErrorCode::Error);
    assert_eq!(
        std::error::Error::source(&failed).map(ToString::to_string),
        Some("the disk failed".to_owned())
    );
    told_its_failure(&mut failures, &failed).await;
    for openings in [of_display, of_failing, of_never_read] {
        assert_eq!(openings.all_released().await, 1, "it is not sent again");
    }
    assert!(gateway.arrived().is_empty(), "no upload arrived whole");
}

/// A further file that cannot be opened fails the upload before anything is
/// sent, as a display does, and releases what was opened before it.
#[tokio::test]
async fn a_further_file_that_cannot_be_opened_fails_the_upload_and_nothing_is_sent() {
    let gateway = Scripted::start(Vec::new()).await;
    let transport = transport(gateway.origin.clone(), None);
    let missing = Scratch::new();
    let (display, openings) = sized_source(&Bytes::from_static(b"never sent"));

    let (reports, failed) = reported(
        HttpContentTransport::new(&transport)
            .put_binary(upload_with(display, [ByteSource::Held(missing.0.clone())])),
    )
    .await;
    let failed = failed.expect_err("the upload fails");

    assert_eq!(failed.code, TransportErrorCode::Error);
    assert_eq!(
        reports,
        vec![UploadProgress::Started(UploadProgressStarted::new())],
        "it begins stating no length"
    );
    assert_eq!(openings.all_released().await, 1);
    tokio::time::sleep(REQUEST_RETRY_PAUSE * 3).await;
    assert_eq!(gateway.began(), 0, "nothing is sent");
}

/// An upload of each file `stated` describes, by its format and what it was
/// made with, fails as `error` with the refusal beside them, whether the file
/// is the display, a further file or one added to a resource. It is reported
/// on the error stream, before a source is opened or anything is sent.
async fn fails_before_it_begins(
    stated: impl IntoIterator<Item = (&'static str, Option<Vec<Instrument>>, String)>,
) {
    let gateway = Scripted::start(Vec::new()).await;
    let transport = transport(gateway.origin.clone(), None);
    let mut failures = transport.failures();
    let content = HttpContentTransport::new(&transport);
    for (format, instrument, refusal) in stated {
        let (source, openings) = sized_source(&Bytes::from_static(b"never sent"));
        let of_the_display = PutBinaryRequest {
            format: format.to_owned(),
            instrument: instrument.clone(),
            ..upload_of(source.clone())
        };
        let added = PutRepresentationRequest {
            format: format.to_owned(),
            instrument,
            ..further(source.clone())
        };
        let of_a_further_file = PutBinaryRequest {
            representations: Some(vec![added.clone()]),
            ..upload_of(source)
        };
        let (display_reports, display) = reported(content.put_binary(of_the_display)).await;
        let (further_reports, further) = reported(content.put_binary(of_a_further_file)).await;
        let (added_reports, added) =
            reported(content.put_representation(&as_id("res-1"), added)).await;
        for (reports, failed) in [
            (display_reports, display.expect_err("the display's")),
            (further_reports, further.expect_err("a further file's")),
            (added_reports, added.expect_err("an added file's")),
        ] {
            assert_eq!(failed.code, TransportErrorCode::Error);
            assert_eq!(failed.message, refusal);
            assert_eq!(reports, Vec::new());
            told_its_failure(&mut failures, &failed).await;
        }
        assert_eq!(openings.all_released().await, 0, "no source is opened");
    }
    tokio::time::sleep(REQUEST_RETRY_PAUSE * 3).await;
    assert_eq!(gateway.began(), 0, "nothing is sent");
}

/// A format that holds a line break would write a header of its own in its
/// file's part.
#[tokio::test]
async fn an_upload_of_a_file_whose_format_holds_a_line_break_fails_before_it_begins() {
    fails_before_it_begins(
        ["text/plain\r\nX-Part: 1", "text/plain\nX-Part: 1", "\r"].map(|broken| {
            let refusal = format!("the format {broken:?} holds a line break");
            (broken, None, refusal)
        }),
    )
    .await;
}

/// A NaN or an infinity has no JSON text, so what a file was made with is not
/// written with one.
#[tokio::test]
async fn an_upload_of_a_file_whose_instrument_holds_no_json_number_fails_before_it_begins() {
    fails_before_it_begins([f64::NAN, f64::INFINITY, f64::NEG_INFINITY].map(|number| {
        let model = Instrument {
            settings: Some(
                [(
                    "temperature".to_owned(),
                    InstrumentSettingsValue::Number(number),
                )]
                .into(),
            ),
            ..Instrument::new("a-model")
        };
        let refusal = format!(
            "an upload that does not serialize: {number} is no JSON number: JSON has no text for a \
             NaN or an infinity (RFC 8785 § 3.2.2.3)"
        );
        ("text/plain", Some(vec![model]), refusal)
    }))
    .await;
}

/// Each file has one length for the whole upload: a further held file of
/// another size when the upload is to be sent again fails it, though the
/// other's change of size leaves the total as it was.
#[tokio::test]
async fn a_further_held_file_resized_after_an_unanswered_sending_fails_the_upload() {
    let files = [
        Scratch::holding(b"ten bytes!"),
        Scratch::holding(b"twelve bytes"),
    ];
    let [first, second] = files.each_ref().map(|file| file.0.clone());
    let gateway = Scripted::start(vec![Answer::UnansweredAfter(Box::new(move || {
        std::fs::write(&first, b"twelve bytes").expect("the first is rewritten");
        std::fs::write(&second, b"ten bytes!").expect("the second is rewritten");
    }))])
    .await;
    let transport = transport(gateway.origin.clone(), None);
    let further = files
        .each_ref()
        .map(|file| ByteSource::Held(file.0.clone()));

    let failed = HttpContentTransport::new(&transport)
        .put_binary(upload_with(byte_source_of("the display"), further))
        .await
        .expect_err("the upload fails");

    assert_eq!(
        failed.message,
        "the upload's source failed: it is 12 bytes, not the 10 it states"
    );
    assert_eq!(gateway.began(), 1, "it is not sent again");
}

/// A file added to a resource is an upload as any other: sent to the
/// resource's representations, once more after a status that promises
/// recovery and once with a renewed credential, each time with its one key,
/// fields and bytes. It reports its progress, and gives what the gateway
/// answers.
#[tokio::test]
async fn a_file_added_to_a_resource_is_sent_again_and_renewed_as_an_upload_is_and_gives_the_answer()
{
    let gateway = Scripted::start(vec![
        Answer::Refused(503),
        Answer::Refused(401),
        Answer::Accepted,
    ])
    .await;
    let renews = Arc::new(Renews::default());
    let transport = transport(gateway.origin.clone(), Some(renews.clone()));
    let bytes: Bytes = (0..100 * 1024).map(|i| (i % 251) as u8).collect();
    let (source, openings) = sized_source(&bytes);

    let (reports, added) = reported(
        HttpContentTransport::new(&transport).put_representation(&as_id("res-1"), further(source)),
    )
    .await;

    let added = added.expect("the third sending is accepted");
    let answered: AddRepresentationResponse =
        serde_json::from_value(json!({ "representation": held_before() })).expect("an answer");
    assert_eq!(added, answered, "the whole answer, as the gateway gave it");
    assert_eq!(openings.all_released().await, 3);
    let arrived = gateway.arrived();
    assert_eq!(
        arrived
            .iter()
            .filter_map(|sending| sending.credential.as_deref())
            .collect::<Vec<_>>(),
        ["Bearer first", "Bearer first", "Bearer second"]
    );
    assert_eq!(*renews.0.lock().unwrap(), [Some("first".to_owned())]);
    let first = &arrived[0];
    assert_eq!(first.target, OF_A_REPRESENTATION);
    assert!(first.key.is_some(), "an upload carries a key");
    assert_eq!(first.length, Some(first.body.len()), "its length is stated");
    assert!(sends(first, &bytes), "every byte is sent");
    for again in &arrived[1..] {
        assert_eq!(
            again,
            &Sending {
                credential: again.credential.clone(),
                ..first.clone()
            },
            "it is sent again with its key, fields and bytes"
        );
    }
    let size = bytes.len() as u64;
    assert_eq!(
        sent_of(&reports, Some(size), &as_id("res-1")),
        size,
        "it reports every byte, and ends with the resource added to"
    );
}

/// What each part of a form sent whole is named, and what it holds.
fn parts_of(sending: &Sending) -> Vec<(String, String)> {
    let body = std::str::from_utf8(&sending.body).expect("the form is text");
    let boundary = body.split("\r\n").next().expect("a form begins with one");
    body.split(boundary)
        .filter_map(|part| part.split_once("\r\n\r\n"))
        .map(|(headers, held)| {
            let (_, named) = headers.split_once(" name=\"").expect("a part is named");
            let (name, _) = named.split_once('"').expect("a name ends");
            let held = held.strip_suffix("\r\n").expect("a part ends");
            (name.to_owned(), held.to_owned())
        })
        .collect()
}

/// An anchored text is sent where a file of its resource is, with the format
/// and the role every one has, and what its caller stated and nothing else. An
/// empty language is none.
#[tokio::test]
async fn an_anchored_text_is_sent_to_its_resource_with_what_was_stated_of_it() {
    let gateway = Scripted::start(vec![Answer::Accepted, Answer::Accepted]).await;
    let transport = transport(gateway.origin.clone(), None);
    let content = HttpContentTransport::new(&transport);
    let packed = r#"{"declined":"no-text-layer"}"#;
    let least = PutAnchoredTextRequest::new(byte_source_of(packed), "9f86");
    let whole = PutAnchoredTextRequest {
        replaces: Some("ef0e".to_owned()),
        job_id: Some("job-1".parse().expect("a job's id")),
        attempt: Some(JobAttempt(2)),
        language: Some("en".to_owned()),
        instrument: Some(vec![Instrument::new("a reader")]),
        ..least.clone()
    };
    for request in [
        PutAnchoredTextRequest {
            language: Some(String::new()),
            ..least
        },
        whole,
    ] {
        content
            .put_anchored_text(&as_id("res-1"), request)
            .await
            .expect("it is added");
    }

    let arrived = gateway.arrived();
    for sending in &arrived {
        assert_eq!(sending.target, OF_A_REPRESENTATION);
        assert!(sending.key.is_some(), "an upload carries a key");
    }
    let sent = |more: &[(&str, &str)]| {
        let mut parts: Vec<(String, String)> = [
            ("file", packed),
            ("format", "application/vnd.xynolog.anchored-text+json"),
            ("rel", "anchored-text"),
            ("contentChecksum", "9f86"),
        ]
        .iter()
        .chain(more)
        .map(|(name, held)| ((*name).to_owned(), (*held).to_owned()))
        .collect();
        parts.sort();
        parts
    };
    let sorted = |sending| {
        let mut parts = parts_of(sending);
        parts.sort();
        parts
    };
    assert_eq!(
        arrived.iter().map(sorted).collect::<Vec<_>>(),
        [
            sent(&[]),
            sent(&[
                ("replaces", "ef0e"),
                ("jobId", "job-1"),
                ("attempt", "2"),
                ("language", "en"),
                ("instrument", r#"[{"name":"a reader"}]"#),
            ]),
        ]
    );
}

/// A message, its bytes given by `source`.
fn message(source: ByteSource) -> PutMessageRequest {
    PutMessageRequest {
        run_id: Some("run-1".parse().expect("a run's id")),
        ..PutMessageRequest::new("In the hills", source, "text/markdown")
    }
}

/// A text a model is given, its bytes given by `source`.
fn instructions(source: ByteSource) -> PutGivenTextRequest {
    PutGivenTextRequest {
        made_as: GivenTextKind::Instructions,
        file: source,
    }
}

/// A message's path names it, so it carries no key and is sent once more all
/// the same, after a status that promises recovery and with a renewed
/// credential: the same fields and bytes to the same turn.
#[tokio::test]
async fn a_message_carries_no_key_and_is_sent_again_to_its_turn() {
    let gateway = Scripted::start(vec![
        Answer::Refused(503),
        Answer::Refused(401),
        Answer::Accepted,
    ])
    .await;
    let renews = Arc::new(Renews::default());
    let transport = transport(gateway.origin.clone(), Some(renews));
    let bytes = Bytes::from_static(b"It begins in the hills.");
    let (source, openings) = sized_source(&bytes);

    let (reports, said) = reported(HttpContentTransport::new(&transport).put_message(
        &"c-1".parse().expect("a conversation's id"),
        &"t-1".parse().expect("a turn's id"),
        message(source),
    ))
    .await;

    let said = said.expect("the third sending is accepted");
    assert_eq!(said.resource_id, "uploaded");
    assert_eq!(openings.all_released().await, 3);
    let arrived = gateway.arrived();
    assert_eq!(arrived.len(), 3);
    let first = &arrived[0];
    assert_eq!(first.target, OF_A_MESSAGE);
    assert_eq!(first.key, None, "a message carries no key");
    assert!(sends(first, &bytes), "every byte is sent");
    for again in &arrived[1..] {
        assert_eq!(
            again,
            &Sending {
                credential: again.credential.clone(),
                ..first.clone()
            },
            "it is sent again with its fields and bytes"
        );
    }
    let size = bytes.len() as u64;
    assert_eq!(sent_of(&reports, Some(size), &said.resource_id), size);
}

/// A text a model is given is neither keyed nor put, so the client does not
/// send it again when it cannot tell whether it arrived. A refused credential
/// says it did not, and it is sent again with a renewed one.
#[tokio::test]
async fn a_given_text_is_sent_again_only_with_a_renewed_credential() {
    for (script, status) in [
        (vec![Answer::Refused(503)], Some(503)),
        (vec![Answer::Unanswered], None),
    ] {
        let gateway = Scripted::start(script).await;
        let transport = transport(gateway.origin.clone(), None);
        let failed = HttpContentTransport::new(&transport)
            .put_given_text(instructions(byte_source_of("Answer in one sentence.")))
            .await
            .expect_err("it is not sent again");
        assert_eq!(failed.status, status);
        assert_eq!(failed.code, TransportErrorCode::Unavailable);
        assert_eq!(gateway.arrived().len(), 1);
    }

    let gateway = Scripted::start(vec![Answer::Refused(401), Answer::Accepted]).await;
    let renews = Arc::new(Renews::default());
    let transport = transport(gateway.origin.clone(), Some(renews));
    let given = HttpContentTransport::new(&transport)
        .put_given_text(instructions(byte_source_of("Answer in one sentence.")))
        .await
        .expect("the second sending is accepted");
    assert_eq!(given.resource_id, "uploaded");
    let arrived = gateway.arrived();
    assert_eq!(arrived.len(), 2);
    for sending in &arrived {
        assert_eq!(sending.target, OF_A_GIVEN_TEXT);
        assert_eq!(sending.key, None, "a given text carries no key");
    }
}

/// A file refused is not sent again, and only its last sending's failure is
/// reported.
#[tokio::test]
async fn a_file_added_to_a_resource_and_refused_reports_its_last_failure_alone() {
    let gateway = Scripted::start(vec![Answer::Refused(503), Answer::Refused(409)]).await;
    let transport = transport(gateway.origin.clone(), None);
    let mut failures = transport.failures();

    let refused = HttpContentTransport::new(&transport)
        .put_representation(&as_id("res-1"), further(byte_source_of("strokes")))
        .await
        .expect_err("another file is at its place");

    assert_eq!(refused.status, Some(409));
    told_its_failure(&mut failures, &refused).await;
    assert_eq!(gateway.arrived().len(), 2);
}

/// The bus log says of an upload what it states of itself, and how many bytes
/// all its files are together: nothing of a size when the source of one
/// states no length.
#[tokio::test]
async fn an_upload_is_logged_with_what_it_states_and_the_size_of_all_its_files_or_none() {
    /// Where these uploads go, and no other test's here does: the log is the
    /// process's.
    const LOGGED: &str = "file://uploads/logged";
    /// What no other test's message here is called, for the same reason.
    const LOGGED_MESSAGE: &str = "A message that is logged";
    /// What no other test's anchored text here was read from.
    const LOGGED_CONTENT: &str = "5e5e";
    capture();
    let gateway = Scripted::start(vec![
        Answer::Accepted,
        Answer::Accepted,
        Answer::Accepted,
        Answer::Accepted,
        Answer::Accepted,
        Answer::Accepted,
        Answer::Accepted,
    ])
    .await;
    let transport = transport(gateway.origin.clone(), None);
    let content = HttpContentTransport::new(&transport);
    let strokes = Bytes::from_static(b"strokes");

    for source in [
        byte_source_of(strokes.clone()),
        unsized_source(strokes.clone()).0,
    ] {
        content
            .put_binary(PutBinaryRequest {
                storage_uri: LOGGED.to_owned(),
                ..upload_with(byte_source_of("the display"), [source.clone()])
            })
            .await
            .expect("the resource is made");
        content
            .put_representation(
                &as_id("res-1"),
                PutRepresentationRequest {
                    storage_uri: LOGGED.to_owned(),
                    ..further(source)
                },
            )
            .await
            .expect("the file is added");
    }
    content
        .put_message(
            &"c-1".parse().expect("a conversation's id"),
            &"t-1".parse().expect("a turn's id"),
            PutMessageRequest {
                name: LOGGED_MESSAGE.to_owned(),
                ..message(byte_source_of("It begins in the hills."))
            },
        )
        .await
        .expect("the message is made");
    content
        .put_given_text(PutGivenTextRequest {
            made_as: GivenTextKind::ToolDefinitions,
            file: byte_source_of("[]"),
        })
        .await
        .expect("the text is kept");
    content
        .put_anchored_text(
            &as_id("res-1"),
            PutAnchoredTextRequest::new(byte_source_of("the text"), LOGGED_CONTENT),
        )
        .await
        .expect("the text is added");

    let head = service_telemetry_log_lines()
        .expect("the log-lines table")
        .bus
        .line
        .replace("{op}", ServiceTelemetryLogLinesBusOpsItem::PUT.as_str())
        .replace("{channel}", "content");
    let logged: Vec<serde_json::Value> = captured()
        .iter()
        .filter_map(|line| line.strip_prefix(&head))
        .map(|payload| serde_json::from_str(payload).expect("the line's payload"))
        .filter(|payload: &serde_json::Value| {
            payload["storageUri"] == LOGGED
                || payload["name"] == LOGGED_MESSAGE
                || payload["madeAs"] == "tool-definitions"
                || payload["contentChecksum"] == LOGGED_CONTENT
        })
        .collect();
    let made = json!({ "name": "Of a source", "format": "text/plain", "storageUri": LOGGED });
    let added = json!({
        "resourceId": "res-1", "format": "application/vnd.apple.drawing",
        "rel": "source", "storageUri": LOGGED,
    });
    let sized = |stated: &serde_json::Value, size: usize| {
        let mut stated = stated.clone();
        stated["sizeBytes"] = json!(size);
        stated
    };
    assert_eq!(
        logged,
        [
            sized(&made, "the display".len() + strokes.len()),
            sized(&added, strokes.len()),
            made,
            added,
            json!({
                "conversationId": "c-1", "turnId": "t-1", "name": LOGGED_MESSAGE,
                "format": "text/markdown", "sizeBytes": "It begins in the hills.".len(),
            }),
            json!({ "madeAs": "tool-definitions", "format": "application/json", "sizeBytes": 2 }),
            json!({
                "resourceId": "res-1", "format": "application/vnd.xynolog.anchored-text+json",
                "rel": "anchored-text", "contentChecksum": LOGGED_CONTENT, "sizeBytes": 8,
            }),
        ]
    );
}
