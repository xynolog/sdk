"""The bus's vocabulary, as generated: every channel and every operation the registry states."""

import re
from typing import Annotated, Final, Literal, get_args

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from json_values import objects, text
from pydantic import Field, JsonValue, ValidationError
from xynolog_protocol_data import (
    BusRegistryChannelsItem,
    BusRegistryEmpty,
    BusRegistryEnvelope,
    BusRegistrySchema,
    BusRegistryStoredEvent,
    BusRegistryVoid,
)

import xynolog.types
from xynolog import channels, operations
from xynolog.channel import Channel, Operation, RecordedChannel, ScopedChannel
from xynolog.channels import (
    AnyoneMayEmit,
    ChannelAudience,
    ChannelDelivery,
    ChannelEffect,
    ChannelFacts,
    ChannelKind,
    ChannelShape,
    EmptyShape,
    EnvelopeShape,
    MayEmit,
    NobodyMayEmit,
    RecordStream,
    RoleMayEmit,
    SchemaShape,
    StoredEventShape,
    VoidShape,
)
from xynolog.identifiers import AnnotationId, JobId, ResourceId, UserId
from xynolog.model import Empty, WireModel
from xynolog.types import (
    AnnotationRemovedPayload,
    ChannelName,
    EnrichedResourceEvent,
    EntityTagChangedPayload,
    EntityTypeAddedPayload,
    GatheredContext,
    GenerationJobParams,
    GenerationJobRequest,
    HighlightingJobParams,
    JobDeclined,
    MarkDeleteCommand,
    MarkJobCompleteCommand,
    MarkJobCreateCommand,
    MarkJobDone,
    MarkJobQueuedEvent,
    StoredEventResponse,
    TaggingJobParams,
    YieldJobCompleteCommand,
    YieldJobCreateCommand,
    YieldJobDone,
    YieldJobQueuedEvent,
)

REGISTRY: Final = xynolog_protocol_data.bus_registry(PROTOCOL)
STATED: Final = REGISTRY.channels
BY_NAME: Final = channels.CHANNELS


def constant(name: str) -> str:
    """`mark:delegate-timeout` → `MARK_DELEGATE_TIMEOUT`."""
    return re.sub(r"[^A-Za-z0-9]+", "_", name).upper()


def test_every_channel_of_the_registry_is_a_constant_under_its_own_name() -> None:
    names = [stated.channel for stated in STATED]
    assert list(channels.CHANNEL_NAMES) == names
    assert list(get_args(get_args(ChannelName.__value__)[0])) == names
    assert list(BY_NAME) == names
    for name in names:
        assert BY_NAME[name].name == name
        assert getattr(channels, constant(name)) is BY_NAME[name]


KINDS: Final[dict[ChannelKind, list[str]]] = {"command": REGISTRY.kind.command, "event": REGISTRY.kind.event}
AUDIENCES: Final[dict[ChannelAudience, list[str]]] = {
    "everyone": REGISTRY.audience.everyone,
    "scoped": REGISTRY.audience.scoped,
    "declared": REGISTRY.audience.declared,
}
EFFECTS: Final[dict[ChannelEffect, list[str]]] = {"writes": REGISTRY.effect.writes, "reads": REGISTRY.effect.reads}


def place[Value: str](name: str, lists: dict[Value, list[str]]) -> Value | None:
    """The one of an axis's lists that names the channel."""
    return next((value for value, named in lists.items() if name in named), None)


def shape_of(stated: BusRegistryChannelsItem) -> ChannelShape:
    match stated:
        case BusRegistrySchema(schema_=component):
            return SchemaShape(component=component)
        case BusRegistryEnvelope(schema_=component):
            return EnvelopeShape(component=component)
        case BusRegistryStoredEvent(payload=payload, enriched=enriched, stream=stream):
            return StoredEventShape(
                payload=payload, enriched=enriched is True, stream=RecordStream(kind=stream.kind, named_by=stream.named_by)
            )
        case BusRegistryVoid():
            return VoidShape()
        case BusRegistryEmpty():
            return EmptyShape()


REPLIES: Final = {reply for operation in REGISTRY.operations for reply in (operation.result, operation.failure)}


def emitter_of(name: str) -> MayEmit:
    """Who `mayEmit` lets emit the channel: whom it names, or the role of a reply, or nobody where it never leaves a process."""
    stated = REGISTRY.may_emit
    if name in stated.anyone:
        return AnyoneMayEmit()
    if name in stated.nobody:
        return NobodyMayEmit()
    for named in stated.roles:
        if name in named.channels:
            return RoleMayEmit(role=named.role)
    if name in REPLIES:
        return RoleMayEmit(role=stated.replies)
    assert name in REGISTRY.in_process.channels, f"mayEmit says nothing of {name}"
    return NobodyMayEmit()


