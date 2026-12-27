"""Browse: reads, and this viewer's own signals.

The queries (`Cached`) answer from the client's cache: one read with `fresh`,
or held with `async with` and watched. The one-shot reads are asked once. The
signals are this viewer's own, with the one report among them going over the
wire.
"""

import asyncio
from collections.abc import AsyncIterator, Callable, Hashable, Sequence
from typing import Final, Self, final, override

from xynolog._digest import hex_sha256
from xynolog._option_defaults import BROWSE_FILES_DIR_PATH, BROWSE_FILES_SORT
from xynolog.anchored_text import anchored_text_checksum, unpack_anchored_text
from xynolog.cache import Cache
from xynolog.cached import Cached, Keyed, Source, itself, shown
from xynolog.channels import BROWSE_CLICK, BROWSE_RESOURCE_OPEN, BROWSE_RESOURCE_VIEWED
from xynolog.errors import TransportError, XynologError
from xynolog.identifiers import AnnotationId, ConversationId, ResourceId, RunId, UserId
from xynolog.model import stated
from xynolog.namespaces.links import Links
from xynolog.namespaces.live import LIMITS_HOLDERS, ConversationsAsked, Live
from xynolog.operations import (
    BROWSE_ANNOTATION_HISTORY_REQUESTED,
    BROWSE_DIRECTORY_REQUESTED,
    BROWSE_KB_REQUESTED,
    BROWSE_PROFILES_REQUESTED,
)
from xynolog.resources import decode_representation
from xynolog.stored import WHOLE_KEY
from xynolog.transport import ContentTransport, ResourceHold
from xynolog.types import (
    Agent,
    AnchoredTextAbsent,
    AnchoredTextAnswer,
    AnchorRect,
    Annotation,
    AttributedEvent,
    BrowseAnnotationHistoryRequest,
    BrowseClickEvent,
    BrowseConversationsRequest,
    BrowseDirectoryRequest,
    BrowseDirectoryRequestSort,
    BrowseDirectoryResultResponse,
    BrowseKbRequest,
    BrowseProfilesRequest,
    BrowseResourceOpenEvent,
    BrowseResourcesRequest,
    BrowseResourceViewedEvent,
    CacheState,
    CacheStateReady,
    Conversation,
    ConversationRunDetail,
    EngineEntry,
    EngineLimits,
    EnginesWithLimits,
    EngineWithLimits,
    GetAnnotationHistoryResponse,
    GetAnnotationsResponse,
    GetResourceResponse,
    KbDescription,
    ListConversationsResponse,
    ListResourcesResponse,
    ResourceDescriptor,
    ResourceRepresentation,
    ResourceRepresentationStream,
    TagSchema,
)

__all__ = ["BrowseNamespace"]


def _joined(engines: list[EngineEntry], reported: list[EngineLimits]) -> EnginesWithLimits:
    """The engines with each reported engine's limits on its entries."""
    by_engine = {each.engine: each.limits for each in reversed(reported)}
    return EnginesWithLimits([stated(EngineWithLimits(engine=entry.engine, limits=by_engine.get(entry.engine))) for entry in engines])


def _listed(answer: GetAnnotationsResponse) -> list[Annotation]:
    return answer.annotations


async def _next[S](states: AsyncIterator[S]) -> S | None:
    """The next state, or nothing when there will be no other."""
    return await anext(states, None)


