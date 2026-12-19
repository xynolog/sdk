-- Generated from the services' tables of protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/texts.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.ServiceTexts (archivistLayoutEventStreamPath, archivistLayoutEventFileName, archivistLayoutViewPath, archivistLayoutStorageUriIndexPath, archivistLayoutAnchoredTextEntryPath, archivistMessagesBootNoProjectFile, archivistMessagesBootNotACheckout, archivistMessagesBootGatewaySilent, archivistMessagesBootGatewayElsewhere, archivistMessagesUnsentTooLarge, archivistMessagesUnsentNotSent, archivistMessagesRefusalsUncitedWorker, archivistMessagesRefusalsUnassignedJob, archivistMessagesRefusalsNotTheHolder, archivistMessagesRefusalsSourcelessCreate, archivistMessagesRefusalsMultiAgentCreate, archivistMessagesRefusalsGeneratorNotExecutor, archivistMessagesRefusalsExecutorNotSoftware, archivistMessagesRefusalsAnnotationWithCreator, archivistMessagesRefusalsMultiAgentAnnotation, archivistMessagesRefusalsNotAnnotatable, archivistMessagesRefusalsStorageUriScheme, archivistMessagesRefusalsStorageUriOutside, archivistMessagesRefusalsChecksumMismatch, archivistMessagesRefusalsUnarchiveWithoutFile, archivistMessagesRefusalsEntityTypeNotRegistered, archivistMessagesRefusalsResourceNotFound, archivistMessagesRefusalsAnnotationNotFound, archivistMessagesRefusalsPathEscapes, archivistMessagesRefusalsPathNotFound, archivistMessagesRefusalsCloneSourceNotFound, archivistMessagesRefusalsCloneContentNotFound, archivistMessagesRefusalsInvalidToken, archivistMessagesRefusalsTokenExpired, archivistMessagesRefusalsTokenSourceNotFound, archivistMessagesHttpStreamListingFailed, archivistMessagesHttpEventsBadRequest, archivistMessagesHttpEventReadFailed, archivistMessagesHttpContentReadFailed, archivistMessagesHttpContentNoResource, archivistMessagesHttpContentNoRepresentation, archivistMessagesHttpJsonldNotFound, archivistMessagesHttpAnnotationsNotFound, archivistMessagesHttpAnchoredTextReadFailed, archivistMessagesHttpAnchoredTextNotAWrite, archivistMessagesHttpAnchoredTextWriteNotFound, archivistMessagesHttpAnchoredTextStoredNotFound, archivistMessagesHttpAnchoredTextNoEntry, archivistMessagesHttpUploadUnattributed, archivistMessagesHttpUploadNotMultipart, archivistMessagesHttpUploadUnsupportedMedia, archivistMessagesHttpUploadKeyReused, archivistMessagesHttpUploadRefused, archivistMessagesLoggedNotAnEventFieldsWhat, dispatcherMessagesRefusalsCreateWithoutUser, dispatcherMessagesRefusalsEntityTypeNotRegistered, dispatcherMessagesRefusalsTagSchemaNotRegistered, dispatcherMessagesRefusalsYieldParameter, dispatcherMessagesRefusalsNotAWorker, dispatcherMessagesRefusalsNonePending, dispatcherMessagesRefusalsClaimWithoutUser, dispatcherMessagesRefusalsJobNotFound, dispatcherMessagesErrorsPresumedDead, gatewayMediaTokenClaimsIss, gatewayMediaTokenClaimsSub, gatewayMessagesMessagesNoCredential, gatewayMessagesMessagesRefusedToken, gatewayMessagesMessagesRefusedMediaToken, gatewayMessagesMessagesRefusalRate, gatewayMessagesMessagesNotJson, gatewayMessagesMessagesNoIdempotencyKey, gatewayMessagesMessagesIdempotencyKeyNotText, gatewayMessagesMessagesIdempotencyKeyLength, gatewayMessagesMessagesUnknownChannel, gatewayMessagesMessagesNotEmitted, gatewayMessagesMessagesEmitForbidden, gatewayMessagesMessagesInvalidPayload, gatewayMessagesMessagesCorrelationWithoutClient, gatewayMessagesMessagesNoSubscription, gatewayMessagesMessagesDuplicateScope, gatewayMessagesMessagesNotFound, gatewayMessagesMessagesResourceNotFound, gatewayMessagesMessagesRepresentationNotFound, gatewayMessagesMessagesCorrelationClaimed, gatewayMessagesMessagesTooLarge, gatewayMessagesMessagesIdempotencyKeyReused, gatewayMessagesMessagesEmitRate, gatewayMessagesMessagesUnansweredRequests, gatewayMessagesMessagesStreams, gatewayMessagesMessagesInternal, gatewayMessagesMessagesContentStoreUnavailable, gatewayMessagesMessagesPlaneUnavailable, gatewayMessagesMessagesCapacity, gatewayMessagesFailuresPeerUnavailable, gatewayMessagesChallengesNoCredential, gatewayMessagesChallengesRefused, librarianMessagesBootGraphInMemory, librarianMessagesBootVectorsInMemory, librarianMessagesBootSettleTooLong, librarianMessagesBootServiceAccountUnset, librarianMessagesBootSecretUnset, librarianMessagesBootApiKeyUnnamed, librarianMessagesBootCatalogueRefused, librarianMessagesBootProviderUnmade, librarianMessagesLoggedRequestMalformedFieldsChannel, librarianMessagesLoggedRequestMalformedFieldsFault, librarianMessagesLoggedSignalMalformedFieldsChannel, librarianMessagesLoggedSignalMalformedFieldsFault, librarianMessagesLoggedViewUnreadFieldsResourceId, librarianMessagesLoggedNeighboursFromViewsFieldsCount, librarianMessagesLoggedVectorHitsFromViewsFieldsCount, librarianMessagesLoggedTextHitsFromViewsFieldsCount, librarianMessagesLoggedTextScoresFieldsChunkHits, librarianMessagesLoggedTextScoresFieldsResources, librarianMessagesLoggedTextScoresFieldsAboveFloor, librarianMessagesLoggedTextScoresFieldsBelowFloor, librarianMessagesLoggedGraphBehindFieldsResourceId, librarianMessagesLoggedGraphBehindFieldsLastSequence, librarianMessagesLoggedIndexUnsettledFieldsResourceId, librarianMessagesLoggedCitationsSoughtFieldsResourceId, librarianMessagesLoggedCitationsSoughtFieldsMotivation, librarianMessagesLoggedCitingFromViewFieldsResourceId, librarianMessagesLoggedCitingUndescribedFieldsResourceId, serviceEnvironmentBootRefusalsLine, serviceEnvironmentBootRefusalsRefusalsUnnamed, serviceEnvironmentBootRefusalsRefusalsUnreadable, serviceEnvironmentBootRefusalsRefusalsNotJson, serviceEnvironmentBootRefusalsRefusalsInvalid, serviceEnvironmentBootRefusalsRefusalsNoServiceAccount, serviceEnvironmentBootRefusalsRefusalsUnset, serviceTelemetryLogLinesLoggerSimple, serviceTelemetryLogLinesSupervisorLine, serviceTelemetryLogLinesSupervisorCounted, serviceTelemetryMessagesLoggedConfirmedFieldsDomain, serviceTelemetryMessagesLoggedConfirmedFieldsDid, serviceTelemetryTelemetryResourceServiceName, smelterMessagesRefusalsRebuildIncomplete, smelterMessagesLoggedNotIndexedFieldsResourceId, smelterMessagesLoggedNotIndexedFieldsReason, smelterMessagesLoggedNotIndexedFieldsContentType, smelterMessagesLoggedNotIndexedFieldsContentChecksum, smelterMessagesLoggedContentUnreadFieldsResourceId, smelterMessagesLoggedEventFailedFieldsResourceId, smelterMessagesLoggedEventFailedFieldsProvider, smelterMessagesLoggedEventFailedFieldsModel, smelterMessagesLoggedEventFailedFieldsStatus, weaverMessagesLoggedFrameUnrecordedFieldsChannel, weaverMessagesLoggedDivergentMissingNodeFieldsResourceId, weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId, weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId, weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId, weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId, weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId, weaverMessagesLoggedRebuildMalformedFieldsError, workerMessagesBootKeyUnset, workerMessagesBootKeyUnreadable, workerMessagesBootKeyNotRsa, workerMessagesBootApiKeyUnset, workerMessagesBootApiKeyUnnamed, workerMessagesBootCatalogueRefused, workerMessagesBootProviderUnmade, workerMessagesBootDomainTwice, workerMessagesBootNoneAdmits, workerMessagesBootCannotListen, workerMessagesJobMark, workerMessagesErrorsUnextractable, workerMessagesErrorsNotSettled, workerMessagesErrorsAnchoredDeclined, workerMessagesErrorsNotServed, workerMessagesErrorsNoProcessor, workerMessagesErrorsWindowTooSmall, workerMessagesErrorsOllamaRefused, workerMessagesErrorsAnthropicRefused, workerMessagesErrorsUnreadable, workerMessagesErrorsWaitStated, workerMessagesErrorsWithheld, workerMessagesErrorsNoStructuredOutputs, workerMessagesErrorsOllamaLimitsRefused, workerMessagesErrorsAnthropicLimitsRefused, workerMessagesErrorsNoContextLength, workerMessagesErrorsNoCeilings, workerMessagesErrorsAnthropicLimitsUnanswered, workerMessagesErrorsUnsupportedOutput, workerMessagesErrorsOverWindow, workerMessagesErrorsPdfCutOff, workerMessagesErrorsPdfUncompiled, workerMessagesErrorsOutputTooLarge, workerMessagesFactoryKeyRequired, workerMessagesFactoryCatalogueUnreadable, workerMessagesFactoryCatalogueLacksModel, workerMessagesFactoryNotMade, workerMessagesDetailsNotJson, workerMessagesDetailsNotArray, workerMessagesDetailsEmpty, workerMessagesDetailsNotAnObject, workerMessagesWaitsSeconds, workerMessagesWaitsMilliseconds, workerMessagesSaidAnthropic, workerMessagesSaidCompileTimedOut, workerMessagesStopDetailsCategory, workerMessagesStopDetailsExplanation, workerMessagesLoggedRefusedFieldsDomain, workerMessagesLoggedTroubleFieldsDomain, workerMessagesLoggedOllamaAskedFieldsModel, workerMessagesLoggedOllamaAskedFieldsPromptLength, workerMessagesLoggedOllamaAskedFieldsMaxTokens, workerMessagesLoggedOllamaThinkingFieldsModel, workerMessagesLoggedOllamaThinkingFieldsThinkingChars, workerMessagesLoggedOllamaRefusedFieldsModel, workerMessagesLoggedOllamaRefusedFieldsStatus, workerMessagesLoggedOllamaRefusedFieldsBody, workerMessagesLoggedOllamaEmptyFieldsModel, workerMessagesLoggedOllamaEmptyFieldsStopReason, workerMessagesLoggedOllamaAnsweredFieldsModel, workerMessagesLoggedOllamaAnsweredFieldsTextLength, workerMessagesLoggedOllamaAnsweredFieldsStopReason, workerMessagesLoggedAnthropicAskedFieldsModel, workerMessagesLoggedAnthropicAskedFieldsPromptLength, workerMessagesLoggedAnthropicAskedFieldsMaxTokens, workerMessagesLoggedAnthropicAskedStructuredFieldsModel, workerMessagesLoggedAnthropicAskedStructuredFieldsPromptLength, workerMessagesLoggedAnthropicAskedStructuredFieldsMaxTokens, workerMessagesLoggedAnthropicAnsweredFieldsModel, workerMessagesLoggedAnthropicAnsweredFieldsTextLength, workerMessagesLoggedAnthropicAnsweredFieldsStopReason, workerMessagesLoggedAnthropicAnsweredStructuredFieldsModel, workerMessagesLoggedAnthropicAnsweredStructuredFieldsItems, workerMessagesLoggedAnthropicAnsweredStructuredFieldsStopReason, workerMessagesLoggedAnthropicEmptyFieldsModel, workerMessagesLoggedAnthropicEmptyFieldsStopReason, workerMessagesLoggedWithheldFieldsModel, workerMessagesLoggedWithheldFieldsStopReason, workerMessagesLoggedUnreadableFieldsModel, workerMessagesLoggedUnreadableFieldsTextLength, workerMessagesLoggedUnreadableFieldsStopReason, workerMessagesLoggedLimitsUnlearnedFieldsEngine, workerMessagesLoggedLimitsLateFieldsEngine, workerMessagesLoggedLimitsUnsentFieldsOperation, workerMessagesLoggedPdfRepairedFieldsAttempt, workerMessagesLoggedCitationsUnmarkedFieldsCitations, workerMessagesLoggedCitationUnlandedFieldsCitedResourceId, workerMessagesLoggedPdfTextAbsentFieldsJobId, workerMessagesLoggedPdfTextAbsentFieldsResourceId, workerMessagesLoggedPdfTextAbsentFieldsCitations, workerMessagesLoggedCitationUnfoundFieldsJobId, workerMessagesLoggedCitationUnfoundFieldsResourceId, workerMessagesLoggedCitationUnfoundFieldsCitedResourceId, workerMessagesLoggedCitationUnfoundFieldsLandedPage) where

import Data.Text (Text)
import Data.Text qualified as T
import Numeric.Natural (Natural)

-- | A resource's event stream: a directory of event files. Its path in its tree, \`\/\`-separated.
--
-- protocol\/specs\/src\/archivist\/layout.json, \/eventStream\/path.
archivistLayoutEventStreamPath :: Text -> Text -> Text
archivistLayoutEventStreamPath shard resourceId = ".xynolog/events/" <> shard <> "/" <> resourceId

