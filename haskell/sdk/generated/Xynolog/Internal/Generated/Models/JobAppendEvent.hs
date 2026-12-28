-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAppendEvent (JobAppendEvent (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AssignedJobAppend
import Xynolog.Internal.Generated.Models.CancelAcceptedJobAppend
import Xynolog.Internal.Generated.Models.CancelledJobAppend
import Xynolog.Internal.Generated.Models.CompletedJobAppend
import Xynolog.Internal.Generated.Models.FailedJobAppend
import Xynolog.Internal.Generated.Models.ReleasedJobAppend
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobAppendEvent = JobAppendEventAssignedJobAppend AssignedJobAppend | JobAppendEventCancelAcceptedJobAppend CancelAcceptedJobAppend | JobAppendEventReleasedJobAppend ReleasedJobAppend | JobAppendEventCompletedJobAppend CompletedJobAppend | JobAppendEventFailedJobAppend FailedJobAppend | JobAppendEventCancelledJobAppend CancelledJobAppend deriving (Eq, Show)

instance FromJSON JobAppendEvent where parseJSON = checked "JobAppendEvent" $ \value -> readMember "JobAppendEvent" [([Signature {signatureKind = ObjectKind, signatureRequired = ["type", "payload"], signatureAllowed = Just ["type", "payload"], signatureFixed = [("type", [String "job:assigned"])], signatureShape = Nothing, signatureValues = Nothing}], JobAppendEventAssignedJobAppend <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["type", "payload"], signatureAllowed = Just ["type", "payload"], signatureFixed = [("type", [String "job:cancel-accepted"])], signatureShape = Nothing, signatureValues = Nothing}], JobAppendEventCancelAcceptedJobAppend <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["type", "payload"], signatureAllowed = Just ["type", "payload"], signatureFixed = [("type", [String "job:released"])], signatureShape = Nothing, signatureValues = Nothing}], JobAppendEventReleasedJobAppend <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["type", "payload"], signatureAllowed = Just ["type", "payload"], signatureFixed = [("type", [String "job:completed"])], signatureShape = Nothing, signatureValues = Nothing}], JobAppendEventCompletedJobAppend <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["type", "payload"], signatureAllowed = Just ["type", "payload"], signatureFixed = [("type", [String "job:failed"])], signatureShape = Nothing, signatureValues = Nothing}], JobAppendEventFailedJobAppend <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["type", "payload"], signatureAllowed = Just ["type", "payload"], signatureFixed = [("type", [String "job:cancelled"])], signatureShape = Nothing, signatureValues = Nothing}], JobAppendEventCancelledJobAppend <$> parseJSON value)] value

instance ToJSON JobAppendEvent where
  toJSON (JobAppendEventAssignedJobAppend value) = toJSON value
  toJSON (JobAppendEventCancelAcceptedJobAppend value) = toJSON value
  toJSON (JobAppendEventReleasedJobAppend value) = toJSON value
  toJSON (JobAppendEventCompletedJobAppend value) = toJSON value
  toJSON (JobAppendEventFailedJobAppend value) = toJSON value
  toJSON (JobAppendEventCancelledJobAppend value) = toJSON value

instance Held JobAppendEvent where heldAs _ = Component "JobAppendEvent"