@final
class _Joined:
    """The engines' state, with what the key holders have reported so far.

    A holder that has not answered delays only its own engines' limits.
    """

    def __init__(
        self,
        engines: AsyncIterator[CacheState[list[EngineEntry]]],
        reports: list[AsyncIterator[CacheState[list[EngineLimits]]]],
    ) -> None:
        self._engines: Final = engines
        self._reports: Final = reports
        self._entries: CacheState[list[EngineEntry]] | None = None
        self._reported: Final[list[list[EngineLimits]]] = [[] for _ in reports]
        self._shown: CacheState[EnginesWithLimits] | None = None
        """The state last given: a report that changes nothing a watcher is shown is not a state."""

    def __aiter__(self) -> Self:
        return self

    async def __anext__(self) -> CacheState[EnginesWithLimits]:
        while True:
            engines = asyncio.ensure_future(_next(self._engines))
            reports = [asyncio.ensure_future(_next(report)) for report in self._reports]
            waits: list[asyncio.Task[object]] = [engines, *reports]
            try:
                await asyncio.wait(waits, return_when=asyncio.FIRST_COMPLETED)
            finally:
                # One that has not answered has taken nothing: it is asked again the next time.
                for wait in waits:
                    wait.cancel()
            changed = False
            if engines.done():
                entries = engines.result()
                if entries is None:
                    raise StopAsyncIteration
                self._entries, changed = entries, True
            for index, report in enumerate(reports):
                if report.done():
                    state = report.result()
                    if state is None:
                        # The caches end together, when their client closes.
                        raise StopAsyncIteration
                    # A holder's report is pending, then what it reported: it never fails (`Live`).
                    if isinstance(state, CacheStateReady):
                        self._reported[index], changed = state.value, True
            if self._entries is not None and changed:
                joined = shown(self._entries, self._with_limits)
                if joined != self._shown:
                    self._shown = joined
                    return joined

    def _with_limits(self, entries: list[EngineEntry]) -> EnginesWithLimits:
        return _joined(entries, [each for report in self._reported for each in report])


@final
class _EnginesWithLimits(Source[EnginesWithLimits]):
    """The engines with each key holder's limits joined on."""

    def __init__(self, live: Live) -> None:
        self._live: Final = live

    @override
    async def fresh(self) -> EnginesWithLimits:
        try:
            async with asyncio.TaskGroup() as asking:
                # The engines are asked for first; each key holder's limits after them.
                engines = asking.create_task(self._live.engines.fetch(WHOLE_KEY))
                reports = [asking.create_task(self._live.limits.fetch(holder)) for holder in LIMITS_HOLDERS]
        except* XynologError as failed:
            # The engines' failure, or the client's closing: a holder that fails reports none, and fails nothing.
            raise failed.exceptions[0] from None
        return _joined(engines.result(), [each for report in reports for each in report.result()])

    @override
    def watch(self) -> AsyncIterator[CacheState[EnginesWithLimits]]:
        engines = self._live.engines.observe(WHOLE_KEY)
        return _Joined(engines, [self._live.limits.observe(holder) for holder in LIMITS_HOLDERS])

    @override
    def invalidate(self) -> None:
        self._live.invalidate_engines()

    @override
    def hold(self) -> ResourceHold | None:
        return None


