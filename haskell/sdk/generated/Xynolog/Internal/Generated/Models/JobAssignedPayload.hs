-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAssignedPayload (JobAssignedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobRule
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobAssignedPayload = JobAssignedPayload
  { jobAssignedPayloadJobId :: JobId,
    jobAssignedPayloadJobType :: JobType,
    jobAssignedPayloadYields :: Maybe JobYield,
    jobAssignedPayloadAnnotationId :: Maybe AnnotationId,
    jobAssignedPayloadInstrument :: Maybe [Instrument],
    jobAssignedPayloadAttempt :: JobAttempt,
    jobAssignedPayloadHolder :: UserId,
    jobAssignedPayloadRequester :: UserId,
    jobAssignedPayloadRule :: Maybe JobRule,
    jobAssignedPayloadAskedOf :: Maybe UserId
  }
  deriving (Eq, Show)

instance FromJSON JobAssignedPayload where parseJSON = checked "JobAssignedPayload" $ withObject "JobAssignedPayload" (\fields -> JobAssignedPayload <$> (fields .: "jobId") <*> (fields .: "jobType") <*> optional fields "yields" <*> optional fields "annotationId" <*> optional fields "instrument" <*> (fields .: "attempt") <*> (fields .: "holder") <*> (fields .: "requester") <*> optional fields "rule" <*> optional fields "askedOf")

instance ToJSON JobAssignedPayload where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (jobAssignedPayloadJobId value))], [("jobType", toJSON (jobAssignedPayloadJobType value))], optionalPair "yields" (jobAssignedPayloadYields value), optionalPair "annotationId" (jobAssignedPayloadAnnotationId value), optionalPair "instrument" (jobAssignedPayloadInstrument value), [("attempt", toJSON (jobAssignedPayloadAttempt value))], [("holder", toJSON (jobAssignedPayloadHolder value))], [("requester", toJSON (jobAssignedPayloadRequester value))], optionalPair "rule" (jobAssignedPayloadRule value), optionalPair "askedOf" (jobAssignedPayloadAskedOf value)]))

instance Held JobAssignedPayload where heldAs _ = Component "JobAssignedPayload"
