-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.FailedJobAppend (FailedJobAppend (..), FailedJobAppendType (..), failedJobAppendTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobFailedPayload
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data FailedJobAppend = FailedJobAppend
  { failedJobAppendType :: FailedJobAppendType,
    failedJobAppendPayload :: JobFailedPayload
  }
  deriving (Eq, Show)

instance FromJSON FailedJobAppend where parseJSON = checked "FailedJobAppend" $ withObject "FailedJobAppend" (\fields -> FailedJobAppend <$> (fields .: "type") <*> (fields .: "payload"))

instance ToJSON FailedJobAppend where toJSON value = Object (KM.fromList (concat [[("type", toJSON (failedJobAppendType value))], [("payload", toJSON (failedJobAppendPayload value))]]))

instance Held FailedJobAppend where heldAs _ = Component "FailedJobAppend"

data FailedJobAppendType = FailedJobAppendTypeJobFailed deriving (Eq, Show)

instance FromJSON FailedJobAppendType where parseJSON = \value -> if value == String "job:failed" then pure FailedJobAppendTypeJobFailed else fail "unknown enumeration member"

instance ToJSON FailedJobAppendType where toJSON FailedJobAppendTypeJobFailed = String "job:failed"

failedJobAppendTypeText :: FailedJobAppendType -> Text
failedJobAppendTypeText FailedJobAppendTypeJobFailed = "job:failed"
