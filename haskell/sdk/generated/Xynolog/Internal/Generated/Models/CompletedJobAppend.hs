-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.CompletedJobAppend (CompletedJobAppend (..), CompletedJobAppendType (..), completedJobAppendTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobCompletedPayload
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data CompletedJobAppend = CompletedJobAppend
  { completedJobAppendType :: CompletedJobAppendType,
    completedJobAppendPayload :: JobCompletedPayload
  }
  deriving (Eq, Show)

instance FromJSON CompletedJobAppend where parseJSON = checked "CompletedJobAppend" $ withObject "CompletedJobAppend" (\fields -> CompletedJobAppend <$> (fields .: "type") <*> (fields .: "payload"))

instance ToJSON CompletedJobAppend where toJSON value = Object (KM.fromList (concat [[("type", toJSON (completedJobAppendType value))], [("payload", toJSON (completedJobAppendPayload value))]]))

instance Held CompletedJobAppend where heldAs _ = Component "CompletedJobAppend"

data CompletedJobAppendType = CompletedJobAppendTypeJobCompleted deriving (Eq, Show)

instance FromJSON CompletedJobAppendType where parseJSON = \value -> if value == String "job:completed" then pure CompletedJobAppendTypeJobCompleted else fail "unknown enumeration member"

instance ToJSON CompletedJobAppendType where toJSON CompletedJobAppendTypeJobCompleted = String "job:completed"

completedJobAppendTypeText :: CompletedJobAppendType -> Text
completedJobAppendTypeText CompletedJobAppendTypeJobCompleted = "job:completed"
