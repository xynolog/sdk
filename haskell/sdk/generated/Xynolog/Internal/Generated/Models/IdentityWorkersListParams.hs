-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.IdentityWorkersListParams (IdentityWorkersListParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Generated.Models.LocalTarget
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data IdentityWorkersListParams = IdentityWorkersListParams
  { identityWorkersListParamsApiVersion :: ApiVersion,
    identityWorkersListParamsTarget :: LocalTarget
  }
  deriving (Eq, Show)

instance FromJSON IdentityWorkersListParams where parseJSON = checked "IdentityWorkersListParams" $ withObject "IdentityWorkersListParams" (\fields -> IdentityWorkersListParams <$> (fields .: "apiVersion") <*> (fields .: "target"))

instance ToJSON IdentityWorkersListParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (identityWorkersListParamsApiVersion value))], [("target", toJSON (identityWorkersListParamsTarget value))]]))

instance Held IdentityWorkersListParams where heldAs _ = Component "IdentityWorkersListParams"
