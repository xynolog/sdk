-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobAttempt (JobAttempt (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype JobAttempt = JobAttempt {jobAttemptValue :: Integer} deriving (Eq, Show)

instance FromJSON JobAttempt where parseJSON = checked "JobAttempt" $ \value -> JobAttempt <$> parseJSON value

instance ToJSON JobAttempt where toJSON (JobAttempt value) = toJSON value

instance Held JobAttempt where heldAs _ = Component "JobAttempt"
