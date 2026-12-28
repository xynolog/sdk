//! Bytes over the gateway's HTTP transport, as
//! `xynolog::transport::ContentTransport`: an upload of a resource with its
//! further files (`POST /resources`), of one more file of a resource or of its
//! anchored text (`POST /resources/{id}/representations`), of a message
//! (`PUT /conversations/{conversationId}/turns/{turnId}`) or of a text a model
//! is given (`POST /given-texts`), a resource's bytes whole or as a
//! stream, its display's or those of the representation a `checksum` names,
//! its anchored text and its description as linked data, each by its media type
//! (`GET /resources/{id}`), its annotations
//! (`GET /resources/{id}/annotations`), and a conversation
//! (`GET /conversations/{conversationId}`) and a run over it
//! (`GET /conversations/{conversationId}/runs/{runId}`). Bytes never ride the
//! bus.
//!
//! It uses the bus transport's token, its retry rule and its error stream,
//! so a request here is refused, renewed and reported as any other. An
//! upload whose route takes an `Idempotency-Key` carries one, the same on
//! every sending of it, as an emit does, and so is sent once more, as a read
//! is, when the gateway answered it with a status that promises recovery or
//! did not answer at all. So is a message, which its path names and which is
//! put there. A text a model is given is neither keyed nor put, and is sent
//! once more only with a renewed token. Every sending is the same key, fields
//! and bytes: each opens the
//! `ByteSource` of each of the upload's files afresh, a held file as much as
//! a produced source, and states its length only when every opening does, the
//! body otherwise sent chunked. A source that cannot be opened fails the
//! upload before that sending is made. Each file has one length for the whole
//! upload, its first opening's: a held file a later sending opens at another
//! size fails the upload as its source's failure, and it is not sent again.
//! An upload's files are counted as one: its size is all of theirs, stated
//! when each states its own, and its progress is how many of all their bytes
//! have gone. Each request is logged (`[bus PUT]`, `[bus GET]`) and made in a
//! client span (`content.put`, `content.get`, `content.get_graph`,
//! `content.get_annotations`).

use crate::transport::{
    HttpTransport, Refused, Shared, accepting, idempotency_key, locked, method_of,
};
use bytes::Bytes;
use futures::{StreamExt, TryStreamExt};
use serde::Deserialize;
use serde::de::DeserializeOwned;
use serde_json::{Value, json};
use std::sync::{Arc, Mutex};
use tokio::sync::mpsc;
use xynolog::anchored_text::unpack_anchored_text;
use xynolog::bus_log::bus_log;
use xynolog::errors::{TransportError, TransportErrorCode};
use xynolog::gateway_http::{
    AnchoredTextUploadField, GET_CONVERSATION, GET_CONVERSATION_RUN, GET_RESOURCE_ANNOTATIONS,
    GET_RESOURCE_REPRESENTATION, GET_RESOURCE_REPRESENTATION_AS_LD_JSON, GivenTextUploadField,
    MessageUploadField, REQUEST_HEADER_IDEMPOTENCY_KEY, RepresentationUploadField,
    ResourceUploadField, Route, UPLOAD_GIVEN_TEXT, UPLOAD_MESSAGE, UPLOAD_REPRESENTATION,
    UPLOAD_RESOURCE, given_text_format, representation_target,
};
use xynolog::json_number;
use xynolog::trace::active_trace;
use xynolog::transport::{BoxFuture, ContentTransport, Upload};
use xynolog::types::Binary;
use xynolog::types::GetAnnotationsResponse;
use xynolog::types::GetResourceResponse;
use xynolog::types::ResourceId;
use xynolog::types::ResourceRepresentation;
use xynolog::types::ResourceRepresentationStream;
use xynolog::types::Schema;
use xynolog::types::ServiceTelemetryLogLinesBusOpsItem;
use xynolog::types::{AddRepresentationResponse, CreateResourceResponse, RepresentationFields};
use xynolog::types::{
    AnchoredTextAbsent, AnchoredTextAbsentKind, AnchoredTextAnswer, AnchoredTextFieldsFormat,
    AnchoredTextFieldsRel, ExtractionOutcome, RepresentationNotAcceptable,
    RepresentationNotAcceptableCode, RepresentationNotFound, RepresentationNotFoundCode,
};
use xynolog::types::{AnnotationId, ConversationId, JobId, RunId, TurnId};
use xynolog::types::{
    ByteSource, ByteStream, Opened, PutAnchoredTextRequest, PutBinaryRequest, PutGivenTextRequest,
    PutMessageRequest, PutRepresentationRequest,
};
use xynolog::types::{Conversation, ConversationRunDetail};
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

/// A `multipart/form-data` body: each part under its member's name, and each
/// file's bytes opened from its source for each sending.
struct Form {
    boundary: String,
    /// Each file, and what is sent of the form before its bytes.
    files: Vec<(Bytes, ByteSource)>,
    /// What is sent of the form after the last file's bytes.
    after: Bytes,
}

/// A part of a form.
enum Part {
    Text(String),
    File {
        filename: String,
        format: String,
        source: ByteSource,
    },
}

