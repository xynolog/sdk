-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobYield (JobYield (..), jobYieldText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobYield = JobYieldResource | JobYieldAnchoredText deriving (Eq, Show)

instance FromJSON JobYield where parseJSON = checked "JobYield" $ \value -> if value == String "resource" then pure JobYieldResource else if value == String "anchored-text" then pure JobYieldAnchoredText else fail "unknown enumeration member"

instance ToJSON JobYield where
  toJSON JobYieldResource = String "resource"
  toJSON JobYieldAnchoredText = String "anchored-text"

jobYieldText :: JobYield -> Text
jobYieldText JobYieldResource = "resource"
jobYieldText JobYieldAnchoredText = "anchored-text"

instance Held JobYield where heldAs _ = Component "JobYield"
