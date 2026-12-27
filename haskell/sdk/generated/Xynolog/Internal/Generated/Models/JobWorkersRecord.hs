-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobWorkersRecord (JobWorkersRecord (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobWorkersOfAccount
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobWorkersRecord = JobWorkersRecord
  { jobWorkersRecordSaid :: JobWorkersOfAccount,
    jobWorkersRecordClient :: Text,
    jobWorkersRecordNumber :: Integer
  }
  deriving (Eq, Show)

instance FromJSON JobWorkersRecord where parseJSON = checked "JobWorkersRecord" $ withObject "JobWorkersRecord" (\fields -> JobWorkersRecord <$> (fields .: "said") <*> (fields .: "client") <*> (fields .: "number"))

instance ToJSON JobWorkersRecord where toJSON value = Object (KM.fromList (concat [[("said", toJSON (jobWorkersRecordSaid value))], [("client", toJSON (jobWorkersRecordClient value))], [("number", toJSON (jobWorkersRecordNumber value))]]))

instance Held JobWorkersRecord where heldAs _ = Component "JobWorkersRecord"
