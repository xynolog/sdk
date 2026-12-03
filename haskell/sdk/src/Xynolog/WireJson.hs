-- | The SDK's one writer of JSON text: what it sends on the wire, keeps in
-- storage, logs, and what a conformance driver answers with.
module Xynolog.WireJson (wireJson, indentedWireJson) where

import Data.Aeson (ToJSON (..), Value (..))
import Data.Aeson.Encoding qualified as Encoding
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString.Builder qualified as Builder
import Data.ByteString.Lazy qualified as Lazy
import Data.Char (intToDigit, ord)
import Data.Foldable (toList)
import Data.List (intersperse, sortOn)
import Data.Scientific (Scientific, toDecimalDigits)
import Data.Text (Text)
import Data.Text qualified as Text

-- | The JSON text a value is written as: each number as ECMA-262's
-- Number::toString lays out the digits it holds (RFC 8785, section
-- 3.2.2.3), so @3@, not @3.0@, and @1e-7@, not @1.0e-7@; everything else
-- as aeson writes it.
wireJson :: (ToJSON value) => value -> Lazy.ByteString
wireJson = Encoding.encodingToLazyByteString . wireEncoding . toJSON

wireEncoding :: Value -> Encoding.Encoding
wireEncoding (Number number) = Encoding.unsafeToEncoding (Builder.string7 (numberText number))
wireEncoding (Object members) = Encoding.pairs (foldMap (\(name, member) -> Encoding.pair name (wireEncoding member)) (KM.toList members))
wireEncoding (Array items) = Encoding.list wireEncoding (toList items)
wireEncoding value = toEncoding value

-- | A document as a file every Xynolog SDK shares holds it, the sign-in
-- store's @tokens.json@, as JavaScript's @JSON.stringify(value, null, 2)@
-- lays it out: numbers as 'wireJson' writes them; strings as 'stringText'
-- writes them; each object's members sorted by key at every depth; each member
-- and item on its own line indented two spaces a level, @"key": value@; and
-- one newline at the end.
indentedWireJson :: (ToJSON value) => value -> Lazy.ByteString
indentedWireJson value = Builder.toLazyByteString (indented 0 (toJSON value) <> Builder.char7 '\n')

indented :: Int -> Value -> Builder.Builder
indented depth (Object members)
  | not (KM.null members) =
      block depth '{' '}' [stringText (Key.toText name) <> Builder.string7 ": " <> indented (depth + 1) member | (name, member) <- sortOn fst (KM.toList members)]
indented depth (Array items)
  | not (null items) = block depth '[' ']' (map (indented (depth + 1)) (toList items))
indented _ (String text) = stringText text
indented _ value = Encoding.fromEncoding (wireEncoding value)

-- | A string as @JSON.stringify@ writes it: only the quotation mark, the
-- backslash and the control characters escaped, each by its short escape
-- where JSON has one and otherwise in lower-case hex; DEL, U+2028 and every
-- other character raw. aeson writes a backspace and a form feed in hex.
stringText :: Text -> Builder.Builder
stringText text = Builder.char7 '"' <> foldMap escaped (Text.unpack text) <> Builder.char7 '"'
  where
    escaped '"' = Builder.string7 "\\\""
    escaped '\\' = Builder.string7 "\\\\"
    escaped '\b' = Builder.string7 "\\b"
    escaped '\f' = Builder.string7 "\\f"
    escaped '\n' = Builder.string7 "\\n"
    escaped '\r' = Builder.string7 "\\r"
    escaped '\t' = Builder.string7 "\\t"
    escaped character
      | character < ' ' = Builder.string7 ("\\u00" ++ map intToDigit [ord character `div` 16, ord character `mod` 16])
      | otherwise = Builder.charUtf8 character

block :: Int -> Char -> Char -> [Builder.Builder] -> Builder.Builder
block depth opening closing entries =
  Builder.char7 opening <> mconcat (intersperse (Builder.char7 ',') (map (newline (depth + 1) <>) entries)) <> newline depth <> Builder.char7 closing
  where
    newline level = Builder.char7 '\n' <> Builder.string7 (replicate (2 * level) ' ')

-- | A number's digits d1..dk and exponent n, of 0.d1..dk × 10^n, laid out as
-- ECMA-262's Number::toString lays them out.
numberText :: Scientific -> String
numberText number
  | number < 0 = '-' : numberText (negate number)
  | number == 0 = "0"
  | count <= power && power <= 21 = digits ++ replicate (power - count) '0'
  | 0 < power && power <= 21 = take power digits ++ "." ++ drop power digits
  | -6 < power && power <= 0 = "0." ++ replicate (negate power) '0' ++ digits
  | otherwise = take 1 digits ++ (if count > 1 then '.' : drop 1 digits else "") ++ "e" ++ (if power > 0 then "+" else "-") ++ show (abs (power - 1))
  where
    (places, power) = toDecimalDigits number
    digits = map intToDigit places
    count = length digits
