//! Browse: reads. The queries (`Cached`) answer from the client's cache and
//! stay true as the knowledge base changes; the one-shot reads are asked
//! once and never kept; and the signals are this viewer's own, with the one
//! report among them going over the wire.
//!
//! What keeps a query true is protocol/specs/src/client/refresh.json
//! (`crate::refresh`), which the client's refresher applies to the caches
//! here (`super::refresher`): each event on the bus, and the reopening of a
//! dropped stream, asks again for the queries its row names, writes the ones
//! whose new value the event carries, and ends the ones whose entity is gone
//! (protocol/contract/CACHE-SEMANTICS.md B12–B13b, B19, B20).

use super::refresher::Subject;
use crate::anchored_text::{anchored_text_checksum, unpack_anchored_text};
use crate::bus::{self, LIMITS_OPERATIONS, Operation, operation};
use crate::cache::{
    Cache, CacheKey, CachePersister, CacheValue, Persistence, Refused, StoragePersister,
};
use crate::cached::{Cached, Keyed, Observed, Source};
use crate::channels::{
    BrowseAnnotationHistoryRequested, BrowseAnnotationRequested, BrowseClick,
    BrowseConversationsRequested, BrowseDirectoryRequested, BrowseEnginesRequested,
    BrowseEntityTypesRequested, BrowseEventsRequested, BrowseKbRequested, BrowseProfilesRequested,
    BrowseResourceOpen, BrowseResourceRequested, BrowseResourceViewed, BrowseResourcesRequested,
    BrowseTagSchemasRequested,
};
use crate::client::{CachePersistence, Links, Owner};
use crate::errors::{
    BusRequestError, BusRequestErrorCode, SessionErrorCode, TransportError, TransportErrorCode,
    XynologError,
};
use crate::locked;
use crate::option_defaults::{BROWSE_FILES_DIR_PATH, BROWSE_FILES_SORT};
use crate::prelude::BrowseNamespace;
use crate::refresh::CacheQuery;
use crate::required::Held;
use crate::resources::{checksum_of, decode_representation, refusal};
use crate::session::{WHOLE_KEY, cache_key};
use crate::state_unit::StateUnit;
use crate::transport::{BoxFuture, ContentTransport};
use crate::types::{
    Agent, AnchorRect, AnchoredTextAbsent, AnchoredTextAnswer, Annotation, AttributedEvent,
    BrowseAnnotationHistoryRequest, BrowseAnnotationRequest, BrowseClickEvent,
    BrowseConversationsRequest, BrowseDirectoryRequest, BrowseDirectoryRequestSort,
    BrowseDirectoryResultResponse, BrowseEnginesRequest, BrowseEntityTypesRequest,
    BrowseEventsRequest, BrowseKbRequest, BrowseProfilesRequest, BrowseResourceOpenEvent,
    BrowseResourceRequest, BrowseResourceViewedEvent, BrowseResourcesRequest,
    BrowseTagSchemasRequest, CacheState, Conversation, ConversationRunDetail, EngineEntry,
    EngineLimits, EngineWithLimits, EnginesWithLimits, Envelope, ExtractionOutcome,
    GetAnnotationHistoryResponse, GetAnnotationsResponse, GetResourceResponse,
    InferenceLimitsResult, KbDescription, ListConversationsResponse, ListResourcesResponse,
    ResourceDescriptor, ResourceRepresentationStream, TagSchema,
};
use crate::types::{
    AnnotationId, ConversationId, ResourceId, ResourceRepresentation, RunId, UserId,
};
use futures_core::Stream;
use serde::de::{DeserializeOwned, Error as _, Unexpected};
use serde::{Deserialize, Deserializer, Serialize, Serializer};
use serde_json::Map;
use std::collections::HashMap;
use std::pin::Pin;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex, OnceLock};
use std::task::{Context, Poll};
use tokio_stream::wrappers::WatchStream;

/// The key of a query the knowledge base has one of. A kept one keeps its one
/// entry under it, written as protocol/specs/src/session/stored.json's
/// `wholeKey`; read from anything else, it is refused, so an entry under
/// another key is one the query never kept.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct WholeKey;

impl Serialize for WholeKey {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        serializer.serialize_str(WHOLE_KEY)
    }
}

impl<'de> Deserialize<'de> for WholeKey {
    fn deserialize<D: Deserializer<'de>>(deserializer: D) -> Result<WholeKey, D::Error> {
        let key = String::deserialize(deserializer)?;
        if key == WHOLE_KEY {
            Ok(WholeKey)
        } else {
            Err(D::Error::invalid_value(
                Unexpected::Str(&key),
                &"the whole key",
            ))
        }
    }
}

/// The engines, each with the limits reported of it.
fn joined(engines: Vec<EngineEntry>, reported: &[EngineLimits]) -> EnginesWithLimits {
    EnginesWithLimits(
        engines
            .into_iter()
            .map(|entry| {
                let limits = reported
                    .iter()
                    .find(|report| report.engine == entry.engine)
                    .map(|report| report.limits.clone());
                EngineWithLimits {
                    engine: entry.engine,
                    limits,
                }
            })
            .collect(),
    )
}

/// Every future's output, in their order, each run as far as it will go
/// before the next is looked at.
async fn all<'a, T>(futures: Vec<BoxFuture<'a, T>>) -> Vec<T> {
    let mut pending: Vec<Option<BoxFuture<'a, T>>> = futures.into_iter().map(Some).collect();
    let mut done: Vec<Option<T>> = pending.iter().map(|_| None).collect();
    std::future::poll_fn(|cx| {
        for (slot, output) in pending.iter_mut().zip(done.iter_mut()) {
            if let Some(future) = slot
                && let Poll::Ready(value) = future.as_mut().poll(cx)
            {
                *output = Some(value);
                *slot = None;
            }
        }
        if pending.iter().all(Option::is_none) {
            Poll::Ready(())
        } else {
            Poll::Pending
        }
    })
    .await;
    done.into_iter().flatten().collect()
}

