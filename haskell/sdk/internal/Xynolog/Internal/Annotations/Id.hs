{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Annotations.Id (annotationIdFor) where

import Crypto.Hash (Digest, SHA256, hash)
import Data.Aeson (Value (..), object, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteArray qualified as Memory
import Data.ByteString.Base64.URL qualified as Base64
import Data.Char (ord)
import Data.Foldable (toList)
import Data.List (sortOn)
import Data.Scientific (Scientific, base10Exponent, coefficient, normalize)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Numeric (showHex)
import Xynolog.Types (AnnotationId, Motivation, ResourceId, mkAnnotationId)

canonical :: Value -> Either String Text
canonical (Object fields) = do
  members <- traverse (\(name, value) -> do key <- canonical (String (Key.toText name)); item <- canonical value; pure (key <> ":" <> item)) (sortOn (Key.toText . fst) (KM.toList fields))
  pure ("{" <> Text.intercalate "," members <> "}")
canonical (Array values) = (\items -> "[" <> Text.intercalate "," items <> "]") <$> traverse canonical (toList values)
canonical (Number number) = whole (normalize number)
canonical (String value) = Right ("\"" <> Text.concatMap quoted value <> "\"")
  where
    quoted '"' = "\\\""
    quoted '\\' = "\\\\"
    quoted '\b' = "\\b"
    quoted '\t' = "\\t"
    quoted '\n' = "\\n"
    quoted '\f' = "\\f"
    quoted '\r' = "\\r"
    quoted char
      | char < '\x20' = let digits = showHex (ord char) "" in "\\u" <> Text.pack (replicate (4 - length digits) '0' <> digits)
      | otherwise = Text.singleton char
canonical (Bool True) = Right "true"
canonical (Bool False) = Right "false"
canonical Null = Right "null"

-- | A body's number at its exact value, as its digits. An exponent past 15
-- puts a nonzero coefficient past 2^53 without expanding it.
whole :: Scientific -> Either String Text
whole number
  | base10Exponent number < 0 = Left "An annotation body contains a fractional number; annotation IDs require whole numbers"
  | base10Exponent number > 15 || abs exact > 2 ^ (53 :: Int) = Left "An annotation body contains a whole number past 2^53 in magnitude; annotation IDs require whole numbers from -2^53 to 2^53"
  | otherwise = Right (Text.pack (show exact))
  where
    exact = coefficient number * 10 ^ base10Exponent number

annotationIdFor :: ResourceId -> Motivation -> Text -> Maybe Value -> Either String AnnotationId
annotationIdFor resource motivation anchor body = do
  bytes <-
    encodeUtf8
      <$> canonical
        ( object
            ( ["resourceId" .= resource, "motivation" .= motivation, "anchor" .= anchor]
                ++ maybe [] (\value -> ["body" .= value]) body
            )
        )
  mkAnnotationId (Text.take 21 (decodeUtf8 (Base64.encodeUnpadded (Memory.convert (hash bytes :: Digest SHA256)))))
