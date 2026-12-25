-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAnnouncement (JobAnnouncement (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Job
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobAnnouncement = JobAnnouncement
  { jobAnnouncementUserId :: Maybe UserId,
    jobAnnouncementJobId :: JobId,
    jobAnnouncementJob :: Maybe Job
  }
  deriving (Eq, Show)

instance FromJSON JobAnnouncement where parseJSON = checked "JobAnnouncement" $ withObject "JobAnnouncement" (\fields -> JobAnnouncement <$> optional fields "_userId" <*> (fields .: "jobId") <*> optional fields "job")

instance ToJSON JobAnnouncement where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobAnnouncementUserId value), [("jobId", toJSON (jobAnnouncementJobId value))], optionalPair "job" (jobAnnouncementJob value)]))

instance Held JobAnnouncement where heldAs _ = Component "JobAnnouncement"