def delivery_of(stated: BusRegistryChannelsItem) -> ChannelDelivery | None:
    if stated.channel in REGISTRY.in_process.channels:
        return None
    if stated.channel in REPLIES:
        return "correlated"
    return "positioned" if stated.channel in REGISTRY.audience.scoped and isinstance(stated, BusRegistryStoredEvent) else "passing"


def stamps_of(name: str) -> tuple[str, ...]:
    """The names beginning `_` that a payload's type declares, as the wire has them, which each shape of a union declares alike."""
    declared = {
        tuple(sorted(wire for field, said in member.model_fields.items() if (wire := said.alias or field).startswith("_")))
        for member in BY_NAME[name].members
    }
    (stamps,) = declared
    return stamps


def test_each_channel_s_facts_are_the_registry_s_in_the_order_of_its_event_map() -> None:
    assert list(channels.CHANNEL_FACTS) == REGISTRY.channel_order.event_map
    assert len(channels.CHANNEL_FACTS) == len(STATED)
    for stated in STATED:
        name = stated.channel
        assert channels.CHANNEL_FACTS[name] == ChannelFacts(
            shape=shape_of(stated),
            validate=stated.validate_,
            kind=place(name, KINDS),
            audience=place(name, AUDIENCES),
            effect=place(name, EFFECTS),
            in_process=name in REGISTRY.in_process.channels,
            may_emit=emitter_of(name),
            instrument=name in REGISTRY.instrument.takes,
            delivery=delivery_of(stated),
            stamps=stamps_of(name),
        ), name
    assert any(REGISTRY.stamps.emitter in facts.stamps for facts in channels.CHANNEL_FACTS.values()), "no payload declares its emitter"


def test_each_set_of_channels_is_the_registry_s_in_the_order_of_its_event_map() -> None:
    of_the_record = {stated.channel for stated in STATED if isinstance(stated, BusRegistryStoredEvent)}
    for listed, stated_ in (
        (channels.BRIDGED_CHANNELS, REPLIES | set(REGISTRY.audience.everyone)),
        (channels.RESOURCE_SCOPED_CHANNELS, set(REGISTRY.audience.scoped)),
        (channels.PERSISTED_EVENT_TYPES, of_the_record),
    ):
        assert stated_, "the registry names no channel of the set: this reads nothing"
        assert list(listed) == [name for name in REGISTRY.channel_order.event_map if name in stated_]


def test_a_channel_s_payload_is_what_its_shape_says() -> None:
    for stated in STATED:
        channel = BY_NAME[stated.channel]
        payload = channel.payload
        assert channel.members
        assert all(issubclass(member, WireModel) for member in channel.members)
        match stated:
            case BusRegistrySchema(schema_=schema):
                # The type the spec's schema of that name generated: a class, or a union of them under its own name.
                assert payload is getattr(xynolog.types, schema)
            case BusRegistryEnvelope(schema_=schema):
                assert payload.__name__ == f"Response[{schema}]"
            case BusRegistryStoredEvent(enriched=enriched):
                assert payload is (EnrichedResourceEvent if enriched is True else StoredEventResponse)
            case BusRegistryVoid() | BusRegistryEmpty():
                assert payload is Empty


def test_a_channel_of_the_record_names_its_event_s_own_payload_and_no_other_channel_names_one() -> None:
    scoped = REGISTRY.audience.scoped
    recorded: list[str] = []
    for stated in STATED:
        name = stated.channel
        if not isinstance(stated, BusRegistryStoredEvent):
            assert type(BY_NAME[name]) is Channel
            continue
        recorded.append(name)
        # A resource's scope carries its record's events, and the rest of the record is heard on no scope.
        assert type(BY_NAME[name]) is (ScopedChannel if name in scoped else RecordedChannel)
        # Read off the constant, as untyped code reads it: by its name, a channel is one that says nothing of an event.
        payload = getattr(xynolog.types, stated.payload)
        assert getattr(channels, constant(name)).event_payload is payload
    assert recorded, "no channel carries a stored event: this reads nothing"
    assert set(scoped) <= set(recorded)


def test_the_events_of_the_record_are_the_registry_s_in_its_order_each_a_channel_that_carries_a_stored_event() -> None:
    of_the_record = [stated.channel for stated in STATED if isinstance(stated, BusRegistryStoredEvent)]
    assert of_the_record, "the registry names no event of the record: this reads nothing"
    assert list(channels.PERSISTED_EVENT_TYPES) == of_the_record
    for name in channels.PERSISTED_EVENT_TYPES:
        assert type(BY_NAME[name]) in (RecordedChannel, ScopedChannel), name


