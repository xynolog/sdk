-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobSettleResult (JobSettleResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobReply
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobSettleResult = JobSettleResult
  { jobSettleResultResponse :: JobReply
  }
  deriving (Eq, Show)

instance FromJSON JobSettleResult where parseJSON = checked "JobSettleResult" $ withObject "JobSettleResult" (\fields -> JobSettleResult <$> (fields .: "response"))

instance ToJSON JobSettleResult where toJSON value = Object (KM.fromList (concat [[("response", toJSON (jobSettleResultResponse value))]]))

instance Held JobSettleResult where heldAs _ = Component "JobSettleResult"
