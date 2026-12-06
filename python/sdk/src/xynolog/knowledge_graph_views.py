"""The flat views of a knowledge graph's main resource, derived from the graph.

A pure function over `xynolog.types.KnowledgeGraph`: what the main resource is
connected to, what cites it, and the entity types the other annotations on it
carry. `protocol/specs/src/librarian/derive-views-cases.json` holds it to the
derivation the Librarian runs, for this and for every other SDK.

The derivation is structural: it reads an edge's ends and its kind, never what
its relationship is named beyond that. A citation is its linking annotation,
placed on the citing resource by an `annotation-of` edge and pointed at the
main resource by a `cites` edge. Every other edge out of the main resource is
a connection.
"""

from typing import Annotated, final

from pydantic import Field

from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.model import WireModel
from xynolog.types import KnowledgeGraph, KnowledgeGraphNodesItem

__all__ = ["GraphCiter", "GraphConnection", "GraphViews", "derive_views"]


@final
class GraphConnection(WireModel, frozen=True):
    """An edge out of the main resource that is no citation.

    Its target is named by its node's label, or by its id where the graph has
    no node for it.
    """

    resource_id: Annotated[str, Field(alias="resourceId")]
    resource_name: Annotated[str, Field(alias="resourceName")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    bidirectional: bool


@final
class GraphCiter(WireModel, frozen=True):
    """A resource that cites the main resource, named by its node's label, or by its id where the graph has no node for it."""

    resource_id: Annotated[str, Field(alias="resourceId")]
    resource_name: Annotated[str, Field(alias="resourceName")]


@final
class GraphViews(WireModel, frozen=True):
    """The views read off a knowledge graph for its main resource.

    `connections` are in the order of their edges, `cited_by` in the order of
    each citing resource's first citation, and `sibling_entity_types` each
    once, in the order the nodes first state it.
    """

    connections: list[GraphConnection]
    cited_by: Annotated[list[GraphCiter], Field(alias="citedBy")]
    cited_by_count: Annotated[int, Field(alias="citedByCount")]
    sibling_entity_types: Annotated[list[str], Field(alias="siblingEntityTypes")]


def derive_views(graph: KnowledgeGraph, resource: ResourceId, annotation: AnnotationId | None = None) -> GraphViews:
    """The views of `graph` for its main resource `resource`, read for the focal `annotation` where there is one."""
    node_by_id: dict[str, KnowledgeGraphNodesItem] = {node.id: node for node in graph.nodes}
    # Read over every edge before either view: a `cites` edge may come before the
    # `annotation-of` edge that places its annotation.
    annotation_of = {edge.source: edge.target for edge in graph.edges if edge.type == "annotation-of"}

    connections: list[GraphConnection] = []
    cited_by: dict[str, GraphCiter] = {}
    for edge in graph.edges:
        citing = annotation_of.get(edge.source) if edge.type == "cites" and edge.target == resource else None
        if citing is not None:
            if citing in cited_by:
                continue
            citer = node_by_id.get(citing)
            cited_by[citing] = GraphCiter(resource_id=citing, resource_name=citing if citer is None else citer.label)
        elif edge.source == resource:
            target = node_by_id.get(edge.target)
            connections.append(
                GraphConnection(
                    resource_id=edge.target,
                    resource_name=edge.target if target is None else target.label,
                    entity_types=[] if target is None or target.entity_types is None else target.entity_types,
                    bidirectional=edge.bidirectional is True,
                )
            )

    sibling_entity_types: dict[str, None] = {}
    for node in graph.nodes:
        if node.type == "annotation" and node.id != annotation and annotation_of.get(node.id) == resource and node.entity_types is not None:
            for entity_type in node.entity_types:
                sibling_entity_types[entity_type] = None

    return GraphViews(
        connections=connections,
        cited_by=list(cited_by.values()),
        cited_by_count=len(cited_by),
        sibling_entity_types=list(sibling_entity_types),
    )
