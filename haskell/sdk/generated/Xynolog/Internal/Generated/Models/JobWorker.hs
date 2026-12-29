-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobWorker (JobWorker (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Engine
import Xynolog.Internal.Generated.Models.InferenceLimits
import Xynolog.Internal.Generated.Models.JobFilter
import Xynolog.Internal.Generated.Models.JobWorkerId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobWorker = JobWorker
  { jobWorkerId :: Maybe JobWorkerId,
    jobWorkerAccepts :: [JobFilter],
    jobWorkerEngine :: Maybe Engine,
    jobWorkerLimits :: Maybe InferenceLimits
  }
  deriving (Eq, Show)

instance FromJSON JobWorker where parseJSON = checked "JobWorker" $ withObject "JobWorker" (\fields -> JobWorker <$> optional fields "id" <*> (fields .: "accepts") <*> optional fields "engine" <*> optional fields "limits")

instance ToJSON JobWorker where toJSON value = Object (KM.fromList (concat [optionalPair "id" (jobWorkerId value), [("accepts", toJSON (jobWorkerAccepts value))], optionalPair "engine" (jobWorkerEngine value), optionalPair "limits" (jobWorkerLimits value)]))

instance Held JobWorker where heldAs _ = Component "JobWorker"
