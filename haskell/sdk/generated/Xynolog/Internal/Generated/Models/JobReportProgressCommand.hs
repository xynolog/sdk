-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobReportProgressCommand (JobReportProgressCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Scientific (Scientific)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobProgress
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobReportProgressCommand = JobReportProgressCommand
  { jobReportProgressCommandUserId :: Maybe UserId,
    jobReportProgressCommandResourceId :: ResourceId,
    jobReportProgressCommandJobId :: JobId,
    jobReportProgressCommandJobType :: JobType,
    jobReportProgressCommandAttempt :: Maybe Integer,
    jobReportProgressCommandAnnotationId :: Maybe AnnotationId,
    jobReportProgressCommandPercentage :: Scientific,
    jobReportProgressCommandProgress :: Maybe JobProgress
  }
  deriving (Eq, Show)

instance FromJSON JobReportProgressCommand where parseJSON = checked "JobReportProgressCommand" $ withObject "JobReportProgressCommand" (\fields -> JobReportProgressCommand <$> optional fields "_userId" <*> (fields .: "resourceId") <*> (fields .: "jobId") <*> (fields .: "jobType") <*> optional fields "attempt" <*> optional fields "annotationId" <*> (fields .: "percentage") <*> optional fields "progress")

instance ToJSON JobReportProgressCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobReportProgressCommandUserId value), [("resourceId", toJSON (jobReportProgressCommandResourceId value))], [("jobId", toJSON (jobReportProgressCommandJobId value))], [("jobType", toJSON (jobReportProgressCommandJobType value))], optionalPair "attempt" (jobReportProgressCommandAttempt value), optionalPair "annotationId" (jobReportProgressCommandAnnotationId value), [("percentage", toJSON (jobReportProgressCommandPercentage value))], optionalPair "progress" (jobReportProgressCommandProgress value)]))

instance Held JobReportProgressCommand where heldAs _ = Component "JobReportProgressCommand"
