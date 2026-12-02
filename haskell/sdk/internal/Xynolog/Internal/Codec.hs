{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Codec
  ( Kind (..),
    Signature (..),
    admittedBy,
    base64Bytes,
    base64Value,
    checked,
    nearestDouble,
    optional,
    optionalPair,
    readMember,
    wireJson,
    withoutFields,
  )
where

import Data.Aeson (FromJSON (..), Object, ToJSON (..), Value (..), withText)
import Data.Aeson.Encoding qualified as Encoding
import Data.Aeson.Key (Key)
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (Parser)
import Data.ByteString (ByteString)
import Data.ByteString.Base64 qualified as Base64
import Data.ByteString.Builder qualified as Builder
import Data.ByteString.Lazy qualified as Lazy
import Data.Char (intToDigit)
import Data.Either (isRight)
import Data.Foldable (toList)
import Data.List (find, sortOn)
import Data.Scientific (Scientific, isInteger, scientific, toDecimalDigits, toRealFloat)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding (decodeLatin1, encodeUtf8)
import Numeric (floatToDigits)
import {-# SOURCE #-} Xynolog.Internal.Required (readNamed)

-- | Bytes as JSON writes them: the base64 of what they hold, in a string.
-- Protocol sends bytes as a part of a form, never as JSON; this is what a
-- model that holds them is written and read as.
base64Bytes :: Value -> Parser ByteString
base64Bytes = withText "bytes" (either fail pure . Base64.decode . encodeUtf8)

base64Value :: ByteString -> Value
base64Value = String . decodeLatin1 . Base64.encode

-- | A value of the schema @name@ the Required table holds, held to it and
-- read by @parser@ as the table reads it, or refused as every SDK says of
-- its first fault.
checked :: Text -> (Value -> Parser value) -> Value -> Parser value
checked name parser = either (fail . T.unpack) parser . readNamed name

-- | The JSON text a value is written as on the wire: each number as
-- ECMA-262's Number::toString lays out the digits it holds (RFC 8785,
-- section 3.2.2.3), everything else as aeson writes it.
wireJson :: (ToJSON value) => value -> Lazy.ByteString
wireJson = Encoding.encodingToLazyByteString . wireEncoding . toJSON

wireEncoding :: Value -> Encoding.Encoding
wireEncoding (Number number) = Encoding.unsafeToEncoding (Builder.string7 (numberText number))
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

-- | A @number@ member's value as it is read: the double nearest the number
-- read, held as the fewest digits that read back as that double. A number
-- beyond the greatest double is held as read.
nearestDouble :: Scientific -> Scientific
nearestDouble number
  | isInfinite double = number
  | double < 0 = negate (shortest (negate double))
  | double == 0 = 0
  | otherwise = shortest double
  where
    double = toRealFloat number :: Double

-- | The fewest digits that read back as a positive double, of those the
-- nearest it, and of two as near the even one, as ECMA-262's
-- Number::toString takes them. GHC's floatToDigits takes no digits on the
-- edge of the double's interval: it gives 1e23's double sixteen digits,
-- though @1e23@ reads back as it.
shortest :: Double -> Scientific
shortest double = from 1
  where
    exact = toRational double
    -- 10^(magnitude - 1) <= exact < 10^magnitude
    magnitude = placed (snd (floatToDigits 10 double))
    placed power
      | 10 ^^ (power - 1) > exact = placed (power - 1)
      | 10 ^^ power <= exact = placed (power + 1)
      | otherwise = power
    from precision =
      let unit = 10 ^^ (magnitude - precision)
          below = floor (exact / unit)
          readsBack digits = fromRational (fromInteger digits * unit) == double
          distance digits = abs (fromInteger digits * unit - exact)
       in case sortOn (\digits -> (distance digits, odd digits)) (filter readsBack [below, below + 1]) of
            digits : _ -> scientific digits (magnitude - precision)
            [] -> from (precision + 1)

optional :: (FromJSON value) => Object -> Key -> Parser (Maybe value)
optional fields key = traverse parseJSON (KM.lookup key fields)

optionalPair :: (ToJSON value) => Key -> Maybe value -> [(Key, Value)]
optionalPair key = maybe [] (\value -> [(key, toJSON value)])

withoutFields :: [Key] -> KM.KeyMap value -> KM.KeyMap value
withoutFields names = KM.filterWithKey (\key _ -> key `notElem` names)

data Kind = TextKind | IntegerKind | NumberKind | BooleanKind | ListKind | ObjectKind | NullKind | AnyKind
  deriving (Eq, Show)

-- | What a union's member admits, as its schema states it: the kind of
-- value, the members an object of it requires, every member it allows if it
-- is closed, the values a member may take, the schema of the Required table
-- a value of it is of where its pattern tells it apart, and every value it
-- admits if it says.
data Signature = Signature
  { signatureKind :: Kind,
    signatureRequired :: [Key],
    signatureAllowed :: Maybe [Key],
    signatureFixed :: [(Key, [Value])],
    signatureShape :: Maybe Text,
    signatureValues :: Maybe [Value]
  }
  deriving (Eq, Show)

ofKind :: Kind -> Value -> Bool
ofKind AnyKind _ = True
ofKind TextKind (String _) = True
ofKind IntegerKind (Number number) = isInteger number
ofKind NumberKind (Number _) = True
ofKind BooleanKind (Bool _) = True
ofKind ListKind (Array _) = True
ofKind ObjectKind (Object _) = True
ofKind NullKind Null = True
ofKind _ _ = False

-- | Whether the signature admits the value.
admittedBy :: Signature -> Value -> Bool
admittedBy signature value =
  ofKind (signatureKind signature) value
    && maybe True (elem value) (signatureValues signature)
    && maybe True (\name -> isRight (readNamed name value)) (signatureShape signature)
    && case value of
      Object members ->
        all (`KM.member` members) (signatureRequired signature)
          && maybe True (\allowed -> all (`elem` allowed) (KM.keys members)) (signatureAllowed signature)
          && all (\(name, values) -> maybe True (`elem` values) (KM.lookup name members)) (signatureFixed signature)
      _ -> True

-- | The union @name@'s value read as the member whose signatures admit it.
-- The union's members admit no value in common, so no other could.
readMember :: Text -> [([Signature], Parser value)] -> Value -> Parser value
readMember name members value = maybe (fail ("no member of " <> T.unpack name <> " admits the value")) snd (find (any (`admittedBy` value) . fst) members)
