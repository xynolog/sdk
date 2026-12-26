-- Generated from protocol/specs/src/client/refresh.json; do not edit.
-- Regenerate: make generate (codegen/lib/cache_refresh/haskell.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.CacheRefresh (Query (..), ResourceValue, AnnotationsValue, AnnotationValue, EventsValue, ReferencedByValue, ConversationsValue, ConversationValue, ConversationRunValue, ResourcesValue, MatchedResourcesValue, EntityTypesValue, TagSchemasValue, EnginesValue, Reach (..), Ways (..), Row (..), rows, channels, reopened, unreadable) where

import Data.Text (Text)
import Xynolog.Internal.Generated.Models.Annotation (Annotation)
import Xynolog.Internal.Generated.Models.AttributedEvent (AttributedEvent)
import Xynolog.Internal.Generated.Models.Conversation (Conversation)
import Xynolog.Internal.Generated.Models.ConversationRunDetail (ConversationRunDetail)
import Xynolog.Internal.Generated.Models.EngineEntry (EngineEntry)
import Xynolog.Internal.Generated.Models.GetAnnotationsResponse (GetAnnotationsResponse)
import Xynolog.Internal.Generated.Models.GetReferencedByResponse (GetReferencedByResponse)
import Xynolog.Internal.Generated.Models.ListConversationsResponse (ListConversationsResponse)
import Xynolog.Internal.Generated.Models.ListResourcesResponse (ListResourcesResponse)
import Xynolog.Internal.Generated.Models.MatchResourcesResponse (MatchResourcesResponse)
import Xynolog.Internal.Generated.Models.ResourceDescriptor (ResourceDescriptor)
import Xynolog.Internal.Generated.Models.TagSchema (TagSchema)

data Query = Resource | Annotations | Annotation | Events | ReferencedBy | Conversations | Conversation | ConversationRun | Resources | MatchedResources | EntityTypes | TagSchemas | Engines deriving (Eq, Ord, Show, Enum, Bounded)

-- | The type of the value each live query's cache holds for a key: the table's \`value\`, a component or a member
-- within one.
type ResourceValue = ResourceDescriptor

type AnnotationsValue = GetAnnotationsResponse

type AnnotationValue = Annotation

type EventsValue = [AttributedEvent]

type ReferencedByValue = GetReferencedByResponse

type ConversationsValue = ListConversationsResponse

type ConversationValue = Conversation

type ConversationRunValue = ConversationRunDetail

type ResourcesValue = ListResourcesResponse

type MatchedResourcesValue = MatchResourcesResponse

type EntityTypesValue = [Text]

type TagSchemasValue = [TagSchema]

type EnginesValue = [EngineEntry]

data Reach = Subject | Held deriving (Eq, Show)

-- | Where in its event a row finds the resource, annotation, conversation and run it names, and the value it carries.
data Ways = Ways (Maybe [Text]) (Maybe [Text]) (Maybe [Text]) (Maybe [Text]) (Maybe [Text]) deriving (Eq, Show)

data Row = Row Text (Maybe Text) Reach Ways [Query] [Query] [Query] deriving (Eq, Show)

rows :: [Row]
rows = [Row "reopened" Nothing Held (Ways Nothing Nothing Nothing Nothing Nothing) [Resources, MatchedResources, Resource, Conversations, Conversation, ConversationRun, EntityTypes, TagSchemas, Engines] [] [], Row "unreadable" Nothing Held (Ways Nothing Nothing Nothing Nothing Nothing) [Resource, Annotations, Annotation, Events, ReferencedBy, Conversations, Conversation, ConversationRun, Resources, MatchedResources, EntityTypes, TagSchemas, Engines] [] [], Row "bus:resume-gap" Nothing Subject (Ways (Just ["scope"]) Nothing Nothing Nothing Nothing) [Annotations, Annotation, Resource, Events, ReferencedBy] [] [], Row "mark:added" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Annotations, Events] [] [], Row "mark:removed" Nothing Subject (Ways (Just ["resourceId"]) (Just ["payload", "annotationId"]) Nothing Nothing Nothing) [Annotations, Events] [] [Annotation], Row "mark:delete-ok" Nothing Subject (Ways Nothing (Just ["response", "annotationId"]) Nothing Nothing Nothing) [] [] [Annotation], Row "mark:body-updated" (Just "enriched") Subject (Ways (Just ["resourceId"]) (Just ["annotation", "id"]) Nothing Nothing (Just ["annotation"])) [Events] [Annotations, Annotation] [], Row "mark:body-updated" (Just "unenriched") Subject (Ways (Just ["resourceId"]) (Just ["payload", "annotationId"]) Nothing Nothing Nothing) [Annotations, Annotation, Events] [] [], Row "mark:entity-tag-added" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Annotations, Resource, Events] [] [], Row "mark:entity-tag-removed" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Annotations, Resource, Events] [] [], Row "mark:archived" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Resource, Resources, MatchedResources] [] [], Row "mark:unarchived" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Resource, Resources, MatchedResources] [] [], Row "yield:created" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Resource, Resources, MatchedResources] [] [], Row "yield:updated" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Resource, Resources, MatchedResources] [] [], Row "yield:cloned" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Resource, Resources, MatchedResources] [] [], Row "yield:moved" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Resource, Resources, MatchedResources] [] [], Row "yield:representation-added" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Resource, Resources, MatchedResources] [] [], Row "yield:representation-removed" Nothing Subject (Ways (Just ["resourceId"]) Nothing Nothing Nothing Nothing) [Resource, Resources, MatchedResources] [] [], Row "yield:turn-added" Nothing Subject (Ways Nothing Nothing (Just ["payload", "conversationId"]) (Just ["payload", "runId"]) Nothing) [Conversations, Conversation, ConversationRun] [] [], Row "mark:conversation-named" Nothing Subject (Ways Nothing Nothing (Just ["payload", "conversationId"]) Nothing Nothing) [Conversations, Conversation] [] [], Row "conversation:run-started" Nothing Subject (Ways Nothing Nothing (Just ["payload", "conversationId"]) (Just ["payload", "runId"]) Nothing) [Conversation, ConversationRun] [] [], Row "conversation:run-ended" Nothing Subject (Ways Nothing Nothing (Just ["payload", "conversationId"]) (Just ["payload", "runId"]) Nothing) [Conversation, ConversationRun] [] [], Row "frame:entity-type-added" Nothing Subject (Ways Nothing Nothing Nothing Nothing Nothing) [EntityTypes] [] [], Row "frame:tag-schema-added" Nothing Subject (Ways Nothing Nothing Nothing Nothing Nothing) [TagSchemas] [] []]

-- | The triggers that are channels of the bus.
channels :: [Text]
channels = ["bus:resume-gap", "mark:added", "mark:removed", "mark:delete-ok", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "yield:created", "yield:updated", "yield:cloned", "yield:moved", "yield:representation-added", "yield:representation-removed", "yield:turn-added", "mark:conversation-named", "conversation:run-started", "conversation:run-ended", "frame:entity-type-added", "frame:tag-schema-added"]

reopened, unreadable :: Text
reopened = "reopened"
unreadable = "unreadable"
