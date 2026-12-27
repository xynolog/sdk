-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.DerivedTextMediaType (DerivedTextMediaType (..), derivedTextMediaTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data DerivedTextMediaType = DerivedTextMediaTypeApplicationPdf deriving (Eq, Show)

instance FromJSON DerivedTextMediaType where parseJSON = checked "DerivedTextMediaType" $ \value -> if value == String "application/pdf" then pure DerivedTextMediaTypeApplicationPdf else fail "unknown enumeration member"

instance ToJSON DerivedTextMediaType where toJSON DerivedTextMediaTypeApplicationPdf = String "application/pdf"

derivedTextMediaTypeText :: DerivedTextMediaType -> Text
derivedTextMediaTypeText DerivedTextMediaTypeApplicationPdf = "application/pdf"

instance Held DerivedTextMediaType where heldAs _ = Component "DerivedTextMediaType"
