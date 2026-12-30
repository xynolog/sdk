-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.PathHole (PathHole (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data PathHole = PathHole
  { pathHoleName :: Text,
    pathHoleWhat :: Text,
    pathHoleSchema :: Value
  }
  deriving (Eq, Show)

instance FromJSON PathHole where parseJSON = checked "PathHole" $ withObject "PathHole" (\fields -> PathHole <$> (fields .: "name") <*> (fields .: "what") <*> (fields .: "schema"))

instance ToJSON PathHole where toJSON value = Object (KM.fromList (concat [[("name", toJSON (pathHoleName value))], [("what", toJSON (pathHoleWhat value))], [("schema", toJSON (pathHoleSchema value))]]))

instance Held PathHole where heldAs _ = Component "PathHole"
