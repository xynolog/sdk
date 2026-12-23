{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Yield (YieldNamespace, newYield, resource, delegate, cloneToken, fromToken, createFromToken, clone) where

import Control.Exception (throwIO)
import Data.Aeson (ToJSON)
import Data.ByteString.Lazy qualified as Lazy
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.Internal.DelegatedVerbs qualified as Verb
import Xynolog.Internal.Delegation qualified as Delegation
import Xynolog.Internal.Generated.Namespaces (YieldNamespaceClone, YieldNamespaceCloneToken, YieldNamespaceCreateFromToken, YieldNamespaceDelegate, YieldNamespaceFromToken, YieldNamespaceResource)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Internal.Running qualified as Running
import Xynolog.Internal.Transport qualified as LocalBus
import Xynolog.MediaTypes qualified as Media
import Xynolog.Resources qualified as Resources
import Xynolog.Types
import Xynolog.WireJson (wireJson)

data YieldNamespace = YieldNamespace Bus.Bus LocalBus.EventBus Content.ContentTransport Delegation.Follower

newYield :: Bus.Bus -> LocalBus.EventBus -> Content.ContentTransport -> Delegation.Follower -> YieldNamespace
newYield = YieldNamespace

resource :: YieldNamespace -> YieldNamespaceResource
resource (YieldNamespace _ _ content follower) upload = Running.newRunning $ \report -> Delegation.run follower $ do
  metadata <- formOf upload
  Content.putBinary content metadata (putBinaryRequestFile upload) report

-- | An upload's members as its form states them beside its bytes, each as
-- text: one with nothing to say is left out, and one with no JSON text
-- refuses the upload with the transport's error.
formOf :: PutBinaryRequest -> IO ResourceUploadMetadata
formOf upload = do
  entityTypes <- traverse json (case putBinaryRequestEntityTypes upload of Just names@(_ : _) -> Just names; _ -> Nothing)
  originatedFrom <- traverse json (putBinaryRequestOriginatedFrom upload)
  generator <- traverse json (putBinaryRequestGenerator upload)
  pure
    ResourceUploadMetadata
      { resourceUploadMetadataName = putBinaryRequestName upload,
        resourceUploadMetadataFormat = putBinaryRequestFormat upload,
        resourceUploadMetadataStorageUri = putBinaryRequestStorageUri upload,
        resourceUploadMetadataLanguage = said (putBinaryRequestLanguage upload),
        resourceUploadMetadataEntityTypes = entityTypes,
        resourceUploadMetadataSourceAnnotationId = putBinaryRequestSourceAnnotationId upload,
        resourceUploadMetadataSourceResourceId = putBinaryRequestSourceResourceId upload,
        resourceUploadMetadataGenerationPrompt = said (putBinaryRequestGenerationPrompt upload),
        resourceUploadMetadataOriginatedFrom = originatedFrom,
        resourceUploadMetadataGenerator = generator,
        resourceUploadMetadataJobId = putBinaryRequestJobId upload,
        resourceUploadMetadataIsDraft = flag <$> putBinaryRequestIsDraft upload,
        resourceUploadMetadataCloneToken = said (putBinaryRequestCloneToken upload),
        resourceUploadMetadataArchiveOriginal = flag <$> putBinaryRequestArchiveOriginal upload
      }
  where
    said = (>>= \text -> if T.null text then Nothing else Just text)
    flag value = if value then "true" else "false"
    json :: (ToJSON value) => value -> IO Text
    json = either (\refusal -> throwIO (TransportError Code.TransportError refusal Nothing Nothing)) (pure . decodeUtf8 . Lazy.toStrict) . wireJson

delegate :: YieldNamespace -> YieldNamespaceDelegate
delegate (YieldNamespace _ _ _ follower) params stall =
  Delegation.follow
    follower
    (JobCreateCommandYieldJobCreateCommand (YieldJobCreateCommand {yieldJobCreateCommandRoles = Nothing, yieldJobCreateCommandUserId = Nothing, yieldJobCreateCommandJobType = YieldJobCreateCommandJobTypeYield, yieldJobCreateCommandParams = params}))
    Verb.yield
    identity
    (Just (fromInteger (fromMaybe (Delegation.deriveStallDeadlineMs (generationJobParamsMaxTokens params)) stall)))
  where
    identity = case gatheredContextFocus (generationJobParamsContext params) of
      GatheredContextFocusAnnotation focus -> resourceDescriptorId (gatheredContextFocusAnnotationSourceResource focus)
      GatheredContextFocusResource focus -> resourceDescriptorId (gatheredContextFocusResourceResource focus)

cloneToken :: YieldNamespace -> YieldNamespaceCloneToken
cloneToken (YieldNamespace wire _ _ _) identity =
  cloneResourceWithTokenResponseBusEnvelopeResponse
    <$> Bus.request wire YieldCloneTokenRequestedOperation (YieldCloneTokenRequest identity) Nothing

fromToken :: YieldNamespace -> YieldNamespaceFromToken
fromToken (YieldNamespace wire _ _ _) token =
  getResourceByTokenResponseSourceResource . getResourceByTokenResponseBusEnvelopeResponse
    <$> Bus.request wire YieldCloneResourceRequestedOperation (YieldCloneResourceRequest token) Nothing

createFromToken :: YieldNamespace -> YieldNamespaceCreateFromToken
createFromToken namespace@(YieldNamespace _ _ content follower) (CreateFromTokenOptions {createFromTokenOptionsArchiveOriginal = archiveOriginal, createFromTokenOptionsContent = text, createFromTokenOptionsName = name, createFromTokenOptionsToken = token}) = Delegation.run follower $ do
  source <- fromToken namespace token
  let format = Media.cloneFormat (Resources.getPrimaryMediaType source)
  file <- either (ioError . userError . show) pure (Media.storageFileName name format)
  let upload =
        PutBinaryRequest
          { putBinaryRequestName = name,
            putBinaryRequestFile = Content.byteSourceOf (encodeUtf8 text),
            putBinaryRequestFormat = format,
            putBinaryRequestStorageUri = "file://" <> file,
            putBinaryRequestLanguage = Nothing,
            putBinaryRequestEntityTypes = Nothing,
            putBinaryRequestSourceAnnotationId = Nothing,
            putBinaryRequestSourceResourceId = Nothing,
            putBinaryRequestGenerationPrompt = Nothing,
            putBinaryRequestOriginatedFrom = Nothing,
            putBinaryRequestGenerator = Nothing,
            putBinaryRequestJobId = Nothing,
            putBinaryRequestIsDraft = Nothing,
            putBinaryRequestCloneToken = Just token,
            putBinaryRequestArchiveOriginal = archiveOriginal
          }
  metadata <- formOf upload
  Content.putBinary content metadata (putBinaryRequestFile upload) (const (pure ()))

clone :: YieldNamespace -> YieldNamespaceClone
clone (YieldNamespace _ local _ _) = Local.signal local YieldClone EmptyBusPayload NoScope
