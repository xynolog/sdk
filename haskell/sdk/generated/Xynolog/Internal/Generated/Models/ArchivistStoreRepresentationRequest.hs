-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ArchivistStoreRepresentationRequest (ArchivistStoreRepresentationRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnchoredTextUpload
import Xynolog.Internal.Generated.Models.RepresentationUpload

data ArchivistStoreRepresentationRequest = ArchivistStoreRepresentationRequestRepresentationUpload RepresentationUpload | ArchivistStoreRepresentationRequestAnchoredTextUpload AnchoredTextUpload deriving (Eq, Show)

instance FromJSON ArchivistStoreRepresentationRequest where parseJSON = \value -> readMember "ArchivistStoreRepresentationRequest" [([Signature {signatureKind = ObjectKind, signatureRequired = ["format", "rel", "storageUri", "file"], signatureAllowed = Nothing, signatureFixed = [("rel", [String "source", String "thumbnail", String "preview", String "optimized", String "other"])], signatureShape = Nothing, signatureValues = Nothing}], ArchivistStoreRepresentationRequestRepresentationUpload <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["format", "rel", "contentChecksum", "file"], signatureAllowed = Nothing, signatureFixed = [("format", [String "application/vnd.xynolog.anchored-text+json"]), ("rel", [String "anchored-text"])], signatureShape = Nothing, signatureValues = Nothing}], ArchivistStoreRepresentationRequestAnchoredTextUpload <$> parseJSON value)] value

instance ToJSON ArchivistStoreRepresentationRequest where
  toJSON (ArchivistStoreRepresentationRequestRepresentationUpload value) = toJSON value
  toJSON (ArchivistStoreRepresentationRequestAnchoredTextUpload value) = toJSON value
