-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.CallId (CallId, callIdValue, mkCallId) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Aeson.Types (parseEither)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype CallId = CallId Text deriving (Eq, Ord, Show)

instance FromJSON CallId where parseJSON = checked "CallId" $ \value -> CallId <$> parseJSON value

instance ToJSON CallId where toJSON (CallId value) = toJSON value

callIdValue :: CallId -> Text
callIdValue (CallId value) = value

mkCallId :: Text -> Either String CallId
mkCallId value = parseEither parseJSON (toJSON value)

instance Held CallId where heldAs _ = Component "CallId"
