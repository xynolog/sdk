-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkersAddParams (WorkersAddParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Generated.Models.RootsInitParams
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkersAddParams = WorkersAddParams
  { workersAddParamsApiVersion :: ApiVersion,
    workersAddParamsName :: WorkerName,
    workersAddParamsInference :: RootsInitParamsInference,
    workersAddParamsModel :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON WorkersAddParams where parseJSON = checked "WorkersAddParams" $ withObject "WorkersAddParams" (\fields -> WorkersAddParams <$> (fields .: "apiVersion") <*> (fields .: "name") <*> (fields .: "inference") <*> optional fields "model")

instance ToJSON WorkersAddParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (workersAddParamsApiVersion value))], [("name", toJSON (workersAddParamsName value))], [("inference", toJSON (workersAddParamsInference value))], optionalPair "model" (workersAddParamsModel value)]))

instance Held WorkersAddParams where heldAs _ = Component "WorkersAddParams"
