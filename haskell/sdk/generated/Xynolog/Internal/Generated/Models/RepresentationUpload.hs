-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RepresentationUpload (RepresentationUpload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AddedRepresentationRole
import Xynolog.Internal.Generated.Models.Binary
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data RepresentationUpload = RepresentationUpload
  { representationUploadFormat :: Text,
    representationUploadRel :: AddedRepresentationRole,
    representationUploadStorageUri :: Text,
    representationUploadLanguage :: Maybe Text,
    representationUploadInstrument :: Maybe Text,
    representationUploadFile :: Binary
  }
  deriving (Eq, Show)

instance FromJSON RepresentationUpload where parseJSON = checked "RepresentationUpload" $ withObject "RepresentationUpload" (\fields -> RepresentationUpload <$> (fields .: "format") <*> (fields .: "rel") <*> (fields .: "storageUri") <*> optional fields "language" <*> optional fields "instrument" <*> (fields .: "file"))

instance ToJSON RepresentationUpload where toJSON value = Object (KM.fromList (concat [[("format", toJSON (representationUploadFormat value))], [("rel", toJSON (representationUploadRel value))], [("storageUri", toJSON (representationUploadStorageUri value))], optionalPair "language" (representationUploadLanguage value), optionalPair "instrument" (representationUploadInstrument value), [("file", toJSON (representationUploadFile value))]]))

instance Held RepresentationUpload where heldAs _ = Component "RepresentationUpload"
