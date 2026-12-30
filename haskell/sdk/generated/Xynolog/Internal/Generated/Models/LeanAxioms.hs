-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LeanAxioms (LeanAxioms (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype LeanAxioms = LeanAxioms {leanAxiomsValue :: [Text]} deriving (Eq, Show)

instance FromJSON LeanAxioms where parseJSON = checked "LeanAxioms" $ \value -> LeanAxioms <$> parseJSON value

instance ToJSON LeanAxioms where toJSON (LeanAxioms value) = toJSON value

instance Held LeanAxioms where heldAs _ = Component "LeanAxioms"
