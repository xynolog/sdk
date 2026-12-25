-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ArchivistStreamName (ArchivistStreamName (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype ArchivistStreamName = ArchivistStreamName {archivistStreamNameValue :: Text} deriving (Eq, Show)

instance FromJSON ArchivistStreamName where parseJSON = checked "ArchivistStreamName" $ \value -> ArchivistStreamName <$> parseJSON value

instance ToJSON ArchivistStreamName where toJSON (ArchivistStreamName value) = toJSON value

instance Held ArchivistStreamName where heldAs _ = Component "ArchivistStreamName"
