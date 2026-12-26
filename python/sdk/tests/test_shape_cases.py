"""Reading a value as a schema, held to `protocol/specs/src/client/shape-cases.json`: the table every SDK's reading of a value runs.

Each case's value is held to the schema it names, from the value itself, and
its first fault is the one the case states, or none.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from json_values import strings
from pydantic import JsonValue
from xynolog_protocol_data import ClientShapeCasesCasesItem, ClientShapeCasesShapeRefused

from xynolog import types
from xynolog.error_codes import CODE_VOCABULARIES
from xynolog.required import fault_of
from xynolog.types import Fault

TABLE: Final = xynolog_protocol_data.client_shape_cases(PROTOCOL)


def test_the_runner_found_the_table_s_cases() -> None:
    assert TABLE.cases


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_value_s_first_fault_is_what_the_table_says(case: ClientShapeCasesCasesItem) -> None:
    declared: object = getattr(types, case.schema_)
    fault = Fault(member=case.member, reason=case.reason) if isinstance(case, ClientShapeCasesShapeRefused) else None
    assert fault_of(declared, case.value) == fault, case.why


def coded_members(schema_name: str) -> dict[str, list[str]]:
    """What the schema `schema_name` states is a code (`x-xynolog-codes`).

    Each vocabulary it names, by its member, empty for the value itself.
    """
    (schema_id,) = [schema_id for schema_id in xynolog_protocol_data.SCHEMA_IDS if schema_id.endswith(f"/{schema_name}.json")]
    schema = xynolog_protocol_data.schema(PROTOCOL, schema_id)
    assert isinstance(schema, dict), f"{schema_name} is no object"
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
        for member, names in coded_members(case.schema_).items():
            at = case.value.get(member) if member and isinstance(case.value, dict) else case.value
            if not isinstance(at, str):
                continue
            held += 1
            is_code = any(at in CODE_VOCABULARIES[name] for name in names)
            refused = isinstance(case, ClientShapeCasesShapeRefused) and case.member == member
            assert is_code != refused, f"{case.why}: {at!r} is a code of {names}: {is_code}"
    assert held, "no case's schema states x-xynolog-codes"
