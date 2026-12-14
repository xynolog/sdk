-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RuntimeStartResult (RuntimeStartResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Runtime
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RuntimeStartResult = RuntimeStartResult
  { runtimeStartResultRuntime :: Runtime
  }
  deriving (Eq, Show)

instance FromJSON RuntimeStartResult where parseJSON = checked "RuntimeStartResult" $ withObject "RuntimeStartResult" (\fields -> RuntimeStartResult <$> (fields .: "runtime"))

instance ToJSON RuntimeStartResult where toJSON value = Object (KM.fromList (concat [[("runtime", toJSON (runtimeStartResultRuntime value))]]))

instance Held RuntimeStartResult where heldAs _ = Component "RuntimeStartResult"
