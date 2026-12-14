-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RuntimesStatusParams (RuntimesStatusParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RuntimesStatusParams = RuntimesStatusParams
  { runtimesStatusParamsApiVersion :: ApiVersion
  }
  deriving (Eq, Show)

instance FromJSON RuntimesStatusParams where parseJSON = checked "RuntimesStatusParams" $ withObject "RuntimesStatusParams" (\fields -> RuntimesStatusParams <$> (fields .: "apiVersion"))

instance ToJSON RuntimesStatusParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (runtimesStatusParamsApiVersion value))]]))

instance Held RuntimesStatusParams where heldAs _ = Component "RuntimesStatusParams"
