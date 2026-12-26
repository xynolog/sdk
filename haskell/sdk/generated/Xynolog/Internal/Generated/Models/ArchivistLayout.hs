-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ArchivistLayout (ArchivistLayout (..), ArchivistLayoutAnchoredTextEntry (..), ArchivistLayoutAnchoredTextStamp (..), ArchivistLayoutChosenFiles (..), ArchivistLayoutChosenFilesGivenText (..), ArchivistLayoutChosenFilesMessage (..), ArchivistLayoutEventFile (..), ArchivistLayoutProjections (..), ArchivistLayoutProjectionsFilesItem (..), ArchivistLayoutStorageUriIndex (..), ArchivistLayoutStreams (..), ArchivistLayoutStreamsConversation (..), ArchivistLayoutStreamsPrincipal (..), ArchivistLayoutStreamsResource (..), ArchivistLayoutStreamsResourceTree (..), archivistLayoutStreamsResourceTreeText, ArchivistLayoutStreamsVocabulary (..), ArchivistLayoutView (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data ArchivistLayout = ArchivistLayout
  { archivistLayoutComment :: Text,
    archivistLayoutStreams :: ArchivistLayoutStreams,
    archivistLayoutChosenFiles :: ArchivistLayoutChosenFiles,
    archivistLayoutEventFile :: ArchivistLayoutEventFile,
    archivistLayoutStoredEvent :: Value,
    archivistLayoutView :: ArchivistLayoutView,
    archivistLayoutProjections :: ArchivistLayoutProjections,
    archivistLayoutStorageUriIndex :: ArchivistLayoutStorageUriIndex,
    archivistLayoutAnchoredTextEntry :: ArchivistLayoutAnchoredTextEntry,
    archivistLayoutAnchoredTextStamp :: ArchivistLayoutAnchoredTextStamp
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayout where parseJSON = withObject "ArchivistLayout" (\fields -> ArchivistLayout <$> (fields .: "$comment") <*> (fields .: "streams") <*> (fields .: "chosenFiles") <*> (fields .: "eventFile") <*> (fields .: "storedEvent") <*> (fields .: "view") <*> (fields .: "projections") <*> (fields .: "storageUriIndex") <*> (fields .: "anchoredTextEntry") <*> (fields .: "anchoredTextStamp"))

instance ToJSON ArchivistLayout where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (archivistLayoutComment value))], [("streams", toJSON (archivistLayoutStreams value))], [("chosenFiles", toJSON (archivistLayoutChosenFiles value))], [("eventFile", toJSON (archivistLayoutEventFile value))], [("storedEvent", toJSON (archivistLayoutStoredEvent value))], [("view", toJSON (archivistLayoutView value))], [("projections", toJSON (archivistLayoutProjections value))], [("storageUriIndex", toJSON (archivistLayoutStorageUriIndex value))], [("anchoredTextEntry", toJSON (archivistLayoutAnchoredTextEntry value))], [("anchoredTextStamp", toJSON (archivistLayoutAnchoredTextStamp value))]]))

