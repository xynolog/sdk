-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ArchivistLayout (ArchivistLayout (..), ArchivistLayoutEventFile (..), ArchivistLayoutFiles (..), ArchivistLayoutStreams (..), ArchivistLayoutStreamsConversation (..), ArchivistLayoutStreamsPrincipal (..), ArchivistLayoutStreamsResource (..), ArchivistLayoutStreamsVocabulary (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.KnowledgeBaseFile
import Xynolog.Internal.Generated.Models.PathHole

data ArchivistLayout = ArchivistLayout
  { archivistLayoutComment :: Text,
    archivistLayoutFolder :: Text,
    archivistLayoutFiles :: ArchivistLayoutFiles,
    archivistLayoutHoles :: [PathHole],
    archivistLayoutStackDirectory :: Text,
    archivistLayoutStreams :: ArchivistLayoutStreams,
    archivistLayoutEventFile :: ArchivistLayoutEventFile
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayout where parseJSON = withObject "ArchivistLayout" (\fields -> ArchivistLayout <$> (fields .: "$comment") <*> (fields .: "folder") <*> (fields .: "files") <*> (fields .: "holes") <*> (fields .: "stackDirectory") <*> (fields .: "streams") <*> (fields .: "eventFile"))

instance ToJSON ArchivistLayout where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (archivistLayoutComment value))], [("folder", toJSON (archivistLayoutFolder value))], [("files", toJSON (archivistLayoutFiles value))], [("holes", toJSON (archivistLayoutHoles value))], [("stackDirectory", toJSON (archivistLayoutStackDirectory value))], [("streams", toJSON (archivistLayoutStreams value))], [("eventFile", toJSON (archivistLayoutEventFile value))]]))

data ArchivistLayoutEventFile = ArchivistLayoutEventFile
  { archivistLayoutEventFileName :: Text,
    archivistLayoutEventFileDigits :: Integer,
    archivistLayoutEventFileFirst :: Integer,
    archivistLayoutEventFileMaxEvents :: Integer
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutEventFile where parseJSON = withObject "ArchivistLayoutEventFile" (\fields -> ArchivistLayoutEventFile <$> (fields .: "name") <*> (fields .: "digits") <*> (fields .: "first") <*> (fields .: "maxEvents"))

instance ToJSON ArchivistLayoutEventFile where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutEventFileName value))], [("digits", toJSON (archivistLayoutEventFileDigits value))], [("first", toJSON (archivistLayoutEventFileFirst value))], [("maxEvents", toJSON (archivistLayoutEventFileMaxEvents value))]]))

data ArchivistLayoutFiles = ArchivistLayoutFiles
  { archivistLayoutFilesProjectFile :: KnowledgeBaseFile,
    archivistLayoutFilesKnowledgeBase :: KnowledgeBaseFile,
    archivistLayoutFilesKnowledgeIndex :: KnowledgeBaseFile,
    archivistLayoutFilesInference :: KnowledgeBaseFile,
    archivistLayoutFilesResourceEvents :: KnowledgeBaseFile,
    archivistLayoutFilesVocabularyEvents :: KnowledgeBaseFile,
    archivistLayoutFilesPrincipalEvents :: KnowledgeBaseFile,
    archivistLayoutFilesConversationEvents :: KnowledgeBaseFile,
    archivistLayoutFilesMessage :: KnowledgeBaseFile,
    archivistLayoutFilesGivenText :: KnowledgeBaseFile,
    archivistLayoutFilesAnchoredText :: KnowledgeBaseFile
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutFiles where parseJSON = withObject "ArchivistLayoutFiles" (\fields -> ArchivistLayoutFiles <$> (fields .: "projectFile") <*> (fields .: "knowledgeBase") <*> (fields .: "knowledgeIndex") <*> (fields .: "inference") <*> (fields .: "resourceEvents") <*> (fields .: "vocabularyEvents") <*> (fields .: "principalEvents") <*> (fields .: "conversationEvents") <*> (fields .: "message") <*> (fields .: "givenText") <*> (fields .: "anchoredText"))

instance ToJSON ArchivistLayoutFiles where toJSON value = Object (KM.fromList (concat [[("projectFile", toJSON (archivistLayoutFilesProjectFile value))], [("knowledgeBase", toJSON (archivistLayoutFilesKnowledgeBase value))], [("knowledgeIndex", toJSON (archivistLayoutFilesKnowledgeIndex value))], [("inference", toJSON (archivistLayoutFilesInference value))], [("resourceEvents", toJSON (archivistLayoutFilesResourceEvents value))], [("vocabularyEvents", toJSON (archivistLayoutFilesVocabularyEvents value))], [("principalEvents", toJSON (archivistLayoutFilesPrincipalEvents value))], [("conversationEvents", toJSON (archivistLayoutFilesConversationEvents value))], [("message", toJSON (archivistLayoutFilesMessage value))], [("givenText", toJSON (archivistLayoutFilesGivenText value))], [("anchoredText", toJSON (archivistLayoutFilesAnchoredText value))]]))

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
    archivistLayoutStreamsConversationDirectory :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreamsConversation where parseJSON = withObject "ArchivistLayoutStreamsConversation" (\fields -> ArchivistLayoutStreamsConversation <$> (fields .: "name") <*> (fields .: "directory"))

instance ToJSON ArchivistLayoutStreamsConversation where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutStreamsConversationName value))], [("directory", toJSON (archivistLayoutStreamsConversationDirectory value))]]))

data ArchivistLayoutStreamsPrincipal = ArchivistLayoutStreamsPrincipal
  { archivistLayoutStreamsPrincipalName :: Text,
    archivistLayoutStreamsPrincipalDirectory :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreamsPrincipal where parseJSON = withObject "ArchivistLayoutStreamsPrincipal" (\fields -> ArchivistLayoutStreamsPrincipal <$> (fields .: "name") <*> (fields .: "directory"))

instance ToJSON ArchivistLayoutStreamsPrincipal where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutStreamsPrincipalName value))], [("directory", toJSON (archivistLayoutStreamsPrincipalDirectory value))]]))

data ArchivistLayoutStreamsResource = ArchivistLayoutStreamsResource
  { archivistLayoutStreamsResourceName :: Text,
    archivistLayoutStreamsResourceDirectory :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreamsResource where parseJSON = withObject "ArchivistLayoutStreamsResource" (\fields -> ArchivistLayoutStreamsResource <$> (fields .: "name") <*> (fields .: "directory"))

instance ToJSON ArchivistLayoutStreamsResource where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutStreamsResourceName value))], [("directory", toJSON (archivistLayoutStreamsResourceDirectory value))]]))

data ArchivistLayoutStreamsVocabulary = ArchivistLayoutStreamsVocabulary
  { archivistLayoutStreamsVocabularyName :: Text,
    archivistLayoutStreamsVocabularyDirectory :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistLayoutStreamsVocabulary where parseJSON = withObject "ArchivistLayoutStreamsVocabulary" (\fields -> ArchivistLayoutStreamsVocabulary <$> (fields .: "name") <*> (fields .: "directory"))

instance ToJSON ArchivistLayoutStreamsVocabulary where toJSON value = Object (KM.fromList (concat [[("name", toJSON (archivistLayoutStreamsVocabularyName value))], [("directory", toJSON (archivistLayoutStreamsVocabularyDirectory value))]]))
