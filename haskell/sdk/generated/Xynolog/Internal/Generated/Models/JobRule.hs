-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobRule (JobRule (..), jobRuleText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobRule = JobRuleResourceText deriving (Eq, Show)

instance FromJSON JobRule where parseJSON = checked "JobRule" $ \value -> if value == String "resource-text" then pure JobRuleResourceText else fail "unknown enumeration member"

instance ToJSON JobRule where toJSON JobRuleResourceText = String "resource-text"

jobRuleText :: JobRule -> Text
jobRuleText JobRuleResourceText = "resource-text"

instance Held JobRule where heldAs _ = Component "JobRule"