data ArchivistLayoutAnchoredTextEntry = ArchivistLayoutAnchoredTextEntry
  { archivistLayoutAnchoredTextEntryTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutAnchoredTextEntryPath :: Text,
    archivistLayoutAnchoredTextEntrySchema :: Value
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutAnchoredTextEntry where parseJSON = withObject "ArchivistLayoutAnchoredTextEntry" (\fields -> ArchivistLayoutAnchoredTextEntry <$> (fields .: "tree") <*> (fields .: "path") <*> (fields .: "schema"))

instance ToJSON ArchivistLayoutAnchoredTextEntry where toJSON value = Object (KM.fromList (concat [[("tree", toJSON (archivistLayoutAnchoredTextEntryTree value))], [("path", toJSON (archivistLayoutAnchoredTextEntryPath value))], [("schema", toJSON (archivistLayoutAnchoredTextEntrySchema value))]]))

data ArchivistLayoutAnchoredTextStamp = ArchivistLayoutAnchoredTextStamp
  { archivistLayoutAnchoredTextStampTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutAnchoredTextStampPath :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutAnchoredTextStamp where parseJSON = withObject "ArchivistLayoutAnchoredTextStamp" (\fields -> ArchivistLayoutAnchoredTextStamp <$> (fields .: "tree") <*> (fields .: "path"))

instance ToJSON ArchivistLayoutAnchoredTextStamp where toJSON value = Object (KM.fromList (concat [[("tree", toJSON (archivistLayoutAnchoredTextStampTree value))], [("path", toJSON (archivistLayoutAnchoredTextStampPath value))]]))

data ArchivistLayoutChosenFiles = ArchivistLayoutChosenFiles
  { archivistLayoutChosenFilesMessage :: ArchivistLayoutChosenFilesMessage,
    archivistLayoutChosenFilesGivenText :: ArchivistLayoutChosenFilesGivenText
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutChosenFiles where parseJSON = withObject "ArchivistLayoutChosenFiles" (\fields -> ArchivistLayoutChosenFiles <$> (fields .: "message") <*> (fields .: "givenText"))

instance ToJSON ArchivistLayoutChosenFiles where toJSON value = Object (KM.fromList (concat [[("message", toJSON (archivistLayoutChosenFilesMessage value))], [("givenText", toJSON (archivistLayoutChosenFilesGivenText value))]]))

data ArchivistLayoutChosenFilesGivenText = ArchivistLayoutChosenFilesGivenText
  { archivistLayoutChosenFilesGivenTextTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutChosenFilesGivenTextPath :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutChosenFilesGivenText where parseJSON = withObject "ArchivistLayoutChosenFilesGivenText" (\fields -> ArchivistLayoutChosenFilesGivenText <$> (fields .: "tree") <*> (fields .: "path"))

instance ToJSON ArchivistLayoutChosenFilesGivenText where toJSON value = Object (KM.fromList (concat [[("tree", toJSON (archivistLayoutChosenFilesGivenTextTree value))], [("path", toJSON (archivistLayoutChosenFilesGivenTextPath value))]]))

data ArchivistLayoutChosenFilesMessage = ArchivistLayoutChosenFilesMessage
  { archivistLayoutChosenFilesMessageTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutChosenFilesMessagePath :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutChosenFilesMessage where parseJSON = withObject "ArchivistLayoutChosenFilesMessage" (\fields -> ArchivistLayoutChosenFilesMessage <$> (fields .: "tree") <*> (fields .: "path"))

instance ToJSON ArchivistLayoutChosenFilesMessage where toJSON value = Object (KM.fromList (concat [[("tree", toJSON (archivistLayoutChosenFilesMessageTree value))], [("path", toJSON (archivistLayoutChosenFilesMessagePath value))]]))

data ArchivistLayoutEventFile = ArchivistLayoutEventFile
  { archivistLayoutEventFileName :: Text,
    archivistLayoutEventFileDigits :: Integer,
    archivistLayoutEventFileFirst :: Integer,
    archivistLayoutEventFileMaxEvents :: Integer
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutEventFile where parseJSON = withObject "ArchivistLayoutEventFile" (\fields -> ArchivistLayoutEventFile <$> (fields .: "name") <*> (fields .: "digits") <*> (fields .: "first") <*> (fields .: "maxEvents"))

instance ToJSON ArchivistLayoutEventFile where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutEventFileName value))], [("digits", toJSON (archivistLayoutEventFileDigits value))], [("first", toJSON (archivistLayoutEventFileFirst value))], [("maxEvents", toJSON (archivistLayoutEventFileMaxEvents value))]]))

