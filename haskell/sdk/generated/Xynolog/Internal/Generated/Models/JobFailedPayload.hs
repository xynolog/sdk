-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobFailedPayload (JobFailedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationId
import Xynolog.Internal.Generated.Models.FailureClass
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobMade
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.JobYield
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobFailedPayload = JobFailedPayload
  { jobFailedPayloadJobId :: JobId,
    jobFailedPayloadJobType :: JobType,
    jobFailedPayloadYields :: Maybe JobYield,
    jobFailedPayloadAnnotationId :: Maybe AnnotationId,
    jobFailedPayloadInstrument :: Maybe [Instrument],
    jobFailedPayloadAttempt :: JobAttempt,
    jobFailedPayloadHolder :: UserId,
    jobFailedPayloadError :: Text,
    jobFailedPayloadFailureClass :: Maybe FailureClass,
    jobFailedPayloadWillRetry :: Bool,
    jobFailedPayloadMade :: Maybe JobMade
  }
  deriving (Eq, Show)

instance FromJSON JobFailedPayload where parseJSON = checked "JobFailedPayload" $ withObject "JobFailedPayload" (\fields -> JobFailedPayload <$> (fields .: "jobId") <*> (fields .: "jobType") <*> optional fields "yields" <*> optional fields "annotationId" <*> optional fields "instrument" <*> (fields .: "attempt") <*> (fields .: "holder") <*> (fields .: "error") <*> optional fields "failureClass" <*> (fields .: "willRetry") <*> optional fields "made")

instance ToJSON JobFailedPayload where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (jobFailedPayloadJobId value))], [("jobType", toJSON (jobFailedPayloadJobType value))], optionalPair "yields" (jobFailedPayloadYields value), optionalPair "annotationId" (jobFailedPayloadAnnotationId value), optionalPair "instrument" (jobFailedPayloadInstrument value), [("attempt", toJSON (jobFailedPayloadAttempt value))], [("holder", toJSON (jobFailedPayloadHolder value))], [("error", toJSON (jobFailedPayloadError value))], optionalPair "failureClass" (jobFailedPayloadFailureClass value), [("willRetry", toJSON (jobFailedPayloadWillRetry value))], optionalPair "made" (jobFailedPayloadMade value)]))

instance Held JobFailedPayload where heldAs _ = Component "JobFailedPayload"
