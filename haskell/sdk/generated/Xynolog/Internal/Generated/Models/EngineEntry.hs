-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.EngineEntry (EngineEntry (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Engine
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data EngineEntry = EngineEntry
  { engineEntryEngine :: Engine
  }
  deriving (Eq, Show)

instance FromJSON EngineEntry where parseJSON = checked "EngineEntry" $ withObject "EngineEntry" (\fields -> EngineEntry <$> (fields .: "engine"))

instance ToJSON EngineEntry where toJSON value = Object (KM.fromList (concat [[("engine", toJSON (engineEntryEngine value))]]))

instance Held EngineEntry where heldAs _ = Component "EngineEntry"
