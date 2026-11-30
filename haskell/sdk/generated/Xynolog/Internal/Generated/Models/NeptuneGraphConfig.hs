-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.NeptuneGraphConfig (NeptuneGraphConfig (..), NeptuneGraphConfigType (..), neptuneGraphConfigTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data NeptuneGraphConfig = NeptuneGraphConfig
  { neptuneGraphConfigType :: NeptuneGraphConfigType,
    neptuneGraphConfigEndpoint :: Text,
    neptuneGraphConfigPort :: Integer
  }
  deriving (Eq, Show)

instance FromJSON NeptuneGraphConfig where parseJSON = checked "NeptuneGraphConfig" $ withObject "NeptuneGraphConfig" (\fields -> NeptuneGraphConfig <$> (fields .: "type") <*> (fields .: "endpoint") <*> (fields .: "port"))

instance ToJSON NeptuneGraphConfig where toJSON value = Object (KM.fromList (concat [[("type", toJSON (neptuneGraphConfigType value))], [("endpoint", toJSON (neptuneGraphConfigEndpoint value))], [("port", toJSON (neptuneGraphConfigPort value))]]))

instance Held NeptuneGraphConfig where heldAs _ = Component "NeptuneGraphConfig"

data NeptuneGraphConfigType = NeptuneGraphConfigTypeNeptune deriving (Eq, Show)

instance FromJSON NeptuneGraphConfigType where parseJSON = checked "NeptuneGraphConfigType" $ \value -> if value == String "neptune" then pure NeptuneGraphConfigTypeNeptune else fail "unknown enumeration member"

instance ToJSON NeptuneGraphConfigType where toJSON NeptuneGraphConfigTypeNeptune = String "neptune"

neptuneGraphConfigTypeText :: NeptuneGraphConfigType -> Text
neptuneGraphConfigTypeText NeptuneGraphConfigTypeNeptune = "neptune"
