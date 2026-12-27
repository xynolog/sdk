-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.YieldJobFilter (YieldJobFilter (..), YieldJobFilterJobType (..), yieldJobFilterJobTypeText, YieldJobFilterParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.DerivedTextMediaType
import Xynolog.Internal.Generated.Models.JobYield
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data YieldJobFilter = YieldJobFilter
  { yieldJobFilterJobType :: YieldJobFilterJobType,
    yieldJobFilterParams :: YieldJobFilterParams
  }
  deriving (Eq, Show)

instance FromJSON YieldJobFilter where parseJSON = checked "YieldJobFilter" $ withObject "YieldJobFilter" (\fields -> YieldJobFilter <$> (fields .: "jobType") <*> (fields .: "params"))

instance ToJSON YieldJobFilter where toJSON value = Object (KM.fromList (concat [[("jobType", toJSON (yieldJobFilterJobType value))], [("params", toJSON (yieldJobFilterParams value))]]))

instance Held YieldJobFilter where heldAs _ = Component "YieldJobFilter"

data YieldJobFilterJobType = YieldJobFilterJobTypeYield deriving (Eq, Show)

instance FromJSON YieldJobFilterJobType where parseJSON = \value -> if value == String "yield" then pure YieldJobFilterJobTypeYield else fail "unknown enumeration member"

instance ToJSON YieldJobFilterJobType where toJSON YieldJobFilterJobTypeYield = String "yield"

yieldJobFilterJobTypeText :: YieldJobFilterJobType -> Text
yieldJobFilterJobTypeText YieldJobFilterJobTypeYield = "yield"

data YieldJobFilterParams = YieldJobFilterParams
  { yieldJobFilterParamsYields :: JobYield,
    yieldJobFilterParamsMediaType :: Maybe DerivedTextMediaType
  }
  deriving (Eq, Show)

instance FromJSON YieldJobFilterParams where parseJSON = withObject "YieldJobFilterParams" (\fields -> YieldJobFilterParams <$> (fields .: "yields") <*> optional fields "mediaType")

instance ToJSON YieldJobFilterParams where toJSON value = Object (KM.fromList (concat [[("yields", toJSON (yieldJobFilterParamsYields value))], optionalPair "mediaType" (yieldJobFilterParamsMediaType value)]))
