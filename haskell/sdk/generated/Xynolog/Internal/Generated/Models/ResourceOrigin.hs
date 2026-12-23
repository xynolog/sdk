-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ResourceOrigin (ResourceOrigin (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.OriginLearned
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ResourceOrigin = ResourceOrigin
  { resourceOriginAddress :: Text,
    resourceOriginLearned :: OriginLearned
  }
  deriving (Eq, Show)

instance FromJSON ResourceOrigin where parseJSON = checked "ResourceOrigin" $ withObject "ResourceOrigin" (\fields -> ResourceOrigin <$> (fields .: "address") <*> (fields .: "learned"))

instance ToJSON ResourceOrigin where toJSON value = Object (KM.fromList (concat [[("address", toJSON (resourceOriginAddress value))], [("learned", toJSON (resourceOriginLearned value))]]))

instance Held ResourceOrigin where heldAs _ = Component "ResourceOrigin"
