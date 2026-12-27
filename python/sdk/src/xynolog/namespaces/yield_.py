"""Yield: creating resources, by upload, by a generation delegated as a job, and by cloning, and adding files to them.

And a conversation's turns, each with its message, and the texts a model is
given beside one.
"""

from collections.abc import Sequence
from typing import Final, final

from xynolog._instrument import carried
from xynolog.channels import YIELD_CLONE
from xynolog.identifiers import ConversationId, ResourceId, RunId, TurnId
from xynolog.media_types import clone_format
from xynolog.model import Empty, stated
from xynolog.namespaces.follow import Delegation, follow
from xynolog.namespaces.links import Links
from xynolog.operations import YIELD_ADD_TURN, YIELD_CLONE_RESOURCE_REQUESTED, YIELD_CLONE_TOKEN_REQUESTED
from xynolog.resources import primary_media_type
from xynolog.timing import GENERATION_STALL_ASSUMED_TOKENS_COUNT, GENERATION_STALL_FLOOR_MS, GENERATION_STALL_PER_TOKEN_MS
from xynolog.transport import ContentTransport, Upload, byte_source_of
from xynolog.types import (
    AddRepresentationResponse,
    AnchoredTextJobParams,
    CloneResourceWithTokenResponse,
    CreateFromTokenOptions,
    CreateResourceResponse,
    GenerationJobParams,
    Instrument,
    PutAnchoredTextRequest,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    ResourceDescriptor,
    YieldAddTurnCommand,
    YieldCloneResourceRequest,
    YieldCloneTokenRequest,
    YieldJobCompleteCommand,
    YieldJobCreateCommand,
)

__all__ = ["YieldNamespace", "generation_stall_deadline_ms"]


def generation_stall_deadline_ms(max_tokens: int | None) -> int:
    """How long a followed generation may run and say nothing before its follower gives up on it.

    A floor, and a wait that grows with the length asked for: a generation
    says nothing while its model writes, so the silence it is allowed depends
    on how much it was asked to write.
    """
    tokens = GENERATION_STALL_ASSUMED_TOKENS_COUNT if max_tokens is None else max(max_tokens, 0)
    return max(GENERATION_STALL_FLOOR_MS, round(GENERATION_STALL_PER_TOKEN_MS * tokens))


