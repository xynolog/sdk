-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.UploadRepresentationRequest (UploadRepresentationRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnchoredTextUpload
import Xynolog.Internal.Generated.Models.RepresentationUpload

data UploadRepresentationRequest = UploadRepresentationRequestRepresentationUpload RepresentationUpload | UploadRepresentationRequestAnchoredTextUpload AnchoredTextUpload deriving (Eq, Show)

instance FromJSON UploadRepresentationRequest where parseJSON = \value -> readMember "UploadRepresentationRequest" [([Signature {signatureKind = ObjectKind, signatureRequired = ["format", "rel", "storageUri", "file"], signatureAllowed = Nothing, signatureFixed = [("rel", [String "source", String "thumbnail", String "preview", String "optimized", String "other"])], signatureShape = Nothing, signatureValues = Nothing}], UploadRepresentationRequestRepresentationUpload <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["format", "rel", "contentChecksum", "file"], signatureAllowed = Nothing, signatureFixed = [("format", [String "application/vnd.xynolog.anchored-text+json"]), ("rel", [String "anchored-text"])], signatureShape = Nothing, signatureValues = Nothing}], UploadRepresentationRequestAnchoredTextUpload <$> parseJSON value)] value

instance ToJSON UploadRepresentationRequest where
  toJSON (UploadRepresentationRequestRepresentationUpload value) = toJSON value
  toJSON (UploadRepresentationRequestAnchoredTextUpload value) = toJSON value
