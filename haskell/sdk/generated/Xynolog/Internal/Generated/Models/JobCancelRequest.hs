-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobCancelRequest (JobCancelRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobCancelRequest = JobCancelRequest
  { jobCancelRequestUserId :: Maybe UserId,
    jobCancelRequestInstrument :: Maybe [Instrument],
    jobCancelRequestJobId :: JobId
  }
  deriving (Eq, Show)

instance FromJSON JobCancelRequest where parseJSON = checked "JobCancelRequest" $ withObject "JobCancelRequest" (\fields -> JobCancelRequest <$> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "jobId"))

instance ToJSON JobCancelRequest where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobCancelRequestUserId value), optionalPair "instrument" (jobCancelRequestInstrument value), [("jobId", toJSON (jobCancelRequestJobId value))]]))

instance Held JobCancelRequest where heldAs _ = Component "JobCancelRequest"
