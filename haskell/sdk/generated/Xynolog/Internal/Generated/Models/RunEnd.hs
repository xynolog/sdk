-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RunEnd (RunEnd (..), runEndText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RunEnd = RunEndFailed | RunEndStopped deriving (Eq, Show)

instance FromJSON RunEnd where parseJSON = checked "RunEnd" $ \value -> if value == String "failed" then pure RunEndFailed else if value == String "stopped" then pure RunEndStopped else fail "unknown enumeration member"

instance ToJSON RunEnd where
  toJSON RunEndFailed = String "failed"
  toJSON RunEndStopped = String "stopped"

runEndText :: RunEnd -> Text
runEndText RunEndFailed = "failed"
runEndText RunEndStopped = "stopped"

instance Held RunEnd where heldAs _ = Component "RunEnd"
