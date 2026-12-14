"""The base of every shape the protocol states, how JSON is read, and how a shape is written to the wire."""

import json
import math
from typing import final

from pydantic import BaseModel, JsonValue
from pydantic_core import from_json

__all__ = ["Empty", "Response", "WireModel", "json_text", "json_value", "line_value", "number_text", "past_double", "stated", "written"]


class WireModel(
    BaseModel, frozen=True, validate_by_name=True, validate_by_alias=True, serialize_by_alias=True, ser_json_inf_nan="constants"
):
    """A shape of the protocol: immutable, and named two ways.

    A field has the name Python gives it (`annotation_id`) and the name the wire
    gives it (`annotationId`). A model is built by the first, decoded from
    either, and written out by the second.

    Every subclass says `frozen=True` for itself: a type checker reads it from
    the class's own line, and refuses one that leaves it out. A class's
    configuration is its class keywords, here and in every subclass.

    What holds a `number` member is written as `json_text` writes what
    `written` or `model_dump(mode="json")` makes of it: pydantic's own JSON
    writes a number in other forms than the protocol's (`3.0`, `1e21`).
    A NaN or an infinity is handed on as the float it is, never as the
    `None` pydantic's JSON mode makes of one by default, so `json_text`
    refuses it: JSON writes no such number (RFC 8785 § 3.2.2.3).
    """


@final
class Empty(WireModel, frozen=True, extra="forbid"):
    """The payload of a channel that carries none: the empty object."""


@final
class Response[T](WireModel, frozen=True):
    """The payload of a reply that wraps what it answers with: `{ response }`."""

    response: T


def number_text(value: float) -> str:
    """`value` as a `number` member is written: as ECMA-262's Number::toString writes it, as RFC 8785 § 3.2.2.3 does.

    `protocol/specs/src/json/number-cases.json` holds the rule. The digits are
    the fewest that read back as `value`, which `repr` writes: a whole number
    below 10^21 in magnitude is written as its digits, any other of at least
    10^-6 as a decimal, and the rest with an exponent. Negative zero is `0`.
    """
    if not math.isfinite(value):
        raise ValueError(f"{value} is no number JSON writes")
    if value == 0:
        return "0"
    mantissa, _, exponent = repr(abs(value)).partition("e")
    whole, _, fraction = mantissa.partition(".")
    spelled = whole + fraction
    significant = spelled.lstrip("0")
    digits = significant.rstrip("0")
    k = len(digits)
    # `value` is 0.{digits} * 10**n.
    n = len(whole) + int(exponent or "0") - (len(spelled) - len(significant))
    sign = "-" if value < 0 else ""
    if k <= n <= 21:
        return f"{sign}{digits}{'0' * (n - k)}"
    if 0 < n <= 21:
        return f"{sign}{digits[:n]}.{digits[n:]}"
    if -6 < n <= 0:
        return f"{sign}0.{'0' * -n}{digits}"
    point = f".{digits[1:]}" if k > 1 else ""
    return f"{sign}{digits[0]}{point}e{'+' if n > 1 else '-'}{abs(n - 1)}"


def _nearest(value: int) -> float:
    """The double nearest `value`; past the greatest double, an infinity, as ECMA-262 reads one."""
    try:
        return float(value)
    except OverflowError:
        return math.inf if value > 0 else -math.inf


def past_double(value: JsonValue, way: str) -> str | None:
    """The way to the first number `value` holds, in the order its text holds them, that rounds past the greatest finite double.

    Such a number, which no SDK can hold (I-JSON, RFC 7493 § 2.2), is read by
    `line_value` as an infinity, or as an integer `float` cannot round. Its
    way is `way` and the names of the members it is within, joined by dots,
    an array adding no step. None when `value` holds no such number.
    """
    match value:
        case bool() | str() | None:
            return None
        case int():
            return way if math.isinf(_nearest(value)) else None
        case float():
            return way if math.isinf(value) else None
        case list():
            return next((found for item in value if (found := past_double(item, way)) is not None), None)
        case dict():
            return next((found for name, member in value.items() if (found := past_double(member, f"{way}.{name}")) is not None), None)


def line_value(text: str | bytes) -> JsonValue:
    """The value a line of the stream holds. Raises `ValueError` for text that is no JSON, as `json_value` does.

    A number past the greatest double is held, as an infinity or as the
    integer it is, so the frame that holds it is refused for it at the
    member that holds it (`past_double`).
    """
    value: JsonValue = from_json(text, allow_inf_nan=False)
    return value


def json_value(text: str | bytes) -> JsonValue:
    """The value the JSON `text` holds. Raises `ValueError` for text that is no JSON.

    Every text the package reads as JSON off the stream is read here: a body,
    a stored value, a token's claims. A bare `NaN`, `Infinity` or `-Infinity`
    is no JSON (RFC 8259 § 6), nor is a string holding a raw character below
    U+0020 (§ 7), and each is refused as any other text that is no JSON is.
    So is a text holding, anywhere, a number past the greatest double
    (`1e400`).
    """
    value = line_value(text)
    if past_double(value, "") is not None:
        raise ValueError("a number past the greatest finite double is no JSON")
    return value


def json_text(value: JsonValue) -> str:
    """`value` as JSON with no white space, each number as `number_text` writes the double nearest it.

    An integer up to 2^53 in magnitude is so written as its digits. One past
    it, which a reader that holds a number as a double does not hold exactly
    (I-JSON, RFC 7493 § 2.2), is written as the double nearest it:
    `9007199254740993` as `9007199254740992`. A string is written as `json`
    writes one that is not held to ASCII.
    """
    match value:
        case None:
            return "null"
        case bool():
            return "true" if value else "false"
        case int():
            return number_text(_nearest(value))
        case float():
            return number_text(value)
        case str():
            return json.dumps(value, ensure_ascii=False)
        case list():
            return f"[{','.join(json_text(item) for item in value)}]"
        case dict():
            return f"{{{','.join(f'{json_text(name)}:{json_text(member)}' for name, member in value.items())}}}"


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
