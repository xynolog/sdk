-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.YieldJobDescription (YieldJobDescription (..), YieldJobDescriptionJobType (..), yieldJobDescriptionJobTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.YieldJobParams
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data YieldJobDescription = YieldJobDescription
  { yieldJobDescriptionJobType :: YieldJobDescriptionJobType,
    yieldJobDescriptionResourceId :: Maybe ResourceId,
    yieldJobDescriptionParams :: YieldJobParams
  }
  deriving (Eq, Show)

instance FromJSON YieldJobDescription where parseJSON = checked "YieldJobDescription" $ withObject "YieldJobDescription" (\fields -> YieldJobDescription <$> (fields .: "jobType") <*> optional fields "resourceId" <*> (fields .: "params"))

instance ToJSON YieldJobDescription where toJSON value = Object (KM.fromList (concat [[("jobType", toJSON (yieldJobDescriptionJobType value))], optionalPair "resourceId" (yieldJobDescriptionResourceId value), [("params", toJSON (yieldJobDescriptionParams value))]]))

instance Held YieldJobDescription where heldAs _ = Component "YieldJobDescription"

data YieldJobDescriptionJobType = YieldJobDescriptionJobTypeYield deriving (Eq, Show)

instance FromJSON YieldJobDescriptionJobType where parseJSON = \value -> if value == String "yield" then pure YieldJobDescriptionJobTypeYield else fail "unknown enumeration member"

instance ToJSON YieldJobDescriptionJobType where toJSON YieldJobDescriptionJobTypeYield = String "yield"

yieldJobDescriptionJobTypeText :: YieldJobDescriptionJobType -> Text
yieldJobDescriptionJobTypeText YieldJobDescriptionJobTypeYield = "yield"
