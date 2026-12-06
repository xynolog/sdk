-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.GraphConnection (GraphConnection (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data GraphConnection = GraphConnection
  { graphConnectionResourceId :: ResourceId,
    graphConnectionResourceName :: Text,
    graphConnectionEntityTypes :: [Text],
    graphConnectionBidirectional :: Bool
  }
  deriving (Eq, Show)

instance FromJSON GraphConnection where parseJSON = checked "GraphConnection" $ withObject "GraphConnection" (\fields -> GraphConnection <$> (fields .: "resourceId") <*> (fields .: "resourceName") <*> (fields .: "entityTypes") <*> (fields .: "bidirectional"))

instance ToJSON GraphConnection where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (graphConnectionResourceId value))], [("resourceName", toJSON (graphConnectionResourceName value))], [("entityTypes", toJSON (graphConnectionEntityTypes value))], [("bidirectional", toJSON (graphConnectionBidirectional value))]]))

instance Held GraphConnection where heldAs _ = Component "GraphConnection"
