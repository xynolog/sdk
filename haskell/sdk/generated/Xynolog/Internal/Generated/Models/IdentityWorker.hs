-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.IdentityWorker (IdentityWorker (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data IdentityWorker = IdentityWorker
  { identityWorkerName :: WorkerName,
    identityWorkerIdentity :: Text,
    identityWorkerEnabled :: Bool
  }
  deriving (Eq, Show)

instance FromJSON IdentityWorker where parseJSON = checked "IdentityWorker" $ withObject "IdentityWorker" (\fields -> IdentityWorker <$> (fields .: "name") <*> (fields .: "identity") <*> (fields .: "enabled"))

instance ToJSON IdentityWorker where toJSON value = Object (KM.fromList (concat [[("name", toJSON (identityWorkerName value))], [("identity", toJSON (identityWorkerIdentity value))], [("enabled", toJSON (identityWorkerEnabled value))]]))

instance Held IdentityWorker where heldAs _ = Component "IdentityWorker"
