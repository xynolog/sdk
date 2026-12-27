-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AnchoredTextJobParams (AnchoredTextJobParams (..), AnchoredTextJobParamsYields (..), anchoredTextJobParamsYieldsText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.DerivedTextMediaType
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AnchoredTextJobParams = AnchoredTextJobParams
  { anchoredTextJobParamsYields :: AnchoredTextJobParamsYields,
    anchoredTextJobParamsMediaType :: DerivedTextMediaType,
    anchoredTextJobParamsReplaces :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON AnchoredTextJobParams where parseJSON = checked "AnchoredTextJobParams" $ withObject "AnchoredTextJobParams" (\fields -> AnchoredTextJobParams <$> (fields .: "yields") <*> (fields .: "mediaType") <*> optional fields "replaces")

instance ToJSON AnchoredTextJobParams where toJSON value = Object (KM.fromList (concat [[("yields", toJSON (anchoredTextJobParamsYields value))], [("mediaType", toJSON (anchoredTextJobParamsMediaType value))], optionalPair "replaces" (anchoredTextJobParamsReplaces value)]))

instance Held AnchoredTextJobParams where heldAs _ = Component "AnchoredTextJobParams"

data AnchoredTextJobParamsYields = AnchoredTextJobParamsYieldsAnchoredText deriving (Eq, Show)

instance FromJSON AnchoredTextJobParamsYields where parseJSON = \value -> if value == String "anchored-text" then pure AnchoredTextJobParamsYieldsAnchoredText else fail "unknown enumeration member"

instance ToJSON AnchoredTextJobParamsYields where toJSON AnchoredTextJobParamsYieldsAnchoredText = String "anchored-text"

anchoredTextJobParamsYieldsText :: AnchoredTextJobParamsYields -> Text
anchoredTextJobParamsYieldsText AnchoredTextJobParamsYieldsAnchoredText = "anchored-text"
