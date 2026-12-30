-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.StewardRulePart (StewardRulePart (..), StewardRulePartNot (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data StewardRulePart = StewardRulePart
  { stewardRulePartNot :: Maybe StewardRulePartNot,
    stewardRulePartWord :: Text,
    stewardRulePartOf :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON StewardRulePart where parseJSON = checked "StewardRulePart" $ withObject "StewardRulePart" (\fields -> StewardRulePart <$> optional fields "not" <*> (fields .: "word") <*> (fields .: "of"))

instance ToJSON StewardRulePart where toJSON value = Object (KM.fromList (concat [optionalPair "not" (stewardRulePartNot value), [("word", toJSON (stewardRulePartWord value))], [("of", toJSON (stewardRulePartOf value))]]))

instance Held StewardRulePart where heldAs _ = Component "StewardRulePart"

data StewardRulePartNot = StewardRulePartNotTrue deriving (Eq, Show)

instance FromJSON StewardRulePartNot where parseJSON = \value -> if value == Bool True then pure StewardRulePartNotTrue else fail "unknown enumeration member"

instance ToJSON StewardRulePartNot where toJSON StewardRulePartNotTrue = Bool True
