"""The id of an annotation a builder makes, held to `protocol/specs/src/annotations/id-cases.json`: the table every SDK's id runs."""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import AnnotationsIdCasesCasesItem, AnnotationsIdCasesDerived, AnnotationsIdCasesRefused

from xynolog._annotation_id import annotation_id_for
from xynolog.identifiers import ResourceId

TABLE: Final = xynolog_protocol_data.annotations_id_cases(PROTOCOL)

PAST: Final = "past 2\\^53"


def test_the_runner_found_the_table_s_cases_and_none_states_a_body_that_is_null() -> None:
    # What a case's body is, as JSON. No case states a body that is `null`: one that states none has none.
    assert len(TABLE.cases) >= 30
    assert {type(case) for case in TABLE.cases} == {AnnotationsIdCasesDerived, AnnotationsIdCasesRefused}
    assert [case.why for case in TABLE.cases if "body" in case.model_fields_set and case.body is None] == []


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_an_annotation_s_id_is_what_the_table_says(case: AnnotationsIdCasesCasesItem) -> None:
    match case:
        case AnnotationsIdCasesDerived():
            assert annotation_id_for(ResourceId(case.resource_id), case.motivation, case.anchor, case.body) == case.id, case.why
        case AnnotationsIdCasesRefused():
            with pytest.raises(ValueError, match=PAST):
                annotation_id_for(ResourceId(case.resource_id), case.motivation, case.anchor, case.body)


def test_a_whole_number_is_its_digits_however_python_holds_it() -> None:
    # JSON has one kind of number and Python two: seven is written 7 whether a body holds it as 7 or as 7.0.
    whole = annotation_id_for(ResourceId("res-1"), "commenting", "0:1:a", {"type": "TextualBody", "value": "seven", "Value": 7})
    held_as_a_float = annotation_id_for(ResourceId("res-1"), "commenting", "0:1:a", {"type": "TextualBody", "value": "seven", "Value": 7.0})
    assert held_as_a_float == whole
    greatest = annotation_id_for(ResourceId("res-1"), "commenting", "0:1:a", {"type": "TextualBody", "value": "seven", "Value": 2**53})
    greatest_as_a_float = annotation_id_for(
        ResourceId("res-1"), "commenting", "0:1:a", {"type": "TextualBody", "value": "seven", "Value": 2.0**53}
    )
    assert greatest_as_a_float == greatest


@pytest.mark.parametrize("number", [2**53 + 1, -(2**53) - 1, 2**63, 9007199254740994.0, -9007199254740994.0, 1e21])
def test_a_whole_number_past_2_53_a_caller_gives_is_refused_as_an_int_or_a_float(number: float) -> None:
    with pytest.raises(ValueError, match=PAST):
        annotation_id_for(ResourceId("res-1"), "commenting", "0:1:a", {"type": "TextualBody", "value": "seven", "n": [number]})


def test_a_number_that_is_not_whole_has_no_form_the_rule_states_and_is_refused() -> None:
    with pytest.raises(ValueError, match="whole"):
        annotation_id_for(ResourceId("res-1"), "commenting", "0:1:a", {"type": "TextualBody", "value": "half", "Value": 0.5})
