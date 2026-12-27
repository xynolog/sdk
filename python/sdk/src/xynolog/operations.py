# Generated from protocol/specs/src/bus/registry.json; do not edit.
# Regenerate: make generate (codegen/lib/bus/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""Every request of the bus, with the two channels it is answered on.

An operation is named for its request channel. Its type says what is sent and
what a reply carries, so a request is refused another operation's payload, and
its answer is typed, by a type checker.
"""

from collections.abc import Mapping
from types import MappingProxyType
from typing import Final

from xynolog import channels
from xynolog.channel import AnyOperation, Operation

__all__ = [
    "LIMITS_OPERATIONS",
    "OPERATIONS",
    "BIND_UPDATE_BODY",
    "BROWSE_ANNOTATION_HISTORY_REQUESTED",
    "BROWSE_ANNOTATION_REQUESTED",
    "BROWSE_CONVERSATIONS_REQUESTED",
    "BROWSE_DIRECTORY_REQUESTED",
    "BROWSE_ENGINES_REQUESTED",
    "BROWSE_ENTITY_TYPES_REQUESTED",
    "BROWSE_EVENTS_REQUESTED",
    "BROWSE_KB_REQUESTED",
    "BROWSE_PROFILES_REQUESTED",
    "BROWSE_RESOURCES_REQUESTED",
    "BROWSE_RESOURCE_REQUESTED",
    "BROWSE_TAG_SCHEMAS_REQUESTED",
    "CONVERSATION_CALL_TOOLS",
    "CONVERSATION_END_RUN",
    "CONVERSATION_RETURN_TOOL",
    "CONVERSATION_START_RUN",
    "FRAME_ADD_ENTITY_TYPE",
    "FRAME_ADD_TAG_SCHEMA",
    "GATHER_LIMITS_REQUESTED",
    "GATHER_REFERENCED_BY_REQUESTED",
    "GATHER_REQUESTED",
    "GATHER_RESOURCE_REQUESTED",
    "GATHER_SUMMARY_REQUESTED",
    "JOB_APPEND",
    "JOB_ASK",
    "JOB_CANCEL_REQUESTED",
    "JOB_CLAIM",
    "JOB_CREATE",
    "JOB_LIST_REQUESTED",
    "JOB_REGISTER_WORKERS",
    "JOB_SETTLE",
    "JOB_STATUS_REQUESTED",
    "JOB_TAKE",
    "JOB_WORKERS_REQUESTED",
    "MARK_ARCHIVE",
    "MARK_COMMIT",
    "MARK_CREATE_REQUEST",
    "MARK_DELETE",
    "MARK_NAME_CONVERSATION",
    "MARK_UNARCHIVE",
    "MARK_UPDATE_ENTITY_TYPES",
    "MATCH_LIMITS_REQUESTED",
    "MATCH_RESOURCES_REQUESTED",
    "MATCH_SEARCH_REQUESTED",
    "WEAVE_REBUILD",
    "YIELD_ADD_TURN",
    "YIELD_CLONE_CREATE",
    "YIELD_CLONE_PERSIST",
    "YIELD_CLONE_RESOURCE_REQUESTED",
    "YIELD_CLONE_TOKEN_REQUESTED",
    "YIELD_CREATE",
    "YIELD_UPDATE",
]

BIND_UPDATE_BODY: Final = Operation(
    request=channels.BIND_UPDATE_BODY,
    result=channels.BIND_BODY_UPDATED,
    failure=channels.BIND_BODY_UPDATE_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_RESOURCE_REQUESTED: Final = Operation(
    request=channels.BROWSE_RESOURCE_REQUESTED,
    result=channels.BROWSE_RESOURCE_RESULT,
    failure=channels.BROWSE_RESOURCE_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_RESOURCES_REQUESTED: Final = Operation(
    request=channels.BROWSE_RESOURCES_REQUESTED,
    result=channels.BROWSE_RESOURCES_RESULT,
    failure=channels.BROWSE_RESOURCES_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_ANNOTATION_REQUESTED: Final = Operation(
    request=channels.BROWSE_ANNOTATION_REQUESTED,
    result=channels.BROWSE_ANNOTATION_RESULT,
    failure=channels.BROWSE_ANNOTATION_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_ANNOTATION_HISTORY_REQUESTED: Final = Operation(
    request=channels.BROWSE_ANNOTATION_HISTORY_REQUESTED,
    result=channels.BROWSE_ANNOTATION_HISTORY_RESULT,
    failure=channels.BROWSE_ANNOTATION_HISTORY_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_EVENTS_REQUESTED: Final = Operation(
    request=channels.BROWSE_EVENTS_REQUESTED,
    result=channels.BROWSE_EVENTS_RESULT,
    failure=channels.BROWSE_EVENTS_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_ENTITY_TYPES_REQUESTED: Final = Operation(
    request=channels.BROWSE_ENTITY_TYPES_REQUESTED,
    result=channels.BROWSE_ENTITY_TYPES_RESULT,
    failure=channels.BROWSE_ENTITY_TYPES_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_TAG_SCHEMAS_REQUESTED: Final = Operation(
    request=channels.BROWSE_TAG_SCHEMAS_REQUESTED,
    result=channels.BROWSE_TAG_SCHEMAS_RESULT,
    failure=channels.BROWSE_TAG_SCHEMAS_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_ENGINES_REQUESTED: Final = Operation(
    request=channels.BROWSE_ENGINES_REQUESTED,
    result=channels.BROWSE_ENGINES_RESULT,
    failure=channels.BROWSE_ENGINES_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_PROFILES_REQUESTED: Final = Operation(
    request=channels.BROWSE_PROFILES_REQUESTED,
    result=channels.BROWSE_PROFILES_RESULT,
    failure=channels.BROWSE_PROFILES_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_KB_REQUESTED: Final = Operation(
    request=channels.BROWSE_KB_REQUESTED,
    result=channels.BROWSE_KB_RESULT,
    failure=channels.BROWSE_KB_FAILED,
    reply_names=(),
    failure_names=(),
)
BROWSE_DIRECTORY_REQUESTED: Final = Operation(
    request=channels.BROWSE_DIRECTORY_REQUESTED,
    result=channels.BROWSE_DIRECTORY_RESULT,
    failure=channels.BROWSE_DIRECTORY_FAILED,
    reply_names=(),
    failure_names=("path",),
)
BROWSE_CONVERSATIONS_REQUESTED: Final = Operation(
    request=channels.BROWSE_CONVERSATIONS_REQUESTED,
    result=channels.BROWSE_CONVERSATIONS_RESULT,
    failure=channels.BROWSE_CONVERSATIONS_FAILED,
    reply_names=(),
    failure_names=(),
)
FRAME_ADD_ENTITY_TYPE: Final = Operation(
    request=channels.FRAME_ADD_ENTITY_TYPE,
    result=channels.FRAME_ENTITY_TYPE_ADD_OK,
    failure=channels.FRAME_ENTITY_TYPE_ADD_FAILED,
    reply_names=(),
    failure_names=(),
)
FRAME_ADD_TAG_SCHEMA: Final = Operation(
    request=channels.FRAME_ADD_TAG_SCHEMA,
    result=channels.FRAME_TAG_SCHEMA_ADD_OK,
    failure=channels.FRAME_TAG_SCHEMA_ADD_FAILED,
    reply_names=(),
    failure_names=(),
)
GATHER_REQUESTED: Final = Operation(
    request=channels.GATHER_REQUESTED,
    result=channels.GATHER_COMPLETE,
    failure=channels.GATHER_FAILED,
    reply_names=("annotationId",),
    failure_names=("annotationId",),
)
GATHER_RESOURCE_REQUESTED: Final = Operation(
    request=channels.GATHER_RESOURCE_REQUESTED,
    result=channels.GATHER_RESOURCE_COMPLETE,
    failure=channels.GATHER_RESOURCE_FAILED,
    reply_names=("resourceId",),
    failure_names=("resourceId",),
)
GATHER_SUMMARY_REQUESTED: Final = Operation(
    request=channels.GATHER_SUMMARY_REQUESTED,
    result=channels.GATHER_SUMMARY_RESULT,
    failure=channels.GATHER_SUMMARY_FAILED,
    reply_names=(),
    failure_names=(),
)
GATHER_REFERENCED_BY_REQUESTED: Final = Operation(
    request=channels.GATHER_REFERENCED_BY_REQUESTED,
    result=channels.GATHER_REFERENCED_BY_RESULT,
    failure=channels.GATHER_REFERENCED_BY_FAILED,
    reply_names=(),
    failure_names=(),
)
GATHER_LIMITS_REQUESTED: Final = Operation(
    request=channels.GATHER_LIMITS_REQUESTED,
    result=channels.GATHER_LIMITS_RESULT,
    failure=channels.GATHER_LIMITS_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_CREATE: Final = Operation(
    request=channels.JOB_CREATE,
    result=channels.JOB_CREATED,
    failure=channels.JOB_CREATE_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_ASK: Final = Operation(
    request=channels.JOB_ASK,
    result=channels.JOB_ASK_OK,
    failure=channels.JOB_ASK_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_STATUS_REQUESTED: Final = Operation(
    request=channels.JOB_STATUS_REQUESTED,
    result=channels.JOB_STATUS_RESULT,
    failure=channels.JOB_STATUS_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_LIST_REQUESTED: Final = Operation(
    request=channels.JOB_LIST_REQUESTED,
    result=channels.JOB_LIST_RESULT,
    failure=channels.JOB_LIST_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_TAKE: Final = Operation(
    request=channels.JOB_TAKE,
    result=channels.JOB_TAKE_OK,
    failure=channels.JOB_TAKE_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_CLAIM: Final = Operation(
    request=channels.JOB_CLAIM,
    result=channels.JOB_CLAIMED,
    failure=channels.JOB_CLAIM_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_SETTLE: Final = Operation(
    request=channels.JOB_SETTLE,
    result=channels.JOB_SETTLE_OK,
    failure=channels.JOB_SETTLE_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_CANCEL_REQUESTED: Final = Operation(
    request=channels.JOB_CANCEL_REQUESTED,
    result=channels.JOB_CANCEL_OK,
    failure=channels.JOB_CANCEL_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_REGISTER_WORKERS: Final = Operation(
    request=channels.JOB_REGISTER_WORKERS,
    result=channels.JOB_REGISTER_WORKERS_OK,
    failure=channels.JOB_REGISTER_WORKERS_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_WORKERS_REQUESTED: Final = Operation(
    request=channels.JOB_WORKERS_REQUESTED,
    result=channels.JOB_WORKERS_RESULT,
    failure=channels.JOB_WORKERS_FAILED,
    reply_names=(),
    failure_names=(),
)
JOB_APPEND: Final = Operation(
    request=channels.JOB_APPEND,
    result=channels.JOB_APPEND_OK,
    failure=channels.JOB_APPEND_FAILED,
    reply_names=(),
    failure_names=(),
)
CONVERSATION_START_RUN: Final = Operation(
    request=channels.CONVERSATION_START_RUN,
    result=channels.CONVERSATION_START_RUN_OK,
    failure=channels.CONVERSATION_START_RUN_FAILED,
    reply_names=(),
    failure_names=(),
)
CONVERSATION_CALL_TOOLS: Final = Operation(
    request=channels.CONVERSATION_CALL_TOOLS,
    result=channels.CONVERSATION_CALL_TOOLS_OK,
    failure=channels.CONVERSATION_CALL_TOOLS_FAILED,
    reply_names=(),
    failure_names=(),
)
CONVERSATION_RETURN_TOOL: Final = Operation(
    request=channels.CONVERSATION_RETURN_TOOL,
    result=channels.CONVERSATION_RETURN_TOOL_OK,
    failure=channels.CONVERSATION_RETURN_TOOL_FAILED,
    reply_names=(),
    failure_names=(),
)
CONVERSATION_END_RUN: Final = Operation(
    request=channels.CONVERSATION_END_RUN,
    result=channels.CONVERSATION_END_RUN_OK,
    failure=channels.CONVERSATION_END_RUN_FAILED,
    reply_names=(),
    failure_names=(),
)
MARK_CREATE_REQUEST: Final = Operation(
    request=channels.MARK_CREATE_REQUEST,
    result=channels.MARK_CREATE_OK,
    failure=channels.MARK_CREATE_FAILED,
    reply_names=(),
    failure_names=(),
)
MARK_COMMIT: Final = Operation(
    request=channels.MARK_COMMIT,
    result=channels.MARK_COMMIT_OK,
    failure=channels.MARK_COMMIT_FAILED,
    reply_names=(),
    failure_names=(),
)
MARK_DELETE: Final = Operation(
    request=channels.MARK_DELETE,
    result=channels.MARK_DELETE_OK,
    failure=channels.MARK_DELETE_FAILED,
    reply_names=(),
    failure_names=(),
)
MARK_ARCHIVE: Final = Operation(
    request=channels.MARK_ARCHIVE,
    result=channels.MARK_ARCHIVE_OK,
    failure=channels.MARK_ARCHIVE_FAILED,
    reply_names=(),
    failure_names=(),
)
MARK_UNARCHIVE: Final = Operation(
    request=channels.MARK_UNARCHIVE,
    result=channels.MARK_UNARCHIVE_OK,
    failure=channels.MARK_UNARCHIVE_FAILED,
    reply_names=(),
    failure_names=(),
)
MARK_UPDATE_ENTITY_TYPES: Final = Operation(
    request=channels.MARK_UPDATE_ENTITY_TYPES,
    result=channels.MARK_UPDATE_ENTITY_TYPES_OK,
    failure=channels.MARK_UPDATE_ENTITY_TYPES_FAILED,
    reply_names=(),
    failure_names=(),
)
MARK_NAME_CONVERSATION: Final = Operation(
    request=channels.MARK_NAME_CONVERSATION,
    result=channels.MARK_NAME_CONVERSATION_OK,
    failure=channels.MARK_NAME_CONVERSATION_FAILED,
    reply_names=(),
    failure_names=(),
)
MATCH_SEARCH_REQUESTED: Final = Operation(
    request=channels.MATCH_SEARCH_REQUESTED,
    result=channels.MATCH_SEARCH_RESULTS,
    failure=channels.MATCH_SEARCH_FAILED,
    reply_names=("referenceId",),
    failure_names=("referenceId",),
)
MATCH_RESOURCES_REQUESTED: Final = Operation(
    request=channels.MATCH_RESOURCES_REQUESTED,
    result=channels.MATCH_RESOURCES_RESULT,
    failure=channels.MATCH_RESOURCES_FAILED,
    reply_names=(),
    failure_names=(),
)
MATCH_LIMITS_REQUESTED: Final = Operation(
    request=channels.MATCH_LIMITS_REQUESTED,
    result=channels.MATCH_LIMITS_RESULT,
    failure=channels.MATCH_LIMITS_FAILED,
    reply_names=(),
    failure_names=(),
)
WEAVE_REBUILD: Final = Operation(
    request=channels.WEAVE_REBUILD,
    result=channels.WEAVE_REBUILD_OK,
    failure=channels.WEAVE_REBUILD_FAILED,
    reply_names=(),
    failure_names=(),
)
YIELD_CREATE: Final = Operation(
    request=channels.YIELD_CREATE,
    result=channels.YIELD_CREATE_OK,
    failure=channels.YIELD_CREATE_FAILED,
    reply_names=(),
    failure_names=(),
)
YIELD_CLONE_PERSIST: Final = Operation(
    request=channels.YIELD_CLONE_PERSIST,
    result=channels.YIELD_CLONE_PERSIST_OK,
    failure=channels.YIELD_CLONE_PERSIST_FAILED,
    reply_names=(),
    failure_names=(),
)
YIELD_UPDATE: Final = Operation(
    request=channels.YIELD_UPDATE,
    result=channels.YIELD_UPDATE_OK,
    failure=channels.YIELD_UPDATE_FAILED,
    reply_names=(),
    failure_names=(),
)
YIELD_CLONE_CREATE: Final = Operation(
    request=channels.YIELD_CLONE_CREATE,
    result=channels.YIELD_CLONE_CREATED,
    failure=channels.YIELD_CLONE_CREATE_FAILED,
    reply_names=(),
    failure_names=(),
)
YIELD_CLONE_RESOURCE_REQUESTED: Final = Operation(
    request=channels.YIELD_CLONE_RESOURCE_REQUESTED,
    result=channels.YIELD_CLONE_RESOURCE_RESULT,
    failure=channels.YIELD_CLONE_RESOURCE_FAILED,
    reply_names=(),
    failure_names=(),
)
YIELD_CLONE_TOKEN_REQUESTED: Final = Operation(
    request=channels.YIELD_CLONE_TOKEN_REQUESTED,
    result=channels.YIELD_CLONE_TOKEN_GENERATED,
    failure=channels.YIELD_CLONE_TOKEN_FAILED,
    reply_names=(),
    failure_names=(),
)
YIELD_ADD_TURN: Final = Operation(
    request=channels.YIELD_ADD_TURN,
    result=channels.YIELD_ADD_TURN_OK,
    failure=channels.YIELD_ADD_TURN_FAILED,
    reply_names=(),
    failure_names=(),
)

# Every operation, by the name of its request channel: for code that is given a name and not a constant.
OPERATIONS: Final[Mapping[str, AnyOperation]] = MappingProxyType(
    {
        "bind:update-body": BIND_UPDATE_BODY,
        "browse:resource-requested": BROWSE_RESOURCE_REQUESTED,
        "browse:resources-requested": BROWSE_RESOURCES_REQUESTED,
        "browse:annotation-requested": BROWSE_ANNOTATION_REQUESTED,
        "browse:annotation-history-requested": BROWSE_ANNOTATION_HISTORY_REQUESTED,
        "browse:events-requested": BROWSE_EVENTS_REQUESTED,
        "browse:entity-types-requested": BROWSE_ENTITY_TYPES_REQUESTED,
        "browse:tag-schemas-requested": BROWSE_TAG_SCHEMAS_REQUESTED,
        "browse:engines-requested": BROWSE_ENGINES_REQUESTED,
        "browse:profiles-requested": BROWSE_PROFILES_REQUESTED,
        "browse:kb-requested": BROWSE_KB_REQUESTED,
        "browse:directory-requested": BROWSE_DIRECTORY_REQUESTED,
        "browse:conversations-requested": BROWSE_CONVERSATIONS_REQUESTED,
        "frame:add-entity-type": FRAME_ADD_ENTITY_TYPE,
        "frame:add-tag-schema": FRAME_ADD_TAG_SCHEMA,
        "gather:requested": GATHER_REQUESTED,
        "gather:resource-requested": GATHER_RESOURCE_REQUESTED,
        "gather:summary-requested": GATHER_SUMMARY_REQUESTED,
        "gather:referenced-by-requested": GATHER_REFERENCED_BY_REQUESTED,
        "gather:limits-requested": GATHER_LIMITS_REQUESTED,
        "job:create": JOB_CREATE,
        "job:ask": JOB_ASK,
        "job:status-requested": JOB_STATUS_REQUESTED,
        "job:list-requested": JOB_LIST_REQUESTED,
        "job:take": JOB_TAKE,
        "job:claim": JOB_CLAIM,
        "job:settle": JOB_SETTLE,
        "job:cancel-requested": JOB_CANCEL_REQUESTED,
        "job:register-workers": JOB_REGISTER_WORKERS,
        "job:workers-requested": JOB_WORKERS_REQUESTED,
        "job:append": JOB_APPEND,
        "conversation:start-run": CONVERSATION_START_RUN,
        "conversation:call-tools": CONVERSATION_CALL_TOOLS,
        "conversation:return-tool": CONVERSATION_RETURN_TOOL,
        "conversation:end-run": CONVERSATION_END_RUN,
        "mark:create-request": MARK_CREATE_REQUEST,
        "mark:commit": MARK_COMMIT,
        "mark:delete": MARK_DELETE,
        "mark:archive": MARK_ARCHIVE,
        "mark:unarchive": MARK_UNARCHIVE,
        "mark:update-entity-types": MARK_UPDATE_ENTITY_TYPES,
        "mark:name-conversation": MARK_NAME_CONVERSATION,
        "match:search-requested": MATCH_SEARCH_REQUESTED,
        "match:resources-requested": MATCH_RESOURCES_REQUESTED,
        "match:limits-requested": MATCH_LIMITS_REQUESTED,
        "weave:rebuild": WEAVE_REBUILD,
        "yield:create": YIELD_CREATE,
        "yield:clone-persist": YIELD_CLONE_PERSIST,
        "yield:update": YIELD_UPDATE,
        "yield:clone-create": YIELD_CLONE_CREATE,
        "yield:clone-resource-requested": YIELD_CLONE_RESOURCE_REQUESTED,
        "yield:clone-token-requested": YIELD_CLONE_TOKEN_REQUESTED,
        "yield:add-turn": YIELD_ADD_TURN,
    }
)

# The operations that report the limits of the models a service holds credentials for: one per
# such service, each named `<flow>:limits-requested`. A new key holder's joins by being registered.
LIMITS_OPERATIONS: Final = (
    GATHER_LIMITS_REQUESTED,
    MATCH_LIMITS_REQUESTED,
)