@final
class BrowseNamespace:
    """See the module's documentation."""

    def __init__(self, links: Links, content: ContentTransport, live: Live) -> None:
        self._links: Final = links
        self._content: Final = content
        self._live: Final = live

    # ── Queries ─────────────────────────────────────────────────────────

    def _of[K: Hashable, V, T](self, resource_id: ResourceId, cache: Cache[K, V], key: K, view: Callable[[V], T]) -> Cached[T]:
        """A query of one resource: watching it holds the resource's scope."""
        return self._live.query(Keyed(cache, key, view, scope=(self._links.transport, resource_id)))

    def resource(self, resource_id: ResourceId) -> Cached[ResourceDescriptor]:
        """A resource's description."""
        return self._of(resource_id, self._live.resource, resource_id, itself)

    def resources(
        self,
        *,
        archived: bool | None = None,
        entity_type: str | None = None,
        made_for_conversation: bool | None = None,
        offset: int | None = None,
        limit: int | None = None,
    ) -> Cached[ListResourcesResponse]:
        """A page of the resources the filters admit: the knowledge base's own page when none is stated.

        `made_for_conversation` admits those made for a conversation alone,
        its messages and the texts models were given, or all but those.
        `offset` of them are passed over before the page begins.

        It is kept true by what every client hears and by the events of the
        resources this client holds the scope of, and by nothing else.
        Finding resources by text is `match.resources`.
        """
        request = BrowseResourcesRequest(
            archived=archived, entity_type=entity_type, made_for_conversation=made_for_conversation, offset=offset, limit=limit
        )
        return self._live.query(Keyed(self._live.lists, request, itself))

    def annotations(self, resource_id: ResourceId) -> Cached[list[Annotation]]:
        """A resource's annotations."""
        return self._of(resource_id, self._live.annotations, resource_id, _listed)

    def annotation(self, resource_id: ResourceId, annotation_id: AnnotationId) -> Cached[Annotation]:
        """One annotation of a resource."""
        self._live.annotation_of[annotation_id] = resource_id
        return self._of(resource_id, self._live.annotation, annotation_id, itself)

    def entity_types(self) -> Cached[list[str]]:
        """The knowledge base's entity types."""
        return self._live.query(Keyed(self._live.entity_types, WHOLE_KEY, itself))

    def tag_schemas(self) -> Cached[list[TagSchema]]:
        """The knowledge base's tag schemas."""
        return self._live.query(Keyed(self._live.tag_schemas, WHOLE_KEY, itself))

    def engines(self) -> Cached[EnginesWithLimits]:
        """The knowledge base's engines.

        The engines its Inference document names, asked for first, with each
        engine's limits as the services holding its provider's credentials
        report them.
        """
        return self._live.query(_EnginesWithLimits(self._live))

    def events(self, resource_id: ResourceId) -> Cached[list[AttributedEvent]]:
        """A resource's events, each with who it is attributed to."""
        return self._of(resource_id, self._live.events, resource_id, itself)

    def conversations(
        self, *, conversation_ids: Sequence[ConversationId] | None = None, offset: int | None = None, limit: int | None = None
    ) -> Cached[ListConversationsResponse]:
        """A page of the conversations the filters admit, the one last added to first: the knowledge base's own page when none is stated.

        `conversation_ids` says which to list: every one when it is not
        given. `offset` of them are passed over before the page begins.
        """
        request = BrowseConversationsRequest(
            conversation_ids=None if conversation_ids is None else list(conversation_ids), offset=offset, limit=limit
        )
        return self._live.query(Keyed(self._live.conversations, ConversationsAsked(request), itself))

    def conversation(self, conversation_id: ConversationId) -> Cached[Conversation]:
        """A conversation: its turns, each naming the one it comes after, and the runs of models over it.

        It is read as content is, and not over the bus.
        """
        return self._live.query(Keyed(self._live.conversation, conversation_id, itself))

    def conversation_run(self, conversation_id: ConversationId, run_id: RunId) -> Cached[ConversationRunDetail]:
        """One run over a conversation.

        What the model was given and shown, each tool it called, what came of
        the call, and how the run ended. It is read as content is, and not
        over the bus.
        """
        return self._live.query(Keyed(self._live.conversation_run, (conversation_id, run_id), itself))

    # ── One-shot reads ──────────────────────────────────────────────────

    async def resource_content(self, resource_id: ResourceId) -> str:
        """The bytes of a resource's display as the text they are.

        In the charset their content type states, UTF-8 when it states none,
        and in the encoding of a byte-order mark where they begin with one.
        A resource whose text is not its bytes is refused, as a charset that
        is not decoded is (`xynolog.resources.decode_representation`).
        """
        content = await self._content.get_binary(resource_id)
        return decode_representation(content.data, content.content_type)

    async def resource_graph(self, resource_id: ResourceId) -> GetResourceResponse:
        """A resource's description as linked data: itself, its annotations and the references to it."""
        return await self._content.get_resource_graph(resource_id)

    async def resource_anchored_text(self, resource_id: ResourceId) -> AnchoredTextAnswer:
        """A resource's anchored text: the one read from its display's present bytes.

        That is the text with the place of each word, or a decline that says
        why it has none. Where nobody has added one yet, or the resource can
        have none, the answer says that.

        The resource's description names it, and its bytes are read by their
        checksum and are that checksum's. A newer text of the same content is
        written over the older one before the record says so: where the file is
        gone, or holds other bytes, the read begins again from the
        description, once, and a second time raises.

        It never waits for a text. Whoever wants to know when one is there
        reads again as the resource's `yield:representation-added` and
        `yield:updated` arrive.
        """
        answer = await self._described_text(resource_id)
        if isinstance(answer, TransportError):
            answer = await self._described_text(resource_id)
        if isinstance(answer, TransportError):
            raise answer
        return answer

    async def _described_text(self, resource_id: ResourceId) -> AnchoredTextAnswer | TransportError:
        """The anchored text `resource_id`'s description names now; or, where its file is gone or holds other bytes, that failure."""
        checksum = anchored_text_checksum(await self._live.description_of(resource_id))
        if isinstance(checksum, AnchoredTextAbsent):
            return checksum
        try:
            file = await self._content.get_binary(resource_id, checksum)
        except TransportError as failed:
            if failed.code == "not-found":
                return failed
            raise
        if hex_sha256(file.data) != checksum:
            return TransportError("error", f"The file read as {resource_id}'s anchored text is not the one of checksum {checksum}")
        return unpack_anchored_text(file.data)

    async def resource_representation(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentation:
        """A resource's bytes, unchanged, with their media type: its display's, or those of its representation that has `checksum`."""
        return await self._content.get_binary(resource_id, checksum)

    async def resource_representation_stream(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentationStream:
        """The same, as a stream."""
        return await self._content.get_binary_stream(resource_id, checksum)

    async def resource_events(self, resource_id: ResourceId) -> list[AttributedEvent]:
        """A resource's events, each with who it is attributed to."""
        return await self._live.events_of(resource_id)

    async def annotation_history(self, resource_id: ResourceId, annotation_id: AnnotationId) -> GetAnnotationHistoryResponse:
        """The events of one annotation."""
        request = BrowseAnnotationHistoryRequest(resource_id=resource_id, annotation_id=annotation_id)
        return (await self._links.request(BROWSE_ANNOTATION_HISTORY_REQUESTED, request)).response

    async def files(self, dir_path: str | None = None, sort: BrowseDirectoryRequestSort | None = None) -> BrowseDirectoryResultResponse:
        """The entries of a directory of the knowledge base's tree; a path or an order left out is its default of `_option_defaults`."""
        request = BrowseDirectoryRequest(
            path=BROWSE_FILES_DIR_PATH if dir_path is None else dir_path, sort=BROWSE_FILES_SORT if sort is None else sort
        )
        return (await self._links.request(BROWSE_DIRECTORY_REQUESTED, request)).response

    async def profiles(self, dids: Sequence[UserId] | None = None) -> list[Agent]:
        """Everybody the knowledge base knows by name, or those of `dids`.

        It is whom a job can be asked of, and who somebody is that a job or an event names.
        """
        request = BrowseProfilesRequest(dids=None if dids is None else list(dids))
        return (await self._links.request(BROWSE_PROFILES_REQUESTED, request)).response.profiles

    async def kb(self) -> KbDescription:
        """What the knowledge base says of itself: its name and domain, and its working tree's branch.

        Asked every time: a branch changes with no event to say so.
        """
        return (await self._links.request(BROWSE_KB_REQUESTED, BrowseKbRequest())).response

    # ── Signals ─────────────────────────────────────────────────────────

    def click(self, annotation_id: AnnotationId, anchor_rect: AnchorRect | None = None) -> None:
        """Signal: open an annotation for this viewer, and where it is on this viewer's screen when that is known."""
        self._links.signal(BROWSE_CLICK, BrowseClickEvent(annotation_id=annotation_id, anchor_rect=anchor_rect))

    def open_resource(self, resource_id: ResourceId) -> None:
        """Signal: open a resource for this viewer."""
        self._links.signal(BROWSE_RESOURCE_OPEN, BrowseResourceOpenEvent(resource_id=resource_id))

    def resource_viewed(self, resource_id: ResourceId) -> None:
        """Report that this viewer is looking at a resource. It goes over the wire, and nobody awaits it."""
        self._links.report(BROWSE_RESOURCE_VIEWED, BrowseResourceViewedEvent(resource_id=resource_id))