/// The engines one key holder reports the limits of, its result held to its
/// channel (`bus::held_to`). A holder that is down, silent or mistaken
/// reports none: its engines show no limits, and the engines are not held up
/// by it for longer than a request waits.
async fn limits_reported(links: &Links, operation: &Operation) -> Vec<EngineLimits> {
    let Ok(result) = bus::result_of(
        &*links.transport,
        operation,
        Map::new(),
        links.timing.bus_request_timeout,
    )
    .await
    else {
        return Vec::new();
    };
    bus::held_to(operation.result, result.bus_frame.payload)
        .ok()
        .and_then(|read| serde_json::from_value::<InferenceLimitsResult>(read).ok())
        .map(|reported| reported.response.limits)
        .unwrap_or_default()
}

// ── The caches ──────────────────────────────────────────────────────────

/// The caches the namespace's queries answer from. A query's cache is named
/// as protocol/specs/src/client/refresh.json names the query: what the table
/// persists is reached by that name (`Live::kept`, generated).
pub(super) struct Live {
    pub(super) resource: Cache<ResourceId, ResourceDescriptor>,
    pub(super) resources: Cache<BrowseResourcesRequest, ListResourcesResponse>,
    pub(super) annotations: Cache<ResourceId, GetAnnotationsResponse>,
    pub(super) annotation: Cache<AnnotationId, Annotation>,
    /// The resource each annotation that was asked for is of: an annotation
    /// is kept by its own id, and a request for it names its resource too.
    pub(super) annotation_of: Arc<Mutex<HashMap<AnnotationId, ResourceId>>>,
    pub(super) conversations: Cache<BrowseConversationsRequest, ListConversationsResponse>,
    pub(super) conversation: Cache<ConversationId, Conversation>,
    /// Each run by its conversation's id and its own.
    pub(super) conversation_run: Cache<(ConversationId, RunId), ConversationRunDetail>,
    pub(super) entity_types: Cache<WholeKey, Vec<String>>,
    pub(super) tag_schemas: Cache<WholeKey, Vec<TagSchema>>,
    pub(super) engines: Cache<WholeKey, Vec<EngineEntry>>,
    /// Each key holder's report of its engines' limits, by the operation
    /// that asks it.
    pub(super) limits: Cache<&'static str, Vec<EngineLimits>>,
    pub(super) events: Cache<ResourceId, Vec<AttributedEvent>>,
    /// What every write of the persisted caches goes through.
    writes: Arc<Writes>,
}

/// The one lock every write of a client's persisted caches is made under,
/// whichever cache it is of, and whether they write at all any more. A write
/// is a cache's values and the stream's places they carry; once a session
/// owns the client, it is made only while the session's sign-in names the
/// person it is kept for, so that check and the write it allows are one
/// step under the lock. Stopping takes the lock: a write under way finishes
/// first, and none is made after (`XynologClient::stop_persisting`).
#[derive(Default)]
struct Writes {
    stopped: tokio::sync::Mutex<bool>,
    /// The session that owns the client, once one does.
    owner: OnceLock<Owner>,
    /// The session's sign-in could not record a person the gateway named:
    /// it was said, nothing more is recorded, and nothing more is written.
    unrecordable: AtomicBool,
}

impl Writes {
    /// Whether what is kept for the person whose key is `person_key` may be
    /// written now, asked under the lock (`stopped`): while the sign-in of
    /// the session that owns the client names them. Once it does not
    /// (forgotten, here or in another context, however it was forgotten,
    /// or replaced by a sign-in of someone else, or of someone the gateway
    /// has not named yet) nothing more is written for the client's life,
    /// and what it had not written is dropped, which is no failure
    /// (protocol/specs/src/session/persisted-cases.json, `crossTab`). So
    /// what forgetting the sign-in deletes, the client does not put back. A
    /// sign-in that cannot be read is not known to name the person: nothing
    /// more is written either, and the session says so once
    /// (`session.keep-failed`). A client no session owns writes for the
    /// person its persistence names.
    async fn names(&self, person_key: &str, stopped: &mut bool) -> bool {
        let Some(owner) = self.owner.get() else {
            return true;
        };
        match owner.kept.held().await {
            Ok(held) => {
                let named = held.is_some_and(|held| held.person_key.as_deref() == Some(person_key));
                if !named {
                    *stopped = true;
                }
                named
            }
            Err(unread) => {
                *stopped = true;
                (owner.says)(
                    SessionErrorCode::KeepFailed,
                    format!(
                        "The sign-in could not be read before what the client keeps was saved, so it keeps nothing more: {unread}"
                    ),
                );
                false
            }
        }
    }

    /// See `XynologClient::record_person_key`.
    async fn record(&self, access: &str, person_key: &str) -> bool {
        let Some(owner) = self.owner.get() else {
            return false;
        };
        if self.unrecordable.load(Ordering::SeqCst) {
            return false;
        }
        match owner.kept.record_person_key(access, person_key).await {
            Ok(named) => named,
            Err(unrecorded) => {
                // Nothing more is written, kept from the sign-in's own
                // naming or not, once this is said.
                *self.stopped.lock().await = true;
                if !self.unrecordable.swap(true, Ordering::SeqCst) {
                    (owner.says)(
                        SessionErrorCode::KeepFailed,
                        format!(
                            "The sign-in could not record the person the gateway named, so the client keeps nothing more: {unrecorded}"
                        ),
                    );
                }
                false
            }
        }
    }

    /// A write the storage refused: said by the session that owns the
    /// client (`session.save-refused`), or, by a client no session owns,
    /// logged. The save stays owed.
    fn refused(&self, refusal: &(dyn std::error::Error + Send + Sync)) {
        match self.owner.get() {
            Some(owner) => (owner.says)(
                SessionErrorCode::SaveRefused,
                format!(
                    "The storage refused a write of what the client keeps, which is owed until the client's next change or its closing: {refusal}"
                ),
            ),
            None => crate::cache::warned(refusal),
        }
    }

    /// Who a cache kept here tells of each save its storage refused.
    fn refusals(self: &Arc<Self>) -> Refused {
        let writes = self.clone();
        Arc::new(move |refusal: &(dyn std::error::Error + Send + Sync)| writes.refused(refusal))
    }
}

/// A persister whose every save is made under its client's `Writes`, for
/// the person whose key is `person_key`, and none once they have stopped.
struct Through<K, V> {
    persister: StoragePersister<K, V>,
    writes: Arc<Writes>,
    person_key: String,
}

