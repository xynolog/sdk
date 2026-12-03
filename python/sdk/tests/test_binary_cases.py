"""The text a `Binary` is held as in JSON, held to `protocol/specs/src/json/binary-cases.json`.

Each case's text is the data of a `ResourceRepresentation` read as the SDK
reads one: a case with bytes is read as them, and one without is refused,
its data malformed. Each case's bytes are written as its text.
"""

import json
from typing import Final

import pytest
from pydantic import BaseModel
from spec import SPEC

from xynolog.model import json_text, written
from xynolog.required import read_as
from xynolog.types import Fault, ResourceRepresentation


class Case(BaseModel, frozen=True, extra="forbid"):
    why: str
    text: str
    bytes: str | None


class Table(BaseModel, frozen=True):
    cases: list[Case]


TABLE: Final = Table.model_validate_json((SPEC / "json/binary-cases.json").read_bytes())


def test_the_runner_found_the_table_s_cases() -> None:
    assert TABLE.cases


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_text_is_read_as_the_bytes_its_case_states_or_refused(case: Case) -> None:
    text = json.dumps({"data": case.text, "contentType": "application/octet-stream"})
    read = read_as(ResourceRepresentation, text, ResourceRepresentation.model_validate)
    if case.bytes is None:
        assert read == Fault(member="data", reason="malformed"), case.why
    else:
        assert isinstance(read, ResourceRepresentation), case.why
        assert read.data == bytes.fromhex(case.bytes), case.why


@pytest.mark.parametrize("case", [case for case in TABLE.cases if case.bytes is not None], ids=lambda case: case.why)
def test_bytes_are_written_as_the_text_their_case_states(case: Case) -> None:
    assert case.bytes is not None
    representation = ResourceRepresentation(data=bytes.fromhex(case.bytes), content_type="application/octet-stream")
    assert json.loads(json_text(written(representation)))["data"] == case.text, case.why
