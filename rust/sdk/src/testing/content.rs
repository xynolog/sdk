//! A `ContentTransport` with no wire, for tests: it keeps the files
//! `put_binary` and `put_representation` receive and gives each back to a
//! read, and records every call made of it. A read of a resource nobody
//! stored, or of a checksum none of its files has, fails as `not-found`, and
//! so does adding a file to a resource nobody stored, as a gateway's would,
//! so a test that forgot to seed its content fails where it forgot rather
//! than on bytes the double made up. A resource holds the same bytes once, as
//! it does in a knowledge base, and no file replaces one: bytes a resource
//! does not hold yet, sent to a `storage_uri` where a file is already, of any
//! resource or of the same upload, fail as `conflict`, and nothing of that
//! upload is stored. An anchored text is one of its resource's files, and the
//! one that takes another's place: it is of the display's bytes, which have at
//! most one, and is refused as a knowledge base refuses it, but for what only
//! the record knows, a job's holder and the bytes the display had before.
//! Nobody names its place, so nothing says where it is stored. What a
//! resource's description names is a test's to answer, from
//! `representations`, and what a read of its anchored text comes to is what a
//! test seeded. A message put to a turn twice is one resource, and so is
//! a text a model is given, whoever gives it. What an upload says of a
//! conversation the double keeps nowhere but in its calls: a conversation and
//! a run are read as a test seeded them.

use crate::anchored_text::unpack_anchored_text;
use crate::errors::TransportError;
use crate::gateway_http::given_text_format;
use crate::locked;
use crate::media_types::derives_text_of;
use crate::service_texts::{
    archivist_messages_http_representation_place_taken,
    archivist_messages_http_representation_text_not_derived,
    archivist_messages_http_representation_text_of_other_content,
    archivist_messages_http_representation_text_replaced,
    archivist_messages_http_upload_place_taken,
};
use crate::transport::{BoxFuture, ContentTransport, Upload};
use crate::types::{
    AddRepresentationResponse, AddedRepresentationRole, AnchoredTextAnswer,
    AnchoredTextFieldsFormat, Binary, ByteSource, Conversation, ConversationId,
    ConversationRunDetail, CreateResourceResponse, GetAnnotationsResponse, GetResourceResponse,
    Opened, PutAnchoredTextRequest, PutBinaryRequest, PutGivenTextRequest, PutMessageRequest,
    PutRepresentationRequest, Representation, RepresentationRel, ResourceId,
    ResourceRepresentation, ResourceRepresentationStream, RunId, TurnId, UploadProgress,
    UploadProgressProgress, UploadProgressStarted,
};
use ring::digest::{SHA256, digest};
use serde_json::json;
use std::collections::HashMap;
use std::pin::Pin;
use std::sync::{Arc, Mutex};
use std::task::{Context, Poll};
use tokio::sync::mpsc;

/// One call made of the content transport.
#[derive(Debug, Clone)]
pub enum ContentCall {
    /// An upload of a resource: the bytes its display's source gave when it
    /// was opened, and those each further file's did, in their order.
    PutBinary {
        request: Box<PutBinaryRequest>,
        bytes: bytes::Bytes,
        representations: Vec<bytes::Bytes>,
    },
    /// An upload of one more file of a resource, and the bytes its source
    /// gave when it was opened.
    PutRepresentation {
        resource_id: ResourceId,
        request: Box<PutRepresentationRequest>,
        bytes: bytes::Bytes,
    },
    /// An upload of a resource's anchored text, and the bytes its source gave
    /// when it was opened.
    PutAnchoredText {
        resource_id: ResourceId,
        request: Box<PutAnchoredTextRequest>,
        bytes: bytes::Bytes,
    },
    /// An upload of a message to a turn, and the bytes its source gave when it
    /// was opened.
    PutMessage {
        conversation_id: ConversationId,
        turn_id: TurnId,
        request: Box<PutMessageRequest>,
        bytes: bytes::Bytes,
    },
    /// An upload of a text a model is given, and the bytes its source gave
    /// when it was opened.
    PutGivenText {
        request: PutGivenTextRequest,
        bytes: bytes::Bytes,
    },
    GetBinary {
        resource_id: ResourceId,
        checksum: Option<String>,
    },
    GetBinaryStream {
        resource_id: ResourceId,
        checksum: Option<String>,
    },
    GetAnchoredText(ResourceId),
    GetResourceGraph(ResourceId),
    GetAnnotations(ResourceId),
    GetConversation(ConversationId),
    GetConversationRun(ConversationId, RunId),
}

