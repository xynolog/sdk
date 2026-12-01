//! A `ContentTransport` with no wire, for tests: it keeps what `put_binary`
//! receives and gives it back to a read, and records every call made of it.
//! A read of a resource nobody stored fails as `not-found`, as a gateway's
//! would, so a test that forgot to seed its content fails where it forgot
//! rather than on bytes the double made up. A read of an anchored text
//! nobody seeded fails the same way, though a gateway would answer
//! `unknown`: an answer is a test's to give.

use crate::errors::TransportError;
use crate::locked;
use crate::transport::{BoxFuture, ContentTransport, Upload};
use crate::types::{
    AnchoredTextAnswer, Binary, CreateResourceResponse, GetAnnotationsResponse,
    GetResourceResponse, Opened, PutBinaryRequest, ResourceId, ResourceRepresentation,
    ResourceRepresentationStream, UploadProgress, UploadProgressProgress, UploadProgressStarted,
};
use std::collections::HashMap;
use std::pin::Pin;
use std::sync::{Arc, Mutex};
use std::task::{Context, Poll};
use tokio::sync::mpsc;

/// One call made of the content transport.
#[derive(Debug, Clone)]
pub enum ContentCall {
    /// An upload, and the bytes its source gave when it was opened.
    PutBinary {
        request: Box<PutBinaryRequest>,
        bytes: bytes::Bytes,
    },
    GetBinary(ResourceId),
    GetBinaryStream(ResourceId),
    GetResourceGraph(ResourceId),
    GetAnnotations(ResourceId),
    GetAnchoredText(ResourceId),
}

#[derive(Default)]
struct Inner {
    stored: Mutex<HashMap<ResourceId, ResourceRepresentation>>,
    graphs: Mutex<HashMap<ResourceId, GetResourceResponse>>,
    annotations: Mutex<HashMap<ResourceId, GetAnnotationsResponse>>,
    anchored_texts: Mutex<HashMap<ResourceId, AnchoredTextAnswer>>,
    calls: Mutex<Vec<ContentCall>>,
}

fn not_found(what: &str, resource_id: &ResourceId) -> TransportError {
    TransportError::of_status(
        format!("InMemoryContent: no {what} stored for {resource_id}"),
        404,
        None,
    )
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

    /// Store `content` as the bytes of `resource_id`.
    pub fn seed(&self, resource_id: &ResourceId, content: ResourceRepresentation) {
        locked(&self.inner.stored).insert(resource_id.clone(), content);
    }

    /// Store `graph` as the description of `resource_id`.
    pub fn seed_graph(&self, resource_id: &ResourceId, graph: GetResourceResponse) {
        locked(&self.inner.graphs).insert(resource_id.clone(), graph);
    }

    /// Store `annotations` as the annotations of `resource_id`.
    pub fn seed_annotations(&self, resource_id: &ResourceId, annotations: GetAnnotationsResponse) {
        locked(&self.inner.annotations).insert(resource_id.clone(), annotations);
    }

    /// Store `answer` as what a read of `resource_id`'s anchored text gives.
    pub fn seed_anchored_text(&self, resource_id: &ResourceId, answer: AnchoredTextAnswer) {
        locked(&self.inner.anchored_texts).insert(resource_id.clone(), answer);
    }

    /// Every call made, in order.
    pub fn calls(&self) -> Vec<ContentCall> {
        locked(&self.inner.calls).clone()
    }

    fn read(&self, resource_id: &ResourceId) -> Result<ResourceRepresentation, TransportError> {
        locked(&self.inner.stored)
            .get(resource_id)
            .cloned()
            .ok_or_else(|| not_found("content", resource_id))
    }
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
    fn put_binary(&self, request: PutBinaryRequest) -> Upload {
        let (progress, reported) = mpsc::unbounded_channel();
        let inner = self.inner.clone();
        Upload::new(
            reported,
            Box::pin(async move {
                // A held file that cannot be opened has no length: the upload
                // begins stating none, and ends with its source's failure.
                let opened = request.file.open().await;
                let total_bytes = opened.as_ref().ok().and_then(|opened| opened.length);
                let _ = progress.send(UploadProgress::Started(UploadProgressStarted {
                    total_bytes,
                    ..UploadProgressStarted::new()
                }));
                let bytes = read_whole(opened?).await?;
                let resource_id = {
                    let mut stored = locked(&inner.stored);
                    let resource_id: ResourceId =
                        super::as_id(&format!("test-content-{}", stored.len() + 1));
                    stored.insert(
                        resource_id.clone(),
                        ResourceRepresentation {
                            data: Binary(bytes.clone()),
                            content_type: request.format.clone(),
                        },
                    );
                    resource_id
                };
                let bytes_uploaded = bytes.len() as u64;
                locked(&inner.calls).push(ContentCall::PutBinary {
                    request: Box::new(request),
                    bytes,
                });
                let _ = progress.send(UploadProgress::Progress(UploadProgressProgress {
                    total_bytes,
                    ..UploadProgressProgress::new(bytes_uploaded)
                }));
                Ok(CreateResourceResponse { resource_id })
            }),
        )
    }

    fn get_binary<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<ResourceRepresentation, TransportError>> {
        Box::pin(async move {
            locked(&self.inner.calls).push(ContentCall::GetBinary(resource_id.clone()));
            self.read(resource_id)
        })
    }

    fn get_binary_stream<'a>(
        &'a self,
        resource_id: &'a ResourceId,
    ) -> BoxFuture<'a, Result<ResourceRepresentationStream, TransportError>> {
        Box::pin(async move {
            locked(&self.inner.calls).push(ContentCall::GetBinaryStream(resource_id.clone()));
            let content = self.read(resource_id)?;
            Ok(ResourceRepresentationStream {
                stream: Box::pin(Once(Some(content.data.0))),
                content_type: content.content_type,
            })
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
}
