-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ResourceAtChecksum (ResourceAtChecksum (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ResourceAtChecksum = ResourceAtChecksum
  { resourceAtChecksumResourceId :: ResourceId,
    resourceAtChecksumContentChecksum :: Text
  }
  deriving (Eq, Show)

instance FromJSON ResourceAtChecksum where parseJSON = checked "ResourceAtChecksum" $ withObject "ResourceAtChecksum" (\fields -> ResourceAtChecksum <$> (fields .: "resourceId") <*> (fields .: "contentChecksum"))

instance ToJSON ResourceAtChecksum where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (resourceAtChecksumResourceId value))], [("contentChecksum", toJSON (resourceAtChecksumContentChecksum value))]]))

instance Held ResourceAtChecksum where heldAs _ = Component "ResourceAtChecksum"
