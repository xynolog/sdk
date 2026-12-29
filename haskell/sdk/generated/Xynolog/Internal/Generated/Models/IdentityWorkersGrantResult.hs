-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.IdentityWorkersGrantResult (IdentityWorkersGrantResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.IdentityWorker
import Xynolog.Internal.Generated.Models.KbDid
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data IdentityWorkersGrantResult = IdentityWorkersGrantResult
  { identityWorkersGrantResultWorker :: IdentityWorker,
    identityWorkersGrantResultCreated :: Bool,
    identityWorkersGrantResultDid :: KbDid,
    identityWorkersGrantResultGateway :: Text,
    identityWorkersGrantResultClientId :: Text
  }
  deriving (Eq, Show)

instance FromJSON IdentityWorkersGrantResult where parseJSON = checked "IdentityWorkersGrantResult" $ withObject "IdentityWorkersGrantResult" (\fields -> IdentityWorkersGrantResult <$> (fields .: "worker") <*> (fields .: "created") <*> (fields .: "did") <*> (fields .: "gateway") <*> (fields .: "clientId"))

instance ToJSON IdentityWorkersGrantResult where toJSON value = Object (KM.fromList (concat [[("worker", toJSON (identityWorkersGrantResultWorker value))], [("created", toJSON (identityWorkersGrantResultCreated value))], [("did", toJSON (identityWorkersGrantResultDid value))], [("gateway", toJSON (identityWorkersGrantResultGateway value))], [("clientId", toJSON (identityWorkersGrantResultClientId value))]]))

instance Held IdentityWorkersGrantResult where heldAs _ = Component "IdentityWorkersGrantResult"
