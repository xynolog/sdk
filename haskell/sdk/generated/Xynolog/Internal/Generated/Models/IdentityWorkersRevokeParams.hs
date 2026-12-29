-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.IdentityWorkersRevokeParams (IdentityWorkersRevokeParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Generated.Models.LocalTarget
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data IdentityWorkersRevokeParams = IdentityWorkersRevokeParams
  { identityWorkersRevokeParamsApiVersion :: ApiVersion,
    identityWorkersRevokeParamsTarget :: LocalTarget,
    identityWorkersRevokeParamsName :: WorkerName
  }
  deriving (Eq, Show)

instance FromJSON IdentityWorkersRevokeParams where parseJSON = checked "IdentityWorkersRevokeParams" $ withObject "IdentityWorkersRevokeParams" (\fields -> IdentityWorkersRevokeParams <$> (fields .: "apiVersion") <*> (fields .: "target") <*> (fields .: "name"))

instance ToJSON IdentityWorkersRevokeParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (identityWorkersRevokeParamsApiVersion value))], [("target", toJSON (identityWorkersRevokeParamsTarget value))], [("name", toJSON (identityWorkersRevokeParamsName value))]]))

instance Held IdentityWorkersRevokeParams where heldAs _ = Component "IdentityWorkersRevokeParams"
