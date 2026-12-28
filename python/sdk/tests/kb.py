"""A knowledge base's answers and events, as small as their shapes allow: what a test of a client's queries, or of its jobs, scripts."""

import asyncio
from collections.abc import Coroutine, Mapping, Sequence
from typing import Final, NoReturn, assert_never, final, override

from json_values import JsonObject
from pydantic import JsonValue

from xynolog.cache import Runs
from xynolog.channels import BRIDGED_CHANNELS
from xynolog.identifiers import AnnotationId, ConversationId, ResourceId, RunId, TurnId
from xynolog.operations import OPERATIONS
from xynolog.refresh import CacheQuery, CacheRefreshChannel, CacheRefreshWhen
from xynolog.testing import (
    ContentCall,
    DropReply,
    FaultyTransport,
    GetAnnotations,
    GetConversation,
    GetConversationRun,
    InMemoryContent,
    Refuse,
    refuse_unscripted_operation,
)
from xynolog.transport import ContentTransport, Frame, Upload
from xynolog.types import (
    AddRepresentationResponse,
    AnchoredTextAnswer,
    Conversation,
    ConversationRunDetail,
    CreateResourceResponse,
    GetAnnotationsResponse,
    GetResourceResponse,
    JobType,
    PutAnchoredTextRequest,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    ResourceRepresentation,
    ResourceRepresentationStream,
)

RESOURCE, OTHER = ResourceId("res-1"), ResourceId("res-2")
ANNOTATION, ELSEWHERE = AnnotationId("ann-1"), AnnotationId("ann-2")
"""An annotation of `RESOURCE`, and one of `OTHER`."""
CONVERSATION, ANOTHER = ConversationId("c-1"), ConversationId("c-2")
RUN = RunId("run-1")
"""A run over `CONVERSATION`, and the id of one over `ANOTHER`: a run's id is its own within its conversation."""

LIMITS: Final = ("gather:limits-requested", "match:limits-requested")

ASKS: Final[dict[CacheQuery, tuple[str, ...]]] = {
    "resource": ("browse:resource-requested",),
    "annotations": ("getAnnotations",),
    "annotation": ("browse:annotation-requested",),
    "events": ("browse:events-requested",),
    "referencedBy": ("gather:referenced-by-requested",),
    "conversations": ("browse:conversations-requested",),
    "conversation": ("getConversation",),
    "conversationRun": ("getConversationRun",),
    "resources": ("browse:resources-requested",),
    "matchedResources": ("match:resources-requested",),
    "entityTypes": ("browse:entity-types-requested",),
    "tagSchemas": ("browse:tag-schemas-requested",),
    "engines": ("browse:engines-requested", *LIMITS),
}
"""The operations each live query asks, or the read of the content transport it makes, as `surface.json` names that read."""


def descriptor(resource: str, name: str = "A resource") -> JsonObject:
    return {"@context": "https://schema.org", "@id": resource, "name": name, "representations": []}


def annotation(annotation_id: str, resource: str, modified: str | None = None) -> JsonObject:
    stated: JsonObject = {
        "@context": "http://www.w3.org/ns/anno.jsonld",
        "type": "Annotation",
        "id": annotation_id,
        "motivation": "highlighting",
        "target": resource,
        "created": "2026-10-06T00:00:00.000Z",
    }
    if modified is not None:
        stated["modified"] = modified
    return stated


_ALICE: Final[JsonObject] = {"@type": "Person", "@id": "did:web:example.org:users:alice"}


def conversation(conversation_id: str) -> JsonObject:
    asked: JsonObject = {
        "turnId": "t-1",
        "message": {"resourceId": "res-asked", "contentChecksum": "aa"},
        "by": _ALICE,
        "added": "2026-10-06T00:00:00.000Z",
    }
    return {"conversationId": conversation_id, "title": "Where the river begins", "turns": [asked], "runs": []}


