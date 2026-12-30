-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ArchivistDerived (ArchivistDerived (..), ArchivistDerivedFiles (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.DerivedFile
import Xynolog.Internal.Generated.Models.PathHole

data ArchivistDerived = ArchivistDerived
  { archivistDerivedComment :: Text,
    archivistDerivedFiles :: ArchivistDerivedFiles,
    archivistDerivedHoles :: [PathHole]
  }
  deriving (Eq, Show)

instance FromJSON ArchivistDerived where parseJSON = withObject "ArchivistDerived" (\fields -> ArchivistDerived <$> (fields .: "$comment") <*> (fields .: "files") <*> (fields .: "holes"))

instance ToJSON ArchivistDerived where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (archivistDerivedComment value))], [("files", toJSON (archivistDerivedFiles value))], [("holes", toJSON (archivistDerivedHoles value))]]))

data ArchivistDerivedFiles = ArchivistDerivedFiles
  { archivistDerivedFilesView :: DerivedFile,
    archivistDerivedFilesEntityTypes :: DerivedFile,
    archivistDerivedFilesTagSchemas :: DerivedFile,
    archivistDerivedFilesProfiles :: DerivedFile,
    archivistDerivedFilesStorageUri :: DerivedFile
  }
  deriving (Eq, Show)

instance FromJSON ArchivistDerivedFiles where parseJSON = withObject "ArchivistDerivedFiles" (\fields -> ArchivistDerivedFiles <$> (fields .: "view") <*> (fields .: "entityTypes") <*> (fields .: "tagSchemas") <*> (fields .: "profiles") <*> (fields .: "storageUri"))

instance ToJSON ArchivistDerivedFiles where toJSON value = Object (KM.fromList (concat [[("view", toJSON (archivistDerivedFilesView value))], [("entityTypes", toJSON (archivistDerivedFilesEntityTypes value))], [("tagSchemas", toJSON (archivistDerivedFilesTagSchemas value))], [("profiles", toJSON (archivistDerivedFilesProfiles value))], [("storageUri", toJSON (archivistDerivedFilesStorageUri value))]]))
