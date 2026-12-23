//! Bytes over the gateway's HTTP transport, as
//! `xynolog::transport::ContentTransport`: an upload (`POST /resources`), a
//! resource's bytes whole or as a stream (`GET /resources/{id}`), its
//! description as linked data (`GET /resources/{id}/jsonld`), its
//! annotations (`GET /resources/{id}/annotations`), and its anchored text
//! (`GET /resources/{id}/anchored-text`). Bytes never ride the bus.
//!
//! It uses the bus transport's token, its retry rule and its error stream,
//! so a request here is refused, renewed and reported as any other. An
//! upload carries one `Idempotency-Key`, the same on every sending of it, as
//! an emit does, and so is sent once more, as a read is, when the gateway
//! answered it with a status that promises recovery or did not answer at
//! all. Every sending is the same key, fields and bytes: each opens the
//! upload's `ByteSource` afresh, a held file as much as a produced source,
//! and states its length only when that opening does, the body otherwise
//! sent chunked. A source that cannot be opened fails the upload before that
//! sending is made. One upload has one length, its first opening's: a held
//! file a later sending opens at another size fails the upload as its
//! source's failure, and it is not sent again. Each request is logged (`[bus PUT]`, `[bus GET]`) and
//! made in a client span (`content.put`, `content.get`, `content.get_graph`,
//! `content.get_annotations`, `content.get_anchored_text`).

use crate::transport::{HttpTransport, Shared, idempotency_key, locked, method_of};
use bytes::Bytes;
use futures::{StreamExt, TryStreamExt};
use serde_json::json;
use std::sync::{Arc, Mutex};
use tokio::sync::mpsc;
use xynolog::bus_log::bus_log;
use xynolog::errors::{TransportError, TransportErrorCode};
use xynolog::gateway_http::{
    GET_RESOURCE_ANCHORED_TEXT, GET_RESOURCE_ANNOTATIONS, GET_RESOURCE_JSON_LD,
    GET_RESOURCE_REPRESENTATION, REQUEST_HEADER_IDEMPOTENCY_KEY, UPLOAD_RESOURCE, UploadField,
};
use xynolog::json_number;
use xynolog::trace::active_trace;
use xynolog::transport::{BoxFuture, ContentTransport, Upload};
use xynolog::types::AnchoredTextAnswer;
use xynolog::types::Binary;
use xynolog::types::GetAnnotationsResponse;
use xynolog::types::GetResourceResponse;
use xynolog::types::ResourceId;
use xynolog::types::ResourceRepresentation;
use xynolog::types::ResourceRepresentationStream;
use xynolog::types::ServiceTelemetryLogLinesBusOpsItem;
use xynolog::types::{AnnotationId, JobId};
use xynolog::types::{ByteSource, ByteStream, Opened, PutBinaryRequest};
use xynolog::types::{UploadProgress, UploadProgressProgress, UploadProgressStarted};

/// How much of an upload's body is handed to the connection at a time: the
/// grain its progress is reported in.
const UPLOAD_CHUNK: usize = 64 * 1024;

pub struct HttpContentTransport {
    shared: Arc<Shared>,
}

impl HttpContentTransport {
    /// Content over the gateway `transport` speaks to.
    pub fn new(transport: &HttpTransport) -> HttpContentTransport {
        HttpContentTransport {
            shared: transport.shared().clone(),
        }
    }
}

/// A `multipart/form-data` body: each field under its own name, and the
/// bytes as the part `file`, opened from its source for each sending.
struct Form {
    boundary: String,
    /// What is sent before the file's bytes, and what follows them.
    before: Bytes,
    after: Bytes,
    file: ByteSource,
}

