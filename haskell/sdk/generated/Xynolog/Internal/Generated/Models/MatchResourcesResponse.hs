-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MatchResourcesResponse (MatchResourcesResponse (..), MatchResourcesResponseMatchKind (..), matchResourcesResponseMatchKindText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ResourceDescriptor
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MatchResourcesResponse = MatchResourcesResponse
  { matchResourcesResponseResources :: [ResourceDescriptor],
    matchResourcesResponseTotal :: Integer,
    matchResourcesResponseOffset :: Integer,
    matchResourcesResponseLimit :: Integer,
    matchResourcesResponseMatchKind :: MatchResourcesResponseMatchKind
  }
  deriving (Eq, Show)

instance FromJSON MatchResourcesResponse where parseJSON = checked "MatchResourcesResponse" $ withObject "MatchResourcesResponse" (\fields -> MatchResourcesResponse <$> (fields .: "resources") <*> (fields .: "total") <*> (fields .: "offset") <*> (fields .: "limit") <*> (fields .: "matchKind"))

instance ToJSON MatchResourcesResponse where toJSON value = Object (KM.fromList (concat [[("resources", toJSON (matchResourcesResponseResources value))], [("total", toJSON (matchResourcesResponseTotal value))], [("offset", toJSON (matchResourcesResponseOffset value))], [("limit", toJSON (matchResourcesResponseLimit value))], [("matchKind", toJSON (matchResourcesResponseMatchKind value))]]))

instance Held MatchResourcesResponse where heldAs _ = Component "MatchResourcesResponse"

data MatchResourcesResponseMatchKind = MatchResourcesResponseMatchKindLexical | MatchResourcesResponseMatchKindSemantic deriving (Eq, Show)

instance FromJSON MatchResourcesResponseMatchKind where parseJSON = checked "MatchResourcesResponseMatchKind" $ \value -> if value == String "lexical" then pure MatchResourcesResponseMatchKindLexical else if value == String "semantic" then pure MatchResourcesResponseMatchKindSemantic else fail "unknown enumeration member"

instance ToJSON MatchResourcesResponseMatchKind where
  toJSON MatchResourcesResponseMatchKindLexical = String "lexical"
  toJSON MatchResourcesResponseMatchKindSemantic = String "semantic"

matchResourcesResponseMatchKindText :: MatchResourcesResponseMatchKind -> Text
matchResourcesResponseMatchKindText MatchResourcesResponseMatchKindLexical = "lexical"
matchResourcesResponseMatchKindText MatchResourcesResponseMatchKindSemantic = "semantic"
