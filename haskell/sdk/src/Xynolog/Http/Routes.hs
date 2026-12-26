-- Generated from protocol/specs/src/openapi.json and its paths; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Http.Routes (HttpRoute (..), routeName, routeMethod, routePath, routeStatus, routeMediaType, routeRequestMediaType, routeAuthenticated, routeRequiredHeaders, busEventName) where

import Data.ByteString (ByteString)
import Data.Text (Text)
import Xynolog.Types

data HttpRoute request answer where
  GetHealthAtRoot :: HttpRoute () HealthResponse
  GetProtectedResourceMetadata :: HttpRoute () ProtectedResourceMetadata
  GetHealth :: HttpRoute () HealthResponse
  GetOpenApiDocument :: HttpRoute () GetOpenApiDocumentResponse
  GetResourceRepresentationWithMediaToken :: HttpRoute () ByteString
  GetStatus :: HttpRoute () StatusResponse
  CreateMediaToken :: HttpRoute MediaTokenRequest MediaTokenResponse
  GetCurrentUser :: HttpRoute () UserResponse
  EmitOnBus :: HttpRoute BusEmitRequest BusEmitAccepted
  SubscribeToBus :: HttpRoute BusSubscribeRequest BusStreamMessage
  GetConversation :: HttpRoute () Conversation
  GetConversationRun :: HttpRoute () ConversationRunDetail
  UploadMessage :: HttpRoute MessageUpload CreateResourceResponse
  UploadGivenText :: HttpRoute GivenTextUpload CreateResourceResponse
  UploadResource :: HttpRoute ResourceUpload CreateResourceResponse
  GetResourceRepresentation :: HttpRoute () ByteString
  GetResourceAnchoredText :: HttpRoute () AnchoredTextAnswer
  GetResourceAnnotations :: HttpRoute () GetAnnotationsResponse
  GetResourceJsonLd :: HttpRoute () GetResourceResponse
  UploadRepresentation :: HttpRoute RepresentationUpload AddRepresentationResponse

routeName :: HttpRoute request answer -> Text
routeName GetHealthAtRoot = "GetHealthAtRoot"
routeName GetProtectedResourceMetadata = "GetProtectedResourceMetadata"
routeName GetHealth = "GetHealth"
routeName GetOpenApiDocument = "GetOpenApiDocument"
routeName GetResourceRepresentationWithMediaToken = "GetResourceRepresentationWithMediaToken"
routeName GetStatus = "GetStatus"
routeName CreateMediaToken = "CreateMediaToken"
routeName GetCurrentUser = "GetCurrentUser"
routeName EmitOnBus = "EmitOnBus"
routeName SubscribeToBus = "SubscribeToBus"
routeName GetConversation = "GetConversation"
routeName GetConversationRun = "GetConversationRun"
routeName UploadMessage = "UploadMessage"
routeName UploadGivenText = "UploadGivenText"
routeName UploadResource = "UploadResource"
routeName GetResourceRepresentation = "GetResourceRepresentation"
routeName GetResourceAnchoredText = "GetResourceAnchoredText"
routeName GetResourceAnnotations = "GetResourceAnnotations"
routeName GetResourceJsonLd = "GetResourceJsonLd"
routeName UploadRepresentation = "UploadRepresentation"

routeMethod :: HttpRoute request answer -> ByteString
routeMethod GetHealthAtRoot = "GET"
routeMethod GetProtectedResourceMetadata = "GET"
routeMethod GetHealth = "GET"
routeMethod GetOpenApiDocument = "GET"
routeMethod GetResourceRepresentationWithMediaToken = "GET"
routeMethod GetStatus = "GET"
routeMethod CreateMediaToken = "POST"
routeMethod GetCurrentUser = "GET"
routeMethod EmitOnBus = "POST"
routeMethod SubscribeToBus = "POST"
routeMethod GetConversation = "GET"
routeMethod GetConversationRun = "GET"
routeMethod UploadMessage = "PUT"
routeMethod UploadGivenText = "POST"
routeMethod UploadResource = "POST"
routeMethod GetResourceRepresentation = "GET"
routeMethod GetResourceAnchoredText = "GET"
routeMethod GetResourceAnnotations = "GET"
routeMethod GetResourceJsonLd = "GET"
routeMethod UploadRepresentation = "POST"

routePath :: HttpRoute request answer -> Text
routePath GetHealthAtRoot = "/"
routePath GetProtectedResourceMetadata = "/.well-known/oauth-protected-resource"
routePath GetHealth = "/api/health"
routePath GetOpenApiDocument = "/api/openapi.json"
routePath GetResourceRepresentationWithMediaToken = "/api/resources/{id}"
routePath GetStatus = "/api/status"
routePath CreateMediaToken = "/api/tokens/media"
routePath GetCurrentUser = "/api/users/me"
routePath EmitOnBus = "/bus/emit"
routePath SubscribeToBus = "/bus/subscribe"
routePath GetConversation = "/conversations/{conversationId}"
routePath GetConversationRun = "/conversations/{conversationId}/runs/{runId}"
routePath UploadMessage = "/conversations/{conversationId}/turns/{turnId}"
routePath UploadGivenText = "/given-texts"
routePath UploadResource = "/resources"
routePath GetResourceRepresentation = "/resources/{id}"
routePath GetResourceAnchoredText = "/resources/{id}/anchored-text"
routePath GetResourceAnnotations = "/resources/{id}/annotations"
routePath GetResourceJsonLd = "/resources/{id}/jsonld"
routePath UploadRepresentation = "/resources/{id}/representations"

