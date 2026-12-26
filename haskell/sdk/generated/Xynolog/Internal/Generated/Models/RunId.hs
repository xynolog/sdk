-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.RunId (RunId, runIdValue, mkRunId) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Aeson.Types (parseEither)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype RunId = RunId Text deriving (Eq, Ord, Show)

instance FromJSON RunId where parseJSON = checked "RunId" $ \value -> RunId <$> parseJSON value

instance ToJSON RunId where toJSON (RunId value) = toJSON value

runIdValue :: RunId -> Text
runIdValue (RunId value) = value

mkRunId :: Text -> Either String RunId
mkRunId value = parseEither parseJSON (toJSON value)

instance Held RunId where heldAs _ = Component "RunId"