/// The checksum a representation states of its bytes: their SHA-256, in
/// lowercase hexadecimal.
fn checksum_of(bytes: &[u8]) -> String {
    digest(&SHA256, bytes)
        .as_ref()
        .iter()
        .map(|byte| format!("{byte:02x}"))
        .collect()
}

/// A file a resource holds: what the resource says of it, and its bytes.
struct Held {
    representation: Representation,
    bytes: bytes::Bytes,
}

impl Held {
    /// `bytes` as a file a resource holds, stated as `stated` states it, with
    /// their size. An empty language is none, as an upload sends none.
    fn of(stated: Representation, bytes: bytes::Bytes) -> Held {
        Held {
            representation: Representation {
                language: stated.language.filter(|language| !language.is_empty()),
                byte_size: Some(bytes.len() as u64),
                ..stated
            },
            bytes,
        }
    }

    /// `bytes` as the file `request` adds to a resource.
    fn added(request: PutRepresentationRequest, bytes: bytes::Bytes) -> Held {
        Held::of(
            Representation {
                rel: Some(rel_of(request.rel)),
                storage_uri: Some(request.storage_uri),
                language: request.language,
                instrument: request.instrument,
                ..Representation::new(request.format, checksum_of(&bytes))
            },
            bytes,
        )
    }
}

/// A resource's files: its display, and those beside it.
struct Files {
    display: Held,
    further: Vec<Held>,
}

impl Files {
    fn of(display: Held) -> Files {
        Files {
            display,
            further: Vec::new(),
        }
    }

    fn all(&self) -> impl Iterator<Item = &Held> {
        std::iter::once(&self.display).chain(&self.further)
    }

    /// The display, or the file whose bytes have `checksum`.
    fn named(&self, checksum: Option<&str>) -> Option<&Held> {
        match checksum {
            None => Some(&self.display),
            Some(checksum) => self
                .all()
                .find(|held| held.representation.checksum == checksum),
        }
    }

    /// Whether one of them is at `place`.
    fn are_at(&self, place: &str) -> bool {
        self.all()
            .any(|held| held.representation.storage_uri.as_deref() == Some(place))
    }

    /// Hold `file`, and give what the resource then says of it: of bytes it
    /// holds already, what it said of them, and nothing is stored. None, and
    /// nothing is stored, where its place `is_taken` by another.
    fn hold(&mut self, file: Held, is_taken: bool) -> Option<Representation> {
        if let Some(held) = self.named(Some(&file.representation.checksum)) {
            return Some(held.representation.clone());
        }
        if is_taken {
            return None;
        }
        let representation = file.representation.clone();
        self.further.push(file);
        Some(representation)
    }

    /// Hold `bytes` as the anchored text of the display's, in place of the one
    /// they have, and give what the resource then says of it. Refused, and
    /// nothing is stored, in the order and the words of the Archivist's
    /// refusals: bytes that are none, a display whose text is not derived, a
    /// text of other bytes, and one in place of another than they have.
    fn hold_text(
        &mut self,
        request: PutAnchoredTextRequest,
        bytes: bytes::Bytes,
    ) -> Result<Representation, TransportError> {
        unpack_anchored_text(&bytes).map_err(|refused| bad_request(refused.message))?;
        let display = &self.display.representation;
        if !derives_text_of(&display.media_type) {
            return Err(bad_request(
                archivist_messages_http_representation_text_not_derived(&display.media_type),
            ));
        }
        if display.checksum != request.content_checksum {
            return Err(bad_request(
                archivist_messages_http_representation_text_of_other_content(),
            ));
        }
        let is_text =
            |held: &Held| held.representation.rel == Some(RepresentationRel::AnchoredText);
        let had = self.further.iter().position(is_text);
        let text = Held::of(
            Representation {
                rel: Some(RepresentationRel::AnchoredText),
                content_checksum: Some(request.content_checksum),
                language: request.language,
                instrument: request.instrument,
                ..Representation::new(
                    AnchoredTextFieldsFormat::ApplicationVndXynologAnchoredTextPlusJson.as_str(),
                    checksum_of(&bytes),
                )
            },
            bytes,
        );
        let representation = text.representation.clone();
        let named = had.map(|at| self.further[at].representation.checksum.clone());
        match had {
            // Sent again, it is the one they have, whatever it is in place of.
            Some(at) if self.further[at].representation == representation => {}
            _ if named != request.replaces => {
                let named = named.as_deref().unwrap_or("none");
                return Err(conflict(
                    archivist_messages_http_representation_text_replaced(named),
                ));
            }
            Some(at) => self.further[at] = text,
            None => self.further.push(text),
        }
        Ok(representation)
    }
}