routeStatus :: HttpRoute request answer -> Int
routeStatus GetHealthAtRoot = 200
routeStatus GetProtectedResourceMetadata = 200
routeStatus GetHealth = 200
routeStatus GetOpenApiDocument = 200
routeStatus GetResourceRepresentationWithMediaToken = 200
routeStatus GetStatus = 200
routeStatus CreateMediaToken = 200
routeStatus GetCurrentUser = 200
routeStatus EmitOnBus = 202
routeStatus SubscribeToBus = 200
routeStatus GetConversation = 200
routeStatus GetConversationRun = 200
routeStatus UploadMessage = 202
routeStatus UploadGivenText = 202
routeStatus UploadResource = 202
routeStatus GetResourceRepresentation = 200
routeStatus GetResourceAnchoredText = 200
routeStatus GetResourceAnnotations = 200
routeStatus GetResourceJsonLd = 200
routeStatus UploadRepresentation = 202

routeMediaType :: HttpRoute request answer -> ByteString
routeMediaType GetHealthAtRoot = "application/json"
routeMediaType GetProtectedResourceMetadata = "application/json"
routeMediaType GetHealth = "application/json"
routeMediaType GetOpenApiDocument = "application/json"
routeMediaType GetResourceRepresentationWithMediaToken = "*/*"
routeMediaType GetStatus = "application/json"
routeMediaType CreateMediaToken = "application/json"
routeMediaType GetCurrentUser = "application/json"
routeMediaType EmitOnBus = "application/json"
routeMediaType SubscribeToBus = "text/event-stream"
routeMediaType GetConversation = "application/json"
routeMediaType GetConversationRun = "application/json"
routeMediaType UploadMessage = "application/json"
routeMediaType UploadGivenText = "application/json"
routeMediaType UploadResource = "application/json"
routeMediaType GetResourceRepresentation = "*/*"
routeMediaType GetResourceAnchoredText = "application/json"
routeMediaType GetResourceAnnotations = "application/json"
routeMediaType GetResourceJsonLd = "application/ld+json"
routeMediaType UploadRepresentation = "application/json"

routeRequestMediaType :: HttpRoute request answer -> Maybe ByteString
routeRequestMediaType GetHealthAtRoot = Nothing
routeRequestMediaType GetProtectedResourceMetadata = Nothing
routeRequestMediaType GetHealth = Nothing
routeRequestMediaType GetOpenApiDocument = Nothing
routeRequestMediaType GetResourceRepresentationWithMediaToken = Nothing
routeRequestMediaType GetStatus = Nothing
routeRequestMediaType CreateMediaToken = Just "application/json"
routeRequestMediaType GetCurrentUser = Nothing
routeRequestMediaType EmitOnBus = Just "application/json"
routeRequestMediaType SubscribeToBus = Just "application/json"
routeRequestMediaType GetConversation = Nothing
routeRequestMediaType GetConversationRun = Nothing
routeRequestMediaType UploadMessage = Just "multipart/form-data"
routeRequestMediaType UploadGivenText = Just "multipart/form-data"
routeRequestMediaType UploadResource = Just "multipart/form-data"
routeRequestMediaType GetResourceRepresentation = Nothing
routeRequestMediaType GetResourceAnchoredText = Nothing
routeRequestMediaType GetResourceAnnotations = Nothing
routeRequestMediaType GetResourceJsonLd = Nothing
routeRequestMediaType UploadRepresentation = Just "multipart/form-data"

routeAuthenticated :: HttpRoute request answer -> Bool
routeAuthenticated GetHealthAtRoot = False
routeAuthenticated GetProtectedResourceMetadata = False
routeAuthenticated GetHealth = False
routeAuthenticated GetOpenApiDocument = False
routeAuthenticated GetResourceRepresentationWithMediaToken = True
routeAuthenticated GetStatus = True
routeAuthenticated CreateMediaToken = True
routeAuthenticated GetCurrentUser = True
routeAuthenticated EmitOnBus = True
routeAuthenticated SubscribeToBus = True
routeAuthenticated GetConversation = True
routeAuthenticated GetConversationRun = True
routeAuthenticated UploadMessage = True
routeAuthenticated UploadGivenText = True
routeAuthenticated UploadResource = True
routeAuthenticated GetResourceRepresentation = True
routeAuthenticated GetResourceAnchoredText = True
routeAuthenticated GetResourceAnnotations = True
routeAuthenticated GetResourceJsonLd = True
routeAuthenticated UploadRepresentation = True

routeRequiredHeaders :: HttpRoute request answer -> [ByteString]
routeRequiredHeaders GetHealthAtRoot = []
routeRequiredHeaders GetProtectedResourceMetadata = []
routeRequiredHeaders GetHealth = []
routeRequiredHeaders GetOpenApiDocument = []
routeRequiredHeaders GetResourceRepresentationWithMediaToken = []
routeRequiredHeaders GetStatus = []
routeRequiredHeaders CreateMediaToken = []
routeRequiredHeaders GetCurrentUser = []
routeRequiredHeaders EmitOnBus = ["Idempotency-Key"]
routeRequiredHeaders SubscribeToBus = []
routeRequiredHeaders GetConversation = []
routeRequiredHeaders GetConversationRun = []
routeRequiredHeaders UploadMessage = []
routeRequiredHeaders UploadGivenText = []
routeRequiredHeaders UploadResource = ["Idempotency-Key"]
routeRequiredHeaders GetResourceRepresentation = []
routeRequiredHeaders GetResourceAnchoredText = []
routeRequiredHeaders GetResourceAnnotations = []
routeRequiredHeaders GetResourceJsonLd = []
routeRequiredHeaders UploadRepresentation = ["Idempotency-Key"]

busEventName :: Text
busEventName = "bus-event"
