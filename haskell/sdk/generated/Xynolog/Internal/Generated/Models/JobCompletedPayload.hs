-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobCompletedPayload (JobCompletedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobMade
import Xynolog.Internal.Generated.Models.JobResult
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobCompletedPayload = JobCompletedPayload
  { jobCompletedPayloadJobId :: JobId,
    jobCompletedPayloadJobType :: JobType,
    jobCompletedPayloadYields :: Maybe JobYield,
    jobCompletedPayloadAnnotationId :: Maybe AnnotationId,
    jobCompletedPayloadInstrument :: Maybe [Instrument],
    jobCompletedPayloadAttempt :: JobAttempt,
    jobCompletedPayloadHolder :: UserId,
    jobCompletedPayloadMade :: Maybe JobMade,
    jobCompletedPayloadResult :: Maybe JobResult
  }
  deriving (Eq, Show)

instance FromJSON JobCompletedPayload where parseJSON = checked "JobCompletedPayload" $ withObject "JobCompletedPayload" (\fields -> JobCompletedPayload <$> (fields .: "jobId") <*> (fields .: "jobType") <*> optional fields "yields" <*> optional fields "annotationId" <*> optional fields "instrument" <*> (fields .: "attempt") <*> (fields .: "holder") <*> optional fields "made" <*> optional fields "result")

instance ToJSON JobCompletedPayload where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (jobCompletedPayloadJobId value))], [("jobType", toJSON (jobCompletedPayloadJobType value))], optionalPair "yields" (jobCompletedPayloadYields value), optionalPair "annotationId" (jobCompletedPayloadAnnotationId value), optionalPair "instrument" (jobCompletedPayloadInstrument value), [("attempt", toJSON (jobCompletedPayloadAttempt value))], [("holder", toJSON (jobCompletedPayloadHolder value))], optionalPair "made" (jobCompletedPayloadMade value), optionalPair "result" (jobCompletedPayloadResult value)]))

instance Held JobCompletedPayload where heldAs _ = Component "JobCompletedPayload"
