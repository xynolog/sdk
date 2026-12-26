"""The kinds of id, held to the cases every SDK runs (`protocol/specs/src/identifiers/kinds.json`).

Each string a kind accepts makes a value of its type, and each it refuses does
not, by every way a value is made: the constructor, `parse`, and decoding. The
types are generated from the same table and each kind's schema, so nothing here
states the rule a second time.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from pydantic import TypeAdapter, ValidationError

from xynolog.identifiers import (
    AnnotationId,
    CallId,
    ConversationId,
    InvalidIdentifier,
    JobId,
    KbDid,
    PrincipalDid,
    ResourceId,
    RunId,
    TurnId,
    UserId,
)

type Kind = (
    type[ResourceId]
    | type[AnnotationId]
    | type[JobId]
    | type[UserId]
    | type[PrincipalDid]
    | type[KbDid]
    | type[ConversationId]
    | type[TurnId]
    | type[RunId]
    | type[CallId]
)

# Each kind's type. A kind the table names and this does not is a kind no test holds.
KINDS: dict[str, Kind] = {
    "ResourceId": ResourceId,
    "AnnotationId": AnnotationId,
    "JobId": JobId,
    "UserId": UserId,
    "PrincipalDid": PrincipalDid,
    "KbDid": KbDid,
    "ConversationId": ConversationId,
    "TurnId": TurnId,
    "RunId": RunId,
    "CallId": CallId,
}

TABLE: Final = xynolog_protocol_data.identifiers_kinds(PROTOCOL)
ACCEPTED: Final = [(kind.schema_, case.id, case.why) for kind in TABLE.kinds for case in kind.accepts]
"""Each `(kind, string, why)` the table lists under `accepts`."""
REFUSED: Final = [(kind.schema_, case.id, case.why) for kind in TABLE.kinds for case in kind.refuses]
"""Each `(kind, string, why)` the table lists under `refuses`."""


def test_every_kind_the_table_names_is_held() -> None:
    assert {kind.schema_ for kind in TABLE.kinds} == set(KINDS)


@pytest.mark.parametrize(("name", "string", "why"), ACCEPTED)
def test_a_kind_accepts(name: str, string: str, why: str) -> None:
    kind = KINDS[name]
    made = kind(string)
    assert made == string, why
    assert type(made) is kind
    assert type(kind.parse(string)) is kind
    assert type(TypeAdapter(kind).validate_python(string)) is kind
    assert type(TypeAdapter(kind).validate_json(TypeAdapter(str).dump_json(string))) is kind


@pytest.mark.parametrize(("name", "string", "why"), REFUSED)
def test_a_kind_refuses(name: str, string: str, why: str) -> None:
    kind = KINDS[name]
    with pytest.raises(InvalidIdentifier) as refused:
        kind(string)
    assert refused.value.kind == name, why
    assert refused.value.value == string
    assert kind.parse(string) is None
    with pytest.raises(ValidationError):
        TypeAdapter(kind).validate_python(string)
    with pytest.raises(ValidationError):
        TypeAdapter(kind).validate_json(TypeAdapter(str).dump_json(string))


def test_one_kind_is_not_another_at_run_time() -> None:
    # A type checker already refuses to ask whether a `ResourceId` is an
    # `AnnotationId`; this asks it of values whose kind it cannot see.
    made: list[str] = [ResourceId("an-id"), AnnotationId("an-id"), JobId("an-id"), UserId("did:web:kb.example:users:a")]
    for value in made:
        assert [name for name, kind in KINDS.items() if isinstance(value, kind)] == [type(value).__name__]


def test_an_id_reads_as_the_text_it_is() -> None:
    assert f"/resources/{ResourceId('res-1')}" == "/resources/res-1"
    assert TypeAdapter(ResourceId).dump_json(ResourceId("res-1")) == b'"res-1"'


# The white space the spec's `\s` names is ECMA-262's, every code point of it; the code points beside it are none.
_ECMA_WHITE_SPACE = [
    *range(0x09, 0x0E),
    0x20,
    0xA0,
    0x1680,
    *range(0x2000, 0x200B),
    0x2028,
    0x2029,
    0x202F,
    0x205F,
    0x3000,
    0xFEFF,
]


@pytest.mark.parametrize("point", _ECMA_WHITE_SPACE)
def test_a_user_id_holds_no_white_space_as_ecma_262_reads_it(point: int) -> None:
    assert UserId.parse(f"did:web:a{chr(point)}b") is None


@pytest.mark.parametrize("point", [0x1C, 0x1F, 0x85, 0x180E, 0x200B])
def test_a_user_id_holds_what_ecma_262_reads_as_no_white_space(point: int) -> None:
    assert UserId.parse(f"did:web:a{chr(point)}b") == f"did:web:a{chr(point)}b"
