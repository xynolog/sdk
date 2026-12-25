-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobPosition (JobPosition (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobPosition = JobPosition
  { jobPositionCreated :: Text,
    jobPositionId :: JobId
  }
  deriving (Eq, Show)

instance FromJSON JobPosition where parseJSON = checked "JobPosition" $ withObject "JobPosition" (\fields -> JobPosition <$> (fields .: "created") <*> (fields .: "id"))

instance ToJSON JobPosition where toJSON value = Object (KM.fromList (concat [[("created", toJSON (jobPositionCreated value))], [("id", toJSON (jobPositionId value))]]))

instance Held JobPosition where heldAs _ = Component "JobPosition"
