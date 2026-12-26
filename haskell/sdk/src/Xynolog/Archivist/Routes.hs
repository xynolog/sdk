-- Generated from protocol/specs/src/archivist/openapi.json and its paths; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Archivist.Routes (ArchivistRoute (..), archivistRouteName, archivistRouteMethod, archivistRoutePath, archivistRouteStatus, archivistRouteMediaType, archivistRouteRequestMediaType, archivistRouteAuthenticated, archivistRouteRequiredHeaders, archivistConnectSeconds, archivistReadSeconds) where

import Data.ByteString (ByteString)
import Data.Text (Text)
import Xynolog.Types

data ArchivistRoute request answer where
  ArchivistListAnchoredTextEntries :: ArchivistRoute () AnchoredTextEntries
  ArchivistPutAnchoredTextStamp :: ArchivistRoute AnchoredTextStamp ()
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
  ArchivistGetResourceAnchoredText :: ArchivistRoute () AnchoredTextAnswer
  ArchivistPutResourceAnchoredText :: ArchivistRoute AnchoredTextWrite ()
  ArchivistGetStoredResourceAnchoredText :: ArchivistRoute () AnchoredTextEntry
  ArchivistGetResourceAnnotations :: ArchivistRoute () GetAnnotationsResponse
  ArchivistGetResourceContent :: ArchivistRoute () ByteString
  ArchivistGetResourceJsonLd :: ArchivistRoute () GetResourceResponse
  ArchivistStoreRepresentation :: ArchivistRoute RepresentationUpload AddRepresentationResponse

archivistRouteName :: ArchivistRoute request answer -> Text
archivistRouteName ArchivistListAnchoredTextEntries = "ListAnchoredTextEntries"
archivistRouteName ArchivistPutAnchoredTextStamp = "PutAnchoredTextStamp"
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
archivistRouteName ArchivistGetResourceAnchoredText = "GetResourceAnchoredText"
archivistRouteName ArchivistPutResourceAnchoredText = "PutResourceAnchoredText"
archivistRouteName ArchivistGetStoredResourceAnchoredText = "GetStoredResourceAnchoredText"
archivistRouteName ArchivistGetResourceAnnotations = "GetResourceAnnotations"
archivistRouteName ArchivistGetResourceContent = "GetResourceContent"
archivistRouteName ArchivistGetResourceJsonLd = "GetResourceJsonLd"
archivistRouteName ArchivistStoreRepresentation = "StoreRepresentation"

archivistRouteMethod :: ArchivistRoute request answer -> ByteString
archivistRouteMethod ArchivistListAnchoredTextEntries = "GET"
archivistRouteMethod ArchivistPutAnchoredTextStamp = "PUT"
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
archivistRouteMethod ArchivistGetResourceAnchoredText = "GET"
archivistRouteMethod ArchivistPutResourceAnchoredText = "PUT"
archivistRouteMethod ArchivistGetStoredResourceAnchoredText = "GET"
archivistRouteMethod ArchivistGetResourceAnnotations = "GET"
archivistRouteMethod ArchivistGetResourceContent = "GET"
archivistRouteMethod ArchivistGetResourceJsonLd = "GET"
archivistRouteMethod ArchivistStoreRepresentation = "POST"

archivistRoutePath :: ArchivistRoute request answer -> Text
archivistRoutePath ArchivistListAnchoredTextEntries = "/anchored-text/entries"
archivistRoutePath ArchivistPutAnchoredTextStamp = "/anchored-text/stamp"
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
archivistRoutePath ArchivistGetResourceAnchoredText = "/resources/{id}/anchored-text"
archivistRoutePath ArchivistPutResourceAnchoredText = "/resources/{id}/anchored-text"
archivistRoutePath ArchivistGetStoredResourceAnchoredText = "/resources/{id}/anchored-text/stored"
archivistRoutePath ArchivistGetResourceAnnotations = "/resources/{id}/annotations"
archivistRoutePath ArchivistGetResourceContent = "/resources/{id}/content"
archivistRoutePath ArchivistGetResourceJsonLd = "/resources/{id}/jsonld"
archivistRoutePath ArchivistStoreRepresentation = "/resources/{id}/representations"

