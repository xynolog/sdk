-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAppendCommand (JobAppendCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAppendEvent
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobAppendCommand = JobAppendCommand
  { jobAppendCommandUserId :: Maybe UserId,
    jobAppendCommandResourceId :: ResourceId,
    jobAppendCommandJobId :: JobId,
    jobAppendCommandAfter :: Integer,
    jobAppendCommandEvent :: Maybe JobAppendEvent
  }
  deriving (Eq, Show)

instance FromJSON JobAppendCommand where parseJSON = checked "JobAppendCommand" $ withObject "JobAppendCommand" (\fields -> JobAppendCommand <$> optional fields "_userId" <*> (fields .: "resourceId") <*> (fields .: "jobId") <*> (fields .: "after") <*> optional fields "event")

instance ToJSON JobAppendCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobAppendCommandUserId value), [("resourceId", toJSON (jobAppendCommandResourceId value))], [("jobId", toJSON (jobAppendCommandJobId value))], [("after", toJSON (jobAppendCommandAfter value))], optionalPair "event" (jobAppendCommandEvent value)]))

instance Held JobAppendCommand where heldAs _ = Component "JobAppendCommand"
