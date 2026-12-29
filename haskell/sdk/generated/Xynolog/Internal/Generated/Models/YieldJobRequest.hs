-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.YieldJobRequest (YieldJobRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.AnchoredTextJobParams
import Xynolog.Internal.Generated.Models.GenerationJobRequest
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data YieldJobRequest = YieldJobRequestGenerationJobRequest GenerationJobRequest | YieldJobRequestAnchoredTextJobParams AnchoredTextJobParams deriving (Eq, Show)

instance FromJSON YieldJobRequest where parseJSON = checked "YieldJobRequest" $ \value -> readMember "YieldJobRequest" [([Signature {signatureKind = ObjectKind, signatureRequired = ["yields", "title", "storageUri"], signatureAllowed = Nothing, signatureFixed = [("yields", [String "resource"]), ("outputMediaType", [String "text/plain", String "text/markdown", String "text/html", String "text/css", String "text/csv", String "text/xml", String "application/json", String "application/xml", String "application/yaml", String "application/x-yaml", String "application/pdf", String "application/msword", String "application/vnd.openxmlformats-officedocument.wordprocessingml.document", String "application/vnd.ms-excel", String "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", String "application/vnd.ms-powerpoint", String "application/vnd.openxmlformats-officedocument.presentationml.presentation", String "application/zip", String "application/gzip", String "application/x-tar", String "application/x-7z-compressed", String "application/octet-stream", String "application/wasm", String "image/png", String "image/jpeg", String "image/gif", String "image/webp", String "image/svg+xml", String "image/bmp", String "image/tiff", String "image/x-icon", String "application/vnd.apple.drawing", String "application/vnd.xynolog.anchored-text+json", String "video/mp4", String "video/mpeg", String "video/webm", String "video/ogg", String "video/quicktime", String "video/x-msvideo", String "audio/mpeg", String "audio/wav", String "audio/ogg", String "audio/webm", String "audio/aac", String "audio/flac", String "audio/mp4", String "text/javascript", String "application/javascript", String "text/x-typescript", String "application/typescript", String "text/x-python", String "text/x-java", String "text/x-c", String "text/x-c++", String "text/x-csharp", String "text/x-go", String "text/x-rust", String "text/x-ruby", String "text/x-php", String "text/x-swift", String "text/x-kotlin", String "text/x-shell", String "font/woff", String "font/woff2", String "font/ttf", String "font/otf"])], signatureShape = Nothing, signatureValues = Nothing}], YieldJobRequestGenerationJobRequest <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["yields", "mediaType"], signatureAllowed = Just ["yields", "mediaType", "replaces"], signatureFixed = [("yields", [String "anchored-text"]), ("mediaType", [String "application/pdf"])], signatureShape = Nothing, signatureValues = Nothing}], YieldJobRequestAnchoredTextJobParams <$> parseJSON value)] value

instance ToJSON YieldJobRequest where
  toJSON (YieldJobRequestGenerationJobRequest value) = toJSON value
  toJSON (YieldJobRequestAnchoredTextJobParams value) = toJSON value

instance Held YieldJobRequest where heldAs _ = Component "YieldJobRequest"
