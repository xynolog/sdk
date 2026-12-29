-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LogsFollowParams (LogsFollowParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Generated.Models.Runtime
import Xynolog.Internal.Generated.Models.Target
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data LogsFollowParams = LogsFollowParams
  { logsFollowParamsApiVersion :: ApiVersion,
    logsFollowParamsTarget :: Maybe Target,
    logsFollowParamsRuntime :: Maybe Runtime,
    logsFollowParamsService :: Maybe Text,
    logsFollowParamsWorker :: Maybe WorkerName
  }
  deriving (Eq, Show)

instance FromJSON LogsFollowParams where parseJSON = checked "LogsFollowParams" $ withObject "LogsFollowParams" (\fields -> LogsFollowParams <$> (fields .: "apiVersion") <*> optional fields "target" <*> optional fields "runtime" <*> optional fields "service" <*> optional fields "worker")

instance ToJSON LogsFollowParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (logsFollowParamsApiVersion value))], optionalPair "target" (logsFollowParamsTarget value), optionalPair "runtime" (logsFollowParamsRuntime value), optionalPair "service" (logsFollowParamsService value), optionalPair "worker" (logsFollowParamsWorker value)]))

instance Held LogsFollowParams where heldAs _ = Component "LogsFollowParams"
