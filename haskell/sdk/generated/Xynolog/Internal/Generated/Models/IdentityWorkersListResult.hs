-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.IdentityWorkersListResult (IdentityWorkersListResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.IdentityWorker
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data IdentityWorkersListResult = IdentityWorkersListResult
  { identityWorkersListResultWorkers :: [IdentityWorker]
  }
  deriving (Eq, Show)

instance FromJSON IdentityWorkersListResult where parseJSON = checked "IdentityWorkersListResult" $ withObject "IdentityWorkersListResult" (\fields -> IdentityWorkersListResult <$> (fields .: "workers"))

instance ToJSON IdentityWorkersListResult where toJSON value = Object (KM.fromList (concat [[("workers", toJSON (identityWorkersListResultWorkers value))]]))

instance Held IdentityWorkersListResult where heldAs _ = Component "IdentityWorkersListResult"
