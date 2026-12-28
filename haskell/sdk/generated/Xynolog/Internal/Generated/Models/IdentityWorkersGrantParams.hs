-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.IdentityWorkersGrantParams (IdentityWorkersGrantParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Generated.Models.LocalTarget
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data IdentityWorkersGrantParams = IdentityWorkersGrantParams
  { identityWorkersGrantParamsApiVersion :: ApiVersion,
    identityWorkersGrantParamsTarget :: LocalTarget,
    identityWorkersGrantParamsName :: WorkerName,
    identityWorkersGrantParamsKey :: Text
  }
  deriving (Eq, Show)

instance FromJSON IdentityWorkersGrantParams where parseJSON = checked "IdentityWorkersGrantParams" $ withObject "IdentityWorkersGrantParams" (\fields -> IdentityWorkersGrantParams <$> (fields .: "apiVersion") <*> (fields .: "target") <*> (fields .: "name") <*> (fields .: "key"))

instance ToJSON IdentityWorkersGrantParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (identityWorkersGrantParamsApiVersion value))], [("target", toJSON (identityWorkersGrantParamsTarget value))], [("name", toJSON (identityWorkersGrantParamsName value))], [("key", toJSON (identityWorkersGrantParamsKey value))]]))

instance Held IdentityWorkersGrantParams where heldAs _ = Component "IdentityWorkersGrantParams"
