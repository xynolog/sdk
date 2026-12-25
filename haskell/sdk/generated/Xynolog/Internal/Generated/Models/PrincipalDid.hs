-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PrincipalDid (PrincipalDid, principalDidValue, mkPrincipalDid) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Aeson.Types (parseEither)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype PrincipalDid = PrincipalDid Text deriving (Eq, Ord, Show)

instance FromJSON PrincipalDid where parseJSON = checked "PrincipalDid" $ \value -> PrincipalDid <$> parseJSON value

instance ToJSON PrincipalDid where toJSON (PrincipalDid value) = toJSON value

principalDidValue :: PrincipalDid -> Text
principalDidValue (PrincipalDid value) = value

mkPrincipalDid :: Text -> Either String PrincipalDid
mkPrincipalDid value = parseEither parseJSON (toJSON value)

instance Held PrincipalDid where heldAs _ = Component "PrincipalDid"
