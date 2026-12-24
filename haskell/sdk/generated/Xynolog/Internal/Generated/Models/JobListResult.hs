-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobListResult (JobListResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobListResponse
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobListResult = JobListResult
  { jobListResultResponse :: JobListResponse
  }
  deriving (Eq, Show)

instance FromJSON JobListResult where parseJSON = checked "JobListResult" $ withObject "JobListResult" (\fields -> JobListResult <$> (fields .: "response"))

instance ToJSON JobListResult where toJSON value = Object (KM.fromList (concat [[("response", toJSON (jobListResultResponse value))]]))

instance Held JobListResult where heldAs _ = Component "JobListResult"
