-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LastEventIds (LastEventIds (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Map.Strict qualified as Map
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.PersistedEventId
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype LastEventIds = LastEventIds {lastEventIdsValue :: Map.Map ResourceId PersistedEventId} deriving (Eq, Show)

instance FromJSON LastEventIds where parseJSON = checked "LastEventIds" $ \value -> LastEventIds <$> parseJSON value

instance ToJSON LastEventIds where toJSON (LastEventIds value) = toJSON value

instance Held LastEventIds where heldAs _ = Component "LastEventIds"
