"""The views of a knowledge graph's main resource, held to the `cases` of `protocol/specs/src/librarian/derive-views-cases.json`.

Each case's views are compared as the table writes them, so a member the table
states that `KnowledgeGraphViews` lacks fails the case.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import LibrarianDeriveViewsCasesCasesItem

from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.knowledge_graph_views import derive_views
from xynolog.types import KnowledgeGraph

TABLE: Final = xynolog_protocol_data.librarian_derive_views_cases(PROTOCOL)


def test_the_runner_found_the_table_s_cases_read_with_a_focal_annotation_and_without() -> None:
    assert len(TABLE.cases) >= 24
    assert any(case.annotation is not None for case in TABLE.cases)
    assert any(case.annotation is None for case in TABLE.cases)


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_the_views_are_read_off_the_graph_as_the_table_says(case: LibrarianDeriveViewsCasesCasesItem) -> None:
    graph = KnowledgeGraph.model_validate(case.graph)
    annotation = None if case.annotation is None else AnnotationId(case.annotation)
    views = derive_views(graph, ResourceId(case.resource), annotation)
    assert views.model_dump(mode="json") == case.views.model_dump(mode="json"), case.why
