-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobRegisterWorkersResult (JobRegisterWorkersResult (..), JobRegisterWorkersResultResponse (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobHeld
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobRegisterWorkersResult = JobRegisterWorkersResult
  { jobRegisterWorkersResultResponse :: JobRegisterWorkersResultResponse
  }
  deriving (Eq, Show)

instance FromJSON JobRegisterWorkersResult where parseJSON = checked "JobRegisterWorkersResult" $ withObject "JobRegisterWorkersResult" (\fields -> JobRegisterWorkersResult <$> (fields .: "response"))

instance ToJSON JobRegisterWorkersResult where toJSON value = Object (KM.fromList (concat [[("response", toJSON (jobRegisterWorkersResultResponse value))]]))

instance Held JobRegisterWorkersResult where heldAs _ = Component "JobRegisterWorkersResult"

data JobRegisterWorkersResultResponse = JobRegisterWorkersResultResponse
  { jobRegisterWorkersResultResponseHeld :: [JobHeld]
  }
  deriving (Eq, Show)

instance FromJSON JobRegisterWorkersResultResponse where parseJSON = withObject "JobRegisterWorkersResultResponse" (\fields -> JobRegisterWorkersResultResponse <$> (fields .: "held"))

instance ToJSON JobRegisterWorkersResultResponse where toJSON value = Object (KM.fromList (concat [[("held", toJSON (jobRegisterWorkersResultResponseHeld value))]]))
