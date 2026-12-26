-- Generated from protocol/specs/src/client/refresh.json; do not edit.
-- Regenerate: make generate (codegen/lib/cache_refresh/haskell.ml)
{-# LANGUAGE OverloadedStrings #-}

module LiveQueries (LiveQuery (..)) where

import Data.Aeson (FromJSON (..), withText)

data LiveQuery = Resource | Annotations | Annotation | Events | ReferencedBy | Conversations | Conversation | ConversationRun | Resources | MatchedResources | EntityTypes | TagSchemas | Engines deriving (Eq, Show)

instance FromJSON LiveQuery where
  parseJSON = withText "LiveQuery" $ \value -> case value of
    "resource" -> pure Resource
    "annotations" -> pure Annotations
    "annotation" -> pure Annotation
    "events" -> pure Events
    "referencedBy" -> pure ReferencedBy
    "conversations" -> pure Conversations
    "conversation" -> pure Conversation
    "conversationRun" -> pure ConversationRun
    "resources" -> pure Resources
    "matchedResources" -> pure MatchedResources
    "entityTypes" -> pure EntityTypes
    "tagSchemas" -> pure TagSchemas
    "engines" -> pure Engines
    _ -> fail "unknown live query"
