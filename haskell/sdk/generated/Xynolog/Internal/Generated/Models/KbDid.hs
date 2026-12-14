-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.KbDid (KbDid, kbDidValue, mkKbDid) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Aeson.Types (parseEither)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype KbDid = KbDid Text deriving (Eq, Ord, Show)

instance FromJSON KbDid where parseJSON = checked "KbDid" $ \value -> KbDid <$> parseJSON value

instance ToJSON KbDid where toJSON (KbDid value) = toJSON value

kbDidValue :: KbDid -> Text
kbDidValue (KbDid value) = value

mkKbDid :: Text -> Either String KbDid
mkKbDid value = parseEither parseJSON (toJSON value)

instance Held KbDid where heldAs _ = Component "KbDid"
