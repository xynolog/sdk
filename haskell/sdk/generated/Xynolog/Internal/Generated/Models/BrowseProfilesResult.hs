-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.BrowseProfilesResult (BrowseProfilesResult (..), BrowseProfilesResultResponse (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Profile
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data BrowseProfilesResult = BrowseProfilesResult
  { browseProfilesResultResponse :: BrowseProfilesResultResponse
  }
  deriving (Eq, Show)

instance FromJSON BrowseProfilesResult where parseJSON = checked "BrowseProfilesResult" $ withObject "BrowseProfilesResult" (\fields -> BrowseProfilesResult <$> (fields .: "response"))

instance ToJSON BrowseProfilesResult where toJSON value = Object (KM.fromList (concat [[("response", toJSON (browseProfilesResultResponse value))]]))

instance Held BrowseProfilesResult where heldAs _ = Component "BrowseProfilesResult"

data BrowseProfilesResultResponse = BrowseProfilesResultResponse
  { browseProfilesResultResponseProfiles :: KM.KeyMap Profile
  }
  deriving (Eq, Show)

instance FromJSON BrowseProfilesResultResponse where parseJSON = checked "BrowseProfilesResultResponse" $ withObject "BrowseProfilesResultResponse" (\fields -> BrowseProfilesResultResponse <$> (fields .: "profiles"))

instance ToJSON BrowseProfilesResultResponse where toJSON value = Object (KM.fromList (concat [[("profiles", toJSON (browseProfilesResultResponseProfiles value))]]))
