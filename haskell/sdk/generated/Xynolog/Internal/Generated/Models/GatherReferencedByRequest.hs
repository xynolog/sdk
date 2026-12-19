-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.GatherReferencedByRequest (GatherReferencedByRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Motivation
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data GatherReferencedByRequest = GatherReferencedByRequest
  { gatherReferencedByRequestResourceId :: ResourceId,
    gatherReferencedByRequestMotivation :: Maybe Motivation,
    gatherReferencedByRequestOffset :: Maybe Integer,
    gatherReferencedByRequestLimit :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON GatherReferencedByRequest where parseJSON = checked "GatherReferencedByRequest" $ withObject "GatherReferencedByRequest" (\fields -> GatherReferencedByRequest <$> (fields .: "resourceId") <*> optional fields "motivation" <*> optional fields "offset" <*> optional fields "limit")

instance ToJSON GatherReferencedByRequest where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (gatherReferencedByRequestResourceId value))], optionalPair "motivation" (gatherReferencedByRequestMotivation value), optionalPair "offset" (gatherReferencedByRequestOffset value), optionalPair "limit" (gatherReferencedByRequestLimit value)]))

instance Held GatherReferencedByRequest where heldAs _ = Component "GatherReferencedByRequest"
