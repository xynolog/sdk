"""Mark: annotations, a resource's own metadata, a conversation's name, and the annotating of a resource delegated as a job.

Each write is confirmed: it resolves when the knowledge base says it is
recorded, and fails with the failure it answered. What changed then arrives
on the `browse` queries. A write's `instrument` is what it was done with, by
its caller's own word, which is recorded with it.
"""

from collections.abc import Sequence
from typing import Final, final

from xynolog._instrument import carried
from xynolog.channels import MARK_DELETE_ERROR, MARK_REQUESTED, MARK_SUBMIT
from xynolog.identifiers import AnnotationId, ConversationId, ResourceId, UserId
from xynolog.model import stated
from xynolog.namespaces.follow import Delegation, follow
from xynolog.namespaces.links import Links
from xynolog.operations import (
    MARK_ARCHIVE,
    MARK_CREATE_REQUEST,
    MARK_DELETE,
    MARK_NAME_CONVERSATION,
    MARK_UNARCHIVE,
    MARK_UPDATE_ENTITY_TYPES,
)
from xynolog.types import (
    AnnotationSelector,
    CreateAnnotationRequest,
    Instrument,
    MarkAnnotationRequest,
    MarkArchiveCommand,
    MarkCreateOkResponse,
    MarkCreateRequest,
    MarkDeleteCommand,
    MarkJobDescription,
    MarkJobParams,
    MarkNameConversationCommand,
    MarkRequestedEvent,
    MarkSubmitEvent,
    MarkUnarchiveCommand,
    MarkUpdateEntityTypesCommand,
    Motivation,
    ResourceErrorEvent,
)

__all__ = ["MarkNamespace"]


@final
class MarkNamespace:
    """See the module's documentation."""

    def __init__(self, links: Links) -> None:
        self._links: Final = links

    async def annotation(self, input: MarkAnnotationRequest, instrument: Sequence[Instrument] | None = None) -> MarkCreateOkResponse:
        """Create an annotation on the resource its target names.

        `instrument` is said beside the annotation, never in it, and so is the job it is for, where it is for one.
        """
        created = await self._links.request(
            MARK_CREATE_REQUEST,
            MarkCreateRequest(
                resource_id=input.target.source,
                request=stated(CreateAnnotationRequest(motivation=input.motivation, target=input.target, body=input.body)),
                instrument=carried(instrument),
                job_id=input.job_id,
                attempt=input.attempt,
            ),
        )
        return created.response

    async def delete(self, resource_id: ResourceId, annotation_id: AnnotationId, instrument: Sequence[Instrument] | None = None) -> None:
        """Delete an annotation."""
        await self._links.request(
            MARK_DELETE, MarkDeleteCommand(annotation_id=annotation_id, resource_id=resource_id, instrument=carried(instrument))
        )

    async def archive(self, resource_id: ResourceId, instrument: Sequence[Instrument] | None = None) -> None:
        """Archive a resource."""
        await self._links.request(MARK_ARCHIVE, MarkArchiveCommand(resource_id=resource_id, instrument=carried(instrument)))

    async def unarchive(self, resource_id: ResourceId, instrument: Sequence[Instrument] | None = None) -> None:
        """Bring an archived resource back."""
        await self._links.request(MARK_UNARCHIVE, MarkUnarchiveCommand(resource_id=resource_id, instrument=carried(instrument)))

    async def update_entity_types(
        self, resource_id: ResourceId, current: Sequence[str], updated: Sequence[str], instrument: Sequence[Instrument] | None = None
    ) -> None:
        """Replace a resource's own entity types: `current` is what it has now, `updated` the whole set it is to have."""
        await self._links.request(
            MARK_UPDATE_ENTITY_TYPES,
            MarkUpdateEntityTypesCommand(
                resource_id=resource_id,
                current_entity_types=list(current),
                updated_entity_types=list(updated),
                instrument=carried(instrument),
            ),
        )

    async def name_conversation(self, conversation_id: ConversationId, name: str, instrument: Sequence[Instrument] | None = None) -> None:
        """Name a conversation: `name` is its title from now on. The last name given it is its name."""
        await self._links.request(
            MARK_NAME_CONVERSATION,
            MarkNameConversationCommand(conversation_id=conversation_id, name=name, instrument=carried(instrument)),
        )

    def delegate(self, resource_id: ResourceId, params: MarkJobParams, asked_of: UserId | None = None) -> Delegation:
        """Delegate the annotating of a resource, as a `mark` job: the job at each change of it, until it is complete.

        `params` is the job's parameters, one shape for each motivation, and
        its `motivation` says which. An option of it given as `None` is an
        option not given. `asked_of` is whom it is asked of, by their DID; left
        out, it is anybody's.
        """
        return follow(self._links, MarkJobDescription(job_type="mark", resource_id=resource_id, params=stated(params)), asked_of)

    def request(self, source: ResourceId, selector: AnnotationSelector, motivation: Motivation) -> None:
        """Signal: a new annotation is wanted on `source`."""
        self._links.signal(MARK_REQUESTED, MarkRequestedEvent(source=source, selector=selector, motivation=motivation))

    def submit(self, input: MarkSubmitEvent) -> None:
        """Signal: submit the annotation that is pending."""
        self._links.signal(MARK_SUBMIT, input)

    def report_delete_error(self, input: ResourceErrorEvent) -> None:
        """Signal: a delete failed where nothing could show it. Said by whoever awaited `delete`, which knows the resource."""
        self._links.signal(MARK_DELETE_ERROR, input)
