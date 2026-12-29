-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobCancelAcceptedPayload (JobCancelAcceptedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobCancelAcceptedPayload = JobCancelAcceptedPayload
  { jobCancelAcceptedPayloadJobId :: JobId,
    jobCancelAcceptedPayloadJobType :: JobType,
    jobCancelAcceptedPayloadYields :: Maybe JobYield,
    jobCancelAcceptedPayloadAnnotationId :: Maybe AnnotationId,
    jobCancelAcceptedPayloadInstrument :: Maybe [Instrument],
    jobCancelAcceptedPayloadAttempt :: JobAttempt,
    jobCancelAcceptedPayloadHolder :: UserId,
    jobCancelAcceptedPayloadCancelRequestedBy :: UserId
  }
  deriving (Eq, Show)

instance FromJSON JobCancelAcceptedPayload where parseJSON = checked "JobCancelAcceptedPayload" $ withObject "JobCancelAcceptedPayload" (\fields -> JobCancelAcceptedPayload <$> (fields .: "jobId") <*> (fields .: "jobType") <*> optional fields "yields" <*> optional fields "annotationId" <*> optional fields "instrument" <*> (fields .: "attempt") <*> (fields .: "holder") <*> (fields .: "cancelRequestedBy"))

instance ToJSON JobCancelAcceptedPayload where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (jobCancelAcceptedPayloadJobId value))], [("jobType", toJSON (jobCancelAcceptedPayloadJobType value))], optionalPair "yields" (jobCancelAcceptedPayloadYields value), optionalPair "annotationId" (jobCancelAcceptedPayloadAnnotationId value), optionalPair "instrument" (jobCancelAcceptedPayloadInstrument value), [("attempt", toJSON (jobCancelAcceptedPayloadAttempt value))], [("holder", toJSON (jobCancelAcceptedPayloadHolder value))], [("cancelRequestedBy", toJSON (jobCancelAcceptedPayloadCancelRequestedBy value))]]))

instance Held JobCancelAcceptedPayload where heldAs _ = Component "JobCancelAcceptedPayload"