data ArchivistLayoutProjections = ArchivistLayoutProjections
  { archivistLayoutProjectionsTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutProjectionsPath :: Text,
    archivistLayoutProjectionsFiles :: [ArchivistLayoutProjectionsFilesItem]
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutProjections where parseJSON = withObject "ArchivistLayoutProjections" (\fields -> ArchivistLayoutProjections <$> (fields .: "tree") <*> (fields .: "path") <*> (fields .: "files"))

instance ToJSON ArchivistLayoutProjections where toJSON value = Object (KM.fromList (concat [[("tree", toJSON (archivistLayoutProjectionsTree value))], [("path", toJSON (archivistLayoutProjectionsPath value))], [("files", toJSON (archivistLayoutProjectionsFiles value))]]))

data ArchivistLayoutProjectionsFilesItem = ArchivistLayoutProjectionsFilesItem
  { archivistLayoutProjectionsFilesItemName :: Text,
    archivistLayoutProjectionsFilesItemSchema :: Value
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutProjectionsFilesItem where parseJSON = withObject "ArchivistLayoutProjectionsFilesItem" (\fields -> ArchivistLayoutProjectionsFilesItem <$> (fields .: "name") <*> (fields .: "schema"))

instance ToJSON ArchivistLayoutProjectionsFilesItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutProjectionsFilesItemName value))], [("schema", toJSON (archivistLayoutProjectionsFilesItemSchema value))]]))

data ArchivistLayoutStorageUriIndex = ArchivistLayoutStorageUriIndex
  { archivistLayoutStorageUriIndexTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutStorageUriIndexPath :: Text,
    archivistLayoutStorageUriIndexSchema :: Value
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStorageUriIndex where parseJSON = withObject "ArchivistLayoutStorageUriIndex" (\fields -> ArchivistLayoutStorageUriIndex <$> (fields .: "tree") <*> (fields .: "path") <*> (fields .: "schema"))

instance ToJSON ArchivistLayoutStorageUriIndex where toJSON value = Object (KM.fromList (concat [[("tree", toJSON (archivistLayoutStorageUriIndexTree value))], [("path", toJSON (archivistLayoutStorageUriIndexPath value))], [("schema", toJSON (archivistLayoutStorageUriIndexSchema value))]]))

data ArchivistLayoutStreams = ArchivistLayoutStreams
  { archivistLayoutStreamsResource :: ArchivistLayoutStreamsResource,
    archivistLayoutStreamsVocabulary :: ArchivistLayoutStreamsVocabulary,
    archivistLayoutStreamsPrincipal :: ArchivistLayoutStreamsPrincipal,
    archivistLayoutStreamsConversation :: ArchivistLayoutStreamsConversation
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreams where parseJSON = withObject "ArchivistLayoutStreams" (\fields -> ArchivistLayoutStreams <$> (fields .: "resource") <*> (fields .: "vocabulary") <*> (fields .: "principal") <*> (fields .: "conversation"))

instance ToJSON ArchivistLayoutStreams where toJSON value = Object (KM.fromList (concat [[("resource", toJSON (archivistLayoutStreamsResource value))], [("vocabulary", toJSON (archivistLayoutStreamsVocabulary value))], [("principal", toJSON (archivistLayoutStreamsPrincipal value))], [("conversation", toJSON (archivistLayoutStreamsConversation value))]]))

data ArchivistLayoutStreamsConversation = ArchivistLayoutStreamsConversation
  { archivistLayoutStreamsConversationName :: Text,
    archivistLayoutStreamsConversationTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutStreamsConversationPath :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreamsConversation where parseJSON = withObject "ArchivistLayoutStreamsConversation" (\fields -> ArchivistLayoutStreamsConversation <$> (fields .: "name") <*> (fields .: "tree") <*> (fields .: "path"))

instance ToJSON ArchivistLayoutStreamsConversation where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutStreamsConversationName value))], [("tree", toJSON (archivistLayoutStreamsConversationTree value))], [("path", toJSON (archivistLayoutStreamsConversationPath value))]]))

