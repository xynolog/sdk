-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.SpecificResource (SpecificResource (..), SpecificResourceType (..), specificResourceTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnnotationSelector
import Xynolog.Internal.Generated.Models.BodyPurpose
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data SpecificResource = SpecificResource
  { specificResourceType :: SpecificResourceType,
    specificResourceSource :: ResourceId,
    specificResourceSelector :: Maybe AnnotationSelector,
    specificResourcePurpose :: Maybe BodyPurpose
  }
  deriving (Eq, Show)

instance FromJSON SpecificResource where parseJSON = checked "SpecificResource" $ withObject "SpecificResource" (\fields -> SpecificResource <$> (fields .: "type") <*> (fields .: "source") <*> optional fields "selector" <*> optional fields "purpose")

instance ToJSON SpecificResource where toJSON value = Object (KM.fromList (concat [[("type", toJSON (specificResourceType value))], [("source", toJSON (specificResourceSource value))], optionalPair "selector" (specificResourceSelector value), optionalPair "purpose" (specificResourcePurpose value)]))

instance Held SpecificResource where heldAs _ = Component "SpecificResource"

data SpecificResourceType = SpecificResourceTypeSpecificResource deriving (Eq, Show)

instance FromJSON SpecificResourceType where parseJSON = \value -> if value == String "SpecificResource" then pure SpecificResourceTypeSpecificResource else fail "unknown enumeration member"

instance ToJSON SpecificResourceType where toJSON SpecificResourceTypeSpecificResource = String "SpecificResource"

specificResourceTypeText :: SpecificResourceType -> Text
specificResourceTypeText SpecificResourceTypeSpecificResource = "SpecificResource"
