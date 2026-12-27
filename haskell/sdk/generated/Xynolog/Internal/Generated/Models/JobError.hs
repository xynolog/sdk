-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobError (JobError (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype JobError = JobError {jobErrorValue :: Text} deriving (Eq, Show)

instance FromJSON JobError where parseJSON = checked "JobError" $ \value -> JobError <$> parseJSON value

instance ToJSON JobError where toJSON (JobError value) = toJSON value

instance Held JobError where heldAs _ = Component "JobError"
