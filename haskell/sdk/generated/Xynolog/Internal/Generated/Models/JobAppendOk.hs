-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAppendOk (JobAppendOk (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAppendOkResponse
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobAppendOk = JobAppendOk
  { jobAppendOkResponse :: JobAppendOkResponse
  }
  deriving (Eq, Show)

instance FromJSON JobAppendOk where parseJSON = checked "JobAppendOk" $ withObject "JobAppendOk" (\fields -> JobAppendOk <$> (fields .: "response"))

instance ToJSON JobAppendOk where toJSON value = Object (KM.fromList (concat [[("response", toJSON (jobAppendOkResponse value))]]))

instance Held JobAppendOk where heldAs _ = Component "JobAppendOk"
