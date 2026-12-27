-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AnchoredTextFields (AnchoredTextFields (..), AnchoredTextFieldsFormat (..), anchoredTextFieldsFormatText, AnchoredTextFieldsRel (..), anchoredTextFieldsRelText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AnchoredTextFields = AnchoredTextFields
  { anchoredTextFieldsFormat :: AnchoredTextFieldsFormat,
    anchoredTextFieldsRel :: AnchoredTextFieldsRel,
    anchoredTextFieldsContentChecksum :: Text,
    anchoredTextFieldsReplaces :: Maybe Text,
    anchoredTextFieldsJobId :: Maybe JobId,
    anchoredTextFieldsAttempt :: Maybe Text,
    anchoredTextFieldsLanguage :: Maybe Text,
    anchoredTextFieldsInstrument :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON AnchoredTextFields where parseJSON = checked "AnchoredTextFields" $ withObject "AnchoredTextFields" (\fields -> AnchoredTextFields <$> (fields .: "format") <*> (fields .: "rel") <*> (fields .: "contentChecksum") <*> optional fields "replaces" <*> optional fields "jobId" <*> optional fields "attempt" <*> optional fields "language" <*> optional fields "instrument")

instance ToJSON AnchoredTextFields where toJSON value = Object (KM.fromList (concat [[("format", toJSON (anchoredTextFieldsFormat value))], [("rel", toJSON (anchoredTextFieldsRel value))], [("contentChecksum", toJSON (anchoredTextFieldsContentChecksum value))], optionalPair "replaces" (anchoredTextFieldsReplaces value), optionalPair "jobId" (anchoredTextFieldsJobId value), optionalPair "attempt" (anchoredTextFieldsAttempt value), optionalPair "language" (anchoredTextFieldsLanguage value), optionalPair "instrument" (anchoredTextFieldsInstrument value)]))

instance Held AnchoredTextFields where heldAs _ = Component "AnchoredTextFields"

data AnchoredTextFieldsFormat = AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson deriving (Eq, Show)

instance FromJSON AnchoredTextFieldsFormat where parseJSON = \value -> if value == String "application/vnd.xynolog.anchored-text+json" then pure AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson else fail "unknown enumeration member"

instance ToJSON AnchoredTextFieldsFormat where toJSON AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson = String "application/vnd.xynolog.anchored-text+json"

anchoredTextFieldsFormatText :: AnchoredTextFieldsFormat -> Text
anchoredTextFieldsFormatText AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson = "application/vnd.xynolog.anchored-text+json"

data AnchoredTextFieldsRel = AnchoredTextFieldsRelAnchoredText deriving (Eq, Show)

instance FromJSON AnchoredTextFieldsRel where parseJSON = \value -> if value == String "anchored-text" then pure AnchoredTextFieldsRelAnchoredText else fail "unknown enumeration member"

instance ToJSON AnchoredTextFieldsRel where toJSON AnchoredTextFieldsRelAnchoredText = String "anchored-text"

anchoredTextFieldsRelText :: AnchoredTextFieldsRel -> Text
anchoredTextFieldsRelText AnchoredTextFieldsRelAnchoredText = "anchored-text"
