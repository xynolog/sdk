-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RuntimesStatusResult (RuntimesStatusResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Runtime
import Xynolog.Internal.Generated.Models.RuntimeState
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RuntimesStatusResult = RuntimesStatusResult
  { runtimesStatusResultRuntimes :: [RuntimeState],
    runtimesStatusResultPreference :: Maybe Runtime,
    runtimesStatusResultChosen :: Maybe Runtime
  }
  deriving (Eq, Show)

instance FromJSON RuntimesStatusResult where parseJSON = checked "RuntimesStatusResult" $ withObject "RuntimesStatusResult" (\fields -> RuntimesStatusResult <$> (fields .: "runtimes") <*> optional fields "preference" <*> optional fields "chosen")

instance ToJSON RuntimesStatusResult where toJSON value = Object (KM.fromList (concat [[("runtimes", toJSON (runtimesStatusResultRuntimes value))], optionalPair "preference" (runtimesStatusResultPreference value), optionalPair "chosen" (runtimesStatusResultChosen value)]))

instance Held RuntimesStatusResult where heldAs _ = Component "RuntimesStatusResult"
