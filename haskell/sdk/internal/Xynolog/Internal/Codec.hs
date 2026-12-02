{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Codec
  ( Kind (..),
    Signature (..),
    admittedBy,
    base64Bytes,
    base64Value,
    checked,
    optional,
    optionalPair,
    readMember,
    withoutFields,
  )
where

import Data.Aeson (FromJSON (..), Object, ToJSON (..), Value (..), withText)
import Data.Aeson.Key (Key)
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (Parser)
import Data.ByteString (ByteString)
import Data.ByteString.Base64 qualified as Base64
import Data.Either (isRight)
import Data.List (find)
import Data.Scientific (isInteger, normalize)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding (decodeLatin1, encodeUtf8)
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
-- its first fault. Each number is read as every SDK writes it back: @3.0@
-- as @3@, @91.50@ as @91.5@.
checked :: Text -> (Value -> Parser value) -> Value -> Parser value
checked name parser = either (fail . T.unpack) (parser . normalized) . readNamed name

normalized :: Value -> Value
normalized (Number number) = Number (normalize number)
normalized (Object members) = Object (KM.map normalized members)
normalized (Array items) = Array (fmap normalized items)
normalized value = value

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