#[derive(Default)]
struct Inner {
    stored: Mutex<HashMap<ResourceId, Files>>,
    anchored_texts: Mutex<HashMap<ResourceId, AnchoredTextAnswer>>,
    graphs: Mutex<HashMap<ResourceId, GetResourceResponse>>,
    annotations: Mutex<HashMap<ResourceId, GetAnnotationsResponse>>,
    /// The resource each turn's message is.
    messages: Mutex<HashMap<(ConversationId, TurnId), ResourceId>>,
    /// The resource each text a model is given is, by its bytes.
    given_texts: Mutex<HashMap<bytes::Bytes, ResourceId>>,
    conversations: Mutex<HashMap<ConversationId, Conversation>>,
    conversation_runs: Mutex<HashMap<(ConversationId, RunId), ConversationRunDetail>>,
    calls: Mutex<Vec<ContentCall>>,
}

/// Keep `files` among those `stored` as a new resource's, under an id of this
/// double's making.
fn keep(stored: &mut HashMap<ResourceId, Files>, files: Files) -> ResourceId {
    let resource_id: ResourceId = super::as_id(&format!("test-content-{}", stored.len() + 1));
    stored.insert(resource_id.clone(), files);
    resource_id
}

fn not_found(what: &str, of: impl std::fmt::Display) -> TransportError {
    TransportError::of_status(
        format!("InMemoryContent: no {what} stored for {of}"),
        404,
        None,
    )
}

fn bad_request(message: String) -> TransportError {
    TransportError::of_status(message, 400, None)
}

fn conflict(message: String) -> TransportError {
    TransportError::of_status(message, 409, None)
}

/// See the module's documentation.
#[derive(Clone, Default)]
pub struct InMemoryContent {
    inner: Arc<Inner>,
}

impl InMemoryContent {
    pub fn new() -> InMemoryContent {
        InMemoryContent::default()
    }

    /// Store `content` as the display of `resource_id`, and its only file.
    pub fn seed(&self, resource_id: &ResourceId, content: ResourceRepresentation) {
        let display = Representation {
            rel: Some(RepresentationRel::Display),
            ..Representation::new(content.content_type, checksum_of(&content.data.0))
        };
        locked(&self.inner.stored).insert(
            resource_id.clone(),
            Files::of(Held::of(display, content.data.0)),
        );
    }

    /// Store `answer` as what a read of the anchored text of `resource_id`
    /// gives.
    pub fn seed_anchored_text(&self, resource_id: &ResourceId, answer: AnchoredTextAnswer) {
        locked(&self.inner.anchored_texts).insert(resource_id.clone(), answer);
    }

    /// Store `graph` as the description of `resource_id`.
    pub fn seed_graph(&self, resource_id: &ResourceId, graph: GetResourceResponse) {
        locked(&self.inner.graphs).insert(resource_id.clone(), graph);
    }

    /// Store `annotations` as the annotations of `resource_id`.
    pub fn seed_annotations(&self, resource_id: &ResourceId, annotations: GetAnnotationsResponse) {
        locked(&self.inner.annotations).insert(resource_id.clone(), annotations);
    }

    /// What `resource_id` holds, its display first: what a test answers a
    /// request for its description with. None of one nobody stored.
    pub fn representations(&self, resource_id: &ResourceId) -> Vec<Representation> {
        locked(&self.inner.stored)
            .get(resource_id)
            .into_iter()
            .flat_map(Files::all)
            .map(|held| held.representation.clone())
            .collect()
    }

    /// Store `conversation` as what a read of it gives.
    pub fn seed_conversation(&self, conversation: Conversation) {
        locked(&self.inner.conversations)
            .insert(conversation.conversation_id.clone(), conversation);
    }

    /// Store `run` as what a read of it gives.
    pub fn seed_conversation_run(&self, run: ConversationRunDetail) {
        locked(&self.inner.conversation_runs)
            .insert((run.conversation_id.clone(), run.run.run_id.clone()), run);
    }

