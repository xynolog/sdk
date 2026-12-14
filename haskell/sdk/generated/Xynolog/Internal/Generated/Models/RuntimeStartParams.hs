-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RuntimeStartParams (RuntimeStartParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Generated.Models.Runtime
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RuntimeStartParams = RuntimeStartParams
  { runtimeStartParamsApiVersion :: ApiVersion,
    runtimeStartParamsRuntime :: Runtime
  }
  deriving (Eq, Show)

instance FromJSON RuntimeStartParams where parseJSON = checked "RuntimeStartParams" $ withObject "RuntimeStartParams" (\fields -> RuntimeStartParams <$> (fields .: "apiVersion") <*> (fields .: "runtime"))

instance ToJSON RuntimeStartParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (runtimeStartParamsApiVersion value))], [("runtime", toJSON (runtimeStartParamsRuntime value))]]))

instance Held RuntimeStartParams where heldAs _ = Component "RuntimeStartParams"
