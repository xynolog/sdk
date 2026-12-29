-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobRecord (JobRecord (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.GatheredContext
import Xynolog.Internal.Generated.Models.Job
import Xynolog.Internal.Generated.Models.JobMade
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobRecord = JobRecord
  { jobRecordJob :: Job,
    jobRecordContext :: Maybe GatheredContext,
    jobRecordEvents :: Integer,
    jobRecordMade :: Maybe JobMade
  }
  deriving (Eq, Show)

instance FromJSON JobRecord where parseJSON = checked "JobRecord" $ withObject "JobRecord" (\fields -> JobRecord <$> (fields .: "job") <*> optional fields "context" <*> (fields .: "events") <*> optional fields "made")

instance ToJSON JobRecord where toJSON value = Object (KM.fromList (concat [[("job", toJSON (jobRecordJob value))], optionalPair "context" (jobRecordContext value), [("events", toJSON (jobRecordEvents value))], optionalPair "made" (jobRecordMade value)]))

instance Held JobRecord where heldAs _ = Component "JobRecord"
