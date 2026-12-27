"""The caches a client's queries answer from, and what an event does to them.

One of these is a client's: `browse`, `gather` and `match` build their
queries over it, and the client's refresher (`xynolog.namespaces.refresher`)
keeps it true.

What each query's cache holds is the type `protocol/specs/src/client/refresh.json`'s
`value` names for it (`CACHE_VALUES`), and what a kept query's document keeps.
"""

from collections.abc import Mapping
from dataclasses import dataclass
from types import MappingProxyType
from typing import Final, TypeAliasType, final, override

from xynolog.cache import Cache
from xynolog.cached import Cached, Source
from xynolog.errors import BusRequestError, XynologError
from xynolog.identifiers import AnnotationId, ConversationId, ResourceId, RunId
from xynolog.namespaces.links import Links
from xynolog.operations import (
    BROWSE_ANNOTATION_REQUESTED,
    BROWSE_CONVERSATIONS_REQUESTED,
    BROWSE_ENGINES_REQUESTED,
    BROWSE_ENTITY_TYPES_REQUESTED,
    BROWSE_EVENTS_REQUESTED,
    BROWSE_RESOURCE_REQUESTED,
    BROWSE_RESOURCES_REQUESTED,
    BROWSE_TAG_SCHEMAS_REQUESTED,
    GATHER_REFERENCED_BY_REQUESTED,
    LIMITS_OPERATIONS,
    MATCH_RESOURCES_REQUESTED,
)
from xynolog.refresh import CacheQuery, CacheRefreshWhen
from xynolog.storage import SessionStorage, StoragePersister
from xynolog.storage_keys import cache_key
from xynolog.stored import WHOLE_KEY, KeptQuery, WholeKey
from xynolog.transport import ContentTransport
from xynolog.types import (
    Annotation,
    AttributedEvent,
    BrowseAnnotationRequest,
    BrowseConversationsRequest,
    BrowseEnginesRequest,
    BrowseEntityTypesRequest,
    BrowseEventsRequest,
    BrowseResourceRequest,
    BrowseResourcesRequest,
    BrowseTagSchemasRequest,
    Conversation,
    ConversationRunDetail,
    EngineEntry,
    EngineLimits,
    GatherReferencedByRequest,
    GetAnnotationsResponse,
    GetReferencedByResponse,
    InferenceLimitsRequest,
    ListConversationsResponse,
    ListResourcesResponse,
    MatchResourcesRequest,
    MatchResourcesResponse,
    ResourceDescriptor,
    TagSchema,
)

__all__ = [
    "CACHE_VALUES",
    "LIMITS_HOLDERS",
    "AnnotationValue",
    "AnnotationsValue",
    "CachePersistence",
    "ConversationRunValue",
    "ConversationValue",
    "ConversationsAsked",
    "ConversationsValue",
    "EnginesValue",
    "EntityTypesValue",
    "EventsValue",
    "KeptPersisters",
    "Live",
    "MatchedResourcesValue",
    "ReferencedByValue",
    "ResourceValue",
    "ResourcesValue",
    "Subject",
    "TagSchemasValue",
]

type ResourceValue = ResourceDescriptor
type AnnotationsValue = GetAnnotationsResponse
type AnnotationValue = Annotation
type EventsValue = list[AttributedEvent]
type ReferencedByValue = GetReferencedByResponse
type ConversationsValue = ListConversationsResponse
type ConversationValue = Conversation
type ConversationRunValue = ConversationRunDetail
type ResourcesValue = ListResourcesResponse
type MatchedResourcesValue = MatchResourcesResponse
type EntityTypesValue = list[str]
type TagSchemasValue = list[TagSchema]
type EnginesValue = list[EngineEntry]


