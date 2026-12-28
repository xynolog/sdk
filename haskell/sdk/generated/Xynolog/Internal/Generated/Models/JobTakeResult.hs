-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobTakeResult (JobTakeResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobTakeReply
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobTakeResult = JobTakeResult
  { jobTakeResultResponse :: JobTakeReply
  }
  deriving (Eq, Show)

instance FromJSON JobTakeResult where parseJSON = checked "JobTakeResult" $ withObject "JobTakeResult" (\fields -> JobTakeResult <$> (fields .: "response"))

instance ToJSON JobTakeResult where toJSON value = Object (KM.fromList (concat [[("response", toJSON (jobTakeResultResponse value))]]))

instance Held JobTakeResult where heldAs _ = Component "JobTakeResult"
