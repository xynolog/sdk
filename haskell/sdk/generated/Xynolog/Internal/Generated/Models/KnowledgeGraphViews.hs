-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.KnowledgeGraphViews (KnowledgeGraphViews (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.GraphCiter
import Xynolog.Internal.Generated.Models.GraphConnection
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data KnowledgeGraphViews = KnowledgeGraphViews
  { knowledgeGraphViewsConnections :: [GraphConnection],
    knowledgeGraphViewsCitedBy :: [GraphCiter],
    knowledgeGraphViewsCitedByCount :: Integer,
    knowledgeGraphViewsSiblingEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON KnowledgeGraphViews where parseJSON = checked "KnowledgeGraphViews" $ withObject "KnowledgeGraphViews" (\fields -> KnowledgeGraphViews <$> (fields .: "connections") <*> (fields .: "citedBy") <*> (fields .: "citedByCount") <*> (fields .: "siblingEntityTypes"))

instance ToJSON KnowledgeGraphViews where toJSON value = Object (KM.fromList (concat [[("connections", toJSON (knowledgeGraphViewsConnections value))], [("citedBy", toJSON (knowledgeGraphViewsCitedBy value))], [("citedByCount", toJSON (knowledgeGraphViewsCitedByCount value))], [("siblingEntityTypes", toJSON (knowledgeGraphViewsSiblingEntityTypes value))]]))

instance Held KnowledgeGraphViews where heldAs _ = Component "KnowledgeGraphViews"