/// What an upload sends as a member's text, if anything: the file is its
/// bytes, sent between the members every upload sends and the others. Every
/// member of `ResourceUpload` is named, so one it gains or loses does not
/// compile.
fn sent(request: &PutBinaryRequest, member: UploadField) -> Option<String> {
    let stated = |value: Option<&str>| value.filter(|value| !value.is_empty()).map(str::to_owned);
    match member {
        UploadField::Name => Some(request.name.to_string()),
        UploadField::File => None,
        UploadField::Format => Some(request.format.to_string()),
        UploadField::StorageUri => Some(request.storage_uri.to_string()),
        UploadField::Language => stated(request.language.as_deref()),
        UploadField::EntityTypes => request
            .entity_types
            .as_ref()
            .filter(|entity_types| !entity_types.is_empty())
            .map(written),
        UploadField::SourceAnnotationId => stated(
            request
                .source_annotation_id
                .as_ref()
                .map(AnnotationId::as_str),
        ),
        UploadField::SourceResourceId => {
            stated(request.source_resource_id.as_ref().map(ResourceId::as_str))
        }
        UploadField::GenerationPrompt => stated(request.generation_prompt.as_deref()),
        UploadField::OriginatedFrom => request.originated_from.as_ref().map(written),
        UploadField::Generator => request.generator.as_ref().map(written),
        UploadField::JobId => stated(request.job_id.as_ref().map(JobId::as_str)),
        UploadField::IsDraft => request.is_draft.map(|value| value.to_string()),
        UploadField::CloneToken => stated(request.clone_token.as_deref()),
        UploadField::ArchiveOriginal => request.archive_original.map(|value| value.to_string()),
    }
}

/// A field's value as JSON text, each number in it written as every Xynolog
/// SDK writes one.
fn written(value: &impl serde::Serialize) -> String {
    match json_number::to_string(value) {
        Ok(written) => written,
        Err(refused) => unreachable!("a field's value is written as JSON: {refused}"),
    }
}

/// What an upload has lent its bodies of its source's openings, released
/// when the upload ends, however it ends. A connection runs apart from the
/// upload, and one whose sending is stalled holds its body until it is let
/// go: what the body reads is taken from it as the upload ends, so nothing
/// opened outlives the upload.
#[derive(Default)]
struct Lent(Mutex<Vec<Arc<Mutex<Option<ByteStream>>>>>);

impl Lent {
    /// `opened`, its bytes lent to a body: read as they are, until the
    /// upload ends, and after that the body reads no more.
    fn lend(&self, opened: Opened) -> Opened {
        let held = Arc::new(Mutex::new(Some(opened.bytes)));
        locked(&self.0).push(held.clone());
        Opened {
            length: opened.length,
            bytes: Box::pin(futures::stream::poll_fn(move |cx| {
                match locked(&held).as_mut() {
                    Some(bytes) => bytes.as_mut().poll_next(cx),
                    None => std::task::Poll::Ready(None),
                }
            })),
        }
    }
}

impl Drop for Lent {
    fn drop(&mut self) {
        for held in locked(&self.0).drain(..) {
            locked(&held).take();
        }
    }
}

impl Form {
    fn of(request: &PutBinaryRequest) -> Form {
        let boundary = format!("xynolog-{}", uuid::Uuid::new_v4().simple());
        let field = |name: &str, value: &str| {
            format!(
                "--{boundary}\r\nContent-Disposition: form-data; name=\"{name}\"\r\n\r\n{value}\r\n"
            )
        };
        let quoted = |text: &str| text.replace('\\', "\\\\").replace('"', "\\\"");
        let mut before = String::new();
        let mut after = String::from("\r\n");
        let (every, others): (Vec<_>, Vec<_>) = UploadField::ALL
            .into_iter()
            .partition(|member| member.required());
        for member in every
            .into_iter()
            .filter(|member| *member != UploadField::File)
        {
            if let Some(value) = sent(request, member) {
                before.push_str(&field(member.name(), &value));
            }
        }
        before.push_str(&format!(
            "--{boundary}\r\nContent-Disposition: form-data; name=\"{}\"; filename=\"{}\"\r\nContent-Type: {}\r\n\r\n",
            UploadField::File.name(),
            quoted(&request.name),
            request.format
        ));
        for member in others {
            if let Some(value) = sent(request, member) {
                after.push_str(&field(member.name(), &value));
            }
        }
        after.push_str(&format!("--{boundary}--\r\n"));
        Form {
            boundary,
            before: Bytes::from(before),
            after: Bytes::from(after),
            file: request.file.clone(),
        }
    }

    /// How many bytes the body is, when the opening it sends states its
    /// length.
    fn len(&self, opened: &Opened) -> Option<u64> {
        opened
            .length
            .map(|length| self.before.len() as u64 + length + self.after.len() as u64)
    }

