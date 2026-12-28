-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobStopRequested (JobStopRequested (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobStopRequested = JobStopRequested
  { jobStopRequestedBy :: UserId,
    jobStopRequestedAt :: Text
  }
  deriving (Eq, Show)

instance FromJSON JobStopRequested where parseJSON = checked "JobStopRequested" $ withObject "JobStopRequested" (\fields -> JobStopRequested <$> (fields .: "by") <*> (fields .: "at"))

instance ToJSON JobStopRequested where toJSON value = Object (KM.fromList (concat [[("by", toJSON (jobStopRequestedBy value))], [("at", toJSON (jobStopRequestedAt value))]]))

instance Held JobStopRequested where heldAs _ = Component "JobStopRequested"
