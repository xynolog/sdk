{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Yield (YieldNamespace, newYield, resource, representation, anchoredText, message, turn, givenText, delegate, delegateAnchoredText, cloneToken, fromToken, createFromToken, clone) where

import Control.Monad (void)
import Data.Text.Encoding (encodeUtf8)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Content qualified as Content
import Xynolog.Internal.Delegation qualified as Delegation
import Xynolog.Internal.Generated.Namespaces (YieldNamespaceAnchoredText, YieldNamespaceClone, YieldNamespaceCloneToken, YieldNamespaceCreateFromToken, YieldNamespaceDelegate, YieldNamespaceDelegateAnchoredText, YieldNamespaceFromToken, YieldNamespaceGivenText, YieldNamespaceMessage, YieldNamespaceRepresentation, YieldNamespaceResource, YieldNamespaceTurn)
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

-- | A resource's anchored text, as one of its files. The upload says which
-- content it was read from, and which anchored text it replaces.
anchoredText :: YieldNamespace -> YieldNamespaceAnchoredText
anchoredText (YieldNamespace _ _ content follower) identity upload = Running.newRunning (Delegation.run follower . Content.putAnchoredText content identity upload)

-- | A message becomes a resource, and is added to its conversation as a turn.
-- The conversation's first turn begins it.
message :: YieldNamespace -> YieldNamespaceMessage
message (YieldNamespace _ _ content follower) conversation identity upload = Running.newRunning (Delegation.run follower . Content.putMessage content conversation identity upload)

-- | A turn whose message is a resource already there.
turn :: YieldNamespace -> YieldNamespaceTurn
turn (YieldNamespace wire _ _ _) conversation identity said prior run instrument =
  void (Bus.request wire YieldAddTurnOperation (YieldAddTurnCommand {yieldAddTurnCommandUserId = Nothing, yieldAddTurnCommandInstrument = instrument, yieldAddTurnCommandConversationId = conversation, yieldAddTurnCommandPriorTurnId = prior, yieldAddTurnCommandResourceId = said, yieldAddTurnCommandRunId = run, yieldAddTurnCommandTurnId = identity}) Nothing)

-- | A text a model is given becomes a resource. The same text is one resource,
-- however often it is given.
givenText :: YieldNamespace -> YieldNamespaceGivenText
givenText (YieldNamespace _ _ content follower) upload = Running.newRunning (Delegation.run follower . Content.putGivenText content upload)

-- | Asks for a resource to be made from a gathered context, of one person alone
-- where somebody is named, and follows the job.
delegate :: YieldNamespace -> YieldNamespaceDelegate
delegate namespace = follow namespace Nothing . YieldJobParamsGenerationJobParams

-- | Asks for the resource's file to be read for its text, of one person alone
-- where somebody is named, and follows the job.
delegateAnchoredText :: YieldNamespace -> YieldNamespaceDelegateAnchoredText
delegateAnchoredText namespace identity = follow namespace (Just identity) . YieldJobParamsAnchoredTextJobParams

follow :: YieldNamespace -> Maybe ResourceId -> YieldJobParams -> Maybe UserId -> IO (Running.Running Job JobComplete)
follow (YieldNamespace _ _ _ follower) identity params =
  Delegation.follow
    follower
    (JobDescriptionYieldJobDescription (YieldJobDescription {yieldJobDescriptionJobType = YieldJobDescriptionJobTypeYield, yieldJobDescriptionResourceId = identity, yieldJobDescriptionParams = params}))

cloneToken :: YieldNamespace -> YieldNamespaceCloneToken
cloneToken (YieldNamespace wire _ _ _) identity =
  cloneResourceWithTokenResponseBusEnvelopeResponse
    <$> Bus.request wire YieldCloneTokenRequestedOperation (YieldCloneTokenRequest identity) Nothing

fromToken :: YieldNamespace -> YieldNamespaceFromToken
fromToken (YieldNamespace wire _ _ _) token =
  getResourceByTokenResponseSourceResource . getResourceByTokenResponseBusEnvelopeResponse
    <$> Bus.request wire YieldCloneResourceRequestedOperation (YieldCloneResourceRequest token) Nothing

createFromToken :: YieldNamespace -> YieldNamespaceCreateFromToken
createFromToken namespace@(YieldNamespace _ _ content follower) (CreateFromTokenOptions {createFromTokenOptionsArchiveOriginal = archiveOriginal, createFromTokenOptionsContent = text, createFromTokenOptionsInstrument = instrument, createFromTokenOptionsName = name, createFromTokenOptionsStorageUri = storageUri, createFromTokenOptionsToken = token}) = Delegation.run follower $ do
  source <- fromToken namespace token
  let format = Media.cloneFormat (Resources.getPrimaryMediaType source)
  Content.putBinary
    content
    PutBinaryRequest
      { putBinaryRequestName = name,
        putBinaryRequestFile = Content.byteSourceOf (encodeUtf8 text),
        putBinaryRequestFormat = format,
        putBinaryRequestStorageUri = storageUri,
        putBinaryRequestLanguage = Nothing,
        putBinaryRequestRepresentations = Nothing,
        putBinaryRequestEntityTypes = Nothing,
        putBinaryRequestSourceAnnotationId = Nothing,
        putBinaryRequestSourceResourceId = Nothing,
        putBinaryRequestGenerationPrompt = Nothing,
        putBinaryRequestOriginatedFrom = Nothing,
        putBinaryRequestInstrument = instrument,
        putBinaryRequestJobId = Nothing,
        putBinaryRequestAttempt = Nothing,
        putBinaryRequestIsDraft = Nothing,
        putBinaryRequestCloneToken = Just token,
        putBinaryRequestArchiveOriginal = archiveOriginal
      }
    (const (pure ()))

clone :: YieldNamespace -> YieldNamespaceClone
clone (YieldNamespace _ local _ _) = Local.signal local YieldClone EmptyBusPayload NoScope
