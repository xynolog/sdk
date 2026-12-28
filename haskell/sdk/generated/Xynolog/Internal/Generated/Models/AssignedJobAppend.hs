-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AssignedJobAppend (AssignedJobAppend (..), AssignedJobAppendType (..), assignedJobAppendTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAssignedPayload
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AssignedJobAppend = AssignedJobAppend
  { assignedJobAppendType :: AssignedJobAppendType,
    assignedJobAppendPayload :: JobAssignedPayload
  }
  deriving (Eq, Show)

instance FromJSON AssignedJobAppend where parseJSON = checked "AssignedJobAppend" $ withObject "AssignedJobAppend" (\fields -> AssignedJobAppend <$> (fields .: "type") <*> (fields .: "payload"))

instance ToJSON AssignedJobAppend where toJSON value = Object (KM.fromList (concat [[("type", toJSON (assignedJobAppendType value))], [("payload", toJSON (assignedJobAppendPayload value))]]))

instance Held AssignedJobAppend where heldAs _ = Component "AssignedJobAppend"

data AssignedJobAppendType = AssignedJobAppendTypeJobAssigned deriving (Eq, Show)

instance FromJSON AssignedJobAppendType where parseJSON = \value -> if value == String "job:assigned" then pure AssignedJobAppendTypeJobAssigned else fail "unknown enumeration member"

instance ToJSON AssignedJobAppendType where toJSON AssignedJobAppendTypeJobAssigned = String "job:assigned"

assignedJobAppendTypeText :: AssignedJobAppendType -> Text
assignedJobAppendTypeText AssignedJobAppendTypeJobAssigned = "job:assigned"
