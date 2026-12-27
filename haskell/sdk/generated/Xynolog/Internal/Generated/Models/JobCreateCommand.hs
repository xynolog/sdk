-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobCreateCommand (JobCreateCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobDescription
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobCreateCommand = JobCreateCommand
  { jobCreateCommandUserId :: Maybe UserId,
    jobCreateCommandKey :: Text,
    jobCreateCommandAskedOf :: Maybe UserId,
    jobCreateCommandJob :: JobDescription
  }
  deriving (Eq, Show)

instance FromJSON JobCreateCommand where parseJSON = checked "JobCreateCommand" $ withObject "JobCreateCommand" (\fields -> JobCreateCommand <$> optional fields "_userId" <*> (fields .: "key") <*> optional fields "askedOf" <*> (fields .: "job"))

instance ToJSON JobCreateCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobCreateCommandUserId value), [("key", toJSON (jobCreateCommandKey value))], optionalPair "askedOf" (jobCreateCommandAskedOf value), [("job", toJSON (jobCreateCommandJob value))]]))

instance Held JobCreateCommand where heldAs _ = Component "JobCreateCommand"
