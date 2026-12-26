-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.BrowseConversationsResult (BrowseConversationsResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ListConversationsResponse
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data BrowseConversationsResult = BrowseConversationsResult
  { browseConversationsResultResponse :: ListConversationsResponse
  }
  deriving (Eq, Show)

instance FromJSON BrowseConversationsResult where parseJSON = checked "BrowseConversationsResult" $ withObject "BrowseConversationsResult" (\fields -> BrowseConversationsResult <$> (fields .: "response"))

instance ToJSON BrowseConversationsResult where toJSON value = Object (KM.fromList (concat [[("response", toJSON (browseConversationsResultResponse value))]]))

instance Held BrowseConversationsResult where heldAs _ = Component "BrowseConversationsResult"
