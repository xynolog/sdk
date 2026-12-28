-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkersRemoveParams (WorkersRemoveParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkersRemoveParams = WorkersRemoveParams
  { workersRemoveParamsApiVersion :: ApiVersion,
    workersRemoveParamsName :: WorkerName
  }
  deriving (Eq, Show)

instance FromJSON WorkersRemoveParams where parseJSON = checked "WorkersRemoveParams" $ withObject "WorkersRemoveParams" (\fields -> WorkersRemoveParams <$> (fields .: "apiVersion") <*> (fields .: "name"))

instance ToJSON WorkersRemoveParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (workersRemoveParamsApiVersion value))], [("name", toJSON (workersRemoveParamsName value))]]))

instance Held WorkersRemoveParams where heldAs _ = Component "WorkersRemoveParams"
