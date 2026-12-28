# Generated from protocol/specs/src/client/refresh.json; do not edit.
# Regenerate: make generate (codegen/lib/cache_refresh/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""What a Xynolog client asks again for, and when.

A client's live queries answer from a cache. This table says what each event
on the bus, the reopening of a dropped stream, and an event that cannot be
read, does to it: which queries are asked for again, which are written with
what the event carries, and which are gone. And it says where in an event its
row finds what it names, and the value it carries.
"""

from collections.abc import Mapping
from dataclasses import dataclass
from types import MappingProxyType
from typing import Final, Literal, final

__all__ = [
    "CACHE_QUERIES",
    "CACHE_REFRESH",
    "CACHE_REFRESH_CHANNELS",
    "CacheQuery",
    "CacheRefresh",
    "CacheRefreshChannel",
    "CacheRefreshReach",
    "CacheRefreshTrigger",
    "CacheRefreshWay",
    "CacheRefreshWhen",
]

# The live queries a client's cache answers.
type CacheQuery = Literal[
    # A resource's description.
    "resource",
    # The annotations of a resource.
    "annotations",
    # One annotation.
    "annotation",
    # The recorded history of a resource.
    "events",
    # A page of what elsewhere refers to a resource, annotations and conversations, one per
    # resource and set of filters asked for.
    "referencedBy",
    # A list of the knowledge base's conversations, one per set of filters asked for.
    "conversations",
    # A conversation: its turns, and the runs over it with how each stands.
    "conversation",
    # A run of a model over a conversation, with each tool it called. No event says that it
    # called one: whoever is running it knows, and the run is asked for again when it ends.
    "conversationRun",
    # A list of resources, one per set of filters asked for. It is a query's answer, kept fresh
    # by what every client hears and by the events of the resources whose scope the client
    # holds, and by nothing else: a resource archived, unarchived or retagged elsewhere, by
    # someone else, does not refresh it.
    "resources",
    # The resources a text search found, one per search and set of filters asked for. A query's
    # answer like `resources`, and kept fresh by the same events and no others.
    "matchedResources",
    # The knowledge base's entity types.
    "entityTypes",
    # The knowledge base's tag schemas.
    "tagSchemas",
    # The knowledge base's engines, joined with the limits each inference key holder reports:
    # asking again asks every `<flow>:limits-requested` operation of the registry again too.
    "engines",
]

CACHE_QUERIES: Final[tuple[CacheQuery, ...]] = (
    "resource",
    "annotations",
    "annotation",
    "events",
    "referencedBy",
    "conversations",
    "conversation",
    "conversationRun",
    "resources",
    "matchedResources",
    "entityTypes",
    "tagSchemas",
    "engines",
)

# Which of a split channel's two kinds of event a row is for.
type CacheRefreshWhen = Literal["enriched", "unenriched"]

# `subject`: the keys the event names. `held`: every key the client holds.
type CacheRefreshReach = Literal["subject", "held"]

# What each trigger is: a channel whose events are it; `reopened`, the
# stream open again after a drop; or `unreadable`, an event on one of the
# table's channels that cannot be read.
type CacheRefreshTrigger = Literal[
    "reopened",
    "unreadable",
    "bus:resume-gap",
    "mark:added",
    "mark:removed",
    "mark:delete-ok",
    "mark:body-updated",
    "mark:entity-tag-added",
    "mark:entity-tag-removed",
    "mark:archived",
    "mark:unarchived",
    "yield:created",
    "yield:updated",
    "yield:cloned",
    "yield:moved",
    "yield:representation-added",
    "yield:representation-removed",
    "yield:turn-added",
    "mark:conversation-named",
    "conversation:run-started",
    "conversation:run-ended",
    "frame:entity-type-added",
    "frame:tag-schema-added",
]

# The triggers that are channels of the bus.
type CacheRefreshChannel = Literal[
    "bus:resume-gap",
    "mark:added",
    "mark:removed",
    "mark:delete-ok",
    "mark:body-updated",
    "mark:entity-tag-added",
    "mark:entity-tag-removed",
    "mark:archived",
    "mark:unarchived",
    "yield:created",
    "yield:updated",
    "yield:cloned",
    "yield:moved",
    "yield:representation-added",
    "yield:representation-removed",
    "yield:turn-added",
    "mark:conversation-named",
    "conversation:run-started",
    "conversation:run-ended",
    "frame:entity-type-added",
    "frame:tag-schema-added",
]

CACHE_REFRESH_CHANNELS: Final[tuple[CacheRefreshChannel, ...]] = (
    "bus:resume-gap",
    "mark:added",
    "mark:removed",
    "mark:delete-ok",
    "mark:body-updated",
    "mark:entity-tag-added",
    "mark:entity-tag-removed",
    "mark:archived",
    "mark:unarchived",
    "yield:created",
    "yield:updated",
    "yield:cloned",
    "yield:moved",
    "yield:representation-added",
    "yield:representation-removed",
    "yield:turn-added",
    "mark:conversation-named",
    "conversation:run-started",
    "conversation:run-ended",
    "frame:entity-type-added",
    "frame:tag-schema-added",
)

# A way to a member of an event (the frame's payload): the names of the
# members it is within, and its own.
type CacheRefreshWay = tuple[str, ...]


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class CacheRefresh:
    """What one trigger does to the cache."""

    reach: CacheRefreshReach
    names_resource: CacheRefreshWay | None = None
    """The way to the resource a `subject` row reaches (a ResourceId)."""
    names_annotation: CacheRefreshWay | None = None
    """The way to the annotation a `subject` row reaches (an AnnotationId)."""
    names_conversation: CacheRefreshWay | None = None
    """The way to the conversation a `subject` row reaches (a ConversationId)."""
    names_run: CacheRefreshWay | None = None
    """The way to the run a `subject` row reaches (a RunId)."""
    carries: CacheRefreshWay | None = None
    """The way to the value the row writes (an Annotation). On a split channel, its presence is what makes an event enriched."""
    refetches: tuple[CacheQuery, ...] = ()
    """Asked for again, the value shown meanwhile."""
    writes: tuple[CacheQuery, ...] = ()
    """Written with the value the event carries."""
    removes: tuple[CacheQuery, ...] = ()
    """Gone: the key fails as `bus.not-found`."""
    when: CacheRefreshWhen | None = None


CACHE_REFRESH: Final[Mapping[CacheRefreshTrigger, tuple[CacheRefresh, ...]]] = MappingProxyType(
    {
        # The stream is open again after a drop. Events every client hears carry no position, so
        # the ones published meanwhile are lost and nothing replays them: the client asks again
        # for everything they feed. What a resource's own scope feeds needs nothing here: its
        # events are replayed from where the client left off, or `bus:resume-gap` says they
        # could not be.
        "reopened": (
            CacheRefresh(
                reach="held",
                refetches=(
                    "resources",
                    "matchedResources",
                    "resource",
                    "conversations",
                    "conversation",
                    "conversationRun",
                    "entityTypes",
                    "tagSchemas",
                    "engines",
                ),
            ),
        ),
        # A frame on a channel of this table that its reading refuses, or one a member of which
        # the row names is present and is not what it names: something changed and nothing says
        # what, so every key held is asked for again, as after a gap.
        "unreadable": (
            CacheRefresh(
                reach="held",
                refetches=(
                    "resource",
                    "annotations",
                    "annotation",
                    "events",
                    "referencedBy",
                    "conversations",
                    "conversation",
                    "conversationRun",
                    "resources",
                    "matchedResources",
                    "entityTypes",
                    "tagSchemas",
                    "engines",
                ),
            ),
        ),
        # The gateway could not replay what a scope missed, or the stream carries the scope for
        # the first time and something may have been recorded before it did: everything held of
        # that resource, and of its annotations, is asked for again.
        "bus:resume-gap": (
            CacheRefresh(
                reach="subject", names_resource=("scope",), refetches=("annotations", "annotation", "resource", "events", "referencedBy")
            ),
        ),
        # An annotation was added to the resource.
        "mark:added": (CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("annotations", "events")),),
        # An annotation was removed from the resource.
        "mark:removed": (
            CacheRefresh(
                reach="subject",
                names_resource=("resourceId",),
                names_annotation=("payload", "annotationId"),
                refetches=("annotations", "events"),
                removes=("annotation",),
            ),
        ),
        # The reply to this client's own deletion: the annotation is gone whether or not the
        # client holds the scope that would tell it so.
        "mark:delete-ok": (CacheRefresh(reach="subject", names_annotation=("response", "annotationId"), removes=("annotation",)),),
        # enriched: An annotation's body changed, and the event carries the annotation as it now
        # is. unenriched: An annotation's body changed, and the event could not say what it now
        # is.
        "mark:body-updated": (
            CacheRefresh(
                reach="subject",
                names_resource=("resourceId",),
                names_annotation=("annotation", "id"),
                carries=("annotation",),
                refetches=("events",),
                writes=("annotations", "annotation"),
                when="enriched",
            ),
            CacheRefresh(
                reach="subject",
                names_resource=("resourceId",),
                names_annotation=("payload", "annotationId"),
                refetches=("annotations", "annotation", "events"),
                when="unenriched",
            ),
        ),
        # An entity tag was added to the resource.
        "mark:entity-tag-added": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("annotations", "resource", "events")),
        ),
        # An entity tag was removed from the resource.
        "mark:entity-tag-removed": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("annotations", "resource", "events")),
        ),
        # The resource was archived, which its description states and lists filter on.
        "mark:archived": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("resource", "resources", "matchedResources")),
        ),
        # The resource was unarchived.
        "mark:unarchived": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("resource", "resources", "matchedResources")),
        ),
        # A resource was created.
        "yield:created": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("resource", "resources", "matchedResources")),
        ),
        # A resource was updated.
        "yield:updated": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("resource", "resources", "matchedResources")),
        ),
        # A resource was created as a clone.
        "yield:cloned": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("resource", "resources", "matchedResources")),
        ),
        # A resource was renamed or moved.
        "yield:moved": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("resource", "resources", "matchedResources")),
        ),
        # A representation was added to the resource, which its description lists.
        "yield:representation-added": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("resource", "resources", "matchedResources")),
        ),
        # A representation was removed from the resource.
        "yield:representation-removed": (
            CacheRefresh(reach="subject", names_resource=("resourceId",), refetches=("resource", "resources", "matchedResources")),
        ),
        # A turn joined the conversation, which may be its first. It ends the run that made it,
        # when one did.
        "yield:turn-added": (
            CacheRefresh(
                reach="subject",
                names_conversation=("payload", "conversationId"),
                names_run=("payload", "runId"),
                refetches=("conversations", "conversation", "conversationRun"),
            ),
        ),
        # The conversation was named.
        "mark:conversation-named": (
            CacheRefresh(reach="subject", names_conversation=("payload", "conversationId"), refetches=("conversations", "conversation")),
        ),
        # A model is being given the conversation to answer. A list of conversations says
        # nothing of runs.
        "conversation:run-started": (
            CacheRefresh(
                reach="subject",
                names_conversation=("payload", "conversationId"),
                names_run=("payload", "runId"),
                refetches=("conversation", "conversationRun"),
            ),
        ),
        # A run ended with no answer.
        "conversation:run-ended": (
            CacheRefresh(
                reach="subject",
                names_conversation=("payload", "conversationId"),
                names_run=("payload", "runId"),
                refetches=("conversation", "conversationRun"),
            ),
        ),
        # An entity type was added to the knowledge base.
        "frame:entity-type-added": (CacheRefresh(reach="subject", refetches=("entityTypes",)),),
        # A tag schema was added to the knowledge base.
        "frame:tag-schema-added": (CacheRefresh(reach="subject", refetches=("tagSchemas",)),),
    }
)
