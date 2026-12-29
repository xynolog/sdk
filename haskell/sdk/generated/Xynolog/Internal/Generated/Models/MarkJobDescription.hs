-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MarkJobDescription (MarkJobDescription (..), MarkJobDescriptionJobType (..), markJobDescriptionJobTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.MarkJobParams
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MarkJobDescription = MarkJobDescription
  { markJobDescriptionJobType :: MarkJobDescriptionJobType,
    markJobDescriptionResourceId :: ResourceId,
    markJobDescriptionParams :: MarkJobParams
  }
  deriving (Eq, Show)

instance FromJSON MarkJobDescription where parseJSON = checked "MarkJobDescription" $ withObject "MarkJobDescription" (\fields -> MarkJobDescription <$> (fields .: "jobType") <*> (fields .: "resourceId") <*> (fields .: "params"))

instance ToJSON MarkJobDescription where toJSON value = Object (KM.fromList (concat [[("jobType", toJSON (markJobDescriptionJobType value))], [("resourceId", toJSON (markJobDescriptionResourceId value))], [("params", toJSON (markJobDescriptionParams value))]]))

instance Held MarkJobDescription where heldAs _ = Component "MarkJobDescription"

data MarkJobDescriptionJobType = MarkJobDescriptionJobTypeMark deriving (Eq, Show)

instance FromJSON MarkJobDescriptionJobType where parseJSON = \value -> if value == String "mark" then pure MarkJobDescriptionJobTypeMark else fail "unknown enumeration member"

instance ToJSON MarkJobDescriptionJobType where toJSON MarkJobDescriptionJobTypeMark = String "mark"

markJobDescriptionJobTypeText :: MarkJobDescriptionJobType -> Text
markJobDescriptionJobTypeText MarkJobDescriptionJobTypeMark = "mark"
