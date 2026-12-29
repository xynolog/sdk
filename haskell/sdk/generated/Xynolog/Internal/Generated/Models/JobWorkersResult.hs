-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobWorkersResult (JobWorkersResult (..), JobWorkersResultResponse (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobWorkersOfAccount
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobWorkersResult = JobWorkersResult
  { jobWorkersResultResponse :: JobWorkersResultResponse
  }
  deriving (Eq, Show)

instance FromJSON JobWorkersResult where parseJSON = checked "JobWorkersResult" $ withObject "JobWorkersResult" (\fields -> JobWorkersResult <$> (fields .: "response"))

instance ToJSON JobWorkersResult where toJSON value = Object (KM.fromList (concat [[("response", toJSON (jobWorkersResultResponse value))]]))

instance Held JobWorkersResult where heldAs _ = Component "JobWorkersResult"

data JobWorkersResultResponse = JobWorkersResultResponse
  { jobWorkersResultResponseAccounts :: [JobWorkersOfAccount]
  }
  deriving (Eq, Show)

instance FromJSON JobWorkersResultResponse where parseJSON = withObject "JobWorkersResultResponse" (\fields -> JobWorkersResultResponse <$> (fields .: "accounts"))

instance ToJSON JobWorkersResultResponse where toJSON value = Object (KM.fromList (concat [[("accounts", toJSON (jobWorkersResultResponseAccounts value))]]))