/// A member of a form: its name, whether every upload sends it, and its
/// parts, none when this one does not.
type Member = (&'static str, bool, Vec<Part>);

/// `value`, unless it is empty: a member that says nothing is not sent.
fn stated(value: Option<&str>) -> Option<String> {
    value.filter(|value| !value.is_empty()).map(str::to_owned)
}

/// What an upload of a resource sends as `member`. Every member of
/// `ResourceUpload` is named, so one it gains or loses does not compile.
fn resource_parts(
    request: &PutBinaryRequest,
    member: ResourceUploadField,
) -> Result<Vec<Part>, TransportError> {
    let further = request.representations.as_deref().unwrap_or_default();
    let text = match member {
        ResourceUploadField::File => {
            return Ok(vec![Part::File {
                filename: request.name.clone(),
                format: request.format.clone(),
                source: request.file.clone(),
            }]);
        }
        ResourceUploadField::Representation => {
            return Ok(further.iter().map(further_file).collect());
        }
        ResourceUploadField::RepresentationFields if further.is_empty() => None,
        ResourceUploadField::RepresentationFields => {
            let fields = further
                .iter()
                .map(representation_fields)
                .collect::<Result<Vec<_>, _>>()?;
            Some(written(&fields)?)
        }
        ResourceUploadField::Name => Some(request.name.clone()),
        ResourceUploadField::Format => Some(request.format.clone()),
        ResourceUploadField::StorageUri => Some(request.storage_uri.clone()),
        ResourceUploadField::Language => stated(request.language.as_deref()),
        ResourceUploadField::EntityTypes => request
            .entity_types
            .as_ref()
            .filter(|entity_types| !entity_types.is_empty())
            .map(written)
            .transpose()?,
        ResourceUploadField::SourceAnnotationId => stated(
            request
                .source_annotation_id
                .as_ref()
                .map(AnnotationId::as_str),
        ),
        ResourceUploadField::SourceResourceId => {
            stated(request.source_resource_id.as_ref().map(ResourceId::as_str))
        }
        ResourceUploadField::GenerationPrompt => stated(request.generation_prompt.as_deref()),
        ResourceUploadField::OriginatedFrom => {
            request.originated_from.as_ref().map(written).transpose()?
        }
        ResourceUploadField::Instrument => request.instrument.as_ref().map(written).transpose()?,
        ResourceUploadField::JobId => stated(request.job_id.as_ref().map(JobId::as_str)),
        ResourceUploadField::Attempt => request.attempt.map(|attempt| attempt.0.to_string()),
        ResourceUploadField::IsDraft => request.is_draft.map(|value| value.to_string()),
        ResourceUploadField::CloneToken => stated(request.clone_token.as_deref()),
        ResourceUploadField::ArchiveOriginal => {
            request.archive_original.map(|value| value.to_string())
        }
    };
    Ok(text.map(Part::Text).into_iter().collect())
}

/// What an upload of one more file of a resource sends as `member`. Every
/// member of `RepresentationUpload` is named, so one it gains or loses does
/// not compile.
fn representation_parts(
    request: &PutRepresentationRequest,
    member: RepresentationUploadField,
) -> Result<Vec<Part>, TransportError> {
    let text = match member {
        RepresentationUploadField::File => return Ok(vec![further_file(request)]),
        RepresentationUploadField::Format => Some(request.format.clone()),
        RepresentationUploadField::Rel => Some(request.rel.as_str().to_owned()),
        RepresentationUploadField::StorageUri => Some(request.storage_uri.clone()),
        RepresentationUploadField::Language => stated(request.language.as_deref()),
        RepresentationUploadField::Instrument => {
            request.instrument.as_ref().map(written).transpose()?
        }
    };
    Ok(text.map(Part::Text).into_iter().collect())
}

/// The one media type of an anchored text's file.
const ANCHORED_TEXT_FORMAT: &str =
    AnchoredTextFieldsFormat::ApplicationVndXynologAnchoredTextPlusJson.as_str();
/// What an anchored text is of its resource.
const ANCHORED_TEXT_REL: &str = AnchoredTextFieldsRel::AnchoredText.as_str();

/// What an upload of an anchored text sends as `member`. Every member of
/// `AnchoredTextUpload` is named, so one it gains or loses does not compile.
/// The upload names no file, so its part is named by what the file is.
fn anchored_text_parts(
    request: &PutAnchoredTextRequest,
    member: AnchoredTextUploadField,
) -> Result<Vec<Part>, TransportError> {
    let text = match member {
        AnchoredTextUploadField::File => {
            return Ok(vec![Part::File {
                filename: ANCHORED_TEXT_REL.to_owned(),
                format: ANCHORED_TEXT_FORMAT.to_owned(),
                source: request.file.clone(),
            }]);
        }
        AnchoredTextUploadField::Format => Some(ANCHORED_TEXT_FORMAT.to_owned()),
        AnchoredTextUploadField::Rel => Some(ANCHORED_TEXT_REL.to_owned()),
        AnchoredTextUploadField::ContentChecksum => Some(request.content_checksum.clone()),
        AnchoredTextUploadField::Replaces => stated(request.replaces.as_deref()),
        AnchoredTextUploadField::JobId => stated(request.job_id.as_ref().map(JobId::as_str)),
        AnchoredTextUploadField::Attempt => request.attempt.map(|attempt| attempt.0.to_string()),
        AnchoredTextUploadField::Language => stated(request.language.as_deref()),
        AnchoredTextUploadField::Instrument => {
            request.instrument.as_ref().map(written).transpose()?
        }
    };
    Ok(text.map(Part::Text).into_iter().collect())
}

/// What an upload of a message sends as `member`. Every member of
/// `MessageUpload` is named, so one it gains or loses does not compile.
fn message_parts(
    request: &PutMessageRequest,
    member: MessageUploadField,
) -> Result<Vec<Part>, TransportError> {
    let text = match member {
        MessageUploadField::File => {
            return Ok(vec![Part::File {
                filename: request.name.clone(),
                format: request.format.clone(),
                source: request.file.clone(),
            }]);
        }
        MessageUploadField::Name => Some(request.name.clone()),
        MessageUploadField::Format => Some(request.format.clone()),
        MessageUploadField::PriorTurnId => {
            stated(request.prior_turn_id.as_ref().map(TurnId::as_str))
        }
        MessageUploadField::RunId => stated(request.run_id.as_ref().map(RunId::as_str)),
        MessageUploadField::Instrument => request.instrument.as_ref().map(written).transpose()?,
    };
    Ok(text.map(Part::Text).into_iter().collect())
}

/// What an upload of a text a model is given sends as `member`. Every member
/// of `GivenTextUpload` is named, so one it gains or loses does not compile.
/// The upload names no file, so its part is named by which text it is.
fn given_text_parts(request: &PutGivenTextRequest, member: GivenTextUploadField) -> Vec<Part> {
    let made_as = request.made_as.as_str().to_owned();
    vec![match member {
        GivenTextUploadField::MadeAs => Part::Text(made_as),
        GivenTextUploadField::File => Part::File {
            filename: made_as,
            format: given_text_format(request.made_as).to_owned(),
            source: request.file.clone(),
        },
    }]
}

/// The part a further file of a resource is sent as. The upload names no
/// such file, so its part is named by the end of its place.
fn further_file(request: &PutRepresentationRequest) -> Part {
    let place = request.storage_uri.as_str();
    Part::File {
        filename: place
            .rsplit_once('/')
            .map_or(place, |(_, last)| last)
            .to_owned(),
        format: request.format.clone(),
        source: request.file.clone(),
    }
}

/// What an upload of a resource states of one of its further files, beside
/// the file's own part. Every member of the request and of
/// `RepresentationFields` is named, so one either gains or loses does not
/// compile.
fn representation_fields(
    request: &PutRepresentationRequest,
) -> Result<RepresentationFields, TransportError> {
    let PutRepresentationRequest {
        file: _,
        format,
        rel,
        storage_uri,
        language,
        instrument,
    } = request;
    Ok(RepresentationFields {
        format: format.clone(),
        rel: *rel,
        storage_uri: storage_uri.clone(),
        language: stated(language.as_deref()),
        instrument: instrument.as_ref().map(written).transpose()?,
    })
}

/// A field's value as JSON text, each number in it written as every Xynolog
/// SDK writes one. A value that holds a NaN or an infinity has none.
fn written(value: &impl serde::Serialize) -> Result<String, TransportError> {
    json_number::to_string(value).map_err(|refused| {
        TransportError::without_response(
            format!("an upload that does not serialize: {refused}"),
            TransportErrorCode::Error,
        )
    })
}

/// `text` as a part's header states it: what would end the value, or the
/// line, is escaped.
fn quoted(text: &str) -> String {
    text.replace('\\', "\\\\")
        .replace('"', "\\\"")
        .replace('\r', "%0D")
        .replace('\n', "%0A")
}

/// What an upload has lent its bodies of its sources' openings, released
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
    fn of_resource(request: &PutBinaryRequest) -> Result<Form, TransportError> {
        Form::of(ResourceUploadField::ALL.map(|member| {
            Ok((
                member.name(),
                member.required(),
                resource_parts(request, member)?,
            ))
        }))
    }

    fn of_representation(request: &PutRepresentationRequest) -> Result<Form, TransportError> {
        Form::of(RepresentationUploadField::ALL.map(|member| {
            Ok((
                member.name(),
                member.required(),
                representation_parts(request, member)?,
            ))
        }))
    }

    fn of_anchored_text(request: &PutAnchoredTextRequest) -> Result<Form, TransportError> {
        Form::of(AnchoredTextUploadField::ALL.map(|member| {
            Ok((
                member.name(),
                member.required(),
                anchored_text_parts(request, member)?,
            ))
        }))
    }

    fn of_message(request: &PutMessageRequest) -> Result<Form, TransportError> {
        Form::of(MessageUploadField::ALL.map(|member| {
            Ok((
                member.name(),
                member.required(),
                message_parts(request, member)?,
            ))
        }))
    }

    fn of_given_text(request: &PutGivenTextRequest) -> Result<Form, TransportError> {
        Form::of(GivenTextUploadField::ALL.map(|member| {
            Ok((
                member.name(),
                member.required(),
                given_text_parts(request, member),
            ))
        }))
    }

    /// The texts every upload sends, then the other members, each in the
    /// order given. A member with no JSON text makes no form, and neither
    /// does a file whose format holds a line break: the rest of its format
    /// would head its part as a line of its own.
    fn of(
        members: impl IntoIterator<Item = Result<Member, TransportError>>,
    ) -> Result<Form, TransportError> {
        let members = members.into_iter().collect::<Result<Vec<_>, _>>()?;
        let (first, others): (Vec<Member>, Vec<Member>) =
            members.into_iter().partition(|(_, required, parts)| {
                *required && parts.iter().all(|part| matches!(part, Part::Text(_)))
            });
        let boundary = format!("xynolog-{}", uuid::Uuid::new_v4().simple());
        let mut files = Vec::new();
        let mut form = String::new();
        for (name, _, parts) in first.into_iter().chain(others) {
            for part in parts {
                form.push_str(&format!(
                    "--{boundary}\r\nContent-Disposition: form-data; name=\"{name}\""
                ));
                match part {
                    Part::Text(value) => form.push_str(&format!("\r\n\r\n{value}\r\n")),
                    Part::File {
                        filename,
                        format,
                        source,
                    } => {
                        if format.contains(['\r', '\n']) {
                            return Err(TransportError::without_response(
                                format!("the format {format:?} holds a line break"),
                                TransportErrorCode::Error,
                            ));
                        }
                        form.push_str(&format!(
                            "; filename=\"{}\"\r\nContent-Type: {format}\r\n\r\n",
                            quoted(&filename)
                        ));
                        files.push((Bytes::from(std::mem::take(&mut form)), source));
                        form.push_str("\r\n");
                    }
                }
            }
        }
        form.push_str(&format!("--{boundary}--\r\n"));
        Ok(Form {
            boundary,
            files,
            after: Bytes::from(form),
        })
    }

    /// Each file's source opened afresh for one sending, in their order. One
    /// that cannot be opened fails the sending, and what was opened before it
    /// is released.
    async fn open(&self) -> Result<Vec<Opened>, TransportError> {
        let mut opened = Vec::with_capacity(self.files.len());
        for (_, source) in &self.files {
            opened.push(source.open().await?);
        }
        Ok(opened)
    }

    /// How many bytes the body is, when every opening it sends states its
    /// length.
    fn len(&self, opened: &[Opened]) -> Option<u64> {
        let before: usize = self.files.iter().map(|(before, _)| before.len()).sum();
        size_of(opened).map(|size| (before + self.after.len()) as u64 + size)
    }

    /// The body as it is sent, with `opened`, each file's source opened
    /// afresh and held to the length it states: a piece at a time. Progress
    /// counts the bytes of all the sources, never the form's: each piece of
    /// them is reported to `progress` as it is handed to the connection, and
    /// the end of the form reports them all, 0 of empty sources included.
    /// `reported` is the most this upload has reported sent: a sending that
    /// repeats an earlier one reports nothing until it has passed that.
    fn body(
        &self,
        opened: Vec<Opened>,
        progress: mpsc::UnboundedSender<UploadProgress>,
        reported: Arc<Mutex<Option<u64>>>,
    ) -> reqwest::Body {
        let total_bytes = size_of(&opened);
        let mut bytes_uploaded = 0;
        let files: Vec<_> = self
            .files
            .iter()
            .zip(opened)
            .map(|((before, _), opened)| {
                let file = opened.bytes.map_ok(pieces).try_flatten();
                pieces(before.clone())
                    .map_ok(|piece| (Place::Before, piece))
                    .chain(file.map_ok(|piece| (Place::Source, piece)))
            })
            .collect();
        let body = futures::stream::iter(files)
            .flatten()
            .chain(pieces(self.after.clone()).map_ok(|piece| (Place::After, piece)));
        reqwest::Body::wrap_stream(body.map_ok(move |(place, piece)| {
            if place == Place::Source {
                bytes_uploaded += piece.len() as u64;
            }
            let mut last = locked(&reported);
            if place != Place::Before && last.is_none_or(|last| last < bytes_uploaded) {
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

/// How many bytes an upload's files are together, when every opening states
/// its length.
fn size_of(opened: &[Opened]) -> Option<u64> {
    opened.iter().map(|opened| opened.length).sum()
}

/// Where in the form a piece of its body is.
#[derive(PartialEq)]
enum Place {
    /// Before a file's bytes.
    Before,
    /// Of a file's bytes.
    Source,
    /// After the last file's.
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
    fn put_binary(&self, request: PutBinaryRequest) -> Upload<CreateResourceResponse> {
        self.upload(
            UPLOAD_RESOURCE,
            UPLOAD_RESOURCE.path.to_owned(),
            Form::of_resource(&request),
            json!({
                "name": request.name,
                "format": request.format,
                "storageUri": request.storage_uri,
            }),
            request.format,
            |created: &CreateResourceResponse| created.resource_id.clone(),
        )
    }

    fn put_representation(
        &self,
        resource_id: &ResourceId,
        request: PutRepresentationRequest,
    ) -> Upload<AddRepresentationResponse> {
        let added_to = resource_id.clone();
        self.upload(
            UPLOAD_REPRESENTATION,
            UPLOAD_REPRESENTATION.path_for(resource_id),
            Form::of_representation(&request),
            json!({
                "resourceId": resource_id,
                "format": request.format,
                "rel": request.rel,
                "storageUri": request.storage_uri,
            }),
            request.format,
            move |_: &AddRepresentationResponse| added_to,
        )
    }

    fn put_anchored_text(
        &self,
        resource_id: &ResourceId,
        request: PutAnchoredTextRequest,
    ) -> Upload<AddRepresentationResponse> {
        let added_to = resource_id.clone();
        self.upload(
            UPLOAD_REPRESENTATION,
            UPLOAD_REPRESENTATION.path_for(resource_id),
            Form::of_anchored_text(&request),
            json!({
                "resourceId": resource_id,
                "format": ANCHORED_TEXT_FORMAT,
                "rel": ANCHORED_TEXT_REL,
                "contentChecksum": request.content_checksum,
            }),
            ANCHORED_TEXT_FORMAT.to_owned(),
            move |_: &AddRepresentationResponse| added_to,
        )
    }

    fn put_message(
        &self,
        conversation_id: &ConversationId,
        turn_id: &TurnId,
        request: PutMessageRequest,
    ) -> Upload<CreateResourceResponse> {
        self.upload(
            UPLOAD_MESSAGE,
            UPLOAD_MESSAGE.path_for_turn(conversation_id, turn_id),
            Form::of_message(&request),
            json!({
                "conversationId": conversation_id,
                "turnId": turn_id,
                "name": request.name,
                "format": request.format,
            }),
            request.format,
            |created: &CreateResourceResponse| created.resource_id.clone(),
        )
    }

    fn put_given_text(&self, request: PutGivenTextRequest) -> Upload<CreateResourceResponse> {
        let format = given_text_format(request.made_as).to_owned();
        self.upload(
            UPLOAD_GIVEN_TEXT,
            UPLOAD_GIVEN_TEXT.path.to_owned(),
            Form::of_given_text(&request),
            json!({ "madeAs": request.made_as, "format": format }),
            format,
            |created: &CreateResourceResponse| created.resource_id.clone(),
        )
    }

    fn get_binary<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: Option<&'a str>,
    ) -> BoxFuture<'a, Result<ResourceRepresentation, TransportError>> {
        Box::pin(async move {
            xynolog_telemetry::content_get(resource_id, false, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::GET,
                    "content",
                    &asked(resource_id, checksum, false),
                    None,
                    None,
                    active_trace().as_ref(),
                );
                let target = representation_target(resource_id, checksum);
                let response = self.read(&target).await?;
                let content_type = content_type(&response);
                let bytes = response
                    .bytes()
                    .await
                    .map_err(|error| self.shared.failed(interrupted(&target, &error)))?;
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
        checksum: Option<&'a str>,
    ) -> BoxFuture<'a, Result<ResourceRepresentationStream, TransportError>> {
        Box::pin(async move {
            xynolog_telemetry::content_get(resource_id, true, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::GET,
                    "content",
                    &asked(resource_id, checksum, true),
                    None,
                    None,
                    active_trace().as_ref(),
                );
                let target = representation_target(resource_id, checksum);
                let response = self.read(&target).await?;
                let content_type = content_type(&response);
                let shared = self.shared.clone();
                let bytes = response.bytes_stream().map(move |read| {
                    read.map_err(|error| shared.failed(interrupted(&target, &error)))
                });
                Ok(ResourceRepresentationStream {
                    stream: Box::pin(bytes),
                    content_type,
                })
            })
            .await
        })
    }

    fn get_anchored_text<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<AnchoredTextAnswer, TransportError>> {
        Box::pin(async move {
            xynolog_telemetry::content_get(resource_id, false, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::GET,
                    "content",
                    &json!({ "resourceId": resource_id, "accept": ANCHORED_TEXT_FORMAT }),
                    None,
                    None,
                    active_trace().as_ref(),
                );
                let target = representation_target(resource_id, None);
                let response = match self.shared.read_as(&target, ANCHORED_TEXT_FORMAT).await {
                    Ok(response) => response,
                    Err(refused) => {
                        return match absent(&refused) {
                            Some(kind) => {
                                Ok(AnchoredTextAnswer::AnchoredTextAbsent(AnchoredTextAbsent {
                                    kind,
                                }))
                            }
                            None => Err(self.shared.failed(refused.failure)),
                        };
                    }
                };
                let bytes = response
                    .bytes()
                    .await
                    .map_err(|error| self.shared.failed(interrupted(&target, &error)))?;
                Ok(
                    match unpack_anchored_text(&bytes)
                        .map_err(|failed| self.shared.failed(failed))?
                    {
                        ExtractionOutcome::ExtractedText(text) => {
                            AnchoredTextAnswer::ExtractedText(text)
                        }
                        ExtractionOutcome::ExtractionDeclined(declined) => {
                            AnchoredTextAnswer::ExtractionDeclined(declined)
                        }
                    },
                )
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
                        method_of(&GET_RESOURCE_REPRESENTATION_AS_LD_JSON),
                        &GET_RESOURCE_REPRESENTATION_AS_LD_JSON.path_for(resource_id),
                        true,
                        |builder| accepting(builder, &GET_RESOURCE_REPRESENTATION_AS_LD_JSON),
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

    fn get_conversation<'a>(
        &'a self,
        conversation_id: &'a ConversationId,
    ) -> BoxFuture<'a, Result<Conversation, TransportError>> {
        Box::pin(async move {
            bus_log(
                ServiceTelemetryLogLinesBusOpsItem::GET,
                "content",
                &json!({ "conversationId": conversation_id }),
                None,
                None,
                active_trace().as_ref(),
            );
            self.shared
                .answer(
                    method_of(&GET_CONVERSATION),
                    &GET_CONVERSATION.path_for_conversation(conversation_id),
                    true,
                    |builder| builder,
                )
                .await
        })
    }

    fn get_conversation_run<'a>(
        &'a self,
        conversation_id: &'a ConversationId,
        run_id: &'a RunId,
    ) -> BoxFuture<'a, Result<ConversationRunDetail, TransportError>> {
        Box::pin(async move {
            bus_log(
                ServiceTelemetryLogLinesBusOpsItem::GET,
                "content",
                &json!({ "conversationId": conversation_id, "runId": run_id }),
                None,
                None,
                active_trace().as_ref(),
            );
            self.shared
                .answer(
                    method_of(&GET_CONVERSATION_RUN),
                    &GET_CONVERSATION_RUN.path_for_run(conversation_id, run_id),
                    true,
                    |builder| builder,
                )
                .await
        })
    }
}

impl HttpContentTransport {
    /// An upload in flight: `form` sent to `path` by `route`, its files'
    /// bytes counted as one and stated as `format`, and logged as `logged`
    /// with their size. It gives what the gateway answers, which is of the
    /// resource `resource_of` it.
    fn upload<T: DeserializeOwned + Schema>(
        &self,
        route: Route,
        path: String,
        form: Result<Form, TransportError>,
        mut logged: Value,
        format: String,
        resource_of: impl FnOnce(&T) -> ResourceId + Send + 'static,
    ) -> Upload<T> {
        let shared = self.shared.clone();
        let (progress, reports) = mpsc::unbounded_channel();
        let reported = Arc::new(Mutex::new(None));
        let sending = async move {
            let form = form.map_err(|refused| shared.failed(refused))?;
            // The first sending's openings, whose lengths are the upload's. A
            // held file that cannot be opened has none: the upload begins
            // stating none, and ends with its source's failure.
            let first = form.open().await;
            let lengths: Vec<Option<u64>> =
                first.iter().flatten().map(|opened| opened.length).collect();
            let size = first.as_deref().ok().and_then(size_of);
            if let Some(size) = size {
                logged["sizeBytes"] = json!(size);
            }
            // Once, before the first sending: one that repeats it does not
            // start the upload again.
            let _ = progress.send(UploadProgress::Started(UploadProgressStarted {
                total_bytes: size,
                ..UploadProgressStarted::new()
            }));
            let key = route.keyed.then(idempotency_key);
            let lent = Lent::default();
            let answer: T = xynolog_telemetry::content_put(&format, size, async {
                bus_log(
                    ServiceTelemetryLogLinesBusOpsItem::PUT,
                    "content",
                    &logged,
                    None,
                    None,
                    active_trace().as_ref(),
                );
                let first = Mutex::new(Some(first.map_err(|failed| shared.failed(failed))?));
                let (form, first, lengths, key, progress, reported, lent) =
                    (&form, &first, &lengths, &key, &progress, &reported, &lent);
                shared
                    .answer_at_length(method_of(&route), &path, true, move |builder| async move {
                        let taken = locked(first).take();
                        let opened = match taken {
                            Some(opened) => opened,
                            None => {
                                let opened = form.open().await?;
                                for (opened, stated) in opened.iter().zip(lengths) {
                                    if let (Some(now), Some(stated)) = (opened.length, *stated)
                                        && now != stated
                                    {
                                        return Err(TransportError::of_source(
                                            format!(
                                                "it is {now} bytes, not the {stated} it states"
                                            ),
                                            None,
                                        ));
                                    }
                                }
                                opened
                            }
                        };
                        let builder = match route.sends {
                            Some(media) => builder.header(
                                reqwest::header::CONTENT_TYPE,
                                format!("{media}; boundary={}", form.boundary),
                            ),
                            None => builder,
                        };
                        // With no length, the body is sent chunked.
                        let builder = match form.len(&opened) {
                            Some(length) => builder.header(reqwest::header::CONTENT_LENGTH, length),
                            None => builder,
                        };
                        let builder = match key {
                            Some(key) => {
                                builder.header(REQUEST_HEADER_IDEMPOTENCY_KEY, key.as_str())
                            }
                            None => builder,
                        };
                        let opened = opened.into_iter().map(|opened| lent.lend(opened)).collect();
                        Ok(builder.body(form.body(opened, progress.clone(), reported.clone())))
                    })
                    .await
            })
            .await?;
            Ok((resource_of(&answer), answer))
        };
        Upload::new(reports, Box::pin(sending))
    }

    /// The stored bytes, as they are, with their own media type: the request
    /// says that any will do, so a media type the application's client asks for
    /// brings no other. The deadline is on their beginning to arrive: how long
    /// they take after that is how many there are.
    async fn read(&self, target: &str) -> Result<reqwest::Response, TransportError> {
        self.shared
            .send(
                method_of(&GET_RESOURCE_REPRESENTATION),
                target,
                true,
                |builder| accepting(builder, &GET_RESOURCE_REPRESENTATION),
            )
            .await
    }
}

/// Why a resource has no anchored text to give, where that is what `refused`
/// says: nobody has added one yet, or it can have none, as its display is of
/// another kind or it has no display.
fn absent(refused: &Refused) -> Option<AnchoredTextAbsentKind> {
    let said = refused.said.as_ref()?;
    match refused.failure.status? {
        406 => match RepresentationNotAcceptable::deserialize(said).ok()?.code {
            RepresentationNotAcceptableCode::NotYet => Some(AnchoredTextAbsentKind::NotYet),
            RepresentationNotAcceptableCode::NoSuchType => Some(AnchoredTextAbsentKind::NoMap),
        },
        404 => match RepresentationNotFound::deserialize(said).ok()?.code {
            RepresentationNotFoundCode::Representation => Some(AnchoredTextAbsentKind::NoMap),
            RepresentationNotFoundCode::Resource => None,
        },
        _ => None,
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

/// What a read of a resource's bytes logs: the resource, the checksum it asks
/// for a representation by, and whether it is a stream.
fn asked(resource_id: &ResourceId, checksum: Option<&str>, stream: bool) -> Value {
    let mut asked = json!({ "resourceId": resource_id });
    if let Some(checksum) = checksum {
        asked["checksum"] = json!(checksum);
    }
    if stream {
        asked["stream"] = json!(true);
    }
    asked
}

/// A read of `target` whose bytes stopped coming.
fn interrupted(target: &str, error: &reqwest::Error) -> TransportError {
    TransportError::without_response(
        format!(
            "{} {target} ended before its bytes did: {error}",
            method_of(&GET_RESOURCE_REPRESENTATION)
        ),
        TransportErrorCode::Unavailable,
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use xynolog::testing::as_id;
    use xynolog::types::{
        AddedRepresentationRole, ByteSource, GivenTextKind, Instrument, InstrumentSettingsValue,
        JobAttempt, OriginLearned, ResourceOrigin, byte_source_of,
    };

    fn request() -> PutBinaryRequest {
        PutBinaryRequest {
            name: "A \"quoted\" name".to_owned(),
            file: byte_source_of(Bytes::from_static(&[0, 1, 2, 255])),
            format: "image/png".to_owned(),
            storage_uri: "file://uploads/a.png".to_owned(),
            entity_types: Some(vec!["Person".to_owned(), "Place".to_owned()]),
            language: Some("en".to_owned()),
            representations: None,
            source_annotation_id: None,
            source_resource_id: None,
            generation_prompt: None,
            originated_from: Some(ResourceOrigin {
                address: "https://example.org/pictures?name=a".to_owned(),
                learned: OriginLearned::Given,
            }),
            instrument: None,
            job_id: Some(as_id("job-1")),
            attempt: Some(JobAttempt(2)),
            is_draft: Some(true),
            clone_token: None,
            archive_original: None,
        }
    }

    /// The picture's strokes, and the words written on it.
    fn further_files() -> Vec<PutRepresentationRequest> {
        vec![
            PutRepresentationRequest::new(
                byte_source_of(Bytes::from_static(&[3, 4])),
                "application/vnd.apple.drawing",
                AddedRepresentationRole::Source,
                "file://uploads/a.drawing",
            ),
            PutRepresentationRequest {
                language: Some("es".to_owned()),
                ..PutRepresentationRequest::new(
                    byte_source_of("unas palabras"),
                    "text/plain",
                    AddedRepresentationRole::Other,
                    "file://uploads/a \"quoted\" place.txt",
                )
            },
        ]
    }

    /// What `form` sends before the bytes of its one file.
    fn before(form: &Form) -> &Bytes {
        let [(before, _)] = form.files.as_slice() else {
            panic!("a form of {} files", form.files.len());
        };
        before
    }

    fn text(form: &Bytes) -> String {
        String::from_utf8(form.to_vec()).expect("text")
    }

    #[test]
    fn a_form_carries_each_field_under_its_own_name_and_the_bytes_unchanged() {
        let form = Form::of_resource(&request()).expect("a form");
        let (before, after) = (text(before(&form)), text(&form.after));
        assert!(before.contains("name=\"name\"\r\n\r\nA \"quoted\" name\r\n"));
        assert!(before.contains("name=\"storageUri\"\r\n\r\nfile://uploads/a.png\r\n"));
        assert!(before.ends_with(
            "name=\"file\"; filename=\"A \\\"quoted\\\" name\"\r\nContent-Type: image/png\r\n\r\n"
        ));
        assert!(matches!(
            form.files[0].1,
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
        assert!(after.contains("name=\"attempt\"\r\n\r\n2\r\n"));
        assert!(after.contains("name=\"isDraft\"\r\n\r\ntrue\r\n"));
        assert!(
            !after.contains("sourceResourceId"),
            "an absent field is not sent"
        );
        assert!(after.ends_with(&format!("--{}--\r\n", form.boundary)));
    }

    #[tokio::test]
    async fn a_form_carries_each_further_file_as_a_part_and_says_what_they_are_in_their_order() {
        let mut several = request();
        several.representations = Some(further_files());
        let form = Form::of_resource(&several).expect("a form");
        let (_, sent, _) = sent(&form).await;
        let boundary = &form.boundary;
        let further = [
            [
                format!(
                    "\r\n--{boundary}\r\nContent-Disposition: form-data; name=\"representation\"; filename=\"a.drawing\"\r\nContent-Type: application/vnd.apple.drawing\r\n\r\n"
                )
                .as_bytes(),
                &[3, 4],
            ]
            .concat(),
            format!(
                "\r\n--{boundary}\r\nContent-Disposition: form-data; name=\"representation\"; filename=\"a \\\"quoted\\\" place.txt\"\r\nContent-Type: text/plain\r\n\r\nunas palabras"
            )
            .into_bytes(),
            format!(
                "\r\n--{boundary}\r\nContent-Disposition: form-data; name=\"representationFields\"\r\n\r\n{}\r\n--{boundary}\r\n",
                concat!(
                    r#"[{"format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://uploads/a.drawing"},"#,
                    r#"{"format":"text/plain","rel":"other","storageUri":"file://uploads/a \"quoted\" place.txt","language":"es"}]"#
                )
            )
            .into_bytes(),
        ]
        .concat();
        let display = [0, 1, 2, 255];
        assert!(
            sent.windows(display.len() + further.len())
                .any(|window| window == [display.as_slice(), &further].concat()),
            "{}",
            String::from_utf8_lossy(&sent)
        );
    }

    /// A name is a line of its part's headers, and stays one: a further
    /// file's comes from its place, which is the caller's text.
    #[test]
    fn a_files_name_with_line_breaks_in_it_adds_no_line_to_its_parts_headers() {
        let name = "a \"b\"\r\nX-Part: 1\r\n\r\nc";
        let words = PutRepresentationRequest::new(
            byte_source_of("unas palabras"),
            "text/plain",
            AddedRepresentationRole::Other,
            format!("file://uploads/{name}"),
        );
        let added = Form::of_representation(&words).expect("a form");
        let several = Form::of_resource(&PutBinaryRequest {
            name: name.to_owned(),
            representations: Some(vec![words]),
            ..request()
        })
        .expect("a form");
        for (form, nth, member, format) in [
            (&several, 0, "file", "image/png"),
            (&several, 1, "representation", "text/plain"),
            (&added, 0, "file", "text/plain"),
        ] {
            let before = text(&form.files[nth].0);
            assert!(
                before.ends_with(&format!(
                    "\r\n--{}\r\nContent-Disposition: form-data; name=\"{member}\"; filename=\"a \\\"b\\\"%0D%0AX-Part: 1%0D%0A%0D%0Ac\"\r\nContent-Type: {format}\r\n\r\n",
                    form.boundary
                )),
                "{before}"
            );
        }
    }

    #[test]
    fn a_form_of_no_further_files_says_nothing_of_them() {
        for none in [None, Some(Vec::new())] {
            let mut alone = request();
            alone.representations = none;
            let form = Form::of_resource(&alone).expect("a form");
            let form = text(&[before(&form).clone(), form.after.clone()].concat().into());
            assert!(!form.contains("representation"), "{form}");
        }
    }

    #[test]
    fn a_form_of_an_added_file_carries_each_field_and_the_file_under_the_end_of_its_place() {
        let [drawing, words] = further_files().try_into().expect("two files");
        let form = Form::of_representation(&words).expect("a form");
        let boundary = &form.boundary;
        assert_eq!(
            text(before(&form)),
            format!(
                "--{boundary}\r\nContent-Disposition: form-data; name=\"format\"\r\n\r\ntext/plain\r\n\
                 --{boundary}\r\nContent-Disposition: form-data; name=\"rel\"\r\n\r\nother\r\n\
                 --{boundary}\r\nContent-Disposition: form-data; name=\"storageUri\"\r\n\r\nfile://uploads/a \"quoted\" place.txt\r\n\
                 --{boundary}\r\nContent-Disposition: form-data; name=\"language\"\r\n\r\nes\r\n\
                 --{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"a \\\"quoted\\\" place.txt\"\r\nContent-Type: text/plain\r\n\r\n"
            )
        );
        assert_eq!(text(&form.after), format!("\r\n--{boundary}--\r\n"));
        let form = Form::of_representation(&drawing).expect("a form");
        assert!(
            !text(before(&form)).contains("language"),
            "an absent field is not sent"
        );
    }

    #[test]
    fn a_form_of_a_message_carries_what_it_says_of_its_turn_and_the_file_under_its_name() {
        let first = PutMessageRequest::new(
            "Where?",
            byte_source_of("Where does it begin?"),
            "text/plain",
        );
        let form = Form::of_message(&first).expect("a form");
        let boundary = &form.boundary;
        assert_eq!(
            text(before(&form)),
            format!(
                "--{boundary}\r\nContent-Disposition: form-data; name=\"name\"\r\n\r\nWhere?\r\n\
                 --{boundary}\r\nContent-Disposition: form-data; name=\"format\"\r\n\r\ntext/plain\r\n\
                 --{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"Where?\"\r\nContent-Type: text/plain\r\n\r\n"
            )
        );
        assert_eq!(text(&form.after), format!("\r\n--{boundary}--\r\n"));

        let answer = PutMessageRequest {
            prior_turn_id: Some("t-1".parse().expect("a turn's id")),
            run_id: Some("run-1".parse().expect("a run's id")),
            instrument: Some(vec![Instrument::new("gemma3:27b")]),
            ..first
        };
        let form = Form::of_message(&answer).expect("a form");
        assert_eq!(field(&form, "priorTurnId").as_deref(), Some("t-1"));
        assert_eq!(field(&form, "runId").as_deref(), Some("run-1"));
        assert_eq!(
            field(&form, "instrument").as_deref(),
            Some(r#"[{"name":"gemma3:27b"}]"#)
        );
    }

    /// The upload names no file and states no format: its part is named by
    /// which text it is, and has the media type the knowledge base keeps that
    /// text as.
    #[test]
    fn a_form_of_a_given_text_carries_which_text_it_is_and_its_bytes() {
        for (made_as, word, format) in [
            (GivenTextKind::Instructions, "instructions", "text/plain"),
            (
                GivenTextKind::ToolDefinitions,
                "tool-definitions",
                "application/json",
            ),
        ] {
            let form = Form::of_given_text(&PutGivenTextRequest {
                made_as,
                file: byte_source_of("[]"),
            })
            .expect("a form");
            let boundary = &form.boundary;
            assert_eq!(
                text(before(&form)),
                format!(
                    "--{boundary}\r\nContent-Disposition: form-data; name=\"madeAs\"\r\n\r\n{word}\r\n\
                     --{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"{word}\"\r\nContent-Type: {format}\r\n\r\n"
                )
            );
        }
    }

    /// The text `form` sends as its member `name`, or none when it sends no
    /// such member.
    fn field(form: &Form, name: &str) -> Option<String> {
        let mut whole: Vec<u8> = Vec::new();
        for (before, _) in &form.files {
            whole.extend_from_slice(before);
        }
        whole.extend_from_slice(&form.after);
        let whole = String::from_utf8(whole).expect("text");
        let (_, rest) = whole.split_once(&format!("name=\"{name}\"\r\n\r\n"))?;
        let (value, _) = rest.split_once("\r\n--").expect("the part ends");
        Some(value.to_owned())
    }

    /// The display, each further file and a file added to a resource say what
    /// each was made with, in a field that is the JSON text of what was
    /// given: an empty list is sent as one, and nothing given sends no field.
    /// Its numbers are written as every Xynolog SDK writes one.
    #[test]
    fn an_upload_says_what_each_file_was_made_with_as_it_was_given_or_says_nothing() {
        let model = Instrument {
            provider: Some("ollama".to_owned()),
            settings: Some(
                [("maxTokens", 512.0), ("temperature", 1e-6), ("topP", -0.0)]
                    .map(|(name, set)| (name.to_owned(), InstrumentSettingsValue::Number(set)))
                    .into(),
            ),
            ..Instrument::new("gemma3:27b")
        };
        let of_the_model = concat!(
            r#"[{"name":"gemma3:27b","provider":"ollama","#,
            r#""settings":{"maxTokens":512,"temperature":0.000001,"topP":0}}]"#
        );
        let given = [
            (None, None),
            (Some(Vec::new()), Some("[]")),
            (Some(vec![model]), Some(of_the_model)),
        ];
        for (of_the_display, display_text) in &given {
            for (of_a_file, file_text) in &given {
                let [drawing, words] = further_files().try_into().expect("two files");
                let words = PutRepresentationRequest {
                    instrument: of_a_file.clone(),
                    ..words
                };
                let added = Form::of_representation(&words).expect("a form");
                assert_eq!(field(&added, "instrument").as_deref(), *file_text);

                let form = Form::of_resource(&PutBinaryRequest {
                    instrument: of_the_display.clone(),
                    representations: Some(vec![drawing, words]),
                    ..request()
                })
                .expect("a form");
                assert_eq!(field(&form, "instrument").as_deref(), *display_text);
                let fields = field(&form, "representationFields").expect("two files' fields");
                let fields: Value = serde_json::from_str(&fields).expect("JSON");
                assert_eq!(fields[0].get("instrument"), None, "{fields}");
                assert_eq!(
                    fields[1].get("instrument"),
                    file_text.map(Value::from).as_ref()
                );
            }
        }
    }

    /// The length of the body `form` sends when it is stated, the body, and
    /// what it reported as it was sent.
    async fn sent(form: &Form) -> (Option<u64>, Bytes, Vec<UploadProgressProgress>) {
        let (progress, mut reported) = mpsc::unbounded_channel();
        let opened = form.open().await.expect("each source opens");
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
        let form = Form::of_resource(&large).expect("a form");
        let (length, sent, reports) = sent(&form).await;
        assert_eq!(length, Some(sent.len() as u64));
        assert_eq!(
            sent,
            [before(&form).clone(), file.clone(), form.after.clone()].concat()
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
        let form = Form::of_resource(&unsized_).expect("a form");
        let mut file = vec![1u8; UPLOAD_CHUNK + 1];
        file.extend([2, 3]);
        for sending in 1..=2 {
            let (length, sent, reports) = sent(&form).await;
            assert_eq!(length, None);
            assert_eq!(*locked(&opened), sending, "each sending opens it afresh");
            assert_eq!(
                sent,
                [
                    before(&form).clone(),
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
        let form = Form::of_resource(&empty).expect("a form");
        let (_, sent, reports) = sent(&form).await;
        assert_eq!(sent, [before(&form).clone(), form.after.clone()].concat());
        assert_eq!(
            reports,
            [UploadProgressProgress {
                total_bytes: Some(0),
                ..UploadProgressProgress::new(0)
            }]
        );
    }
}