STORED: dict[str, JsonValue] = {
    "id": "0e2f8c0a-4a34-4a8e-9b47-0d6d5a3f8a11",
    "timestamp": "2026-10-01T12:00:00.000Z",
    "userId": "did:web:example.org:users:alice",
    "resourceId": "res-1",
    "version": 1,
    "metadata": {"sequenceNumber": 3},
}


def test_a_channel_of_the_record_gives_the_event_s_own_payload() -> None:
    tagged = StoredEventResponse.model_validate({**STORED, "type": "mark:entity-tag-added", "payload": {"entityType": "Person"}})
    assert channels.MARK_ENTITY_TAG_ADDED.event(tagged) == EntityTagChangedPayload(entity_type="Person")
    # A frame of the channel, which may carry more than the stored event, and an event no channel carried: one of a history.
    removed = channels.MARK_REMOVED.decode({**STORED, "type": "mark:removed", "payload": {"annotationId": "a-1"}})
    assert channels.MARK_REMOVED.event(removed) == AnnotationRemovedPayload(annotation_id=AnnotationId("a-1"))
    changed: dict[str, JsonValue] = {"annotationId": "a-1", "operations": []}
    updated = channels.MARK_BODY_UPDATED.decode({**STORED, "type": "mark:body-updated", "payload": changed})
    assert type(updated) is EnrichedResourceEvent
    assert channels.MARK_BODY_UPDATED.event(updated).annotation_id == AnnotationId("a-1")
    # And an event of the whole knowledge base, which no resource's scope carries.
    named = StoredEventResponse.model_validate({**STORED, "type": "frame:entity-type-added", "payload": {"entityType": "Person"}})
    assert channels.FRAME_ENTITY_TYPE_ADDED.event(named) == EntityTypeAddedPayload(entity_type="Person")


def test_a_channel_of_the_record_refuses_a_stored_event_of_another_type_and_a_payload_that_is_not_its_event_s() -> None:
    # A tag's adding and its removal carry the same payload: read by its payload alone, one would be taken for the other.
    untagged = StoredEventResponse.model_validate({**STORED, "type": "mark:entity-tag-removed", "payload": {"entityType": "Person"}})
    with pytest.raises(ValueError, match=r"mark:entity-tag-removed 0e2f8c0a-.* is not a mark:entity-tag-added event"):
        channels.MARK_ENTITY_TAG_ADDED.event(untagged)
    assert channels.MARK_ENTITY_TAG_REMOVED.event(untagged) == EntityTagChangedPayload(entity_type="Person")
    named = StoredEventResponse.model_validate({**STORED, "type": "frame:entity-type-added", "payload": {"entityType": "Person"}})
    with pytest.raises(ValueError, match=r"frame:entity-type-added 0e2f8c0a-.* is not a frame:tag-schema-added event"):
        channels.FRAME_TAG_SCHEMA_ADDED.event(named)
    with pytest.raises(ValueError, match=r"the payload of mark:removed 0e2f8c0a-.* is not its event's: it has no `annotationId`"):
        channels.MARK_REMOVED.event(StoredEventResponse.model_validate({**STORED, "type": "mark:removed", "payload": {}}))
    # A null where the event's schema allows none is refused, not read as absent.
    alice: dict[str, JsonValue] = {"@type": "Person", "@id": "did:web:example.org:users:alice"}
    created: dict[str, JsonValue] = {
        "name": "Doc",
        "format": "text/plain",
        "contentChecksum": "sha256:00",
        "generator": alice,
        "creator": alice,
        "wasAttributedTo": alice,
    }
    assert (
        channels.YIELD_CREATED.event(StoredEventResponse.model_validate({**STORED, "type": "yield:created", "payload": created})).name
        == "Doc"
    )
    nulled = StoredEventResponse.model_validate({**STORED, "type": "yield:created", "payload": {**created, "isDraft": None}})
    with pytest.raises(ValueError, match=r"the payload of yield:created 0e2f8c0a-.* is not its event's: its `isDraft` is malformed"):
        channels.YIELD_CREATED.event(nulled)


def component(name: str) -> JsonValue:
    """The schema named `name`, read by its `$id`."""
    (schema_id,) = [schema_id for schema_id in xynolog_protocol_data.SCHEMA_IDS if schema_id.endswith(f"/{name}.json")]
    return xynolog_protocol_data.schema(PROTOCOL, schema_id)


