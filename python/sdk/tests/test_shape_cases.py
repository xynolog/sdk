"""Reading a value as a schema, held to `protocol/specs/src/client/shape-cases.json`: the table every SDK's reading of a value runs.

Each case's value is held to the schema it names, from the value itself, and
its first fault is the one the case states, or none.
"""

from typing import Final, Literal

import pytest
from pydantic import BaseModel, Field, JsonValue
from spec import SPEC, read, strings

from xynolog import types
from xynolog.error_codes import CODE_VOCABULARIES
from xynolog.required import fault_of
from xynolog.types import Fault, FrameRefusalReason


class Accepted(BaseModel, frozen=True, extra="forbid"):
    """A value that is read."""

    why: str
    schema_name: str = Field(alias="schema")
    value: JsonValue


class Refused(BaseModel, frozen=True, extra="forbid"):
    """A value that is refused, for its first fault."""

    why: str
    schema_name: str = Field(alias="schema")
    value: JsonValue
    refused: Literal[True]
    member: str
    reason: FrameRefusalReason


class Table(BaseModel, frozen=True):
    cases: list[Accepted | Refused]


TABLE: Final = Table.model_validate_json((SPEC / "client/shape-cases.json").read_bytes())


def test_the_runner_found_the_table_s_cases() -> None:
    assert TABLE.cases


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_value_s_first_fault_is_what_the_table_says(case: Accepted | Refused) -> None:
    declared: object = getattr(types, case.schema_name)
    fault = Fault(member=case.member, reason=case.reason) if isinstance(case, Refused) else None
    assert fault_of(declared, case.value) == fault, case.why


def coded_members(schema_name: str) -> dict[str, list[str]]:
    """What the schema `schema_name` states is a code (`x-xynolog-codes`).

    Each vocabulary it names, by its member, empty for the value itself.
    """
    (file,) = SPEC.rglob(f"{schema_name}.json")
    schema = read(file)
    properties = schema.get("properties", {})
    assert isinstance(properties, dict), f"{schema_name}'s properties are not an object"
    stated: dict[str, JsonValue] = {"": schema, **properties}
    return {
        member: strings(held["x-xynolog-codes"], f"{schema_name}'s x-xynolog-codes")
        for member, held in stated.items()
        if isinstance(held, dict) and "x-xynolog-codes" in held
    }


def test_a_text_a_schema_states_is_a_code_is_one_of_its_vocabularies_codes() -> None:
    held = 0
    for case in TABLE.cases:
        for member, names in coded_members(case.schema_name).items():
            at = case.value.get(member) if member and isinstance(case.value, dict) else case.value
            if not isinstance(at, str):
                continue
            held += 1
            is_code = any(at in CODE_VOCABULARIES[name] for name in names)
            refused = isinstance(case, Refused) and case.member == member
            assert is_code != refused, f"{case.why}: {at!r} is a code of {names}: {is_code}"
    assert held, "no case's schema states x-xynolog-codes"
