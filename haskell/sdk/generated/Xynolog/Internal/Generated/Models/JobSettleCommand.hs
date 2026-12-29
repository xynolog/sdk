-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobSettleCommand (JobSettleCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.CompletedJobSettleCommand
import Xynolog.Internal.Generated.Models.FailedJobSettleCommand
import Xynolog.Internal.Generated.Models.ReleasedJobSettleCommand
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobSettleCommand = JobSettleCommandCompletedJobSettleCommand CompletedJobSettleCommand | JobSettleCommandFailedJobSettleCommand FailedJobSettleCommand | JobSettleCommandReleasedJobSettleCommand ReleasedJobSettleCommand deriving (Eq, Show)

instance FromJSON JobSettleCommand where parseJSON = checked "JobSettleCommand" $ \value -> readMember "JobSettleCommand" [([Signature {signatureKind = ObjectKind, signatureRequired = ["jobId", "attempt", "outcome"], signatureAllowed = Just ["_userId", "instrument", "jobId", "attempt", "outcome", "result"], signatureFixed = [("outcome", [String "completed"])], signatureShape = Nothing, signatureValues = Nothing}], JobSettleCommandCompletedJobSettleCommand <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["jobId", "attempt", "outcome", "error"], signatureAllowed = Just ["_userId", "instrument", "jobId", "attempt", "outcome", "error", "failureClass", "completedUnits", "unitCursors"], signatureFixed = [("outcome", [String "failed"]), ("failureClass", [String "transient", String "deterministic", String "withheld"])], signatureShape = Nothing, signatureValues = Nothing}], JobSettleCommandFailedJobSettleCommand <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["jobId", "attempt", "outcome"], signatureAllowed = Just ["_userId", "instrument", "jobId", "attempt", "outcome", "completedUnits", "unitCursors"], signatureFixed = [("outcome", [String "released"])], signatureShape = Nothing, signatureValues = Nothing}], JobSettleCommandReleasedJobSettleCommand <$> parseJSON value)] value

instance ToJSON JobSettleCommand where
  toJSON (JobSettleCommandCompletedJobSettleCommand value) = toJSON value
  toJSON (JobSettleCommandFailedJobSettleCommand value) = toJSON value
  toJSON (JobSettleCommandReleasedJobSettleCommand value) = toJSON value

instance Held JobSettleCommand where heldAs _ = Component "JobSettleCommand"
