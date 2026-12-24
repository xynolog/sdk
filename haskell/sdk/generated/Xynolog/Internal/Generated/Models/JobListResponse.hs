-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobListResponse (JobListResponse (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Job
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobListResponse = JobListResponse
  { jobListResponseJobs :: [Job],
    jobListResponseTotal :: Integer,
    jobListResponseOffset :: Integer,
    jobListResponseLimit :: Integer
  }
  deriving (Eq, Show)

instance FromJSON JobListResponse where parseJSON = checked "JobListResponse" $ withObject "JobListResponse" (\fields -> JobListResponse <$> (fields .: "jobs") <*> (fields .: "total") <*> (fields .: "offset") <*> (fields .: "limit"))

instance ToJSON JobListResponse where toJSON value = Object (KM.fromList (concat [[("jobs", toJSON (jobListResponseJobs value))], [("total", toJSON (jobListResponseTotal value))], [("offset", toJSON (jobListResponseOffset value))], [("limit", toJSON (jobListResponseLimit value))]]))

instance Held JobListResponse where heldAs _ = Component "JobListResponse"