CACHE_VALUES: Final[Mapping[CacheQuery, TypeAliasType]] = MappingProxyType(
    {
        "resource": ResourceValue,
        "annotations": AnnotationsValue,
        "annotation": AnnotationValue,
        "events": EventsValue,
        "referencedBy": ReferencedByValue,
        "conversations": ConversationsValue,
        "conversation": ConversationValue,
        "conversationRun": ConversationRunValue,
        "resources": ResourcesValue,
        "matchedResources": MatchedResourcesValue,
        "entityTypes": EntityTypesValue,
        "tagSchemas": TagSchemasValue,
        "engines": EnginesValue,
    }
)
"""What each query's cache holds, in the refresh table's order: a hand-written mirror of each row's `value`, which the
census in tests/test_tables.py holds to the table."""

_HOLDERS: Final = {operation.request.name: operation for operation in LIMITS_OPERATIONS}
LIMITS_HOLDERS: Final = tuple(_HOLDERS)
"""The key of each key holder's report of its engines' limits: the name of the operation that asks it."""


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class CachePersistence:
    """Where a client keeps what its queries hold for one person, so their next client of the same knowledge base shows it at once.

    The queries `xynolog.stored.KEPT_QUERIES` names are kept: a resource's
    description, its annotations, one annotation, the entity types, the tag
    schemas. Each is a document in `storage`, under
    `xynolog.storage_keys.cache_key(kb_id, person_key, query)`.
    """

    storage: SessionStorage
    kb_id: str
    person_key: str
    """The person's key (`xynolog.storage_keys.person_key`), never their did."""


@final
class KeptPersisters:
    """What keeps each query a client keeps in `persistence`: what its entries are keyed by, and what each keeps."""

    def __init__(self, persistence: CachePersistence) -> None:
        storage = persistence.storage

        def under(query: KeptQuery) -> str:
            return cache_key(persistence.kb_id, persistence.person_key, query)

        self.resource: Final = StoragePersister(storage, under("resource"), key=ResourceId, value=ResourceValue)
        self.annotations: Final = StoragePersister(storage, under("annotations"), key=ResourceId, value=AnnotationsValue)
        self.annotation: Final = StoragePersister(storage, under("annotation"), key=AnnotationId, value=AnnotationValue)
        self.entity_types: Final = StoragePersister(storage, under("entityTypes"), key=WholeKey, value=EntityTypesValue)
        self.tag_schemas: Final = StoragePersister(storage, under("tagSchemas"), key=WholeKey, value=TagSchemasValue)


@final
@dataclass(frozen=True, slots=True)
class ConversationsAsked:
    """A list of conversations, as its cache is keyed: by what was asked for.

    The request holds a list, which cannot be hashed: its JSON is.
    """

    request: BrowseConversationsRequest

    @override
    def __hash__(self) -> int:
        return hash(self.request.model_dump_json())


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class Subject:
    """What an event names.

    Which of a split channel's rows it is, the keys a row that reaches its
    subject acts on, and the value an enriched event carries.
    """

    when: CacheRefreshWhen | None = None
    resource: ResourceId | None = None
    annotation: AnnotationId | None = None
    conversation: ConversationId | None = None
    run: RunId | None = None
    written: Annotation | None = None