def conversation_run(conversation_id: str, run_id: str) -> JsonObject:
    return {
        "conversationId": conversation_id,
        "run": {
            "runId": run_id,
            "answersTurnId": "t-1",
            "given": [],
            "shownFromTurnId": "t-1",
            "by": _ALICE,
            "started": "2026-10-06T00:00:00.000Z",
            "state": "open",
        },
        "steps": [],
    }


HOLDER: Final = "did:web:example.org:users:bob"
"""Who holds the job `job_held` states, once somebody does."""

_BEGUN: Final[JsonObject] = {"attempt": 1, "holder": HOLDER, "startedAt": "2026-10-01T00:00:01.000Z", "progress": {}}
_REACHED: Final[Mapping[str, JsonObject]] = {
    "pending": {},
    "running": {**_BEGUN, "heardAt": "2026-10-01T00:00:02.000Z"},
    "complete": {**_BEGUN, "completedAt": "2026-10-01T00:00:05.000Z"},
    "failed": {**_BEGUN, "completedAt": "2026-10-01T00:00:05.000Z", "error": "the worker gave up"},
    "cancelled": {
        "completedAt": "2026-10-01T00:00:05.000Z",
        "cancelRequested": {"by": "did:web:example.org:users:alice", "at": "2026-10-01T00:00:04.000Z"},
    },
}
"""What a job holds beside its status, its metadata and its params, by the status it has reached."""


def job_held(status: str, of: JobType = "mark", /, *, job_id: str = "job-1", revision: int = 2, **more: JsonValue) -> JsonObject:
    """The job `job_id`, an `of` job about `RESOURCE`, as the queue holds it at `revision`, once it has reached `status`.

    With `more` of its members, each by its name on the wire.
    """
    return {
        "status": status,
        "metadata": {
            "id": job_id,
            "type": of,
            "userId": "did:web:example.org:users:alice",
            "created": "2026-10-01T00:00:00.000Z",
            "revision": revision,
            "retryCount": 0,
            "maxRetries": 1,
        },
        "params": {"resourceId": RESOURCE},
        **_REACHED[status],
        **more,
    }


_PAGE: Final[JsonObject] = {"resources": [], "total": 0, "offset": 0, "limit": 100}
_ANSWERS: Final[dict[str, JsonValue]] = {
    "browse:resource-requested": {"resource": descriptor(RESOURCE), "lastSequence": 1},
    "browse:annotation-requested": {"annotation": annotation(ANNOTATION, RESOURCE), "resource": None, "resolvedResource": None},
    "browse:events-requested": {"events": [], "total": 0, "resourceId": RESOURCE},
    "gather:referenced-by-requested": {"referencedBy": [], "total": 0, "offset": 0, "limit": 50},
    "browse:conversations-requested": {"conversations": [], "total": 0, "offset": 0, "limit": 100},
    "browse:resources-requested": _PAGE,
    "match:resources-requested": {**_PAGE, "matchKind": "lexical"},
    "browse:entity-types-requested": {"entityTypes": ["Person"]},
    "browse:tag-schemas-requested": {"tagSchemas": []},
    "browse:engines-requested": {"engines": []},
    **{holder: {"limits": []} for holder in LIMITS},
}


def knowing(operation: str, payload: Mapping[str, JsonValue]) -> JsonValue | None:
    """What a small knowledge base answers each operation a live query asks, as often as it is asked.

    A resource or an annotation is answered as `RESOURCE`'s. Another
    operation is refused by name, as a transport nobody scripted refuses it.
    """
    if operation not in _ANSWERS:
        refuse_unscripted_operation(operation, payload)
    return _ANSWERS[operation]


def knowing_content() -> InMemoryContent:
    """A content transport that answers what a live query reads, as often as it is asked.

    That is the annotations of `RESOURCE` and of `OTHER`, each as `RESOURCE`'s, and `CONVERSATION` and `ANOTHER`, each with its run.
    """
    content = InMemoryContent()
    listed = GetAnnotationsResponse.model_validate({"annotations": [annotation(ANNOTATION, RESOURCE)], "total": 1})
    for resource in (RESOURCE, OTHER):
        content.seed_annotations(resource, listed)
    for held in (CONVERSATION, ANOTHER):
        content.seed_conversation(Conversation.model_validate(conversation(held)))
        content.seed_conversation_run(ConversationRunDetail.model_validate(conversation_run(held, RUN)))
    return content


