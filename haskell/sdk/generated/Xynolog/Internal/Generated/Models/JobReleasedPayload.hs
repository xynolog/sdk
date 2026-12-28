-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobReleasedPayload (JobReleasedPayload (..)) where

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

data JobReleasedPayload = JobReleasedPayload
  { jobReleasedPayloadJobId :: JobId,
    jobReleasedPayloadJobType :: JobType,
    jobReleasedPayloadYields :: Maybe JobYield,
    jobReleasedPayloadAnnotationId :: Maybe AnnotationId,
    jobReleasedPayloadInstrument :: Maybe [Instrument],
    jobReleasedPayloadAttempt :: JobAttempt,
    jobReleasedPayloadHolder :: UserId
  }
  deriving (Eq, Show)

instance FromJSON JobReleasedPayload where parseJSON = checked "JobReleasedPayload" $ withObject "JobReleasedPayload" (\fields -> JobReleasedPayload <$> (fields .: "jobId") <*> (fields .: "jobType") <*> optional fields "yields" <*> optional fields "annotationId" <*> optional fields "instrument" <*> (fields .: "attempt") <*> (fields .: "holder"))

instance ToJSON JobReleasedPayload where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (jobReleasedPayloadJobId value))], [("jobType", toJSON (jobReleasedPayloadJobType value))], optionalPair "yields" (jobReleasedPayloadYields value), optionalPair "annotationId" (jobReleasedPayloadAnnotationId value), optionalPair "instrument" (jobReleasedPayloadInstrument value), [("attempt", toJSON (jobReleasedPayloadAttempt value))], [("holder", toJSON (jobReleasedPayloadHolder value))]]))

instance Held JobReleasedPayload where heldAs _ = Component "JobReleasedPayload"