def test_a_channel_whose_schema_is_one_of_several_carries_each_of_them() -> None:
    several: dict[str, list[str]] = {}
    for stated in STATED:
        if not isinstance(stated, BusRegistrySchema):
            continue
        schema = component(stated.schema_)
        assert isinstance(schema, dict), f"{stated.schema_} is no object"
        members = schema.get("oneOf", schema.get("anyOf"))
        if members is not None:
            named = [text(member["$ref"], "a member").removesuffix(".json").rpartition("/")[2] for member in objects(members, "members")]
            several[stated.channel] = named
    assert several, "no channel carries one of several shapes: this reads nothing"
    for name, named in several.items():
        assert [member.__name__ for member in BY_NAME[name].members] == named
    # Every other channel carries one shape, its payload's own.
    for name, channel in BY_NAME.items():
        if name not in several:
            assert channel.members == (channel.payload,)


def test_every_operation_of_the_registry_names_its_three_channels() -> None:
    by_request = operations.OPERATIONS
    assert list(by_request) == [entry.request for entry in REGISTRY.operations]
    for entry in REGISTRY.operations:
        operation = by_request[entry.request]
        assert getattr(operations, constant(entry.request)) is operation
        assert operation.request is BY_NAME[entry.request]
        assert operation.result is BY_NAME[entry.result]
        assert operation.failure is BY_NAME[entry.failure]


def test_a_reply_states_one_shape_s_names_and_one_of_several_shapes_is_refused() -> None:
    assert operations.JOB_CREATE.reply_names == ()
    assert operations.GATHER_REQUESTED.reply_names == ("annotationId",)
    answered_by_several = Operation(
        request=channels.JOB_CREATE, result=channels.JOB_QUEUED, failure=channels.JOB_CREATE_FAILED, failure_names=()
    )
    with pytest.raises(TypeError, match="job:queued answers with one of several shapes"):
        _ = answered_by_several.reply_names


def test_a_channel_decodes_what_it_carries_and_writes_it_by_the_wire_s_names() -> None:
    command = channels.MARK_DELETE.decode({"annotationId": "a-1", "resourceId": "res-1"})
    assert command == MarkDeleteCommand(annotation_id=AnnotationId("a-1"), resource_id=ResourceId("res-1"))
    assert channels.MARK_DELETE.encode(command) == {"annotationId": "a-1", "resourceId": "res-1"}
    assert channels.MARK_DELETE.encode(MarkDeleteCommand(annotation_id=AnnotationId("a-1"))) == {"annotationId": "a-1"}
    assert type(BY_NAME["mark:delete"].decode({"annotationId": "a-1"})) is MarkDeleteCommand


def test_a_channel_refuses_what_is_not_its_payload() -> None:
    with pytest.raises(ValidationError):
        channels.MARK_DELETE.decode({"annotationId": "not an id"})
    with pytest.raises(ValidationError):
        channels.MARK_DELETE.decode({"resourceId": "res-1"})
    with pytest.raises(ValidationError):
        channels.PANEL_CLOSE.decode({"unexpected": True})


QUEUED: dict[str, JsonValue] = {"jobId": "job-1", "resourceId": "res-1", "userId": "did:web:example.org:users:alice"}
CONTEXT: dict[str, JsonValue] = {
    "focus": {
        "kind": "resource",
        "resource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []},
    },
    "graph": {"nodes": [], "edges": []},
    "metadata": {},
}


def test_a_frame_on_a_channel_of_several_shapes_decodes_to_the_one_it_names() -> None:
    tagging: dict[str, JsonValue] = {"motivation": "tagging", "schemaId": "s1", "categories": ["claim"]}
    marking = channels.JOB_QUEUED.decode({**QUEUED, "jobType": "mark", "params": tagging})
    assert marking == MarkJobQueuedEvent(
        job_id=JobId("job-1"),
        job_type="mark",
        resource_id=ResourceId("res-1"),
        user_id=UserId("did:web:example.org:users:alice"),
        params=TaggingJobParams(motivation="tagging", schema_id="s1", categories=["claim"]),
    )
    making = channels.JOB_QUEUED.decode({**QUEUED, "jobType": "yield", "params": {"title": "A summary", "storageUri": "file://a.md"}})
    assert type(making) is YieldJobQueuedEvent
    assert making.params == GenerationJobRequest(title="A summary", storage_uri="file://a.md")
    # By name too, for code that is given a name and not a constant.
    assert type(BY_NAME["job:queued"].decode({**QUEUED, "jobType": "mark", "params": tagging})) is MarkJobQueuedEvent