    /// Every call made, in order.
    pub fn calls(&self) -> Vec<ContentCall> {
        locked(&self.inner.calls).clone()
    }

    fn read(
        &self,
        resource_id: &ResourceId,
        checksum: Option<&str>,
    ) -> Result<ResourceRepresentation, TransportError> {
        locked(&self.inner.stored)
            .get(resource_id)
            .and_then(|files| files.named(checksum))
            .map(|held| ResourceRepresentation {
                data: Binary(held.bytes.clone()),
                content_type: held.representation.media_type.clone(),
            })
            .ok_or_else(|| match checksum {
                None => not_found("content", resource_id),
                Some(checksum) => {
                    not_found(&format!("content of checksum {checksum}"), resource_id)
                }
            })
    }

    /// An upload of `files`, each read whole in its turn and all counted as
    /// one, answered with what `store` makes of the bytes each gave.
    fn upload<T>(
        &self,
        files: Vec<ByteSource>,
        store: impl FnOnce(&Inner, Vec<bytes::Bytes>) -> Result<(ResourceId, T), TransportError>
        + Send
        + 'static,
    ) -> Upload<T> {
        let (progress, reported) = mpsc::unbounded_channel();
        let inner = self.inner.clone();
        Upload::new(
            reported,
            Box::pin(async move {
                // A held file that cannot be opened has no length: the upload
                // begins stating none, and ends with its source's failure.
                let opened = open_each(&files).await;
                let total_bytes = opened
                    .as_ref()
                    .ok()
                    .and_then(|opened| opened.iter().map(|opened| opened.length).sum());
                let _ = progress.send(UploadProgress::Started(UploadProgressStarted {
                    total_bytes,
                    ..UploadProgressStarted::new()
                }));
                let mut bytes = Vec::with_capacity(files.len());
                for opened in opened? {
                    bytes.push(read_whole(opened).await?);
                }
                let bytes_uploaded = bytes.iter().map(|bytes| bytes.len() as u64).sum();
                let _ = progress.send(UploadProgress::Progress(UploadProgressProgress {
                    total_bytes,
                    ..UploadProgressProgress::new(bytes_uploaded)
                }));
                store(&inner, bytes)
            }),
        )
    }
}

/// Each source opened, in their order.
async fn open_each(files: &[ByteSource]) -> Result<Vec<Opened>, TransportError> {
    let mut opened = Vec::with_capacity(files.len());
    for file in files {
        opened.push(file.open().await?);
    }
    Ok(opened)
}

/// Every byte an opening of a source gives, read once and held to the
/// length it states: a source that fails fails the upload, as it does over
/// the wire.
async fn read_whole(opened: Opened) -> Result<bytes::Bytes, TransportError> {
    let mut bytes = opened.bytes;
    let mut whole = bytes::BytesMut::new();
    while let Some(read) = tokio_stream::StreamExt::next(&mut bytes).await {
        whole.extend_from_slice(&read?);
    }
    Ok(whole.freeze())
}

/// What a representation says it is for, of a file added for `role`: the
/// wire's one word for both.
fn rel_of(role: AddedRepresentationRole) -> RepresentationRel {
    match serde_json::from_value(json!(role)) {
        Ok(rel) => rel,
        Err(refused) => unreachable!("a file is added for what no representation is: {refused}"),
    }
}

/// A stream of the one chunk it was made with.
struct Once(Option<bytes::Bytes>);

impl futures_core::Stream for Once {
    type Item = Result<bytes::Bytes, TransportError>;

    fn poll_next(mut self: Pin<&mut Self>, _: &mut Context<'_>) -> Poll<Option<Self::Item>> {
        Poll::Ready(self.0.take().map(Ok))
    }
}

