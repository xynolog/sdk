"""The base of every shape the protocol states, and how one is written to the wire."""

from typing import final

from pydantic import BaseModel, JsonValue, SerializerFunctionWrapHandler, model_serializer

__all__ = ["Empty", "Response", "WireModel", "stated", "written"]


class WireModel(BaseModel, frozen=True, validate_by_name=True, validate_by_alias=True, serialize_by_alias=True):
    """A shape of the protocol: immutable, and named two ways.

    A field has the name Python gives it (`annotation_id`) and the name the wire
    gives it (`annotationId`). A model is built by the first, decoded from
    either, and written out by the second.

    Every subclass says `frozen=True` for itself: a type checker reads it from
    the class's own line, and refuses one that leaves it out. A class's
    configuration is its class keywords, here and in every subclass.

    A whole number is written as an integer (`0`, never `0.0`), whatever
    Python type holds it: pydantic reads a `number` member's `0` into a
    `float`, and it is written back as it was read.
    """

    @model_serializer(mode="wrap", when_used="json")
    def _whole_numbers_as_integers(self, handler: SerializerFunctionWrapHandler) -> JsonValue:
        return _integral(handler(self))


@final
class Empty(WireModel, frozen=True, extra="forbid"):
    """The payload of a channel that carries none: the empty object."""


@final
class Response[T](WireModel, frozen=True):
    """The payload of a reply that wraps what it answers with: `{ response }`."""

    response: T


def _integral(value: JsonValue) -> JsonValue:
    """`value` with each whole number it holds an integer."""
    match value:
        case float() if value.is_integer():
            return int(value)
        case dict():
            return {name: _integral(member) for name, member in value.items()}
        case list():
            return [_integral(item) for item in value]
        case _:
            return value


def written(model: WireModel) -> dict[str, JsonValue]:
    """`model` as the wire carries it: by the wire's names, and without what was never said.

    A field of the model itself that may be left out, and holds nothing, is
    left out: an option given as `None` is an option not given. What the
    model holds deeper is written as it was given, so a shape read from the
    knowledge base is sent back as it came.
    """
    wire: dict[str, JsonValue] = model.model_dump(mode="json", exclude_unset=True)
    for name, field in type(model).model_fields.items():
        if not field.is_required() and getattr(model, name) is None:
            wire.pop(field.alias or name, None)
    return wire


def stated[M: WireModel](model: M) -> M:
    """`model`, saying only what it holds: an option given as `None` is an option not given.

    For a shape its caller made that is sent inside another, which `written`
    writes as it was given. What the shape holds is not read again: only what
    it says of itself changes.
    """
    kept = {
        name: held
        for name, field in type(model).model_fields.items()
        if name in model.model_fields_set and ((held := getattr(model, name)) is not None or field.is_required())
    }
    return type(model).model_validate({**kept, **(model.model_extra or {})})
