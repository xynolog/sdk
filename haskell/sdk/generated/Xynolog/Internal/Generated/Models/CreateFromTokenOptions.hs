-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.CreateFromTokenOptions (CreateFromTokenOptions (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data CreateFromTokenOptions = CreateFromTokenOptions
  { createFromTokenOptionsToken :: Text,
    createFromTokenOptionsName :: Text,
    createFromTokenOptionsContent :: Text,
    createFromTokenOptionsStorageUri :: Text,
    createFromTokenOptionsInstrument :: Maybe [Instrument],
    createFromTokenOptionsArchiveOriginal :: Maybe Bool
  }
  deriving (Eq, Show)

instance FromJSON CreateFromTokenOptions where parseJSON = checked "CreateFromTokenOptions" $ withObject "CreateFromTokenOptions" (\fields -> CreateFromTokenOptions <$> (fields .: "token") <*> (fields .: "name") <*> (fields .: "content") <*> (fields .: "storageUri") <*> optional fields "instrument" <*> optional fields "archiveOriginal")

instance ToJSON CreateFromTokenOptions where toJSON value = Object (KM.fromList (concat [[("token", toJSON (createFromTokenOptionsToken value))], [("name", toJSON (createFromTokenOptionsName value))], [("content", toJSON (createFromTokenOptionsContent value))], [("storageUri", toJSON (createFromTokenOptionsStorageUri value))], optionalPair "instrument" (createFromTokenOptionsInstrument value), optionalPair "archiveOriginal" (createFromTokenOptionsArchiveOriginal value)]))

instance Held CreateFromTokenOptions where heldAs _ = Component "CreateFromTokenOptions"
