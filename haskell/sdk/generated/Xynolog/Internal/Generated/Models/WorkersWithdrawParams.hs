-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkersWithdrawParams (WorkersWithdrawParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Generated.Models.LocalTarget
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkersWithdrawParams = WorkersWithdrawParams
  { workersWithdrawParamsApiVersion :: ApiVersion,
    workersWithdrawParamsName :: WorkerName,
    workersWithdrawParamsTarget :: LocalTarget
  }
  deriving (Eq, Show)

instance FromJSON WorkersWithdrawParams where parseJSON = checked "WorkersWithdrawParams" $ withObject "WorkersWithdrawParams" (\fields -> WorkersWithdrawParams <$> (fields .: "apiVersion") <*> (fields .: "name") <*> (fields .: "target"))

instance ToJSON WorkersWithdrawParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (workersWithdrawParamsApiVersion value))], [("name", toJSON (workersWithdrawParamsName value))], [("target", toJSON (workersWithdrawParamsTarget value))]]))

instance Held WorkersWithdrawParams where heldAs _ = Component "WorkersWithdrawParams"
