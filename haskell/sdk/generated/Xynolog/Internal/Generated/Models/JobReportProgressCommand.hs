-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobReportProgressCommand (JobReportProgressCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobProgress
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobReportProgressCommand = JobReportProgressCommand
  { jobReportProgressCommandUserId :: Maybe UserId,
    jobReportProgressCommandJobId :: JobId,
    jobReportProgressCommandAttempt :: JobAttempt,
    jobReportProgressCommandProgress :: JobProgress
  }
  deriving (Eq, Show)

instance FromJSON JobReportProgressCommand where parseJSON = checked "JobReportProgressCommand" $ withObject "JobReportProgressCommand" (\fields -> JobReportProgressCommand <$> optional fields "_userId" <*> (fields .: "jobId") <*> (fields .: "attempt") <*> (fields .: "progress"))

instance ToJSON JobReportProgressCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobReportProgressCommandUserId value), [("jobId", toJSON (jobReportProgressCommandJobId value))], [("attempt", toJSON (jobReportProgressCommandAttempt value))], [("progress", toJSON (jobReportProgressCommandProgress value))]]))

instance Held JobReportProgressCommand where heldAs _ = Component "JobReportProgressCommand"
