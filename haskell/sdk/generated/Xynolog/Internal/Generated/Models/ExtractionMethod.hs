-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ExtractionMethod (ExtractionMethod (..), extractionMethodText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ExtractionMethod = ExtractionMethodPdfTextLayer | ExtractionMethodTable | ExtractionMethodForm | ExtractionMethodOcr | ExtractionMethodTranscribed deriving (Eq, Show)

instance FromJSON ExtractionMethod where parseJSON = checked "ExtractionMethod" $ \value -> if value == String "pdf-text-layer" then pure ExtractionMethodPdfTextLayer else if value == String "table" then pure ExtractionMethodTable else if value == String "form" then pure ExtractionMethodForm else if value == String "ocr" then pure ExtractionMethodOcr else if value == String "transcribed" then pure ExtractionMethodTranscribed else fail "unknown enumeration member"

instance ToJSON ExtractionMethod where
  toJSON ExtractionMethodPdfTextLayer = String "pdf-text-layer"
  toJSON ExtractionMethodTable = String "table"
  toJSON ExtractionMethodForm = String "form"
  toJSON ExtractionMethodOcr = String "ocr"
  toJSON ExtractionMethodTranscribed = String "transcribed"

extractionMethodText :: ExtractionMethod -> Text
extractionMethodText ExtractionMethodPdfTextLayer = "pdf-text-layer"
extractionMethodText ExtractionMethodTable = "table"
extractionMethodText ExtractionMethodForm = "form"
extractionMethodText ExtractionMethodOcr = "ocr"
extractionMethodText ExtractionMethodTranscribed = "transcribed"

instance Held ExtractionMethod where heldAs _ = Component "ExtractionMethod"
