-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobWorkerId (JobWorkerId (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype JobWorkerId = JobWorkerId {jobWorkerIdValue :: Text} deriving (Eq, Show)

instance FromJSON JobWorkerId where parseJSON = checked "JobWorkerId" $ \value -> JobWorkerId <$> parseJSON value

instance ToJSON JobWorkerId where toJSON (JobWorkerId value) = toJSON value

instance Held JobWorkerId where heldAs _ = Component "JobWorkerId"
