"""The views of a knowledge graph's main resource, held to the `cases` of `protocol/specs/src/librarian/derive-views-cases.json`.

Each case's views are compared as the table writes them, so a member the table
states that `KnowledgeGraphViews` lacks fails the case.
"""

from typing import Final

import pytest
from pydantic import BaseModel
from spec import SPEC, JsonObject

from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.knowledge_graph_views import derive_views
from xynolog.types import KnowledgeGraph


class Case(BaseModel, frozen=True, extra="forbid"):
    why: str
    graph: KnowledgeGraph
    resource: ResourceId
    annotation: AnnotationId | None = None
    views: JsonObject


class Table(BaseModel, frozen=True):
    cases: list[Case]


TABLE: Final = Table.model_validate_json((SPEC / "librarian/derive-views-cases.json").read_bytes())


def test_the_runner_found_the_table_s_cases_read_with_a_focal_annotation_and_without() -> None:
    assert len(TABLE.cases) >= 24
    assert any(case.annotation is not None for case in TABLE.cases)
    assert any(case.annotation is None for case in TABLE.cases)


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_the_views_are_read_off_the_graph_as_the_table_says(case: Case) -> None:
    assert derive_views(case.graph, case.resource, case.annotation).model_dump(mode="json") == case.views, case.why