-- | The files of a stream. A file's name, \`{number}\` its number in \`digits\` decimal digits.
--
-- protocol\/specs\/src\/archivist\/layout.json, \/eventFile\/name.
archivistLayoutEventFileName :: Natural -> Text
archivistLayoutEventFileName number = "events-" <> T.replicate (6 - T.length (T.pack (show number))) "0" <> T.pack (show number) <> ".jsonl"

-- | A resource's view, in the state directory. Its path in its tree, \`\/\`-separated.
--
-- protocol\/specs\/src\/archivist\/layout.json, \/view\/path.
archivistLayoutViewPath :: Text -> Text -> Text
archivistLayoutViewPath shard resourceId = "resources/" <> shard <> "/" <> resourceId <> ".json"

-- | An entry of the storage-uri index, which names the resource whose content is at a storage URI. Its path in its tree, \`\/\`-separated.
--
-- protocol\/specs\/src\/archivist\/layout.json, \/storageUriIndex\/path.
archivistLayoutStorageUriIndexPath :: Text -> Text -> Text
archivistLayoutStorageUriIndexPath shard uriHash = "projections/storage-uri/" <> shard <> "/" <> uriHash <> ".json"

-- | An entry of the anchored-text store, keyed by the checksum of the content it was extracted from. Its path in its tree, \`\/\`-separated.
--
-- protocol\/specs\/src\/archivist\/layout.json, \/anchoredTextEntry\/path.
archivistLayoutAnchoredTextEntryPath :: Text -> Text -> Text
archivistLayoutAnchoredTextEntryPath shard contentChecksum = shard <> "/" <> contentChecksum <> ".json"

-- | The working tree commits no \`.xynolog\/config.yaml\`, so it declares no \`site.domain\` (step 3).
--
-- protocol\/specs\/src\/archivist\/messages.json, \/boot\/0\/refusal.
archivistMessagesBootNoProjectFile :: Text
archivistMessagesBootNoProjectFile = "The knowledge base commits no .xynolog/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for"

-- | The project file says \`git.sync\` is true, and git cannot be run in the root or says it is not inside a work tree (step 6): \`{root}\` is the document's \`root\`, and \`{why}\` git's or the system's reason, which varies.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/boot\/1\/refusal.
archivistMessagesBootNotACheckout :: Text -> Text -> Text
archivistMessagesBootNotACheckout root why = "The knowledge base's project file says git.sync is true, and " <> root <> " is not a git checkout (" <> why <> "). Make it one (git init), or set git.sync to false."

-- | The gateway does not answer its protected-resource metadata (step 5): \`{gateway}\` is the document's \`gatewayUrl\`, and \`{reason}\` why, which varies.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/boot\/2\/refusal.
archivistMessagesBootGatewaySilent :: Text -> Text -> Text
archivistMessagesBootGatewaySilent gateway reason = "The gateway at " <> gateway <> " did not say which knowledge base it serves (/.well-known/oauth-protected-resource): " <> reason

-- | The gateway serves another knowledge base than the tree (step 5): \`{gateway}\` is the document's \`gatewayUrl\`, \`{served}\` the \`resource\` its metadata names, \`{root}\` the document's \`root\`, \`{tree}\` the tree's audience (\`https:\/\/\<domain>\`, each \`:\` written \`\/\`), and \`{did}\` the tree's DID.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/boot\/3\/refusal.
archivistMessagesBootGatewayElsewhere :: Text -> Text -> Text -> Text -> Text -> Text
archivistMessagesBootGatewayElsewhere gateway served root tree did = "The gateway at " <> gateway <> " serves " <> served <> ", and the tree at " <> root <> " is " <> tree <> " (" <> did <> ")"

-- | A reply whose JSON is larger than a bus message may be: \`{bytes}\` is its size in bytes, and \`{maxBodyBytes}\` \`POST \/bus\/emit\`'s \`x-xynolog-limits.maxBodyBytes\` in the gateway's API.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/unsent\/0\/message.
archivistMessagesUnsentTooLarge :: Text -> Text -> Text
archivistMessagesUnsentTooLarge bytes maxBodyBytes = "The answer could not be sent: it is " <> bytes <> " bytes, and a bus message may be " <> maxBodyBytes

-- | Any other reply that cannot be sent, once the transport gives up: \`{why}\` is why, which varies.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/unsent\/1\/message.
archivistMessagesUnsentNotSent :: Text -> Text
archivistMessagesUnsentNotSent why = "The answer could not be sent: " <> why

-- | A sender holding the worker role whose command cites no \`jobId\`.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/0\/message.
archivistMessagesRefusalsUncitedWorker :: Text -> Text
archivistMessagesRefusalsUncitedWorker channel = channel <> " refused: a worker-role emitter must cite the job it fulfils in `jobId`"

-- | A command citing a job that the log of the resource it is checked against holds no \`job:assigned\` of, and that did not make the resource: \`{jobId}\` is the cited job, and \`{resourceId}\` that resource.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/1\/message.
archivistMessagesRefusalsUnassignedJob :: Text -> Text -> Text -> Text
archivistMessagesRefusalsUnassignedJob channel jobId resourceId = channel <> " refused: cites job " <> jobId <> ", but the log of " <> resourceId <> " holds no assignment of it, and the job did not make it"

-- | A command citing a job whose recorded holder is not its sender: \`{jobId}\` is the cited job, \`{holder}\` the assignment's \`holder\` or the sender of the \`yield:created\` the job made, and \`{writer}\` the command's sender.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/2\/message.
archivistMessagesRefusalsNotTheHolder :: Text -> Text -> Text -> Text -> Text
archivistMessagesRefusalsNotTheHolder channel jobId holder writer = channel <> " refused: job " <> jobId <> "'s recorded holder is " <> holder <> ", not the writer " <> writer

-- | A \`yield:create\` that cites a job and names no \`generatedFrom.resourceId\`.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/3\/message.
archivistMessagesRefusalsSourcelessCreate :: Text
archivistMessagesRefusalsSourcelessCreate = "yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)"

-- | A \`yield:create\` whose \`generator\` is a list.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/4\/message.
archivistMessagesRefusalsMultiAgentCreate :: Text
archivistMessagesRefusalsMultiAgentCreate = "yield:create refused: a multi-agent generator is not supported; derivation binds one generator to the executor"

-- | A supplied generator that is not the command's sender: \`{generator}\` is the generator's \`\@id\`, and \`{executor}\` the sender.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/5\/message.
archivistMessagesRefusalsGeneratorNotExecutor :: Text -> Text -> Text -> Text
archivistMessagesRefusalsGeneratorNotExecutor channel generator executor = channel <> " refused: generator " <> generator <> " is not the executor " <> executor

-- | A supplied generator from a sender that is not software: \`{executor}\` is the sender.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/6\/message.
archivistMessagesRefusalsExecutorNotSoftware :: Text -> Text -> Text
archivistMessagesRefusalsExecutorNotSoftware channel executor = channel <> " refused: a generator was supplied, but the executor " <> executor <> " is not software"

-- | An annotation that arrives with a \`creator\`: \`{annotationId}\` is its \`id\`.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/7\/message.
archivistMessagesRefusalsAnnotationWithCreator :: Text -> Text -> Text
archivistMessagesRefusalsAnnotationWithCreator channel annotationId = channel <> " refused: `creator` on annotation " <> annotationId <> " is derived by the knowledge base, never sent"

-- | An annotation whose \`generator\` is a list: \`{annotationId}\` is its \`id\`.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/8\/message.
archivistMessagesRefusalsMultiAgentAnnotation :: Text -> Text -> Text
archivistMessagesRefusalsMultiAgentAnnotation channel annotationId = channel <> " refused: annotation " <> annotationId <> " carries a multi-agent generator; derivation binds one generator to the executor"

-- | A target whose resource's content cannot be annotated: \`{mediaType}\` is its media type.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/9\/message.
archivistMessagesRefusalsNotAnnotatable :: Text -> Text
archivistMessagesRefusalsNotAnnotatable mediaType = "\"" <> mediaType <> "\" cannot be annotated"

-- | A storage URI that does not begin \`file:\/\/\`: \`{uri}\` is the URI.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/10\/message.
archivistMessagesRefusalsStorageUriScheme :: Text -> Text
archivistMessagesRefusalsStorageUriScheme uri = "Invalid storage URI (must start with file://): " <> uri

-- | A storage URI naming a place outside the working tree: \`{uri}\` is the URI.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/11\/message.
archivistMessagesRefusalsStorageUriOutside :: Text -> Text
archivistMessagesRefusalsStorageUriOutside uri = "Invalid storage URI (must name a file inside the working tree): " <> uri

-- | Content registered whose file is not the checksum expected: \`{uri}\` is the URI, \`{expected}\` the first 8 characters of the checksum expected, and \`{actual}\` the first 8 of the file's.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/12\/message.
archivistMessagesRefusalsChecksumMismatch :: Text -> Text -> Text -> Text
archivistMessagesRefusalsChecksumMismatch uri expected actual = "Checksum mismatch for " <> uri <> ": expected " <> expected <> "... but got " <> actual <> "...\xa\&The file on disk differs from the recorded checksum. Has it been modified since staging?"

-- | A \`mark:unarchive\` naming a storage URI with no file at it: \`{uri}\` is the URI.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/13\/message.
archivistMessagesRefusalsUnarchiveWithoutFile :: Text -> Text
archivistMessagesRefusalsUnarchiveWithoutFile uri = "Cannot unarchive: file not found at " <> uri

-- | Types to add that are not in the vocabulary: \`{types}\` is each that is not, in the order the command names them, joined by \`, \`.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/14\/message.
archivistMessagesRefusalsEntityTypeNotRegistered :: Text -> Text
archivistMessagesRefusalsEntityTypeNotRegistered types = "Entity type not registered: " <> types

-- | A resource the Archivist holds no view of, one with no events; and, for \`mark:create-request\`, a target whose resource's view holds no representation, so names no media type to annotate.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/15\/message.
archivistMessagesRefusalsResourceNotFound :: Text
archivistMessagesRefusalsResourceNotFound = "Resource not found"

-- | An annotation the resource's view does not hold.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/16\/message.
archivistMessagesRefusalsAnnotationNotFound :: Text
archivistMessagesRefusalsAnnotationNotFound = "Annotation not found"

-- | A path outside the working tree.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/17\/message.
archivistMessagesRefusalsPathEscapes :: Text
archivistMessagesRefusalsPathEscapes = "path escapes project root"

-- | A path of the working tree that is not there.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/18\/message.
archivistMessagesRefusalsPathNotFound :: Text
archivistMessagesRefusalsPathNotFound = "path not found"

-- | A token asked for a resource with no view.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/19\/message.
archivistMessagesRefusalsCloneSourceNotFound :: Text
archivistMessagesRefusalsCloneSourceNotFound = "Resource not found"

-- | A token asked for a resource whose content is not in the working tree.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/20\/message.
archivistMessagesRefusalsCloneContentNotFound :: Text
archivistMessagesRefusalsCloneContentNotFound = "Resource content not found"

-- | A token the Archivist did not issue, or has forgotten or spent.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/21\/message.
archivistMessagesRefusalsInvalidToken :: Text
archivistMessagesRefusalsInvalidToken = "Invalid or expired token"

-- | A token issued more than fifteen minutes before.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/22\/message.
archivistMessagesRefusalsTokenExpired :: Text
archivistMessagesRefusalsTokenExpired = "Token expired"

-- | A token whose resource is no longer held.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/refusals\/23\/message.
archivistMessagesRefusalsTokenSourceNotFound :: Text
archivistMessagesRefusalsTokenSourceNotFound = "Source resource not found"

-- | A listing of the log's streams that failed.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/0\/error.
archivistMessagesHttpStreamListingFailed :: Text
archivistMessagesHttpStreamListingFailed = "stream listing failed"

-- | A \`fromSequence\` that is not an integer of at least 1 in decimal digits, or an id that is not one.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/1\/error.
archivistMessagesHttpEventsBadRequest :: Text
archivistMessagesHttpEventsBadRequest = "resourceId path segment and integer fromSequence >= 1 are required"

-- | A read of the stream that failed.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/2\/error.
archivistMessagesHttpEventReadFailed :: Text
archivistMessagesHttpEventReadFailed = "event read failed"

-- | A file missing from the working tree.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/3\/error.
archivistMessagesHttpContentReadFailed :: Text
archivistMessagesHttpContentReadFailed = "content read failed"

-- | No view of the resource: \`{id}\` is the path's id.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/4\/error.
archivistMessagesHttpContentNoResource :: Text -> Text
archivistMessagesHttpContentNoResource id' = "Resource not found: " <> id'

-- | A view with no storage URI: \`{id}\` is the path's id.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/5\/error.
archivistMessagesHttpContentNoRepresentation :: Text -> Text
archivistMessagesHttpContentNoRepresentation id' = "Resource representation not found: no storageUri for " <> id'

-- | A resource with no events.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/6\/error.
archivistMessagesHttpJsonldNotFound :: Text
archivistMessagesHttpJsonldNotFound = "Resource not found"

-- | No view of the resource, or an id that is not one.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/7\/error.
archivistMessagesHttpAnnotationsNotFound :: Text
archivistMessagesHttpAnnotationsNotFound = "Resource not found"

-- | A read of the store that failed.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/8\/error.
archivistMessagesHttpAnchoredTextReadFailed :: Text
archivistMessagesHttpAnchoredTextReadFailed = "anchored-text read failed"

-- | A body that is not an AnchoredTextWrite: \`{why}\` is why, which varies.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/9\/error.
archivistMessagesHttpAnchoredTextNotAWrite :: Text -> Text
archivistMessagesHttpAnchoredTextNotAWrite why = "The body is no AnchoredTextWrite: " <> why

-- | No view of the resource, or an id that is not one.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/10\/error.
archivistMessagesHttpAnchoredTextWriteNotFound :: Text
archivistMessagesHttpAnchoredTextWriteNotFound = "Resource not found"

-- | No view of the resource, or an id that is not one.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/11\/error.
archivistMessagesHttpAnchoredTextStoredNotFound :: Text
archivistMessagesHttpAnchoredTextStoredNotFound = "Resource not found"

-- | No entry stored for the resource's content under the stamp stated.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/12\/error.
archivistMessagesHttpAnchoredTextNoEntry :: Text
archivistMessagesHttpAnchoredTextNoEntry = "No entry is stored for this content"

-- | An upload without \`Xynolog-Principal\`.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/13\/error.
archivistMessagesHttpUploadUnattributed :: Text
archivistMessagesHttpUploadUnattributed = "Xynolog-Principal is required: the record attributes every resource to someone"

-- | A body that is not \`multipart\/form-data\`.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/14\/error.
archivistMessagesHttpUploadNotMultipart :: Text
archivistMessagesHttpUploadNotMultipart = "The body is not multipart/form-data"

-- | A \`format\` whose media type is not one Xynolog knows: \`{type}\` is the media type.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/15\/error.
archivistMessagesHttpUploadUnsupportedMedia :: Text -> Text
archivistMessagesHttpUploadUnsupportedMedia type' = "Unsupported media type: " <> type'

-- | An \`Idempotency-Key\` whose resource was recorded from other fields or other bytes, a copy's key sent with no clone token, or a new resource's sent with one.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/16\/error.
archivistMessagesHttpUploadKeyReused :: Text
archivistMessagesHttpUploadKeyReused = "This Idempotency-Key names a resource recorded from other fields or other bytes"

-- | A record that is refused: \`{refusal}\` is the refusal's message, as \`refusals\` states it for \`yield:create\`, or \`yield:clone-create\` with a clone token.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/http\/17\/error.
archivistMessagesHttpUploadRefused :: Text -> Text
archivistMessagesHttpUploadRefused refusal = refusal

-- | A line of the log that is not an event, found when the views are rebuilt: \`{path}\` is its event file's path, and \`{line}\` its line number, counted from 1.
--
-- protocol\/specs\/src\/archivist\/messages.json, \/logged\/0\/fields\/what.
archivistMessagesLoggedNotAnEventFieldsWhat :: Text -> Text -> Text
archivistMessagesLoggedNotAnEventFieldsWhat path line = path <> " line " <> line <> " is not an event"

-- | A \`job:create\` with no \`\_userId\` (check 1). The gateway stamps \`\_userId\` on every frame it accepts, so only a frame that reached the bus around it is refused so.
--
-- protocol\/specs\/src\/dispatcher\/messages.json, \/refusals\/0\/message.
dispatcherMessagesRefusalsCreateWithoutUser :: Text
dispatcherMessagesRefusalsCreateWithoutUser = "_userId is required (injected by bus gateway)"

-- | A \`mark\` linking job, or a \`yield\` job, naming entity types that are not registered (checks 2 and 5): \`{types}\` is each that is not, in the order the job names them, joined by \`, \`.
--
-- protocol\/specs\/src\/dispatcher\/messages.json, \/refusals\/1\/message.
dispatcherMessagesRefusalsEntityTypeNotRegistered :: Text -> Text
dispatcherMessagesRefusalsEntityTypeNotRegistered types = "Entity type not registered: " <> types

-- | A \`mark\` tagging job whose \`schemaId\` names no registered tag schema (check 3): \`{schemaId}\` is the \`schemaId\`.
--
-- protocol\/specs\/src\/dispatcher\/messages.json, \/refusals\/2\/message.
dispatcherMessagesRefusalsTagSchemaNotRegistered :: Text -> Text
dispatcherMessagesRefusalsTagSchemaNotRegistered schemaId = "Tag schema not registered: " <> schemaId

-- | A \`yield\` job given parameters GenerationJobParams does not name (check 4): \`{params}\` is each, in the order the job gives them, joined by \`, \`.
--
-- protocol\/specs\/src\/dispatcher\/messages.json, \/refusals\/3\/message.
dispatcherMessagesRefusalsYieldParameter :: Text -> Text
dispatcherMessagesRefusalsYieldParameter params = "a yield job takes no parameter " <> params

-- | A \`job:claim\` whose \`\_roles\` does not hold the worker role, checked before the queue is consulted.
--
-- protocol\/specs\/src\/dispatcher\/messages.json, \/refusals\/4\/message.
dispatcherMessagesRefusalsNotAWorker :: Text
dispatcherMessagesRefusalsNotAWorker = "job:claim refused: the caller is not a worker for this knowledge base"

-- | A \`job:claim\` from a worker that no pending job matches: a decline, not an error.
--
-- protocol\/specs\/src\/dispatcher\/messages.json, \/refusals\/5\/message.
dispatcherMessagesRefusalsNonePending :: Text
dispatcherMessagesRefusalsNonePending = "No pending job matches the claim"

-- | A \`job:claim\` from a worker with no \`\_userId\`, checked after the transition, which leaves the job \`running\`. The gateway stamps \`\_userId\` on every frame it accepts, so only a frame that reached the bus around it is refused so.
--
-- protocol\/specs\/src\/dispatcher\/messages.json, \/refusals\/6\/message.
dispatcherMessagesRefusalsClaimWithoutUser :: Text
dispatcherMessagesRefusalsClaimWithoutUser = "job:claim missing _userId (gateway injection)"

-- | A \`job:status-requested\` naming a job the queue holds no record of: never created, or deleted by retention.
--
-- protocol\/specs\/src\/dispatcher\/messages.json, \/refusals\/7\/message.
dispatcherMessagesRefusalsJobNotFound :: Text
dispatcherMessagesRefusalsJobNotFound = "Job not found"

-- | The dead-worker sweep's, for a running job with no write for \`staleRunningMs\`: \`{minutes}\` is \`staleRunningMs\` divided by 60000, as the shortest decimal that reads back as that number, with no \`.0\` when it is whole.
--
-- protocol\/specs\/src\/dispatcher\/messages.json, \/errors\/0\/error.
dispatcherMessagesErrorsPresumedDead :: Text -> Text
dispatcherMessagesErrorsPresumedDead minutes = "worker presumed dead \x2014\& no progress within " <> minutes <> " minutes"

-- | Its claims beside \`iat\` and \`exp\`, each filled as the table says.
--
-- protocol\/specs\/src\/gateway\/media-token.json, \/claims\/iss.
gatewayMediaTokenClaimsIss :: Text -> Text
gatewayMediaTokenClaimsIss domain = domain

-- | Its claims beside \`iat\` and \`exp\`, each filled as the table says.
--
-- protocol\/specs\/src\/gateway\/media-token.json, \/claims\/sub.
gatewayMediaTokenClaimsSub :: Text -> Text
gatewayMediaTokenClaimsSub resourceId = resourceId

-- | A protected operation, asked with no credential: no \`Authorization\` header, a scheme that is not \`Bearer\`, a \`Bearer\` with no token, or a media token anywhere it is not accepted.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/0\/error.
gatewayMessagesMessagesNoCredential :: Text
gatewayMessagesMessagesNoCredential = "Unauthorized"

-- | A bearer token the gateway does not accept.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/1\/error.
gatewayMessagesMessagesRefusedToken :: Text
gatewayMessagesMessagesRefusedToken = "Invalid token"

-- | A media token \`GET \/api\/resources\/{id}\` does not accept: expired, of another knowledge base, of another resource, or not one.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/2\/error.
gatewayMessagesMessagesRefusedMediaToken :: Text
gatewayMessagesMessagesRefusedMediaToken = "Invalid media token"

-- | Any of the 401s above, once the refusals its holder has had have used their allowance.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/3\/error.
gatewayMessagesMessagesRefusalRate :: Text
gatewayMessagesMessagesRefusalRate = "The credential was refused, and its holder's refused requests have used their allowance"

-- | An operation whose body is JSON, given one that is not.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/4\/error.
gatewayMessagesMessagesNotJson :: Text
gatewayMessagesMessagesNotJson = "The body is not JSON"

-- | An operation that requires an \`Idempotency-Key\`, asked without one.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/5\/error.
gatewayMessagesMessagesNoIdempotencyKey :: Text
gatewayMessagesMessagesNoIdempotencyKey = "The request carries no Idempotency-Key"

-- | An \`Idempotency-Key\` with a character that is not visible ASCII.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/6\/error.
gatewayMessagesMessagesIdempotencyKeyNotText :: Text
gatewayMessagesMessagesIdempotencyKeyNotText = "The Idempotency-Key is not text: only visible ASCII characters"

-- | An \`Idempotency-Key\` shorter or longer than its parameter allows: \`{minLength}\` and \`{maxLength}\` are its schema's.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/7\/error.
gatewayMessagesMessagesIdempotencyKeyLength :: Text -> Text -> Text
gatewayMessagesMessagesIdempotencyKeyLength minLength maxLength = "The Idempotency-Key must be " <> minLength <> " to " <> maxLength <> " characters"

-- | An emit on a channel the bus registry does not register: \`{channel}\` is the one it named.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/8\/error.
gatewayMessagesMessagesUnknownChannel :: Text -> Text
gatewayMessagesMessagesUnknownChannel channel = "Unknown channel: " <> channel

-- | An emit on a channel no principal may emit through the gateway: one that never leaves a process, or one the gateway publishes itself (the bus registry's \`mayEmit\`). \`{channel}\` is the one it named.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/9\/error.
gatewayMessagesMessagesNotEmitted :: Text -> Text
gatewayMessagesMessagesNotEmitted channel = channel <> " is not emitted through the gateway"

-- | An emit on a channel only a principal holding a role may emit, by one whose token does not carry it (the bus registry's \`mayEmit\`): \`{channel}\` is the channel, and \`{role}\` the role.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/10\/error.
gatewayMessagesMessagesEmitForbidden :: Text -> Text -> Text
gatewayMessagesMessagesEmitForbidden role channel = "Only a principal holding " <> role <> " may emit " <> channel

-- | An emit whose payload its channel's schema refuses: \`{channel}\` is the channel, and \`{problems}\` each refusal, as \`\<the member's JSON Pointer, or root>: \<the refusal>\`, joined by \`; \`.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/11\/error.
gatewayMessagesMessagesInvalidPayload :: Text -> Text -> Text
gatewayMessagesMessagesInvalidPayload channel problems = "Invalid payload for " <> channel <> ": " <> problems

-- | An emit that carries a \`correlationId\` and no \`clientId\`: \`{channel}\` is its channel.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/12\/error.
gatewayMessagesMessagesCorrelationWithoutClient :: Text -> Text
gatewayMessagesMessagesCorrelationWithoutClient channel = "clientId is required to emit " <> channel <> " with a correlationId"

-- | A subscription with no global channel and no scoped entry.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/13\/error.
gatewayMessagesMessagesNoSubscription :: Text
gatewayMessagesMessagesNoSubscription = "At least one global channel or scoped entry is required"

-- | A subscription whose \`scoped\` names one scope twice: \`{scope}\` is that scope.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/14\/error.
gatewayMessagesMessagesDuplicateScope :: Text -> Text
gatewayMessagesMessagesDuplicateScope scope = "duplicate scope \"" <> scope <> "\" in matrix"

-- | A path the gateway does not serve, or a method a path it serves does not take.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/15\/error.
gatewayMessagesMessagesNotFound :: Text
gatewayMessagesMessagesNotFound = "Not found"

-- | A resource the knowledge base does not hold: an \`{id}\` that is no ResourceId, one the Archivist holds no view of, or one whose bytes the Archivist answers it does not hold the resource of.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/16\/error.
gatewayMessagesMessagesResourceNotFound :: Text
gatewayMessagesMessagesResourceNotFound = "Resource not found"

-- | A resource the knowledge base holds, whose bytes the Archivist answers it does not hold.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/17\/error.
gatewayMessagesMessagesRepresentationNotFound :: Text
gatewayMessagesMessagesRepresentationNotFound = "Resource representation not found"

-- | An emit whose \`correlationId\` another client has claimed: \`{correlationId}\` is it.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/18\/error.
gatewayMessagesMessagesCorrelationClaimed :: Text -> Text
gatewayMessagesMessagesCorrelationClaimed correlationId = "correlationId " <> correlationId <> " is already claimed"

-- | A body larger than its operation's \`maxBodyBytes\`, which \`{maxBodyBytes}\` is.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/19\/error.
gatewayMessagesMessagesTooLarge :: Text -> Text
gatewayMessagesMessagesTooLarge maxBodyBytes = "The body is larger than " <> maxBodyBytes <> " bytes, this operation's maxBodyBytes"

-- | An emit sent again under its \`Idempotency-Key\` with another body.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/20\/error.
gatewayMessagesMessagesIdempotencyKeyReused :: Text
gatewayMessagesMessagesIdempotencyKeyReused = "This Idempotency-Key was first sent with another body"

-- | An emit past its principal's emit-rate bucket.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/21\/error.
gatewayMessagesMessagesEmitRate :: Text
gatewayMessagesMessagesEmitRate = "This principal's emits have used its bucket"

-- | A request on the bus past its client's unanswered requests: \`{max}\` is the most it may hold.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/22\/error.
gatewayMessagesMessagesUnansweredRequests :: Text -> Text
gatewayMessagesMessagesUnansweredRequests max' = "client has " <> max' <> " unanswered requests; retry when one settles"

-- | A subscription past the streams its principal may hold.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/23\/error.
gatewayMessagesMessagesStreams :: Text
gatewayMessagesMessagesStreams = "This principal holds as many streams as it may"

-- | A fault of the gateway's own; its log says what.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/24\/error.
gatewayMessagesMessagesInternal :: Text
gatewayMessagesMessagesInternal = "Internal server error"

-- | A read or an upload the Archivist did not answer as its API states: it could not be reached, it did not answer in time, it refused the gateway, or it answered what its API does not; or the gateway could not get its own service token to ask it with.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/25\/error.
gatewayMessagesMessagesContentStoreUnavailable :: Text
gatewayMessagesMessagesContentStoreUnavailable = "Content store unavailable"

-- | An emit, or anything that reads or writes a table the replicas share, while the signal plane's broker is not connected.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/26\/error.
gatewayMessagesMessagesPlaneUnavailable :: Text
gatewayMessagesMessagesPlaneUnavailable = "The signal plane is unavailable: its broker is not connected"

-- | A subscription past the queued bytes the gateway can hold.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/messages\/27\/error.
gatewayMessagesMessagesCapacity :: Text
gatewayMessagesMessagesCapacity = "The gateway holds as many queued bytes as it can"

-- | A request on the bus that no subscriber answers: \`{channel}\` is the request's channel. Its payload carries no stamp.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/failures\/0\/message.
gatewayMessagesFailuresPeerUnavailable :: Text -> Text
gatewayMessagesFailuresPeerUnavailable channel = "No subscriber for " <> channel <> ": the service that answers it is not connected"

-- | The \`WWW-Authenticate\` of a 401. For a request that presents no credential. The challenge. \`{origin}\` is the origin the Unauthorized response names: \`http:\/\/\` and the request's \`Host\`, or, for a request that names none, the gateway's \`publicUrl\`.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/challenges\/noCredential.
gatewayMessagesChallengesNoCredential :: Text -> Text
gatewayMessagesChallengesNoCredential origin = "Bearer resource_metadata=\"" <> origin <> "/.well-known/oauth-protected-resource\""

-- | The \`WWW-Authenticate\` of a 401. For a request whose credential, a bearer token or a media token, is refused. The challenge. \`{origin}\` is the origin the Unauthorized response names: \`http:\/\/\` and the request's \`Host\`, or, for a request that names none, the gateway's \`publicUrl\`.
--
-- protocol\/specs\/src\/gateway\/messages.json, \/challenges\/refused.
gatewayMessagesChallengesRefused :: Text -> Text
gatewayMessagesChallengesRefused origin = "Bearer error=\"invalid_token\", resource_metadata=\"" <> origin <> "/.well-known/oauth-protected-resource\""

-- | A graph whose \`type\` is \`memory\`.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/boot\/4\/refusal.
librarianMessagesBootGraphInMemory :: Text
librarianMessagesBootGraphInMemory = "graph.type is memory: a graph held in the librarian's own memory is not the graph the Weaver writes"

-- | A vector index whose \`type\` is \`memory\`.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/boot\/5\/refusal.
librarianMessagesBootVectorsInMemory :: Text
librarianMessagesBootVectorsInMemory = "vectors.type is memory: an index held in the librarian's own memory is not the index the Smelter writes"

-- | A \`gather.settleTimeoutMs\` that, with the milliseconds a gather can wait for the graph (LIBRARIAN.md § The knowledge graph), is not less than \`heldJobStallMs\` of definitions\/tables\/client\/timing.ml: \`{heldJobStallMs}\` is that, \`{graphWaitMs}\` the wait for the graph, and \`{bound}\` the first less the second, each in decimal digits.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/boot\/6\/refusal.
librarianMessagesBootSettleTooLong :: Text -> Text -> Text -> Text
librarianMessagesBootSettleTooLong bound graphWaitMs heldJobStallMs = "gather.settleTimeoutMs must be less than " <> bound <> ": with the " <> graphWaitMs <> " milliseconds a gather can wait for the graph, it is to end before a held job is called stalled (heldJobStallMs, " <> heldJobStallMs <> ")"

-- | \`XYNOLOG\_OIDC\_CLIENT\_ID\` or \`XYNOLOG\_OIDC\_CLIENT\_SECRET\` is unset or empty: \`{variable}\` is the first of the two that is, in that order.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/boot\/7\/refusal.
librarianMessagesBootServiceAccountUnset :: Text -> Text
librarianMessagesBootServiceAccountUnset variable = variable <> " is not set in the librarian's environment: a librarian signs in as a service account"

-- | A member of the document names a variable that is unset or empty: \`{member}\` is that member, \`graph.passwordEnv\`, \`embedding.apiKeyEnv\`, \`vectors.tokenEnv\`, \`matcher.apiKeyEnv\` or \`gatherer.apiKeyEnv\`.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/boot\/8\/refusal.
librarianMessagesBootSecretUnset :: Text -> Text
librarianMessagesBootSecretUnset member = member <> " names a variable that is not set in the librarian's environment"

-- | An actor whose provider always takes a key (definitions\/tables\/inference\/provider\_keys.ml) names no variable for one by its \`apiKeyEnv\`: \`{actor}\` is the actor, \`matcher\` or \`gatherer\`, \`{provider}\` its provider, and \`{refused}\` definitions\/tables\/worker\/messages.ml's \`factory\` row \`key-required\`.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/boot\/9\/refusal.
librarianMessagesBootApiKeyUnnamed :: Text -> Text -> Text -> Text
librarianMessagesBootApiKeyUnnamed actor provider refused = actor <> ".apiKeyEnv is not stated, and " <> actor <> ".engine.provider is " <> provider <> ": " <> refused

-- | An actor whose client is made with what the model catalogue says of its model, where the file \`modelCatalogue\` names cannot be read or states nothing of the model: \`{catalogue}\` is \`modelCatalogue\`, \`{actor}\` the actor, \`matcher\` or \`gatherer\`, and \`{refused}\` definitions\/tables\/worker\/messages.ml's \`factory\` row \`catalogue-unreadable\` or \`catalogue-lacks-model\`.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/boot\/10\/refusal.
librarianMessagesBootCatalogueRefused :: Text -> Text -> Text -> Text
librarianMessagesBootCatalogueRefused catalogue actor refused = "modelCatalogue names " <> catalogue <> ", which does not serve the " <> actor <> ": " <> refused

-- | An actor of a provider the implementation makes no client of: \`{actor}\` is the actor, \`matcher\` or \`gatherer\`, \`{provider}\` its provider, and \`{refused}\` definitions\/tables\/worker\/messages.ml's \`factory\` row \`not-made\`.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/boot\/11\/refusal.
librarianMessagesBootProviderUnmade :: Text -> Text -> Text -> Text
librarianMessagesBootProviderUnmade actor provider refused = actor <> ".engine.provider is " <> provider <> ": " <> refused

-- | A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: \`{channel}\` is the channel, and \`{fault}\` the frame's first fault, in the words of definitions\/tables\/client\/fault\_words.ml.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/0\/fields\/channel.
librarianMessagesLoggedRequestMalformedFieldsChannel :: Text -> Text
librarianMessagesLoggedRequestMalformedFieldsChannel channel = channel

-- | A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: \`{channel}\` is the channel, and \`{fault}\` the frame's first fault, in the words of definitions\/tables\/client\/fault\_words.ml.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/0\/fields\/fault.
librarianMessagesLoggedRequestMalformedFieldsFault :: Text -> Text
librarianMessagesLoggedRequestMalformedFieldsFault fault = fault

-- | A signal it follows (definitions\/tables\/librarian\/followed.ml) whose payload is not its channel's: \`{channel}\` is the channel, and \`{fault}\` the frame's first fault, in the words of definitions\/tables\/client\/fault\_words.ml.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/1\/fields\/channel.
librarianMessagesLoggedSignalMalformedFieldsChannel :: Text -> Text
librarianMessagesLoggedSignalMalformedFieldsChannel channel = channel

-- | A signal it follows (definitions\/tables\/librarian\/followed.ml) whose payload is not its channel's: \`{channel}\` is the channel, and \`{fault}\` the frame's first fault, in the words of definitions\/tables\/client\/fault\_words.ml.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/1\/fields\/fault.
librarianMessagesLoggedSignalMalformedFieldsFault :: Text -> Text
librarianMessagesLoggedSignalMalformedFieldsFault fault = fault

-- | A view that only adds to an answer and cannot be read (LIBRARIAN.md § What a failed read does): \`{resourceId}\` is the resource it is the view of. \`error\` says why.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/2\/fields\/resourceId.
librarianMessagesLoggedViewUnreadFieldsResourceId :: Text -> Text
librarianMessagesLoggedViewUnreadFieldsResourceId resourceId = resourceId

-- | A reference search (LIBRARIAN.md § Reference search) that had neighbours the graph does not hold, or could not read, and the views do, so that each is described from its view: \`{count}\` is how many, in decimal digits.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/4\/fields\/count.
librarianMessagesLoggedNeighboursFromViewsFieldsCount :: Text -> Text
librarianMessagesLoggedNeighboursFromViewsFieldsCount count = count

-- | A reference search (LIBRARIAN.md § Reference search) that had resources the vector index answered the graph does not hold, or could not read, and the views do, so that each is described from its view: \`{count}\` is how many, in decimal digits.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/5\/fields\/count.
librarianMessagesLoggedVectorHitsFromViewsFieldsCount :: Text -> Text
librarianMessagesLoggedVectorHitsFromViewsFieldsCount count = count

-- | A text search answered by meaning (LIBRARIAN.md § Text search) that had resources on its page the graph does not hold, or could not read, and the views do, so that each is described from its view: \`{count}\` is how many, in decimal digits.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/6\/fields\/count.
librarianMessagesLoggedTextHitsFromViewsFieldsCount :: Text -> Text
librarianMessagesLoggedTextHitsFromViewsFieldsCount count = count

-- | A text search the vector index answered (LIBRARIAN.md § Text search): \`{chunkHits}\` is how many chunks it answered, \`{resources}\` how many resources they are of, and \`{aboveFloor}\` and \`{belowFloor}\` how many of those are kept and are not, each in decimal digits. \`topScore\` and \`bottomScore\` are the highest and the lowest score of those resources, each null where there are none, and \`floor\` the semantic floor: three numbers.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/7\/fields\/chunkHits.
librarianMessagesLoggedTextScoresFieldsChunkHits :: Text -> Text
librarianMessagesLoggedTextScoresFieldsChunkHits chunkHits = chunkHits

-- | A text search the vector index answered (LIBRARIAN.md § Text search): \`{chunkHits}\` is how many chunks it answered, \`{resources}\` how many resources they are of, and \`{aboveFloor}\` and \`{belowFloor}\` how many of those are kept and are not, each in decimal digits. \`topScore\` and \`bottomScore\` are the highest and the lowest score of those resources, each null where there are none, and \`floor\` the semantic floor: three numbers.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/7\/fields\/resources.
librarianMessagesLoggedTextScoresFieldsResources :: Text -> Text
librarianMessagesLoggedTextScoresFieldsResources resources = resources

-- | A text search the vector index answered (LIBRARIAN.md § Text search): \`{chunkHits}\` is how many chunks it answered, \`{resources}\` how many resources they are of, and \`{aboveFloor}\` and \`{belowFloor}\` how many of those are kept and are not, each in decimal digits. \`topScore\` and \`bottomScore\` are the highest and the lowest score of those resources, each null where there are none, and \`floor\` the semantic floor: three numbers.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/7\/fields\/aboveFloor.
librarianMessagesLoggedTextScoresFieldsAboveFloor :: Text -> Text
librarianMessagesLoggedTextScoresFieldsAboveFloor aboveFloor = aboveFloor

-- | A text search the vector index answered (LIBRARIAN.md § Text search): \`{chunkHits}\` is how many chunks it answered, \`{resources}\` how many resources they are of, and \`{aboveFloor}\` and \`{belowFloor}\` how many of those are kept and are not, each in decimal digits. \`topScore\` and \`bottomScore\` are the highest and the lowest score of those resources, each null where there are none, and \`floor\` the semantic floor: three numbers.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/7\/fields\/belowFloor.
librarianMessagesLoggedTextScoresFieldsBelowFloor :: Text -> Text
librarianMessagesLoggedTextScoresFieldsBelowFloor belowFloor = belowFloor

-- | A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): \`{resourceId}\` is the resource, and \`{lastSequence}\` the sequence number its view states, in decimal digits.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/9\/fields\/resourceId.
librarianMessagesLoggedGraphBehindFieldsResourceId :: Text -> Text
librarianMessagesLoggedGraphBehindFieldsResourceId resourceId = resourceId

-- | A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): \`{resourceId}\` is the resource, and \`{lastSequence}\` the sequence number its view states, in decimal digits.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/9\/fields\/lastSequence.
librarianMessagesLoggedGraphBehindFieldsLastSequence :: Text -> Text
librarianMessagesLoggedGraphBehindFieldsLastSequence lastSequence = lastSequence

-- | A gather of a resource whose bytes the Smelter decided nothing of within the settle bound (LIBRARIAN.md § The two waits): \`{resourceId}\` is the resource.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/10\/fields\/resourceId.
librarianMessagesLoggedIndexUnsettledFieldsResourceId :: Text -> Text
librarianMessagesLoggedIndexUnsettledFieldsResourceId resourceId = resourceId

-- | A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): \`{resourceId}\` is the resource, and \`{motivation}\` the motivation the request names, or \`all\` where it names none.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/11\/fields\/resourceId.
librarianMessagesLoggedCitationsSoughtFieldsResourceId :: Text -> Text
librarianMessagesLoggedCitationsSoughtFieldsResourceId resourceId = resourceId

-- | A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): \`{resourceId}\` is the resource, and \`{motivation}\` the motivation the request names, or \`all\` where it names none.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/11\/fields\/motivation.
librarianMessagesLoggedCitationsSoughtFieldsMotivation :: Text -> Text
librarianMessagesLoggedCitationsSoughtFieldsMotivation motivation = motivation

-- | A resource a page's annotations are on (LIBRARIAN.md § What refers to a resource) that the graph does not hold, or could not read, and the views do: \`{resourceId}\` is the resource.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/12\/fields\/resourceId.
librarianMessagesLoggedCitingFromViewFieldsResourceId :: Text -> Text
librarianMessagesLoggedCitingFromViewFieldsResourceId resourceId = resourceId

-- | A resource a page's annotations are on that neither the graph nor a view that can be read describes, so that its entries state no name (LIBRARIAN.md § What refers to a resource): \`{resourceId}\` is the resource. Where its view could not be read, \`view-unread\` is logged too.
--
-- protocol\/specs\/src\/librarian\/messages.json, \/logged\/13\/fields\/resourceId.
librarianMessagesLoggedCitingUndescribedFieldsResourceId :: Text -> Text
librarianMessagesLoggedCitingUndescribedFieldsResourceId resourceId = resourceId

-- | The one line the service writes to stderr, its refusal in place of \`{refusal}\`, before it exits.
--
-- protocol\/specs\/src\/service-environment\/boot-refusals.json, \/line.
serviceEnvironmentBootRefusalsLine :: Text -> Text
serviceEnvironmentBootRefusalsLine refusal = "[fatal] " <> refusal

-- | Started without \`--config \<path>\` or \`--config=\<path>\` naming a path.
--
-- protocol\/specs\/src\/service-environment\/boot-refusals.json, \/refusals\/0\/refusal.
serviceEnvironmentBootRefusalsRefusalsUnnamed :: Text -> Text
serviceEnvironmentBootRefusalsRefusalsUnnamed service = "The " <> service <> "'s configuration document is not named: start it with --config <path>"

-- | The path names no file the service can read: \`{path}\` is the path as it was given, and \`{reason}\` the system's reason, which varies.
--
-- protocol\/specs\/src\/service-environment\/boot-refusals.json, \/refusals\/1\/refusal.
serviceEnvironmentBootRefusalsRefusalsUnreadable :: Text -> Text -> Text -> Text -> Text
serviceEnvironmentBootRefusalsRefusalsUnreadable service path reason schema = "Cannot read the " <> service <> "'s configuration document at " <> path <> " (" <> reason <> "). The launcher writes it; a " <> service <> " started another way is given one (" <> schema <> " in protocol/specs/)."

-- | The file is not JSON: \`{path}\` is the path as it was given, and \`{reason}\` the parser's reason, which varies.
--
-- protocol\/specs\/src\/service-environment\/boot-refusals.json, \/refusals\/2\/refusal.
serviceEnvironmentBootRefusalsRefusalsNotJson :: Text -> Text -> Text
serviceEnvironmentBootRefusalsRefusalsNotJson path reason = path <> " is not JSON: " <> reason

-- | The document is not its schema's: \`{path}\` is the path as it was given, and \`{fault}\` the document's first fault, named as a payload's is (TRANSPORT-CONTRACT.md § Identity), in the words definitions\/tables\/client\/fault\_words.ml says one in. A Gateway's \`signal\` of \`nats\` with no \`servers\`, which its schema does not refuse, \`lacks\` \`signal.servers\`.
--
-- protocol\/specs\/src\/service-environment\/boot-refusals.json, \/refusals\/3\/refusal.
serviceEnvironmentBootRefusalsRefusalsInvalid :: Text -> Text -> Text -> Text -> Text
serviceEnvironmentBootRefusalsRefusalsInvalid path service schema fault = path <> " is not a " <> service <> " configuration document (" <> schema <> "): " <> fault

-- | \`XYNOLOG\_OIDC\_CLIENT\_ID\` or \`XYNOLOG\_OIDC\_CLIENT\_SECRET\` is unset or empty: \`{missing}\` is each that is, in that order, joined by \` and \`.
--
-- protocol\/specs\/src\/service-environment\/boot-refusals.json, \/refusals\/4\/refusal.
serviceEnvironmentBootRefusalsRefusalsNoServiceAccount :: Text -> Text -> Text
serviceEnvironmentBootRefusalsRefusalsNoServiceAccount missing service = missing <> " not set \x2014\& this " <> service <> " has no service account to sign in with.\xa\&The launcher passes both for each service it starts; a " <> service <> " started another way needs the client its realm registers for it (XYNOLOG_OIDC_CLIENT_ID=xynolog-" <> service <> ")."

-- | A member of the document names an environment variable that is unset or empty: \`{field}\` is the member's JSON pointer, and \`{name}\` the variable.
--
-- protocol\/specs\/src\/service-environment\/boot-refusals.json, \/refusals\/5\/refusal.
serviceEnvironmentBootRefusalsRefusalsUnset :: Text -> Text -> Text
serviceEnvironmentBootRefusalsRefusalsUnset field name = field <> " names the environment variable " <> name <> ", which is not set"

-- | The lines of a service's logger. A line of the \`simple\` format.
--
-- protocol\/specs\/src\/service-telemetry\/log-lines.json, \/logger\/simple.
serviceTelemetryLogLinesLoggerSimple :: Text -> Text -> Text -> Text
serviceTelemetryLogLinesLoggerSimple timestamp level message = timestamp <> " [" <> level <> "] " <> message

-- | The line the supervisor writes when it starts a service. The line.
--
-- protocol\/specs\/src\/service-telemetry\/log-lines.json, \/supervisor\/line.
serviceTelemetryLogLinesSupervisorLine :: Text -> Text -> Text -> Text
serviceTelemetryLogLinesSupervisorLine time name count = "[supervise " <> time <> "] starting " <> name <> " (rapid failures so far: " <> count <> ")"

-- | The line the supervisor writes when it starts a service. What a service counts the lines that hold of, for each of its lives.
--
-- protocol\/specs\/src\/service-telemetry\/log-lines.json, \/supervisor\/counted.
serviceTelemetryLogLinesSupervisorCounted :: Text -> Text
serviceTelemetryLogLinesSupervisorCounted name = "starting " <> name

-- | A knowledge base that answered \`browse:kb-requested\` with the domain the service's document names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1): \`{domain}\` is that domain, and \`{did}\` the DID the knowledge base names the service's agent by.
--
-- protocol\/specs\/src\/service-telemetry\/messages.json, \/logged\/0\/fields\/domain.
serviceTelemetryMessagesLoggedConfirmedFieldsDomain :: Text -> Text
serviceTelemetryMessagesLoggedConfirmedFieldsDomain domain = domain

-- | A knowledge base that answered \`browse:kb-requested\` with the domain the service's document names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1): \`{domain}\` is that domain, and \`{did}\` the DID the knowledge base names the service's agent by.
--
-- protocol\/specs\/src\/service-telemetry\/messages.json, \/logged\/0\/fields\/did.
serviceTelemetryMessagesLoggedConfirmedFieldsDid :: Text -> Text
serviceTelemetryMessagesLoggedConfirmedFieldsDid did = did

-- | An attribute of the resource the services' spans and metrics are exported under. Its value when nothing says another, with \`{service}\` the service's name.
--
-- protocol\/specs\/src\/service-telemetry\/telemetry.json, \/resource\/0\/default.
serviceTelemetryTelemetryResourceServiceName :: Text -> Text
serviceTelemetryTelemetryResourceServiceName service = "xynolog-" <> service

-- | A rebuild of anchored text that could not do every resource it set out to (SMELTER.md § Rebuild): \`{failed}\` is how many it could not do, and \`{total}\` how many it set out to do, each in decimal digits.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/refusals\/0\/message.
smelterMessagesRefusalsRebuildIncomplete :: Text -> Text -> Text
smelterMessagesRefusalsRebuildIncomplete failed total = failed <> " of " <> total <> " resources failed to re-anchor: see the Smelter's log"

-- | A resource the Smelter decided not to index (SMELTER.md § What it decides): \`{resourceId}\` is the resource, \`{reason}\` the \`reason\` its \`smelt:settled\` carries, \`{mediaType}\` the media type its bytes were read as, and \`{checksum}\` the checksum of those bytes.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/logged\/0\/fields\/resourceId.
smelterMessagesLoggedNotIndexedFieldsResourceId :: Text -> Text
smelterMessagesLoggedNotIndexedFieldsResourceId resourceId = resourceId

-- | A resource the Smelter decided not to index (SMELTER.md § What it decides): \`{resourceId}\` is the resource, \`{reason}\` the \`reason\` its \`smelt:settled\` carries, \`{mediaType}\` the media type its bytes were read as, and \`{checksum}\` the checksum of those bytes.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/logged\/0\/fields\/reason.
smelterMessagesLoggedNotIndexedFieldsReason :: Text -> Text
smelterMessagesLoggedNotIndexedFieldsReason reason = reason

-- | A resource the Smelter decided not to index (SMELTER.md § What it decides): \`{resourceId}\` is the resource, \`{reason}\` the \`reason\` its \`smelt:settled\` carries, \`{mediaType}\` the media type its bytes were read as, and \`{checksum}\` the checksum of those bytes.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/logged\/0\/fields\/contentType.
smelterMessagesLoggedNotIndexedFieldsContentType :: Text -> Text
smelterMessagesLoggedNotIndexedFieldsContentType mediaType = mediaType

-- | A resource the Smelter decided not to index (SMELTER.md § What it decides): \`{resourceId}\` is the resource, \`{reason}\` the \`reason\` its \`smelt:settled\` carries, \`{mediaType}\` the media type its bytes were read as, and \`{checksum}\` the checksum of those bytes.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/logged\/0\/fields\/contentChecksum.
smelterMessagesLoggedNotIndexedFieldsContentChecksum :: Text -> Text
smelterMessagesLoggedNotIndexedFieldsContentChecksum checksum = checksum

-- | A resource whose bytes the Smelter could not read (SMELTER.md § What it decides): \`{resourceId}\` is the resource. \`error\` says why.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/logged\/1\/fields\/resourceId.
smelterMessagesLoggedContentUnreadFieldsResourceId :: Text -> Text
smelterMessagesLoggedContentUnreadFieldsResourceId resourceId = resourceId

-- | An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): \`{resourceId}\` is the event's resource, \`{provider}\` the provider's \`type\` (EmbeddingConfig), \`{model}\` the model it was asked for, and \`{status}\` the status it answered with. \`slice\` is which request of the batch it was, and \`error\` says why.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/logged\/2\/fields\/resourceId.
smelterMessagesLoggedEventFailedFieldsResourceId :: Text -> Text
smelterMessagesLoggedEventFailedFieldsResourceId resourceId = resourceId

-- | An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): \`{resourceId}\` is the event's resource, \`{provider}\` the provider's \`type\` (EmbeddingConfig), \`{model}\` the model it was asked for, and \`{status}\` the status it answered with. \`slice\` is which request of the batch it was, and \`error\` says why.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/logged\/2\/fields\/provider.
smelterMessagesLoggedEventFailedFieldsProvider :: Text -> Text
smelterMessagesLoggedEventFailedFieldsProvider provider = provider

-- | An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): \`{resourceId}\` is the event's resource, \`{provider}\` the provider's \`type\` (EmbeddingConfig), \`{model}\` the model it was asked for, and \`{status}\` the status it answered with. \`slice\` is which request of the batch it was, and \`error\` says why.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/logged\/2\/fields\/model.
smelterMessagesLoggedEventFailedFieldsModel :: Text -> Text
smelterMessagesLoggedEventFailedFieldsModel model = model

-- | An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): \`{resourceId}\` is the event's resource, \`{provider}\` the provider's \`type\` (EmbeddingConfig), \`{model}\` the model it was asked for, and \`{status}\` the status it answered with. \`slice\` is which request of the batch it was, and \`error\` says why.
--
-- protocol\/specs\/src\/smelter\/messages.json, \/logged\/2\/fields\/status.
smelterMessagesLoggedEventFailedFieldsStatus :: Text -> Text
smelterMessagesLoggedEventFailedFieldsStatus status = status

-- | A frame on a channel of the record that carries no recorded event (WEAVER.md § What it follows): \`{channel}\` is the channel. \`error\` says why it carries none.
--
-- protocol\/specs\/src\/weaver\/messages.json, \/logged\/0\/fields\/channel.
weaverMessagesLoggedFrameUnrecordedFieldsChannel :: Text -> Text
weaverMessagesLoggedFrameUnrecordedFieldsChannel channel = channel

-- | A resource of the catalog that the graph does not have (WEAVER.md § Reconcile), before it is healed: \`{resourceId}\` is the resource.
--
-- protocol\/specs\/src\/weaver\/messages.json, \/logged\/1\/fields\/resourceId.
weaverMessagesLoggedDivergentMissingNodeFieldsResourceId :: Text -> Text
weaverMessagesLoggedDivergentMissingNodeFieldsResourceId resourceId = resourceId

-- | A resource of the catalog whose archived flag in the graph is not the record's (WEAVER.md § Reconcile), before it is healed: \`{resourceId}\` is the resource.
--
-- protocol\/specs\/src\/weaver\/messages.json, \/logged\/2\/fields\/resourceId.
weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId :: Text -> Text
weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId resourceId = resourceId

-- | A resource of the catalog whose entity types in the graph are not the record's (WEAVER.md § Reconcile), before it is healed: \`{resourceId}\` is the resource.
--
-- protocol\/specs\/src\/weaver\/messages.json, \/logged\/3\/fields\/resourceId.
weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId :: Text -> Text
weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId resourceId = resourceId

-- | A resource of the catalog of which the graph and the record do not hold the same annotations (WEAVER.md § Reconcile), before it is healed: \`{resourceId}\` is the resource.
--
-- protocol\/specs\/src\/weaver\/messages.json, \/logged\/4\/fields\/resourceId.
weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId :: Text -> Text
weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId resourceId = resourceId

-- | A resource of the catalog with an annotation in the graph whose creator the record does not state (WEAVER.md § Reconcile), before it is healed: \`{resourceId}\` is the resource.
--
-- protocol\/specs\/src\/weaver\/messages.json, \/logged\/5\/fields\/resourceId.
weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId :: Text -> Text
weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId resourceId = resourceId

-- | A resource of the catalog with an annotation in the graph that is not what the graph is to hold of the record's (WEAVER.md § Reconcile), before it is healed: \`{resourceId}\` is the resource.
--
-- protocol\/specs\/src\/weaver\/messages.json, \/logged\/6\/fields\/resourceId.
weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId :: Text -> Text
weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId resourceId = resourceId

-- | A \`weave:rebuild\` whose payload is not its channel's (WEAVER.md § Rebuild): \`{fault}\` is the payload's first fault, in the words TRANSPORT-CONTRACT.md § Identity says a fault in.
--
-- protocol\/specs\/src\/weaver\/messages.json, \/logged\/7\/fields\/error.
weaverMessagesLoggedRebuildMalformedFieldsError :: Text -> Text
weaverMessagesLoggedRebuildMalformedFieldsError fault = fault

-- | \`XYNOLOG\_OIDC\_CLIENT\_KEY\` is unset or empty.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/4\/refusal.
workerMessagesBootKeyUnset :: Text
workerMessagesBootKeyUnset = "XYNOLOG_OIDC_CLIENT_KEY is not set in the worker's environment: a worker signs in as a service account"

-- | \`XYNOLOG\_OIDC\_CLIENT\_KEY\` is not a PEM private key the service can read without a passphrase.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/5\/refusal.
workerMessagesBootKeyUnreadable :: Text
workerMessagesBootKeyUnreadable = "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an unencrypted PEM private key"

-- | \`XYNOLOG\_OIDC\_CLIENT\_KEY\` is a private key that is not RSA.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/6\/refusal.
workerMessagesBootKeyNotRsa :: Text
workerMessagesBootKeyNotRsa = "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an RSA key: a worker signs its assertions with RS256"

-- | An engine names, by its \`apiKeyEnv\`, a variable that is unset or empty: \`{knowledgeBase}\` is the index of its knowledge base in \`knowledgeBases\`, and \`{engine}\` its index in that one's \`engines\`, each in decimal digits.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/7\/refusal.
workerMessagesBootApiKeyUnset :: Text -> Text -> Text
workerMessagesBootApiKeyUnset knowledgeBase engine = "knowledgeBases[" <> knowledgeBase <> "].engines[" <> engine <> "].apiKeyEnv names a variable that is not set in the worker's environment"

-- | An engine whose provider always takes a key (definitions\/tables\/inference\/provider\_keys.ml) names no variable for one by its \`apiKeyEnv\`: \`{knowledgeBase}\` is the index of its knowledge base in \`knowledgeBases\`, and \`{engine}\` its index in that one's \`engines\`, each in decimal digits, \`{provider}\` its provider, and \`{refused}\` \`factory\`'s \`key-required\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/8\/refusal.
workerMessagesBootApiKeyUnnamed :: Text -> Text -> Text -> Text -> Text
workerMessagesBootApiKeyUnnamed knowledgeBase engine provider refused = "knowledgeBases[" <> knowledgeBase <> "].engines[" <> engine <> "].apiKeyEnv is not stated, and knowledgeBases[" <> knowledgeBase <> "].engines[" <> engine <> "].engine.provider is " <> provider <> ": " <> refused

-- | An engine whose client is made with what the model catalogue says of its model, where the file \`modelCatalogue\` names cannot be read or states nothing of the model: \`{catalogue}\` is \`modelCatalogue\`, \`{knowledgeBase}\` the index of the engine's knowledge base in \`knowledgeBases\`, and \`{engine}\` its index in that one's \`engines\`, each in decimal digits, and \`{refused}\` \`factory\`'s \`catalogue-unreadable\` or \`catalogue-lacks-model\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/9\/refusal.
workerMessagesBootCatalogueRefused :: Text -> Text -> Text -> Text -> Text
workerMessagesBootCatalogueRefused catalogue knowledgeBase engine refused = "modelCatalogue names " <> catalogue <> ", which does not serve knowledgeBases[" <> knowledgeBase <> "].engines[" <> engine <> "]: " <> refused

-- | An engine of a provider the implementation makes no client of: \`{knowledgeBase}\` is the index of its knowledge base in \`knowledgeBases\`, and \`{engine}\` its index in that one's \`engines\`, each in decimal digits, \`{provider}\` its provider, and \`{refused}\` \`factory\`'s \`not-made\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/10\/refusal.
workerMessagesBootProviderUnmade :: Text -> Text -> Text -> Text -> Text
workerMessagesBootProviderUnmade knowledgeBase engine provider refused = "knowledgeBases[" <> knowledgeBase <> "].engines[" <> engine <> "].engine.provider is " <> provider <> ": " <> refused

-- | Two of \`knowledgeBases\` name one \`domain\`: \`{later}\` is the index of the later, and \`{earlier}\` of the earlier, each in decimal digits.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/11\/refusal.
workerMessagesBootDomainTwice :: Text -> Text -> Text
workerMessagesBootDomainTwice later earlier = "knowledgeBases[" <> later <> "].domain is the domain of knowledgeBases[" <> earlier <> "]: a worker serves a knowledge base once"

-- | Every knowledge base refused the service before any was confirmed.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/12\/refusal.
workerMessagesBootNoneAdmits :: Text
workerMessagesBootNoneAdmits = "No knowledge base admits this worker: each of its knowledgeBases refused it"

-- | The service cannot listen on its \`port\`: \`{port}\` is the port, in decimal digits, and \`{why}\` the system's reason, which varies.
--
-- protocol\/specs\/src\/worker\/messages.json, \/boot\/13\/refusal.
workerMessagesBootCannotListen :: Text -> Text -> Text
workerMessagesBootCannotListen port why = "Cannot listen on port " <> port <> ": " <> why

-- | How an error names the job, by its type, as \`{job}\`: \`{motivation}\` is a mark job's motivation.
--
-- protocol\/specs\/src\/worker\/messages.json, \/job\/mark.
workerMessagesJobMark :: Text -> Text
workerMessagesJobMark motivation = "mark (" <> motivation <> ")"

-- | A job on a resource whose media type has no text the worker can read: \`{resourceId}\` is the resource, and \`{mediaType}\` its media type.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/0\/error.
workerMessagesErrorsUnextractable :: Text -> Text -> Text -> Text
workerMessagesErrorsUnextractable job resourceId mediaType = "Cannot run " <> job <> " on resource " <> resourceId <> ": media type '" <> mediaType <> "' has no extractable text to analyze"

-- | A job on a resource whose anchored text the Smelter has not yet settled: \`{resourceId}\` is the resource.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/1\/error.
workerMessagesErrorsNotSettled :: Text -> Text
workerMessagesErrorsNotSettled resourceId = "Anchored text not yet derived for resource " <> resourceId <> " \x2014\& Smelter has not settled; retrying"

-- | A job on a resource the anchored-text consult declines: \`{resourceId}\` is the resource, and \`{declined}\` what the consult answered, \`no-map\` or \`unknown\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/2\/error.
workerMessagesErrorsAnchoredDeclined :: Text -> Text -> Text -> Text
workerMessagesErrorsAnchoredDeclined job resourceId declined = "Cannot run " <> job <> " on resource " <> resourceId <> ": anchored-text consult returned '" <> declined <> "'"

-- | A job of a motivation the engine that took it does not serve.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/3\/error.
workerMessagesErrorsNotServed :: Text -> Text
workerMessagesErrorsNotServed job = "Worker not configured for job: " <> job

-- | A tagging job handed over without the schema it names.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/4\/error.
workerMessagesErrorsNoProcessor :: Text -> Text
workerMessagesErrorsNoProcessor job = "No processor for job: " <> job

-- | A model whose window leaves a piece 64 tokens or fewer: \`{contextTokens}\` is the window, \`{scaffoldTokens}\` the tokens of the prompt without its piece, and \`{inputBudget}\` what is left, each in decimal digits.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/5\/error.
workerMessagesErrorsWindowTooSmall :: Text -> Text -> Text -> Text
workerMessagesErrorsWindowTooSmall contextTokens scaffoldTokens inputBudget = "Inference window too small for detection: context " <> contextTokens <> " tokens minus scaffold " <> scaffoldTokens <> " leaves an input budget of " <> inputBudget <> " (need > 64). Use a model with a larger context window or reduce the prompt scaffold."

-- | An Ollama engine's generation refused: \`{status}\` is the status, and \`{body}\` the body, as it was sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/6\/error.
workerMessagesErrorsOllamaRefused :: Text -> Text -> Text
workerMessagesErrorsOllamaRefused status body = "Ollama API error (" <> status <> "): " <> body

-- | An Anthropic engine's request refused: \`{said}\` is \`said\`'s \`anthropic\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/7\/error.
workerMessagesErrorsAnthropicRefused :: Text -> Text
workerMessagesErrorsAnthropicRefused said = said

-- | An answer that cannot be read: \`{detail}\` is one of \`details\`, and \`{stopReason}\` why the model stopped, \`end\_turn\` where an Ollama engine's says \`stop\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/8\/error.
workerMessagesErrorsUnreadable :: Text -> Text -> Text
workerMessagesErrorsUnreadable detail stopReason = "Structured response could not be read: " <> detail <> " (stop_reason: " <> stopReason <> ")"

-- | A refusal whose stated wait is over 120 seconds: \`{failure}\` is the refusal's error, \`anthropic-refused\` or \`anthropic-limits-refused\`, and \`{said}\` one of \`waits\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/9\/error.
workerMessagesErrorsWaitStated :: Text -> Text -> Text
workerMessagesErrorsWaitStated failure said = failure <> "; the provider said to wait (" <> said <> "), which is longer than the 120 seconds this driver waits"

-- | An answer the provider withheld, an Anthropic \`stop\_reason\` of \`refusal\`: \`{why}\` is made of \`stopDetails\`' parts, each where its situation holds. A streamed answer states its \`stop\_details\` on its \`message\_delta\` event, beside its \`stop\_reason\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/10\/error.
workerMessagesErrorsWithheld :: Text -> Text
workerMessagesErrorsWithheld why = "The provider withheld its answer: refusal" <> why

-- | A mark job on an Anthropic model the Models API does not report strict structured outputs for: \`{model}\` is the model.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/11\/error.
workerMessagesErrorsNoStructuredOutputs :: Text -> Text
workerMessagesErrorsNoStructuredOutputs model = "Model '" <> model <> "' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true."

-- | \`\/api\/show\` refused: \`{model}\` is the model, \`{status}\` the status, and \`{said}\` the body, as it was sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/12\/error.
workerMessagesErrorsOllamaLimitsRefused :: Text -> Text -> Text -> Text
workerMessagesErrorsOllamaLimitsRefused model status said = "Failed to discover model limits for '" <> model <> "' from Ollama's /api/show: refused with status " <> status <> ": " <> said

-- | The Models API refused: \`{model}\` is the model, \`{status}\` the status, and \`{said}\` what \`anthropic-refused\` says of the refusal.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/13\/error.
workerMessagesErrorsAnthropicLimitsRefused :: Text -> Text -> Text -> Text
workerMessagesErrorsAnthropicLimitsRefused model status said = "Failed to discover model limits for '" <> model <> "' from the Models API: refused with status " <> status <> ": " <> said

-- | \`\/api\/show\` answered with no context length: \`{model}\` is the model.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/14\/error.
workerMessagesErrorsNoContextLength :: Text -> Text
workerMessagesErrorsNoContextLength model = "/api/show reports no context length for '" <> model <> "'"

-- | The Models API answered without a \`max\_input\_tokens\` or without a \`max\_tokens\`, or with either null: \`{model}\` is the model.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/15\/error.
workerMessagesErrorsNoCeilings :: Text -> Text
workerMessagesErrorsNoCeilings model = "Models API reports no context/output ceilings for '" <> model <> "'"

-- | A request that learns an Anthropic model's limits that ended with no answer and no status on every asking, as a connection that ends unanswered does: \`{model}\` is the model.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/16\/error.
workerMessagesErrorsAnthropicLimitsUnanswered :: Text -> Text
workerMessagesErrorsAnthropicLimitsUnanswered model = "Failed to discover model limits for '" <> model <> "' from the Models API"

-- | A yield job for a media type the worker does not generate: \`{mediaType}\` is the job's \`outputMediaType\`, and \`{generatable}\` each media type definitions\/tables\/media\_types\/registry.ml says is generatable, in its order, joined by \` or \`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/17\/error.
workerMessagesErrorsUnsupportedOutput :: Text -> Text -> Text
workerMessagesErrorsUnsupportedOutput mediaType generatable = "Unsupported outputMediaType for generation: " <> mediaType <> ". Generation produces " <> generatable <> "."

-- | A generation on an Ollama engine whose prompt and length are together over its model's window, in tokens as WORKER-SERVICE.md D3 counts them, refused before it is asked: a yield job's (Y2), and any other the engine's driver is asked for, a Librarian's among them. \`{promptTokens}\` is the tokens of the prompt, \`{maxTokens}\` the tokens asked for, a yield job's \`maxTokens\`, \`{model}\` the model, and \`{contextTokens}\` its window, each number in decimal digits.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/18\/error.
workerMessagesErrorsOverWindow :: Text -> Text -> Text -> Text -> Text
workerMessagesErrorsOverWindow promptTokens maxTokens model contextTokens = "The prompt (~" <> promptTokens <> " tokens) and the " <> maxTokens <> " tokens asked for are together over the context window of '" <> model <> "' (" <> contextTokens <> " tokens)"

-- | A yield job to PDF whose model was cut off in a source that does not compile (Y12): \`{maxTokens}\` is the tokens asked for, in decimal digits, and \`{said}\` what the compiler said, which varies, or \`said\`'s \`compile-timed-out\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/19\/error.
workerMessagesErrorsPdfCutOff :: Text -> Text -> Text
workerMessagesErrorsPdfCutOff maxTokens said = "Generation stopped at the maxTokens ceiling (" <> maxTokens <> " tokens) and the cut-off Typst source does not compile \x2014\& repair cannot help; raise maxTokens. Compile error: " <> said

-- | A yield job to PDF whose source did not compile, and neither did either repair of it (Y12): \`{said}\` is what the compiler said of the last, which varies, or \`said\`'s \`compile-timed-out\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/20\/error.
workerMessagesErrorsPdfUncompiled :: Text -> Text
workerMessagesErrorsPdfUncompiled said = "Typst compilation failed after 2 repair attempts: " <> said

-- | A yield job that made a document of more than 209715200 bytes (Y14): \`{bytes}\` is how many it is, in decimal digits.
--
-- protocol\/specs\/src\/worker\/messages.json, \/errors\/21\/error.
workerMessagesErrorsOutputTooLarge :: Text -> Text
workerMessagesErrorsOutputTooLarge bytes = "Generated artifact exceeds the output byte budget: " <> bytes <> " bytes > 209715200. Refusing a runaway generation."

-- | A provider that always takes a key, given none: \`{called}\` is the provider's \`called\` in definitions\/tables\/inference\/provider\_keys.ml.
--
-- protocol\/specs\/src\/worker\/messages.json, \/factory\/0\/refused.
workerMessagesFactoryKeyRequired :: Text -> Text
workerMessagesFactoryKeyRequired called = "api_key is required for the " <> called <> " inference client"

-- | A provider whose client is made with what the model catalogue says of its model, where the catalogue's file cannot be read as one: \`{why}\` is the reader's reason, which varies.
--
-- protocol\/specs\/src\/worker\/messages.json, \/factory\/1\/refused.
workerMessagesFactoryCatalogueUnreadable :: Text -> Text
workerMessagesFactoryCatalogueUnreadable why = "the model catalogue cannot be read: " <> why

-- | A provider whose client is made with what the model catalogue says of its model, where the catalogue states nothing of that model: \`{generatedAt}\` is when the catalogue says it was made, as it says it, \`{model}\` the model, and \`{provider}\` the provider.
--
-- protocol\/specs\/src\/worker\/messages.json, \/factory\/2\/refused.
workerMessagesFactoryCatalogueLacksModel :: Text -> Text -> Text -> Text
workerMessagesFactoryCatalogueLacksModel generatedAt model provider = "the model catalogue (models.dev, " <> generatedAt <> ") states nothing of the model " <> model <> " of the provider " <> provider

-- | A provider the implementation makes no client of: \`{provider}\` is the provider.
--
-- protocol\/specs\/src\/worker\/messages.json, \/factory\/3\/refused.
workerMessagesFactoryNotMade :: Text -> Text
workerMessagesFactoryNotMade provider = "this implementation makes no client of the provider " <> provider

-- | An answer that is not JSON.
--
-- protocol\/specs\/src\/worker\/messages.json, \/details\/0\/detail.
workerMessagesDetailsNotJson :: Text
workerMessagesDetailsNotJson = "response is not valid JSON"

-- | An answer that is JSON and not an array: \`{kind}\` is what it is, \`object\`, \`string\`, \`number\`, \`boolean\` or \`null\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/details\/1\/detail.
workerMessagesDetailsNotArray :: Text -> Text
workerMessagesDetailsNotArray kind = "parsed to " <> kind <> ", not an array"

-- | An answer with no text.
--
-- protocol\/specs\/src\/worker\/messages.json, \/details\/2\/detail.
workerMessagesDetailsEmpty :: Text
workerMessagesDetailsEmpty = "response is empty"

-- | An Ollama engine's answer whose body is not a JSON object, so that it states no text and no reason the model stopped, which is then \`unknown\`.
--
-- protocol\/specs\/src\/worker\/messages.json, \/details\/3\/detail.
workerMessagesDetailsNotAnObject :: Text
workerMessagesDetailsNotAnObject = "the provider's answer is not a JSON object"

-- | A \`retry-after\` of \`{seconds}\`, as it was sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/waits\/0\/said.
workerMessagesWaitsSeconds :: Text -> Text
workerMessagesWaitsSeconds seconds = "retry-after: " <> seconds

-- | A \`retry-after-ms\` of \`{milliseconds}\`, as it was sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/waits\/1\/said.
workerMessagesWaitsMilliseconds :: Text -> Text
workerMessagesWaitsMilliseconds milliseconds = "retry-after-ms: " <> milliseconds

-- | An Anthropic engine's request refused: \`{status}\` is the refusal's status, in decimal digits, and \`{message}\` the words of its body's \`error.message\`, or the body as it was sent where it is not JSON whose \`error\` has a \`message\` that is a text.
--
-- protocol\/specs\/src\/worker\/messages.json, \/said\/0\/said.
workerMessagesSaidAnthropic :: Text -> Text -> Text
workerMessagesSaidAnthropic status message = "Anthropic API error (" <> status <> "): " <> message

-- | A PDF's source whose compile was ended (Y19), in the place of what the compiler says of one it refuses, wherever that is said: \`{seconds}\` is \`pdfCompileTimeoutMs\` in definitions\/tables\/client\/timing.ml, in seconds, in decimal digits.
--
-- protocol\/specs\/src\/worker\/messages.json, \/said\/1\/said.
workerMessagesSaidCompileTimedOut :: Text -> Text
workerMessagesSaidCompileTimedOut seconds = "error: the source was still compiling after " <> seconds <> " seconds and was stopped. Look for a loop that runs too long"

-- | The withheld answer's \`stop\_details.category\` is a text that is not empty: \`{category}\` is that text. It is null or absent where the refusal maps to no category the provider names.
--
-- protocol\/specs\/src\/worker\/messages.json, \/stopDetails\/0\/said.
workerMessagesStopDetailsCategory :: Text -> Text
workerMessagesStopDetailsCategory category = " (" <> category <> ")"

-- | The withheld answer's \`stop\_details.explanation\` is a text that is not empty: \`{explanation}\` is that text. It is null or absent where the refusal maps to no category the provider names.
--
-- protocol\/specs\/src\/worker\/messages.json, \/stopDetails\/1\/said.
workerMessagesStopDetailsExplanation :: Text -> Text
workerMessagesStopDetailsExplanation explanation = ": " <> explanation

-- | A knowledge base that refused the worker: \`{domain}\` is its domain. \`reason\` says why.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/0\/fields\/domain.
workerMessagesLoggedRefusedFieldsDomain :: Text -> Text
workerMessagesLoggedRefusedFieldsDomain domain = domain

-- | A knowledge base in trouble, which the worker starts again: \`{domain}\` is its domain. \`error\` says what the trouble was, and \`waitMs\` how long it waits, in milliseconds.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/1\/fields\/domain.
workerMessagesLoggedTroubleFieldsDomain :: Text -> Text
workerMessagesLoggedTroubleFieldsDomain domain = domain

-- | An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): \`{model}\` is the model, \`{promptLength}\` the prompt's length in code points, and \`{maxTokens}\` the tokens asked for, each number in decimal digits. \`temperature\` is the temperature asked for, and \`structured\` whether the answer is to be an array of objects.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/2\/fields\/model.
workerMessagesLoggedOllamaAskedFieldsModel :: Text -> Text
workerMessagesLoggedOllamaAskedFieldsModel model = model

-- | An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): \`{model}\` is the model, \`{promptLength}\` the prompt's length in code points, and \`{maxTokens}\` the tokens asked for, each number in decimal digits. \`temperature\` is the temperature asked for, and \`structured\` whether the answer is to be an array of objects.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/2\/fields\/promptLength.
workerMessagesLoggedOllamaAskedFieldsPromptLength :: Text -> Text
workerMessagesLoggedOllamaAskedFieldsPromptLength promptLength = promptLength

-- | An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): \`{model}\` is the model, \`{promptLength}\` the prompt's length in code points, and \`{maxTokens}\` the tokens asked for, each number in decimal digits. \`temperature\` is the temperature asked for, and \`structured\` whether the answer is to be an array of objects.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/2\/fields\/maxTokens.
workerMessagesLoggedOllamaAskedFieldsMaxTokens :: Text -> Text
workerMessagesLoggedOllamaAskedFieldsMaxTokens maxTokens = maxTokens

-- | An Ollama engine's answer that carries a \`thinking\` although it was asked with \`think: false\`, said once for the answer: \`{model}\` is the model, and \`{thinkingChars}\` the length of its \`thinking\` in code points, in decimal digits.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/3\/fields\/model.
workerMessagesLoggedOllamaThinkingFieldsModel :: Text -> Text
workerMessagesLoggedOllamaThinkingFieldsModel model = model

-- | An Ollama engine's answer that carries a \`thinking\` although it was asked with \`think: false\`, said once for the answer: \`{model}\` is the model, and \`{thinkingChars}\` the length of its \`thinking\` in code points, in decimal digits.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/3\/fields\/thinkingChars.
workerMessagesLoggedOllamaThinkingFieldsThinkingChars :: Text -> Text
workerMessagesLoggedOllamaThinkingFieldsThinkingChars thinkingChars = thinkingChars

-- | An Ollama engine's generation refused (\`ollama-refused\`): \`{model}\` is the model, \`{status}\` the status, in decimal digits, and \`{body}\` the body, as it was sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/4\/fields\/model.
workerMessagesLoggedOllamaRefusedFieldsModel :: Text -> Text
workerMessagesLoggedOllamaRefusedFieldsModel model = model

-- | An Ollama engine's generation refused (\`ollama-refused\`): \`{model}\` is the model, \`{status}\` the status, in decimal digits, and \`{body}\` the body, as it was sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/4\/fields\/status.
workerMessagesLoggedOllamaRefusedFieldsStatus :: Text -> Text
workerMessagesLoggedOllamaRefusedFieldsStatus status = status

-- | An Ollama engine's generation refused (\`ollama-refused\`): \`{model}\` is the model, \`{status}\` the status, in decimal digits, and \`{body}\` the body, as it was sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/4\/fields\/body.
workerMessagesLoggedOllamaRefusedFieldsBody :: Text -> Text
workerMessagesLoggedOllamaRefusedFieldsBody body = body

-- | An Ollama engine's answer with no text (\`details\`' \`empty\`): \`{model}\` is the model, and \`{stopReason}\` why the model stopped, as \`unreadable\` says it. \`thinkingChars\` is the length of its \`thinking\` in code points, or null where it carries none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/5\/fields\/model.
workerMessagesLoggedOllamaEmptyFieldsModel :: Text -> Text
workerMessagesLoggedOllamaEmptyFieldsModel model = model

-- | An Ollama engine's answer with no text (\`details\`' \`empty\`): \`{model}\` is the model, and \`{stopReason}\` why the model stopped, as \`unreadable\` says it. \`thinkingChars\` is the length of its \`thinking\` in code points, or null where it carries none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/5\/fields\/stopReason.
workerMessagesLoggedOllamaEmptyFieldsStopReason :: Text -> Text
workerMessagesLoggedOllamaEmptyFieldsStopReason stopReason = stopReason

-- | An Ollama engine's generation answered with text: \`{model}\` is the model, \`{textLength}\` the text's length in code points, in decimal digits, and \`{stopReason}\` why the model stopped, as \`unreadable\` says it.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/6\/fields\/model.
workerMessagesLoggedOllamaAnsweredFieldsModel :: Text -> Text
workerMessagesLoggedOllamaAnsweredFieldsModel model = model

-- | An Ollama engine's generation answered with text: \`{model}\` is the model, \`{textLength}\` the text's length in code points, in decimal digits, and \`{stopReason}\` why the model stopped, as \`unreadable\` says it.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/6\/fields\/textLength.
workerMessagesLoggedOllamaAnsweredFieldsTextLength :: Text -> Text
workerMessagesLoggedOllamaAnsweredFieldsTextLength textLength = textLength

-- | An Ollama engine's generation answered with text: \`{model}\` is the model, \`{textLength}\` the text's length in code points, in decimal digits, and \`{stopReason}\` why the model stopped, as \`unreadable\` says it.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/6\/fields\/stopReason.
workerMessagesLoggedOllamaAnsweredFieldsStopReason :: Text -> Text
workerMessagesLoggedOllamaAnsweredFieldsStopReason stopReason = stopReason

-- | An Anthropic engine's generation of text, before it is asked (WORKER-SERVICE.md D20, Y9): \`{model}\` is the model, \`{promptLength}\` the prompt's length in code points, and \`{maxTokens}\` the tokens asked for, each number in decimal digits. \`temperature\` is the temperature the caller asked for, which is not sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/7\/fields\/model.
workerMessagesLoggedAnthropicAskedFieldsModel :: Text -> Text
workerMessagesLoggedAnthropicAskedFieldsModel model = model

-- | An Anthropic engine's generation of text, before it is asked (WORKER-SERVICE.md D20, Y9): \`{model}\` is the model, \`{promptLength}\` the prompt's length in code points, and \`{maxTokens}\` the tokens asked for, each number in decimal digits. \`temperature\` is the temperature the caller asked for, which is not sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/7\/fields\/promptLength.
workerMessagesLoggedAnthropicAskedFieldsPromptLength :: Text -> Text
workerMessagesLoggedAnthropicAskedFieldsPromptLength promptLength = promptLength

-- | An Anthropic engine's generation of text, before it is asked (WORKER-SERVICE.md D20, Y9): \`{model}\` is the model, \`{promptLength}\` the prompt's length in code points, and \`{maxTokens}\` the tokens asked for, each number in decimal digits. \`temperature\` is the temperature the caller asked for, which is not sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/7\/fields\/maxTokens.
workerMessagesLoggedAnthropicAskedFieldsMaxTokens :: Text -> Text
workerMessagesLoggedAnthropicAskedFieldsMaxTokens maxTokens = maxTokens

-- | An Anthropic engine's generation of an array of objects, once its model is known to hold a reply to a schema (F13) and before it is asked (D20): \`{model}\` is the model, \`{promptLength}\` the prompt's length in code points, and \`{maxTokens}\` the tokens asked for, each number in decimal digits. \`temperature\` is the temperature the caller asked for, which is not sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/8\/fields\/model.
workerMessagesLoggedAnthropicAskedStructuredFieldsModel :: Text -> Text
workerMessagesLoggedAnthropicAskedStructuredFieldsModel model = model

-- | An Anthropic engine's generation of an array of objects, once its model is known to hold a reply to a schema (F13) and before it is asked (D20): \`{model}\` is the model, \`{promptLength}\` the prompt's length in code points, and \`{maxTokens}\` the tokens asked for, each number in decimal digits. \`temperature\` is the temperature the caller asked for, which is not sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/8\/fields\/promptLength.
workerMessagesLoggedAnthropicAskedStructuredFieldsPromptLength :: Text -> Text
workerMessagesLoggedAnthropicAskedStructuredFieldsPromptLength promptLength = promptLength

-- | An Anthropic engine's generation of an array of objects, once its model is known to hold a reply to a schema (F13) and before it is asked (D20): \`{model}\` is the model, \`{promptLength}\` the prompt's length in code points, and \`{maxTokens}\` the tokens asked for, each number in decimal digits. \`temperature\` is the temperature the caller asked for, which is not sent.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/8\/fields\/maxTokens.
workerMessagesLoggedAnthropicAskedStructuredFieldsMaxTokens :: Text -> Text
workerMessagesLoggedAnthropicAskedStructuredFieldsMaxTokens maxTokens = maxTokens

-- | An Anthropic engine's generation of text answered, whether asked with \`stream\` or not: \`{model}\` is the model, \`{textLength}\` the text's length in code points, in decimal digits, and \`{stopReason}\` its \`stop\_reason\`. \`requestId\` is the answer's \`request-id\` header, or null where it has none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/9\/fields\/model.
workerMessagesLoggedAnthropicAnsweredFieldsModel :: Text -> Text
workerMessagesLoggedAnthropicAnsweredFieldsModel model = model

-- | An Anthropic engine's generation of text answered, whether asked with \`stream\` or not: \`{model}\` is the model, \`{textLength}\` the text's length in code points, in decimal digits, and \`{stopReason}\` its \`stop\_reason\`. \`requestId\` is the answer's \`request-id\` header, or null where it has none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/9\/fields\/textLength.
workerMessagesLoggedAnthropicAnsweredFieldsTextLength :: Text -> Text
workerMessagesLoggedAnthropicAnsweredFieldsTextLength textLength = textLength

-- | An Anthropic engine's generation of text answered, whether asked with \`stream\` or not: \`{model}\` is the model, \`{textLength}\` the text's length in code points, in decimal digits, and \`{stopReason}\` its \`stop\_reason\`. \`requestId\` is the answer's \`request-id\` header, or null where it has none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/9\/fields\/stopReason.
workerMessagesLoggedAnthropicAnsweredFieldsStopReason :: Text -> Text
workerMessagesLoggedAnthropicAnsweredFieldsStopReason stopReason = stopReason

-- | An Anthropic engine's generation of an array of objects answered with one: \`{model}\` is the model, \`{items}\` how many objects it holds, in decimal digits, and \`{stopReason}\` its \`stop\_reason\`. \`requestId\` is the answer's \`request-id\` header, or null where it has none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/10\/fields\/model.
workerMessagesLoggedAnthropicAnsweredStructuredFieldsModel :: Text -> Text
workerMessagesLoggedAnthropicAnsweredStructuredFieldsModel model = model

-- | An Anthropic engine's generation of an array of objects answered with one: \`{model}\` is the model, \`{items}\` how many objects it holds, in decimal digits, and \`{stopReason}\` its \`stop\_reason\`. \`requestId\` is the answer's \`request-id\` header, or null where it has none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/10\/fields\/items.
workerMessagesLoggedAnthropicAnsweredStructuredFieldsItems :: Text -> Text
workerMessagesLoggedAnthropicAnsweredStructuredFieldsItems items = items

-- | An Anthropic engine's generation of an array of objects answered with one: \`{model}\` is the model, \`{items}\` how many objects it holds, in decimal digits, and \`{stopReason}\` its \`stop\_reason\`. \`requestId\` is the answer's \`request-id\` header, or null where it has none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/10\/fields\/stopReason.
workerMessagesLoggedAnthropicAnsweredStructuredFieldsStopReason :: Text -> Text
workerMessagesLoggedAnthropicAnsweredStructuredFieldsStopReason stopReason = stopReason

-- | An Anthropic engine's answer with no text block, or an empty one (\`details\`' \`empty\`): \`{model}\` is the model, and \`{stopReason}\` its \`stop\_reason\`. \`contentTypes\` is the \`type\` of each block of its \`content\`, in order.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/11\/fields\/model.
workerMessagesLoggedAnthropicEmptyFieldsModel :: Text -> Text
workerMessagesLoggedAnthropicEmptyFieldsModel model = model

-- | An Anthropic engine's answer with no text block, or an empty one (\`details\`' \`empty\`): \`{model}\` is the model, and \`{stopReason}\` its \`stop\_reason\`. \`contentTypes\` is the \`type\` of each block of its \`content\`, in order.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/11\/fields\/stopReason.
workerMessagesLoggedAnthropicEmptyFieldsStopReason :: Text -> Text
workerMessagesLoggedAnthropicEmptyFieldsStopReason stopReason = stopReason

-- | An answer the provider withheld (\`withheld\`): \`{model}\` is the model. \`category\` is its \`stop\_details.category\`, or null where it states none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/12\/fields\/model.
workerMessagesLoggedWithheldFieldsModel :: Text -> Text
workerMessagesLoggedWithheldFieldsModel model = model

-- | An answer the provider withheld (\`withheld\`): \`{model}\` is the model. \`category\` is its \`stop\_details.category\`, or null where it states none.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/12\/fields\/stopReason.
workerMessagesLoggedWithheldFieldsStopReason :: Text
workerMessagesLoggedWithheldFieldsStopReason = "refusal"

-- | An answer an Ollama or an Anthropic engine was asked for as an array of objects that cannot be read as one (\`unreadable\`): \`{model}\` is the model, \`{textLength}\` the length of its text in code points, in decimal digits, and \`{stopReason}\` why the model stopped, as \`unreadable\` says it. \`reason\` is the failure's words.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/13\/fields\/model.
workerMessagesLoggedUnreadableFieldsModel :: Text -> Text
workerMessagesLoggedUnreadableFieldsModel model = model

-- | An answer an Ollama or an Anthropic engine was asked for as an array of objects that cannot be read as one (\`unreadable\`): \`{model}\` is the model, \`{textLength}\` the length of its text in code points, in decimal digits, and \`{stopReason}\` why the model stopped, as \`unreadable\` says it. \`reason\` is the failure's words.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/13\/fields\/textLength.
workerMessagesLoggedUnreadableFieldsTextLength :: Text -> Text
workerMessagesLoggedUnreadableFieldsTextLength textLength = textLength

-- | An answer an Ollama or an Anthropic engine was asked for as an array of objects that cannot be read as one (\`unreadable\`): \`{model}\` is the model, \`{textLength}\` the length of its text in code points, in decimal digits, and \`{stopReason}\` why the model stopped, as \`unreadable\` says it. \`reason\` is the failure's words.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/13\/fields\/stopReason.
workerMessagesLoggedUnreadableFieldsStopReason :: Text -> Text
workerMessagesLoggedUnreadableFieldsStopReason stopReason = stopReason

-- | An engine left out of a limits answer because its limits could not be learned (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): \`{provider}\` is its provider and \`{model}\` its model. \`reason\` is the failure's words.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/14\/fields\/engine.
workerMessagesLoggedLimitsUnlearnedFieldsEngine :: Text -> Text -> Text
workerMessagesLoggedLimitsUnlearnedFieldsEngine provider model = provider <> " " <> model

-- | An engine left out of a limits answer because its limits were not learned within 1.5 seconds (WORKER-SERVICE.md M4, LIBRARIAN.md § Limits): \`{provider}\` is its provider and \`{model}\` its model.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/15\/fields\/engine.
workerMessagesLoggedLimitsLateFieldsEngine :: Text -> Text -> Text
workerMessagesLoggedLimitsLateFieldsEngine provider model = provider <> " " <> model

-- | A limits answer the bus did not take, after which the service goes on answering: \`{operation}\` is the request's channel, \`job:limits-requested\`, \`match:limits-requested\` or \`gather:limits-requested\`. \`error\` is the failure's words.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/16\/fields\/operation.
workerMessagesLoggedLimitsUnsentFieldsOperation :: Text -> Text
workerMessagesLoggedLimitsUnsentFieldsOperation operation = operation

-- | A PDF's source the compiler refused, handed back to the model (Y12): \`{attempt}\` is which repair it is, \`1\` or \`2\`. \`error\` is what the compiler said, or its first 500 code points.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/17\/fields\/attempt.
workerMessagesLoggedPdfRepairedFieldsAttempt :: Text -> Text
workerMessagesLoggedPdfRepairedFieldsAttempt attempt = attempt

-- | A PDF whose source compiles, and does not with each claim's end marked, so that it is uploaded without its citations (Y13): \`{citations}\` is how many there were, in decimal digits. \`error\` is what the compiler said, or its first 500 code points.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/18\/fields\/citations.
workerMessagesLoggedCitationsUnmarkedFieldsCitations :: Text -> Text
workerMessagesLoggedCitationsUnmarkedFieldsCitations citations = citations

-- | A citation of a PDF the compiler gives no point for (Y13): \`{citedResourceId}\` is the resource it cites. \`exactPreview\` is its claim, or the claim's first 80 code points.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/19\/fields\/citedResourceId.
workerMessagesLoggedCitationUnlandedFieldsCitedResourceId :: Text -> Text
workerMessagesLoggedCitationUnlandedFieldsCitedResourceId citedResourceId = citedResourceId

-- | A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): \`{jobId}\` is the job, \`{resourceId}\` the PDF's resource, and \`{citations}\` how many there were, in decimal digits. \`reason\` says why: the answer's \`declined\`, or its \`kind\` where it states none, or the failure's words where the asking failed.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/20\/fields\/jobId.
workerMessagesLoggedPdfTextAbsentFieldsJobId :: Text -> Text
workerMessagesLoggedPdfTextAbsentFieldsJobId jobId = jobId

-- | A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): \`{jobId}\` is the job, \`{resourceId}\` the PDF's resource, and \`{citations}\` how many there were, in decimal digits. \`reason\` says why: the answer's \`declined\`, or its \`kind\` where it states none, or the failure's words where the asking failed.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/20\/fields\/resourceId.
workerMessagesLoggedPdfTextAbsentFieldsResourceId :: Text -> Text
workerMessagesLoggedPdfTextAbsentFieldsResourceId resourceId = resourceId

-- | A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): \`{jobId}\` is the job, \`{resourceId}\` the PDF's resource, and \`{citations}\` how many there were, in decimal digits. \`reason\` says why: the answer's \`declined\`, or its \`kind\` where it states none, or the failure's words where the asking failed.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/20\/fields\/citations.
workerMessagesLoggedPdfTextAbsentFieldsCitations :: Text -> Text
workerMessagesLoggedPdfTextAbsentFieldsCitations citations = citations

-- | A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): \`{jobId}\` is the job, \`{resourceId}\` the PDF's resource, \`{citedResourceId}\` the resource it cites, and \`{landedPage}\` the page the compiler says, in decimal digits. \`exactPreview\` is the claim, or its first 80 code points.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/21\/fields\/jobId.
workerMessagesLoggedCitationUnfoundFieldsJobId :: Text -> Text
workerMessagesLoggedCitationUnfoundFieldsJobId jobId = jobId

-- | A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): \`{jobId}\` is the job, \`{resourceId}\` the PDF's resource, \`{citedResourceId}\` the resource it cites, and \`{landedPage}\` the page the compiler says, in decimal digits. \`exactPreview\` is the claim, or its first 80 code points.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/21\/fields\/resourceId.
workerMessagesLoggedCitationUnfoundFieldsResourceId :: Text -> Text
workerMessagesLoggedCitationUnfoundFieldsResourceId resourceId = resourceId

-- | A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): \`{jobId}\` is the job, \`{resourceId}\` the PDF's resource, \`{citedResourceId}\` the resource it cites, and \`{landedPage}\` the page the compiler says, in decimal digits. \`exactPreview\` is the claim, or its first 80 code points.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/21\/fields\/citedResourceId.
workerMessagesLoggedCitationUnfoundFieldsCitedResourceId :: Text -> Text
workerMessagesLoggedCitationUnfoundFieldsCitedResourceId citedResourceId = citedResourceId

-- | A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): \`{jobId}\` is the job, \`{resourceId}\` the PDF's resource, \`{citedResourceId}\` the resource it cites, and \`{landedPage}\` the page the compiler says, in decimal digits. \`exactPreview\` is the claim, or its first 80 code points.
--
-- protocol\/specs\/src\/worker\/messages.json, \/logged\/21\/fields\/landedPage.
workerMessagesLoggedCitationUnfoundFieldsLandedPage :: Text -> Text
workerMessagesLoggedCitationUnfoundFieldsLandedPage landedPage = landedPage
