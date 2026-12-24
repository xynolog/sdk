-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ServiceContainer (ServiceContainer (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Image
import Xynolog.Internal.Generated.Models.MemoryLimit
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ServiceContainer = ServiceContainer
  { serviceContainerName :: Text,
    serviceContainerImage :: Image,
    serviceContainerMemory :: MemoryLimit,
    serviceContainerStartedAt :: Text
  }
  deriving (Eq, Show)

instance FromJSON ServiceContainer where parseJSON = checked "ServiceContainer" $ withObject "ServiceContainer" (\fields -> ServiceContainer <$> (fields .: "name") <*> (fields .: "image") <*> (fields .: "memory") <*> (fields .: "startedAt"))

instance ToJSON ServiceContainer where toJSON value = Object (KM.fromList (concat [[("name", toJSON (serviceContainerName value))], [("image", toJSON (serviceContainerImage value))], [("memory", toJSON (serviceContainerMemory value))], [("startedAt", toJSON (serviceContainerStartedAt value))]]))

instance Held ServiceContainer where heldAs _ = Component "ServiceContainer"