impl<K, V> CachePersister<K, V> for Through<K, V>
where
    K: Serialize + DeserializeOwned + Eq + std::hash::Hash + Send + Sync + 'static,
    V: Serialize + DeserializeOwned + Held + Send + Sync + 'static,
{
    fn load(&self) -> Option<HashMap<K, V>> {
        self.persister.load()
    }

    fn written(
        &self,
        key: &K,
        value: &V,
    ) -> Result<String, Box<dyn std::error::Error + Send + Sync>> {
        self.persister.written(key, value)
    }

    fn save<'a>(
        &'a self,
        entries: &'a HashMap<K, String>,
    ) -> BoxFuture<'a, Result<(), Box<dyn std::error::Error + Send + Sync>>> {
        Box::pin(async move {
            let mut stopped = self.writes.stopped.lock().await;
            if *stopped || !self.writes.names(&self.person_key, &mut stopped).await {
                return Ok(());
            }
            self.persister.save(entries).await
        })
    }
}

/// Where `persistence` keeps the persisted query `query`, written under
/// `writes` to its storage.
fn persister<K, V>(
    persistence: &CachePersistence,
    writes: &Arc<Writes>,
    query: CacheQuery,
) -> Arc<dyn CachePersister<K, V>>
where
    K: CacheKey + Serialize + DeserializeOwned,
    V: CacheValue + Serialize + DeserializeOwned + Held,
{
    Arc::new(Through {
        persister: StoragePersister::new(
            persistence.storage.clone(),
            cache_key(&persistence.kb_id, &persistence.person_key, query),
        ),
        writes: writes.clone(),
        person_key: persistence.person_key.clone(),
    })
}

/// A cache a persisted query answers from, whatever its keys and values.
trait Kept {
    /// What it is doing that what it has saved may not yet hold.
    fn persistence(&self) -> Persistence;

    /// Keep it in `persistence` from now on, as the query `query`, written
    /// under `writes`.
    fn attach(&self, persistence: &CachePersistence, writes: &Arc<Writes>, query: CacheQuery);

    /// Wait for the save its disposal began.
    fn flushed(&self) -> BoxFuture<'_, ()>;
}

impl<K, V> Kept for Cache<K, V>
where
    K: CacheKey + Serialize + DeserializeOwned,
    V: CacheValue + Serialize + DeserializeOwned + Held,
{
    fn persistence(&self) -> Persistence {
        Cache::persistence(self)
    }

    fn attach(&self, persistence: &CachePersistence, writes: &Arc<Writes>, query: CacheQuery) {
        Cache::attach(
            self,
            persister(persistence, writes, query),
            writes.refusals(),
        );
    }

    fn flushed(&self) -> BoxFuture<'_, ()> {
        Box::pin(Cache::flushed(self))
    }
}

include!("../generated/live_kept.rs");

fn events_of(resource_id: &ResourceId) -> BrowseEventsRequest {
    BrowseEventsRequest {
        resource_id: resource_id.clone(),
        r#type: None,
        user_id: None,
        limit: None,
    }
}

impl Live {
    fn new(
        links: &Links,
        content: &Arc<dyn ContentTransport>,
        persistence: Option<&CachePersistence>,
    ) -> Arc<Live> {
        let annotation_of: Arc<Mutex<HashMap<AnnotationId, ResourceId>>> = Arc::default();
        let writes: Arc<Writes> = Arc::default();
        let asking = |links: &Links| links.clone();

        let resource = Cache::new({
            let links = asking(links);
            move |resource_id: ResourceId| {
                let links = links.clone();
                async move {
                    let answer = links
                        .request::<BrowseResourceRequested>(&BrowseResourceRequest { resource_id })
                        .await?;
                    Ok(answer.response.resource)
                }
            }
        });
        let resources = Cache::new({
            let links = asking(links);
            move |filters: BrowseResourcesRequest| {
                let links = links.clone();
                async move {
                    let answer = links.request::<BrowseResourcesRequested>(&filters).await?;
                    Ok(answer.response)
                }
            }
        });
        let annotations = Cache::new({
            let content = content.clone();
            move |resource_id: ResourceId| {
                let content = content.clone();
                async move { Ok(content.get_annotations(&resource_id).await?) }
            }
        });
        let annotation = Cache::new({
            let links = asking(links);
            let annotation_of = annotation_of.clone();
            move |annotation_id: AnnotationId| {
                let links = links.clone();
                let resource_id = locked(&annotation_of).get(&annotation_id).cloned();
                async move {
                    let Some(resource_id) = resource_id else {
                        return Err(BusRequestError::new(
                            BusRequestErrorCode::Rejected,
                            format!(
                                "Cannot ask for annotation {annotation_id}: the resource it is of is not known"
                            ),
                        )
                        .into());
                    };
                    let answer = links
                        .request::<BrowseAnnotationRequested>(&BrowseAnnotationRequest {
                            resource_id,
                            annotation_id,
                        })
                        .await?;
                    Ok(answer.response.annotation)
                }
            }
        });
        let conversations = Cache::new({
            let links = asking(links);
            move |filters: BrowseConversationsRequest| {
                let links = links.clone();
                async move {
                    let answer = links
                        .request::<BrowseConversationsRequested>(&filters)
                        .await?;
                    Ok(answer.response)
                }
            }
        });
        let conversation = Cache::new({
            let content = content.clone();
            move |conversation_id: ConversationId| {
                let content = content.clone();
                async move { Ok(content.get_conversation(&conversation_id).await?) }
            }
        });
        let conversation_run = Cache::new({
            let content = content.clone();
            move |(conversation_id, run_id): (ConversationId, RunId)| {
                let content = content.clone();
                async move {
                    Ok(content
                        .get_conversation_run(&conversation_id, &run_id)
                        .await?)
                }
            }
        });
        let entity_types = Cache::new({
            let links = asking(links);
            move |_: WholeKey| {
                let links = links.clone();
                async move {
                    let answer = links
                        .request::<BrowseEntityTypesRequested>(&BrowseEntityTypesRequest {})
                        .await?;
                    Ok(answer.response.entity_types)
                }
            }
        });
        let tag_schemas = Cache::new({
            let links = asking(links);
            move |_: WholeKey| {
                let links = links.clone();
                async move {
                    let answer = links
                        .request::<BrowseTagSchemasRequested>(&BrowseTagSchemasRequest {})
                        .await?;
                    Ok(answer.response.tag_schemas)
                }
            }
        });
        let engines = Cache::new({
            let links = asking(links);
            move |_: WholeKey| {
                let links = links.clone();
                async move {
                    let answer = links
                        .request::<BrowseEnginesRequested>(&BrowseEnginesRequest {})
                        .await?;
                    Ok(answer.response.engines)
                }
            }
        });
        let limits = Cache::new({
            let links = asking(links);
            move |holder: &'static str| {
                let links = links.clone();
                async move {
                    Ok(match operation(holder) {
                        Some(operation) => limits_reported(&links, operation).await,
                        None => Vec::new(),
                    })
                }
            }
        });
        let events = Cache::new({
            let links = asking(links);
            move |resource_id: ResourceId| {
                let links = links.clone();
                async move {
                    let answer = links
                        .request::<BrowseEventsRequested>(&events_of(&resource_id))
                        .await?;
                    Ok(answer.response.events)
                }
            }
        });

