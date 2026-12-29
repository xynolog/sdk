# Generated from protocol/specs/src/client/surface.json; do not edit.
# Regenerate: make generate (codegen/lib/surface/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""Every method of the client's surface, called with a case's arguments: each by its
keyword and as its parameter's type, so a method the client lacks, or one that
takes a parameter under another name or as another type, fails the type checkers.
"""

from collections.abc import Awaitable, Callable
from typing import Final

from pydantic import TypeAdapter

from json_values import JsonObject
from surface_arguments import (
    PUT_ANCHORED_TEXT_REQUEST,
    PUT_BINARY_REQUEST,
    PUT_GIVEN_TEXT_REQUEST,
    PUT_MESSAGE_REQUEST,
    PUT_REPRESENTATION_REQUEST,
    Args,
    Client,
    first_payload,
    fresh,
    given,
    maybe,
    member,
    worker,
)
from xynolog.identifiers import AnnotationId, CallId, ConversationId, JobId, ResourceId, RunId, TurnId, UserId
from xynolog.types import (
    AnchorRect,
    AnchoredTextJobParams,
    AnnotationSelector,
    BindBodyOperation,
    BindInitiateCommand,
    BrowseDirectoryRequestSort,
    CreateFromTokenOptions,
    GatheredContext,
    GenerationJobParams,
    Instrument,
    Job,
    JobDescription,
    JobListRequest,
    JobResult,
    JobRunning,
    JobWorker,
    MarkAnnotationRequest,
    MarkJobParams,
    MarkSubmitEvent,
    MatchSearchRequest,
    Motivation,
    ResourceErrorEvent,
    RunEnd,
    TagSchema,
    ToolCall,
    ToolCallOutcome,
    UnitCursor,
)

ANCHORED_TEXT_JOB_PARAMS: Final = TypeAdapter[AnchoredTextJobParams](AnchoredTextJobParams)
ANCHOR_RECT: Final = TypeAdapter[AnchorRect](AnchorRect)
ANNOTATION_ID: Final = TypeAdapter[AnnotationId](AnnotationId)
ANNOTATION_ID_OR_NONE: Final = TypeAdapter[AnnotationId | None](AnnotationId | None)
ANNOTATION_SELECTOR: Final = TypeAdapter[AnnotationSelector](AnnotationSelector)
BIND_INITIATE_COMMAND: Final = TypeAdapter[BindInitiateCommand](BindInitiateCommand)
BOOL: Final = TypeAdapter[bool](bool)
BROWSE_DIRECTORY_REQUEST_SORT: Final = TypeAdapter[BrowseDirectoryRequestSort](BrowseDirectoryRequestSort)
CALL_ID: Final = TypeAdapter[CallId](CallId)
CONVERSATION_ID: Final = TypeAdapter[ConversationId](ConversationId)
CREATE_FROM_TOKEN_OPTIONS: Final = TypeAdapter[CreateFromTokenOptions](CreateFromTokenOptions)
DICT_OF_STR_UNIT_CURSOR: Final = TypeAdapter[dict[str, UnitCursor]](dict[str, UnitCursor])
GATHERED_CONTEXT: Final = TypeAdapter[GatheredContext](GatheredContext)
GENERATION_JOB_PARAMS: Final = TypeAdapter[GenerationJobParams](GenerationJobParams)
INT: Final = TypeAdapter[int](int)
JOB: Final = TypeAdapter[Job](Job)
JOB_DESCRIPTION: Final = TypeAdapter[JobDescription](JobDescription)
JOB_ID: Final = TypeAdapter[JobId](JobId)
JOB_LIST_REQUEST: Final = TypeAdapter[JobListRequest](JobListRequest)
JOB_RESULT: Final = TypeAdapter[JobResult](JobResult)
JOB_RUNNING: Final = TypeAdapter[JobRunning](JobRunning)
JOB_WORKER: Final = TypeAdapter[JobWorker](JobWorker)
LIST_OF_BIND_BODY_OPERATION: Final = TypeAdapter[list[BindBodyOperation]](list[BindBodyOperation])
LIST_OF_CONVERSATION_ID: Final = TypeAdapter[list[ConversationId]](list[ConversationId])
LIST_OF_INSTRUMENT: Final = TypeAdapter[list[Instrument]](list[Instrument])
LIST_OF_RESOURCE_ID: Final = TypeAdapter[list[ResourceId]](list[ResourceId])
LIST_OF_STR: Final = TypeAdapter[list[str]](list[str])
LIST_OF_TOOL_CALL: Final = TypeAdapter[list[ToolCall]](list[ToolCall])
LIST_OF_USER_ID: Final = TypeAdapter[list[UserId]](list[UserId])
MARK_ANNOTATION_REQUEST: Final = TypeAdapter[MarkAnnotationRequest](MarkAnnotationRequest)
MARK_JOB_PARAMS: Final = TypeAdapter[MarkJobParams](MarkJobParams)
MARK_SUBMIT_EVENT: Final = TypeAdapter[MarkSubmitEvent](MarkSubmitEvent)
MATCH_SEARCH_REQUEST: Final = TypeAdapter[MatchSearchRequest](MatchSearchRequest)
MOTIVATION: Final = TypeAdapter[Motivation](Motivation)
RESOURCE_ERROR_EVENT: Final = TypeAdapter[ResourceErrorEvent](ResourceErrorEvent)
RESOURCE_ID: Final = TypeAdapter[ResourceId](ResourceId)
RUN_END: Final = TypeAdapter[RunEnd](RunEnd)
RUN_ID: Final = TypeAdapter[RunId](RunId)
STR: Final = TypeAdapter[str](str)
TAG_SCHEMA: Final = TypeAdapter[TagSchema](TagSchema)
TOOL_CALL_OUTCOME: Final = TypeAdapter[ToolCallOutcome](ToolCallOutcome)
TURN_ID: Final = TypeAdapter[TurnId](TurnId)
USER_ID: Final = TypeAdapter[UserId](UserId)


def frame_add_entity_type(client: Client, args: Args) -> Awaitable[object] | None:
    return client.frame.add_entity_type(type=given(args, "type", STR), instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT))


def frame_add_entity_types(client: Client, args: Args) -> Awaitable[object] | None:
    return client.frame.add_entity_types(types=given(args, "types", LIST_OF_STR), instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT))


def frame_add_tag_schema(client: Client, args: Args) -> Awaitable[object] | None:
    return client.frame.add_tag_schema(schema=given(args, "schema", TAG_SCHEMA), instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT))


def browse_resource(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(client.browse.resource(resource_id=given(args, "resourceId", RESOURCE_ID)))


def browse_resources(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(
        client.browse.resources(
            archived=member(args, "filters", "archived", BOOL),
            entity_type=member(args, "filters", "entityType", STR),
            made_for_conversation=member(args, "filters", "madeForConversation", BOOL),
            offset=member(args, "filters", "offset", INT),
            limit=member(args, "filters", "limit", INT),
        )
    )


def browse_annotations(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(client.browse.annotations(resource_id=given(args, "resourceId", RESOURCE_ID)))


def browse_annotation(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(
        client.browse.annotation(
            resource_id=given(args, "resourceId", RESOURCE_ID), annotation_id=given(args, "annotationId", ANNOTATION_ID)
        )
    )


def browse_conversations(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(
        client.browse.conversations(
            conversation_ids=member(args, "filters", "conversationIds", LIST_OF_CONVERSATION_ID),
            offset=member(args, "filters", "offset", INT),
            limit=member(args, "filters", "limit", INT),
        )
    )


def browse_conversation(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(client.browse.conversation(conversation_id=given(args, "conversationId", CONVERSATION_ID)))


def browse_conversation_run(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(
        client.browse.conversation_run(conversation_id=given(args, "conversationId", CONVERSATION_ID), run_id=given(args, "runId", RUN_ID))
    )


def browse_entity_types(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(client.browse.entity_types())


def browse_tag_schemas(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(client.browse.tag_schemas())


def browse_engines(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(client.browse.engines())


def browse_profiles(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.profiles(dids=maybe(args, "dids", LIST_OF_USER_ID))


def browse_events(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(client.browse.events(resource_id=given(args, "resourceId", RESOURCE_ID)))


def browse_resource_content(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.resource_content(resource_id=given(args, "resourceId", RESOURCE_ID))


def browse_resource_graph(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.resource_graph(resource_id=given(args, "resourceId", RESOURCE_ID))


def browse_resource_anchored_text(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.resource_anchored_text(resource_id=given(args, "resourceId", RESOURCE_ID))


def browse_resource_representation(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.resource_representation(resource_id=given(args, "resourceId", RESOURCE_ID), checksum=maybe(args, "checksum", STR))


def browse_resource_representation_stream(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.resource_representation_stream(
        resource_id=given(args, "resourceId", RESOURCE_ID), checksum=maybe(args, "checksum", STR)
    )


def browse_resource_events(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.resource_events(resource_id=given(args, "resourceId", RESOURCE_ID))


def browse_annotation_history(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.annotation_history(
        resource_id=given(args, "resourceId", RESOURCE_ID), annotation_id=given(args, "annotationId", ANNOTATION_ID)
    )


def browse_files(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.files(dir_path=maybe(args, "dirPath", STR), sort=maybe(args, "sort", BROWSE_DIRECTORY_REQUEST_SORT))


def browse_kb(client: Client, args: Args) -> Awaitable[object] | None:
    return client.browse.kb()


def browse_click(client: Client, args: Args) -> Awaitable[object] | None:
    client.browse.click(annotation_id=given(args, "annotationId", ANNOTATION_ID), anchor_rect=maybe(args, "anchorRect", ANCHOR_RECT))
    return None


def browse_open_resource(client: Client, args: Args) -> Awaitable[object] | None:
    client.browse.open_resource(resource_id=given(args, "resourceId", RESOURCE_ID))
    return None


def browse_resource_viewed(client: Client, args: Args) -> Awaitable[object] | None:
    client.browse.resource_viewed(resource_id=given(args, "resourceId", RESOURCE_ID))
    return None


def mark_annotation(client: Client, args: Args) -> Awaitable[object] | None:
    return client.mark.annotation(
        input=given(args, "input", MARK_ANNOTATION_REQUEST), instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT)
    )


def mark_delete(client: Client, args: Args) -> Awaitable[object] | None:
    return client.mark.delete(
        resource_id=given(args, "resourceId", RESOURCE_ID),
        annotation_id=given(args, "annotationId", ANNOTATION_ID),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def mark_archive(client: Client, args: Args) -> Awaitable[object] | None:
    return client.mark.archive(resource_id=given(args, "resourceId", RESOURCE_ID), instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT))


def mark_unarchive(client: Client, args: Args) -> Awaitable[object] | None:
    return client.mark.unarchive(
        resource_id=given(args, "resourceId", RESOURCE_ID), instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT)
    )


def mark_update_entity_types(client: Client, args: Args) -> Awaitable[object] | None:
    return client.mark.update_entity_types(
        resource_id=given(args, "resourceId", RESOURCE_ID),
        current=given(args, "current", LIST_OF_STR),
        updated=given(args, "updated", LIST_OF_STR),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def mark_name_conversation(client: Client, args: Args) -> Awaitable[object] | None:
    return client.mark.name_conversation(
        conversation_id=given(args, "conversationId", CONVERSATION_ID),
        name=given(args, "name", STR),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def mark_delegate(client: Client, args: Args) -> Awaitable[object] | None:
    return client.mark.delegate(
        resource_id=given(args, "resourceId", RESOURCE_ID),
        params=given(args, "params", MARK_JOB_PARAMS),
        asked_of=maybe(args, "askedOf", USER_ID),
    )


def mark_request(client: Client, args: Args) -> Awaitable[object] | None:
    client.mark.request(
        source=given(args, "source", RESOURCE_ID),
        selector=given(args, "selector", ANNOTATION_SELECTOR),
        motivation=given(args, "motivation", MOTIVATION),
    )
    return None


def mark_submit(client: Client, args: Args) -> Awaitable[object] | None:
    client.mark.submit(input=given(args, "input", MARK_SUBMIT_EVENT))
    return None


def mark_report_delete_error(client: Client, args: Args) -> Awaitable[object] | None:
    client.mark.report_delete_error(input=given(args, "input", RESOURCE_ERROR_EVENT))
    return None


def bind_body(client: Client, args: Args) -> Awaitable[object] | None:
    return client.bind.body(
        resource_id=given(args, "resourceId", RESOURCE_ID),
        annotation_id=given(args, "annotationId", ANNOTATION_ID),
        operations=given(args, "operations", LIST_OF_BIND_BODY_OPERATION),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def bind_initiate(client: Client, args: Args) -> Awaitable[object] | None:
    client.bind.initiate(input=given(args, "input", BIND_INITIATE_COMMAND))
    return None


def bind_report_body_error(client: Client, args: Args) -> Awaitable[object] | None:
    client.bind.report_body_error(input=given(args, "input", RESOURCE_ERROR_EVENT))
    return None


def gather_annotation(client: Client, args: Args) -> Awaitable[object] | None:
    return client.gather.annotation(
        resource_id=given(args, "resourceId", RESOURCE_ID),
        annotation_id=given(args, "annotationId", ANNOTATION_ID),
        include_source_context=member(args, "options", "includeSourceContext", BOOL),
        include_target_context=member(args, "options", "includeTargetContext", BOOL),
        context_window=member(args, "options", "contextWindow", INT),
    )


def gather_resource(client: Client, args: Args) -> Awaitable[object] | None:
    return client.gather.resource(
        resource_id=given(args, "resourceId", RESOURCE_ID),
        depth=member(args, "options", "depth", INT),
        max_resources=member(args, "options", "maxResources", INT),
        include_content=member(args, "options", "includeContent", BOOL),
        include_summary=member(args, "options", "includeSummary", BOOL),
        exclude_entity_types=member(args, "options", "excludeEntityTypes", LIST_OF_STR),
    )


def gather_referenced_by(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(
        client.gather.referenced_by(
            resource_id=given(args, "resourceId", RESOURCE_ID),
            motivation=member(args, "filters", "motivation", MOTIVATION),
            offset=member(args, "filters", "offset", INT),
            limit=member(args, "filters", "limit", INT),
        )
    )


def match_search(client: Client, args: Args) -> Awaitable[object] | None:
    return client.match.search(
        resource_id=given(args, "resourceId", RESOURCE_ID),
        reference_id=given(args, "referenceId", ANNOTATION_ID),
        context=given(args, "context", GATHERED_CONTEXT),
        limit=member(args, "options", "limit", INT),
        use_semantic_scoring=member(args, "options", "useSemanticScoring", BOOL),
    )


def match_request_search(client: Client, args: Args) -> Awaitable[object] | None:
    client.match.request_search(input=given(args, "input", MATCH_SEARCH_REQUEST), correlation_id=given(args, "correlationId", STR))
    return None


def match_resources(client: Client, args: Args) -> Awaitable[object] | None:
    return fresh(
        client.match.resources(
            search=given(args, "search", STR),
            archived=member(args, "filters", "archived", BOOL),
            entity_type=member(args, "filters", "entityType", STR),
            offset=member(args, "filters", "offset", INT),
            limit=member(args, "filters", "limit", INT),
        )
    )


def yield_resource(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.resource(data=given(args, "data", PUT_BINARY_REQUEST))


def yield_representation(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.representation(
        resource_id=given(args, "resourceId", RESOURCE_ID), data=given(args, "data", PUT_REPRESENTATION_REQUEST)
    )


def yield_anchored_text(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.anchored_text(
        resource_id=given(args, "resourceId", RESOURCE_ID), data=given(args, "data", PUT_ANCHORED_TEXT_REQUEST)
    )


def yield_message(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.message(
        conversation_id=given(args, "conversationId", CONVERSATION_ID),
        turn_id=given(args, "turnId", TURN_ID),
        data=given(args, "data", PUT_MESSAGE_REQUEST),
    )


def yield_turn(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.turn(
        conversation_id=given(args, "conversationId", CONVERSATION_ID),
        turn_id=given(args, "turnId", TURN_ID),
        resource_id=given(args, "resourceId", RESOURCE_ID),
        prior_turn_id=maybe(args, "priorTurnId", TURN_ID),
        run_id=maybe(args, "runId", RUN_ID),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def yield_given_text(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.given_text(data=given(args, "data", PUT_GIVEN_TEXT_REQUEST))


def yield_delegate(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.delegate(params=given(args, "params", GENERATION_JOB_PARAMS), asked_of=maybe(args, "askedOf", USER_ID))


def yield_delegate_anchored_text(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.delegate_anchored_text(
        resource_id=given(args, "resourceId", RESOURCE_ID),
        params=given(args, "params", ANCHORED_TEXT_JOB_PARAMS),
        asked_of=maybe(args, "askedOf", USER_ID),
    )


def yield_clone_token(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.clone_token(resource_id=given(args, "resourceId", RESOURCE_ID))


def yield_from_token(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.from_token(token=given(args, "token", STR))


def yield_create_from_token(client: Client, args: Args) -> Awaitable[object] | None:
    return client.yield_.create_from_token(options=given(args, "options", CREATE_FROM_TOKEN_OPTIONS))


def yield_clone(client: Client, args: Args) -> Awaitable[object] | None:
    client.yield_.clone()
    return None


def beckon_attention(client: Client, args: Args) -> Awaitable[object] | None:
    return client.beckon.attention(
        resource_id=given(args, "resourceId", RESOURCE_ID), annotation_id=maybe(args, "annotationId", ANNOTATION_ID)
    )


def beckon_click(client: Client, args: Args) -> Awaitable[object] | None:
    return client.beckon.click(annotation_id=given(args, "annotationId", ANNOTATION_ID))


def beckon_open_resource(client: Client, args: Args) -> Awaitable[object] | None:
    return client.beckon.open_resource(resource_id=given(args, "resourceId", RESOURCE_ID))


def beckon_sparkle_all(client: Client, args: Args) -> Awaitable[object] | None:
    return client.beckon.sparkle_all(annotation_id=given(args, "annotationId", ANNOTATION_ID))


def beckon_hover(client: Client, args: Args) -> Awaitable[object] | None:
    client.beckon.hover(annotation_id=given(args, "annotationId", ANNOTATION_ID_OR_NONE))
    return None


def beckon_sparkle(client: Client, args: Args) -> Awaitable[object] | None:
    client.beckon.sparkle(annotation_id=given(args, "annotationId", ANNOTATION_ID))
    return None


def job_announce(client: Client) -> Awaitable[JsonObject]:
    return first_payload(client.job.announce())


def job_status(client: Client, args: Args) -> Awaitable[object] | None:
    return client.job.status(job_id=given(args, "jobId", JOB_ID))


def job_list(client: Client, args: Args) -> Awaitable[object] | None:
    return client.job.list(page=given(args, "page", JOB_LIST_REQUEST))


def job_create(client: Client, args: Args) -> Awaitable[object] | None:
    return client.job.create(job=given(args, "job", JOB_DESCRIPTION), asked_of=maybe(args, "askedOf", USER_ID))


def job_take(client: Client, args: Args) -> Awaitable[object] | None:
    return client.job.take(job=given(args, "job", JOB), instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT))


def job_complete(client: Client, args: Args) -> Awaitable[object] | None:
    return client.job.complete(
        job=given(args, "job", JOB_RUNNING),
        result=maybe(args, "result", JOB_RESULT),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def job_release(client: Client, args: Args) -> Awaitable[object] | None:
    return client.job.release(
        job=given(args, "job", JOB_RUNNING),
        completed_units=member(args, "reached", "completedUnits", LIST_OF_STR),
        unit_cursors=member(args, "reached", "unitCursors", DICT_OF_STR_UNIT_CURSOR),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def job_cancel(client: Client, args: Args) -> Awaitable[object] | None:
    return client.job.cancel(job_id=given(args, "jobId", JOB_ID), instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT))


def job_workers(client: Client, args: Args) -> Awaitable[object] | None:
    return client.job.workers()


def job_claim(client: Client, args: Args) -> Awaitable[object] | None:
    return anext(
        client.job.claim(
            worker=worker(args, "worker", JOB_WORKER),
            job_claim_timeout_ms=member(args, "options", "jobClaimTimeoutMs", INT),
            held_job_stall_ms=member(args, "options", "heldJobStallMs", INT),
            held_job_stall_check_ms=member(args, "options", "heldJobStallCheckMs", INT),
            mark_commit_timeout_ms=member(args, "options", "markCommitTimeoutMs", INT),
            mark_commit_again_ms=member(args, "options", "markCommitAgainMs", INT),
        )
    )


def conversation_start_run(client: Client, args: Args) -> Awaitable[object] | None:
    return client.conversation.start_run(
        conversation_id=given(args, "conversationId", CONVERSATION_ID),
        run_id=given(args, "runId", RUN_ID),
        answers_turn_id=given(args, "answersTurnId", TURN_ID),
        shown_from_turn_id=given(args, "shownFromTurnId", TURN_ID),
        given_resource_ids=given(args, "givenResourceIds", LIST_OF_RESOURCE_ID),
        calls_shown_from_turn_id=maybe(args, "callsShownFromTurnId", TURN_ID),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def conversation_call_tools(client: Client, args: Args) -> Awaitable[object] | None:
    return client.conversation.call_tools(
        conversation_id=given(args, "conversationId", CONVERSATION_ID),
        run_id=given(args, "runId", RUN_ID),
        calls=given(args, "calls", LIST_OF_TOOL_CALL),
        said=maybe(args, "said", STR),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def conversation_return_tool(client: Client, args: Args) -> Awaitable[object] | None:
    return client.conversation.return_tool(
        conversation_id=given(args, "conversationId", CONVERSATION_ID),
        run_id=given(args, "runId", RUN_ID),
        call_id=given(args, "callId", CALL_ID),
        outcome=given(args, "outcome", TOOL_CALL_OUTCOME),
        told=given(args, "told", STR),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def conversation_end_run(client: Client, args: Args) -> Awaitable[object] | None:
    return client.conversation.end_run(
        conversation_id=given(args, "conversationId", CONVERSATION_ID),
        run_id=given(args, "runId", RUN_ID),
        outcome=given(args, "outcome", RUN_END),
        reason=maybe(args, "reason", STR),
        instrument=maybe(args, "instrument", LIST_OF_INSTRUMENT),
    )


def auth_me(client: Client, args: Args) -> Awaitable[object] | None:
    return client.auth.me()


def auth_media_url(client: Client, args: Args) -> Awaitable[object] | None:
    return client.auth.media_url(resource_id=given(args, "resourceId", RESOURCE_ID), checksum=given(args, "checksum", STR))


def auth_protected_resource_metadata(client: Client, args: Args) -> Awaitable[object] | None:
    return client.auth.protected_resource_metadata()


def system_health_check(client: Client, args: Args) -> Awaitable[object] | None:
    return client.system.health_check()


def system_status(client: Client, args: Args) -> Awaitable[object] | None:
    return client.system.status()


CALLS: Final[dict[tuple[str, str], Callable[[Client, Args], Awaitable[object] | None]]] = {
    ("frame", "addEntityType"): frame_add_entity_type,
    ("frame", "addEntityTypes"): frame_add_entity_types,
    ("frame", "addTagSchema"): frame_add_tag_schema,
    ("browse", "resource"): browse_resource,
    ("browse", "resources"): browse_resources,
    ("browse", "annotations"): browse_annotations,
    ("browse", "annotation"): browse_annotation,
    ("browse", "conversations"): browse_conversations,
    ("browse", "conversation"): browse_conversation,
    ("browse", "conversationRun"): browse_conversation_run,
    ("browse", "entityTypes"): browse_entity_types,
    ("browse", "tagSchemas"): browse_tag_schemas,
    ("browse", "engines"): browse_engines,
    ("browse", "profiles"): browse_profiles,
    ("browse", "events"): browse_events,
    ("browse", "resourceContent"): browse_resource_content,
    ("browse", "resourceGraph"): browse_resource_graph,
    ("browse", "resourceAnchoredText"): browse_resource_anchored_text,
    ("browse", "resourceRepresentation"): browse_resource_representation,
    ("browse", "resourceRepresentationStream"): browse_resource_representation_stream,
    ("browse", "resourceEvents"): browse_resource_events,
    ("browse", "annotationHistory"): browse_annotation_history,
    ("browse", "files"): browse_files,
    ("browse", "kb"): browse_kb,
    ("browse", "click"): browse_click,
    ("browse", "openResource"): browse_open_resource,
    ("browse", "resourceViewed"): browse_resource_viewed,
    ("mark", "annotation"): mark_annotation,
    ("mark", "delete"): mark_delete,
    ("mark", "archive"): mark_archive,
    ("mark", "unarchive"): mark_unarchive,
    ("mark", "updateEntityTypes"): mark_update_entity_types,
    ("mark", "nameConversation"): mark_name_conversation,
    ("mark", "delegate"): mark_delegate,
    ("mark", "request"): mark_request,
    ("mark", "submit"): mark_submit,
    ("mark", "reportDeleteError"): mark_report_delete_error,
    ("bind", "body"): bind_body,
    ("bind", "initiate"): bind_initiate,
    ("bind", "reportBodyError"): bind_report_body_error,
    ("gather", "annotation"): gather_annotation,
    ("gather", "resource"): gather_resource,
    ("gather", "referencedBy"): gather_referenced_by,
    ("match", "search"): match_search,
    ("match", "requestSearch"): match_request_search,
    ("match", "resources"): match_resources,
    ("yield", "resource"): yield_resource,
    ("yield", "representation"): yield_representation,
    ("yield", "anchoredText"): yield_anchored_text,
    ("yield", "message"): yield_message,
    ("yield", "turn"): yield_turn,
    ("yield", "givenText"): yield_given_text,
    ("yield", "delegate"): yield_delegate,
    ("yield", "delegateAnchoredText"): yield_delegate_anchored_text,
    ("yield", "cloneToken"): yield_clone_token,
    ("yield", "fromToken"): yield_from_token,
    ("yield", "createFromToken"): yield_create_from_token,
    ("yield", "clone"): yield_clone,
    ("beckon", "attention"): beckon_attention,
    ("beckon", "click"): beckon_click,
    ("beckon", "openResource"): beckon_open_resource,
    ("beckon", "sparkleAll"): beckon_sparkle_all,
    ("beckon", "hover"): beckon_hover,
    ("beckon", "sparkle"): beckon_sparkle,
    ("job", "status"): job_status,
    ("job", "list"): job_list,
    ("job", "create"): job_create,
    ("job", "take"): job_take,
    ("job", "complete"): job_complete,
    ("job", "release"): job_release,
    ("job", "cancel"): job_cancel,
    ("job", "workers"): job_workers,
    ("job", "claim"): job_claim,
    ("conversation", "startRun"): conversation_start_run,
    ("conversation", "callTools"): conversation_call_tools,
    ("conversation", "returnTool"): conversation_return_tool,
    ("conversation", "endRun"): conversation_end_run,
    ("auth", "me"): auth_me,
    ("auth", "mediaUrl"): auth_media_url,
    ("auth", "protectedResourceMetadata"): auth_protected_resource_metadata,
    ("system", "healthCheck"): system_health_check,
    ("system", "status"): system_status,
}

EVENTS: Final[dict[tuple[str, str], Callable[[Client], Awaitable[JsonObject]]]] = {
    ("job", "announce"): job_announce,
}