@final
class YieldNamespace:
    """See the module's documentation."""

    def __init__(self, links: Links, content: ContentTransport) -> None:
        self._links: Final = links
        self._content: Final = content

    def resource(self, data: PutBinaryRequest) -> Upload[CreateResourceResponse]:
        """Upload bytes as a new resource: the upload's progress, and the resource created."""
        return self._content.put_binary(data)

    def representation(self, resource_id: ResourceId, data: PutRepresentationRequest) -> Upload[AddRepresentationResponse]:
        """Upload one more file of a resource: the upload's progress, and the representation as the resource holds it."""
        return self._content.put_representation(resource_id, data)

    def anchored_text(self, resource_id: ResourceId, data: PutAnchoredTextRequest) -> Upload[AddRepresentationResponse]:
        """Upload a resource's anchored text: the upload's progress, and the representation as the resource holds it.

        It names the bytes it was read from, the display's, which have one
        text at most: one in place of another names the one it `replaces`, and
        is refused as `conflict` where that is not the one they have. A text
        for a content the display has no longer is recorded beside that
        content.
        """
        return self._content.put_anchored_text(resource_id, data)

    def message(self, conversation_id: ConversationId, turn_id: TurnId, data: PutMessageRequest) -> Upload[CreateResourceResponse]:
        """Upload a message and add it to a conversation as the turn `turn_id`: the upload's progress, and the resource the message is.

        The caller makes the turn's id, and the conversation's before its
        first turn. An upload sent again under them is the same turn.
        """
        return self._content.put_message(conversation_id, turn_id, data)

    async def turn(
        self,
        conversation_id: ConversationId,
        turn_id: TurnId,
        resource_id: ResourceId,
        prior_turn_id: TurnId | None = None,
        run_id: RunId | None = None,
        instrument: Sequence[Instrument] | None = None,
    ) -> None:
        """Add a resource the knowledge base has to a conversation as a turn: the resource is the turn's message."""
        await self._links.request(
            YIELD_ADD_TURN,
            YieldAddTurnCommand(
                conversation_id=conversation_id,
                turn_id=turn_id,
                resource_id=resource_id,
                prior_turn_id=prior_turn_id,
                run_id=run_id,
                instrument=carried(instrument),
            ),
        )

    def given_text(self, data: PutGivenTextRequest) -> Upload[CreateResourceResponse]:
        """Upload a text a model is given beside a conversation, its instructions or the definitions of its tools.

        The upload's progress, and the resource that holds the text, which
        `conversation.start_run` takes.
        """
        return self._content.put_given_text(data)

    def delegate(self, params: GenerationJobParams, stall_deadline_ms: int | None = None) -> Delegation[YieldJobCompleteCommand]:
        """Delegate the making of a resource from a gathered context, as a `yield` job: its progress and its completion.

        The context's focus says what the job is about, so the job names no
        resource. An option of `params` given as `None` is an option not
        given. A follower that hears nothing of a job that runs for
        `stall_deadline_ms`, or for
        `generation_stall_deadline_ms(params.max_tokens)` when none is
        stated, asks for that job to be cancelled and ends as stalled. The
        time a job waits for a worker is not counted.
        """
        within = generation_stall_deadline_ms(params.max_tokens) if stall_deadline_ms is None else stall_deadline_ms
        create = YieldJobCreateCommand(job_type="yield", params=stated(params))
        return follow(self._links, create, YieldJobCompleteCommand, stall_ms=within)

    def delegate_anchored_text(self, resource_id: ResourceId, params: AnchoredTextJobParams) -> Delegation[YieldJobCompleteCommand]:
        """Delegate the reading of a resource's anchored text from its bytes, as a `yield` job: its progress and its completion.

        The job names its resource, for it has no context that would. An
        option of `params` given as `None` is an option not given. It has no
        stall deadline: a worker reads a long scan in silence, and gives up by
        itself.
        """
        create = YieldJobCreateCommand(job_type="yield", resource_id=resource_id, params=stated(params))
        return follow(self._links, create, YieldJobCompleteCommand, stall_ms=None)

    async def clone_token(self, resource_id: ResourceId) -> CloneResourceWithTokenResponse:
        """A token another resource can be created from: a clone of this one."""
        return (await self._links.request(YIELD_CLONE_TOKEN_REQUESTED, YieldCloneTokenRequest(resource_id=resource_id))).response

    async def from_token(self, token: str) -> ResourceDescriptor:
        """The resource a clone token was made from."""
        answer = await self._links.request(YIELD_CLONE_RESOURCE_REQUESTED, YieldCloneResourceRequest(token=token))
        return answer.response.source_resource

    async def create_from_token(self, options: CreateFromTokenOptions) -> CreateResourceResponse:
        """Create a resource as a clone of the one `options.token` was made from.

        The source is read first. The clone's content then goes by the upload
        path to `options.storage_uri`, in the format its source's allows
        (`xynolog.media_types.clone_format`). `options.archive_original`
        archives the source once the clone exists, and `options.instrument`
        says what the clone was made with.
        """
        source = await self.from_token(options.token)
        format_ = clone_format(primary_media_type(source))
        return await self._content.put_binary(
            PutBinaryRequest(
                name=options.name,
                file=byte_source_of(options.content.encode()),
                format=format_.media_type,
                storage_uri=options.storage_uri,
                instrument=options.instrument,
                clone_token=options.token,
                archive_original=options.archive_original,
            )
        )

    def clone(self) -> None:
        """Signal: a clone of the open resource is wanted."""
        self._links.signal(YIELD_CLONE, Empty())
