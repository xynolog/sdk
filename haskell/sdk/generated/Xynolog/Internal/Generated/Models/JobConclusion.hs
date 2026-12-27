-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobConclusion (JobConclusion (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.CancelledJobConclusion
import Xynolog.Internal.Generated.Models.FailedJobConclusion
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobConclusion = JobConclusionCancelledJobConclusion CancelledJobConclusion | JobConclusionFailedJobConclusion FailedJobConclusion deriving (Eq, Show)

instance FromJSON JobConclusion where parseJSON = checked "JobConclusion" $ \value -> readMember "JobConclusion" [([Signature {signatureKind = ObjectKind, signatureRequired = ["jobId", "jobType", "resourceId", "outcome", "requester"], signatureAllowed = Nothing, signatureFixed = [("jobType", [String "mark", String "yield"]), ("outcome", [String "cancelled"]), ("rule", [String "resource-text"])], signatureShape = Nothing, signatureValues = Nothing}], JobConclusionCancelledJobConclusion <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["jobId", "jobType", "resourceId", "outcome", "requester", "attempt", "error", "failureClass", "willRetry"], signatureAllowed = Nothing, signatureFixed = [("jobType", [String "mark", String "yield"]), ("outcome", [String "failed"]), ("failureClass", [String "transient", String "deterministic", String "withheld"])], signatureShape = Nothing, signatureValues = Nothing}], JobConclusionFailedJobConclusion <$> parseJSON value)] value

instance ToJSON JobConclusion where
  toJSON (JobConclusionCancelledJobConclusion value) = toJSON value
  toJSON (JobConclusionFailedJobConclusion value) = toJSON value

instance Held JobConclusion where heldAs _ = Component "JobConclusion"