    /// The body as it is sent, with `opened`, its source opened afresh and
    /// held to the length it states: a piece at a time. Progress counts the
    /// source's bytes, never the form's: each piece of them is reported to
    /// `progress` as it is handed to the connection, and the end of the form
    /// reports them all, 0 of an empty source included. `reported` is the
    /// most this upload has reported sent: a sending that repeats an earlier
    /// one reports nothing until it has passed that.
    fn body(
        &self,
        opened: Opened,
        progress: mpsc::UnboundedSender<UploadProgress>,
        reported: Arc<Mutex<Option<u64>>>,
    ) -> reqwest::Body {
        let total_bytes = opened.length;
        let mut bytes_uploaded = 0;
        let file = opened.bytes.map_ok(pieces).try_flatten();
        let parts = pieces(self.before.clone())
            .map_ok(|piece| (Part::Before, piece))
            .chain(file.map_ok(|piece| (Part::Source, piece)))
            .chain(pieces(self.after.clone()).map_ok(|piece| (Part::After, piece)));
        reqwest::Body::wrap_stream(parts.map_ok(move |(part, piece)| {
            if part == Part::Source {
                bytes_uploaded += piece.len() as u64;
            }
            let mut last = locked(&reported);
            if part != Part::Before && last.is_none_or(|last| last < bytes_uploaded) {
                *last = Some(bytes_uploaded);
                let _ = progress.send(UploadProgress::Progress(UploadProgressProgress {
                    total_bytes,
                    ..UploadProgressProgress::new(bytes_uploaded)
                }));
            }
            piece
        }))
    }
}

/// Where in the form a piece of its body is.
#[derive(PartialEq)]
enum Part {
    Before,
    Source,
    After,
}

/// `bytes` in pieces of at most `UPLOAD_CHUNK`, each as the body sends it.
fn pieces(bytes: Bytes) -> impl futures::Stream<Item = Result<Bytes, TransportError>> {
    futures::stream::iter(
        (0..bytes.len())
            .step_by(UPLOAD_CHUNK)
            .map(move |start| Ok(bytes.slice(start..bytes.len().min(start + UPLOAD_CHUNK)))),
    )
}

