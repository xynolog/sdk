-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.SmelterApplied (SmelterApplied (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data SmelterApplied = SmelterApplied
  { smelterAppliedComment :: Text,
    smelterAppliedEvents :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SmelterApplied where parseJSON = withObject "SmelterApplied" (\fields -> SmelterApplied <$> (fields .: "$comment") <*> (fields .: "events"))

instance ToJSON SmelterApplied where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (smelterAppliedComment value))], [("events", toJSON (smelterAppliedEvents value))]]))
