-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.StewardFollowed (StewardFollowed (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data StewardFollowed = StewardFollowed
  { stewardFollowedComment :: Text,
    stewardFollowedEvents :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON StewardFollowed where parseJSON = withObject "StewardFollowed" (\fields -> StewardFollowed <$> (fields .: "$comment") <*> (fields .: "events"))

instance ToJSON StewardFollowed where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (stewardFollowedComment value))], [("events", toJSON (stewardFollowedEvents value))]]))
