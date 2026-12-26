"""The readers of a resource, held to `protocol/specs/src/resources/reader-cases.json`: the table every SDK's readers run."""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import ResourcesReaderCasesRead, ResourcesReaderCasesRefused

from xynolog.model import written
from xynolog.required import fault_of
from xynolog.resources import primary_media_type, primary_representation, resource_entity_types
from xynolog.types import Fault, Representation, ResourceDescriptor

TABLE: Final = xynolog_protocol_data.resources_reader_cases(PROTOCOL)
READ: Final = [case for case in TABLE.cases if isinstance(case, ResourcesReaderCasesRead)]
REFUSED: Final = [case for case in TABLE.cases if isinstance(case, ResourcesReaderCasesRefused)]


def test_the_table_has_a_resource_of_each_shape() -> None:
    # What the cases must tell apart: one representation from a list of them, the display from the others
    # wherever it is listed, a resource with none, and a resource that states entity types from one that states none.
    stated = [ResourceDescriptor.model_validate(case.resource).representations for case in READ]
    roles = [[representation.rel for representation in listed] for listed in stated if isinstance(listed, list)]
    alone = [one.rel for one in stated if isinstance(one, Representation)]
    assert "display" in alone
    assert any(rel != "display" for rel in alone)
    assert any("display" in listed and listed[0] != "display" for listed in roles)
    assert any(listed and "display" not in listed for listed in roles)
    assert [] in roles
    assert any(case.entity_types for case in READ)
    assert any(not case.entity_types for case in READ)
    assert any(case.reason == "lacks" for case in REFUSED)
    assert any(case.reason == "malformed" for case in REFUSED)


@pytest.mark.parametrize("case", READ, ids=lambda case: case.why)
def test_every_reader_gives_what_the_table_says(case: ResourcesReaderCasesRead) -> None:
    resource = ResourceDescriptor.model_validate(case.resource)
    found = primary_representation(resource)
    assert (None if found is None else written(found)) == case.primary_representation
    assert primary_media_type(resource) == case.primary_media_type
    assert resource_entity_types(resource) == case.entity_types


@pytest.mark.parametrize("case", REFUSED, ids=lambda case: case.why)
def test_a_resource_the_schema_does_not_allow_is_refused_for_the_fault_the_table_states(case: ResourcesReaderCasesRefused) -> None:
    assert fault_of(ResourceDescriptor, case.resource) == Fault(member=case.member, reason=case.reason)


@pytest.mark.parametrize("case", READ, ids=lambda case: case.why)
def test_a_resource_the_schema_allows_has_no_fault(case: ResourcesReaderCasesRead) -> None:
    assert fault_of(ResourceDescriptor, case.resource) is None