def test_a_channel_of_several_shapes_refuses_a_frame_that_names_none_of_them_or_is_not_the_one_it_names() -> None:
    with pytest.raises(ValidationError):
        channels.JOB_QUEUED.decode({**QUEUED, "jobType": "transcribe", "params": {"title": "A summary", "storageUri": "file://a.md"}})
    with pytest.raises(ValidationError):
        channels.JOB_QUEUED.decode({**QUEUED, "params": {"motivation": "highlighting"}})
    # A `mark` job is announced with a `mark` job's parameters.
    with pytest.raises(ValidationError):
        channels.JOB_QUEUED.decode({**QUEUED, "jobType": "mark", "params": {"title": "A summary", "storageUri": "file://a.md"}})
    # And a parameter its motivation does not take is refused.
    with pytest.raises(ValidationError):
        channels.JOB_CREATE.decode({"jobType": "mark", "resourceId": "res-1", "params": {"motivation": "highlighting", "tone": "kind"}})


def test_a_channel_of_several_shapes_writes_each_of_them() -> None:
    marking = MarkJobCreateCommand(
        job_type="mark", resource_id=ResourceId("res-1"), params=HighlightingJobParams(motivation="highlighting")
    )
    assert channels.JOB_CREATE.encode(marking) == {"jobType": "mark", "resourceId": "res-1", "params": {"motivation": "highlighting"}}
    assert channels.JOB_CREATE.decode(channels.JOB_CREATE.encode(marking)) == marking
    params = GenerationJobParams(title="A summary", storage_uri="file://a.md", context=GatheredContext.model_validate(CONTEXT))
    making = YieldJobCreateCommand(job_type="yield", params=params)
    assert channels.JOB_CREATE.encode(making) == {
        "jobType": "yield",
        "params": {"title": "A summary", "storageUri": "file://a.md", "context": CONTEXT},
    }
    assert channels.JOB_CREATE.decode(channels.JOB_CREATE.encode(making)) == making


def test_a_job_s_completion_is_read_as_its_verb_s_with_what_that_verb_reports() -> None:
    said: dict[str, JsonValue] = {"resourceId": "res-1", "jobId": "job-1"}
    generated: dict[str, JsonValue] = {
        "resourceId": "res-summary",
        "resourceName": "A summary",
        "truncated": False,
        "citations": 2,
        "citationsDropped": 1,
    }
    marked = channels.JOB_COMPLETE.decode({**said, "jobType": "mark", "result": {"found": 3, "persisted": 2}})
    assert type(marked) is MarkJobCompleteCommand
    assert marked.result == MarkJobDone(found=3, persisted=2)
    made = channels.JOB_COMPLETE.decode({**said, "jobType": "yield", "result": generated})
    assert type(made) is YieldJobCompleteCommand
    assert made.result == YieldJobDone(
        resource_id=ResourceId("res-summary"), resource_name="A summary", truncated=False, citations=2, citations_dropped=1
    )
    # Either may have declined, and either may report nothing.
    declined: dict[str, JsonValue] = {"declined": True, "reason": "encrypted"}
    assert type(channels.JOB_COMPLETE.decode({**said, "jobType": "mark", "result": declined}).result) is JobDeclined
    assert type(channels.JOB_COMPLETE.decode({**said, "jobType": "yield", "result": declined}).result) is JobDeclined
    assert channels.JOB_COMPLETE.decode({**said, "jobType": "yield"}).result is None
    # A result that is the other verb's is not that job's completion.
    with pytest.raises(ValidationError):
        channels.JOB_COMPLETE.decode({**said, "jobType": "mark", "result": generated})
    with pytest.raises(ValidationError):
        channels.JOB_COMPLETE.decode({**said, "jobType": "yield", "result": {"found": 3, "persisted": 2}})


class Stamped(WireModel, frozen=True):
    """One of two shapes, which declares a stamp of the gateway's."""

    kind: Literal["stamped"]
    user_id: Annotated[str | None, Field(alias="_userId")] = None


class Bare(WireModel, frozen=True):
    """The other, which declares none."""

    kind: Literal["bare"]


type Either = Annotated[Stamped | Bare, Field(discriminator="kind")]
type Words = Annotated[str | int, Field(description="No shape of the protocol.")]


def test_a_channel_is_made_only_of_shapes_whose_stamps_are_the_same() -> None:
    # What the gateway stamps on a frame is kept or dropped before the frame is read, so it is the channel's to say and not the member's.
    with pytest.raises(TypeError, match="_userId"):
        Channel[Either]("test:either", Either)
    with pytest.raises(TypeError, match="not a shape"):
        Channel[Stamped]("test:words", Words)
