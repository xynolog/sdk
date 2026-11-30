-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ClientOptionDefaults (ClientOptionDefaults (..), ClientOptionDefaultsDefaultsItem (..), ClientOptionDefaultsDefaultsItemSchema (..), ClientOptionDefaultsDefaultsItemSchemaDateTime (..), ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat (..), clientOptionDefaultsDefaultsItemSchemaDateTimeFormatText, ClientOptionDefaultsDefaultsItemSchemaDateTimeType (..), clientOptionDefaultsDefaultsItemSchemaDateTimeTypeText, ClientOptionDefaultsDefaultsItemSchemaDecided (..), ClientOptionDefaultsDefaultsItemSchemaDecidedDecided (..), ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy (..), ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember (..), ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter (..), ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn (..), clientOptionDefaultsDefaultsItemSchemaDecidedDecidedInText, ClientOptionDefaultsDefaultsItemSchemaReference (..), ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue (..), ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided (..), ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided (..), ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy (..), ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember (..), ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter (..), ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn (..), clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInText, ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter (..), ClientOptionDefaultsDefaultsItemSchemaTypeParameter (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ClientOptionDefaults = ClientOptionDefaults
  { clientOptionDefaultsComment :: Text,
    clientOptionDefaultsDefaults :: [ClientOptionDefaultsDefaultsItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaults where parseJSON = checked "ClientOptionDefaults" $ withObject "ClientOptionDefaults" (\fields -> ClientOptionDefaults <$> (fields .: "$comment") <*> (fields .: "defaults"))

instance ToJSON ClientOptionDefaults where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (clientOptionDefaultsComment value))], [("defaults", toJSON (clientOptionDefaultsDefaults value))]]))

instance Held ClientOptionDefaults where heldAs _ = Component "ClientOptionDefaults"

