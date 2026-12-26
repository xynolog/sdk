"""Gather: assembling the context a model is given, and what refers to a resource."""

from collections.abc import Sequence
from typing import Final, final

from xynolog._option_defaults import (
    GATHER_RESOURCE_DEPTH,
    GATHER_RESOURCE_INCLUDE_CONTENT,
    GATHER_RESOURCE_INCLUDE_SUMMARY,
    GATHER_RESOURCE_MAX_RESOURCES,
)
from xynolog.cached import Cached, Keyed, itself
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.model import stated
from xynolog.namespaces.links import Links
from xynolog.namespaces.live import Live
from xynolog.operations import GATHER_REQUESTED, GATHER_RESOURCE_REQUESTED
from xynolog.running import Running
from xynolog.types import (
    GatherAnnotationComplete,
    GatherAnnotationOptions,
    GatherAnnotationRequest,
    GatheredContext,
    GatherReferencedByRequest,
    GatherResourceRequest,
    GatherResourceRequestOptions,
    GetReferencedByResponse,
    Motivation,
)

__all__ = ["GatherNamespace"]


@final
class GatherNamespace:
    """See the module's documentation."""

    def __init__(self, links: Links, live: Live) -> None:
        self._links: Final = links
        self._live: Final = live

    def annotation(
        self,
        resource_id: ResourceId,
        annotation_id: AnnotationId,
        *,
        include_source_context: bool | None = None,
        include_target_context: bool | None = None,
        context_window: int | None = None,
    ) -> Running[GatherAnnotationComplete]:
        """The context around one annotation, taking `context_window` characters of its source.

        The window, the source's context and the target's are each as stated,
        and as the gatherer decides when not. Options none of which is stated
        are not sent.
        """
        options = stated(
            GatherAnnotationOptions(
                context_window=context_window,
                include_source_context=include_source_context,
                include_target_context=include_target_context,
            )
        )
        request = GatherAnnotationRequest(
            annotation_id=annotation_id, resource_id=resource_id, options=options if options.model_fields_set else None
        )
        return Running(lambda _: self._links.run(self._links.request(GATHER_REQUESTED, request)))

    async def resource(
        self,
        resource_id: ResourceId,
        *,
        depth: int | None = None,
        max_resources: int | None = None,
        include_content: bool | None = None,
        include_summary: bool | None = None,
        exclude_entity_types: Sequence[str] | None = None,
    ) -> GatheredContext:
        """The context around a whole resource.

        An option left out is its default of `_option_defaults`. `depth` is
        how many links out from the
        resource the graph reaches, 1 to 3, nearest first: what a resource
        links to and what cites it are both followed. An empty exclusion
        excludes nothing, and is not sent.
        """
        options = GatherResourceRequestOptions(
            depth=GATHER_RESOURCE_DEPTH if depth is None else depth,
            max_resources=GATHER_RESOURCE_MAX_RESOURCES if max_resources is None else max_resources,
            include_content=GATHER_RESOURCE_INCLUDE_CONTENT if include_content is None else include_content,
            include_summary=GATHER_RESOURCE_INCLUDE_SUMMARY if include_summary is None else include_summary,
            exclude_entity_types=list(exclude_entity_types) if exclude_entity_types else None,
        )
        gathered = await self._links.request(
            GATHER_RESOURCE_REQUESTED, GatherResourceRequest(resource_id=resource_id, options=stated(options))
        )
        return gathered.response

    def referenced_by(
        self,
        resource_id: ResourceId,
        *,
        motivation: Motivation | None = None,
        offset: int | None = None,
        limit: int | None = None,
    ) -> Cached[GetReferencedByResponse]:
        """A page of what refers to a resource, annotations elsewhere and conversations, as stated: the Librarian's own page when none is.

        Given a `motivation`, only the annotations of it are answered.
        `offset` of them are passed over before the page begins. The answer's
        `total` counts them all. Watching it holds the resource's scope.
        """
        return self._live.query(
            Keyed(
                self._live.referenced_by,
                GatherReferencedByRequest(resource_id=resource_id, motivation=motivation, offset=offset, limit=limit),
                itself,
                scope=(self._links.transport, resource_id),
            )
        )
