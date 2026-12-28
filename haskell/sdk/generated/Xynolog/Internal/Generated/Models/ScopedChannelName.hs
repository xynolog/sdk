-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ScopedChannelName (ScopedChannelName (..), scopedChannelNameText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ScopedChannelName = ScopedChannelNameYieldRepresentationAdded | ScopedChannelNameYieldRepresentationRemoved | ScopedChannelNameMarkAdded | ScopedChannelNameMarkRemoved | ScopedChannelNameMarkBodyUpdated | ScopedChannelNameMarkEntityTagAdded | ScopedChannelNameMarkEntityTagRemoved | ScopedChannelNameMarkArchived | ScopedChannelNameMarkUnarchived | ScopedChannelNameJobAssigned | ScopedChannelNameJobCancelAccepted | ScopedChannelNameJobReleased | ScopedChannelNameJobCompleted | ScopedChannelNameJobFailed | ScopedChannelNameJobCancelled deriving (Eq, Show)

instance FromJSON ScopedChannelName where parseJSON = checked "ScopedChannelName" $ \value -> if value == String "yield:representation-added" then pure ScopedChannelNameYieldRepresentationAdded else if value == String "yield:representation-removed" then pure ScopedChannelNameYieldRepresentationRemoved else if value == String "mark:added" then pure ScopedChannelNameMarkAdded else if value == String "mark:removed" then pure ScopedChannelNameMarkRemoved else if value == String "mark:body-updated" then pure ScopedChannelNameMarkBodyUpdated else if value == String "mark:entity-tag-added" then pure ScopedChannelNameMarkEntityTagAdded else if value == String "mark:entity-tag-removed" then pure ScopedChannelNameMarkEntityTagRemoved else if value == String "mark:archived" then pure ScopedChannelNameMarkArchived else if value == String "mark:unarchived" then pure ScopedChannelNameMarkUnarchived else if value == String "job:assigned" then pure ScopedChannelNameJobAssigned else if value == String "job:cancel-accepted" then pure ScopedChannelNameJobCancelAccepted else if value == String "job:released" then pure ScopedChannelNameJobReleased else if value == String "job:completed" then pure ScopedChannelNameJobCompleted else if value == String "job:failed" then pure ScopedChannelNameJobFailed else if value == String "job:cancelled" then pure ScopedChannelNameJobCancelled else fail "unknown enumeration member"

instance ToJSON ScopedChannelName where
  toJSON ScopedChannelNameYieldRepresentationAdded = String "yield:representation-added"
  toJSON ScopedChannelNameYieldRepresentationRemoved = String "yield:representation-removed"
  toJSON ScopedChannelNameMarkAdded = String "mark:added"
  toJSON ScopedChannelNameMarkRemoved = String "mark:removed"
  toJSON ScopedChannelNameMarkBodyUpdated = String "mark:body-updated"
  toJSON ScopedChannelNameMarkEntityTagAdded = String "mark:entity-tag-added"
  toJSON ScopedChannelNameMarkEntityTagRemoved = String "mark:entity-tag-removed"
  toJSON ScopedChannelNameMarkArchived = String "mark:archived"
  toJSON ScopedChannelNameMarkUnarchived = String "mark:unarchived"
  toJSON ScopedChannelNameJobAssigned = String "job:assigned"
  toJSON ScopedChannelNameJobCancelAccepted = String "job:cancel-accepted"
  toJSON ScopedChannelNameJobReleased = String "job:released"
  toJSON ScopedChannelNameJobCompleted = String "job:completed"
  toJSON ScopedChannelNameJobFailed = String "job:failed"
  toJSON ScopedChannelNameJobCancelled = String "job:cancelled"

scopedChannelNameText :: ScopedChannelName -> Text
scopedChannelNameText ScopedChannelNameYieldRepresentationAdded = "yield:representation-added"
scopedChannelNameText ScopedChannelNameYieldRepresentationRemoved = "yield:representation-removed"
scopedChannelNameText ScopedChannelNameMarkAdded = "mark:added"
scopedChannelNameText ScopedChannelNameMarkRemoved = "mark:removed"
scopedChannelNameText ScopedChannelNameMarkBodyUpdated = "mark:body-updated"
scopedChannelNameText ScopedChannelNameMarkEntityTagAdded = "mark:entity-tag-added"
scopedChannelNameText ScopedChannelNameMarkEntityTagRemoved = "mark:entity-tag-removed"
scopedChannelNameText ScopedChannelNameMarkArchived = "mark:archived"
scopedChannelNameText ScopedChannelNameMarkUnarchived = "mark:unarchived"
scopedChannelNameText ScopedChannelNameJobAssigned = "job:assigned"
scopedChannelNameText ScopedChannelNameJobCancelAccepted = "job:cancel-accepted"
scopedChannelNameText ScopedChannelNameJobReleased = "job:released"
scopedChannelNameText ScopedChannelNameJobCompleted = "job:completed"
scopedChannelNameText ScopedChannelNameJobFailed = "job:failed"
scopedChannelNameText ScopedChannelNameJobCancelled = "job:cancelled"

instance Held ScopedChannelName where heldAs _ = Component "ScopedChannelName"
