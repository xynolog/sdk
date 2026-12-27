-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobWorkersRequest (JobWorkersRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject)
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobWorkersRequest = JobWorkersRequest deriving (Eq, Show)

instance FromJSON JobWorkersRequest where parseJSON = checked "JobWorkersRequest" $ withObject "JobWorkersRequest" (\_ -> pure JobWorkersRequest)

instance ToJSON JobWorkersRequest where toJSON _ = Object (KM.fromList (concat []))

instance Held JobWorkersRequest where heldAs _ = Component "JobWorkersRequest"
