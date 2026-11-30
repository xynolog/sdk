-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.TaggingJobParams (TaggingJobParams (..), TaggingJobParamsMotivation (..), taggingJobParamsMotivationText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data TaggingJobParams = TaggingJobParams
  { taggingJobParamsMotivation :: TaggingJobParamsMotivation,
    taggingJobParamsSchemaId :: Text,
    taggingJobParamsCategories :: [Text],
    taggingJobParamsLanguage :: Maybe Text,
    taggingJobParamsSourceLanguage :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON TaggingJobParams where parseJSON = checked "TaggingJobParams" $ withObject "TaggingJobParams" (\fields -> TaggingJobParams <$> (fields .: "motivation") <*> (fields .: "schemaId") <*> (fields .: "categories") <*> optional fields "language" <*> optional fields "sourceLanguage")

instance ToJSON TaggingJobParams where toJSON value = Object (KM.fromList (concat [[("motivation", toJSON (taggingJobParamsMotivation value))], [("schemaId", toJSON (taggingJobParamsSchemaId value))], [("categories", toJSON (taggingJobParamsCategories value))], optionalPair "language" (taggingJobParamsLanguage value), optionalPair "sourceLanguage" (taggingJobParamsSourceLanguage value)]))

instance Held TaggingJobParams where heldAs _ = Component "TaggingJobParams"

data TaggingJobParamsMotivation = TaggingJobParamsMotivationTagging deriving (Eq, Show)

instance FromJSON TaggingJobParamsMotivation where parseJSON = checked "TaggingJobParamsMotivation" $ \value -> if value == String "tagging" then pure TaggingJobParamsMotivationTagging else fail "unknown enumeration member"

instance ToJSON TaggingJobParamsMotivation where toJSON TaggingJobParamsMotivationTagging = String "tagging"

taggingJobParamsMotivationText :: TaggingJobParamsMotivation -> Text
taggingJobParamsMotivationText TaggingJobParamsMotivationTagging = "tagging"
