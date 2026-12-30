-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.DerivedFile (DerivedFile (..), DerivedFileShardedBy (..), derivedFileShardedByText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data DerivedFile = DerivedFile
  { derivedFileWhat :: Text,
    derivedFilePath :: Text,
    derivedFileShardedBy :: Maybe DerivedFileShardedBy,
    derivedFileSchema :: Value
  }
  deriving (Eq, Show)

instance FromJSON DerivedFile where parseJSON = checked "DerivedFile" $ withObject "DerivedFile" (\fields -> DerivedFile <$> (fields .: "what") <*> (fields .: "path") <*> optional fields "shardedBy" <*> (fields .: "schema"))

instance ToJSON DerivedFile where toJSON value = Object (KM.fromList (concat [[("what", toJSON (derivedFileWhat value))], [("path", toJSON (derivedFilePath value))], optionalPair "shardedBy" (derivedFileShardedBy value), [("schema", toJSON (derivedFileSchema value))]]))

instance Held DerivedFile where heldAs _ = Component "DerivedFile"

data DerivedFileShardedBy = DerivedFileShardedByResourceId | DerivedFileShardedByUri deriving (Eq, Show)

instance FromJSON DerivedFileShardedBy where parseJSON = \value -> if value == String "resourceId" then pure DerivedFileShardedByResourceId else if value == String "uri" then pure DerivedFileShardedByUri else fail "unknown enumeration member"

instance ToJSON DerivedFileShardedBy where
  toJSON DerivedFileShardedByResourceId = String "resourceId"
  toJSON DerivedFileShardedByUri = String "uri"

derivedFileShardedByText :: DerivedFileShardedBy -> Text
derivedFileShardedByText DerivedFileShardedByResourceId = "resourceId"
derivedFileShardedByText DerivedFileShardedByUri = "uri"
