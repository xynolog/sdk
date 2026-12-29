-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ResourceMade (ResourceMade (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ResourceMade = ResourceMade
  { resourceMadeResourceId :: ResourceId,
    resourceMadeResourceName :: Text
  }
  deriving (Eq, Show)

instance FromJSON ResourceMade where parseJSON = checked "ResourceMade" $ withObject "ResourceMade" (\fields -> ResourceMade <$> (fields .: "resourceId") <*> (fields .: "resourceName"))

instance ToJSON ResourceMade where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (resourceMadeResourceId value))], [("resourceName", toJSON (resourceMadeResourceName value))]]))

instance Held ResourceMade where heldAs _ = Component "ResourceMade"
