-- Generated from protocol/specs/src/archivist/openapi.json and its paths; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Archivist.Routes (ArchivistRoute (..), archivistRouteName, archivistRouteMethod, archivistRoutePath, archivistRouteStatus, archivistRouteMediaType, archivistRouteRequestMediaType, archivistRouteAuthenticated, archivistRouteRequiredHeaders, archivistConnectSeconds, archivistReadSeconds) where

import Data.ByteString (ByteString)
import Data.Text (Text)
import Xynolog.Types

data ArchivistRoute request answer where
  ArchivistGetConversation :: ArchivistRoute () Conversation
  ArchivistGetConversationRun :: ArchivistRoute () ConversationRunDetail
  ArchivistStoreMessage :: ArchivistRoute MessageUpload CreateResourceResponse
  ArchivistListStreams :: ArchivistRoute () ArchivistStreamsResponse
  ArchivistGetConversationEvents :: ArchivistRoute () ArchivistEventsResponse
  ArchivistGetPrincipalEvents :: ArchivistRoute () ArchivistEventsResponse
  ArchivistGetResourceEvents :: ArchivistRoute () ArchivistEventsResponse
  ArchivistGetVocabularyEvents :: ArchivistRoute () ArchivistEventsResponse
  ArchivistStoreGivenText :: ArchivistRoute GivenTextUpload CreateResourceResponse
  ArchivistGetHealth :: ArchivistRoute () ArchivistHealth
  ArchivistStoreResource :: ArchivistRoute ResourceUpload CreateResourceResponse
  ArchivistGetResourceAnnotations :: ArchivistRoute () GetAnnotationsResponse
  ArchivistGetResourceContent :: ArchivistRoute () ByteString
  ArchivistGetResourceContentAsLdJson :: ArchivistRoute () GetResourceResponse
  ArchivistStoreRepresentation :: ArchivistRoute ArchivistStoreRepresentationRequest AddRepresentationResponse

archivistRouteName :: ArchivistRoute request answer -> Text
archivistRouteName ArchivistGetConversation = "GetConversation"
archivistRouteName ArchivistGetConversationRun = "GetConversationRun"
archivistRouteName ArchivistStoreMessage = "StoreMessage"
archivistRouteName ArchivistListStreams = "ListStreams"
archivistRouteName ArchivistGetConversationEvents = "GetConversationEvents"
archivistRouteName ArchivistGetPrincipalEvents = "GetPrincipalEvents"
archivistRouteName ArchivistGetResourceEvents = "GetResourceEvents"
archivistRouteName ArchivistGetVocabularyEvents = "GetVocabularyEvents"
archivistRouteName ArchivistStoreGivenText = "StoreGivenText"
archivistRouteName ArchivistGetHealth = "GetHealth"
archivistRouteName ArchivistStoreResource = "StoreResource"
archivistRouteName ArchivistGetResourceAnnotations = "GetResourceAnnotations"
archivistRouteName ArchivistGetResourceContent = "GetResourceContent"
archivistRouteName ArchivistGetResourceContentAsLdJson = "GetResourceContentAsLdJson"
archivistRouteName ArchivistStoreRepresentation = "StoreRepresentation"

archivistRouteMethod :: ArchivistRoute request answer -> ByteString
archivistRouteMethod ArchivistGetConversation = "GET"
archivistRouteMethod ArchivistGetConversationRun = "GET"
archivistRouteMethod ArchivistStoreMessage = "PUT"
archivistRouteMethod ArchivistListStreams = "GET"
archivistRouteMethod ArchivistGetConversationEvents = "GET"
archivistRouteMethod ArchivistGetPrincipalEvents = "GET"
archivistRouteMethod ArchivistGetResourceEvents = "GET"
archivistRouteMethod ArchivistGetVocabularyEvents = "GET"
archivistRouteMethod ArchivistStoreGivenText = "POST"
archivistRouteMethod ArchivistGetHealth = "GET"
archivistRouteMethod ArchivistStoreResource = "POST"
archivistRouteMethod ArchivistGetResourceAnnotations = "GET"
archivistRouteMethod ArchivistGetResourceContent = "GET"
archivistRouteMethod ArchivistGetResourceContentAsLdJson = "GET"
archivistRouteMethod ArchivistStoreRepresentation = "POST"

