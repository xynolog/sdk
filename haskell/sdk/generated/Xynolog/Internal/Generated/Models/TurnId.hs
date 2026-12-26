-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.TurnId (TurnId, turnIdValue, mkTurnId) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Aeson.Types (parseEither)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype TurnId = TurnId Text deriving (Eq, Ord, Show)

instance FromJSON TurnId where parseJSON = checked "TurnId" $ \value -> TurnId <$> parseJSON value

instance ToJSON TurnId where toJSON (TurnId value) = toJSON value

turnIdValue :: TurnId -> Text
turnIdValue (TurnId value) = value

mkTurnId :: Text -> Either String TurnId
mkTurnId value = parseEither parseJSON (toJSON value)

instance Held TurnId where heldAs _ = Component "TurnId"
