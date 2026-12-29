-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.EngineWithLimits (EngineWithLimits (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Engine
import Xynolog.Internal.Generated.Models.InferenceLimits
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data EngineWithLimits = EngineWithLimits
  { engineWithLimitsEngine :: Engine,
    engineWithLimitsLimits :: Maybe InferenceLimits
  }
  deriving (Eq, Show)

instance FromJSON EngineWithLimits where parseJSON = checked "EngineWithLimits" $ withObject "EngineWithLimits" (\fields -> EngineWithLimits <$> (fields .: "engine") <*> optional fields "limits")

instance ToJSON EngineWithLimits where toJSON value = Object (KM.fromList (concat [[("engine", toJSON (engineWithLimitsEngine value))], optionalPair "limits" (engineWithLimitsLimits value)]))

instance Held EngineWithLimits where heldAs _ = Component "EngineWithLimits"
