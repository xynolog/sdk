-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ReleasedJobAppend (ReleasedJobAppend (..), ReleasedJobAppendType (..), releasedJobAppendTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobReleasedPayload
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ReleasedJobAppend = ReleasedJobAppend
  { releasedJobAppendType :: ReleasedJobAppendType,
    releasedJobAppendPayload :: JobReleasedPayload
  }
  deriving (Eq, Show)

instance FromJSON ReleasedJobAppend where parseJSON = checked "ReleasedJobAppend" $ withObject "ReleasedJobAppend" (\fields -> ReleasedJobAppend <$> (fields .: "type") <*> (fields .: "payload"))

instance ToJSON ReleasedJobAppend where toJSON value = Object (KM.fromList (concat [[("type", toJSON (releasedJobAppendType value))], [("payload", toJSON (releasedJobAppendPayload value))]]))

instance Held ReleasedJobAppend where heldAs _ = Component "ReleasedJobAppend"

data ReleasedJobAppendType = ReleasedJobAppendTypeJobReleased deriving (Eq, Show)

instance FromJSON ReleasedJobAppendType where parseJSON = \value -> if value == String "job:released" then pure ReleasedJobAppendTypeJobReleased else fail "unknown enumeration member"

instance ToJSON ReleasedJobAppendType where toJSON ReleasedJobAppendTypeJobReleased = String "job:released"

releasedJobAppendTypeText :: ReleasedJobAppendType -> Text
releasedJobAppendTypeText ReleasedJobAppendTypeJobReleased = "job:released"
