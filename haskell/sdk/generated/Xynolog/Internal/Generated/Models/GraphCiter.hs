-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.GraphCiter (GraphCiter (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data GraphCiter = GraphCiter
  { graphCiterResourceId :: ResourceId,
    graphCiterResourceName :: Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCiter where parseJSON = checked "GraphCiter" $ withObject "GraphCiter" (\fields -> GraphCiter <$> (fields .: "resourceId") <*> (fields .: "resourceName"))

instance ToJSON GraphCiter where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (graphCiterResourceId value))], [("resourceName", toJSON (graphCiterResourceName value))]]))

instance Held GraphCiter where heldAs _ = Component "GraphCiter"
