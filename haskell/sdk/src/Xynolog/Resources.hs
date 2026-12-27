{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Resources (getPrimaryRepresentation, getPrimaryMediaType, getResourceEntityTypes, decodeRepresentation, anchoredTextChecksum, unpackAnchoredText) where

import Control.Monad (guard, zipWithM)
import Data.Aeson (Result (..), fromJSON)
import Data.ByteString (ByteString)
import Data.Foldable (asum)
import Data.List (find)
import Data.Scientific (toBoundedInteger)
import Data.Text (Text)
import Data.Text qualified as Text
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.Internal.ReadJson (readJson)
import Xynolog.Internal.Text (decodeRepresentation)
import Xynolog.MediaTypes (derivesTextOf)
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

-- | The checksum of the anchored text a reader of the resource takes, or why
-- there is none to take. The one to take says it was read from the display's
-- bytes, wherever it is among the representations. One read from other bytes
-- would put its words where they are not, and is passed over. There is none to
-- take of a display whose media type has no anchored text (@no-map@), nor where
-- none was read from its bytes (@not-yet@).
anchoredTextChecksum :: ResourceDescriptor -> Either AnchoredTextAbsent Text
anchoredTextChecksum resource = case getPrimaryRepresentation resource of
  Just display
    | derivesTextOf (representationMediaType display) ->
        maybe (absent AnchoredTextAbsentKindNotYet) Right (representationChecksum display >>= readFrom)
  _ -> absent AnchoredTextAbsentKindNoMap
  where
    absent = Left . AnchoredTextAbsent
    readFrom content = asum (map (takenFrom content) (representationsOf resource))
    takenFrom content representation = do
      guard (representationRel representation == Just RepresentationRelAnchoredText)
      guard (representationContentChecksum representation == Just content)
      representationChecksum representation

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