impl ContentTransport for HttpContentTransport {
    fn put_binary(&self, request: PutBinaryRequest) -> Upload {
        let shared = self.shared.clone();
        let (progress, reports) = mpsc::unbounded_channel();
        let reported = Arc::new(Mutex::new(None));
        let sending = async move {
            // The first sending's opening, whose length is the upload's. A
            // held file that cannot be opened has none: the upload begins
            // stating none, and ends with its source's failure.
            let first = request.file.open().await;
            let size = first.as_ref().ok().and_then(|opened| opened.length);
            let mut logged = json!({
                "name": request.name,
                "format": request.format,
                "storageUri": request.storage_uri,
            });
            if let Some(size) = size {
                logged["sizeBytes"] = json!(size);
            }
            let form = Form::of(&request);
            // Once, before the first sending: one that repeats it does not
            // start the upload again.
            let _ = progress.send(UploadProgress::Started(UploadProgressStarted {
                total_bytes: size,
                ..UploadProgressStarted::new()
            }));
            let key = idempotency_key();
            let lent = Lent::default();
            xynolog_telemetry::content_put(&request.format, size, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::PUT,
                    "content",
                    &logged,
                    None,
                    None,
                    active_trace().as_ref(),
                );
                let first = Mutex::new(Some(first.map_err(|failed| shared.failed(failed))?));
                let (form, first, key, progress, reported, lent) =
                    (&form, &first, &key, &progress, &reported, &lent);
                shared
                    .answer_at_length(
                        method_of(&UPLOAD_RESOURCE),
                        UPLOAD_RESOURCE.path,
                        true,
                        move |builder| async move {
                            let taken = locked(first).take();
                            let opened = match taken {
                                Some(opened) => opened,
                                None => {
                                    let opened = form.file.open().await?;
                                    if let (Some(now), Some(stated)) = (opened.length, size)
                                        && now != stated
                                    {
                                        return Err(TransportError::of_source(
                                            format!(
                                                "it is {now} bytes, not the {stated} it states"
                                            ),
                                            None,
                                        ));
                                    }
                                    opened
                                }
                            };
                            let builder = match UPLOAD_RESOURCE.sends {
                                Some(media) => builder.header(
                                    reqwest::header::CONTENT_TYPE,
                                    format!("{media}; boundary={}", form.boundary),
                                ),
                                None => builder,
                            };
                            // With no length, the body is sent chunked.
                            let builder = match form.len(&opened) {
                                Some(length) => {
                                    builder.header(reqwest::header::CONTENT_LENGTH, length)
                                }
                                None => builder,
                            };
                            Ok(builder
                                .header(REQUEST_HEADER_IDEMPOTENCY_KEY, key.as_str())
                                .body(form.body(
                                    lent.lend(opened),
                                    progress.clone(),
                                    reported.clone(),
                                )))
                        },
                    )
                    .await
            })
            .await
        };
        Upload::new(reports, Box::pin(sending))
    }

    fn get_binary<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<ResourceRepresentation, TransportError>> {
        Box::pin(async move {
            xynolog_telemetry::content_get(resource_id, false, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::GET,
                    "content",
                    &json!({ "resourceId": resource_id }),
                    None,
                    None,
                    active_trace().as_ref(),
                );
                let response = self.read(resource_id).await?;
                let content_type = content_type(&response);
                let bytes = response
                    .bytes()
                    .await
                    .map_err(|error| self.shared.failed(interrupted(resource_id, &error)))?;
                Ok(ResourceRepresentation {
                    data: Binary(bytes),
                    content_type,
                })
            })
            .await
        })
    }

    fn get_binary_stream<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<ResourceRepresentationStream, TransportError>> {
        Box::pin(async move {
            xynolog_telemetry::content_get(resource_id, true, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::GET,
                    "content",
                    &json!({ "resourceId": resource_id, "stream": true }),
                    None,
                    None,
                    active_trace().as_ref(),
                );
                let response = self.read(resource_id).await?;
                let content_type = content_type(&response);
                let resource = resource_id.clone();
                let shared = self.shared.clone();
                let bytes = response.bytes_stream().map(move |read| {
                    read.map_err(|error| shared.failed(interrupted(&resource, &error)))
                });
                Ok(ResourceRepresentationStream {
                    stream: Box::pin(bytes),
                    content_type,
                })
            })
            .await
        })
    }

    fn get_resource_graph<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<GetResourceResponse, TransportError>> {
        Box::pin(async move {
            xynolog_telemetry::content_get_graph(resource_id, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::GET,
                    "content",
                    &json!({ "resourceId": resource_id, "graph": true }),
                    None,
                    None,
                    active_trace().as_ref(),
                );
                self.shared
                    .answer(
                        method_of(&GET_RESOURCE_JSON_LD),
                        &GET_RESOURCE_JSON_LD.path_for(resource_id),
                        true,
                        |builder| builder,
                    )
                    .await
            })
            .await
        })
    }

    fn get_annotations<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<GetAnnotationsResponse, TransportError>> {
        Box::pin(async move {
            xynolog_telemetry::content_get_annotations(resource_id, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::GET,
                    "content",
                    &json!({ "resourceId": resource_id, "annotations": true }),
                    None,
                    None,
                    active_trace().as_ref(),
                );
                self.shared
                    .answer(
                        method_of(&GET_RESOURCE_ANNOTATIONS),
                        &GET_RESOURCE_ANNOTATIONS.path_for(resource_id),
                        true,
                        |builder| builder,
                    )
                    .await
            })
            .await
        })
    }

    fn get_anchored_text<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<AnchoredTextAnswer, TransportError>> {
        Box::pin(async move {
            // The Archivist may hold this read while the Smelter settles the
            // content, and the gateway passes that wait through: the deadline
            // (`TransportTiming::http_request_timeout`) must outlast it.
            xynolog_telemetry::content_get_anchored_text(resource_id, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::GET,
                    "content",
                    &json!({ "resourceId": resource_id, "anchoredText": true }),
                    None,
                    None,
                    active_trace().as_ref(),
                );
                self.shared
                    .answer(
                        method_of(&GET_RESOURCE_ANCHORED_TEXT),
                        &GET_RESOURCE_ANCHORED_TEXT.path_for(resource_id),
                        true,
                        |builder| builder,
                    )
                    .await
            })
            .await
        })
    }
}

