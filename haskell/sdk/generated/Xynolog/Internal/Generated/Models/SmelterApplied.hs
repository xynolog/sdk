-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.SmelterApplied (SmelterApplied (..), SmelterAppliedFollowsItem (..), smelterAppliedFollowsItemText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data SmelterApplied = SmelterApplied
  { smelterAppliedComment :: Text,
    smelterAppliedFollows :: [SmelterAppliedFollowsItem],
    smelterAppliedEvents :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SmelterApplied where parseJSON = withObject "SmelterApplied" (\fields -> SmelterApplied <$> (fields .: "$comment") <*> (fields .: "follows") <*> (fields .: "events"))

instance ToJSON SmelterApplied where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (smelterAppliedComment value))], [("follows", toJSON (smelterAppliedFollows value))], [("events", toJSON (smelterAppliedEvents value))]]))

data SmelterAppliedFollowsItem = SmelterAppliedFollowsItemResource | SmelterAppliedFollowsItemVocabulary | SmelterAppliedFollowsItemPrincipal | SmelterAppliedFollowsItemConversation deriving (Eq, Show)

instance FromJSON SmelterAppliedFollowsItem where parseJSON = \value -> if value == String "resource" then pure SmelterAppliedFollowsItemResource else if value == String "vocabulary" then pure SmelterAppliedFollowsItemVocabulary else if value == String "principal" then pure SmelterAppliedFollowsItemPrincipal else if value == String "conversation" then pure SmelterAppliedFollowsItemConversation else fail "unknown enumeration member"

instance ToJSON SmelterAppliedFollowsItem where
  toJSON SmelterAppliedFollowsItemResource = String "resource"
  toJSON SmelterAppliedFollowsItemVocabulary = String "vocabulary"
  toJSON SmelterAppliedFollowsItemPrincipal = String "principal"
  toJSON SmelterAppliedFollowsItemConversation = String "conversation"

smelterAppliedFollowsItemText :: SmelterAppliedFollowsItem -> Text
smelterAppliedFollowsItemText SmelterAppliedFollowsItemResource = "resource"
smelterAppliedFollowsItemText SmelterAppliedFollowsItemVocabulary = "vocabulary"
smelterAppliedFollowsItemText SmelterAppliedFollowsItemPrincipal = "principal"
smelterAppliedFollowsItemText SmelterAppliedFollowsItemConversation = "conversation"
