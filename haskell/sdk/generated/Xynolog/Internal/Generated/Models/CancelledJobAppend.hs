-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.CancelledJobAppend (CancelledJobAppend (..), CancelledJobAppendType (..), cancelledJobAppendTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobCancelledPayload
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data CancelledJobAppend = CancelledJobAppend
  { cancelledJobAppendType :: CancelledJobAppendType,
    cancelledJobAppendPayload :: JobCancelledPayload
  }
  deriving (Eq, Show)

instance FromJSON CancelledJobAppend where parseJSON = checked "CancelledJobAppend" $ withObject "CancelledJobAppend" (\fields -> CancelledJobAppend <$> (fields .: "type") <*> (fields .: "payload"))

instance ToJSON CancelledJobAppend where toJSON value = Object (KM.fromList (concat [[("type", toJSON (cancelledJobAppendType value))], [("payload", toJSON (cancelledJobAppendPayload value))]]))

instance Held CancelledJobAppend where heldAs _ = Component "CancelledJobAppend"

data CancelledJobAppendType = CancelledJobAppendTypeJobCancelled deriving (Eq, Show)

instance FromJSON CancelledJobAppendType where parseJSON = \value -> if value == String "job:cancelled" then pure CancelledJobAppendTypeJobCancelled else fail "unknown enumeration member"

instance ToJSON CancelledJobAppendType where toJSON CancelledJobAppendTypeJobCancelled = String "job:cancelled"

cancelledJobAppendTypeText :: CancelledJobAppendType -> Text
cancelledJobAppendTypeText CancelledJobAppendTypeJobCancelled = "job:cancelled"
