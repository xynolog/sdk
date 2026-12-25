{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Yield (YieldNamespace, newYield, resource, representation, delegate, cloneToken, fromToken, createFromToken, clone) where

import Data.Maybe (fromMaybe)
import Data.Text.Encoding (encodeUtf8)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Content qualified as Content
import Xynolog.Internal.DelegatedVerbs qualified as Verb
import Xynolog.Internal.Delegation qualified as Delegation
import Xynolog.Internal.Generated.Namespaces (YieldNamespaceClone, YieldNamespaceCloneToken, YieldNamespaceCreateFromToken, YieldNamespaceDelegate, YieldNamespaceFromToken, YieldNamespaceRepresentation, YieldNamespaceResource)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Internal.Running qualified as Running
import Xynolog.Internal.Transport qualified as LocalBus
import Xynolog.MediaTypes qualified as Media
import Xynolog.Resources qualified as Resources
import Xynolog.Types

data YieldNamespace = YieldNamespace Bus.Bus LocalBus.EventBus Content.ContentTransport Delegation.Follower

newYield :: Bus.Bus -> LocalBus.EventBus -> Content.ContentTransport -> Delegation.Follower -> YieldNamespace
newYield = YieldNamespace

resource :: YieldNamespace -> YieldNamespaceResource
resource (YieldNamespace _ _ content follower) upload = Running.newRunning (Delegation.run follower . Content.putBinary content upload)

representation :: YieldNamespace -> YieldNamespaceRepresentation
representation (YieldNamespace _ _ content follower) identity upload = Running.newRunning (Delegation.run follower . Content.putRepresentation content identity upload)

delegate :: YieldNamespace -> YieldNamespaceDelegate
delegate (YieldNamespace _ _ _ follower) params stall =
  Delegation.follow
    follower
    (JobCreateCommandYieldJobCreateCommand (YieldJobCreateCommand {yieldJobCreateCommandRoles = Nothing, yieldJobCreateCommandUserId = Nothing, yieldJobCreateCommandJobType = YieldJobCreateCommandJobTypeYield, yieldJobCreateCommandParams = params}))
    Verb.yield
    (Just (fromInteger (fromMaybe (Delegation.deriveStallDeadlineMs (generationJobParamsMaxTokens params)) stall)))

cloneToken :: YieldNamespace -> YieldNamespaceCloneToken
cloneToken (YieldNamespace wire _ _ _) identity =
  cloneResourceWithTokenResponseBusEnvelopeResponse
    <$> Bus.request wire YieldCloneTokenRequestedOperation (YieldCloneTokenRequest identity) Nothing

fromToken :: YieldNamespace -> YieldNamespaceFromToken
fromToken (YieldNamespace wire _ _ _) token =
  getResourceByTokenResponseSourceResource . getResourceByTokenResponseBusEnvelopeResponse
    <$> Bus.request wire YieldCloneResourceRequestedOperation (YieldCloneResourceRequest token) Nothing

createFromToken :: YieldNamespace -> YieldNamespaceCreateFromToken
createFromToken namespace@(YieldNamespace _ _ content follower) (CreateFromTokenOptions {createFromTokenOptionsArchiveOriginal = archiveOriginal, createFromTokenOptionsContent = text, createFromTokenOptionsInstrument = instrument, createFromTokenOptionsName = name, createFromTokenOptionsToken = token}) = Delegation.run follower $ do
  source <- fromToken namespace token
  let format = Media.cloneFormat (Resources.getPrimaryMediaType source)
  file <- either (ioError . userError . show) pure (Media.storageFileName name format)
  Content.putBinary
    content
    PutBinaryRequest
      { putBinaryRequestName = name,
        putBinaryRequestFile = Content.byteSourceOf (encodeUtf8 text),
        putBinaryRequestFormat = format,
        putBinaryRequestStorageUri = "file://" <> file,
        putBinaryRequestLanguage = Nothing,
        putBinaryRequestRepresentations = Nothing,
        putBinaryRequestEntityTypes = Nothing,
        putBinaryRequestSourceAnnotationId = Nothing,
        putBinaryRequestSourceResourceId = Nothing,
        putBinaryRequestGenerationPrompt = Nothing,
        putBinaryRequestOriginatedFrom = Nothing,
        putBinaryRequestInstrument = instrument,
        putBinaryRequestJobId = Nothing,
        putBinaryRequestIsDraft = Nothing,
        putBinaryRequestCloneToken = Just token,
        putBinaryRequestArchiveOriginal = archiveOriginal
      }
    (const (pure ()))

clone :: YieldNamespace -> YieldNamespaceClone
clone (YieldNamespace _ local _ _) = Local.signal local YieldClone EmptyBusPayload NoScope
