-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAssignCommand (JobAssignCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobRule
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobAssignCommand = JobAssignCommand
  { jobAssignCommandUserId :: Maybe UserId,
    jobAssignCommandJobId :: JobId,
    jobAssignCommandJobType :: JobType,
    jobAssignCommandYields :: Maybe JobYield,
    jobAssignCommandResourceId :: ResourceId,
    jobAssignCommandHolder :: UserId,
    jobAssignCommandRequester :: UserId,
    jobAssignCommandRule :: Maybe JobRule
  }
  deriving (Eq, Show)

instance FromJSON JobAssignCommand where parseJSON = checked "JobAssignCommand" $ withObject "JobAssignCommand" (\fields -> JobAssignCommand <$> optional fields "_userId" <*> (fields .: "jobId") <*> (fields .: "jobType") <*> optional fields "yields" <*> (fields .: "resourceId") <*> (fields .: "holder") <*> (fields .: "requester") <*> optional fields "rule")

instance ToJSON JobAssignCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobAssignCommandUserId value), [("jobId", toJSON (jobAssignCommandJobId value))], [("jobType", toJSON (jobAssignCommandJobType value))], optionalPair "yields" (jobAssignCommandYields value), [("resourceId", toJSON (jobAssignCommandResourceId value))], [("holder", toJSON (jobAssignCommandHolder value))], [("requester", toJSON (jobAssignCommandRequester value))], optionalPair "rule" (jobAssignCommandRule value)]))

instance Held JobAssignCommand where heldAs _ = Component "JobAssignCommand"
