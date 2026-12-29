-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PageAnchoredText (PageAnchoredText (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.PageAnchoredTextDeclined
import Xynolog.Internal.Generated.Models.PageAnchoredTextExtracted
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data PageAnchoredText = PageAnchoredTextPageAnchoredTextExtracted PageAnchoredTextExtracted | PageAnchoredTextPageAnchoredTextDeclined PageAnchoredTextDeclined deriving (Eq, Show)

instance FromJSON PageAnchoredText where parseJSON = checked "PageAnchoredText" $ \value -> readMember "PageAnchoredText" [([Signature {signatureKind = ObjectKind, signatureRequired = ["text", "lines", "method"], signatureAllowed = Just ["text", "lines", "method", "pdfClass", "ocrConfidence", "unreadPages"], signatureFixed = [("method", [String "pdf-text-layer", String "table", String "form", String "ocr", String "transcribed"]), ("pdfClass", [String "A", String "B", String "C", String "D", String "E", String "F", String "G"])], signatureShape = Nothing, signatureValues = Nothing}], PageAnchoredTextPageAnchoredTextExtracted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["declined"], signatureAllowed = Just ["declined"], signatureFixed = [("declined", [String "no-text-layer", String "encrypted", String "corrupt", String "too-large", String "language-not-taken"])], signatureShape = Nothing, signatureValues = Nothing}], PageAnchoredTextPageAnchoredTextDeclined <$> parseJSON value)] value

instance ToJSON PageAnchoredText where
  toJSON (PageAnchoredTextPageAnchoredTextExtracted value) = toJSON value
  toJSON (PageAnchoredTextPageAnchoredTextDeclined value) = toJSON value

instance Held PageAnchoredText where heldAs _ = Component "PageAnchoredText"