data ArchivistLayoutStreamsPrincipal = ArchivistLayoutStreamsPrincipal
  { archivistLayoutStreamsPrincipalName :: Text,
    archivistLayoutStreamsPrincipalTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutStreamsPrincipalPath :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreamsPrincipal where parseJSON = withObject "ArchivistLayoutStreamsPrincipal" (\fields -> ArchivistLayoutStreamsPrincipal <$> (fields .: "name") <*> (fields .: "tree") <*> (fields .: "path"))

instance ToJSON ArchivistLayoutStreamsPrincipal where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutStreamsPrincipalName value))], [("tree", toJSON (archivistLayoutStreamsPrincipalTree value))], [("path", toJSON (archivistLayoutStreamsPrincipalPath value))]]))

data ArchivistLayoutStreamsResource = ArchivistLayoutStreamsResource
  { archivistLayoutStreamsResourceName :: Text,
    archivistLayoutStreamsResourceTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutStreamsResourcePath :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreamsResource where parseJSON = withObject "ArchivistLayoutStreamsResource" (\fields -> ArchivistLayoutStreamsResource <$> (fields .: "name") <*> (fields .: "tree") <*> (fields .: "path"))

instance ToJSON ArchivistLayoutStreamsResource where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutStreamsResourceName value))], [("tree", toJSON (archivistLayoutStreamsResourceTree value))], [("path", toJSON (archivistLayoutStreamsResourcePath value))]]))

data ArchivistLayoutStreamsResourceTree = ArchivistLayoutStreamsResourceTreeRoot | ArchivistLayoutStreamsResourceTreeStateHome | ArchivistLayoutStreamsResourceTreeAnchoredTextDir deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreamsResourceTree where parseJSON = \value -> if value == String "root" then pure ArchivistLayoutStreamsResourceTreeRoot else if value == String "stateHome" then pure ArchivistLayoutStreamsResourceTreeStateHome else if value == String "anchoredTextDir" then pure ArchivistLayoutStreamsResourceTreeAnchoredTextDir else fail "unknown enumeration member"

instance ToJSON ArchivistLayoutStreamsResourceTree where
  toJSON ArchivistLayoutStreamsResourceTreeRoot = String "root"
  toJSON ArchivistLayoutStreamsResourceTreeStateHome = String "stateHome"
  toJSON ArchivistLayoutStreamsResourceTreeAnchoredTextDir = String "anchoredTextDir"

archivistLayoutStreamsResourceTreeText :: ArchivistLayoutStreamsResourceTree -> Text
archivistLayoutStreamsResourceTreeText ArchivistLayoutStreamsResourceTreeRoot = "root"
archivistLayoutStreamsResourceTreeText ArchivistLayoutStreamsResourceTreeStateHome = "stateHome"
archivistLayoutStreamsResourceTreeText ArchivistLayoutStreamsResourceTreeAnchoredTextDir = "anchoredTextDir"

data ArchivistLayoutStreamsVocabulary = ArchivistLayoutStreamsVocabulary
  { archivistLayoutStreamsVocabularyName :: Text,
    archivistLayoutStreamsVocabularyTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutStreamsVocabularyPath :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreamsVocabulary where parseJSON = withObject "ArchivistLayoutStreamsVocabulary" (\fields -> ArchivistLayoutStreamsVocabulary <$> (fields .: "name") <*> (fields .: "tree") <*> (fields .: "path"))

instance ToJSON ArchivistLayoutStreamsVocabulary where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutStreamsVocabularyName value))], [("tree", toJSON (archivistLayoutStreamsVocabularyTree value))], [("path", toJSON (archivistLayoutStreamsVocabularyPath value))]]))

data ArchivistLayoutView = ArchivistLayoutView
  { archivistLayoutViewTree :: ArchivistLayoutStreamsResourceTree,
    archivistLayoutViewPath :: Text,
    archivistLayoutViewSchema :: Value
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutView where parseJSON = withObject "ArchivistLayoutView" (\fields -> ArchivistLayoutView <$> (fields .: "tree") <*> (fields .: "path") <*> (fields .: "schema"))

instance ToJSON ArchivistLayoutView where toJSON value = Object (KM.fromList (concat [[("tree", toJSON (archivistLayoutViewTree value))], [("path", toJSON (archivistLayoutViewPath value))], [("schema", toJSON (archivistLayoutViewSchema value))]]))
