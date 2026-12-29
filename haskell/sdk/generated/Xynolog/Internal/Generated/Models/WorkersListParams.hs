-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkersListParams (WorkersListParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkersListParams = WorkersListParams
  { workersListParamsApiVersion :: ApiVersion
  }
  deriving (Eq, Show)

instance FromJSON WorkersListParams where parseJSON = checked "WorkersListParams" $ withObject "WorkersListParams" (\fields -> WorkersListParams <$> (fields .: "apiVersion"))

instance ToJSON WorkersListParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (workersListParamsApiVersion value))]]))

instance Held WorkersListParams where heldAs _ = Component "WorkersListParams"