archivistRouteStatus :: ArchivistRoute request answer -> Int
archivistRouteStatus ArchivistListAnchoredTextEntries = 200
archivistRouteStatus ArchivistPutAnchoredTextStamp = 204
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
archivistRouteStatus ArchivistGetResourceAnchoredText = 200
archivistRouteStatus ArchivistPutResourceAnchoredText = 204
archivistRouteStatus ArchivistGetStoredResourceAnchoredText = 200
archivistRouteStatus ArchivistGetResourceAnnotations = 200
archivistRouteStatus ArchivistGetResourceContent = 200
archivistRouteStatus ArchivistGetResourceJsonLd = 200
archivistRouteStatus ArchivistStoreRepresentation = 200

archivistRouteMediaType :: ArchivistRoute request answer -> Maybe ByteString
archivistRouteMediaType ArchivistListAnchoredTextEntries = Just "application/json"
archivistRouteMediaType ArchivistPutAnchoredTextStamp = Nothing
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
archivistRouteMediaType ArchivistGetResourceAnchoredText = Just "application/json"
archivistRouteMediaType ArchivistPutResourceAnchoredText = Nothing
archivistRouteMediaType ArchivistGetStoredResourceAnchoredText = Just "application/json"
archivistRouteMediaType ArchivistGetResourceAnnotations = Just "application/json"
archivistRouteMediaType ArchivistGetResourceContent = Just "*/*"
archivistRouteMediaType ArchivistGetResourceJsonLd = Just "application/ld+json"
archivistRouteMediaType ArchivistStoreRepresentation = Just "application/json"

archivistRouteRequestMediaType :: ArchivistRoute request answer -> Maybe ByteString
archivistRouteRequestMediaType ArchivistListAnchoredTextEntries = Nothing
archivistRouteRequestMediaType ArchivistPutAnchoredTextStamp = Just "application/json"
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
archivistRouteRequestMediaType ArchivistGetResourceAnchoredText = Nothing
archivistRouteRequestMediaType ArchivistPutResourceAnchoredText = Just "application/json"
archivistRouteRequestMediaType ArchivistGetStoredResourceAnchoredText = Nothing
archivistRouteRequestMediaType ArchivistGetResourceAnnotations = Nothing
archivistRouteRequestMediaType ArchivistGetResourceContent = Nothing
archivistRouteRequestMediaType ArchivistGetResourceJsonLd = Nothing
archivistRouteRequestMediaType ArchivistStoreRepresentation = Just "multipart/form-data"

archivistRouteAuthenticated :: ArchivistRoute request answer -> Bool
archivistRouteAuthenticated ArchivistListAnchoredTextEntries = True
archivistRouteAuthenticated ArchivistPutAnchoredTextStamp = True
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
archivistRouteAuthenticated ArchivistGetResourceAnchoredText = True
archivistRouteAuthenticated ArchivistPutResourceAnchoredText = True
archivistRouteAuthenticated ArchivistGetStoredResourceAnchoredText = True
archivistRouteAuthenticated ArchivistGetResourceAnnotations = True
archivistRouteAuthenticated ArchivistGetResourceContent = True
archivistRouteAuthenticated ArchivistGetResourceJsonLd = True
archivistRouteAuthenticated ArchivistStoreRepresentation = True

archivistRouteRequiredHeaders :: ArchivistRoute request answer -> [ByteString]
archivistRouteRequiredHeaders ArchivistListAnchoredTextEntries = []
archivistRouteRequiredHeaders ArchivistPutAnchoredTextStamp = []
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
archivistRouteRequiredHeaders ArchivistGetResourceAnchoredText = []
archivistRouteRequiredHeaders ArchivistPutResourceAnchoredText = []
archivistRouteRequiredHeaders ArchivistGetStoredResourceAnchoredText = []
archivistRouteRequiredHeaders ArchivistGetResourceAnnotations = []
archivistRouteRequiredHeaders ArchivistGetResourceContent = []
archivistRouteRequiredHeaders ArchivistGetResourceJsonLd = []
archivistRouteRequiredHeaders ArchivistStoreRepresentation = ["Xynolog-Principal", "Idempotency-Key"]

-- | \`connectSeconds\`: How long the Archivist is given to take a connection.
archivistConnectSeconds :: Integer
archivistConnectSeconds = 5

-- | \`readSeconds\`: How long the Archivist is given for each part of an answer: for the answer to begin once its request is sent whole, and for each next part. No bound is put on a whole answer.
archivistReadSeconds :: Integer
archivistReadSeconds = 20