class RefusingContent(ContentTransport):
    """A content transport that refuses every call: a stand-in made from it answers those its test is about."""

    @override
    def put_binary(self, request: PutBinaryRequest) -> Upload[CreateResourceResponse]:
        raise AssertionError("no upload of a resource is answered here")

    @override
    def put_representation(self, resource_id: ResourceId, request: PutRepresentationRequest) -> Upload[AddRepresentationResponse]:
        raise AssertionError("no upload of a file is answered here")

    @override
    def put_anchored_text(self, resource_id: ResourceId, request: PutAnchoredTextRequest) -> Upload[AddRepresentationResponse]:
        raise AssertionError("no upload of an anchored text is answered here")

    @override
    def put_message(self, conversation_id: ConversationId, turn_id: TurnId, request: PutMessageRequest) -> Upload[CreateResourceResponse]:
        raise AssertionError("no upload of a message is answered here")

    @override
    def put_given_text(self, request: PutGivenTextRequest) -> Upload[CreateResourceResponse]:
        raise AssertionError("no upload of a text is answered here")

    @override
    async def get_binary(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentation:
        raise AssertionError("no read of bytes is answered here")

    @override
    async def get_binary_stream(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentationStream:
        raise AssertionError("no read of bytes is answered here")

    @override
    async def get_anchored_text(self, resource_id: ResourceId) -> AnchoredTextAnswer:
        raise AssertionError("no read of an anchored text is answered here")

    @override
    async def get_resource_graph(self, resource_id: ResourceId) -> GetResourceResponse:
        raise AssertionError("no read of a description as linked data is answered here")

    @override
    async def get_annotations(self, resource_id: ResourceId) -> GetAnnotationsResponse:
        raise AssertionError("no read of annotations is answered here")

    @override
    async def get_conversation(self, conversation_id: ConversationId) -> Conversation:
        raise AssertionError("no read of a conversation is answered here")

    @override
    async def get_conversation_run(self, conversation_id: ConversationId, run_id: RunId) -> ConversationRunDetail:
        raise AssertionError("no read of a run is answered here")


@final
class SilentContent(RefusingContent):
    """A content transport that hears each read a live query makes and answers none: the read waits until it is cancelled."""

    def __init__(self) -> None:
        self._calls: Final[list[ContentCall]] = []

    @property
    def calls(self) -> Sequence[ContentCall]:
        """Every read a live query made, in order."""
        return self._calls

    async def _unanswered[T](self, read: ContentCall, _: type[T]) -> T:
        self._calls.append(read)
        unanswered: asyncio.Future[T] = asyncio.get_running_loop().create_future()
        return await unanswered

    @override
    async def get_annotations(self, resource_id: ResourceId) -> GetAnnotationsResponse:
        return await self._unanswered(GetAnnotations(resource_id), GetAnnotationsResponse)

    @override
    async def get_conversation(self, conversation_id: ConversationId) -> Conversation:
        return await self._unanswered(GetConversation(conversation_id), Conversation)

    @override
    async def get_conversation_run(self, conversation_id: ConversationId, run_id: RunId) -> ConversationRunDetail:
        return await self._unanswered(GetConversationRun(conversation_id, run_id), ConversationRunDetail)


def silent() -> FaultyTransport:
    """A transport whose gateway hears each request and says nothing a client hears: the test answers each itself."""
    return FaultyTransport([DropReply()], channels=BRIDGED_CHANNELS, make_response=lambda operation, payload: None)


def refusing(*operations: str) -> Refuse:
    """A gateway that answers each of `operations` with a failure, and refuses no other."""

    def refuse(operation: str, payload: Mapping[str, JsonValue]) -> Mapping[str, JsonValue] | None:
        return {"code": "rejected", "message": f"the scripted gateway refuses {operation}"} if operation in operations else None

    return refuse


def asked_for(transport: FaultyTransport, operation: str) -> list[Frame]:
    """The requests of one operation, in the order they were made."""
    return [frame for frame in transport.emitted if frame.channel == operation]


def answer(transport: FaultyTransport, request: Frame, response: JsonValue) -> None:
    """Answer a request with `response`, as the service that answers its operation would: naming what the request named."""
    operation = OPERATIONS[request.channel]
    reply: dict[str, JsonValue] = {named: request.payload[named] for named in operation.reply_names}
    transport.deliver(Frame(channel=operation.result.name, payload={**reply, "response": response}, correlation_id=request.correlation_id))


def refuse(transport: FaultyTransport, request: Frame, message: str = "the service refused") -> None:
    """Answer a request with a failure."""
    refused: JsonObject = {"code": "rejected", "message": message}
    transport.deliver(Frame(channel=OPERATIONS[request.channel].failure.name, payload=refused, correlation_id=request.correlation_id))


def recorded(kind: str, resource: str | None, payload: JsonObject | None = None) -> JsonObject:
    """A recorded event, as the stream carries it."""
    event: JsonObject = {
        "id": "evt-1",
        "type": kind,
        "timestamp": "2026-10-06T00:00:00.000Z",
        "userId": "did:web:example.org:users:alice",
        "version": 1,
        "payload": {} if payload is None else payload,
        "metadata": {"sequenceNumber": 1},
    }
    if resource is not None:
        event["resourceId"] = resource
    return event


def event(trigger: CacheRefreshChannel, when: CacheRefreshWhen | None = None, *, resource: str = RESOURCE, of: str = ANNOTATION) -> Frame:
    """An event that is `trigger`, about `resource` and its annotation `of`, or about `CONVERSATION` and `RUN`.

    The stream carries one of a resource on its resource's scope, and one of a conversation on none.
    """
    scope = ResourceId(resource)
    match trigger:
        case "bus:resume-gap":
            return Frame(channel=trigger, payload={"scope": resource, "lastSeenId": "p-res-1-1", "reason": "retention-exceeded"})
        case "mark:delete-ok":
            return Frame(channel=trigger, payload={"response": {"annotationId": of}}, correlation_id="cid-delete")
        case "mark:removed":
            return Frame(channel=trigger, payload=recorded(trigger, resource, {"annotationId": of}), scope=scope)
        case "mark:body-updated":
            updated = recorded(trigger, resource, {"annotationId": of})
            if when == "enriched":
                updated["annotation"] = annotation(of, resource, modified="2026-10-06T01:00:00.000Z")
            return Frame(channel=trigger, payload=updated, scope=scope)
        case (
            "mark:added"
            | "mark:entity-tag-added"
            | "mark:entity-tag-removed"
            | "mark:archived"
            | "mark:unarchived"
            | "yield:representation-added"
            | "yield:representation-removed"
        ):
            return Frame(channel=trigger, payload=recorded(trigger, resource), scope=scope)
        case "yield:created" | "yield:updated" | "yield:cloned" | "yield:moved":
            # Heard by every client, on no scope.
            return Frame(channel=trigger, payload=recorded(trigger, resource))
        case "yield:turn-added" | "conversation:run-started" | "conversation:run-ended":
            return Frame(channel=trigger, payload=recorded(trigger, None, {"conversationId": CONVERSATION, "runId": RUN}))
        case "mark:conversation-named":
            return Frame(channel=trigger, payload=recorded(trigger, None, {"conversationId": CONVERSATION}))
        case "frame:entity-type-added" | "frame:tag-schema-added":
            return Frame(channel=trigger, payload=recorded(trigger, None))
        case _:
            assert_never(trigger)


@final
class NothingRuns(Runs):
    """What runs the fetches of a cache that is only written: nothing is fetched."""

    @override
    def run[T](self, work: Coroutine[object, object, T]) -> asyncio.Task[T]:
        work.close()
        raise AssertionError("a cache that is only written fetched")


async def nothing_fetched(key: object) -> NoReturn:
    """What a cache that is only written asks for: it never asks."""
    raise AssertionError(f"a cache that is only written fetched {key}")
