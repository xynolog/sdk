{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Annotations.Pdf (locate, pdfFragment, pdfRectangle, under) where

import Control.Monad (guard)
import Data.Char (isDigit)
import Data.Int (Int64)
import Data.List (intercalate, sortOn)
import Data.List.NonEmpty (NonEmpty (..))
import Data.List.NonEmpty qualified as NE
import Data.Maybe (listToMaybe, mapMaybe)
import Data.Scientific (Scientific, fromFloatDigits, toBoundedInteger, toRealFloat)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import Xynolog.Internal.Annotations.Spans (between, whiteSpace)
import Xynolog.Internal.Codec (decimalText, nearestDouble, pastDoubles)
import Xynolog.Internal.ReadJson (readJson)
import Xynolog.Types

locate :: AnchoredText -> Integer -> Integer -> ([PdfTextItem], [PdfCoordinate])
locate anchored start end
  | start == end = ([], [])
  | otherwise = (overlapping, concat [map (spanning page) (linesOf [item | item <- overlapping, pdfTextItemPage item == page]) | page <- pages])
  where
    overlapping = [item | item <- anchoredTextItems anchored, pdfTextItemStart item < end, pdfTextItemEnd item > start]
    pages = foldl' (\seen item -> if pdfTextItemPage item `elem` seen then seen else seen ++ [pdfTextItemPage item]) [] overlapping
    linesOf = reverse . foldl' add [] . sortOn (\item -> (negate (pdfTextItemY item), pdfTextItemX item))
    add [] item = [item :| []]
    add groups@(prior : rest) item =
      if abs (pdfTextItemY item - pdfTextItemY (NE.head prior)) <= 2
        then (prior <> pure item) : rest
        else (item :| []) : groups
    cut item offset =
      pdfTextItemX item
        + fromFloatDigits
          ((toRealFloat (pdfTextItemWidth item) :: Double) * fromInteger (offset - pdfTextItemStart item) / fromInteger (pdfTextItemEnd item - pdfTextItemStart item))
    edges item =
      ( if pdfTextItemStart item < start then cut item start else pdfTextItemX item,
        if pdfTextItemEnd item > end then cut item end else pdfTextItemX item + pdfTextItemWidth item
      )
    spanning page values =
      let line = NE.toList values
          points = map edges line
          left = minimum (map fst points)
          right = maximum (map snd points)
          bottom = minimum (map pdfTextItemY line)
          top = maximum [pdfTextItemY item + pdfTextItemHeight item | item <- line]
       in PdfCoordinate {pdfCoordinateHeight = (top - bottom), pdfCoordinatePage = page, pdfCoordinateWidth = (right - left), pdfCoordinateX = left, pdfCoordinateY = bottom}

-- A rectangle on a page of a PDF, written as a FragmentSelector and read from
-- one. A rectangle is in PDF points from the bottom-left corner of its page, y
-- growing upward. A selector's value has the parameters of RFC 3778, page and
-- viewrect, and not its rectangle, which the RFC measures from the page's top
-- left corner. How a value is written and read is Protocol's own rule:
-- protocol/specs/src/annotations/pdf-fragment-cases.json holds it, for this and
-- for every other SDK.

-- | The greatest page a 'PdfCoordinate' has. The first is 1.
lastPage :: Integer
lastPage = 9007199254740991

-- | The selector of a rectangle on a page of a PDF, for an annotation drawn
-- there. 'pdfRectangle' reads it back as the same rectangle.
--
-- A rectangle that no reader would find is refused, and 'Left' says why: one on
-- a page below 1 or above 9007199254740991, or with a number past the greatest
-- double.
pdfFragment :: PdfCoordinate -> Either String FragmentSelector
pdfFragment rectangle
  | page < 1 || page > lastPage = Left (show page ++ " is no page of a PDF: the first is 1, and the last " ++ show lastPage)
  | any pastDoubles viewrect = Left (intercalate "," (map show viewrect) ++ " is no rectangle on a page of a PDF: its numbers are not all finite")
  | otherwise =
      Right
        FragmentSelector
          { fragmentSelectorType = FragmentSelectorTypeFragmentSelector,
            fragmentSelectorValue = Text.pack ("page=" ++ show page ++ "&viewrect=" ++ intercalate "," (map decimalText viewrect)),
            fragmentSelectorConformsTo = Just "http://tools.ietf.org/rfc/rfc3778"
          }
  where
    page = pdfCoordinatePage rectangle
    viewrect = [pdfCoordinateX rectangle, pdfCoordinateY rectangle, pdfCoordinateWidth rectangle, pdfCoordinateHeight rectangle]

-- | The rectangle on a page of a PDF that a selector finds. 'Nothing' where it
-- finds none: a recording's selector, or one whose value lacks a @page@ or a
-- @viewrect@ or has one that is none. What the selector conforms to is not
-- read.
pdfRectangle :: FragmentSelector -> Maybe PdfCoordinate
pdfRectangle selector = do
  digits <- parameter "page"
  guard (isDigits digits)
  page <- toInteger <$> (magnitude digits >>= toBoundedInteger :: Maybe Int64)
  guard (1 <= page && page <= lastPage)
  [x, y, width, height] <- traverse number . Text.splitOn "," =<< parameter "viewrect"
  pure PdfCoordinate {pdfCoordinatePage = page, pdfCoordinateX = x, pdfCoordinateY = y, pdfCoordinateWidth = width, pdfCoordinateHeight = height}
  where
    parameter name = listToMaybe (mapMaybe (Text.stripPrefix (name <> "=")) (Text.splitOn "&" (fragmentSelectorValue selector)))
    isDigits text = not (Text.null text) && Text.all isDigit text
    -- Digits, and a point and digits or not. They are read as JSON is, which
    -- has no zeros before a number, and no number past the greatest double.
    magnitude :: Text -> Maybe Scientific
    magnitude text = do
      let (whole, fraction) = Text.breakOn "." text
          significant = Text.dropWhile (== '0') whole
      guard (isDigits whole && (Text.null fraction || isDigits (Text.drop 1 fraction)))
      either (const Nothing) Just (readJson (encodeUtf8 ((if Text.null significant then "0" else significant) <> fraction)))
    number text = nearestDouble <$> maybe (magnitude text) (fmap negate . magnitude) (Text.stripPrefix "-" text)

-- | The text under a rectangle, of an anchored text whose items are each a
-- stretch of its text.
under :: AnchoredText -> PdfCoordinate -> Text
under anchored rectangle = Text.dropAround whiteSpace (quoted (sortOn pdfTextItemStart (filter isUnder (anchoredTextItems anchored))))
  where
    whole = anchoredTextText anchored
    slice start end = between whole (fromInteger start) (fromInteger end)
    wordsOf item = slice (pdfTextItemStart item) (pdfTextItemEnd item)
    quoted [] = ""
    quoted items@(first : rest) = Text.concat (wordsOf first : zipWith following items rest)
    following prior item =
      let gap = slice (pdfTextItemEnd prior) (pdfTextItemStart item)
       in (if Text.all whiteSpace gap then gap else " ") <> wordsOf item
    -- A rectangle drawn by hand runs over the edges of the lines beside the
    -- ones it is meant for, and clips a word it is not meant for: an item is
    -- under it when it has at least half of the item's area. An item of no
    -- area never is.
    isUnder item =
      let number = toRealFloat :: Scientific -> Double
          shared at size at' size' = min (number at + number size) (number at' + number size') - max (number at) (number at')
          width = shared (pdfTextItemX item) (pdfTextItemWidth item) (pdfCoordinateX rectangle) (pdfCoordinateWidth rectangle)
          height = shared (pdfTextItemY item) (pdfTextItemHeight item) (pdfCoordinateY rectangle) (pdfCoordinateHeight rectangle)
       in pdfTextItemPage item == pdfCoordinatePage rectangle
            && width > 0
            && height > 0
            && width * height >= 0.5 * number (pdfTextItemWidth item) * number (pdfTextItemHeight item)
