{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Resources (getPrimaryRepresentation, getPrimaryMediaType, getResourceEntityTypes, decodeRepresentation, unpackAnchoredText) where

import Control.Monad (zipWithM)
import Data.Aeson (Result (..), fromJSON)
import Data.ByteString (ByteString)
import Data.List (find)
import Data.Scientific (toBoundedInteger)
import Data.Text (Text)
import Data.Text qualified as Text
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.Internal.ReadJson (readJson)
import Xynolog.Internal.Text (decodeRepresentation)
import Xynolog.Types

representationsOf :: ResourceDescriptor -> [Representation]
representationsOf resource = case resourceDescriptorRepresentations resource of
  ResourceDescriptorRepresentationsRepresentation representation -> [representation]
  ResourceDescriptorRepresentationsList representations -> representations

-- | The resource's display: the representation whose @rel@ says so.
getPrimaryRepresentation :: ResourceDescriptor -> Maybe Representation
getPrimaryRepresentation = find ((== Just RepresentationRelDisplay) . representationRel) . representationsOf

getPrimaryMediaType :: ResourceDescriptor -> Maybe Text
getPrimaryMediaType = fmap representationMediaType . getPrimaryRepresentation

getResourceEntityTypes :: ResourceDescriptor -> [Text]
getResourceEntityTypes = maybe [] id . resourceDescriptorEntityTypes

-- | The bytes of an anchored text unpacked: the text with an item for each
-- word, in the file's order, and what the file says of how it was read; or the
-- decline that says why there is none. A file is taken whole or refused whole:
-- one that is no JSON, that is not of the shape 'PageAnchoredText', or that has
-- a word which is no stretch of its text is refused with
-- 'Code.TransportError'.
unpackAnchoredText :: ByteString -> Either TransportError ExtractionOutcome
unpackAnchoredText bytes = either (Left . refused) Right $ do
  value <- either (const (Left "it is no JSON")) Right (readJson bytes)
  packed <- case fromJSON value of Success whole -> Right whole; Error fault -> Left (Text.pack fault)
  case packed of
    PageAnchoredTextPageAnchoredTextDeclined declined ->
      Right (ExtractionOutcomeExtractionDeclined (ExtractionDeclined ExtractionDeclinedKindDeclined (pageAnchoredTextDeclinedDeclined declined)))
    PageAnchoredTextPageAnchoredTextExtracted extracted -> do
      items <- itemsOf extracted
      Right
        ( ExtractionOutcomeExtractedText
            ExtractedText
              { extractedTextText = pageAnchoredTextExtractedText extracted,
                extractedTextItems = items,
                extractedTextKind = ExtractedTextKindExtracted,
                extractedTextMethod = pageAnchoredTextExtractedMethod extracted,
                extractedTextPdfClass = pageAnchoredTextExtractedPdfClass extracted,
                extractedTextOcrConfidence = pageAnchoredTextExtractedOcrConfidence extracted,
                extractedTextUnreadPages = pageAnchoredTextExtractedUnreadPages extracted
              }
        )
  where
    refused why = TransportError Code.TransportError ("The file is not an anchored text: " <> why) Nothing Nothing

itemsOf :: PageAnchoredTextExtracted -> Either Text [PdfTextItem]
itemsOf extracted = concat <$> zipWithM ofLine [0 :: Int ..] (pageAnchoredTextExtractedLines extracted)
  where
    size = Text.length (pageAnchoredTextExtractedText extracted)
    ofLine at line = zipWithM (item at line) [0 :: Int ..] (pageAnchoredTextExtractedLinesItemWords line)
    item _ line _ [x, width, first, after]
      | Just start <- toBoundedInteger first,
        Just end <- toBoundedInteger after,
        0 <= start && start < end && end <= size =
          Right
            PdfTextItem
              { pdfTextItemStart = toInteger start,
                pdfTextItemEnd = toInteger end,
                pdfTextItemPage = pageAnchoredTextExtractedLinesItemP line,
                pdfTextItemX = x,
                pdfTextItemY = pageAnchoredTextExtractedLinesItemY line,
                pdfTextItemWidth = width,
                pdfTextItemHeight = pageAnchoredTextExtractedLinesItemH line
              }
    item at _ place _ = Left ("its `lines[" <> shown at <> "].words[" <> shown place <> "]` is no stretch of its text")
    shown = Text.pack . show
