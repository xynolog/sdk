-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RuntimeVerdict (RuntimeVerdict (..), runtimeVerdictText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RuntimeVerdict = RuntimeVerdictAnswers | RuntimeVerdictRefuses | RuntimeVerdictNoVerdict deriving (Eq, Show)

instance FromJSON RuntimeVerdict where parseJSON = checked "RuntimeVerdict" $ \value -> if value == String "answers" then pure RuntimeVerdictAnswers else if value == String "refuses" then pure RuntimeVerdictRefuses else if value == String "no-verdict" then pure RuntimeVerdictNoVerdict else fail "unknown enumeration member"

instance ToJSON RuntimeVerdict where
  toJSON RuntimeVerdictAnswers = String "answers"
  toJSON RuntimeVerdictRefuses = String "refuses"
  toJSON RuntimeVerdictNoVerdict = String "no-verdict"

runtimeVerdictText :: RuntimeVerdict -> Text
runtimeVerdictText RuntimeVerdictAnswers = "answers"
runtimeVerdictText RuntimeVerdictRefuses = "refuses"
runtimeVerdictText RuntimeVerdictNoVerdict = "no-verdict"

instance Held RuntimeVerdict where heldAs _ = Component "RuntimeVerdict"
