-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.CancelAcceptedJobAppend (CancelAcceptedJobAppend (..), CancelAcceptedJobAppendType (..), cancelAcceptedJobAppendTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobCancelAcceptedPayload
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data CancelAcceptedJobAppend = CancelAcceptedJobAppend
  { cancelAcceptedJobAppendType :: CancelAcceptedJobAppendType,
    cancelAcceptedJobAppendPayload :: JobCancelAcceptedPayload
  }
  deriving (Eq, Show)

instance FromJSON CancelAcceptedJobAppend where parseJSON = checked "CancelAcceptedJobAppend" $ withObject "CancelAcceptedJobAppend" (\fields -> CancelAcceptedJobAppend <$> (fields .: "type") <*> (fields .: "payload"))

instance ToJSON CancelAcceptedJobAppend where toJSON value = Object (KM.fromList (concat [[("type", toJSON (cancelAcceptedJobAppendType value))], [("payload", toJSON (cancelAcceptedJobAppendPayload value))]]))

instance Held CancelAcceptedJobAppend where heldAs _ = Component "CancelAcceptedJobAppend"

data CancelAcceptedJobAppendType = CancelAcceptedJobAppendTypeJobCancelAccepted deriving (Eq, Show)

instance FromJSON CancelAcceptedJobAppendType where parseJSON = \value -> if value == String "job:cancel-accepted" then pure CancelAcceptedJobAppendTypeJobCancelAccepted else fail "unknown enumeration member"

instance ToJSON CancelAcceptedJobAppendType where toJSON CancelAcceptedJobAppendTypeJobCancelAccepted = String "job:cancel-accepted"

cancelAcceptedJobAppendTypeText :: CancelAcceptedJobAppendType -> Text
cancelAcceptedJobAppendTypeText CancelAcceptedJobAppendTypeJobCancelAccepted = "job:cancel-accepted"
