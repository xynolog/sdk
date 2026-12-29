-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobHeld (JobHeld (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobWorkerId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobHeld = JobHeld
  { jobHeldJobId :: JobId,
    jobHeldWorker :: JobWorkerId,
    jobHeldAttempt :: JobAttempt
  }
  deriving (Eq, Show)

instance FromJSON JobHeld where parseJSON = checked "JobHeld" $ withObject "JobHeld" (\fields -> JobHeld <$> (fields .: "jobId") <*> (fields .: "worker") <*> (fields .: "attempt"))

instance ToJSON JobHeld where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (jobHeldJobId value))], [("worker", toJSON (jobHeldWorker value))], [("attempt", toJSON (jobHeldAttempt value))]]))

instance Held JobHeld where heldAs _ = Component "JobHeld"