archivistRoutePath :: ArchivistRoute request answer -> Text
archivistRoutePath ArchivistGetConversation = "/conversations/{conversationId}"
archivistRoutePath ArchivistGetConversationRun = "/conversations/{conversationId}/runs/{runId}"
archivistRoutePath ArchivistStoreMessage = "/conversations/{conversationId}/turns/{turnId}"
archivistRoutePath ArchivistListStreams = "/events"
archivistRoutePath ArchivistGetConversationEvents = "/events/conversations/{conversationId}"
archivistRoutePath ArchivistGetPrincipalEvents = "/events/principals/{principalDid}"
archivistRoutePath ArchivistGetResourceEvents = "/events/resources/{resourceId}"
archivistRoutePath ArchivistGetVocabularyEvents = "/events/vocabulary"
archivistRoutePath ArchivistStoreGivenText = "/given-texts"
archivistRoutePath ArchivistGetHealth = "/health"
archivistRoutePath ArchivistStoreResource = "/resources"
archivistRoutePath ArchivistGetResourceAnnotations = "/resources/{id}/annotations"
archivistRoutePath ArchivistGetResourceContent = "/resources/{id}/content"
archivistRoutePath ArchivistGetResourceContentAsLdJson = "/resources/{id}/content"
archivistRoutePath ArchivistStoreRepresentation = "/resources/{id}/representations"

archivistRouteStatus :: ArchivistRoute request answer -> Int
archivistRouteStatus ArchivistGetConversation = 200
archivistRouteStatus ArchivistGetConversationRun = 200
archivistRouteStatus ArchivistStoreMessage = 200
archivistRouteStatus ArchivistListStreams = 200
archivistRouteStatus ArchivistGetConversationEvents = 200
archivistRouteStatus ArchivistGetPrincipalEvents = 200
archivistRouteStatus ArchivistGetResourceEvents = 200
archivistRouteStatus ArchivistGetVocabularyEvents = 200
archivistRouteStatus ArchivistStoreGivenText = 200
archivistRouteStatus ArchivistGetHealth = 200
archivistRouteStatus ArchivistStoreResource = 200
archivistRouteStatus ArchivistGetResourceAnnotations = 200
archivistRouteStatus ArchivistGetResourceContent = 200
archivistRouteStatus ArchivistGetResourceContentAsLdJson = 200
archivistRouteStatus ArchivistStoreRepresentation = 200

archivistRouteMediaType :: ArchivistRoute request answer -> Maybe ByteString
archivistRouteMediaType ArchivistGetConversation = Just "application/json"
archivistRouteMediaType ArchivistGetConversationRun = Just "application/json"
archivistRouteMediaType ArchivistStoreMessage = Just "application/json"
archivistRouteMediaType ArchivistListStreams = Just "application/json"
archivistRouteMediaType ArchivistGetConversationEvents = Just "application/json"
archivistRouteMediaType ArchivistGetPrincipalEvents = Just "application/json"
archivistRouteMediaType ArchivistGetResourceEvents = Just "application/json"
archivistRouteMediaType ArchivistGetVocabularyEvents = Just "application/json"
archivistRouteMediaType ArchivistStoreGivenText = Just "application/json"
archivistRouteMediaType ArchivistGetHealth = Just "application/json"
archivistRouteMediaType ArchivistStoreResource = Just "application/json"
archivistRouteMediaType ArchivistGetResourceAnnotations = Just "application/json"
archivistRouteMediaType ArchivistGetResourceContent = Just "*/*"
archivistRouteMediaType ArchivistGetResourceContentAsLdJson = Just "application/ld+json"
archivistRouteMediaType ArchivistStoreRepresentation = Just "application/json"