impl ContentTransport for InMemoryContent {
    /// Stored under an id of this double's making, `test-content-<n>`.
    fn put_binary(&self, request: PutBinaryRequest) -> Upload<CreateResourceResponse> {
        let further = request.representations.iter().flatten();
        let files = std::iter::once(&request.file)
            .chain(further.map(|further| &further.file))
            .cloned()
            .collect();
        self.upload(files, move |inner, mut files| {
            let representations = files.split_off(1);
            let bytes = files.remove(0);
            // Held as the call is recorded too, so that uploads are recorded in
            // the order they are stored.
            let mut stored = locked(&inner.stored);
            locked(&inner.calls).push(ContentCall::PutBinary {
                request: Box::new(request.clone()),
                bytes: bytes.clone(),
                representations: representations.clone(),
            });
            let is_taken = |place: &str| stored.values().any(|files| files.are_at(place));
            let refused = |place: &str| conflict(archivist_messages_http_upload_place_taken(place));
            if is_taken(&request.storage_uri) {
                return Err(refused(&request.storage_uri));
            }
            let display = Representation {
                rel: Some(RepresentationRel::Display),
                storage_uri: Some(request.storage_uri),
                language: request.language,
                instrument: request.instrument,
                ..Representation::new(request.format, checksum_of(&bytes))
            };
            let mut held = Files::of(Held::of(display, bytes));
            let further = request.representations.into_iter().flatten();
            for (further, bytes) in further.zip(representations) {
                let place = further.storage_uri.clone();
                let is_taken = held.are_at(&place) || is_taken(&place);
                held.hold(Held::added(further, bytes), is_taken)
                    .ok_or_else(|| refused(&place))?;
            }
            let resource_id = keep(&mut stored, held);
            let created = CreateResourceResponse {
                resource_id: resource_id.clone(),
            };
            Ok((resource_id, created))
        })
    }

    /// Answered with the representation that holds the bytes its source gave:
    /// the one `request` states, or the one that held them before.
    fn put_representation(
        &self,
        resource_id: &ResourceId,
        request: PutRepresentationRequest,
    ) -> Upload<AddRepresentationResponse> {
        let resource_id = resource_id.clone();
        self.upload(vec![request.file.clone()], move |inner, mut files| {
            let bytes = files.remove(0);
            let mut stored = locked(&inner.stored);
            locked(&inner.calls).push(ContentCall::PutRepresentation {
                resource_id: resource_id.clone(),
                request: Box::new(request.clone()),
                bytes: bytes.clone(),
            });
            let place = request.storage_uri.clone();
            let is_taken = stored.values().any(|files| files.are_at(&place));
            let representation = stored
                .get_mut(&resource_id)
                .ok_or_else(|| not_found("content", &resource_id))?
                .hold(Held::added(request, bytes), is_taken)
                .ok_or_else(|| {
                    conflict(archivist_messages_http_representation_place_taken(&place))
                })?;
            Ok((resource_id, AddRepresentationResponse { representation }))
        })
    }

    /// Answered with the text as its resource holds it.
    fn put_anchored_text(
        &self,
        resource_id: &ResourceId,
        request: PutAnchoredTextRequest,
    ) -> Upload<AddRepresentationResponse> {
        let resource_id = resource_id.clone();
        self.upload(vec![request.file.clone()], move |inner, mut files| {
            let bytes = files.remove(0);
            let mut stored = locked(&inner.stored);
            locked(&inner.calls).push(ContentCall::PutAnchoredText {
                resource_id: resource_id.clone(),
                request: Box::new(request.clone()),
                bytes: bytes.clone(),
            });
            let representation = stored
                .get_mut(&resource_id)
                .ok_or_else(|| not_found("content", &resource_id))?
                .hold_text(request, bytes)?;
            Ok((resource_id, AddRepresentationResponse { representation }))
        })
    }

    /// Answered with the resource the turn's message is: one of this double's
    /// making, or the one put there before.
    fn put_message(
        &self,
        conversation_id: &ConversationId,
        turn_id: &TurnId,
        request: PutMessageRequest,
    ) -> Upload<CreateResourceResponse> {
        let turn = (conversation_id.clone(), turn_id.clone());
        self.upload(vec![request.file.clone()], move |inner, mut files| {
            let bytes = files.remove(0);
            let resource_id = locked(&inner.messages)
                .entry(turn.clone())
                .or_insert_with(|| {
                    let display = Representation {
                        rel: Some(RepresentationRel::Display),
                        instrument: request.instrument.clone(),
                        ..Representation::new(request.format.clone(), checksum_of(&bytes))
                    };
                    keep(
                        &mut locked(&inner.stored),
                        Files::of(Held::of(display, bytes.clone())),
                    )
                })
                .clone();
            let (conversation_id, turn_id) = turn;
            locked(&inner.calls).push(ContentCall::PutMessage {
                conversation_id,
                turn_id,
                request: Box::new(request),
                bytes,
            });
            let created = CreateResourceResponse {
                resource_id: resource_id.clone(),
            };
            Ok((resource_id, created))
        })
    }

