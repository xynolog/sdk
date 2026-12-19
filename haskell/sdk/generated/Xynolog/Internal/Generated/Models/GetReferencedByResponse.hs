-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.GetReferencedByResponse (GetReferencedByResponse (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.GetReferencedByResponseReferencedByItem
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data GetReferencedByResponse = GetReferencedByResponse
  { getReferencedByResponseReferencedBy :: [GetReferencedByResponseReferencedByItem],
    getReferencedByResponseTotal :: Integer,
    getReferencedByResponseOffset :: Integer,
    getReferencedByResponseLimit :: Integer
  }
  deriving (Eq, Show)

instance FromJSON GetReferencedByResponse where parseJSON = checked "GetReferencedByResponse" $ withObject "GetReferencedByResponse" (\fields -> GetReferencedByResponse <$> (fields .: "referencedBy") <*> (fields .: "total") <*> (fields .: "offset") <*> (fields .: "limit"))

instance ToJSON GetReferencedByResponse where toJSON value = Object (KM.fromList (concat [[("referencedBy", toJSON (getReferencedByResponseReferencedBy value))], [("total", toJSON (getReferencedByResponseTotal value))], [("offset", toJSON (getReferencedByResponseOffset value))], [("limit", toJSON (getReferencedByResponseLimit value))]]))

instance Held GetReferencedByResponse where heldAs _ = Component "GetReferencedByResponse"