@final
class Live:
    """See the module's documentation."""

    def __init__(self, links: Links, content: ContentTransport, persistence: CachePersistence | None) -> None:
        self._links: Final = links
        self._content: Final = content
        self._kept_true = False
        self._disposed = False
        self.annotation_of: Final[dict[AnnotationId, ResourceId]] = {}
        """The resource each annotation that was asked for is of: an annotation
        is kept by its own id, and a request for it names its resource too."""

        self.resource: Final = Cache[ResourceId, ResourceValue](self.description_of, tasks=links)
        self.lists: Final = Cache[BrowseResourcesRequest, ResourcesValue](self._list, tasks=links)
        self.annotations: Final = Cache[ResourceId, AnnotationsValue](self._annotations, tasks=links)
        self.annotation: Final = Cache[AnnotationId, AnnotationValue](self._annotation, tasks=links)
        self.entity_types: Final = Cache[WholeKey, EntityTypesValue](self._entity_types, tasks=links)
        self.tag_schemas: Final = Cache[WholeKey, TagSchemasValue](self._tag_schemas, tasks=links)
        self.engines: Final = Cache[WholeKey, EnginesValue](self._engines, tasks=links)
        self.limits: Final = Cache[str, list[EngineLimits]](self._limits, tasks=links)
        """Each key holder's report of its engines' limits, by the operation that asks it."""
        self.events: Final = Cache[ResourceId, EventsValue](self.events_of, tasks=links)
        self.referenced_by: Final = Cache[GatherReferencedByRequest, ReferencedByValue](self._referenced_by, tasks=links)
        self.conversations: Final = Cache[ConversationsAsked, ConversationsValue](self._conversations, tasks=links)
        self.conversation: Final = Cache[ConversationId, ConversationValue](self._conversation, tasks=links)
        self.conversation_run: Final = Cache[tuple[ConversationId, RunId], ConversationRunValue](self._conversation_run, tasks=links)
        """Each run by its conversation's id and its own."""
        self.searches: Final = Cache[MatchResourcesRequest, MatchedResourcesValue](self._search, tasks=links)
        self._caches: Final = (
            self.resource,
            self.lists,
            self.annotations,
            self.annotation,
            self.entity_types,
            self.tag_schemas,
            self.engines,
            self.limits,
            self.events,
            self.referenced_by,
            self.conversations,
            self.conversation,
            self.conversation_run,
            self.searches,
        )
        """Every cache: what is kept is whichever was given a persister (`attach`)."""
        if persistence is not None:
            self.attach(persistence)

    def attach(self, persistence: CachePersistence) -> None:
        """Keep each kept query's cache where `persistence` says, from now on, beginning with what was kept there."""
        kept = KeptPersisters(persistence)
        self.resource.attach(kept.resource)
        self.annotations.attach(kept.annotations)
        self.annotation.attach(kept.annotation)
        self.entity_types.attach(kept.entity_types)
        self.tag_schemas.attach(kept.tag_schemas)

    def query[T](self, source: Source[T]) -> Cached[T]:
        """A live query of this client, answered from `source`."""
        return Cached(source, watchable=self._watchable)

    def kept_true(self) -> None:
        """The client is held: its refresher is listening, so what a watcher is shown stays true."""
        self._kept_true = True

    def _watchable(self) -> None:
        """Refuse a watcher that nothing would keep true: one of a client that is not held.

        Of a closed client there is nothing to watch, which is no fault.
        """
        if not self._kept_true and not self._disposed:
            raise RuntimeError("a live query is watched inside its client's `async with`: before it, nothing keeps the query true")

    # ── What each cache asks ────────────────────────────────────────────

    async def description_of(self, resource_id: ResourceId) -> ResourceValue:
        return (await self._links.request(BROWSE_RESOURCE_REQUESTED, BrowseResourceRequest(resource_id=resource_id))).response.resource

    async def _list(self, request: BrowseResourcesRequest) -> ResourcesValue:
        return (await self._links.request(BROWSE_RESOURCES_REQUESTED, request)).response

    async def _annotations(self, resource_id: ResourceId) -> AnnotationsValue:
        return await self._content.get_annotations(resource_id)

    async def _annotation(self, annotation_id: AnnotationId) -> AnnotationValue:
        resource_id = self.annotation_of.get(annotation_id)
        if resource_id is None:
            raise BusRequestError("bus.rejected", f"Cannot ask for annotation {annotation_id}: the resource it is of is not known")
        request = BrowseAnnotationRequest(resource_id=resource_id, annotation_id=annotation_id)
        return (await self._links.request(BROWSE_ANNOTATION_REQUESTED, request)).response.annotation

    async def _entity_types(self, _: WholeKey) -> EntityTypesValue:
        return (await self._links.request(BROWSE_ENTITY_TYPES_REQUESTED, BrowseEntityTypesRequest())).response.entity_types

    async def _tag_schemas(self, _: WholeKey) -> TagSchemasValue:
        return (await self._links.request(BROWSE_TAG_SCHEMAS_REQUESTED, BrowseTagSchemasRequest())).response.tag_schemas

    async def _engines(self, _: WholeKey) -> EnginesValue:
        return (await self._links.request(BROWSE_ENGINES_REQUESTED, BrowseEnginesRequest())).response.engines

    async def _limits(self, holder: str) -> list[EngineLimits]:
        """The engines one key holder reports the limits of.

        A holder that is down, silent or mistaken reports none: its engines
        show no limits, and the engines are not held up by it for longer
        than a request waits.
        """
        try:
            return (await self._links.request(_HOLDERS[holder], InferenceLimitsRequest())).response.limits
        except XynologError:
            return []

    async def events_of(self, resource_id: ResourceId) -> EventsValue:
        """A resource's events, each with who it is attributed to, asked for now."""
        return (await self._links.request(BROWSE_EVENTS_REQUESTED, BrowseEventsRequest(resource_id=resource_id))).response.events

    async def _referenced_by(self, request: GatherReferencedByRequest) -> ReferencedByValue:
        return (await self._links.request(GATHER_REFERENCED_BY_REQUESTED, request)).response

    async def _conversations(self, asked: ConversationsAsked) -> ConversationsValue:
        return (await self._links.request(BROWSE_CONVERSATIONS_REQUESTED, asked.request)).response

    async def _conversation(self, conversation_id: ConversationId) -> ConversationValue:
        return await self._content.get_conversation(conversation_id)

    async def _conversation_run(self, key: tuple[ConversationId, RunId]) -> ConversationRunValue:
        return await self._content.get_conversation_run(*key)

    async def _search(self, request: MatchResourcesRequest) -> MatchedResourcesValue:
        return (await self._links.request(MATCH_RESOURCES_REQUESTED, request)).response

    # ── What an event does ──────────────────────────────────────────────

    def write(self, query: CacheQuery, subject: Subject) -> None:
        """The event carries the value: it is written, and nothing is asked for.

        Only an annotation is ever carried: the refresh table's own build
        refuses a row that writes a query no event carries a value for.
        """
        resource, written = subject.resource, subject.written
        if resource is None or written is None:
            return
        if query == "annotations":

            def written_into(held: AnnotationsValue) -> AnnotationsValue:
                # Where the annotation was, or at the list's end, where the list's total grows by one.
                if any(annotation.id == written.id for annotation in held.annotations):
                    listed = [written if annotation.id == written.id else annotation for annotation in held.annotations]
                    return held.model_copy(update={"annotations": listed})
                return held.model_copy(update={"annotations": [*held.annotations, written], "total": held.total + 1})

            # A patch: the list's fetch in flight can hold what the event does not (B13b).
            self.annotations.patch(resource, written_into)
        elif query == "annotation":
            self.annotation_of[written.id] = resource
            self.annotation.set(written.id, written)

    def remove(self, query: CacheQuery, subject: Subject) -> None:
        """The event says the entity is gone. Only an annotation is ever said to be.

        One the cache holds is ended as not found. What says which resource
        it was of is kept: an observer arriving at the ended key asks the
        service, and that request names the resource.
        """
        annotation = subject.annotation
        if query == "annotation" and annotation is not None and self.annotation.known(annotation):
            self.annotation.remove(annotation, BusRequestError("bus.not-found", f"Annotation {annotation} was removed"))

    def invalidate_engines(self) -> None:
        """The engines are out of date, and so is what each key holder reported."""
        self.engines.invalidate(WHOLE_KEY)
        for holder in LIMITS_HOLDERS:
            self.limits.invalidate(holder)

    @property
    def persistence_settled(self) -> bool:
        """Whether every cache the client keeps is at rest: none is fetching, and none owes a save."""
        return not any(cache.persistence_pending for cache in self._caches)

    @property
    def fetching_what_it_keeps(self) -> bool:
        """Whether a cache the client keeps has a fetch in flight, which a disposal drops (`Cache.kept_fetching`)."""
        return any(cache.kept_fetching for cache in self._caches)

    def dispose(self) -> None:
        """End the queries: every watcher's states end, and what was owed to storage is saved."""
        self._disposed = True
        for cache in self._caches:
            cache.dispose()
        self.annotation_of.clear()
