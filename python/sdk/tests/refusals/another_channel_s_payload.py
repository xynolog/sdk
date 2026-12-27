"""A channel carries its own payload and no other's."""

from xynolog import channels, operations
from xynolog.channel import Channel, Operation
from xynolog.identifiers import AnnotationId
from xynolog.model import WireModel
from xynolog.types import AnnotationRemovedPayload, CompletedJobSettleCommand, MarkDeleteCommand, MarkSubmitEvent, StoredEventResponse


def emit[P: WireModel](channel: Channel[P], payload: P) -> None:
    raise NotImplementedError


def request[Request: WireModel, Result: WireModel, Failure: WireModel](
    operation: Operation[Request, Result, Failure], payload: Request
) -> Result:
    raise NotImplementedError


def emitted() -> None:
    emit(channels.MARK_SUBMIT, MarkDeleteCommand(annotation_id=AnnotationId("a-1")))  # type: ignore[misc]  # pyright: ignore[reportArgumentType]


def requested(payload: MarkSubmitEvent) -> None:
    request(operations.MARK_DELETE, payload)  # type: ignore[misc]  # pyright: ignore[reportArgumentType]


def emitted_on_a_channel_of_several_shapes_and_none_of_them(payload: MarkDeleteCommand) -> None:
    emit(channels.JOB_SETTLE, payload)  # type: ignore[misc]  # pyright: ignore[reportArgumentType]


def a_channel_of_several_shapes_taken_for_a_channel_of_one() -> Channel[CompletedJobSettleCommand]:
    return channels.JOB_SETTLE  # type: ignore[return-value]  # pyright: ignore[reportReturnType]


def a_reply_taken_for_another() -> MarkSubmitEvent:
    return request(operations.MARK_DELETE, MarkDeleteCommand(annotation_id=AnnotationId("a-1")))  # type: ignore[return-value]  # pyright: ignore[reportReturnType]


def one_channel_taken_for_another() -> Channel[MarkDeleteCommand]:
    return channels.MARK_SUBMIT  # type: ignore[return-value]  # pyright: ignore[reportReturnType]


def a_channel_whose_two_statements_of_its_payload_disagree() -> Channel[MarkDeleteCommand]:
    return Channel[MarkDeleteCommand]("mark:delete", MarkSubmitEvent)  # type: ignore[arg-type]  # pyright: ignore[reportArgumentType]


def an_event_s_own_payload_taken_for_another_event_s(stored: StoredEventResponse) -> AnnotationRemovedPayload:
    return channels.MARK_ADDED.event(stored)  # type: ignore[return-value]  # pyright: ignore[reportReturnType]