        let live = Live {
            resource,
            resources,
            annotations,
            annotation,
            annotation_of,
            conversations,
            conversation,
            conversation_run,
            entity_types,
            tag_schemas,
            engines,
            limits,
            events,
            writes,
        };
        if let Some(persistence) = persistence {
            live.attach(persistence);
        }
        Arc::new(live)
    }

    /// B13b: the event carries the value. The table's own build refuses a
    /// row that writes a query no event carries a value for.
    pub(super) fn write(&self, query: CacheQuery, subject: &Subject) {
        let (Some(resource), Some(written)) = (&subject.resource, &subject.written) else {
            return;
        };
        match query {
            // Patched into the resource's list. A list being fetched has it
            // patched into what the fetch answers, so neither the event nor
            // the answer is lost.
            CacheQuery::Annotations => {
                let written = written.clone();
                if let Err(refused) = self
                    .annotations
                    .patch(resource, move |list| written_into(list, &written))
                {
                    self.writes.refused(refused.as_ref());
                }
            }
            CacheQuery::Annotation => {
                locked(&self.annotation_of).insert(written.id.clone(), resource.clone());
                if let Err(refused) = self.annotation.set(&written.id, written.clone()) {
                    self.writes.refused(refused.as_ref());
                }
            }
            _ => {}
        }
    }

    /// B13a: the event says the entity is gone. Only an annotation is ever
    /// said to be.
    pub(super) fn remove(&self, query: CacheQuery, subject: &Subject) {
        if let (CacheQuery::Annotation, Some(annotation)) = (query, &subject.annotation) {
            self.annotation_gone(annotation);
        }
    }

    /// An annotation the cache holds is ended as not found. What says which
    /// resource it was of is kept: an observer arriving at the ended key asks
    /// the service, and that request names the resource.
    fn annotation_gone(&self, annotation_id: &AnnotationId) {
        let id = annotation_id.clone();
        if self.annotation.known(&id) {
            self.annotation.remove(
                &id,
                Box::new(XynologError::from(BusRequestError::new(
                    BusRequestErrorCode::NotFound,
                    format!("Annotation {annotation_id} was removed"),
                ))),
            );
        }
    }

    /// Keep each persisted query's cache in `persistence` from now on.
    fn attach(&self, persistence: &CachePersistence) {
        for (query, cache) in self.kept() {
            cache.attach(persistence, &self.writes, query);
        }
    }

    fn dispose(&self) {
        self.resource.dispose();
        self.resources.dispose();
        self.annotations.dispose();
        self.annotation.dispose();
        self.conversations.dispose();
        self.conversation.dispose();
        self.conversation_run.dispose();
        self.entity_types.dispose();
        self.tag_schemas.dispose();
        self.engines.dispose();
        self.limits.dispose();
        self.events.dispose();
        locked(&self.annotation_of).clear();
    }
}

impl Drop for Live {
    fn drop(&mut self) {
        self.dispose();
    }
}

/// The engines are out of date, and so is what each key holder reported.
pub(super) fn invalidate_engines(
    engines: &Cache<WholeKey, Vec<EngineEntry>>,
    limits: &Cache<&'static str, Vec<EngineLimits>>,
) {
    engines.invalidate(&WholeKey);
    for holder in LIMITS_OPERATIONS {
        limits.invalidate(holder);
    }
}

// ── What a query answers from ───────────────────────────────────────────

/// The engines with each key holder's limits joined on.
struct Engines {
    engines: Cache<WholeKey, Vec<EngineEntry>>,
    limits: Cache<&'static str, Vec<EngineLimits>>,
}

/// The engines' state, with what the key holders have reported so far: a
/// holder that has not answered delays only its own engines' limits.
struct Joined {
    engines: WatchStream<CacheState<Vec<EngineEntry>>>,
    reports: Vec<WatchStream<CacheState<Vec<EngineLimits>>>>,
    entries: Option<CacheState<Vec<EngineEntry>>>,
    reported: Vec<Vec<EngineLimits>>,
}

impl Stream for Joined {
    type Item = CacheState<EnginesWithLimits>;

