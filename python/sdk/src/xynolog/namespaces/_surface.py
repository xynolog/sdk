# Generated from protocol/specs/src/client/surface.json; do not edit.
# Regenerate: make generate (codegen/lib/surface/python_namespaces.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The client's namespaces as client/surface.json states them: each a protocol its class conforms to."""

from __future__ import annotations

import builtins

from collections.abc import Sequence

from typing import TYPE_CHECKING, Protocol

if TYPE_CHECKING:
    from xynolog.bus import Typed
    from xynolog.cached import Cached
    from xynolog.claims import Claims, Worker
    from xynolog.namespaces.follow import Delegation
    from xynolog.running import Running
    from xynolog.transport import Upload
    from xynolog.identifiers import AnnotationId, CallId, ConversationId, JobId, ResourceId, RunId, TurnId, UserId
    from xynolog.types import (
        AddRepresentationResponse,
        Agent,
        AnchorRect,
        AnchoredTextAnswer,
        AnchoredTextJobParams,
        Annotation,
        AnnotationSelector,
        AttributedEvent,
        BindBodyOperation,
        BindInitiateCommand,
        BrowseDirectoryRequestSort,
        BrowseDirectoryResultResponse,
        CloneResourceWithTokenResponse,
        Conversation,
        ConversationRunDetail,
        CreateFromTokenOptions,
        CreateResourceResponse,
        EnginesWithLimits,
        GatherAnnotationComplete,
        GatheredContext,
        GenerationJobParams,
        GetAnnotationHistoryResponse,
        GetReferencedByResponse,
        GetResourceResponse,
        HealthResponse,
        Instrument,
        Job,
        JobAnnouncement,
        JobDescription,
        JobListRequest,
        JobListResponse,
        JobReply,
        JobResult,
        JobRunning,
        JobTakeReply,
        JobWorkersOfAccount,
        KbDescription,
        ListConversationsResponse,
        ListResourcesResponse,
        MarkAnnotationRequest,
        MarkCreateOkResponse,
        MarkJobParams,
        MarkSubmitEvent,
        MatchResourcesResponse,
        MatchSearchRequest,
        MatchSearchResult,
        MediaUrl,
        Motivation,
        ProtectedResourceMetadata,
        PutAnchoredTextRequest,
        PutBinaryRequest,
        PutGivenTextRequest,
        PutMessageRequest,
        PutRepresentationRequest,
        ResourceDescriptor,
        ResourceErrorEvent,
        ResourceRepresentation,
        ResourceRepresentationStream,
        RunEnd,
        StatusResponse,
        TagSchema,
        ToolCall,
        ToolCallOutcome,
        UnitCursor,
        UserResponse,
    )


class FrameNamespace(Protocol):
    """The knowledge base's vocabulary: what kinds of things exist."""

    async def add_entity_type(self, type: str, instrument: Sequence[Instrument] | None = ...) -> bool: ...

    async def add_entity_types(self, types: Sequence[str], instrument: Sequence[Instrument] | None = ...) -> list[str]: ...

    async def add_tag_schema(self, schema: TagSchema, instrument: Sequence[Instrument] | None = ...) -> bool: ...


class BrowseNamespace(Protocol):
    """Reads: live queries, one-shot reads, and this viewer's own signals."""

    def resource(self, resource_id: ResourceId) -> Cached[ResourceDescriptor]: ...

    def resources(
        self,
        *,
        archived: bool | None = ...,
        entity_type: str | None = ...,
        made_for_conversation: bool | None = ...,
        offset: int | None = ...,
        limit: int | None = ...,
    ) -> Cached[ListResourcesResponse]: ...

    def annotations(self, resource_id: ResourceId) -> Cached[list[Annotation]]: ...

    def annotation(self, resource_id: ResourceId, annotation_id: AnnotationId) -> Cached[Annotation]: ...

    def conversations(
        self,
        *,
        conversation_ids: Sequence[ConversationId] | None = ...,
        offset: int | None = ...,
        limit: int | None = ...,
    ) -> Cached[ListConversationsResponse]: ...

    def conversation(self, conversation_id: ConversationId) -> Cached[Conversation]: ...

    def conversation_run(self, conversation_id: ConversationId, run_id: RunId) -> Cached[ConversationRunDetail]: ...

    def entity_types(self) -> Cached[list[str]]: ...

    def tag_schemas(self) -> Cached[list[TagSchema]]: ...

    def engines(self) -> Cached[EnginesWithLimits]: ...

    async def profiles(self, dids: Sequence[UserId] | None = ...) -> list[Agent]: ...

    def events(self, resource_id: ResourceId) -> Cached[list[AttributedEvent]]: ...

    async def resource_content(self, resource_id: ResourceId) -> str: ...

    async def resource_graph(self, resource_id: ResourceId) -> GetResourceResponse: ...

    async def resource_anchored_text(self, resource_id: ResourceId) -> AnchoredTextAnswer: ...

    async def resource_representation(self, resource_id: ResourceId, checksum: str | None = ...) -> ResourceRepresentation: ...

    async def resource_representation_stream(self, resource_id: ResourceId, checksum: str | None = ...) -> ResourceRepresentationStream: ...

    async def resource_events(self, resource_id: ResourceId) -> list[AttributedEvent]: ...

    async def annotation_history(self, resource_id: ResourceId, annotation_id: AnnotationId) -> GetAnnotationHistoryResponse: ...

    async def files(self, dir_path: str | None = ..., sort: BrowseDirectoryRequestSort | None = ...) -> BrowseDirectoryResultResponse: ...

    async def kb(self) -> KbDescription: ...

    def click(self, annotation_id: AnnotationId, anchor_rect: AnchorRect | None = ...) -> None: ...

    def open_resource(self, resource_id: ResourceId) -> None: ...

    def resource_viewed(self, resource_id: ResourceId) -> None: ...