    /// Answered with the resource that holds the text: one of this double's
    /// making, or the one that held it before.
    fn put_given_text(&self, request: PutGivenTextRequest) -> Upload<CreateResourceResponse> {
        self.upload(vec![request.file.clone()], move |inner, mut files| {
            let bytes = files.remove(0);
            let resource_id = locked(&inner.given_texts)
                .entry(bytes.clone())
                .or_insert_with(|| {
                    let display = Representation {
                        rel: Some(RepresentationRel::Display),
                        ..Representation::new(
                            given_text_format(request.made_as),
                            checksum_of(&bytes),
                        )
                    };
                    keep(
                        &mut locked(&inner.stored),
                        Files::of(Held::of(display, bytes.clone())),
                    )
                })
                .clone();
            locked(&inner.calls).push(ContentCall::PutGivenText { request, bytes });
            let created = CreateResourceResponse {
                resource_id: resource_id.clone(),
            };
            Ok((resource_id, created))
        })
    }

    fn get_binary<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: Option<&'a str>,
    ) -> BoxFuture<'a, Result<ResourceRepresentation, TransportError>> {
        Box::pin(async move {
            locked(&self.inner.calls).push(ContentCall::GetBinary {
                resource_id: resource_id.clone(),
                checksum: checksum.map(str::to_owned),
            });
            self.read(resource_id, checksum)
        })
    }

    fn get_binary_stream<'a>(
        &'a self,
        resource_id: &'a ResourceId,
        checksum: Option<&'a str>,
    ) -> BoxFuture<'a, Result<ResourceRepresentationStream, TransportError>> {
        Box::pin(async move {
            locked(&self.inner.calls).push(ContentCall::GetBinaryStream {
                resource_id: resource_id.clone(),
                checksum: checksum.map(str::to_owned),
            });
            let content = self.read(resource_id, checksum)?;
            Ok(ResourceRepresentationStream {
                stream: Box::pin(Once(Some(content.data.0))),
                content_type: content.content_type,
            })
        })
    }

    fn get_anchored_text<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<AnchoredTextAnswer, TransportError>> {
        Box::pin(async move {
            locked(&self.inner.calls).push(ContentCall::GetAnchoredText(resource_id.clone()));
            locked(&self.inner.anchored_texts)
                .get(resource_id)
                .cloned()
                .ok_or_else(|| not_found("anchored text", resource_id))
        })
    }

    fn get_resource_graph<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<GetResourceResponse, TransportError>> {
        Box::pin(async move {
            locked(&self.inner.calls).push(ContentCall::GetResourceGraph(resource_id.clone()));
            locked(&self.inner.graphs)
                .get(resource_id)
                .cloned()
                .ok_or_else(|| not_found("description", resource_id))
        })
    }

    fn get_annotations<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<GetAnnotationsResponse, TransportError>> {
        Box::pin(async move {
            locked(&self.inner.calls).push(ContentCall::GetAnnotations(resource_id.clone()));
            locked(&self.inner.annotations)
                .get(resource_id)
                .cloned()
                .ok_or_else(|| not_found("annotations", resource_id))
        })
    }

    fn get_conversation<'a>(
        &'a self,
        conversation_id: &'a ConversationId,
    ) -> BoxFuture<'a, Result<Conversation, TransportError>> {
        Box::pin(async move {
            locked(&self.inner.calls).push(ContentCall::GetConversation(conversation_id.clone()));
            locked(&self.inner.conversations)
                .get(conversation_id)
                .cloned()
                .ok_or_else(|| not_found("conversation", conversation_id))
        })
    }

    fn get_conversation_run<'a>(
        &'a self,
        conversation_id: &'a ConversationId,
        run_id: &'a RunId,
    ) -> BoxFuture<'a, Result<ConversationRunDetail, TransportError>> {
        Box::pin(async move {
            let run = (conversation_id.clone(), run_id.clone());
            let read = locked(&self.inner.conversation_runs).get(&run).cloned();
            locked(&self.inner.calls).push(ContentCall::GetConversationRun(run.0, run.1));
            read.ok_or_else(|| not_found("run", format!("{conversation_id}/{run_id}")))
        })
    }
}