    fn poll_next(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<Option<Self::Item>> {
        let this = &mut *self;
        let mut changed = false;
        loop {
            match Pin::new(&mut this.engines).poll_next(cx) {
                Poll::Ready(Some(state)) => {
                    this.entries = Some(state);
                    changed = true;
                }
                Poll::Ready(None) => return Poll::Ready(None),
                Poll::Pending => break,
            }
        }
        for (report, reported) in this.reports.iter_mut().zip(this.reported.iter_mut()) {
            while let Poll::Ready(Some(state)) = Pin::new(&mut *report).poll_next(cx) {
                *reported = state.ready().cloned().unwrap_or_default();
                changed = true;
            }
        }
        match (&this.entries, changed) {
            (Some(entries), true) => Poll::Ready(Some(
                entries
                    .clone()
                    .map(|entries| joined(entries, &this.reported.concat())),
            )),
            _ => Poll::Pending,
        }
    }
}

impl Source<EnginesWithLimits> for Engines {
    fn fresh(
        &self,
    ) -> BoxFuture<'static, Result<EnginesWithLimits, Arc<dyn std::error::Error + Send + Sync>>>
    {
        enum Answer {
            Engines(Result<Vec<EngineEntry>, Arc<dyn std::error::Error + Send + Sync>>),
            Limits(Vec<EngineLimits>),
        }
        // The engines are asked for first; each key holder's limits after them.
        let mut asked: Vec<BoxFuture<'static, Answer>> = vec![Box::pin({
            let engines = self.engines.fetch(&WholeKey);
            async move { Answer::Engines(engines.await) }
        })];
        for holder in LIMITS_OPERATIONS {
            let limits = self.limits.fetch(holder);
            asked.push(Box::pin(async move {
                Answer::Limits(limits.await.unwrap_or_default())
            }));
        }
        Box::pin(async move {
            let mut engines = Vec::new();
            let mut reported = Vec::new();
            for answer in all(asked).await {
                match answer {
                    Answer::Engines(entries) => engines = entries?,
                    Answer::Limits(limits) => reported.extend(limits),
                }
            }
            Ok(joined(engines, &reported))
        })
    }

    fn watch(&self) -> Observed<EnginesWithLimits> {
        Observed::new(
            Joined {
                engines: self.engines.observe(&WholeKey),
                reports: LIMITS_OPERATIONS
                    .iter()
                    .map(|holder| self.limits.observe(holder))
                    .collect(),
                entries: None,
                reported: LIMITS_OPERATIONS.iter().map(|_| Vec::new()).collect(),
            },
            None,
        )
    }

    fn invalidate(&self) {
        invalidate_engines(&self.engines, &self.limits);
    }
}

pub struct Browse {
    links: Links,
    content: Arc<dyn ContentTransport>,
    pub(super) live: Arc<Live>,
}

impl Browse {
    pub(crate) fn new(
        links: Links,
        content: Arc<dyn ContentTransport>,
        persistence: Option<&CachePersistence>,
    ) -> Browse {
        Browse {
            live: Live::new(&links, &content, persistence),
            links,
            content,
        }
    }

    /// The anchored text that a resource's description names now. The inner
    /// failure is of a file that is not there, or holds other bytes than the
    /// description says: a newer description may name another.
    async fn described_text(
        &self,
        resource_id: &ResourceId,
    ) -> Result<Result<AnchoredTextAnswer, TransportError>, XynologError> {
        let described = self
            .links
            .request::<BrowseResourceRequested>(&BrowseResourceRequest {
                resource_id: resource_id.clone(),
            })
            .await?;
        let checksum = match anchored_text_checksum(&described.response.resource) {
            Ok(checksum) => checksum,
            Err(kind) => {
                return Ok(Ok(AnchoredTextAnswer::AnchoredTextAbsent(
                    AnchoredTextAbsent { kind },
                )));
            }
        };
        let bytes = match self.content.get_binary(resource_id, Some(checksum)).await {
            Ok(content) => content.data.0,
            Err(gone) if gone.code == TransportErrorCode::NotFound => return Ok(Err(gone)),
            Err(failed) => return Err(failed.into()),
        };
        if checksum_of(&bytes) != checksum {
            return Ok(Err(refusal(format!(
                "The file read as {resource_id}'s anchored text is not the one of checksum {checksum}"
            ))));
        }
        Ok(Ok(match unpack_anchored_text(&bytes)? {
            ExtractionOutcome::ExtractedText(text) => AnchoredTextAnswer::ExtractedText(text),
            ExtractionOutcome::ExtractionDeclined(declined) => {
                AnchoredTextAnswer::ExtractionDeclined(declined)
            }
        }))
    }

    /// What each cache the client's storage keeps is doing.
    fn kept(&self) -> impl Iterator<Item = Persistence> + '_ {
        self.live
            .kept()
            .into_iter()
            .map(|(_, cache)| cache.persistence())
    }

    /// Whether every cache the client's storage keeps is at rest: none is
    /// fetching, and none owes a save.
    pub(crate) fn persistence_settled(&self) -> bool {
        self.kept().all(|kept| !kept.fetching && !kept.saving)
    }

    /// Whether a cache the client's storage keeps has a fetch in flight.
    pub(crate) fn kept_fetching(&self) -> bool {
        self.kept().any(|kept| kept.fetching)
    }

    /// See `XynologClient::attach_persistence`.
    pub(crate) fn attach_persistence(&self, persistence: &CachePersistence) {
        self.live.attach(persistence);
    }

    /// See `XynologClient::owned_by`.
    pub(crate) fn owned_by(&self, owner: Owner) {
        let _ = self.live.writes.owner.set(owner);
    }

    /// See `XynologClient::record_person_key`.
    pub(crate) async fn record_person_key(&self, access: &str, person_key: &str) -> bool {
        self.live.writes.record(access, person_key).await
    }

    /// See `XynologClient::stop_persisting`.
    pub(crate) async fn stop_persisting(&self) {
        *self.live.writes.stopped.lock().await = true;
    }

    /// End the queries: every watcher's stream ends, and the save each
    /// cache owed its storage is begun (`flushed`).
    pub(crate) fn dispose(&self) {
        self.live.dispose();
    }

    /// Wait for the saves disposal began.
    pub(crate) async fn flushed(&self) {
        let flushing: Vec<BoxFuture<'_, ()>> = self
            .live
            .kept()
            .into_iter()
            .map(|(_, cache)| cache.flushed())
            .collect();
        for flushed in flushing {
            flushed.await;
        }
    }

    /// A query of one resource: watching it holds the resource's scope.
    fn of_resource<K, V, T>(
        &self,
        cache: &Cache<K, V>,
        key: &K,
        resource_id: &ResourceId,
        view: fn(V) -> T,
    ) -> Cached<T>
    where
        K: CacheKey,
        V: CacheValue,
        T: 'static,
    {
        Cached::of(Keyed {
            cache: cache.clone(),
            key: key.clone(),
            view,
            scope: Some((self.links.transport.clone(), resource_id.clone())),
        })
    }

    /// A query no resource's scope carries the events of: watching it holds
    /// none.
    fn of_no_resource<K, V>(&self, cache: &Cache<K, V>, key: K) -> Cached<V>
    where
        K: CacheKey,
        V: CacheValue,
    {
        Cached::of(Keyed {
            cache: cache.clone(),
            key,
            view: |value| value,
            scope: None,
        })
    }

    /// A query of the knowledge base as a whole.
    fn of_the_whole<V>(&self, cache: &Cache<WholeKey, V>) -> Cached<V>
    where
        V: CacheValue,
    {
        self.of_no_resource(cache, WholeKey)
    }
}

