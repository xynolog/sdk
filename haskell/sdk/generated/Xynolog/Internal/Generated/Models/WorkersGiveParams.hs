-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkersGiveParams (WorkersGiveParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Generated.Models.LocalTarget
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkersGiveParams = WorkersGiveParams
  { workersGiveParamsApiVersion :: ApiVersion,
    workersGiveParamsName :: WorkerName,
    workersGiveParamsTarget :: LocalTarget
  }
  deriving (Eq, Show)

instance FromJSON WorkersGiveParams where parseJSON = checked "WorkersGiveParams" $ withObject "WorkersGiveParams" (\fields -> WorkersGiveParams <$> (fields .: "apiVersion") <*> (fields .: "name") <*> (fields .: "target"))

instance ToJSON WorkersGiveParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (workersGiveParamsApiVersion value))], [("name", toJSON (workersGiveParamsName value))], [("target", toJSON (workersGiveParamsTarget value))]]))

instance Held WorkersGiveParams where heldAs _ = Component "WorkersGiveParams"