impl HttpContentTransport {
    /// The stored bytes, as they are: no `Accept`, so the gateway serves them
    /// with their own media type. The deadline is on their beginning to
    /// arrive: how long they take after that is how many there are.
    async fn read(&self, resource_id: &ResourceId) -> Result<reqwest::Response, TransportError> {
        self.shared
            .send(
                method_of(&GET_RESOURCE_REPRESENTATION),
                &GET_RESOURCE_REPRESENTATION.path_for(resource_id),
                true,
                |builder| builder,
            )
            .await
    }
}

fn content_type(response: &reqwest::Response) -> String {
    response
        .headers()
        .get(reqwest::header::CONTENT_TYPE)
        .and_then(|value| value.to_str().ok())
        .unwrap_or("application/octet-stream")
        .to_owned()
}

/// A read whose bytes stopped coming.
fn interrupted(resource_id: &ResourceId, error: &reqwest::Error) -> TransportError {
    TransportError::without_response(
        format!(
            "{} {} ended before its bytes did: {error}",
            method_of(&GET_RESOURCE_REPRESENTATION),
            GET_RESOURCE_REPRESENTATION.path_for(resource_id)
        ),
        TransportErrorCode::Unavailable,
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use xynolog::testing::as_id;
    use xynolog::types::{
        Agent, AgentSoftware, ByteSource, OneOrMoreAgents, OriginLearned, ResourceOrigin,
        byte_source_of,
    };

    fn request() -> PutBinaryRequest {
        PutBinaryRequest {
            name: "A \"quoted\" name".to_owned(),
            file: byte_source_of(Bytes::from_static(&[0, 1, 2, 255])),
            format: "image/png".to_owned(),
            storage_uri: "file://uploads/a.png".to_owned(),
            entity_types: Some(vec!["Person".to_owned(), "Place".to_owned()]),
            language: Some("en".to_owned()),
            source_annotation_id: None,
            source_resource_id: None,
            generation_prompt: None,
            originated_from: Some(ResourceOrigin {
                address: "https://example.org/pictures?name=a".to_owned(),
                learned: OriginLearned::Given,
            }),
            generator: None,
            job_id: Some(as_id("job-1")),
            is_draft: Some(true),
            clone_token: None,
            archive_original: None,
        }
    }

    #[test]
    fn a_form_carries_each_field_under_its_own_name_and_the_bytes_unchanged() {
        let form = Form::of(&request());
        let before = String::from_utf8(form.before.to_vec()).expect("text");
        let after = String::from_utf8(form.after.to_vec()).expect("text");
        assert!(before.contains("name=\"name\"\r\n\r\nA \"quoted\" name\r\n"));
        assert!(before.contains("name=\"storageUri\"\r\n\r\nfile://uploads/a.png\r\n"));
        assert!(before.ends_with(
            "name=\"file\"; filename=\"A \\\"quoted\\\" name\"\r\nContent-Type: image/png\r\n\r\n"
        ));
        assert!(matches!(
            form.file,
            ByteSource::Produced {
                length: Some(4),
                ..
            }
        ));
        assert!(after.contains("name=\"entityTypes\"\r\n\r\n[\"Person\",\"Place\"]\r\n"));
        assert!(after.contains(
            "name=\"originatedFrom\"\r\n\r\n{\"address\":\"https://example.org/pictures?name=a\",\"learned\":\"given\"}\r\n"
        ));
        assert!(after.contains("name=\"jobId\"\r\n\r\njob-1\r\n"));
        assert!(after.contains("name=\"isDraft\"\r\n\r\ntrue\r\n"));
        assert!(
            !after.contains("sourceResourceId"),
            "an absent field is not sent"
        );
        assert!(after.ends_with(&format!("--{}--\r\n", form.boundary)));
    }

    #[test]
    fn a_generators_numbers_are_written_as_every_sdk_writes_one() {
        let parameters = json!({ "temperature": 1e-6, "topP": -0.0 });
        let generator = AgentSoftware {
            parameters: parameters.as_object().cloned(),
            ..AgentSoftware::new()
        };
        let mut generated = request();
        generated.generator = Some(OneOrMoreAgents::Agent(Agent::AgentSoftware(generator)));
        let form = Form::of(&generated);
        let after = String::from_utf8(form.after.to_vec()).expect("text");
        assert!(
            after.contains(
                "name=\"generator\"\r\n\r\n{\"@type\":\"Software\",\"parameters\":{\"temperature\":0.000001,\"topP\":0}}\r\n"
            ),
            "{after}"
        );
    }

    /// The length of the body `form` sends when it is stated, the body, and
    /// what it reported as it was sent.
    async fn sent(form: &Form) -> (Option<u64>, Bytes, Vec<UploadProgressProgress>) {
        let (progress, mut reported) = mpsc::unbounded_channel();
        let opened = form.file.open().await.expect("the source opens");
        let length = form.len(&opened);
        let body = form.body(opened, progress, Arc::default());
        let sent = http_body_util::BodyExt::collect(body)
            .await
            .expect("the body is read")
            .to_bytes();
        let mut reports = Vec::new();
        while let Some(report) = reported.recv().await {
            let UploadProgress::Progress(report) = report else {
                panic!("the body reports only what it has sent: {report:?}");
            };
            reports.push(report);
        }
        (length, sent, reports)
    }

    #[tokio::test]
    async fn the_body_is_the_form_and_its_progress_counts_the_sources_bytes_to_their_length() {
        let file = Bytes::from(vec![7u8; UPLOAD_CHUNK * 2 + 10]);
        let mut large = request();
        large.file = byte_source_of(file.clone());
        let form = Form::of(&large);
        let (length, sent, reports) = sent(&form).await;
        assert_eq!(length, Some(sent.len() as u64));
        assert_eq!(
            sent,
            [form.before.clone(), file.clone(), form.after.clone()].concat()
        );
        let mut last = None;
        for report in &reports {
            assert_eq!(report.total_bytes, Some(file.len() as u64));
            assert!(last.is_none_or(|before| report.bytes_uploaded > before));
            last = Some(report.bytes_uploaded);
        }
        assert_eq!(
            last,
            Some(file.len() as u64),
            "the last report is every byte of the source, and none of the form's"
        );
        assert!(
            reports.len() >= 3,
            "a source of several pieces reports several times"
        );
    }

    #[tokio::test]
    async fn a_body_whose_source_states_no_length_is_every_piece_it_opens_and_reports_no_total() {
        let opened = Arc::new(Mutex::new(0));
        let mut unsized_ = request();
        unsized_.file = ByteSource::Produced {
            open: Arc::new({
                let opened = opened.clone();
                move || {
                    *locked(&opened) += 1;
                    Box::pin(futures::stream::iter([
                        Ok(Bytes::from(vec![1u8; UPLOAD_CHUNK + 1])),
                        Ok(Bytes::from_static(&[2, 3])),
                    ]))
                }
            }),
            length: None,
        };
        let form = Form::of(&unsized_);
        let mut file = vec![1u8; UPLOAD_CHUNK + 1];
        file.extend([2, 3]);
        for sending in 1..=2 {
            let (length, sent, reports) = sent(&form).await;
            assert_eq!(length, None);
            assert_eq!(*locked(&opened), sending, "each sending opens it afresh");
            assert_eq!(
                sent,
                [
                    form.before.clone(),
                    Bytes::from(file.clone()),
                    form.after.clone()
                ]
                .concat()
            );
            assert!(reports.iter().all(|report| report.total_bytes.is_none()));
            assert_eq!(
                reports.last().map(|report| report.bytes_uploaded),
                Some(file.len() as u64),
                "the last report is every byte of the source"
            );
        }
    }

    #[tokio::test]
    async fn an_empty_source_reports_that_none_of_its_bytes_are_left_to_send() {
        let mut empty = request();
        empty.file = byte_source_of(Bytes::new());
        let form = Form::of(&empty);
        let (_, sent, reports) = sent(&form).await;
        assert_eq!(sent, [form.before.clone(), form.after.clone()].concat());
        assert_eq!(
            reports,
            [UploadProgressProgress {
                total_bytes: Some(0),
                ..UploadProgressProgress::new(0)
            }]
        );
    }
}
