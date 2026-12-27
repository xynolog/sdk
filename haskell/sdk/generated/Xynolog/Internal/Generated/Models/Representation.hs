-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Representation (Representation (..), RepresentationRel (..), representationRelText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Scientific (Scientific)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Agent
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.OneOrMoreStrings
import Xynolog.Internal.Generated.Models.OneOrMoreUris
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Representation = Representation
  { representationId :: Maybe Text,
    representationType :: Maybe OneOrMoreStrings,
    representationMediaType :: Text,
    representationStorageUri :: Maybe Text,
    representationFilename :: Maybe Text,
    representationByteSize :: Maybe Integer,
    representationChecksum :: Maybe Text,
    representationEncoding :: Maybe Text,
    representationLanguage :: Maybe Text,
    representationWidth :: Maybe Integer,
    representationHeight :: Maybe Integer,
    representationDuration :: Maybe Scientific,
    representationCreated :: Maybe Text,
    representationModified :: Maybe Text,
    representationConformsTo :: Maybe OneOrMoreUris,
    representationTags :: Maybe [Text],
    representationRel :: Maybe RepresentationRel,
    representationContentChecksum :: Maybe Text,
    representationGenerator :: Maybe Agent,
    representationInstrument :: Maybe [Instrument],
    representationAdditionalProperties :: KM.KeyMap Value
  }
  deriving (Eq, Show)

instance FromJSON Representation where parseJSON = checked "Representation" $ withObject "Representation" (\fields -> Representation <$> optional fields "@id" <*> optional fields "@type" <*> (fields .: "mediaType") <*> optional fields "storageUri" <*> optional fields "filename" <*> optional fields "byteSize" <*> optional fields "checksum" <*> optional fields "encoding" <*> optional fields "language" <*> optional fields "width" <*> optional fields "height" <*> optional fields "duration" <*> optional fields "created" <*> optional fields "modified" <*> optional fields "conformsTo" <*> optional fields "tags" <*> optional fields "rel" <*> optional fields "contentChecksum" <*> optional fields "generator" <*> optional fields "instrument" <*> traverse parseJSON (withoutFields ["@id", "@type", "mediaType", "storageUri", "filename", "byteSize", "checksum", "encoding", "language", "width", "height", "duration", "created", "modified", "conformsTo", "tags", "rel", "contentChecksum", "generator", "instrument"] fields))

instance ToJSON Representation where toJSON value = Object (KM.fromList (concat [optionalPair "@id" (representationId value), optionalPair "@type" (representationType value), [("mediaType", toJSON (representationMediaType value))], optionalPair "storageUri" (representationStorageUri value), optionalPair "filename" (representationFilename value), optionalPair "byteSize" (representationByteSize value), optionalPair "checksum" (representationChecksum value), optionalPair "encoding" (representationEncoding value), optionalPair "language" (representationLanguage value), optionalPair "width" (representationWidth value), optionalPair "height" (representationHeight value), optionalPair "duration" (representationDuration value), optionalPair "created" (representationCreated value), optionalPair "modified" (representationModified value), optionalPair "conformsTo" (representationConformsTo value), optionalPair "tags" (representationTags value), optionalPair "rel" (representationRel value), optionalPair "contentChecksum" (representationContentChecksum value), optionalPair "generator" (representationGenerator value), optionalPair "instrument" (representationInstrument value)]) <> fmap toJSON (withoutFields ["@id", "@type", "mediaType", "storageUri", "filename", "byteSize", "checksum", "encoding", "language", "width", "height", "duration", "created", "modified", "conformsTo", "tags", "rel", "contentChecksum", "generator", "instrument"] (representationAdditionalProperties value)))

instance Held Representation where heldAs _ = Component "Representation"

data RepresentationRel = RepresentationRelDisplay | RepresentationRelSource | RepresentationRelThumbnail | RepresentationRelPreview | RepresentationRelOptimized | RepresentationRelAnchoredText | RepresentationRelOther deriving (Eq, Show)

instance FromJSON RepresentationRel where parseJSON = \value -> if value == String "display" then pure RepresentationRelDisplay else if value == String "source" then pure RepresentationRelSource else if value == String "thumbnail" then pure RepresentationRelThumbnail else if value == String "preview" then pure RepresentationRelPreview else if value == String "optimized" then pure RepresentationRelOptimized else if value == String "anchored-text" then pure RepresentationRelAnchoredText else if value == String "other" then pure RepresentationRelOther else fail "unknown enumeration member"

instance ToJSON RepresentationRel where
  toJSON RepresentationRelDisplay = String "display"
  toJSON RepresentationRelSource = String "source"
  toJSON RepresentationRelThumbnail = String "thumbnail"
  toJSON RepresentationRelPreview = String "preview"
  toJSON RepresentationRelOptimized = String "optimized"
  toJSON RepresentationRelAnchoredText = String "anchored-text"
  toJSON RepresentationRelOther = String "other"

representationRelText :: RepresentationRel -> Text
representationRelText RepresentationRelDisplay = "display"
representationRelText RepresentationRelSource = "source"
representationRelText RepresentationRelThumbnail = "thumbnail"
representationRelText RepresentationRelPreview = "preview"
representationRelText RepresentationRelOptimized = "optimized"
representationRelText RepresentationRelAnchoredText = "anchored-text"
representationRelText RepresentationRelOther = "other"
