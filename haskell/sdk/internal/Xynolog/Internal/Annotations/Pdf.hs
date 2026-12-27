{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Annotations.Pdf (locate, fragmentOf, under) where

import Data.List (sortOn)
import Data.List.NonEmpty (NonEmpty (..))
import Data.List.NonEmpty qualified as NE
import Data.Scientific (FPFormat (Fixed), Scientific, formatScientific, fromFloatDigits, normalize, toRealFloat)
import Data.Text (Text)
import Data.Text qualified as Text
import Xynolog.Internal.Annotations.Spans (between, whiteSpace)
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

fragmentOf :: PdfCoordinate -> Text
fragmentOf rectangle =
  "page="
    <> Text.pack (show (pdfCoordinatePage rectangle))
    <> "&viewrect="
    <> Text.intercalate "," (map decimal [pdfCoordinateX rectangle, pdfCoordinateY rectangle, pdfCoordinateWidth rectangle, pdfCoordinateHeight rectangle])
  where
    decimal :: Scientific -> Text
    decimal value =
      let written = Text.pack (formatScientific Fixed Nothing (normalize value))
       in maybe written id (Text.stripSuffix ".0" written)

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
