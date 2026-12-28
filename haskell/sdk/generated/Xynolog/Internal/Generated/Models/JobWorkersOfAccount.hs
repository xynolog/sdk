-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobWorkersOfAccount (JobWorkersOfAccount (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobWorker
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobWorkersOfAccount = JobWorkersOfAccount
  { jobWorkersOfAccountAccount :: UserId,
    jobWorkersOfAccountRegisteredAt :: Text,
    jobWorkersOfAccountWorkers :: [JobWorker]
  }
  deriving (Eq, Show)

instance FromJSON JobWorkersOfAccount where parseJSON = checked "JobWorkersOfAccount" $ withObject "JobWorkersOfAccount" (\fields -> JobWorkersOfAccount <$> (fields .: "account") <*> (fields .: "registeredAt") <*> (fields .: "workers"))

instance ToJSON JobWorkersOfAccount where toJSON value = Object (KM.fromList (concat [[("account", toJSON (jobWorkersOfAccountAccount value))], [("registeredAt", toJSON (jobWorkersOfAccountRegisteredAt value))], [("workers", toJSON (jobWorkersOfAccountWorkers value))]]))

instance Held JobWorkersOfAccount where heldAs _ = Component "JobWorkersOfAccount"