data ClientOptionDefaultsDefaultsItem = ClientOptionDefaultsDefaultsItem
  { clientOptionDefaultsDefaultsItemMethod :: Text,
    clientOptionDefaultsDefaultsItemParameter :: Text,
    clientOptionDefaultsDefaultsItemOption :: Maybe Text,
    clientOptionDefaultsDefaultsItemValue :: Value,
    clientOptionDefaultsDefaultsItemSchema :: Maybe ClientOptionDefaultsDefaultsItemSchema,
    clientOptionDefaultsDefaultsItemSends :: Maybe Text,
    clientOptionDefaultsDefaultsItemDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItem where parseJSON = checked "ClientOptionDefaultsDefaultsItem" $ withObject "ClientOptionDefaultsDefaultsItem" (\fields -> ClientOptionDefaultsDefaultsItem <$> (fields .: "method") <*> (fields .: "parameter") <*> optional fields "option" <*> (fields .: "value") <*> optional fields "schema" <*> optional fields "sends" <*> (fields .: "docs"))

instance ToJSON ClientOptionDefaultsDefaultsItem where toJSON value = Object (KM.fromList (concat [[("method", toJSON (clientOptionDefaultsDefaultsItemMethod value))], [("parameter", toJSON (clientOptionDefaultsDefaultsItemParameter value))], optionalPair "option" (clientOptionDefaultsDefaultsItemOption value), [("value", toJSON (clientOptionDefaultsDefaultsItemValue value))], optionalPair "schema" (clientOptionDefaultsDefaultsItemSchema value), optionalPair "sends" (clientOptionDefaultsDefaultsItemSends value), [("docs", toJSON (clientOptionDefaultsDefaultsItemDocs value))]]))

data ClientOptionDefaultsDefaultsItemSchema = ClientOptionDefaultsDefaultsItemSchemaReference ClientOptionDefaultsDefaultsItemSchemaReference | ClientOptionDefaultsDefaultsItemSchemaDateTime ClientOptionDefaultsDefaultsItemSchemaDateTime | ClientOptionDefaultsDefaultsItemSchemaTypeParameter ClientOptionDefaultsDefaultsItemSchemaTypeParameter | ClientOptionDefaultsDefaultsItemSchemaDecided ClientOptionDefaultsDefaultsItemSchemaDecided deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchema where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchema" $ \value -> readMember "ClientOptionDefaultsDefaultsItemSchema" [([Signature {signatureKind = ObjectKind, signatureRequired = ["$ref"], signatureAllowed = Just ["$ref", "typeArguments"], signatureFixed = [], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaReference <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["type", "description"], signatureAllowed = Just ["type", "minimum", "format", "description"], signatureFixed = [("type", [String "integer", String "string", String "boolean"]), ("format", [String "date-time"])], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaDateTime <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["typeParameter"], signatureAllowed = Just ["typeParameter"], signatureFixed = [], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaTypeParameter <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["decided"], signatureAllowed = Just ["decided"], signatureFixed = [], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaDecided <$> parseJSON value)] value

instance ToJSON ClientOptionDefaultsDefaultsItemSchema where
  toJSON (ClientOptionDefaultsDefaultsItemSchemaReference value) = toJSON value
  toJSON (ClientOptionDefaultsDefaultsItemSchemaDateTime value) = toJSON value
  toJSON (ClientOptionDefaultsDefaultsItemSchemaTypeParameter value) = toJSON value
  toJSON (ClientOptionDefaultsDefaultsItemSchemaDecided value) = toJSON value

data ClientOptionDefaultsDefaultsItemSchemaDateTime = MkClientOptionDefaultsDefaultsItemSchemaDateTime
  { clientOptionDefaultsDefaultsItemSchemaDateTimeType :: ClientOptionDefaultsDefaultsItemSchemaDateTimeType,
    clientOptionDefaultsDefaultsItemSchemaDateTimeMinimum :: Maybe Integer,
    clientOptionDefaultsDefaultsItemSchemaDateTimeFormat :: Maybe ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat,
    clientOptionDefaultsDefaultsItemSchemaDateTimeDescription :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaDateTime where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaDateTime" $ withObject "ClientOptionDefaultsDefaultsItemSchemaDateTime" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaDateTime <$> (fields .: "type") <*> optional fields "minimum" <*> optional fields "format" <*> (fields .: "description"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaDateTime where toJSON value = Object (KM.fromList (concat [[("type", toJSON (clientOptionDefaultsDefaultsItemSchemaDateTimeType value))], optionalPair "minimum" (clientOptionDefaultsDefaultsItemSchemaDateTimeMinimum value), optionalPair "format" (clientOptionDefaultsDefaultsItemSchemaDateTimeFormat value), [("description", toJSON (clientOptionDefaultsDefaultsItemSchemaDateTimeDescription value))]]))

data ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat = ClientOptionDefaultsDefaultsItemSchemaDateTimeFormatDateTime deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat" $ \value -> if value == String "date-time" then pure ClientOptionDefaultsDefaultsItemSchemaDateTimeFormatDateTime else fail "unknown enumeration member"

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat where toJSON ClientOptionDefaultsDefaultsItemSchemaDateTimeFormatDateTime = String "date-time"

clientOptionDefaultsDefaultsItemSchemaDateTimeFormatText :: ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat -> Text
clientOptionDefaultsDefaultsItemSchemaDateTimeFormatText ClientOptionDefaultsDefaultsItemSchemaDateTimeFormatDateTime = "date-time"

data ClientOptionDefaultsDefaultsItemSchemaDateTimeType = ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeInteger | ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeString | ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeBoolean deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaDateTimeType where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaDateTimeType" $ \value -> if value == String "integer" then pure ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeInteger else if value == String "string" then pure ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeString else if value == String "boolean" then pure ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeBoolean else fail "unknown enumeration member"

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaDateTimeType where
  toJSON ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeInteger = String "integer"
  toJSON ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeString = String "string"
  toJSON ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeBoolean = String "boolean"

clientOptionDefaultsDefaultsItemSchemaDateTimeTypeText :: ClientOptionDefaultsDefaultsItemSchemaDateTimeType -> Text
clientOptionDefaultsDefaultsItemSchemaDateTimeTypeText ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeInteger = "integer"
clientOptionDefaultsDefaultsItemSchemaDateTimeTypeText ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeString = "string"
clientOptionDefaultsDefaultsItemSchemaDateTimeTypeText ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeBoolean = "boolean"

data ClientOptionDefaultsDefaultsItemSchemaDecided = MkClientOptionDefaultsDefaultsItemSchemaDecided
  { clientOptionDefaultsDefaultsItemSchemaDecidedDecided :: ClientOptionDefaultsDefaultsItemSchemaDecidedDecided
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaDecided where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaDecided" $ withObject "ClientOptionDefaultsDefaultsItemSchemaDecided" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaDecided <$> (fields .: "decided"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaDecided where toJSON value = Object (KM.fromList (concat [[("decided", toJSON (clientOptionDefaultsDefaultsItemSchemaDecidedDecided value))]]))

data ClientOptionDefaultsDefaultsItemSchemaDecidedDecided = ClientOptionDefaultsDefaultsItemSchemaDecidedDecided
  { clientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy :: ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy,
    clientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn :: ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecided where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaDecidedDecided" $ withObject "ClientOptionDefaultsDefaultsItemSchemaDecidedDecided" (\fields -> ClientOptionDefaultsDefaultsItemSchemaDecidedDecided <$> (fields .: "by") <*> (fields .: "in"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecided where toJSON value = Object (KM.fromList (concat [[("by", toJSON (clientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy value))], [("in", toJSON (clientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn value))]]))

data ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy = ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember | ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy" $ \value -> readMember "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy" [([Signature {signatureKind = ObjectKind, signatureRequired = ["member"], signatureAllowed = Just ["member"], signatureFixed = [], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["parameter"], signatureAllowed = Just ["parameter"], signatureFixed = [], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter <$> parseJSON value)] value

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy where
  toJSON (ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember value) = toJSON value
  toJSON (ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter value) = toJSON value

data ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember = MkClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember
  { clientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMemberMember :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember" $ withObject "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember <$> (fields .: "member"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMemberMember value))]]))

data ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter = MkClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter
  { clientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameterParameter :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter" $ withObject "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter <$> (fields .: "parameter"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter where toJSON value = Object (KM.fromList (concat [[("parameter", toJSON (clientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameterParameter value))]]))

data ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn = ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInTakes | ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInChannels | ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInRequest | ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInResult deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn" $ \value -> if value == String "takes" then pure ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInTakes else if value == String "channels" then pure ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInChannels else if value == String "request" then pure ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInRequest else if value == String "result" then pure ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInResult else fail "unknown enumeration member"

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn where
  toJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInTakes = String "takes"
  toJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInChannels = String "channels"
  toJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInRequest = String "request"
  toJSON ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInResult = String "result"

clientOptionDefaultsDefaultsItemSchemaDecidedDecidedInText :: ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn -> Text
clientOptionDefaultsDefaultsItemSchemaDecidedDecidedInText ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInTakes = "takes"
clientOptionDefaultsDefaultsItemSchemaDecidedDecidedInText ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInChannels = "channels"
clientOptionDefaultsDefaultsItemSchemaDecidedDecidedInText ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInRequest = "request"
clientOptionDefaultsDefaultsItemSchemaDecidedDecidedInText ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInResult = "result"

data ClientOptionDefaultsDefaultsItemSchemaReference = MkClientOptionDefaultsDefaultsItemSchemaReference
  { clientOptionDefaultsDefaultsItemSchemaReferenceRef :: Text,
    clientOptionDefaultsDefaultsItemSchemaReferenceTypeArguments :: Maybe (KM.KeyMap ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue)
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaReference where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaReference" $ withObject "ClientOptionDefaultsDefaultsItemSchemaReference" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaReference <$> (fields .: "$ref") <*> optional fields "typeArguments")

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaReference where toJSON value = Object (KM.fromList (concat [[("$ref", toJSON (clientOptionDefaultsDefaultsItemSchemaReferenceRef value))], optionalPair "typeArguments" (clientOptionDefaultsDefaultsItemSchemaReferenceTypeArguments value)]))

data ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue = ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue" $ \value -> readMember "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue" [([Signature {signatureKind = ObjectKind, signatureRequired = ["typeParameter"], signatureAllowed = Just ["typeParameter"], signatureFixed = [], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["decided"], signatureAllowed = Just ["decided"], signatureFixed = [], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided <$> parseJSON value)] value

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue where
  toJSON (ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter value) = toJSON value
  toJSON (ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided value) = toJSON value

data ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided = MkClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided
  { clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided :: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided" $ withObject "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided <$> (fields .: "decided"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided where toJSON value = Object (KM.fromList (concat [[("decided", toJSON (clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided value))]]))

data ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided = ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided
  { clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy :: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy,
    clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn :: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided" $ withObject "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided" (\fields -> ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided <$> (fields .: "by") <*> (fields .: "in"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided where toJSON value = Object (KM.fromList (concat [[("by", toJSON (clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy value))], [("in", toJSON (clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn value))]]))

data ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy = ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy" $ \value -> readMember "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy" [([Signature {signatureKind = ObjectKind, signatureRequired = ["member"], signatureAllowed = Just ["member"], signatureFixed = [], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["parameter"], signatureAllowed = Just ["parameter"], signatureFixed = [], signaturePattern = Nothing, signatureValues = Nothing}], ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter <$> parseJSON value)] value

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy where
  toJSON (ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember value) = toJSON value
  toJSON (ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter value) = toJSON value

data ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember = MkClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember
  { clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMemberMember :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember" $ withObject "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember <$> (fields .: "member"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMemberMember value))]]))

data ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter = MkClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter
  { clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameterParameter :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter" $ withObject "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter <$> (fields .: "parameter"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter where toJSON value = Object (KM.fromList (concat [[("parameter", toJSON (clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameterParameter value))]]))

data ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn = ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInTakes | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInChannels | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInRequest | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInResult deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn" $ \value -> if value == String "takes" then pure ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInTakes else if value == String "channels" then pure ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInChannels else if value == String "request" then pure ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInRequest else if value == String "result" then pure ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInResult else fail "unknown enumeration member"

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn where
  toJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInTakes = String "takes"
  toJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInChannels = String "channels"
  toJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInRequest = String "request"
  toJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInResult = String "result"

clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInText :: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn -> Text
clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInText ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInTakes = "takes"
clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInText ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInChannels = "channels"
clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInText ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInRequest = "request"
clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInText ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedInResult = "result"

data ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter = MkClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter
  { clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameterTypeParameter :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter" $ withObject "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter <$> (fields .: "typeParameter"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter where toJSON value = Object (KM.fromList (concat [[("typeParameter", toJSON (clientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameterTypeParameter value))]]))

data ClientOptionDefaultsDefaultsItemSchemaTypeParameter = MkClientOptionDefaultsDefaultsItemSchemaTypeParameter
  { clientOptionDefaultsDefaultsItemSchemaTypeParameterTypeParameter :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientOptionDefaultsDefaultsItemSchemaTypeParameter where parseJSON = checked "ClientOptionDefaultsDefaultsItemSchemaTypeParameter" $ withObject "ClientOptionDefaultsDefaultsItemSchemaTypeParameter" (\fields -> MkClientOptionDefaultsDefaultsItemSchemaTypeParameter <$> (fields .: "typeParameter"))

instance ToJSON ClientOptionDefaultsDefaultsItemSchemaTypeParameter where toJSON value = Object (KM.fromList (concat [[("typeParameter", toJSON (clientOptionDefaultsDefaultsItemSchemaTypeParameterTypeParameter value))]]))
