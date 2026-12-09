{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE OverloadedStrings #-}

-- | The SDK's one reader of JSON text: what it receives on the wire and what
-- it keeps in storage. Each number is decided by its whole text before aeson
-- reads it, since aeson holds a number's exponent as an 'Int' and refuses a
-- text whose exponent no 'Int' holds. A number IEEE 754's rounding takes
-- below the least positive double is 0, whatever its exponent; one it takes
-- past the greatest finite double, to an infinity, is no number any reader
-- holds (I-JSON, RFC 7493, section 2.2). A string holding a raw character
-- below U+0020 aeson refuses as no JSON (RFC 8259, section 7).
module Xynolog.Internal.ReadJson (readJson, readStreamLine) where

import Control.Monad (guard)
import Data.Aeson (FromJSON, Value, eitherDecodeStrict')
import Data.ByteString (ByteString)
import Data.ByteString qualified as Bytes
import Data.ByteString.Builder qualified as Builder
import Data.ByteString.Char8 qualified as Char8
import Data.ByteString.Lazy qualified as Lazy
import Data.Maybe (catMaybes, fromMaybe)
import Data.Scientific (scientific, toRealFloat)
import Data.Text (Text)
import Xynolog.Internal.Codec (pastDoubles)

-- | A JSON text read as a value of its type. A text holding a number past
-- the greatest double, wherever it holds it, is no JSON.
readJson :: (FromJSON value) => ByteString -> Either String value
readJson text = case [slice start end text | (start, end, PastDouble) <- edits] of
  number : _ -> Left (Char8.unpack number ++ " is past the greatest double: no JSON number")
  [] -> eitherDecodeStrict' (rewritten [(start, end) | (start, end, Zero) <- edits] text)
  where
    edits = fst (scan text)

-- | A stream's @data@ line read as a value, with the way to each number it
-- holds past the greatest double, in the order the line holds them: the
-- names of the members it is within, an array adding no step. Each such
-- number is held as 0, so the value's own faults are those the line states.
readStreamLine :: ByteString -> Either String (Value, [[Text]])
readStreamLine text = (,ways) <$> eitherDecodeStrict' (rewritten [(start, end) | (start, end, _) <- edits] text)
  where
    (edits, ways) = scan text

data Number = Held | Zero | PastDouble

-- | The text with the number between each pair of offsets written as @0@.
rewritten :: [(Int, Int)] -> ByteString -> ByteString
rewritten [] text = text
rewritten edits text = Lazy.toStrict (Builder.toLazyByteString (from 0 edits))
  where
    from at [] = Builder.byteString (Bytes.drop at text)
    from at ((start, end) : rest) = Builder.byteString (slice at start text) <> Builder.char7 '0' <> from end rest

slice :: Int -> Int -> ByteString -> ByteString
slice start end = Bytes.take (end - start) . Bytes.drop start

-- | Where each number lies that rounds to zero and is not written @0@, and
-- each past the greatest double; and the way to each past the greatest
-- double. The text is read as far as it is JSON, and what is not is left
-- for aeson to refuse.
scan :: ByteString -> ([(Int, Int, Number)], [[Text]])
scan text = go 0 [] Nothing [] []
  where
    size = Bytes.length text
    -- within: what the scan is within, innermost first: an object, with the
    -- name of the member whose value is read once its name is, or an array.
    go :: Int -> [Maybe Text] -> Maybe ByteString -> [(Int, Int, Number)] -> [[Text]] -> ([(Int, Int, Number)], [[Text]])
    go !at !within name !edits !ways
      | at >= size = (reverse edits, reverse ways)
      | otherwise = case Char8.index text at of
          '"' -> let end = stringEnd (at + 1) in go end within (Just (slice at end text)) edits ways
          '{' -> go (at + 1) (Nothing : within) name edits ways
          '[' -> go (at + 1) (Nothing : within) name edits ways
          '}' -> go (at + 1) (drop 1 within) name edits ways
          ']' -> go (at + 1) (drop 1 within) name edits ways
          ':' -> go (at + 1) (named (name >>= decodedName) within) name edits ways
          ',' -> go (at + 1) (named Nothing within) name edits ways
          character
            | character == '-' || isDigit character ->
                let end = numberEnd at
                    token = slice at end text
                 in case numberOf token of
                      Just Zero | token /= "0" -> go end within name ((at, end, Zero) : edits) ways
                      Just PastDouble -> go end within name ((at, end, PastDouble) : edits) (reverse (catMaybes within) : ways)
                      _ -> go end within name edits ways
            | otherwise -> go (at + 1) within name edits ways
    named member (_ : outer) = member : outer
    named _ [] = []
    decodedName = either (const Nothing) Just . (eitherDecodeStrict' :: ByteString -> Either String Text)
    stringEnd at
      | at >= size = size
      | Char8.index text at == '"' = at + 1
      | Char8.index text at == '\\' = stringEnd (at + 2)
      | otherwise = stringEnd (at + 1)
    numberEnd at
      | at < size, Char8.elem (Char8.index text at) "+-.eE0123456789" = numberEnd (at + 1)
      | otherwise = at

isDigit :: Char -> Bool
isDigit character = character >= '0' && character <= '9'

-- | What a token is as a number, if it is one as JSON writes one (RFC 8259,
-- section 6), decided by its whole text: its exponent is never narrowed.
numberOf :: ByteString -> Maybe Number
numberOf token = do
  (whole, afterWhole) <- digits (fromMaybe token (Bytes.stripPrefix "-" token))
  guard (whole == "0" || not ("0" `Bytes.isPrefixOf` whole))
  (fraction, afterFraction) <- case Char8.uncons afterWhole of
    Just ('.', rest) -> digits rest
    _ -> Just ("", afterWhole)
  power <- case Char8.uncons afterFraction of
    Nothing -> Just 0
    Just (marker, rest) | marker == 'e' || marker == 'E' -> do
      let (sign, written) = case Char8.uncons rest of
            Just ('-', more) -> (negate, more)
            Just ('+', more) -> (id, more)
            _ -> (id, rest)
      (stated, end) <- digits written
      guard (Bytes.null end)
      sign . fst <$> Char8.readInteger stated
    Just _ -> Nothing
  let significant = Char8.dropWhile (== '0') (whole <> fraction)
      places = power - toInteger (Bytes.length fraction)
      -- 10^(magnitude - 1) <= the number < 10^magnitude
      magnitude = places + toInteger (Bytes.length significant)
  if Bytes.null significant
    then Just Zero
    else -- Past 10^400 no double is near, and below 10^-400 none but 0 is.
      if magnitude > 400
        then Just PastDouble
        else
          if magnitude < -400
            then Just Zero
            else do
              (coefficient, _) <- Char8.readInteger significant
              let number = scientific coefficient (fromInteger places)
              Just (if pastDoubles number then PastDouble else if toRealFloat number == (0 :: Double) then Zero else Held)
  where
    digits text = case Char8.span isDigit text of
      ("", _) -> Nothing
      found -> Just found
