-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.KnowledgeBaseFile (KnowledgeBaseFile (..), KnowledgeBaseFileChange (..), knowledgeBaseFileChangeText, KnowledgeBaseFileEncoding (..), knowledgeBaseFileEncodingText, KnowledgeBaseFileShardedBy (..), knowledgeBaseFileShardedByText, KnowledgeBaseFileWrittenBy (..), knowledgeBaseFileWrittenByText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data KnowledgeBaseFile = KnowledgeBaseFile
  { knowledgeBaseFileWhat :: Text,
    knowledgeBaseFilePath :: Text,
    knowledgeBaseFileShardedBy :: Maybe KnowledgeBaseFileShardedBy,
    knowledgeBaseFileEncoding :: KnowledgeBaseFileEncoding,
    knowledgeBaseFileSchema :: Maybe Value,
    knowledgeBaseFileWrittenBy :: KnowledgeBaseFileWrittenBy,
    knowledgeBaseFileChange :: KnowledgeBaseFileChange,
    knowledgeBaseFileRequired :: Bool
  }
  deriving (Eq, Show)

instance FromJSON KnowledgeBaseFile where parseJSON = checked "KnowledgeBaseFile" $ withObject "KnowledgeBaseFile" (\fields -> KnowledgeBaseFile <$> (fields .: "what") <*> (fields .: "path") <*> optional fields "shardedBy" <*> (fields .: "encoding") <*> optional fields "schema" <*> (fields .: "writtenBy") <*> (fields .: "change") <*> (fields .: "required"))

instance ToJSON KnowledgeBaseFile where toJSON value = Object (KM.fromList (concat [[("what", toJSON (knowledgeBaseFileWhat value))], [("path", toJSON (knowledgeBaseFilePath value))], optionalPair "shardedBy" (knowledgeBaseFileShardedBy value), [("encoding", toJSON (knowledgeBaseFileEncoding value))], optionalPair "schema" (knowledgeBaseFileSchema value), [("writtenBy", toJSON (knowledgeBaseFileWrittenBy value))], [("change", toJSON (knowledgeBaseFileChange value))], [("required", toJSON (knowledgeBaseFileRequired value))]]))

instance Held KnowledgeBaseFile where heldAs _ = Component "KnowledgeBaseFile"

data KnowledgeBaseFileChange = KnowledgeBaseFileChangeAppended | KnowledgeBaseFileChangeWrittenOver | KnowledgeBaseFileChangeNever deriving (Eq, Show)

instance FromJSON KnowledgeBaseFileChange where parseJSON = \value -> if value == String "appended" then pure KnowledgeBaseFileChangeAppended else if value == String "writtenOver" then pure KnowledgeBaseFileChangeWrittenOver else if value == String "never" then pure KnowledgeBaseFileChangeNever else fail "unknown enumeration member"

instance ToJSON KnowledgeBaseFileChange where
  toJSON KnowledgeBaseFileChangeAppended = String "appended"
  toJSON KnowledgeBaseFileChangeWrittenOver = String "writtenOver"
  toJSON KnowledgeBaseFileChangeNever = String "never"

knowledgeBaseFileChangeText :: KnowledgeBaseFileChange -> Text
knowledgeBaseFileChangeText KnowledgeBaseFileChangeAppended = "appended"
knowledgeBaseFileChangeText KnowledgeBaseFileChangeWrittenOver = "writtenOver"
knowledgeBaseFileChangeText KnowledgeBaseFileChangeNever = "never"

data KnowledgeBaseFileEncoding = KnowledgeBaseFileEncodingYaml | KnowledgeBaseFileEncodingJson | KnowledgeBaseFileEncodingJsonLines | KnowledgeBaseFileEncodingText | KnowledgeBaseFileEncodingBytes deriving (Eq, Show)

instance FromJSON KnowledgeBaseFileEncoding where parseJSON = \value -> if value == String "yaml" then pure KnowledgeBaseFileEncodingYaml else if value == String "json" then pure KnowledgeBaseFileEncodingJson else if value == String "jsonLines" then pure KnowledgeBaseFileEncodingJsonLines else if value == String "text" then pure KnowledgeBaseFileEncodingText else if value == String "bytes" then pure KnowledgeBaseFileEncodingBytes else fail "unknown enumeration member"

instance ToJSON KnowledgeBaseFileEncoding where
  toJSON KnowledgeBaseFileEncodingYaml = String "yaml"
  toJSON KnowledgeBaseFileEncodingJson = String "json"
  toJSON KnowledgeBaseFileEncodingJsonLines = String "jsonLines"
  toJSON KnowledgeBaseFileEncodingText = String "text"
  toJSON KnowledgeBaseFileEncodingBytes = String "bytes"

knowledgeBaseFileEncodingText :: KnowledgeBaseFileEncoding -> Text
knowledgeBaseFileEncodingText KnowledgeBaseFileEncodingYaml = "yaml"
knowledgeBaseFileEncodingText KnowledgeBaseFileEncodingJson = "json"
knowledgeBaseFileEncodingText KnowledgeBaseFileEncodingJsonLines = "jsonLines"
knowledgeBaseFileEncodingText KnowledgeBaseFileEncodingText = "text"
knowledgeBaseFileEncodingText KnowledgeBaseFileEncodingBytes = "bytes"

data KnowledgeBaseFileShardedBy = KnowledgeBaseFileShardedByResourceId | KnowledgeBaseFileShardedByConversationId | KnowledgeBaseFileShardedByPrincipalDid deriving (Eq, Show)

instance FromJSON KnowledgeBaseFileShardedBy where parseJSON = \value -> if value == String "resourceId" then pure KnowledgeBaseFileShardedByResourceId else if value == String "conversationId" then pure KnowledgeBaseFileShardedByConversationId else if value == String "principalDid" then pure KnowledgeBaseFileShardedByPrincipalDid else fail "unknown enumeration member"

instance ToJSON KnowledgeBaseFileShardedBy where
  toJSON KnowledgeBaseFileShardedByResourceId = String "resourceId"
  toJSON KnowledgeBaseFileShardedByConversationId = String "conversationId"
  toJSON KnowledgeBaseFileShardedByPrincipalDid = String "principalDid"

knowledgeBaseFileShardedByText :: KnowledgeBaseFileShardedBy -> Text
knowledgeBaseFileShardedByText KnowledgeBaseFileShardedByResourceId = "resourceId"
knowledgeBaseFileShardedByText KnowledgeBaseFileShardedByConversationId = "conversationId"
knowledgeBaseFileShardedByText KnowledgeBaseFileShardedByPrincipalDid = "principalDid"

data KnowledgeBaseFileWrittenBy = KnowledgeBaseFileWrittenByArchivist | KnowledgeBaseFileWrittenByPerson deriving (Eq, Show)

instance FromJSON KnowledgeBaseFileWrittenBy where parseJSON = \value -> if value == String "archivist" then pure KnowledgeBaseFileWrittenByArchivist else if value == String "person" then pure KnowledgeBaseFileWrittenByPerson else fail "unknown enumeration member"

instance ToJSON KnowledgeBaseFileWrittenBy where
  toJSON KnowledgeBaseFileWrittenByArchivist = String "archivist"
  toJSON KnowledgeBaseFileWrittenByPerson = String "person"

knowledgeBaseFileWrittenByText :: KnowledgeBaseFileWrittenBy -> Text
knowledgeBaseFileWrittenByText KnowledgeBaseFileWrittenByArchivist = "archivist"
knowledgeBaseFileWrittenByText KnowledgeBaseFileWrittenByPerson = "person"
