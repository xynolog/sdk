"""A live query's state is one of three, its value is the query's own, and it is held, not awaited."""

from typing import assert_never

from xynolog.client import XynologClient
from xynolog.http import HttpTransport
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.types import Annotation, CacheState, CacheStateFailed, CacheStatePending, CacheStateReady, ResourceDescriptor

type Client = XynologClient[HttpTransport]


def a_failure_left_unhandled(state: CacheState[list[Annotation]]) -> int:
    match state:
        case CacheStatePending():
            return 0
        case CacheStateReady(value=annotations):
            return len(annotations)
        case _:
            assert_never(state)  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]


def a_failure_read_for_its_value(failed: CacheStateFailed) -> object:
    return failed.value  # type: ignore[attr-defined]  # pyright: ignore[reportAttributeAccessIssue, reportUnknownMemberType, reportUnknownVariableType]


async def a_value_taken_for_another_query_s(client: Client, resource: ResourceId) -> ResourceDescriptor:
    async with client.browse.annotations(resource) as live:
        async for state in live:
            if isinstance(state, CacheStateReady):
                return state.value  # type: ignore[return-value]  # pyright: ignore[reportReturnType]
    raise LookupError


async def a_query_of_an_annotation_by_its_resource_alone(client: Client, resource: ResourceId) -> None:
    async with client.browse.annotation(resource, resource):  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]
        pass


async def an_annotation_s_id_where_a_resource_s_belongs(client: Client, annotation: AnnotationId) -> None:
    client.gather.referenced_by(annotation).invalidate()  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]
