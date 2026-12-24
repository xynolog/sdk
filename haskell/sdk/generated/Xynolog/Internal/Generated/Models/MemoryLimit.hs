-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MemoryLimit (MemoryLimit (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype MemoryLimit = MemoryLimit {memoryLimitValue :: Text} deriving (Eq, Show)

instance FromJSON MemoryLimit where parseJSON = checked "MemoryLimit" $ \value -> MemoryLimit <$> parseJSON value

instance ToJSON MemoryLimit where toJSON (MemoryLimit value) = toJSON value

instance Held MemoryLimit where heldAs _ = Component "MemoryLimit"
