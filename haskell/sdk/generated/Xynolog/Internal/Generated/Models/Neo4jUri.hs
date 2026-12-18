-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Neo4jUri (Neo4jUri (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype Neo4jUri = Neo4jUri {neo4jUriValue :: Text} deriving (Eq, Show)

instance FromJSON Neo4jUri where parseJSON = checked "Neo4jUri" $ \value -> Neo4jUri <$> parseJSON value

instance ToJSON Neo4jUri where toJSON (Neo4jUri value) = toJSON value

instance Held Neo4jUri where heldAs _ = Component "Neo4jUri"
