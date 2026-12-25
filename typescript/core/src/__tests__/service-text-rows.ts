// Generated from the services' tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/service_texts/typescript.ml)

import {
  archivistLayoutEventStreamPath,
  archivistLayoutEventFileName,
  archivistLayoutViewPath,
  archivistLayoutStorageUriIndexPath,
  archivistLayoutAnchoredTextEntryPath,
  archivistMessagesBootNoProjectFile,
  archivistMessagesBootNotACheckout,
  archivistMessagesBootGatewaySilent,
  archivistMessagesBootGatewayElsewhere,
  archivistMessagesUnsentTooLarge,
  archivistMessagesUnsentNotSent,
  archivistMessagesRefusalsUncitedWorker,
  archivistMessagesRefusalsUnassignedJob,
  archivistMessagesRefusalsNotTheHolder,
  archivistMessagesRefusalsSourcelessCreate,
  archivistMessagesRefusalsAnnotationWithProvenance,
  archivistMessagesRefusalsNotAnnotatable,
  archivistMessagesRefusalsUpdateNotTheDisplay,
  archivistMessagesRefusalsStorageUriScheme,
  archivistMessagesRefusalsStorageUriOutside,
  archivistMessagesRefusalsStorageUriHidden,
  archivistMessagesRefusalsChecksumMismatch,
  archivistMessagesRefusalsEntityTypeNotRegistered,
  archivistMessagesRefusalsResourceNotFound,
  archivistMessagesRefusalsAnnotatedResourceNotFound,
  archivistMessagesRefusalsAnnotationNotFound,
  archivistMessagesRefusalsPathEscapes,
  archivistMessagesRefusalsPathNotFound,
  archivistMessagesRefusalsCloneSourceNotFound,
  archivistMessagesRefusalsCloneContentNotFound,
  archivistMessagesRefusalsInvalidToken,
  archivistMessagesRefusalsTokenExpired,
  archivistMessagesRefusalsTokenSourceNotFound,
  archivistMessagesHttpStreamListingFailed,
  archivistMessagesHttpEventsBadRequest,
  archivistMessagesHttpEventReadFailed,
  archivistMessagesHttpContentReadFailed,
  archivistMessagesHttpContentNoResource,
  archivistMessagesHttpContentNoRepresentation,
  archivistMessagesHttpContentNoChecksum,
  archivistMessagesHttpContentRangeNotSatisfiable,
  archivistMessagesHttpJsonldNotFound,
  archivistMessagesHttpAnnotationsNotFound,
  archivistMessagesHttpAnchoredTextReadFailed,
  archivistMessagesHttpAnchoredTextNotAWrite,
  archivistMessagesHttpAnchoredTextWriteNotFound,
  archivistMessagesHttpAnchoredTextStoredNotFound,
  archivistMessagesHttpAnchoredTextNoEntry,
  archivistMessagesHttpUploadUnattributed,
  archivistMessagesHttpUploadNotMultipart,
  archivistMessagesHttpUploadUnsupportedMedia,
  archivistMessagesHttpUploadKeyReused,
  archivistMessagesHttpUploadRefused,
  archivistMessagesHttpRepresentationUnattributed,
  archivistMessagesHttpRepresentationNotMultipart,
  archivistMessagesHttpRepresentationUnsupportedMedia,
  archivistMessagesHttpRepresentationNoResource,
  archivistMessagesHttpRepresentationRefused,
  archivistMessagesHttpUploadPlaceInvalid,
  archivistMessagesHttpUploadPlaceTaken,
  archivistMessagesHttpRepresentationPlaceInvalid,
  archivistMessagesHttpRepresentationPlaceTaken,
  archivistMessagesLoggedNotAnEventFieldsWhat,
  dispatcherMessagesRefusalsCreateWithoutUser,
  dispatcherMessagesRefusalsEntityTypeNotRegistered,
  dispatcherMessagesRefusalsTagSchemaNotRegistered,
  dispatcherMessagesRefusalsYieldParameter,
  dispatcherMessagesRefusalsNotAWorker,
  dispatcherMessagesRefusalsNonePending,
  dispatcherMessagesRefusalsClaimWithoutUser,
  dispatcherMessagesRefusalsCancelWithoutUser,
  dispatcherMessagesRefusalsJobNotFound,
  dispatcherMessagesRefusalsListTooLarge,
  dispatcherMessagesRefusalsListNotSent,
  dispatcherMessagesErrorsPresumedDead,
  gatewayMediaTokenClaimsIss,
  gatewayMediaTokenClaimsSub,
  gatewayMessagesMessagesNoCredential,
  gatewayMessagesMessagesRefusedToken,
  gatewayMessagesMessagesRefusedMediaToken,
  gatewayMessagesMessagesRefusalRate,
  gatewayMessagesMessagesNotJson,
  gatewayMessagesMessagesNoIdempotencyKey,
  gatewayMessagesMessagesIdempotencyKeyNotText,
  gatewayMessagesMessagesIdempotencyKeyLength,
  gatewayMessagesMessagesUnknownChannel,
  gatewayMessagesMessagesNotEmitted,
  gatewayMessagesMessagesEmitForbidden,
  gatewayMessagesMessagesInvalidPayload,
  gatewayMessagesMessagesCorrelationWithoutClient,
  gatewayMessagesMessagesNoSubscription,
  gatewayMessagesMessagesDuplicateScope,
  gatewayMessagesMessagesNotFound,
  gatewayMessagesMessagesResourceNotFound,
  gatewayMessagesMessagesRepresentationNotFound,
  gatewayMessagesMessagesCorrelationClaimed,
  gatewayMessagesMessagesTooLarge,
  gatewayMessagesMessagesIdempotencyKeyReused,
  gatewayMessagesMessagesEmitRate,
  gatewayMessagesMessagesUnansweredRequests,
  gatewayMessagesMessagesStreams,
  gatewayMessagesMessagesInternal,
  gatewayMessagesMessagesContentStoreUnavailable,
  gatewayMessagesMessagesPlaneUnavailable,
  gatewayMessagesMessagesCapacity,
  gatewayMessagesFailuresPeerUnavailable,
  gatewayMessagesChallengesNoCredential,
  gatewayMessagesChallengesRefused,
  librarianMessagesBootGraphInMemory,
  librarianMessagesBootVectorsInMemory,
  librarianMessagesBootSettleTooLong,
  librarianMessagesBootServiceAccountUnset,
  librarianMessagesBootSecretUnset,
  librarianMessagesBootApiKeyUnnamed,
  librarianMessagesBootCatalogueRefused,
  librarianMessagesBootProviderUnmade,
  librarianMessagesBootSchemaUnheld,
  librarianMessagesFailuresBusy,
  librarianMessagesLoggedSchemaUnansweredFieldsActor,
  librarianMessagesLoggedSchemaUnansweredFieldsModel,
  librarianMessagesLoggedRequestMalformedFieldsChannel,
  librarianMessagesLoggedRequestMalformedFieldsFault,
  librarianMessagesLoggedSignalMalformedFieldsChannel,
  librarianMessagesLoggedSignalMalformedFieldsFault,
  librarianMessagesLoggedViewUnreadFieldsResourceId,
  librarianMessagesLoggedPreviewUnreadFieldsResourceId,
  librarianMessagesLoggedReplyUnsentFieldsChannel,
  librarianMessagesLoggedFailureUnsentFieldsChannel,
  librarianMessagesLoggedNeighboursFromViewsFieldsCount,
  librarianMessagesLoggedVectorHitsFromViewsFieldsCount,
  librarianMessagesLoggedTextHitsFromViewsFieldsCount,
  librarianMessagesLoggedTextScoresFieldsChunkHits,
  librarianMessagesLoggedTextScoresFieldsResources,
  librarianMessagesLoggedTextScoresFieldsAboveFloor,
  librarianMessagesLoggedTextScoresFieldsBelowFloor,
  librarianMessagesLoggedGraphBehindFieldsResourceId,
  librarianMessagesLoggedGraphBehindFieldsLastSequence,
  librarianMessagesLoggedIndexUnsettledFieldsResourceId,
  librarianMessagesLoggedCitationsSoughtFieldsResourceId,
  librarianMessagesLoggedCitationsSoughtFieldsMotivation,
  librarianMessagesLoggedCitingFromViewFieldsResourceId,
  librarianMessagesLoggedCitingUndescribedFieldsResourceId,
  serviceEnvironmentBootRefusalsLine,
  serviceEnvironmentBootRefusalsRefusalsUnnamed,
  serviceEnvironmentBootRefusalsRefusalsUnreadable,
  serviceEnvironmentBootRefusalsRefusalsNotJson,
  serviceEnvironmentBootRefusalsRefusalsInvalid,
  serviceEnvironmentBootRefusalsRefusalsNoServiceAccount,
  serviceEnvironmentBootRefusalsRefusalsUnset,
  serviceTelemetryLogLinesLoggerSimple,
  serviceTelemetryLogLinesSupervisorLine,
  serviceTelemetryLogLinesSupervisorCounted,
  serviceTelemetryMessagesLoggedConfirmedFieldsDomain,
  serviceTelemetryMessagesLoggedConfirmedFieldsDid,
  serviceTelemetryTelemetryResourceServiceName,
  smelterMessagesRefusalsRebuildIncomplete,
  smelterMessagesLoggedNotIndexedFieldsResourceId,
  smelterMessagesLoggedNotIndexedFieldsReason,
  smelterMessagesLoggedNotIndexedFieldsContentType,
  smelterMessagesLoggedNotIndexedFieldsContentChecksum,
  smelterMessagesLoggedContentUnreadFieldsResourceId,
  smelterMessagesLoggedEventFailedFieldsResourceId,
  smelterMessagesLoggedEventFailedFieldsProvider,
  smelterMessagesLoggedEventFailedFieldsModel,
  smelterMessagesLoggedEventFailedFieldsStatus,
  weaverMessagesLoggedFrameUnrecordedFieldsChannel,
  weaverMessagesLoggedDivergentMissingNodeFieldsResourceId,
  weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId,
  weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId,
  weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId,
  weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId,
  weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId,
  weaverMessagesLoggedRebuildMalformedFieldsError,
  workerMessagesBootKeyUnset,
  workerMessagesBootKeyUnreadable,
  workerMessagesBootKeyNotRsa,
  workerMessagesBootApiKeyUnset,
  workerMessagesBootApiKeyUnnamed,
  workerMessagesBootCatalogueRefused,
  workerMessagesBootProviderUnmade,
  workerMessagesBootDomainTwice,
  workerMessagesBootNoneAdmits,
  workerMessagesBootCannotListen,
  workerMessagesJobMark,
  workerMessagesErrorsUnextractable,
  workerMessagesErrorsNotSettled,
  workerMessagesErrorsAnchoredDeclined,
  workerMessagesErrorsNotServed,
  workerMessagesErrorsNoProcessor,
  workerMessagesErrorsWindowTooSmall,
  workerMessagesErrorsRefused,
  workerMessagesErrorsGenerationUnanswered,
  workerMessagesErrorsGenerationFailed,
  workerMessagesErrorsUnreadable,
  workerMessagesErrorsWaitStated,
  workerMessagesErrorsWithheld,
  workerMessagesErrorsNoStructuredOutputs,
  workerMessagesErrorsCatalogueNoStructuredOutputs,
  workerMessagesErrorsLimitsRefused,
  workerMessagesErrorsLimitsUnanswered,
  workerMessagesErrorsLimitsUnstated,
  workerMessagesErrorsUnsupportedOutput,
  workerMessagesErrorsOverWindow,
  workerMessagesErrorsPdfCutOff,
  workerMessagesErrorsPdfUncompiled,
  workerMessagesErrorsOutputTooLarge,
  workerMessagesFactoryKeyRequired,
  workerMessagesFactoryCatalogueUnreadable,
  workerMessagesFactoryCatalogueLacksModel,
  workerMessagesFactoryEffortUnsendable,
  workerMessagesFactoryNotMade,
  workerMessagesFactoryUnready,
  workerMessagesDetailsNotJson,
  workerMessagesDetailsNotArray,
  workerMessagesDetailsEmpty,
  workerMessagesDetailsNotAnObject,
  workerMessagesDetailsSeveral,
  workerMessagesDetailsNoElements,
  workerMessagesWaitsSeconds,
  workerMessagesWaitsMilliseconds,
  workerMessagesWaitsDelay,
  workerMessagesSaidLimitsFromOllama,
  workerMessagesSaidLimitsFromAnthropic,
  workerMessagesSaidLimitsFromGoogle,
  workerMessagesSaidLimitsFromTogether,
  workerMessagesSaidCompileTimedOut,
  workerMessagesStopDetailsCategory,
  workerMessagesStopDetailsPromptBlocked,
  workerMessagesStopDetailsExplanation,
  workerMessagesLoggedRefusedFieldsDomain,
  workerMessagesLoggedTroubleFieldsDomain,
  workerMessagesLoggedOllamaAskedFieldsModel,
  workerMessagesLoggedOllamaAskedFieldsPromptLength,
  workerMessagesLoggedOllamaAskedFieldsMaxTokens,
  workerMessagesLoggedOllamaThinkingFieldsModel,
  workerMessagesLoggedOllamaThinkingFieldsThinkingChars,
  workerMessagesLoggedOllamaEmptyFieldsModel,
  workerMessagesLoggedOllamaEmptyFieldsStopReason,
  workerMessagesLoggedOllamaAnsweredFieldsModel,
  workerMessagesLoggedOllamaAnsweredFieldsTextLength,
  workerMessagesLoggedOllamaAnsweredFieldsStopReason,
  workerMessagesLoggedAskedFieldsModel,
  workerMessagesLoggedAskedFieldsPromptLength,
  workerMessagesLoggedAskedFieldsMaxTokens,
  workerMessagesLoggedAskedStructuredFieldsModel,
  workerMessagesLoggedAskedStructuredFieldsPromptLength,
  workerMessagesLoggedAskedStructuredFieldsMaxTokens,
  workerMessagesLoggedAnsweredFieldsModel,
  workerMessagesLoggedAnsweredFieldsTextLength,
  workerMessagesLoggedAnsweredFieldsStopReason,
  workerMessagesLoggedAnsweredStructuredFieldsModel,
  workerMessagesLoggedAnsweredStructuredFieldsItems,
  workerMessagesLoggedAnsweredStructuredFieldsStopReason,
  workerMessagesLoggedAnthropicEmptyFieldsModel,
  workerMessagesLoggedAnthropicEmptyFieldsStopReason,
  workerMessagesLoggedGoogleEmptyFieldsModel,
  workerMessagesLoggedGoogleEmptyFieldsStopReason,
  workerMessagesLoggedOpenaiEmptyFieldsModel,
  workerMessagesLoggedOpenaiEmptyFieldsStopReason,
  workerMessagesLoggedTogetherEmptyFieldsModel,
  workerMessagesLoggedTogetherEmptyFieldsStopReason,
  workerMessagesLoggedTogetherThinkingFieldsModel,
  workerMessagesLoggedTogetherThinkingFieldsThinkingChars,
  workerMessagesLoggedTogetherWindowFieldsModel,
  workerMessagesLoggedTogetherWindowFieldsContextTokens,
  workerMessagesLoggedGenerationRefusedFieldsProvider,
  workerMessagesLoggedGenerationRefusedFieldsModel,
  workerMessagesLoggedGenerationRefusedFieldsStatus,
  workerMessagesLoggedGenerationRefusedFieldsSaid,
  workerMessagesLoggedGenerationUnansweredFieldsProvider,
  workerMessagesLoggedGenerationUnansweredFieldsModel,
  workerMessagesLoggedGenerationFailedFieldsProvider,
  workerMessagesLoggedGenerationFailedFieldsModel,
  workerMessagesLoggedGenerationFailedFieldsCode,
  workerMessagesLoggedNotAnObjectFieldsProvider,
  workerMessagesLoggedNotAnObjectFieldsModel,
  workerMessagesLoggedSeveralFieldsProvider,
  workerMessagesLoggedSeveralFieldsModel,
  workerMessagesLoggedSeveralFieldsStopReason,
  workerMessagesLoggedSeveralFieldsAnswers,
  workerMessagesLoggedWithheldFieldsModel,
  workerMessagesLoggedWithheldFieldsStopReason,
  workerMessagesLoggedUnreadableFieldsModel,
  workerMessagesLoggedUnreadableFieldsTextLength,
  workerMessagesLoggedUnreadableFieldsStopReason,
  workerMessagesLoggedLimitsUnlearnedFieldsEngine,
  workerMessagesLoggedLimitsLateFieldsEngine,
  workerMessagesLoggedLimitsLateFieldsBudgetMs,
  workerMessagesLoggedLimitsMissedFieldsMissed,
  workerMessagesLoggedLimitsUnsentFieldsOperation,
  workerMessagesLoggedPdfRepairedFieldsAttempt,
  workerMessagesLoggedCitationsUnmarkedFieldsCitations,
  workerMessagesLoggedCitationUnlandedFieldsCitedResourceId,
  workerMessagesLoggedPdfTextAbsentFieldsJobId,
  workerMessagesLoggedPdfTextAbsentFieldsResourceId,
  workerMessagesLoggedPdfTextAbsentFieldsCitations,
  workerMessagesLoggedCitationUnfoundFieldsJobId,
  workerMessagesLoggedCitationUnfoundFieldsResourceId,
  workerMessagesLoggedCitationUnfoundFieldsCitedResourceId,
  workerMessagesLoggedCitationUnfoundFieldsLandedPage,
  workerMessagesLoggedClaimDeclinedFieldsDomain,
  workerMessagesLoggedCancelRequestedFieldsJobId,
  workerMessagesLoggedJobFailedFieldsJobId,
  workerMessagesLoggedFailureUnsentFieldsJobId,
  workerMessagesLoggedGenerationOutOfTimeFieldsProvider,
  workerMessagesLoggedGenerationOutOfTimeFieldsModel,
  workerMessagesLoggedGenerationOutOfTimeFieldsLabel,
  workerMessagesLoggedGenerationOutOfTimeFieldsBoundMs,
  workerMessagesLoggedPieceHalvedFieldsDepth,
  workerMessagesLoggedPieceHalvedFieldsPieceChars,
  workerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens,
  workerMessagesLoggedPieceAskedAgainFieldsPieceChars,
  workerMessagesLoggedPieceAskedAgainFieldsPieceTokens,
  workerMessagesLoggedPieceKeptFieldsPieceChars,
  workerMessagesLoggedPieceKeptFieldsPieceTokens,
  workerMessagesLoggedPieceKeptFieldsSalvaged,
  workerMessagesLoggedExtractionAskedFieldsEntityTypes,
  workerMessagesLoggedExtractionAskedFieldsChars,
  workerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens,
  workerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens,
  workerMessagesLoggedExtractionAskedFieldsOutputBudget,
  workerMessagesLoggedExtractionAnsweredFieldsAt,
  workerMessagesLoggedExtractionAnsweredFieldsTotalChars,
  workerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens,
  workerMessagesLoggedExtractionAnsweredFieldsPieceChars,
  workerMessagesLoggedExtractionAnsweredFieldsItems,
  workerMessagesLoggedCountFailedFieldsPieceChars,
  workerMessagesLoggedCountUnansweredFieldsPieceChars,
  workerMessagesLoggedCountUnansweredFieldsStopReason,
  workerMessagesLoggedCountUnansweredFieldsElements,
  workerMessagesLoggedProposalsReadFieldsMotivation,
  workerMessagesLoggedProposalsReadFieldsProposals,
  workerMessagesLoggedProposalsReadFieldsElements,
  workerMessagesLoggedMentionOfAnotherTypeFieldsText,
  workerMessagesLoggedMentionOfAnotherTypeFieldsEntityType,
  workerMessagesLoggedMentionUnfoundFieldsText,
  workerMessagesLoggedMentionUnfoundFieldsEntityType,
  workerMessagesLoggedProposalUnfoundFieldsMotivation,
  workerMessagesLoggedProposalUnfoundFieldsText,
  workerMessagesLoggedTagUnfoundFieldsMotivation,
  workerMessagesLoggedTagUnfoundFieldsCategory,
  workerMessagesLoggedTagUnfoundFieldsText,
  workerMessagesLoggedAnchoredInDoubtFieldsLabel,
  workerMessagesLoggedAnchoredInDoubtFieldsText,
  workerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod,
  workerMessagesLoggedTaskUnknownFieldsTask,
  workerMessagesLoggedStructureUnknownFieldsStructure,
  workerMessagesLoggedCitationUnshownFieldsResourceId,
  workerMessagesLoggedCitationAnnotationUnshownFieldsResourceId,
  workerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId,
  workerMessagesLoggedCitationUnnamedFieldsResourceId,
  workerMessagesLoggedCitationRepeatedFieldsResourceId,
  workerMessagesLoggedCitationPassageUnreadFieldsResourceId,
  workerMessagesLoggedCitationPassageUnreadFieldsAnnotationId,
  workerMessagesLoggedExtensionOfAnotherFormatFieldsJobId,
  workerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri,
  workerMessagesLoggedExtensionOfAnotherFormatFieldsFormat,
  workerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension,
} from '../service-texts';

