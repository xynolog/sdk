-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WeaverFolded (WeaverFolded (..), WeaverFoldedFollowsItem (..), weaverFoldedFollowsItemText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data WeaverFolded = WeaverFolded
  { weaverFoldedComment :: Text,
    weaverFoldedFollows :: [WeaverFoldedFollowsItem],
    weaverFoldedEvents :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON WeaverFolded where parseJSON = withObject "WeaverFolded" (\fields -> WeaverFolded <$> (fields .: "$comment") <*> (fields .: "follows") <*> (fields .: "events"))

instance ToJSON WeaverFolded where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (weaverFoldedComment value))], [("follows", toJSON (weaverFoldedFollows value))], [("events", toJSON (weaverFoldedEvents value))]]))

data WeaverFoldedFollowsItem = WeaverFoldedFollowsItemResource | WeaverFoldedFollowsItemVocabulary | WeaverFoldedFollowsItemPrincipal | WeaverFoldedFollowsItemConversation deriving (Eq, Show)

instance FromJSON WeaverFoldedFollowsItem where parseJSON = \value -> if value == String "resource" then pure WeaverFoldedFollowsItemResource else if value == String "vocabulary" then pure WeaverFoldedFollowsItemVocabulary else if value == String "principal" then pure WeaverFoldedFollowsItemPrincipal else if value == String "conversation" then pure WeaverFoldedFollowsItemConversation else fail "unknown enumeration member"

instance ToJSON WeaverFoldedFollowsItem where
  toJSON WeaverFoldedFollowsItemResource = String "resource"
  toJSON WeaverFoldedFollowsItemVocabulary = String "vocabulary"
  toJSON WeaverFoldedFollowsItemPrincipal = String "principal"
  toJSON WeaverFoldedFollowsItemConversation = String "conversation"

weaverFoldedFollowsItemText :: WeaverFoldedFollowsItem -> Text
weaverFoldedFollowsItemText WeaverFoldedFollowsItemResource = "resource"
weaverFoldedFollowsItemText WeaverFoldedFollowsItemVocabulary = "vocabulary"
weaverFoldedFollowsItemText WeaverFoldedFollowsItemPrincipal = "principal"
weaverFoldedFollowsItemText WeaverFoldedFollowsItemConversation = "conversation"