class MarkNamespace(Protocol):
    """Annotations: their creation and removal, a resource's own metadata, and the annotating of a
    resource delegated as a job.
    """

    async def annotation(self, input: MarkAnnotationRequest, instrument: Sequence[Instrument] | None = ...) -> MarkCreateOkResponse: ...

    async def delete(self, resource_id: ResourceId, annotation_id: AnnotationId, instrument: Sequence[Instrument] | None = ...) -> None: ...

    async def archive(self, resource_id: ResourceId, instrument: Sequence[Instrument] | None = ...) -> None: ...

    async def unarchive(self, resource_id: ResourceId, instrument: Sequence[Instrument] | None = ...) -> None: ...

    async def update_entity_types(
        self,
        resource_id: ResourceId,
        current: Sequence[str],
        updated: Sequence[str],
        instrument: Sequence[Instrument] | None = ...,
    ) -> None: ...

    async def name_conversation(
        self,
        conversation_id: ConversationId,
        name: str,
        instrument: Sequence[Instrument] | None = ...,
    ) -> None: ...

    def delegate(self, resource_id: ResourceId, params: MarkJobParams, asked_of: UserId | None = ...) -> Delegation: ...

    def request(self, source: ResourceId, selector: AnnotationSelector, motivation: Motivation) -> None: ...

    def submit(self, input: MarkSubmitEvent) -> None: ...

    def report_delete_error(self, input: ResourceErrorEvent) -> None: ...


class BindNamespace(Protocol):
    """Linking a reference to what it refers to."""

    async def body(
        self,
        resource_id: ResourceId,
        annotation_id: AnnotationId,
        operations: Sequence[BindBodyOperation],
        instrument: Sequence[Instrument] | None = ...,
    ) -> None: ...

    def initiate(self, input: BindInitiateCommand) -> None: ...

    def report_body_error(self, input: ResourceErrorEvent) -> None: ...


class GatherNamespace(Protocol):
    """Assembling the context a model is given, and what refers to a resource."""

    def annotation(
        self,
        resource_id: ResourceId,
        annotation_id: AnnotationId,
        *,
        include_source_context: bool | None = ...,
        include_target_context: bool | None = ...,
        context_window: int | None = ...,
    ) -> Running[GatherAnnotationComplete]: ...

    async def resource(
        self,
        resource_id: ResourceId,
        *,
        depth: int | None = ...,
        max_resources: int | None = ...,
        include_content: bool | None = ...,
        include_summary: bool | None = ...,
        exclude_entity_types: Sequence[str] | None = ...,
    ) -> GatheredContext: ...

    def referenced_by(
        self,
        resource_id: ResourceId,
        *,
        motivation: Motivation | None = ...,
        offset: int | None = ...,
        limit: int | None = ...,
    ) -> Cached[GetReferencedByResponse]: ...


class MatchNamespace(Protocol):
    """Searching: for what a reference could refer to, and for resources by text."""

    def search(
        self,
        resource_id: ResourceId,
        reference_id: AnnotationId,
        context: GatheredContext,
        *,
        limit: int | None = ...,
        use_semantic_scoring: bool | None = ...,
    ) -> Running[MatchSearchResult]: ...

    def request_search(self, input: MatchSearchRequest, correlation_id: str) -> None: ...

    def resources(
        self,
        search: str,
        *,
        archived: bool | None = ...,
        entity_type: str | None = ...,
        offset: int | None = ...,
        limit: int | None = ...,
    ) -> Cached[MatchResourcesResponse]: ...


