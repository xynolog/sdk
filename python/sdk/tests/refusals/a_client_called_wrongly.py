"""A client's methods take what the surface table says they take, and give what it says they give."""

from typing import assert_never

from xynolog.bus import Heard
from xynolog.channels import BECKON_FOCUS, MARK_ADDED
from xynolog.client import XynologClient
from xynolog.http import HttpTransport
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.operations import MARK_DELETE
from xynolog.types import (
    Annotation,
    BeckonFocusEvent,
    BeckonHoverEvent,
    Delivered,
    GenerationJobParams,
    HighlightingJobParams,
    Job,
    JobComplete,
    JobPending,
    JobRunning,
    MarkDeleteCommand,
    MarkSubmitEvent,
    ResourceDescriptor,
    ResourceMade,
    TaggingJobParams,
)

type Client = XynologClient[HttpTransport]


async def ids_the_wrong_way_round(client: Client, resource: ResourceId, annotation: AnnotationId) -> None:
    await client.mark.delete(annotation, resource)  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]


def a_motivation_the_vocabulary_lacks(client: Client, resource: ResourceId) -> None:
    client.mark.delegate(resource, HighlightingJobParams(motivation="highlightning"))  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]


def a_parameter_its_motivation_does_not_take(client: Client, resource: ResourceId) -> None:
    client.mark.delegate(resource, HighlightingJobParams(motivation="highlighting", tone="scholarly"))  # type: ignore[call-arg]  # pyright: ignore[reportCallIssue]


def a_tagging_job_with_no_schema(client: Client, resource: ResourceId) -> None:
    client.mark.delegate(resource, TaggingJobParams(motivation="tagging", categories=["claim"]))  # type: ignore[call-arg]  # pyright: ignore[reportCallIssue]


def a_job_of_another_verb(client: Client, resource: ResourceId, params: GenerationJobParams) -> None:
    client.mark.delegate(resource, params)  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]


def a_generation_of_a_mark_job_s_parameters(client: Client, params: HighlightingJobParams) -> None:
    client.yield_.delegate(params)  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]


async def a_job_s_completion_read_as_one_under_way(client: Client, resource: ResourceId, params: HighlightingJobParams) -> JobRunning:
    return await client.mark.delegate(resource, params)  # type: ignore[return-value]  # pyright: ignore[reportReturnType]


def the_resource_of(made: ResourceMade) -> ResourceId:
    return made.resource_id


async def a_job_read_for_the_resource_it_made(client: Client, resource: ResourceId, params: HighlightingJobParams) -> None:
    made = (await client.mark.delegate(resource, params)).made
    # What a job made is one of three, and only one of them names a resource.
    if made is not None:
        the_resource_of(made)  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]


async def an_order_no_directory_is_listed_in(client: Client) -> None:
    await client.browse.files("docs", sort="size")  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]


async def a_query_awaited(client: Client, resource: ResourceId) -> None:
    await client.browse.resource(resource)  # type: ignore[misc]  # pyright: ignore[reportGeneralTypeIssues]


async def an_answer_taken_for_another(client: Client, resource: ResourceId) -> Annotation:
    return await client.browse.resource(resource).fresh()  # type: ignore[return-value]  # pyright: ignore[reportReturnType]


async def another_channel_s_payload(client: Client) -> None:
    await client.wire.emit(BECKON_FOCUS, BeckonHoverEvent(annotation_id=None))  # type: ignore[misc]  # pyright: ignore[reportArgumentType]


async def a_reply_taken_for_another(client: Client, annotation: AnnotationId) -> MarkSubmitEvent:
    return await client.wire.request(MARK_DELETE, MarkDeleteCommand(annotation_id=annotation))  # type: ignore[arg-type]  # pyright: ignore[reportReturnType]


def a_resource_s_channel_read_for_no_resource(client: Client) -> None:
    client.wire.frames(MARK_ADDED)  # type: ignore[call-overload]  # pyright: ignore[reportArgumentType]


async def a_frame_read_as_another_channel_s(client: Client) -> ResourceDescriptor:
    async for heard in client.bus.frames(BECKON_FOCUS):
        if isinstance(heard, Delivered):
            return heard.payload  # type: ignore[return-value]  # pyright: ignore[reportReturnType]
    raise LookupError


def a_refused_frame_left_unhandled(heard: Heard[BeckonFocusEvent]) -> str:
    match heard:
        case Delivered():
            return "delivered"
        case _:
            assert_never(heard)  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]


def a_job_s_state_left_unhandled(job: Job) -> str:
    match job:
        case JobPending() | JobRunning():
            return "under way"
        case JobComplete():
            return "complete"
        case _:
            assert_never(job)  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]
