-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobEventKind (JobEventKind (..), jobEventKindText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobEventKind = JobEventKindCreated | JobEventKindProgress | JobEventKindFailed | JobEventKindRefused | JobEventKindComplete deriving (Eq, Show)

instance FromJSON JobEventKind where parseJSON = checked "JobEventKind" $ \value -> if value == String "created" then pure JobEventKindCreated else if value == String "progress" then pure JobEventKindProgress else if value == String "failed" then pure JobEventKindFailed else if value == String "refused" then pure JobEventKindRefused else if value == String "complete" then pure JobEventKindComplete else fail "unknown enumeration member"

instance ToJSON JobEventKind where
  toJSON JobEventKindCreated = String "created"
  toJSON JobEventKindProgress = String "progress"
  toJSON JobEventKindFailed = String "failed"
  toJSON JobEventKindRefused = String "refused"
  toJSON JobEventKindComplete = String "complete"

jobEventKindText :: JobEventKind -> Text
jobEventKindText JobEventKindCreated = "created"
jobEventKindText JobEventKindProgress = "progress"
jobEventKindText JobEventKindFailed = "failed"
jobEventKindText JobEventKindRefused = "refused"
jobEventKindText JobEventKindComplete = "complete"

instance Held JobEventKind where heldAs _ = Component "JobEventKind"