impl BrowseNamespace for Browse {
    // ── Queries ─────────────────────────────────────────────────────────

    fn resource(&self, resource_id: &ResourceId) -> Cached<ResourceDescriptor> {
        self.of_resource(&self.live.resource, resource_id, resource_id, |value| value)
    }

    /// A page of the resources `filters` admits: the page they state, and the
    /// service's own when they state none. A list is a query's answer:
    /// it is asked for again when a resource is created, updated, cloned or
    /// moved, and when a dropped stream reopens, and not by a change to a
    /// resource whose scope the client does not hold. Finding resources by
    /// text is `match_.resources`.
    fn resources(&self, filters: Option<BrowseResourcesRequest>) -> Cached<ListResourcesResponse> {
        self.of_no_resource(&self.live.resources, filters.unwrap_or_default())
    }

    /// A resource's annotations. Read as content is, and not over the bus.
    fn annotations(&self, resource_id: &ResourceId) -> Cached<Vec<Annotation>> {
        self.of_resource(&self.live.annotations, resource_id, resource_id, |list| {
            list.annotations
        })
    }

    fn annotation(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
    ) -> Cached<Annotation> {
        locked(&self.live.annotation_of).insert(annotation_id.clone(), resource_id.clone());
        self.of_resource(&self.live.annotation, annotation_id, resource_id, |value| {
            value
        })
    }

    /// A page of the conversations `filters` admits, the one last added to
    /// first: the page they state, and the service's own when they state
    /// none.
    fn conversations(
        &self,
        filters: Option<BrowseConversationsRequest>,
    ) -> Cached<ListConversationsResponse> {
        self.of_no_resource(&self.live.conversations, filters.unwrap_or_default())
    }

    /// A conversation: its turns, each naming the one it comes after, and the
    /// runs of models over it. Read as content is, and not over the bus.
    fn conversation(&self, conversation_id: &ConversationId) -> Cached<Conversation> {
        self.of_no_resource(&self.live.conversation, conversation_id.clone())
    }

    /// One run over a conversation: what the model was given and shown, each
    /// tool it called, what came of the call, and how the run ended. Read as
    /// content is, and not over the bus.
    fn conversation_run(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
    ) -> Cached<ConversationRunDetail> {
        self.of_no_resource(
            &self.live.conversation_run,
            (conversation_id.clone(), run_id.clone()),
        )
    }

    fn entity_types(&self) -> Cached<Vec<String>> {
        self.of_the_whole(&self.live.entity_types)
    }

    fn tag_schemas(&self) -> Cached<Vec<TagSchema>> {
        self.of_the_whole(&self.live.tag_schemas)
    }

    /// The knowledge base's engines, asked for first, each with its limits
    /// as the service holding its credentials reports them.
    fn engines(&self) -> Cached<EnginesWithLimits> {
        Cached::of(Engines {
            engines: self.live.engines.clone(),
            limits: self.live.limits.clone(),
        })
    }

    fn events(&self, resource_id: &ResourceId) -> Cached<Vec<AttributedEvent>> {
        self.of_resource(&self.live.events, resource_id, resource_id, |value| value)
    }

    // ── One-shot reads ──────────────────────────────────────────────────

    /// A resource's bytes, its display's, as the text they are
    /// (`resources::decode_representation`): in the charset their content
    /// type states, UTF-8 when it states none, and in the encoding of a
    /// byte-order mark where they begin with one. Without the `charsets`
    /// feature, only when that is UTF-8. A resource whose text is not its
    /// bytes is refused: a PDF, whose text is `resource_anchored_text`'s, and
    /// an image, which has none.
    async fn resource_content(&self, resource_id: &ResourceId) -> Result<String, XynologError> {
        let content = self.content.get_binary(resource_id, None).await?;
        Ok(decode_representation(
            &content.data.0,
            &content.content_type,
        )?)
    }

    /// A resource's description as linked data: itself and its annotations.
    async fn resource_graph(
        &self,
        resource_id: &ResourceId,
    ) -> Result<GetResourceResponse, XynologError> {
        Ok(self.content.get_resource_graph(resource_id).await?)
    }

    /// A resource's anchored text, the one read from its display's present
    /// bytes: the text with the place of each word, or a decline that says why
    /// it has none. Where nobody has added one yet, or the resource can have
    /// none, the answer says that.
    ///
    /// The resource's description names it, and its bytes are read by their
    /// checksum and are that checksum's. A newer text of the same content is
    /// written over the older one before the record says so: where the file is
    /// gone, or holds other bytes, the read begins again from the description,
    /// once, and a second time fails.
    ///
    /// It never waits for a text. Whoever wants to know when one is there
    /// reads again as the resource's `yield:representation-added` and
    /// `yield:updated` arrive.
    async fn resource_anchored_text(
        &self,
        resource_id: &ResourceId,
    ) -> Result<AnchoredTextAnswer, XynologError> {
        if let Ok(answer) = self.described_text(resource_id).await? {
            return Ok(answer);
        }
        Ok(self.described_text(resource_id).await??)
    }

    /// A resource's bytes, unchanged, with their media type: its display's,
    /// or, given a `checksum`, those of the representation that has it.
    async fn resource_representation(
        &self,
        resource_id: &ResourceId,
        checksum: Option<&str>,
    ) -> Result<ResourceRepresentation, XynologError> {
        Ok(self.content.get_binary(resource_id, checksum).await?)
    }

    /// The same, as a stream.
    async fn resource_representation_stream(
        &self,
        resource_id: &ResourceId,
        checksum: Option<&str>,
    ) -> Result<ResourceRepresentationStream, XynologError> {
        Ok(self
            .content
            .get_binary_stream(resource_id, checksum)
            .await?)
    }

