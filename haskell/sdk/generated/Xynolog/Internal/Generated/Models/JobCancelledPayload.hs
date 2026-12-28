-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobCancelledPayload (JobCancelledPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobMade
import Xynolog.Internal.Generated.Models.JobRule
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobCancelledPayload = JobCancelledPayload
  { jobCancelledPayloadJobId :: JobId,
    jobCancelledPayloadJobType :: JobType,
    jobCancelledPayloadYields :: Maybe JobYield,
    jobCancelledPayloadAnnotationId :: Maybe AnnotationId,
    jobCancelledPayloadInstrument :: Maybe [Instrument],
    jobCancelledPayloadAttempt :: Maybe JobAttempt,
    jobCancelledPayloadHolder :: Maybe UserId,
    jobCancelledPayloadRequester :: UserId,
    jobCancelledPayloadRule :: Maybe JobRule,
    jobCancelledPayloadAskedOf :: Maybe UserId,
    jobCancelledPayloadCancelRequestedBy :: UserId,
    jobCancelledPayloadMade :: Maybe JobMade
  }
  deriving (Eq, Show)

instance FromJSON JobCancelledPayload where parseJSON = checked "JobCancelledPayload" $ withObject "JobCancelledPayload" (\fields -> JobCancelledPayload <$> (fields .: "jobId") <*> (fields .: "jobType") <*> optional fields "yields" <*> optional fields "annotationId" <*> optional fields "instrument" <*> optional fields "attempt" <*> optional fields "holder" <*> (fields .: "requester") <*> optional fields "rule" <*> optional fields "askedOf" <*> (fields .: "cancelRequestedBy") <*> optional fields "made")

instance ToJSON JobCancelledPayload where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (jobCancelledPayloadJobId value))], [("jobType", toJSON (jobCancelledPayloadJobType value))], optionalPair "yields" (jobCancelledPayloadYields value), optionalPair "annotationId" (jobCancelledPayloadAnnotationId value), optionalPair "instrument" (jobCancelledPayloadInstrument value), optionalPair "attempt" (jobCancelledPayloadAttempt value), optionalPair "holder" (jobCancelledPayloadHolder value), [("requester", toJSON (jobCancelledPayloadRequester value))], optionalPair "rule" (jobCancelledPayloadRule value), optionalPair "askedOf" (jobCancelledPayloadAskedOf value), [("cancelRequestedBy", toJSON (jobCancelledPayloadCancelRequestedBy value))], optionalPair "made" (jobCancelledPayloadMade value)]))

instance Held JobCancelledPayload where heldAs _ = Component "JobCancelledPayload"