class YieldNamespace(Protocol):
    """Creating resources: by upload, by a generation delegated as a job, by cloning; and adding to
    a conversation, whose messages are resources.
    """

    def resource(self, data: PutBinaryRequest) -> Upload[CreateResourceResponse]: ...

    def representation(self, resource_id: ResourceId, data: PutRepresentationRequest) -> Upload[AddRepresentationResponse]: ...

    def anchored_text(self, resource_id: ResourceId, data: PutAnchoredTextRequest) -> Upload[AddRepresentationResponse]: ...

    def message(self, conversation_id: ConversationId, turn_id: TurnId, data: PutMessageRequest) -> Upload[CreateResourceResponse]: ...

    async def turn(
        self,
        conversation_id: ConversationId,
        turn_id: TurnId,
        resource_id: ResourceId,
        prior_turn_id: TurnId | None = ...,
        run_id: RunId | None = ...,
        instrument: Sequence[Instrument] | None = ...,
    ) -> None: ...

    def given_text(self, data: PutGivenTextRequest) -> Upload[CreateResourceResponse]: ...

    def delegate(self, params: GenerationJobParams, asked_of: UserId | None = ...) -> Delegation: ...

    def delegate_anchored_text(
        self,
        resource_id: ResourceId,
        params: AnchoredTextJobParams,
        asked_of: UserId | None = ...,
    ) -> Delegation: ...

    async def clone_token(self, resource_id: ResourceId) -> CloneResourceWithTokenResponse: ...

    async def from_token(self, token: str) -> ResourceDescriptor: ...

    async def create_from_token(self, options: CreateFromTokenOptions) -> CreateResourceResponse: ...

    def clone(self) -> None: ...


class BeckonNamespace(Protocol):
    """Attention: driving the other participants' viewers, and this viewer's own signals."""

    async def attention(self, resource_id: ResourceId, annotation_id: AnnotationId | None = ...) -> int | None: ...

    async def click(self, annotation_id: AnnotationId) -> int | None: ...

    async def open_resource(self, resource_id: ResourceId) -> int | None: ...

    async def sparkle_all(self, annotation_id: AnnotationId) -> int | None: ...

    def hover(self, annotation_id: AnnotationId | None) -> None: ...

    def sparkle(self, annotation_id: AnnotationId) -> None: ...


class JobNamespace(Protocol):
    """Jobs: asking for one, taking one and ending one's attempt at it, asking for one to be
    stopped, how each stands, by itself, in a list and as it is announced, who takes which, and,
    for a worker, the claiming of them.
    """

    def announce(self) -> Typed[JobAnnouncement]: ...

    async def status(self, job_id: JobId) -> Job: ...

    async def list(self, page: JobListRequest) -> JobListResponse: ...

    async def create(self, job: JobDescription, asked_of: UserId | None = ...) -> Job: ...

    async def take(self, job: Job, instrument: Sequence[Instrument] | None = ...) -> JobTakeReply: ...

    async def complete(
        self,
        job: JobRunning,
        result: JobResult | None = ...,
        instrument: Sequence[Instrument] | None = ...,
    ) -> JobReply: ...

    async def release(
        self,
        job: JobRunning,
        *,
        completed_units: Sequence[str] | None = ...,
        unit_cursors: dict[str, UnitCursor] | None = ...,
        instrument: Sequence[Instrument] | None = ...,
    ) -> JobReply: ...

    async def cancel(self, job_id: JobId, instrument: Sequence[Instrument] | None = ...) -> JobReply: ...

    async def workers(self) -> builtins.list[JobWorkersOfAccount]: ...

    def claim(
        self,
        worker: Worker,
        *,
        job_claim_timeout_ms: int | None = ...,
        held_job_stall_ms: int | None = ...,
        held_job_stall_check_ms: int | None = ...,
        mark_commit_timeout_ms: int | None = ...,
        mark_commit_again_ms: int | None = ...,
    ) -> Claims: ...


class ConversationNamespace(Protocol):
    """Running a model over a conversation: what is recorded of a run before the model is asked, of
    each tool it calls before that is run, and of a run that ends with no answer. A run that
    answers is ended by its turn (`yield.message`).
    """

    async def start_run(
        self,
        conversation_id: ConversationId,
        run_id: RunId,
        answers_turn_id: TurnId,
        shown_from_turn_id: TurnId,
        given_resource_ids: Sequence[ResourceId],
        calls_shown_from_turn_id: TurnId | None = ...,
        instrument: Sequence[Instrument] | None = ...,
    ) -> None: ...

    async def call_tools(
        self,
        conversation_id: ConversationId,
        run_id: RunId,
        calls: Sequence[ToolCall],
        said: str | None = ...,
        instrument: Sequence[Instrument] | None = ...,
    ) -> None: ...

    async def return_tool(
        self,
        conversation_id: ConversationId,
        run_id: RunId,
        call_id: CallId,
        outcome: ToolCallOutcome,
        told: str,
        instrument: Sequence[Instrument] | None = ...,
    ) -> None: ...

    async def end_run(
        self,
        conversation_id: ConversationId,
        run_id: RunId,
        outcome: RunEnd,
        reason: str | None = ...,
        instrument: Sequence[Instrument] | None = ...,
    ) -> None: ...


class AuthNamespace(Protocol):
    """The gateway's view of who is signed in. Present when the client was given a gateway."""

    async def me(self) -> UserResponse: ...

    async def media_url(self, resource_id: ResourceId, checksum: str) -> MediaUrl: ...

    async def protected_resource_metadata(self) -> ProtectedResourceMetadata: ...


class SystemNamespace(Protocol):
    """What the knowledge base says about itself. Present when the client was given a gateway."""

    async def health_check(self) -> HealthResponse: ...

    async def status(self) -> StatusResponse: ...
