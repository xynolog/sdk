-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.CancelledJobConclusion (CancelledJobConclusion (..), CancelledJobConclusionOutcome (..), cancelledJobConclusionOutcomeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobRule
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data CancelledJobConclusion = CancelledJobConclusion
  { cancelledJobConclusionUserId :: Maybe UserId,
    cancelledJobConclusionJobId :: JobId,
    cancelledJobConclusionJobType :: JobType,
    cancelledJobConclusionResourceId :: ResourceId,
    cancelledJobConclusionOutcome :: CancelledJobConclusionOutcome,
    cancelledJobConclusionRequester :: UserId,
    cancelledJobConclusionRule :: Maybe JobRule,
    cancelledJobConclusionCancelledBy :: Maybe UserId
  }
  deriving (Eq, Show)

instance FromJSON CancelledJobConclusion where parseJSON = checked "CancelledJobConclusion" $ withObject "CancelledJobConclusion" (\fields -> CancelledJobConclusion <$> optional fields "_userId" <*> (fields .: "jobId") <*> (fields .: "jobType") <*> (fields .: "resourceId") <*> (fields .: "outcome") <*> (fields .: "requester") <*> optional fields "rule" <*> optional fields "cancelledBy")

instance ToJSON CancelledJobConclusion where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (cancelledJobConclusionUserId value), [("jobId", toJSON (cancelledJobConclusionJobId value))], [("jobType", toJSON (cancelledJobConclusionJobType value))], [("resourceId", toJSON (cancelledJobConclusionResourceId value))], [("outcome", toJSON (cancelledJobConclusionOutcome value))], [("requester", toJSON (cancelledJobConclusionRequester value))], optionalPair "rule" (cancelledJobConclusionRule value), optionalPair "cancelledBy" (cancelledJobConclusionCancelledBy value)]))

instance Held CancelledJobConclusion where heldAs _ = Component "CancelledJobConclusion"

data CancelledJobConclusionOutcome = CancelledJobConclusionOutcomeCancelled deriving (Eq, Show)

instance FromJSON CancelledJobConclusionOutcome where parseJSON = \value -> if value == String "cancelled" then pure CancelledJobConclusionOutcomeCancelled else fail "unknown enumeration member"

instance ToJSON CancelledJobConclusionOutcome where toJSON CancelledJobConclusionOutcomeCancelled = String "cancelled"

cancelledJobConclusionOutcomeText :: CancelledJobConclusionOutcome -> Text
cancelledJobConclusionOutcomeText CancelledJobConclusionOutcomeCancelled = "cancelled"