    async fn resource_events(
        &self,
        resource_id: &ResourceId,
    ) -> Result<Vec<AttributedEvent>, XynologError> {
        let answer = self
            .links
            .request::<BrowseEventsRequested>(&events_of(resource_id))
            .await?;
        Ok(answer.response.events)
    }

    async fn annotation_history(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
    ) -> Result<GetAnnotationHistoryResponse, XynologError> {
        let answer = self
            .links
            .request::<BrowseAnnotationHistoryRequested>(&BrowseAnnotationHistoryRequest {
                resource_id: resource_id.clone(),
                annotation_id: annotation_id.clone(),
            })
            .await?;
        Ok(answer.response)
    }

    /// The entries of a directory of the knowledge base's tree. A path or
    /// an order left out is its default of `option_defaults`.
    async fn files(
        &self,
        dir_path: Option<&str>,
        sort: Option<BrowseDirectoryRequestSort>,
    ) -> Result<BrowseDirectoryResultResponse, XynologError> {
        let answer = self
            .links
            .request::<BrowseDirectoryRequested>(&BrowseDirectoryRequest {
                path: dir_path.unwrap_or(BROWSE_FILES_DIR_PATH).to_owned(),
                sort: Some(sort.unwrap_or(BROWSE_FILES_SORT)),
            })
            .await?;
        Ok(answer.response)
    }

    /// Everybody the knowledge base knows by name, or those of `dids`: whom a
    /// job can be asked of, and who somebody is that a job or an event names.
    async fn profiles(&self, dids: Option<Vec<UserId>>) -> Result<Vec<Agent>, XynologError> {
        let answer = self
            .links
            .request::<BrowseProfilesRequested>(&BrowseProfilesRequest { dids })
            .await?;
        Ok(answer.response.profiles)
    }

    /// What the knowledge base says of itself: its name and domain, and its
    /// working tree's branch. Asked every time: a branch changes with no
    /// event to say so.
    async fn kb(&self) -> Result<KbDescription, XynologError> {
        let answer = self
            .links
            .request::<BrowseKbRequested>(&BrowseKbRequest {})
            .await?;
        Ok(answer.response)
    }

    // ── Signals ─────────────────────────────────────────────────────────

    /// Signal: open an annotation for this viewer, and where it is on this
    /// viewer's screen when that is known.
    fn click(
        &self,
        annotation_id: &AnnotationId,
        anchor_rect: Option<AnchorRect>,
    ) -> Result<(), XynologError> {
        self.links.signal::<BrowseClick>(
            &BrowseClickEvent {
                anchor_rect,
                annotation_id: annotation_id.clone(),
            },
            Envelope::default(),
        )
    }

    /// Signal: open a resource for this viewer.
    fn open_resource(&self, resource_id: &ResourceId) -> Result<(), XynologError> {
        self.links.signal::<BrowseResourceOpen>(
            &BrowseResourceOpenEvent {
                resource_id: resource_id.clone(),
            },
            Envelope::default(),
        )
    }

    /// Report, over the wire, that this viewer arrived at a resource.
    fn resource_viewed(&self, resource_id: &ResourceId) -> Result<(), XynologError> {
        self.links
            .report::<BrowseResourceViewed>(&BrowseResourceViewedEvent {
                resource_id: resource_id.clone(),
            })
    }
}

/// An annotation an event carries, written into its resource's list: in
/// place of the one with its id, where it is, or at the list's end, where the
/// list's `total` grows by one, so that the count the gateway answered with
/// stays the list's (protocol/specs/src/client/refresh.json).
fn written_into(list: &mut GetAnnotationsResponse, written: &Annotation) {
    match list
        .annotations
        .iter_mut()
        .find(|held| held.id == written.id)
    {
        Some(was) => *was = written.clone(),
        None => {
            list.annotations.push(written.clone());
            list.total += 1;
        }
    }
}

#[cfg(test)]
mod tests {
    //! Every write of what a session's client keeps of its person, its
    //! persisted queries' and its stream's places alike, reaches the
    //! storage through `Through`, which reads the session's sign-in first,
    //! under the one lock the client's persisted caches write under.

    use super::*;
    use crate::session::{MemorySignIn, SignInKept, person_key};
    use crate::storage::{InMemorySessionStorage, SessionStorage};
    use crate::types::{AccessToken, StoredSession};
    use std::error::Error;

    const ALICE: &str = "did:web:example.org:users:alice";
    const KEY: &str = "xynolog.cache.kb.alice.entity-types";

    /// A sign-in that names alice, and cannot be read while `unreadable`
    /// holds. Its read waits on the runtime, as a file's does.
    struct Kept {
        names: MemorySignIn,
        unreadable: AtomicBool,
    }

    impl Kept {
        async fn naming_alice() -> Arc<Kept> {
            let names = MemorySignIn::new();
            names
                .keep(StoredSession {
                    access: AccessToken("a1".to_owned()),
                    refresh: "r1".to_owned(),
                    client_id: "xynolog-browser".to_owned(),
                    token_endpoint: "https://issuer.test/token".to_owned(),
                    revocation_endpoint: None,
                    person_key: Some(person_key(ALICE)),
                })
                .await
                .expect("kept");
            Arc::new(Kept {
                names,
                unreadable: AtomicBool::new(false),
            })
        }
    }

    impl SignInKept for Kept {
        fn held(
            &self,
        ) -> BoxFuture<'_, Result<Option<StoredSession>, Box<dyn Error + Send + Sync>>> {
            Box::pin(async move {
                tokio::task::yield_now().await;
                if self.unreadable.load(Ordering::SeqCst) {
                    return Err("the sign-in could not be read".into());
                }
                self.names.held().await
            })
        }

