-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.BrowseProfilesRequest (BrowseProfilesRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject)
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data BrowseProfilesRequest = BrowseProfilesRequest
  { browseProfilesRequestDids :: Maybe [UserId]
  }
  deriving (Eq, Show)

instance FromJSON BrowseProfilesRequest where parseJSON = checked "BrowseProfilesRequest" $ withObject "BrowseProfilesRequest" (\fields -> BrowseProfilesRequest <$> optional fields "dids")

instance ToJSON BrowseProfilesRequest where toJSON value = Object (KM.fromList (concat [optionalPair "dids" (browseProfilesRequestDids value)]))

instance Held BrowseProfilesRequest where heldAs _ = Component "BrowseProfilesRequest"
