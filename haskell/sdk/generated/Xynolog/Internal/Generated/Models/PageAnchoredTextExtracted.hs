-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PageAnchoredTextExtracted (PageAnchoredTextExtracted (..), PageAnchoredTextExtractedLinesItem (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Scientific (Scientific)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ExtractionMethod
import Xynolog.Internal.Generated.Models.OcrConfidence
import Xynolog.Internal.Generated.Models.PdfClass
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data PageAnchoredTextExtracted = PageAnchoredTextExtracted
  { pageAnchoredTextExtractedText :: Text,
    pageAnchoredTextExtractedLines :: [PageAnchoredTextExtractedLinesItem],
    pageAnchoredTextExtractedMethod :: ExtractionMethod,
    pageAnchoredTextExtractedPdfClass :: Maybe PdfClass,
    pageAnchoredTextExtractedOcrConfidence :: Maybe OcrConfidence,
    pageAnchoredTextExtractedUnreadPages :: Maybe [Integer]
  }
  deriving (Eq, Show)

instance FromJSON PageAnchoredTextExtracted where parseJSON = checked "PageAnchoredTextExtracted" $ withObject "PageAnchoredTextExtracted" (\fields -> PageAnchoredTextExtracted <$> (fields .: "text") <*> (fields .: "lines") <*> (fields .: "method") <*> optional fields "pdfClass" <*> optional fields "ocrConfidence" <*> optional fields "unreadPages")

instance ToJSON PageAnchoredTextExtracted where toJSON value = Object (KM.fromList (concat [[("text", toJSON (pageAnchoredTextExtractedText value))], [("lines", toJSON (pageAnchoredTextExtractedLines value))], [("method", toJSON (pageAnchoredTextExtractedMethod value))], optionalPair "pdfClass" (pageAnchoredTextExtractedPdfClass value), optionalPair "ocrConfidence" (pageAnchoredTextExtractedOcrConfidence value), optionalPair "unreadPages" (pageAnchoredTextExtractedUnreadPages value)]))

instance Held PageAnchoredTextExtracted where heldAs _ = Component "PageAnchoredTextExtracted"

data PageAnchoredTextExtractedLinesItem = PageAnchoredTextExtractedLinesItem
  { pageAnchoredTextExtractedLinesItemP :: Integer,
    pageAnchoredTextExtractedLinesItemY :: Scientific,
    pageAnchoredTextExtractedLinesItemH :: Scientific,
    pageAnchoredTextExtractedLinesItemWords :: [[Scientific]]
  }
  deriving (Eq, Show)

instance FromJSON PageAnchoredTextExtractedLinesItem where parseJSON = withObject "PageAnchoredTextExtractedLinesItem" (\fields -> PageAnchoredTextExtractedLinesItem <$> (fields .: "p") <*> (fields .: "y") <*> (fields .: "h") <*> (fields .: "words"))

instance ToJSON PageAnchoredTextExtractedLinesItem where toJSON value = Object (KM.fromList (concat [[("p", toJSON (pageAnchoredTextExtractedLinesItemP value))], [("y", toJSON (pageAnchoredTextExtractedLinesItemY value))], [("h", toJSON (pageAnchoredTextExtractedLinesItemH value))], [("words", toJSON (pageAnchoredTextExtractedLinesItemWords value))]]))
