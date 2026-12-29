-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobCancelResult (JobCancelResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobReply
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobCancelResult = JobCancelResult
  { jobCancelResultResponse :: JobReply
  }
  deriving (Eq, Show)

instance FromJSON JobCancelResult where parseJSON = checked "JobCancelResult" $ withObject "JobCancelResult" (\fields -> JobCancelResult <$> (fields .: "response"))

instance ToJSON JobCancelResult where toJSON value = Object (KM.fromList (concat [[("response", toJSON (jobCancelResultResponse value))]]))

instance Held JobCancelResult where heldAs _ = Component "JobCancelResult"
