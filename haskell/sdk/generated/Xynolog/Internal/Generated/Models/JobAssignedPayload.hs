-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAssignedPayload (JobAssignedPayload (..)) where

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

data JobAssignedPayload = JobAssignedPayload
  { jobAssignedPayloadJobId :: JobId,
    jobAssignedPayloadJobType :: JobType,
    jobAssignedPayloadYields :: Maybe JobYield,
    jobAssignedPayloadResourceId :: ResourceId,
    jobAssignedPayloadHolder :: UserId,
    jobAssignedPayloadRequester :: UserId,
    jobAssignedPayloadRule :: Maybe JobRule
  }
  deriving (Eq, Show)

instance FromJSON JobAssignedPayload where parseJSON = checked "JobAssignedPayload" $ withObject "JobAssignedPayload" (\fields -> JobAssignedPayload <$> (fields .: "jobId") <*> (fields .: "jobType") <*> optional fields "yields" <*> (fields .: "resourceId") <*> (fields .: "holder") <*> (fields .: "requester") <*> optional fields "rule")

instance ToJSON JobAssignedPayload where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (jobAssignedPayloadJobId value))], [("jobType", toJSON (jobAssignedPayloadJobType value))], optionalPair "yields" (jobAssignedPayloadYields value), [("resourceId", toJSON (jobAssignedPayloadResourceId value))], [("holder", toJSON (jobAssignedPayloadHolder value))], [("requester", toJSON (jobAssignedPayloadRequester value))], optionalPair "rule" (jobAssignedPayloadRule value)]))

instance Held JobAssignedPayload where heldAs _ = Component "JobAssignedPayload"
