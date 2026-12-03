-- | The SDK's one writer of JSON text: what it sends on the wire, keeps in
-- storage, logs, and what a conformance driver answers with.
module Xynolog.WireJson (wireJson) where

import Data.Aeson (ToJSON (..), Value (..))
import Data.Aeson.Encoding qualified as Encoding
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString.Builder qualified as Builder
import Data.ByteString.Lazy qualified as Lazy
import Data.Char (intToDigit)
import Data.Foldable (toList)
import Data.Scientific (Scientific, toDecimalDigits)
import Xynolog.Internal.Codec (nearestDouble)

-- | The JSON text a value is written as: each number as ECMA-262's
-- Number::toString writes the double nearest it (RFC 8785, section
-- 3.2.2.3), so @3@, not @3.0@, @1e-7@, not @1.0e-7@, and
-- @9007199254740993@, which a value carried without being read holds
-- exactly, as @9007199254740992@; everything else as aeson writes it.
wireJson :: (ToJSON value) => value -> Lazy.ByteString
wireJson = Encoding.encodingToLazyByteString . wireEncoding . toJSON

wireEncoding :: Value -> Encoding.Encoding
wireEncoding (Number number) = Encoding.unsafeToEncoding (Builder.string7 (numberText (nearestDouble number)))
wireEncoding (Object members) = Encoding.pairs (foldMap (\(name, member) -> Encoding.pair name (wireEncoding member)) (KM.toList members))
wireEncoding (Array items) = Encoding.list wireEncoding (toList items)
wireEncoding value = toEncoding value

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
