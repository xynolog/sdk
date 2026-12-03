-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WeaverFolded (WeaverFolded (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data WeaverFolded = WeaverFolded
  { weaverFoldedComment :: Text,
    weaverFoldedEvents :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON WeaverFolded where parseJSON = withObject "WeaverFolded" (\fields -> WeaverFolded <$> (fields .: "$comment") <*> (fields .: "events"))

instance ToJSON WeaverFolded where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (weaverFoldedComment value))], [("events", toJSON (weaverFoldedEvents value))]]))
