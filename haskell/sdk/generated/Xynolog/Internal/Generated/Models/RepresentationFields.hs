-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RepresentationFields (RepresentationFields (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AddedRepresentationRole
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RepresentationFields = RepresentationFields
  { representationFieldsFormat :: Text,
    representationFieldsRel :: AddedRepresentationRole,
    representationFieldsStorageUri :: Text,
    representationFieldsLanguage :: Maybe Text,
    representationFieldsInstrument :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON RepresentationFields where parseJSON = checked "RepresentationFields" $ withObject "RepresentationFields" (\fields -> RepresentationFields <$> (fields .: "format") <*> (fields .: "rel") <*> (fields .: "storageUri") <*> optional fields "language" <*> optional fields "instrument")

instance ToJSON RepresentationFields where toJSON value = Object (KM.fromList (concat [[("format", toJSON (representationFieldsFormat value))], [("rel", toJSON (representationFieldsRel value))], [("storageUri", toJSON (representationFieldsStorageUri value))], optionalPair "language" (representationFieldsLanguage value), optionalPair "instrument" (representationFieldsInstrument value)]))

instance Held RepresentationFields where heldAs _ = Component "RepresentationFields"