archivistRouteRequestMediaType :: ArchivistRoute request answer -> Maybe ByteString
archivistRouteRequestMediaType ArchivistGetConversation = Nothing
archivistRouteRequestMediaType ArchivistGetConversationRun = Nothing
archivistRouteRequestMediaType ArchivistStoreMessage = Just "multipart/form-data"
archivistRouteRequestMediaType ArchivistListStreams = Nothing
archivistRouteRequestMediaType ArchivistGetConversationEvents = Nothing
archivistRouteRequestMediaType ArchivistGetPrincipalEvents = Nothing
archivistRouteRequestMediaType ArchivistGetResourceEvents = Nothing
archivistRouteRequestMediaType ArchivistGetVocabularyEvents = Nothing
archivistRouteRequestMediaType ArchivistStoreGivenText = Just "multipart/form-data"
archivistRouteRequestMediaType ArchivistGetHealth = Nothing
archivistRouteRequestMediaType ArchivistStoreResource = Just "multipart/form-data"
archivistRouteRequestMediaType ArchivistGetResourceAnnotations = Nothing
archivistRouteRequestMediaType ArchivistGetResourceContent = Nothing
archivistRouteRequestMediaType ArchivistGetResourceContentAsLdJson = Nothing
archivistRouteRequestMediaType ArchivistStoreRepresentation = Just "multipart/form-data"

archivistRouteAuthenticated :: ArchivistRoute request answer -> Bool
archivistRouteAuthenticated ArchivistGetConversation = True
archivistRouteAuthenticated ArchivistGetConversationRun = True
archivistRouteAuthenticated ArchivistStoreMessage = True
archivistRouteAuthenticated ArchivistListStreams = True
archivistRouteAuthenticated ArchivistGetConversationEvents = True
archivistRouteAuthenticated ArchivistGetPrincipalEvents = True
archivistRouteAuthenticated ArchivistGetResourceEvents = True
archivistRouteAuthenticated ArchivistGetVocabularyEvents = True
archivistRouteAuthenticated ArchivistStoreGivenText = True
archivistRouteAuthenticated ArchivistGetHealth = False
archivistRouteAuthenticated ArchivistStoreResource = True
archivistRouteAuthenticated ArchivistGetResourceAnnotations = True
archivistRouteAuthenticated ArchivistGetResourceContent = True
archivistRouteAuthenticated ArchivistGetResourceContentAsLdJson = True
archivistRouteAuthenticated ArchivistStoreRepresentation = True

archivistRouteRequiredHeaders :: ArchivistRoute request answer -> [ByteString]
archivistRouteRequiredHeaders ArchivistGetConversation = []
archivistRouteRequiredHeaders ArchivistGetConversationRun = []
archivistRouteRequiredHeaders ArchivistStoreMessage = ["Xynolog-Principal"]
archivistRouteRequiredHeaders ArchivistListStreams = []
archivistRouteRequiredHeaders ArchivistGetConversationEvents = []
archivistRouteRequiredHeaders ArchivistGetPrincipalEvents = []
archivistRouteRequiredHeaders ArchivistGetResourceEvents = []
archivistRouteRequiredHeaders ArchivistGetVocabularyEvents = []
archivistRouteRequiredHeaders ArchivistStoreGivenText = ["Xynolog-Principal"]
archivistRouteRequiredHeaders ArchivistGetHealth = []
archivistRouteRequiredHeaders ArchivistStoreResource = ["Xynolog-Principal", "Idempotency-Key"]
archivistRouteRequiredHeaders ArchivistGetResourceAnnotations = []
archivistRouteRequiredHeaders ArchivistGetResourceContent = []
archivistRouteRequiredHeaders ArchivistGetResourceContentAsLdJson = []
archivistRouteRequiredHeaders ArchivistStoreRepresentation = ["Xynolog-Principal", "Idempotency-Key"]

-- | \`connectSeconds\`: How long the Archivist is given to take a connection.
archivistConnectSeconds :: Integer
archivistConnectSeconds = 5

-- | \`readSeconds\`: How long the Archivist is given for each part of an answer: for the answer to begin once its request is sent whole, and for each next part. No bound is put on a whole answer.
archivistReadSeconds :: Integer
archivistReadSeconds = 20