/** A text's function, called as `ROWS` says. */
export interface Row {
  /** The function's name. */
  readonly function: string;
  /** The table's file under protocol/specs/src. */
  readonly table: string;
  /** The text's place there: each member's name or row's index. */
  readonly place: readonly string[];
  /** What the function answers. */
  readonly filled: string;
}

/** A text's function that takes a number, called as `NUMBERED` says. */
export interface Numbered {
  /** The function's name. */
  readonly function: string;
  /** The table's file under protocol/specs/src. */
  readonly table: string;
  /** The text's place there: each member's name or row's index. */
  readonly place: readonly string[];
  /** The digits its number is given. */
  readonly number: string;
  /** What the function answers. */
  readonly filled: string;
}

/** Every text's function, called with each placeholder its own name and a number in the digits its table states, beside the table and the place of the text it fills. Each that takes no number. */
export const ROWS: readonly Row[] = [
  {
    function: 'archivistLayoutEventStreamPath',
    table: 'archivist/layout.json',
    place: ['eventStream', 'path'],
    filled: archivistLayoutEventStreamPath({
      shard: '{shard}',
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'archivistLayoutViewPath',
    table: 'archivist/layout.json',
    place: ['view', 'path'],
    filled: archivistLayoutViewPath({
      shard: '{shard}',
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'archivistLayoutStorageUriIndexPath',
    table: 'archivist/layout.json',
    place: ['storageUriIndex', 'path'],
    filled: archivistLayoutStorageUriIndexPath({
      shard: '{shard}',
      uriHash: '{uriHash}',
    }),
  },
  {
    function: 'archivistLayoutAnchoredTextEntryPath',
    table: 'archivist/layout.json',
    place: ['anchoredTextEntry', 'path'],
    filled: archivistLayoutAnchoredTextEntryPath({
      shard: '{shard}',
      contentChecksum: '{contentChecksum}',
    }),
  },
  {
    function: 'archivistMessagesBootNoProjectFile',
    table: 'archivist/messages.json',
    place: ['boot', '0', 'refusal'],
    filled: archivistMessagesBootNoProjectFile(),
  },
  {
    function: 'archivistMessagesBootNotACheckout',
    table: 'archivist/messages.json',
    place: ['boot', '1', 'refusal'],
    filled: archivistMessagesBootNotACheckout({ root: '{root}', why: '{why}' }),
  },
  {
    function: 'archivistMessagesBootGatewaySilent',
    table: 'archivist/messages.json',
    place: ['boot', '2', 'refusal'],
    filled: archivistMessagesBootGatewaySilent({
      gateway: '{gateway}',
      reason: '{reason}',
    }),
  },
  {
    function: 'archivistMessagesBootGatewayElsewhere',
    table: 'archivist/messages.json',
    place: ['boot', '3', 'refusal'],
    filled: archivistMessagesBootGatewayElsewhere({
      gateway: '{gateway}',
      served: '{served}',
      root: '{root}',
      tree: '{tree}',
      did: '{did}',
    }),
  },
  {
    function: 'archivistMessagesUnsentTooLarge',
    table: 'archivist/messages.json',
    place: ['unsent', '0', 'message'],
    filled: archivistMessagesUnsentTooLarge({
      bytes: '{bytes}',
      maxBodyBytes: '{maxBodyBytes}',
    }),
  },
  {
    function: 'archivistMessagesUnsentNotSent',
    table: 'archivist/messages.json',
    place: ['unsent', '1', 'message'],
    filled: archivistMessagesUnsentNotSent({ why: '{why}' }),
  },
  {
    function: 'archivistMessagesRefusalsUncitedWorker',
    table: 'archivist/messages.json',
    place: ['refusals', '0', 'message'],
    filled: archivistMessagesRefusalsUncitedWorker({ channel: '{channel}' }),
  },
  {
    function: 'archivistMessagesRefusalsUnassignedJob',
    table: 'archivist/messages.json',
    place: ['refusals', '1', 'message'],
    filled: archivistMessagesRefusalsUnassignedJob({
      channel: '{channel}',
      jobId: '{jobId}',
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'archivistMessagesRefusalsNotTheHolder',
    table: 'archivist/messages.json',
    place: ['refusals', '2', 'message'],
    filled: archivistMessagesRefusalsNotTheHolder({
      channel: '{channel}',
      jobId: '{jobId}',
      holder: '{holder}',
      writer: '{writer}',
    }),
  },
  {
    function: 'archivistMessagesRefusalsSourcelessCreate',
    table: 'archivist/messages.json',
    place: ['refusals', '3', 'message'],
    filled: archivistMessagesRefusalsSourcelessCreate(),
  },
  {
    function: 'archivistMessagesRefusalsAnnotationWithProvenance',
    table: 'archivist/messages.json',
    place: ['refusals', '4', 'message'],
    filled: archivistMessagesRefusalsAnnotationWithProvenance({
      channel: '{channel}',
      member: '{member}',
      annotationId: '{annotationId}',
    }),
  },
  {
    function: 'archivistMessagesRefusalsNotAnnotatable',
    table: 'archivist/messages.json',
    place: ['refusals', '5', 'message'],
    filled: archivistMessagesRefusalsNotAnnotatable({
      mediaType: '{mediaType}',
    }),
  },
  {
    function: 'archivistMessagesRefusalsUpdateNotTheDisplay',
    table: 'archivist/messages.json',
    place: ['refusals', '6', 'message'],
    filled: archivistMessagesRefusalsUpdateNotTheDisplay({ uri: '{uri}' }),
  },
  {
    function: 'archivistMessagesRefusalsStorageUriScheme',
    table: 'archivist/messages.json',
    place: ['refusals', '7', 'message'],
    filled: archivistMessagesRefusalsStorageUriScheme({ uri: '{uri}' }),
  },
  {
    function: 'archivistMessagesRefusalsStorageUriOutside',
    table: 'archivist/messages.json',
    place: ['refusals', '8', 'message'],
    filled: archivistMessagesRefusalsStorageUriOutside({ uri: '{uri}' }),
  },
  {
    function: 'archivistMessagesRefusalsStorageUriHidden',
    table: 'archivist/messages.json',
    place: ['refusals', '9', 'message'],
    filled: archivistMessagesRefusalsStorageUriHidden({ uri: '{uri}' }),
  },
  {
    function: 'archivistMessagesRefusalsChecksumMismatch',
    table: 'archivist/messages.json',
    place: ['refusals', '10', 'message'],
    filled: archivistMessagesRefusalsChecksumMismatch({
      uri: '{uri}',
      expected: '{expected}',
      actual: '{actual}',
    }),
  },
  {
    function: 'archivistMessagesRefusalsEntityTypeNotRegistered',
    table: 'archivist/messages.json',
    place: ['refusals', '11', 'message'],
    filled: archivistMessagesRefusalsEntityTypeNotRegistered({
      types: '{types}',
    }),
  },
  {
    function: 'archivistMessagesRefusalsResourceNotFound',
    table: 'archivist/messages.json',
    place: ['refusals', '12', 'message'],
    filled: archivistMessagesRefusalsResourceNotFound(),
  },
  {
    function: 'archivistMessagesRefusalsAnnotatedResourceNotFound',
    table: 'archivist/messages.json',
    place: ['refusals', '13', 'message'],
    filled: archivistMessagesRefusalsAnnotatedResourceNotFound({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'archivistMessagesRefusalsAnnotationNotFound',
    table: 'archivist/messages.json',
    place: ['refusals', '14', 'message'],
    filled: archivistMessagesRefusalsAnnotationNotFound(),
  },
  {
    function: 'archivistMessagesRefusalsPathEscapes',
    table: 'archivist/messages.json',
    place: ['refusals', '15', 'message'],
    filled: archivistMessagesRefusalsPathEscapes(),
  },
  {
    function: 'archivistMessagesRefusalsPathNotFound',
    table: 'archivist/messages.json',
    place: ['refusals', '16', 'message'],
    filled: archivistMessagesRefusalsPathNotFound(),
  },
  {
    function: 'archivistMessagesRefusalsCloneSourceNotFound',
    table: 'archivist/messages.json',
    place: ['refusals', '17', 'message'],
    filled: archivistMessagesRefusalsCloneSourceNotFound(),
  },
  {
    function: 'archivistMessagesRefusalsCloneContentNotFound',
    table: 'archivist/messages.json',
    place: ['refusals', '18', 'message'],
    filled: archivistMessagesRefusalsCloneContentNotFound(),
  },
  {
    function: 'archivistMessagesRefusalsInvalidToken',
    table: 'archivist/messages.json',
    place: ['refusals', '19', 'message'],
    filled: archivistMessagesRefusalsInvalidToken(),
  },
  {
    function: 'archivistMessagesRefusalsTokenExpired',
    table: 'archivist/messages.json',
    place: ['refusals', '20', 'message'],
    filled: archivistMessagesRefusalsTokenExpired(),
  },
  {
    function: 'archivistMessagesRefusalsTokenSourceNotFound',
    table: 'archivist/messages.json',
    place: ['refusals', '21', 'message'],
    filled: archivistMessagesRefusalsTokenSourceNotFound(),
  },
  {
    function: 'archivistMessagesHttpStreamListingFailed',
    table: 'archivist/messages.json',
    place: ['http', '0', 'error'],
    filled: archivistMessagesHttpStreamListingFailed(),
  },
  {
    function: 'archivistMessagesHttpEventsBadRequest',
    table: 'archivist/messages.json',
    place: ['http', '1', 'error'],
    filled: archivistMessagesHttpEventsBadRequest(),
  },
  {
    function: 'archivistMessagesHttpEventReadFailed',
    table: 'archivist/messages.json',
    place: ['http', '2', 'error'],
    filled: archivistMessagesHttpEventReadFailed(),
  },
  {
    function: 'archivistMessagesHttpContentReadFailed',
    table: 'archivist/messages.json',
    place: ['http', '3', 'error'],
    filled: archivistMessagesHttpContentReadFailed(),
  },
  {
    function: 'archivistMessagesHttpContentNoResource',
    table: 'archivist/messages.json',
    place: ['http', '4', 'error'],
    filled: archivistMessagesHttpContentNoResource({ id: '{id}' }),
  },
  {
    function: 'archivistMessagesHttpContentNoRepresentation',
    table: 'archivist/messages.json',
    place: ['http', '5', 'error'],
    filled: archivistMessagesHttpContentNoRepresentation({ id: '{id}' }),
  },
  {
    function: 'archivistMessagesHttpContentNoChecksum',
    table: 'archivist/messages.json',
    place: ['http', '6', 'error'],
    filled: archivistMessagesHttpContentNoChecksum({
      id: '{id}',
      checksum: '{checksum}',
    }),
  },
  {
    function: 'archivistMessagesHttpContentRangeNotSatisfiable',
    table: 'archivist/messages.json',
    place: ['http', '7', 'error'],
    filled: archivistMessagesHttpContentRangeNotSatisfiable({
      length: '{length}',
    }),
  },
  {
    function: 'archivistMessagesHttpJsonldNotFound',
    table: 'archivist/messages.json',
    place: ['http', '8', 'error'],
    filled: archivistMessagesHttpJsonldNotFound(),
  },
  {
    function: 'archivistMessagesHttpAnnotationsNotFound',
    table: 'archivist/messages.json',
    place: ['http', '9', 'error'],
    filled: archivistMessagesHttpAnnotationsNotFound(),
  },
  {
    function: 'archivistMessagesHttpAnchoredTextReadFailed',
    table: 'archivist/messages.json',
    place: ['http', '10', 'error'],
    filled: archivistMessagesHttpAnchoredTextReadFailed(),
  },
  {
    function: 'archivistMessagesHttpAnchoredTextNotAWrite',
    table: 'archivist/messages.json',
    place: ['http', '11', 'error'],
    filled: archivistMessagesHttpAnchoredTextNotAWrite({ why: '{why}' }),
  },
  {
    function: 'archivistMessagesHttpAnchoredTextWriteNotFound',
    table: 'archivist/messages.json',
    place: ['http', '12', 'error'],
    filled: archivistMessagesHttpAnchoredTextWriteNotFound(),
  },
  {
    function: 'archivistMessagesHttpAnchoredTextStoredNotFound',
    table: 'archivist/messages.json',
    place: ['http', '13', 'error'],
    filled: archivistMessagesHttpAnchoredTextStoredNotFound(),
  },
  {
    function: 'archivistMessagesHttpAnchoredTextNoEntry',
    table: 'archivist/messages.json',
    place: ['http', '14', 'error'],
    filled: archivistMessagesHttpAnchoredTextNoEntry(),
  },
  {
    function: 'archivistMessagesHttpUploadUnattributed',
    table: 'archivist/messages.json',
    place: ['http', '15', 'error'],
    filled: archivistMessagesHttpUploadUnattributed(),
  },
  {
    function: 'archivistMessagesHttpUploadNotMultipart',
    table: 'archivist/messages.json',
    place: ['http', '16', 'error'],
    filled: archivistMessagesHttpUploadNotMultipart(),
  },
  {
    function: 'archivistMessagesHttpUploadUnsupportedMedia',
    table: 'archivist/messages.json',
    place: ['http', '17', 'error'],
    filled: archivistMessagesHttpUploadUnsupportedMedia({ type: '{type}' }),
  },
  {
    function: 'archivistMessagesHttpUploadKeyReused',
    table: 'archivist/messages.json',
    place: ['http', '18', 'error'],
    filled: archivistMessagesHttpUploadKeyReused(),
  },
  {
    function: 'archivistMessagesHttpUploadRefused',
    table: 'archivist/messages.json',
    place: ['http', '19', 'error'],
    filled: archivistMessagesHttpUploadRefused({ refusal: '{refusal}' }),
  },
  {
    function: 'archivistMessagesHttpRepresentationUnattributed',
    table: 'archivist/messages.json',
    place: ['http', '20', 'error'],
    filled: archivistMessagesHttpRepresentationUnattributed(),
  },
  {
    function: 'archivistMessagesHttpRepresentationNotMultipart',
    table: 'archivist/messages.json',
    place: ['http', '21', 'error'],
    filled: archivistMessagesHttpRepresentationNotMultipart(),
  },
  {
    function: 'archivistMessagesHttpRepresentationUnsupportedMedia',
    table: 'archivist/messages.json',
    place: ['http', '22', 'error'],
    filled: archivistMessagesHttpRepresentationUnsupportedMedia({
      type: '{type}',
    }),
  },
  {
    function: 'archivistMessagesHttpRepresentationNoResource',
    table: 'archivist/messages.json',
    place: ['http', '23', 'error'],
    filled: archivistMessagesHttpRepresentationNoResource(),
  },
  {
    function: 'archivistMessagesHttpRepresentationRefused',
    table: 'archivist/messages.json',
    place: ['http', '24', 'error'],
    filled: archivistMessagesHttpRepresentationRefused({
      refusal: '{refusal}',
    }),
  },
  {
    function: 'archivistMessagesHttpUploadPlaceInvalid',
    table: 'archivist/messages.json',
    place: ['http', '25', 'error'],
    filled: archivistMessagesHttpUploadPlaceInvalid({ refusal: '{refusal}' }),
  },
  {
    function: 'archivistMessagesHttpUploadPlaceTaken',
    table: 'archivist/messages.json',
    place: ['http', '26', 'error'],
    filled: archivistMessagesHttpUploadPlaceTaken({ uri: '{uri}' }),
  },
  {
    function: 'archivistMessagesHttpRepresentationPlaceInvalid',
    table: 'archivist/messages.json',
    place: ['http', '27', 'error'],
    filled: archivistMessagesHttpRepresentationPlaceInvalid({
      refusal: '{refusal}',
    }),
  },
  {
    function: 'archivistMessagesHttpRepresentationPlaceTaken',
    table: 'archivist/messages.json',
    place: ['http', '28', 'error'],
    filled: archivistMessagesHttpRepresentationPlaceTaken({ uri: '{uri}' }),
  },
  {
    function: 'archivistMessagesLoggedNotAnEventFieldsWhat',
    table: 'archivist/messages.json',
    place: ['logged', '0', 'fields', 'what'],
    filled: archivistMessagesLoggedNotAnEventFieldsWhat({
      path: '{path}',
      line: '{line}',
    }),
  },
  {
    function: 'dispatcherMessagesRefusalsCreateWithoutUser',
    table: 'dispatcher/messages.json',
    place: ['refusals', '0', 'message'],
    filled: dispatcherMessagesRefusalsCreateWithoutUser(),
  },
  {
    function: 'dispatcherMessagesRefusalsEntityTypeNotRegistered',
    table: 'dispatcher/messages.json',
    place: ['refusals', '1', 'message'],
    filled: dispatcherMessagesRefusalsEntityTypeNotRegistered({
      types: '{types}',
    }),
  },
  {
    function: 'dispatcherMessagesRefusalsTagSchemaNotRegistered',
    table: 'dispatcher/messages.json',
    place: ['refusals', '2', 'message'],
    filled: dispatcherMessagesRefusalsTagSchemaNotRegistered({
      schemaId: '{schemaId}',
    }),
  },
  {
    function: 'dispatcherMessagesRefusalsYieldParameter',
    table: 'dispatcher/messages.json',
    place: ['refusals', '3', 'message'],
    filled: dispatcherMessagesRefusalsYieldParameter({ params: '{params}' }),
  },
  {
    function: 'dispatcherMessagesRefusalsNotAWorker',
    table: 'dispatcher/messages.json',
    place: ['refusals', '4', 'message'],
    filled: dispatcherMessagesRefusalsNotAWorker(),
  },
  {
    function: 'dispatcherMessagesRefusalsNonePending',
    table: 'dispatcher/messages.json',
    place: ['refusals', '5', 'message'],
    filled: dispatcherMessagesRefusalsNonePending(),
  },
  {
    function: 'dispatcherMessagesRefusalsClaimWithoutUser',
    table: 'dispatcher/messages.json',
    place: ['refusals', '6', 'message'],
    filled: dispatcherMessagesRefusalsClaimWithoutUser(),
  },
  {
    function: 'dispatcherMessagesRefusalsCancelWithoutUser',
    table: 'dispatcher/messages.json',
    place: ['refusals', '7', 'message'],
    filled: dispatcherMessagesRefusalsCancelWithoutUser(),
  },
  {
    function: 'dispatcherMessagesRefusalsJobNotFound',
    table: 'dispatcher/messages.json',
    place: ['refusals', '8', 'message'],
    filled: dispatcherMessagesRefusalsJobNotFound(),
  },
  {
    function: 'dispatcherMessagesRefusalsListTooLarge',
    table: 'dispatcher/messages.json',
    place: ['refusals', '9', 'message'],
    filled: dispatcherMessagesRefusalsListTooLarge({
      bytes: '{bytes}',
      maxBodyBytes: '{maxBodyBytes}',
    }),
  },
  {
    function: 'dispatcherMessagesRefusalsListNotSent',
    table: 'dispatcher/messages.json',
    place: ['refusals', '10', 'message'],
    filled: dispatcherMessagesRefusalsListNotSent({ why: '{why}' }),
  },
  {
    function: 'dispatcherMessagesErrorsPresumedDead',
    table: 'dispatcher/messages.json',
    place: ['errors', '0', 'error'],
    filled: dispatcherMessagesErrorsPresumedDead({ minutes: '{minutes}' }),
  },
  {
    function: 'gatewayMediaTokenClaimsIss',
    table: 'gateway/media-token.json',
    place: ['claims', 'iss'],
    filled: gatewayMediaTokenClaimsIss({ domain: '{domain}' }),
  },
  {
    function: 'gatewayMediaTokenClaimsSub',
    table: 'gateway/media-token.json',
    place: ['claims', 'sub'],
    filled: gatewayMediaTokenClaimsSub({ resourceId: '{resourceId}' }),
  },
  {
    function: 'gatewayMessagesMessagesNoCredential',
    table: 'gateway/messages.json',
    place: ['messages', '0', 'error'],
    filled: gatewayMessagesMessagesNoCredential(),
  },
  {
    function: 'gatewayMessagesMessagesRefusedToken',
    table: 'gateway/messages.json',
    place: ['messages', '1', 'error'],
    filled: gatewayMessagesMessagesRefusedToken(),
  },
  {
    function: 'gatewayMessagesMessagesRefusedMediaToken',
    table: 'gateway/messages.json',
    place: ['messages', '2', 'error'],
    filled: gatewayMessagesMessagesRefusedMediaToken(),
  },
  {
    function: 'gatewayMessagesMessagesRefusalRate',
    table: 'gateway/messages.json',
    place: ['messages', '3', 'error'],
    filled: gatewayMessagesMessagesRefusalRate(),
  },
  {
    function: 'gatewayMessagesMessagesNotJson',
    table: 'gateway/messages.json',
    place: ['messages', '4', 'error'],
    filled: gatewayMessagesMessagesNotJson(),
  },
  {
    function: 'gatewayMessagesMessagesNoIdempotencyKey',
    table: 'gateway/messages.json',
    place: ['messages', '5', 'error'],
    filled: gatewayMessagesMessagesNoIdempotencyKey(),
  },
  {
    function: 'gatewayMessagesMessagesIdempotencyKeyNotText',
    table: 'gateway/messages.json',
    place: ['messages', '6', 'error'],
    filled: gatewayMessagesMessagesIdempotencyKeyNotText(),
  },
  {
    function: 'gatewayMessagesMessagesIdempotencyKeyLength',
    table: 'gateway/messages.json',
    place: ['messages', '7', 'error'],
    filled: gatewayMessagesMessagesIdempotencyKeyLength({
      minLength: '{minLength}',
      maxLength: '{maxLength}',
    }),
  },
  {
    function: 'gatewayMessagesMessagesUnknownChannel',
    table: 'gateway/messages.json',
    place: ['messages', '8', 'error'],
    filled: gatewayMessagesMessagesUnknownChannel({ channel: '{channel}' }),
  },
  {
    function: 'gatewayMessagesMessagesNotEmitted',
    table: 'gateway/messages.json',
    place: ['messages', '9', 'error'],
    filled: gatewayMessagesMessagesNotEmitted({ channel: '{channel}' }),
  },
  {
    function: 'gatewayMessagesMessagesEmitForbidden',
    table: 'gateway/messages.json',
    place: ['messages', '10', 'error'],
    filled: gatewayMessagesMessagesEmitForbidden({
      role: '{role}',
      channel: '{channel}',
    }),
  },
  {
    function: 'gatewayMessagesMessagesInvalidPayload',
    table: 'gateway/messages.json',
    place: ['messages', '11', 'error'],
    filled: gatewayMessagesMessagesInvalidPayload({
      channel: '{channel}',
      problems: '{problems}',
    }),
  },
  {
    function: 'gatewayMessagesMessagesCorrelationWithoutClient',
    table: 'gateway/messages.json',
    place: ['messages', '12', 'error'],
    filled: gatewayMessagesMessagesCorrelationWithoutClient({
      channel: '{channel}',
    }),
  },
  {
    function: 'gatewayMessagesMessagesNoSubscription',
    table: 'gateway/messages.json',
    place: ['messages', '13', 'error'],
    filled: gatewayMessagesMessagesNoSubscription(),
  },
  {
    function: 'gatewayMessagesMessagesDuplicateScope',
    table: 'gateway/messages.json',
    place: ['messages', '14', 'error'],
    filled: gatewayMessagesMessagesDuplicateScope({ scope: '{scope}' }),
  },
  {
    function: 'gatewayMessagesMessagesNotFound',
    table: 'gateway/messages.json',
    place: ['messages', '15', 'error'],
    filled: gatewayMessagesMessagesNotFound(),
  },
  {
    function: 'gatewayMessagesMessagesResourceNotFound',
    table: 'gateway/messages.json',
    place: ['messages', '16', 'error'],
    filled: gatewayMessagesMessagesResourceNotFound(),
  },
  {
    function: 'gatewayMessagesMessagesRepresentationNotFound',
    table: 'gateway/messages.json',
    place: ['messages', '17', 'error'],
    filled: gatewayMessagesMessagesRepresentationNotFound(),
  },
  {
    function: 'gatewayMessagesMessagesCorrelationClaimed',
    table: 'gateway/messages.json',
    place: ['messages', '18', 'error'],
    filled: gatewayMessagesMessagesCorrelationClaimed({
      correlationId: '{correlationId}',
    }),
  },
  {
    function: 'gatewayMessagesMessagesTooLarge',
    table: 'gateway/messages.json',
    place: ['messages', '19', 'error'],
    filled: gatewayMessagesMessagesTooLarge({ maxBodyBytes: '{maxBodyBytes}' }),
  },
  {
    function: 'gatewayMessagesMessagesIdempotencyKeyReused',
    table: 'gateway/messages.json',
    place: ['messages', '20', 'error'],
    filled: gatewayMessagesMessagesIdempotencyKeyReused(),
  },
  {
    function: 'gatewayMessagesMessagesEmitRate',
    table: 'gateway/messages.json',
    place: ['messages', '21', 'error'],
    filled: gatewayMessagesMessagesEmitRate(),
  },
  {
    function: 'gatewayMessagesMessagesUnansweredRequests',
    table: 'gateway/messages.json',
    place: ['messages', '22', 'error'],
    filled: gatewayMessagesMessagesUnansweredRequests({ max: '{max}' }),
  },
  {
    function: 'gatewayMessagesMessagesStreams',
    table: 'gateway/messages.json',
    place: ['messages', '23', 'error'],
    filled: gatewayMessagesMessagesStreams(),
  },
  {
    function: 'gatewayMessagesMessagesInternal',
    table: 'gateway/messages.json',
    place: ['messages', '24', 'error'],
    filled: gatewayMessagesMessagesInternal(),
  },
  {
    function: 'gatewayMessagesMessagesContentStoreUnavailable',
    table: 'gateway/messages.json',
    place: ['messages', '25', 'error'],
    filled: gatewayMessagesMessagesContentStoreUnavailable(),
  },
  {
    function: 'gatewayMessagesMessagesPlaneUnavailable',
    table: 'gateway/messages.json',
    place: ['messages', '26', 'error'],
    filled: gatewayMessagesMessagesPlaneUnavailable(),
  },
  {
    function: 'gatewayMessagesMessagesCapacity',
    table: 'gateway/messages.json',
    place: ['messages', '27', 'error'],
    filled: gatewayMessagesMessagesCapacity(),
  },
  {
    function: 'gatewayMessagesFailuresPeerUnavailable',
    table: 'gateway/messages.json',
    place: ['failures', '0', 'message'],
    filled: gatewayMessagesFailuresPeerUnavailable({ channel: '{channel}' }),
  },
  {
    function: 'gatewayMessagesChallengesNoCredential',
    table: 'gateway/messages.json',
    place: ['challenges', 'noCredential'],
    filled: gatewayMessagesChallengesNoCredential({ origin: '{origin}' }),
  },
  {
    function: 'gatewayMessagesChallengesRefused',
    table: 'gateway/messages.json',
    place: ['challenges', 'refused'],
    filled: gatewayMessagesChallengesRefused({ origin: '{origin}' }),
  },
  {
    function: 'librarianMessagesBootGraphInMemory',
    table: 'librarian/messages.json',
    place: ['boot', '4', 'refusal'],
    filled: librarianMessagesBootGraphInMemory(),
  },
  {
    function: 'librarianMessagesBootVectorsInMemory',
    table: 'librarian/messages.json',
    place: ['boot', '5', 'refusal'],
    filled: librarianMessagesBootVectorsInMemory(),
  },
  {
    function: 'librarianMessagesBootSettleTooLong',
    table: 'librarian/messages.json',
    place: ['boot', '6', 'refusal'],
    filled: librarianMessagesBootSettleTooLong({
      bound: '{bound}',
      graphWaitMs: '{graphWaitMs}',
      heldJobStallMs: '{heldJobStallMs}',
    }),
  },
  {
    function: 'librarianMessagesBootServiceAccountUnset',
    table: 'librarian/messages.json',
    place: ['boot', '7', 'refusal'],
    filled: librarianMessagesBootServiceAccountUnset({
      variable: '{variable}',
    }),
  },
  {
    function: 'librarianMessagesBootSecretUnset',
    table: 'librarian/messages.json',
    place: ['boot', '8', 'refusal'],
    filled: librarianMessagesBootSecretUnset({ member: '{member}' }),
  },
  {
    function: 'librarianMessagesBootApiKeyUnnamed',
    table: 'librarian/messages.json',
    place: ['boot', '9', 'refusal'],
    filled: librarianMessagesBootApiKeyUnnamed({
      actor: '{actor}',
      provider: '{provider}',
      refused: '{refused}',
    }),
  },
  {
    function: 'librarianMessagesBootCatalogueRefused',
    table: 'librarian/messages.json',
    place: ['boot', '10', 'refusal'],
    filled: librarianMessagesBootCatalogueRefused({
      catalogue: '{catalogue}',
      actor: '{actor}',
      refused: '{refused}',
    }),
  },
  {
    function: 'librarianMessagesBootProviderUnmade',
    table: 'librarian/messages.json',
    place: ['boot', '11', 'refusal'],
    filled: librarianMessagesBootProviderUnmade({
      actor: '{actor}',
      provider: '{provider}',
      refused: '{refused}',
    }),
  },
  {
    function: 'librarianMessagesBootSchemaUnheld',
    table: 'librarian/messages.json',
    place: ['boot', '12', 'refusal'],
    filled: librarianMessagesBootSchemaUnheld({
      actor: '{actor}',
      model: '{model}',
      refused: '{refused}',
    }),
  },
  {
    function: 'librarianMessagesFailuresBusy',
    table: 'librarian/messages.json',
    place: ['failures', '0', 'message'],
    filled: librarianMessagesFailuresBusy({
      waiting: '{waiting}',
      channel: '{channel}',
    }),
  },
  {
    function: 'librarianMessagesLoggedSchemaUnansweredFieldsActor',
    table: 'librarian/messages.json',
    place: ['logged', '0', 'fields', 'actor'],
    filled: librarianMessagesLoggedSchemaUnansweredFieldsActor({
      actor: '{actor}',
    }),
  },
  {
    function: 'librarianMessagesLoggedSchemaUnansweredFieldsModel',
    table: 'librarian/messages.json',
    place: ['logged', '0', 'fields', 'model'],
    filled: librarianMessagesLoggedSchemaUnansweredFieldsModel({
      model: '{model}',
    }),
  },
  {
    function: 'librarianMessagesLoggedRequestMalformedFieldsChannel',
    table: 'librarian/messages.json',
    place: ['logged', '1', 'fields', 'channel'],
    filled: librarianMessagesLoggedRequestMalformedFieldsChannel({
      channel: '{channel}',
    }),
  },
  {
    function: 'librarianMessagesLoggedRequestMalformedFieldsFault',
    table: 'librarian/messages.json',
    place: ['logged', '1', 'fields', 'fault'],
    filled: librarianMessagesLoggedRequestMalformedFieldsFault({
      fault: '{fault}',
    }),
  },
  {
    function: 'librarianMessagesLoggedSignalMalformedFieldsChannel',
    table: 'librarian/messages.json',
    place: ['logged', '2', 'fields', 'channel'],
    filled: librarianMessagesLoggedSignalMalformedFieldsChannel({
      channel: '{channel}',
    }),
  },
  {
    function: 'librarianMessagesLoggedSignalMalformedFieldsFault',
    table: 'librarian/messages.json',
    place: ['logged', '2', 'fields', 'fault'],
    filled: librarianMessagesLoggedSignalMalformedFieldsFault({
      fault: '{fault}',
    }),
  },
  {
    function: 'librarianMessagesLoggedViewUnreadFieldsResourceId',
    table: 'librarian/messages.json',
    place: ['logged', '3', 'fields', 'resourceId'],
    filled: librarianMessagesLoggedViewUnreadFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'librarianMessagesLoggedPreviewUnreadFieldsResourceId',
    table: 'librarian/messages.json',
    place: ['logged', '5', 'fields', 'resourceId'],
    filled: librarianMessagesLoggedPreviewUnreadFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'librarianMessagesLoggedReplyUnsentFieldsChannel',
    table: 'librarian/messages.json',
    place: ['logged', '6', 'fields', 'channel'],
    filled: librarianMessagesLoggedReplyUnsentFieldsChannel({
      channel: '{channel}',
    }),
  },
  {
    function: 'librarianMessagesLoggedFailureUnsentFieldsChannel',
    table: 'librarian/messages.json',
    place: ['logged', '7', 'fields', 'channel'],
    filled: librarianMessagesLoggedFailureUnsentFieldsChannel({
      channel: '{channel}',
    }),
  },
  {
    function: 'librarianMessagesLoggedNeighboursFromViewsFieldsCount',
    table: 'librarian/messages.json',
    place: ['logged', '10', 'fields', 'count'],
    filled: librarianMessagesLoggedNeighboursFromViewsFieldsCount({
      count: '{count}',
    }),
  },
  {
    function: 'librarianMessagesLoggedVectorHitsFromViewsFieldsCount',
    table: 'librarian/messages.json',
    place: ['logged', '11', 'fields', 'count'],
    filled: librarianMessagesLoggedVectorHitsFromViewsFieldsCount({
      count: '{count}',
    }),
  },
  {
    function: 'librarianMessagesLoggedTextHitsFromViewsFieldsCount',
    table: 'librarian/messages.json',
    place: ['logged', '12', 'fields', 'count'],
    filled: librarianMessagesLoggedTextHitsFromViewsFieldsCount({
      count: '{count}',
    }),
  },
  {
    function: 'librarianMessagesLoggedTextScoresFieldsChunkHits',
    table: 'librarian/messages.json',
    place: ['logged', '13', 'fields', 'chunkHits'],
    filled: librarianMessagesLoggedTextScoresFieldsChunkHits({
      chunkHits: '{chunkHits}',
    }),
  },
  {
    function: 'librarianMessagesLoggedTextScoresFieldsResources',
    table: 'librarian/messages.json',
    place: ['logged', '13', 'fields', 'resources'],
    filled: librarianMessagesLoggedTextScoresFieldsResources({
      resources: '{resources}',
    }),
  },
  {
    function: 'librarianMessagesLoggedTextScoresFieldsAboveFloor',
    table: 'librarian/messages.json',
    place: ['logged', '13', 'fields', 'aboveFloor'],
    filled: librarianMessagesLoggedTextScoresFieldsAboveFloor({
      aboveFloor: '{aboveFloor}',
    }),
  },
  {
    function: 'librarianMessagesLoggedTextScoresFieldsBelowFloor',
    table: 'librarian/messages.json',
    place: ['logged', '13', 'fields', 'belowFloor'],
    filled: librarianMessagesLoggedTextScoresFieldsBelowFloor({
      belowFloor: '{belowFloor}',
    }),
  },
  {
    function: 'librarianMessagesLoggedGraphBehindFieldsResourceId',
    table: 'librarian/messages.json',
    place: ['logged', '15', 'fields', 'resourceId'],
    filled: librarianMessagesLoggedGraphBehindFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'librarianMessagesLoggedGraphBehindFieldsLastSequence',
    table: 'librarian/messages.json',
    place: ['logged', '15', 'fields', 'lastSequence'],
    filled: librarianMessagesLoggedGraphBehindFieldsLastSequence({
      lastSequence: '{lastSequence}',
    }),
  },
  {
    function: 'librarianMessagesLoggedIndexUnsettledFieldsResourceId',
    table: 'librarian/messages.json',
    place: ['logged', '16', 'fields', 'resourceId'],
    filled: librarianMessagesLoggedIndexUnsettledFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'librarianMessagesLoggedCitationsSoughtFieldsResourceId',
    table: 'librarian/messages.json',
    place: ['logged', '17', 'fields', 'resourceId'],
    filled: librarianMessagesLoggedCitationsSoughtFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'librarianMessagesLoggedCitationsSoughtFieldsMotivation',
    table: 'librarian/messages.json',
    place: ['logged', '17', 'fields', 'motivation'],
    filled: librarianMessagesLoggedCitationsSoughtFieldsMotivation({
      motivation: '{motivation}',
    }),
  },
  {
    function: 'librarianMessagesLoggedCitingFromViewFieldsResourceId',
    table: 'librarian/messages.json',
    place: ['logged', '18', 'fields', 'resourceId'],
    filled: librarianMessagesLoggedCitingFromViewFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'librarianMessagesLoggedCitingUndescribedFieldsResourceId',
    table: 'librarian/messages.json',
    place: ['logged', '19', 'fields', 'resourceId'],
    filled: librarianMessagesLoggedCitingUndescribedFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'serviceEnvironmentBootRefusalsLine',
    table: 'service-environment/boot-refusals.json',
    place: ['line'],
    filled: serviceEnvironmentBootRefusalsLine({ refusal: '{refusal}' }),
  },
  {
    function: 'serviceEnvironmentBootRefusalsRefusalsUnnamed',
    table: 'service-environment/boot-refusals.json',
    place: ['refusals', '0', 'refusal'],
    filled: serviceEnvironmentBootRefusalsRefusalsUnnamed({
      service: '{service}',
    }),
  },
  {
    function: 'serviceEnvironmentBootRefusalsRefusalsUnreadable',
    table: 'service-environment/boot-refusals.json',
    place: ['refusals', '1', 'refusal'],
    filled: serviceEnvironmentBootRefusalsRefusalsUnreadable({
      service: '{service}',
      path: '{path}',
      reason: '{reason}',
      schema: '{schema}',
    }),
  },
  {
    function: 'serviceEnvironmentBootRefusalsRefusalsNotJson',
    table: 'service-environment/boot-refusals.json',
    place: ['refusals', '2', 'refusal'],
    filled: serviceEnvironmentBootRefusalsRefusalsNotJson({
      path: '{path}',
      reason: '{reason}',
    }),
  },
  {
    function: 'serviceEnvironmentBootRefusalsRefusalsInvalid',
    table: 'service-environment/boot-refusals.json',
    place: ['refusals', '3', 'refusal'],
    filled: serviceEnvironmentBootRefusalsRefusalsInvalid({
      path: '{path}',
      service: '{service}',
      schema: '{schema}',
      fault: '{fault}',
    }),
  },
  {
    function: 'serviceEnvironmentBootRefusalsRefusalsNoServiceAccount',
    table: 'service-environment/boot-refusals.json',
    place: ['refusals', '4', 'refusal'],
    filled: serviceEnvironmentBootRefusalsRefusalsNoServiceAccount({
      missing: '{missing}',
      service: '{service}',
    }),
  },
  {
    function: 'serviceEnvironmentBootRefusalsRefusalsUnset',
    table: 'service-environment/boot-refusals.json',
    place: ['refusals', '5', 'refusal'],
    filled: serviceEnvironmentBootRefusalsRefusalsUnset({
      field: '{field}',
      name: '{name}',
    }),
  },
  {
    function: 'serviceTelemetryLogLinesLoggerSimple',
    table: 'service-telemetry/log-lines.json',
    place: ['logger', 'simple'],
    filled: serviceTelemetryLogLinesLoggerSimple({
      timestamp: '{timestamp}',
      level: '{LEVEL}',
      message: '{message}',
    }),
  },
  {
    function: 'serviceTelemetryLogLinesSupervisorLine',
    table: 'service-telemetry/log-lines.json',
    place: ['supervisor', 'line'],
    filled: serviceTelemetryLogLinesSupervisorLine({
      time: '{time}',
      name: '{name}',
      count: '{count}',
    }),
  },
  {
    function: 'serviceTelemetryLogLinesSupervisorCounted',
    table: 'service-telemetry/log-lines.json',
    place: ['supervisor', 'counted'],
    filled: serviceTelemetryLogLinesSupervisorCounted({ name: '{name}' }),
  },
  {
    function: 'serviceTelemetryMessagesLoggedConfirmedFieldsDomain',
    table: 'service-telemetry/messages.json',
    place: ['logged', '0', 'fields', 'domain'],
    filled: serviceTelemetryMessagesLoggedConfirmedFieldsDomain({
      domain: '{domain}',
    }),
  },
  {
    function: 'serviceTelemetryMessagesLoggedConfirmedFieldsDid',
    table: 'service-telemetry/messages.json',
    place: ['logged', '0', 'fields', 'did'],
    filled: serviceTelemetryMessagesLoggedConfirmedFieldsDid({ did: '{did}' }),
  },
  {
    function: 'serviceTelemetryTelemetryResourceServiceName',
    table: 'service-telemetry/telemetry.json',
    place: ['resource', '0', 'default'],
    filled: serviceTelemetryTelemetryResourceServiceName({
      service: '{service}',
    }),
  },
  {
    function: 'smelterMessagesRefusalsRebuildIncomplete',
    table: 'smelter/messages.json',
    place: ['refusals', '0', 'message'],
    filled: smelterMessagesRefusalsRebuildIncomplete({
      failed: '{failed}',
      total: '{total}',
    }),
  },
  {
    function: 'smelterMessagesLoggedNotIndexedFieldsResourceId',
    table: 'smelter/messages.json',
    place: ['logged', '0', 'fields', 'resourceId'],
    filled: smelterMessagesLoggedNotIndexedFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'smelterMessagesLoggedNotIndexedFieldsReason',
    table: 'smelter/messages.json',
    place: ['logged', '0', 'fields', 'reason'],
    filled: smelterMessagesLoggedNotIndexedFieldsReason({ reason: '{reason}' }),
  },
  {
    function: 'smelterMessagesLoggedNotIndexedFieldsContentType',
    table: 'smelter/messages.json',
    place: ['logged', '0', 'fields', 'contentType'],
    filled: smelterMessagesLoggedNotIndexedFieldsContentType({
      mediaType: '{mediaType}',
    }),
  },
  {
    function: 'smelterMessagesLoggedNotIndexedFieldsContentChecksum',
    table: 'smelter/messages.json',
    place: ['logged', '0', 'fields', 'contentChecksum'],
    filled: smelterMessagesLoggedNotIndexedFieldsContentChecksum({
      checksum: '{checksum}',
    }),
  },
  {
    function: 'smelterMessagesLoggedContentUnreadFieldsResourceId',
    table: 'smelter/messages.json',
    place: ['logged', '1', 'fields', 'resourceId'],
    filled: smelterMessagesLoggedContentUnreadFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'smelterMessagesLoggedEventFailedFieldsResourceId',
    table: 'smelter/messages.json',
    place: ['logged', '2', 'fields', 'resourceId'],
    filled: smelterMessagesLoggedEventFailedFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'smelterMessagesLoggedEventFailedFieldsProvider',
    table: 'smelter/messages.json',
    place: ['logged', '2', 'fields', 'provider'],
    filled: smelterMessagesLoggedEventFailedFieldsProvider({
      provider: '{provider}',
    }),
  },
  {
    function: 'smelterMessagesLoggedEventFailedFieldsModel',
    table: 'smelter/messages.json',
    place: ['logged', '2', 'fields', 'model'],
    filled: smelterMessagesLoggedEventFailedFieldsModel({ model: '{model}' }),
  },
  {
    function: 'smelterMessagesLoggedEventFailedFieldsStatus',
    table: 'smelter/messages.json',
    place: ['logged', '2', 'fields', 'status'],
    filled: smelterMessagesLoggedEventFailedFieldsStatus({
      status: '{status}',
    }),
  },
  {
    function: 'weaverMessagesLoggedFrameUnrecordedFieldsChannel',
    table: 'weaver/messages.json',
    place: ['logged', '0', 'fields', 'channel'],
    filled: weaverMessagesLoggedFrameUnrecordedFieldsChannel({
      channel: '{channel}',
    }),
  },
  {
    function: 'weaverMessagesLoggedDivergentMissingNodeFieldsResourceId',
    table: 'weaver/messages.json',
    place: ['logged', '1', 'fields', 'resourceId'],
    filled: weaverMessagesLoggedDivergentMissingNodeFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId',
    table: 'weaver/messages.json',
    place: ['logged', '2', 'fields', 'resourceId'],
    filled: weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function:
      'weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId',
    table: 'weaver/messages.json',
    place: ['logged', '3', 'fields', 'resourceId'],
    filled: weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function:
      'weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId',
    table: 'weaver/messages.json',
    place: ['logged', '4', 'fields', 'resourceId'],
    filled: weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function:
      'weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId',
    table: 'weaver/messages.json',
    place: ['logged', '5', 'fields', 'resourceId'],
    filled:
      weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId({
        resourceId: '{resourceId}',
      }),
  },
  {
    function:
      'weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId',
    table: 'weaver/messages.json',
    place: ['logged', '6', 'fields', 'resourceId'],
    filled:
      weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId({
        resourceId: '{resourceId}',
      }),
  },
  {
    function: 'weaverMessagesLoggedRebuildMalformedFieldsError',
    table: 'weaver/messages.json',
    place: ['logged', '7', 'fields', 'error'],
    filled: weaverMessagesLoggedRebuildMalformedFieldsError({
      fault: '{fault}',
    }),
  },
  {
    function: 'workerMessagesBootKeyUnset',
    table: 'worker/messages.json',
    place: ['boot', '4', 'refusal'],
    filled: workerMessagesBootKeyUnset(),
  },
  {
    function: 'workerMessagesBootKeyUnreadable',
    table: 'worker/messages.json',
    place: ['boot', '5', 'refusal'],
    filled: workerMessagesBootKeyUnreadable(),
  },
  {
    function: 'workerMessagesBootKeyNotRsa',
    table: 'worker/messages.json',
    place: ['boot', '6', 'refusal'],
    filled: workerMessagesBootKeyNotRsa(),
  },
  {
    function: 'workerMessagesBootApiKeyUnset',
    table: 'worker/messages.json',
    place: ['boot', '7', 'refusal'],
    filled: workerMessagesBootApiKeyUnset({
      knowledgeBase: '{knowledgeBase}',
      engine: '{engine}',
    }),
  },
  {
    function: 'workerMessagesBootApiKeyUnnamed',
    table: 'worker/messages.json',
    place: ['boot', '8', 'refusal'],
    filled: workerMessagesBootApiKeyUnnamed({
      knowledgeBase: '{knowledgeBase}',
      engine: '{engine}',
      provider: '{provider}',
      refused: '{refused}',
    }),
  },
  {
    function: 'workerMessagesBootCatalogueRefused',
    table: 'worker/messages.json',
    place: ['boot', '9', 'refusal'],
    filled: workerMessagesBootCatalogueRefused({
      catalogue: '{catalogue}',
      knowledgeBase: '{knowledgeBase}',
      engine: '{engine}',
      refused: '{refused}',
    }),
  },
  {
    function: 'workerMessagesBootProviderUnmade',
    table: 'worker/messages.json',
    place: ['boot', '10', 'refusal'],
    filled: workerMessagesBootProviderUnmade({
      knowledgeBase: '{knowledgeBase}',
      engine: '{engine}',
      provider: '{provider}',
      refused: '{refused}',
    }),
  },
  {
    function: 'workerMessagesBootDomainTwice',
    table: 'worker/messages.json',
    place: ['boot', '11', 'refusal'],
    filled: workerMessagesBootDomainTwice({
      later: '{later}',
      earlier: '{earlier}',
    }),
  },
  {
    function: 'workerMessagesBootNoneAdmits',
    table: 'worker/messages.json',
    place: ['boot', '12', 'refusal'],
    filled: workerMessagesBootNoneAdmits(),
  },
  {
    function: 'workerMessagesBootCannotListen',
    table: 'worker/messages.json',
    place: ['boot', '13', 'refusal'],
    filled: workerMessagesBootCannotListen({ port: '{port}', why: '{why}' }),
  },
  {
    function: 'workerMessagesJobMark',
    table: 'worker/messages.json',
    place: ['job', 'mark'],
    filled: workerMessagesJobMark({ motivation: '{motivation}' }),
  },
  {
    function: 'workerMessagesErrorsUnextractable',
    table: 'worker/messages.json',
    place: ['errors', '0', 'error'],
    filled: workerMessagesErrorsUnextractable({
      job: '{job}',
      resourceId: '{resourceId}',
      mediaType: '{mediaType}',
    }),
  },
  {
    function: 'workerMessagesErrorsNotSettled',
    table: 'worker/messages.json',
    place: ['errors', '1', 'error'],
    filled: workerMessagesErrorsNotSettled({ resourceId: '{resourceId}' }),
  },
  {
    function: 'workerMessagesErrorsAnchoredDeclined',
    table: 'worker/messages.json',
    place: ['errors', '2', 'error'],
    filled: workerMessagesErrorsAnchoredDeclined({
      job: '{job}',
      resourceId: '{resourceId}',
      declined: '{declined}',
    }),
  },
  {
    function: 'workerMessagesErrorsNotServed',
    table: 'worker/messages.json',
    place: ['errors', '3', 'error'],
    filled: workerMessagesErrorsNotServed({ job: '{job}' }),
  },
  {
    function: 'workerMessagesErrorsNoProcessor',
    table: 'worker/messages.json',
    place: ['errors', '4', 'error'],
    filled: workerMessagesErrorsNoProcessor({ job: '{job}' }),
  },
  {
    function: 'workerMessagesErrorsWindowTooSmall',
    table: 'worker/messages.json',
    place: ['errors', '5', 'error'],
    filled: workerMessagesErrorsWindowTooSmall({
      contextTokens: '{contextTokens}',
      scaffoldTokens: '{scaffoldTokens}',
      inputBudget: '{inputBudget}',
    }),
  },
  {
    function: 'workerMessagesErrorsRefused',
    table: 'worker/messages.json',
    place: ['errors', '6', 'error'],
    filled: workerMessagesErrorsRefused({
      called: '{called}',
      status: '{status}',
      message: '{message}',
    }),
  },
  {
    function: 'workerMessagesErrorsGenerationUnanswered',
    table: 'worker/messages.json',
    place: ['errors', '7', 'error'],
    filled: workerMessagesErrorsGenerationUnanswered({
      model: '{model}',
      called: '{called}',
    }),
  },
  {
    function: 'workerMessagesErrorsGenerationFailed',
    table: 'worker/messages.json',
    place: ['errors', '8', 'error'],
    filled: workerMessagesErrorsGenerationFailed({
      called: '{called}',
      code: '{code}',
      why: '{why}',
    }),
  },
  {
    function: 'workerMessagesErrorsUnreadable',
    table: 'worker/messages.json',
    place: ['errors', '9', 'error'],
    filled: workerMessagesErrorsUnreadable({
      detail: '{detail}',
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesErrorsWaitStated',
    table: 'worker/messages.json',
    place: ['errors', '10', 'error'],
    filled: workerMessagesErrorsWaitStated({
      failure: '{failure}',
      said: '{said}',
    }),
  },
  {
    function: 'workerMessagesErrorsWithheld',
    table: 'worker/messages.json',
    place: ['errors', '11', 'error'],
    filled: workerMessagesErrorsWithheld({ reason: '{reason}', why: '{why}' }),
  },
  {
    function: 'workerMessagesErrorsNoStructuredOutputs',
    table: 'worker/messages.json',
    place: ['errors', '12', 'error'],
    filled: workerMessagesErrorsNoStructuredOutputs({ model: '{model}' }),
  },
  {
    function: 'workerMessagesErrorsCatalogueNoStructuredOutputs',
    table: 'worker/messages.json',
    place: ['errors', '13', 'error'],
    filled: workerMessagesErrorsCatalogueNoStructuredOutputs({
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesErrorsLimitsRefused',
    table: 'worker/messages.json',
    place: ['errors', '14', 'error'],
    filled: workerMessagesErrorsLimitsRefused({
      model: '{model}',
      source: '{source}',
      status: '{status}',
      message: '{message}',
    }),
  },
  {
    function: 'workerMessagesErrorsLimitsUnanswered',
    table: 'worker/messages.json',
    place: ['errors', '15', 'error'],
    filled: workerMessagesErrorsLimitsUnanswered({
      model: '{model}',
      source: '{source}',
    }),
  },
  {
    function: 'workerMessagesErrorsLimitsUnstated',
    table: 'worker/messages.json',
    place: ['errors', '16', 'error'],
    filled: workerMessagesErrorsLimitsUnstated({
      model: '{model}',
      source: '{source}',
    }),
  },
  {
    function: 'workerMessagesErrorsUnsupportedOutput',
    table: 'worker/messages.json',
    place: ['errors', '17', 'error'],
    filled: workerMessagesErrorsUnsupportedOutput({
      mediaType: '{mediaType}',
      generatable: '{generatable}',
    }),
  },
  {
    function: 'workerMessagesErrorsOverWindow',
    table: 'worker/messages.json',
    place: ['errors', '18', 'error'],
    filled: workerMessagesErrorsOverWindow({
      promptTokens: '{promptTokens}',
      maxTokens: '{maxTokens}',
      model: '{model}',
      contextTokens: '{contextTokens}',
    }),
  },
  {
    function: 'workerMessagesErrorsPdfCutOff',
    table: 'worker/messages.json',
    place: ['errors', '19', 'error'],
    filled: workerMessagesErrorsPdfCutOff({
      maxTokens: '{maxTokens}',
      said: '{said}',
    }),
  },
  {
    function: 'workerMessagesErrorsPdfUncompiled',
    table: 'worker/messages.json',
    place: ['errors', '20', 'error'],
    filled: workerMessagesErrorsPdfUncompiled({ said: '{said}' }),
  },
  {
    function: 'workerMessagesErrorsOutputTooLarge',
    table: 'worker/messages.json',
    place: ['errors', '21', 'error'],
    filled: workerMessagesErrorsOutputTooLarge({ bytes: '{bytes}' }),
  },
  {
    function: 'workerMessagesFactoryKeyRequired',
    table: 'worker/messages.json',
    place: ['factory', '0', 'refused'],
    filled: workerMessagesFactoryKeyRequired({ called: '{called}' }),
  },
  {
    function: 'workerMessagesFactoryCatalogueUnreadable',
    table: 'worker/messages.json',
    place: ['factory', '1', 'refused'],
    filled: workerMessagesFactoryCatalogueUnreadable({ why: '{why}' }),
  },
  {
    function: 'workerMessagesFactoryCatalogueLacksModel',
    table: 'worker/messages.json',
    place: ['factory', '2', 'refused'],
    filled: workerMessagesFactoryCatalogueLacksModel({
      generatedAt: '{generatedAt}',
      model: '{model}',
      provider: '{provider}',
    }),
  },
  {
    function: 'workerMessagesFactoryEffortUnsendable',
    table: 'worker/messages.json',
    place: ['factory', '3', 'refused'],
    filled: workerMessagesFactoryEffortUnsendable({
      effort: '{effort}',
      model: '{model}',
      called: '{called}',
    }),
  },
  {
    function: 'workerMessagesFactoryNotMade',
    table: 'worker/messages.json',
    place: ['factory', '4', 'refused'],
    filled: workerMessagesFactoryNotMade({ provider: '{provider}' }),
  },
  {
    function: 'workerMessagesFactoryUnready',
    table: 'worker/messages.json',
    place: ['factory', '5', 'refused'],
    filled: workerMessagesFactoryUnready({ called: '{called}', why: '{why}' }),
  },
  {
    function: 'workerMessagesDetailsNotJson',
    table: 'worker/messages.json',
    place: ['details', '0', 'detail'],
    filled: workerMessagesDetailsNotJson(),
  },
  {
    function: 'workerMessagesDetailsNotArray',
    table: 'worker/messages.json',
    place: ['details', '1', 'detail'],
    filled: workerMessagesDetailsNotArray({ kind: '{kind}' }),
  },
  {
    function: 'workerMessagesDetailsEmpty',
    table: 'worker/messages.json',
    place: ['details', '2', 'detail'],
    filled: workerMessagesDetailsEmpty(),
  },
  {
    function: 'workerMessagesDetailsNotAnObject',
    table: 'worker/messages.json',
    place: ['details', '3', 'detail'],
    filled: workerMessagesDetailsNotAnObject(),
  },
  {
    function: 'workerMessagesDetailsSeveral',
    table: 'worker/messages.json',
    place: ['details', '4', 'detail'],
    filled: workerMessagesDetailsSeveral({ count: '{count}' }),
  },
  {
    function: 'workerMessagesDetailsNoElements',
    table: 'worker/messages.json',
    place: ['details', '5', 'detail'],
    filled: workerMessagesDetailsNoElements(),
  },
  {
    function: 'workerMessagesWaitsSeconds',
    table: 'worker/messages.json',
    place: ['waits', '0', 'said'],
    filled: workerMessagesWaitsSeconds({ seconds: '{seconds}' }),
  },
  {
    function: 'workerMessagesWaitsMilliseconds',
    table: 'worker/messages.json',
    place: ['waits', '1', 'said'],
    filled: workerMessagesWaitsMilliseconds({ milliseconds: '{milliseconds}' }),
  },
  {
    function: 'workerMessagesWaitsDelay',
    table: 'worker/messages.json',
    place: ['waits', '2', 'said'],
    filled: workerMessagesWaitsDelay({ delay: '{delay}' }),
  },
  {
    function: 'workerMessagesSaidLimitsFromOllama',
    table: 'worker/messages.json',
    place: ['said', '0', 'said'],
    filled: workerMessagesSaidLimitsFromOllama(),
  },
  {
    function: 'workerMessagesSaidLimitsFromAnthropic',
    table: 'worker/messages.json',
    place: ['said', '1', 'said'],
    filled: workerMessagesSaidLimitsFromAnthropic(),
  },
  {
    function: 'workerMessagesSaidLimitsFromGoogle',
    table: 'worker/messages.json',
    place: ['said', '2', 'said'],
    filled: workerMessagesSaidLimitsFromGoogle(),
  },
  {
    function: 'workerMessagesSaidLimitsFromTogether',
    table: 'worker/messages.json',
    place: ['said', '3', 'said'],
    filled: workerMessagesSaidLimitsFromTogether(),
  },
  {
    function: 'workerMessagesSaidCompileTimedOut',
    table: 'worker/messages.json',
    place: ['said', '4', 'said'],
    filled: workerMessagesSaidCompileTimedOut({ seconds: '{seconds}' }),
  },
  {
    function: 'workerMessagesStopDetailsCategory',
    table: 'worker/messages.json',
    place: ['stopDetails', '0', 'said'],
    filled: workerMessagesStopDetailsCategory({ category: '{category}' }),
  },
  {
    function: 'workerMessagesStopDetailsPromptBlocked',
    table: 'worker/messages.json',
    place: ['stopDetails', '1', 'said'],
    filled: workerMessagesStopDetailsPromptBlocked(),
  },
  {
    function: 'workerMessagesStopDetailsExplanation',
    table: 'worker/messages.json',
    place: ['stopDetails', '2', 'said'],
    filled: workerMessagesStopDetailsExplanation({
      explanation: '{explanation}',
    }),
  },
  {
    function: 'workerMessagesLoggedRefusedFieldsDomain',
    table: 'worker/messages.json',
    place: ['logged', '0', 'fields', 'domain'],
    filled: workerMessagesLoggedRefusedFieldsDomain({ domain: '{domain}' }),
  },
  {
    function: 'workerMessagesLoggedTroubleFieldsDomain',
    table: 'worker/messages.json',
    place: ['logged', '1', 'fields', 'domain'],
    filled: workerMessagesLoggedTroubleFieldsDomain({ domain: '{domain}' }),
  },
  {
    function: 'workerMessagesLoggedOllamaAskedFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '2', 'fields', 'model'],
    filled: workerMessagesLoggedOllamaAskedFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedOllamaAskedFieldsPromptLength',
    table: 'worker/messages.json',
    place: ['logged', '2', 'fields', 'promptLength'],
    filled: workerMessagesLoggedOllamaAskedFieldsPromptLength({
      promptLength: '{promptLength}',
    }),
  },
  {
    function: 'workerMessagesLoggedOllamaAskedFieldsMaxTokens',
    table: 'worker/messages.json',
    place: ['logged', '2', 'fields', 'maxTokens'],
    filled: workerMessagesLoggedOllamaAskedFieldsMaxTokens({
      maxTokens: '{maxTokens}',
    }),
  },
  {
    function: 'workerMessagesLoggedOllamaThinkingFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '3', 'fields', 'model'],
    filled: workerMessagesLoggedOllamaThinkingFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedOllamaThinkingFieldsThinkingChars',
    table: 'worker/messages.json',
    place: ['logged', '3', 'fields', 'thinkingChars'],
    filled: workerMessagesLoggedOllamaThinkingFieldsThinkingChars({
      thinkingChars: '{thinkingChars}',
    }),
  },
  {
    function: 'workerMessagesLoggedOllamaEmptyFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '4', 'fields', 'model'],
    filled: workerMessagesLoggedOllamaEmptyFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedOllamaEmptyFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '4', 'fields', 'stopReason'],
    filled: workerMessagesLoggedOllamaEmptyFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedOllamaAnsweredFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '5', 'fields', 'model'],
    filled: workerMessagesLoggedOllamaAnsweredFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedOllamaAnsweredFieldsTextLength',
    table: 'worker/messages.json',
    place: ['logged', '5', 'fields', 'textLength'],
    filled: workerMessagesLoggedOllamaAnsweredFieldsTextLength({
      textLength: '{textLength}',
    }),
  },
  {
    function: 'workerMessagesLoggedOllamaAnsweredFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '5', 'fields', 'stopReason'],
    filled: workerMessagesLoggedOllamaAnsweredFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedAskedFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '6', 'fields', 'model'],
    filled: workerMessagesLoggedAskedFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedAskedFieldsPromptLength',
    table: 'worker/messages.json',
    place: ['logged', '6', 'fields', 'promptLength'],
    filled: workerMessagesLoggedAskedFieldsPromptLength({
      promptLength: '{promptLength}',
    }),
  },
  {
    function: 'workerMessagesLoggedAskedFieldsMaxTokens',
    table: 'worker/messages.json',
    place: ['logged', '6', 'fields', 'maxTokens'],
    filled: workerMessagesLoggedAskedFieldsMaxTokens({
      maxTokens: '{maxTokens}',
    }),
  },
  {
    function: 'workerMessagesLoggedAskedStructuredFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '7', 'fields', 'model'],
    filled: workerMessagesLoggedAskedStructuredFieldsModel({
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedAskedStructuredFieldsPromptLength',
    table: 'worker/messages.json',
    place: ['logged', '7', 'fields', 'promptLength'],
    filled: workerMessagesLoggedAskedStructuredFieldsPromptLength({
      promptLength: '{promptLength}',
    }),
  },
  {
    function: 'workerMessagesLoggedAskedStructuredFieldsMaxTokens',
    table: 'worker/messages.json',
    place: ['logged', '7', 'fields', 'maxTokens'],
    filled: workerMessagesLoggedAskedStructuredFieldsMaxTokens({
      maxTokens: '{maxTokens}',
    }),
  },
  {
    function: 'workerMessagesLoggedAnsweredFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '8', 'fields', 'model'],
    filled: workerMessagesLoggedAnsweredFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedAnsweredFieldsTextLength',
    table: 'worker/messages.json',
    place: ['logged', '8', 'fields', 'textLength'],
    filled: workerMessagesLoggedAnsweredFieldsTextLength({
      textLength: '{textLength}',
    }),
  },
  {
    function: 'workerMessagesLoggedAnsweredFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '8', 'fields', 'stopReason'],
    filled: workerMessagesLoggedAnsweredFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedAnsweredStructuredFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '9', 'fields', 'model'],
    filled: workerMessagesLoggedAnsweredStructuredFieldsModel({
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedAnsweredStructuredFieldsItems',
    table: 'worker/messages.json',
    place: ['logged', '9', 'fields', 'items'],
    filled: workerMessagesLoggedAnsweredStructuredFieldsItems({
      items: '{items}',
    }),
  },
  {
    function: 'workerMessagesLoggedAnsweredStructuredFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '9', 'fields', 'stopReason'],
    filled: workerMessagesLoggedAnsweredStructuredFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedAnthropicEmptyFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '10', 'fields', 'model'],
    filled: workerMessagesLoggedAnthropicEmptyFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedAnthropicEmptyFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '10', 'fields', 'stopReason'],
    filled: workerMessagesLoggedAnthropicEmptyFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedGoogleEmptyFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '11', 'fields', 'model'],
    filled: workerMessagesLoggedGoogleEmptyFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedGoogleEmptyFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '11', 'fields', 'stopReason'],
    filled: workerMessagesLoggedGoogleEmptyFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedOpenaiEmptyFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '12', 'fields', 'model'],
    filled: workerMessagesLoggedOpenaiEmptyFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedOpenaiEmptyFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '12', 'fields', 'stopReason'],
    filled: workerMessagesLoggedOpenaiEmptyFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedTogetherEmptyFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '13', 'fields', 'model'],
    filled: workerMessagesLoggedTogetherEmptyFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedTogetherEmptyFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '13', 'fields', 'stopReason'],
    filled: workerMessagesLoggedTogetherEmptyFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedTogetherThinkingFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '14', 'fields', 'model'],
    filled: workerMessagesLoggedTogetherThinkingFieldsModel({
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedTogetherThinkingFieldsThinkingChars',
    table: 'worker/messages.json',
    place: ['logged', '14', 'fields', 'thinkingChars'],
    filled: workerMessagesLoggedTogetherThinkingFieldsThinkingChars({
      thinkingChars: '{thinkingChars}',
    }),
  },
  {
    function: 'workerMessagesLoggedTogetherWindowFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '15', 'fields', 'model'],
    filled: workerMessagesLoggedTogetherWindowFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedTogetherWindowFieldsContextTokens',
    table: 'worker/messages.json',
    place: ['logged', '15', 'fields', 'contextTokens'],
    filled: workerMessagesLoggedTogetherWindowFieldsContextTokens({
      contextTokens: '{contextTokens}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationRefusedFieldsProvider',
    table: 'worker/messages.json',
    place: ['logged', '16', 'fields', 'provider'],
    filled: workerMessagesLoggedGenerationRefusedFieldsProvider({
      provider: '{provider}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationRefusedFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '16', 'fields', 'model'],
    filled: workerMessagesLoggedGenerationRefusedFieldsModel({
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationRefusedFieldsStatus',
    table: 'worker/messages.json',
    place: ['logged', '16', 'fields', 'status'],
    filled: workerMessagesLoggedGenerationRefusedFieldsStatus({
      status: '{status}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationRefusedFieldsSaid',
    table: 'worker/messages.json',
    place: ['logged', '16', 'fields', 'said'],
    filled: workerMessagesLoggedGenerationRefusedFieldsSaid({
      message: '{message}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationUnansweredFieldsProvider',
    table: 'worker/messages.json',
    place: ['logged', '17', 'fields', 'provider'],
    filled: workerMessagesLoggedGenerationUnansweredFieldsProvider({
      provider: '{provider}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationUnansweredFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '17', 'fields', 'model'],
    filled: workerMessagesLoggedGenerationUnansweredFieldsModel({
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationFailedFieldsProvider',
    table: 'worker/messages.json',
    place: ['logged', '18', 'fields', 'provider'],
    filled: workerMessagesLoggedGenerationFailedFieldsProvider({
      provider: '{provider}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationFailedFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '18', 'fields', 'model'],
    filled: workerMessagesLoggedGenerationFailedFieldsModel({
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationFailedFieldsCode',
    table: 'worker/messages.json',
    place: ['logged', '18', 'fields', 'code'],
    filled: workerMessagesLoggedGenerationFailedFieldsCode({ code: '{code}' }),
  },
  {
    function: 'workerMessagesLoggedNotAnObjectFieldsProvider',
    table: 'worker/messages.json',
    place: ['logged', '19', 'fields', 'provider'],
    filled: workerMessagesLoggedNotAnObjectFieldsProvider({
      provider: '{provider}',
    }),
  },
  {
    function: 'workerMessagesLoggedNotAnObjectFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '19', 'fields', 'model'],
    filled: workerMessagesLoggedNotAnObjectFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedSeveralFieldsProvider',
    table: 'worker/messages.json',
    place: ['logged', '20', 'fields', 'provider'],
    filled: workerMessagesLoggedSeveralFieldsProvider({
      provider: '{provider}',
    }),
  },
  {
    function: 'workerMessagesLoggedSeveralFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '20', 'fields', 'model'],
    filled: workerMessagesLoggedSeveralFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedSeveralFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '20', 'fields', 'stopReason'],
    filled: workerMessagesLoggedSeveralFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedSeveralFieldsAnswers',
    table: 'worker/messages.json',
    place: ['logged', '20', 'fields', 'answers'],
    filled: workerMessagesLoggedSeveralFieldsAnswers({ count: '{count}' }),
  },
  {
    function: 'workerMessagesLoggedWithheldFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '21', 'fields', 'model'],
    filled: workerMessagesLoggedWithheldFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedWithheldFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '21', 'fields', 'stopReason'],
    filled: workerMessagesLoggedWithheldFieldsStopReason({
      reason: '{reason}',
    }),
  },
  {
    function: 'workerMessagesLoggedUnreadableFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '22', 'fields', 'model'],
    filled: workerMessagesLoggedUnreadableFieldsModel({ model: '{model}' }),
  },
  {
    function: 'workerMessagesLoggedUnreadableFieldsTextLength',
    table: 'worker/messages.json',
    place: ['logged', '22', 'fields', 'textLength'],
    filled: workerMessagesLoggedUnreadableFieldsTextLength({
      textLength: '{textLength}',
    }),
  },
  {
    function: 'workerMessagesLoggedUnreadableFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '22', 'fields', 'stopReason'],
    filled: workerMessagesLoggedUnreadableFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedLimitsUnlearnedFieldsEngine',
    table: 'worker/messages.json',
    place: ['logged', '23', 'fields', 'engine'],
    filled: workerMessagesLoggedLimitsUnlearnedFieldsEngine({
      provider: '{provider}',
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedLimitsLateFieldsEngine',
    table: 'worker/messages.json',
    place: ['logged', '24', 'fields', 'engine'],
    filled: workerMessagesLoggedLimitsLateFieldsEngine({
      provider: '{provider}',
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedLimitsLateFieldsBudgetMs',
    table: 'worker/messages.json',
    place: ['logged', '24', 'fields', 'budgetMs'],
    filled: workerMessagesLoggedLimitsLateFieldsBudgetMs({
      budgetMs: '{budgetMs}',
    }),
  },
  {
    function: 'workerMessagesLoggedLimitsMissedFieldsMissed',
    table: 'worker/messages.json',
    place: ['logged', '25', 'fields', 'missed'],
    filled: workerMessagesLoggedLimitsMissedFieldsMissed({
      missed: '{missed}',
    }),
  },
  {
    function: 'workerMessagesLoggedLimitsUnsentFieldsOperation',
    table: 'worker/messages.json',
    place: ['logged', '26', 'fields', 'operation'],
    filled: workerMessagesLoggedLimitsUnsentFieldsOperation({
      operation: '{operation}',
    }),
  },
  {
    function: 'workerMessagesLoggedPdfRepairedFieldsAttempt',
    table: 'worker/messages.json',
    place: ['logged', '27', 'fields', 'attempt'],
    filled: workerMessagesLoggedPdfRepairedFieldsAttempt({
      attempt: '{attempt}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationsUnmarkedFieldsCitations',
    table: 'worker/messages.json',
    place: ['logged', '28', 'fields', 'citations'],
    filled: workerMessagesLoggedCitationsUnmarkedFieldsCitations({
      citations: '{citations}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationUnlandedFieldsCitedResourceId',
    table: 'worker/messages.json',
    place: ['logged', '29', 'fields', 'citedResourceId'],
    filled: workerMessagesLoggedCitationUnlandedFieldsCitedResourceId({
      citedResourceId: '{citedResourceId}',
    }),
  },
  {
    function: 'workerMessagesLoggedPdfTextAbsentFieldsJobId',
    table: 'worker/messages.json',
    place: ['logged', '30', 'fields', 'jobId'],
    filled: workerMessagesLoggedPdfTextAbsentFieldsJobId({ jobId: '{jobId}' }),
  },
  {
    function: 'workerMessagesLoggedPdfTextAbsentFieldsResourceId',
    table: 'worker/messages.json',
    place: ['logged', '30', 'fields', 'resourceId'],
    filled: workerMessagesLoggedPdfTextAbsentFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'workerMessagesLoggedPdfTextAbsentFieldsCitations',
    table: 'worker/messages.json',
    place: ['logged', '30', 'fields', 'citations'],
    filled: workerMessagesLoggedPdfTextAbsentFieldsCitations({
      citations: '{citations}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationUnfoundFieldsJobId',
    table: 'worker/messages.json',
    place: ['logged', '31', 'fields', 'jobId'],
    filled: workerMessagesLoggedCitationUnfoundFieldsJobId({
      jobId: '{jobId}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationUnfoundFieldsResourceId',
    table: 'worker/messages.json',
    place: ['logged', '31', 'fields', 'resourceId'],
    filled: workerMessagesLoggedCitationUnfoundFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationUnfoundFieldsCitedResourceId',
    table: 'worker/messages.json',
    place: ['logged', '31', 'fields', 'citedResourceId'],
    filled: workerMessagesLoggedCitationUnfoundFieldsCitedResourceId({
      citedResourceId: '{citedResourceId}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationUnfoundFieldsLandedPage',
    table: 'worker/messages.json',
    place: ['logged', '31', 'fields', 'landedPage'],
    filled: workerMessagesLoggedCitationUnfoundFieldsLandedPage({
      landedPage: '{landedPage}',
    }),
  },
  {
    function: 'workerMessagesLoggedClaimDeclinedFieldsDomain',
    table: 'worker/messages.json',
    place: ['logged', '32', 'fields', 'domain'],
    filled: workerMessagesLoggedClaimDeclinedFieldsDomain({
      domain: '{domain}',
    }),
  },
  {
    function: 'workerMessagesLoggedCancelRequestedFieldsJobId',
    table: 'worker/messages.json',
    place: ['logged', '33', 'fields', 'jobId'],
    filled: workerMessagesLoggedCancelRequestedFieldsJobId({
      jobId: '{jobId}',
    }),
  },
  {
    function: 'workerMessagesLoggedJobFailedFieldsJobId',
    table: 'worker/messages.json',
    place: ['logged', '34', 'fields', 'jobId'],
    filled: workerMessagesLoggedJobFailedFieldsJobId({ jobId: '{jobId}' }),
  },
  {
    function: 'workerMessagesLoggedFailureUnsentFieldsJobId',
    table: 'worker/messages.json',
    place: ['logged', '35', 'fields', 'jobId'],
    filled: workerMessagesLoggedFailureUnsentFieldsJobId({ jobId: '{jobId}' }),
  },
  {
    function: 'workerMessagesLoggedGenerationOutOfTimeFieldsProvider',
    table: 'worker/messages.json',
    place: ['logged', '36', 'fields', 'provider'],
    filled: workerMessagesLoggedGenerationOutOfTimeFieldsProvider({
      provider: '{provider}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationOutOfTimeFieldsModel',
    table: 'worker/messages.json',
    place: ['logged', '36', 'fields', 'model'],
    filled: workerMessagesLoggedGenerationOutOfTimeFieldsModel({
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationOutOfTimeFieldsLabel',
    table: 'worker/messages.json',
    place: ['logged', '36', 'fields', 'label'],
    filled: workerMessagesLoggedGenerationOutOfTimeFieldsLabel({
      provider: '{provider}',
      model: '{model}',
    }),
  },
  {
    function: 'workerMessagesLoggedGenerationOutOfTimeFieldsBoundMs',
    table: 'worker/messages.json',
    place: ['logged', '36', 'fields', 'boundMs'],
    filled: workerMessagesLoggedGenerationOutOfTimeFieldsBoundMs({
      boundMs: '{boundMs}',
    }),
  },
  {
    function: 'workerMessagesLoggedPieceHalvedFieldsDepth',
    table: 'worker/messages.json',
    place: ['logged', '37', 'fields', 'depth'],
    filled: workerMessagesLoggedPieceHalvedFieldsDepth({ depth: '{depth}' }),
  },
  {
    function: 'workerMessagesLoggedPieceHalvedFieldsPieceChars',
    table: 'worker/messages.json',
    place: ['logged', '37', 'fields', 'pieceChars'],
    filled: workerMessagesLoggedPieceHalvedFieldsPieceChars({
      pieceChars: '{pieceChars}',
    }),
  },
  {
    function: 'workerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens',
    table: 'worker/messages.json',
    place: ['logged', '37', 'fields', 'nextChunkSizeTokens'],
    filled: workerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens({
      size: '{size}',
    }),
  },
  {
    function: 'workerMessagesLoggedPieceAskedAgainFieldsPieceChars',
    table: 'worker/messages.json',
    place: ['logged', '38', 'fields', 'pieceChars'],
    filled: workerMessagesLoggedPieceAskedAgainFieldsPieceChars({
      pieceChars: '{pieceChars}',
    }),
  },
  {
    function: 'workerMessagesLoggedPieceAskedAgainFieldsPieceTokens',
    table: 'worker/messages.json',
    place: ['logged', '38', 'fields', 'pieceTokens'],
    filled: workerMessagesLoggedPieceAskedAgainFieldsPieceTokens({
      pieceTokens: '{pieceTokens}',
    }),
  },
  {
    function: 'workerMessagesLoggedPieceKeptFieldsPieceChars',
    table: 'worker/messages.json',
    place: ['logged', '39', 'fields', 'pieceChars'],
    filled: workerMessagesLoggedPieceKeptFieldsPieceChars({
      pieceChars: '{pieceChars}',
    }),
  },
  {
    function: 'workerMessagesLoggedPieceKeptFieldsPieceTokens',
    table: 'worker/messages.json',
    place: ['logged', '39', 'fields', 'pieceTokens'],
    filled: workerMessagesLoggedPieceKeptFieldsPieceTokens({
      pieceTokens: '{pieceTokens}',
    }),
  },
  {
    function: 'workerMessagesLoggedPieceKeptFieldsSalvaged',
    table: 'worker/messages.json',
    place: ['logged', '39', 'fields', 'salvaged'],
    filled: workerMessagesLoggedPieceKeptFieldsSalvaged({
      mentions: '{mentions}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtractionAskedFieldsEntityTypes',
    table: 'worker/messages.json',
    place: ['logged', '40', 'fields', 'entityTypes'],
    filled: workerMessagesLoggedExtractionAskedFieldsEntityTypes({
      entityType: '{entityType}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtractionAskedFieldsChars',
    table: 'worker/messages.json',
    place: ['logged', '40', 'fields', 'chars'],
    filled: workerMessagesLoggedExtractionAskedFieldsChars({
      textLength: '{textLength}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens',
    table: 'worker/messages.json',
    place: ['logged', '40', 'fields', 'openingChunkSizeTokens'],
    filled: workerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens({
      size: '{size}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens',
    table: 'worker/messages.json',
    place: ['logged', '40', 'fields', 'ceilingChunkSizeTokens'],
    filled: workerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens({
      ceiling: '{ceiling}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtractionAskedFieldsOutputBudget',
    table: 'worker/messages.json',
    place: ['logged', '40', 'fields', 'outputBudget'],
    filled: workerMessagesLoggedExtractionAskedFieldsOutputBudget({
      output: '{output}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtractionAnsweredFieldsAt',
    table: 'worker/messages.json',
    place: ['logged', '41', 'fields', 'at'],
    filled: workerMessagesLoggedExtractionAnsweredFieldsAt({ at: '{at}' }),
  },
  {
    function: 'workerMessagesLoggedExtractionAnsweredFieldsTotalChars',
    table: 'worker/messages.json',
    place: ['logged', '41', 'fields', 'totalChars'],
    filled: workerMessagesLoggedExtractionAnsweredFieldsTotalChars({
      textLength: '{textLength}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens',
    table: 'worker/messages.json',
    place: ['logged', '41', 'fields', 'chunkSizeTokens'],
    filled: workerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens({
      size: '{size}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtractionAnsweredFieldsPieceChars',
    table: 'worker/messages.json',
    place: ['logged', '41', 'fields', 'pieceChars'],
    filled: workerMessagesLoggedExtractionAnsweredFieldsPieceChars({
      pieceChars: '{pieceChars}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtractionAnsweredFieldsItems',
    table: 'worker/messages.json',
    place: ['logged', '41', 'fields', 'items'],
    filled: workerMessagesLoggedExtractionAnsweredFieldsItems({
      items: '{items}',
    }),
  },
  {
    function: 'workerMessagesLoggedCountFailedFieldsPieceChars',
    table: 'worker/messages.json',
    place: ['logged', '42', 'fields', 'pieceChars'],
    filled: workerMessagesLoggedCountFailedFieldsPieceChars({
      pieceChars: '{pieceChars}',
    }),
  },
  {
    function: 'workerMessagesLoggedCountUnansweredFieldsPieceChars',
    table: 'worker/messages.json',
    place: ['logged', '43', 'fields', 'pieceChars'],
    filled: workerMessagesLoggedCountUnansweredFieldsPieceChars({
      pieceChars: '{pieceChars}',
    }),
  },
  {
    function: 'workerMessagesLoggedCountUnansweredFieldsStopReason',
    table: 'worker/messages.json',
    place: ['logged', '43', 'fields', 'stopReason'],
    filled: workerMessagesLoggedCountUnansweredFieldsStopReason({
      stopReason: '{stopReason}',
    }),
  },
  {
    function: 'workerMessagesLoggedCountUnansweredFieldsElements',
    table: 'worker/messages.json',
    place: ['logged', '43', 'fields', 'elements'],
    filled: workerMessagesLoggedCountUnansweredFieldsElements({
      elements: '{elements}',
    }),
  },
  {
    function: 'workerMessagesLoggedProposalsReadFieldsMotivation',
    table: 'worker/messages.json',
    place: ['logged', '44', 'fields', 'motivation'],
    filled: workerMessagesLoggedProposalsReadFieldsMotivation({
      motivation: '{motivation}',
    }),
  },
  {
    function: 'workerMessagesLoggedProposalsReadFieldsProposals',
    table: 'worker/messages.json',
    place: ['logged', '44', 'fields', 'proposals'],
    filled: workerMessagesLoggedProposalsReadFieldsProposals({
      proposals: '{proposals}',
    }),
  },
  {
    function: 'workerMessagesLoggedProposalsReadFieldsElements',
    table: 'worker/messages.json',
    place: ['logged', '44', 'fields', 'elements'],
    filled: workerMessagesLoggedProposalsReadFieldsElements({
      elements: '{elements}',
    }),
  },
  {
    function: 'workerMessagesLoggedMentionOfAnotherTypeFieldsText',
    table: 'worker/messages.json',
    place: ['logged', '46', 'fields', 'text'],
    filled: workerMessagesLoggedMentionOfAnotherTypeFieldsText({
      exact: '{exact}',
    }),
  },
  {
    function: 'workerMessagesLoggedMentionOfAnotherTypeFieldsEntityType',
    table: 'worker/messages.json',
    place: ['logged', '46', 'fields', 'entityType'],
    filled: workerMessagesLoggedMentionOfAnotherTypeFieldsEntityType({
      entityType: '{entityType}',
    }),
  },
  {
    function: 'workerMessagesLoggedMentionUnfoundFieldsText',
    table: 'worker/messages.json',
    place: ['logged', '47', 'fields', 'text'],
    filled: workerMessagesLoggedMentionUnfoundFieldsText({ exact: '{exact}' }),
  },
  {
    function: 'workerMessagesLoggedMentionUnfoundFieldsEntityType',
    table: 'worker/messages.json',
    place: ['logged', '47', 'fields', 'entityType'],
    filled: workerMessagesLoggedMentionUnfoundFieldsEntityType({
      entityType: '{entityType}',
    }),
  },
  {
    function: 'workerMessagesLoggedProposalUnfoundFieldsMotivation',
    table: 'worker/messages.json',
    place: ['logged', '48', 'fields', 'motivation'],
    filled: workerMessagesLoggedProposalUnfoundFieldsMotivation({
      motivation: '{motivation}',
    }),
  },
  {
    function: 'workerMessagesLoggedProposalUnfoundFieldsText',
    table: 'worker/messages.json',
    place: ['logged', '48', 'fields', 'text'],
    filled: workerMessagesLoggedProposalUnfoundFieldsText({ exact: '{exact}' }),
  },
  {
    function: 'workerMessagesLoggedTagUnfoundFieldsMotivation',
    table: 'worker/messages.json',
    place: ['logged', '49', 'fields', 'motivation'],
    filled: workerMessagesLoggedTagUnfoundFieldsMotivation(),
  },
  {
    function: 'workerMessagesLoggedTagUnfoundFieldsCategory',
    table: 'worker/messages.json',
    place: ['logged', '49', 'fields', 'category'],
    filled: workerMessagesLoggedTagUnfoundFieldsCategory({
      category: '{category}',
    }),
  },
  {
    function: 'workerMessagesLoggedTagUnfoundFieldsText',
    table: 'worker/messages.json',
    place: ['logged', '49', 'fields', 'text'],
    filled: workerMessagesLoggedTagUnfoundFieldsText({ exact: '{exact}' }),
  },
  {
    function: 'workerMessagesLoggedAnchoredInDoubtFieldsLabel',
    table: 'worker/messages.json',
    place: ['logged', '50', 'fields', 'label'],
    filled: workerMessagesLoggedAnchoredInDoubtFieldsLabel({
      label: '{label}',
    }),
  },
  {
    function: 'workerMessagesLoggedAnchoredInDoubtFieldsText',
    table: 'worker/messages.json',
    place: ['logged', '50', 'fields', 'text'],
    filled: workerMessagesLoggedAnchoredInDoubtFieldsText({ exact: '{exact}' }),
  },
  {
    function: 'workerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod',
    table: 'worker/messages.json',
    place: ['logged', '50', 'fields', 'anchorMethod'],
    filled: workerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod({
      anchorMethod: '{anchorMethod}',
    }),
  },
  {
    function: 'workerMessagesLoggedTaskUnknownFieldsTask',
    table: 'worker/messages.json',
    place: ['logged', '51', 'fields', 'task'],
    filled: workerMessagesLoggedTaskUnknownFieldsTask({ task: '{task}' }),
  },
  {
    function: 'workerMessagesLoggedStructureUnknownFieldsStructure',
    table: 'worker/messages.json',
    place: ['logged', '52', 'fields', 'structure'],
    filled: workerMessagesLoggedStructureUnknownFieldsStructure({
      structure: '{structure}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationUnshownFieldsResourceId',
    table: 'worker/messages.json',
    place: ['logged', '53', 'fields', 'resourceId'],
    filled: workerMessagesLoggedCitationUnshownFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationAnnotationUnshownFieldsResourceId',
    table: 'worker/messages.json',
    place: ['logged', '54', 'fields', 'resourceId'],
    filled: workerMessagesLoggedCitationAnnotationUnshownFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId',
    table: 'worker/messages.json',
    place: ['logged', '54', 'fields', 'annotationId'],
    filled: workerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId({
      annotationId: '{annotationId}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationUnnamedFieldsResourceId',
    table: 'worker/messages.json',
    place: ['logged', '55', 'fields', 'resourceId'],
    filled: workerMessagesLoggedCitationUnnamedFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationRepeatedFieldsResourceId',
    table: 'worker/messages.json',
    place: ['logged', '56', 'fields', 'resourceId'],
    filled: workerMessagesLoggedCitationRepeatedFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationPassageUnreadFieldsResourceId',
    table: 'worker/messages.json',
    place: ['logged', '57', 'fields', 'resourceId'],
    filled: workerMessagesLoggedCitationPassageUnreadFieldsResourceId({
      resourceId: '{resourceId}',
    }),
  },
  {
    function: 'workerMessagesLoggedCitationPassageUnreadFieldsAnnotationId',
    table: 'worker/messages.json',
    place: ['logged', '57', 'fields', 'annotationId'],
    filled: workerMessagesLoggedCitationPassageUnreadFieldsAnnotationId({
      annotationId: '{annotationId}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtensionOfAnotherFormatFieldsJobId',
    table: 'worker/messages.json',
    place: ['logged', '58', 'fields', 'jobId'],
    filled: workerMessagesLoggedExtensionOfAnotherFormatFieldsJobId({
      jobId: '{jobId}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri',
    table: 'worker/messages.json',
    place: ['logged', '58', 'fields', 'storageUri'],
    filled: workerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri({
      storageUri: '{storageUri}',
    }),
  },
  {
    function: 'workerMessagesLoggedExtensionOfAnotherFormatFieldsFormat',
    table: 'worker/messages.json',
    place: ['logged', '58', 'fields', 'format'],
    filled: workerMessagesLoggedExtensionOfAnotherFormatFieldsFormat({
      mediaType: '{mediaType}',
    }),
  },
  {
    function:
      'workerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension',
    table: 'worker/messages.json',
    place: ['logged', '58', 'fields', 'expectedExtension'],
    filled: workerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension(
      { extension: '{extension}' },
    ),
  },
];

/** Every text's function, called with each placeholder its own name and a number in the digits its table states, beside the table and the place of the text it fills. Each that takes a number. */
export const NUMBERED: readonly Numbered[] = [
  {
    function: 'archivistLayoutEventFileName',
    table: 'archivist/layout.json',
    place: ['eventFile', 'name'],
    number: '123456',
    filled: archivistLayoutEventFileName({ number: 123456 }),
  },
];