        fn keep(
            &self,
            sign_in: StoredSession,
        ) -> BoxFuture<'_, Result<(), Box<dyn Error + Send + Sync>>> {
            self.names.keep(sign_in)
        }

        fn renewed<'a>(
            &'a self,
            read: &'a StoredSession,
            access: &'a str,
            refresh: &'a str,
        ) -> BoxFuture<'a, Result<Option<String>, Box<dyn Error + Send + Sync>>> {
            self.names.renewed(read, access, refresh)
        }

        fn record_person_key<'a>(
            &'a self,
            access: &'a str,
            person_key: &'a str,
        ) -> BoxFuture<'a, Result<bool, Box<dyn Error + Send + Sync>>> {
            self.names.record_person_key(access, person_key)
        }

        fn forget(&self) -> BoxFuture<'_, Result<(), Box<dyn Error + Send + Sync>>> {
            self.names.forget()
        }
    }

    type Said = Arc<Mutex<Vec<(SessionErrorCode, String)>>>;

    /// What alice's session keeps of its entity types, written to `storage`
    /// through a client its session owns, over `kept`; and all it said.
    fn kept_for_alice(
        storage: &Arc<InMemorySessionStorage>,
        kept: &Arc<Kept>,
    ) -> (Through<WholeKey, Vec<String>>, Said) {
        let said: Said = Arc::default();
        let saying = said.clone();
        let writes = Arc::new(Writes::default());
        let _ = writes.owner.set(Owner {
            kept: kept.clone(),
            says: Arc::new(move |code, message| locked(&saying).push((code, message))),
        });
        let through = Through {
            persister: StoragePersister::new(storage.clone(), KEY),
            writes,
            person_key: person_key(ALICE),
        };
        (through, said)
    }

    /// A whole key's types as the persister writes them.
    fn holding(types: &[&str]) -> HashMap<WholeKey, String> {
        [(
            WholeKey,
            crate::json_number::to_string(types).expect("written"),
        )]
        .into()
    }

    #[tokio::test]
    async fn what_a_session_keeps_is_written_while_its_sign_in_names_the_person() {
        let storage = Arc::new(InMemorySessionStorage::new());
        let kept = Kept::naming_alice().await;
        let (through, said) = kept_for_alice(&storage, &kept);

        through.save(&holding(&["Person"])).await.expect("written");

        assert!(storage.get(KEY).is_some_and(|kept| kept.contains("Person")));
        assert!(locked(&said).is_empty());
    }

    /// A sign-in that cannot be read when the client saves is not known to
    /// name the person: the save is not written, and nor is any after it,
    /// though the sign-in reads again and names them. The session says so
    /// once, and goes on. The check awaits the read, as a read of a file is
    /// awaited.
    #[tokio::test]
    async fn a_sign_in_that_cannot_be_read_at_a_save_ends_what_the_session_keeps_and_says_so_once()
    {
        let storage = Arc::new(InMemorySessionStorage::new());
        let kept = Kept::naming_alice().await;
        let (through, said) = kept_for_alice(&storage, &kept);
        through.save(&holding(&["Person"])).await.expect("written");
        let written = storage.get(KEY);

        kept.unreadable.store(true, Ordering::SeqCst);
        through
            .save(&holding(&["Place"]))
            .await
            .expect("a save not written is no failure");
        kept.unreadable.store(false, Ordering::SeqCst);
        through
            .save(&holding(&["Thing"]))
            .await
            .expect("a save not written is no failure");

        assert_eq!(storage.get(KEY), written);
        let said = locked(&said);
        assert_eq!(
            said.iter().map(|(code, _)| *code).collect::<Vec<_>>(),
            [SessionErrorCode::KeepFailed]
        );
        assert!(
            said[0].1.contains("the sign-in could not be read"),
            "{}",
            said[0].1
        );
    }
}

#[cfg(test)]
mod written_into_cases {
    //! protocol/conformance/sdk/live/body-updated-appends.json, read here:
    //! each annotation a `record` step's event carries, written into the
    //! list the backend answered with, makes the list the case's observer
    //! reaches next, and the list's total counts it as the answer counted
    //! its own (specs/src/client/refresh.json).

    use super::*;
    use serde_json::Value;

    /// `value` with each `$var` resolved by `names`.
    fn resolved(names: &Map<String, Value>, value: &Value) -> Value {
        match value {
            Value::Object(members) => match members.get("$var").and_then(Value::as_str) {
                Some(name) => names
                    .get(name)
                    .cloned()
                    .unwrap_or_else(|| panic!("${name} is bound by nothing")),
                None => Value::Object(
                    members
                        .iter()
                        .map(|(key, member)| (key.clone(), resolved(names, member)))
                        .collect(),
                ),
            },
            Value::Array(items) => {
                Value::Array(items.iter().map(|item| resolved(names, item)).collect())
            }
            other => other.clone(),
        }
    }

    #[test]
    fn an_annotation_a_list_lacks_is_appended_and_counted_and_one_it_holds_is_replaced() {
        let case = crate::protocol_data::sdk_suite(&crate::protocol::root())
            .expect("the sdk suite reads")
            .into_iter()
            .find(|case| case.name == "body-updated-appends")
            .expect("the sdk suite holds body-updated-appends")
            .json;
        // What the suite binds before a case begins.
        let mut names = Map::new();
        for name in ["r1", "a1", "a2"] {
            names.insert(name.to_owned(), Value::from(name));
        }
        let mut list: Option<GetAnnotationsResponse> = None;
        let (mut written, mut compared) = (0, 0);
        for step in case["steps"].as_array().expect("the case's steps") {
            if let Some(Value::Object(bindings)) = step.get("let") {
                for (name, value) in bindings {
                    let value = resolved(&names, value);
                    names.insert(name.clone(), value);
                }
            }
            match step["backend"].as_str() {
                Some("annotations") => {
                    let answered = resolved(&names, &step["with"]["annotations"]);
                    list = Some(serde_json::from_value(answered).expect("a list"));
                }
                Some("record") => {
                    let carried = resolved(&names, &step["with"]["enriched"]["annotation"]);
                    let carried: Annotation =
                        serde_json::from_value(carried).expect("an annotation");
                    written_into(list.as_mut().expect("a list held"), &carried);
                    written += 1;
                }
                _ => {}
            }
            if step["reaches"] == "marks" || step["holds"] == "marks" {
                let shown = resolved(&names, &step["state"]["value"]);
                let shown: Vec<Annotation> = serde_json::from_value(shown).expect("a list shown");
                let held = list.as_ref().expect("a list held");
                assert_eq!(held.annotations, shown, "after {written} events");
                assert_eq!(
                    held.total,
                    held.annotations.len() as u64,
                    "after {written} events, the total counts the list the answer counted whole"
                );
                compared += 1;
            }
        }
        assert_eq!(
            (written, compared),
            (2, 4),
            "the case is read as it is written"
        );
    }
}
