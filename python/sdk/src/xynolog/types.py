# Generated from the component schemas of protocol/specs/src/openapi.json, the records of its tables, its client types and the services' tables' schemas; do not edit.
# Regenerate: make generate (codegen/lib/python_types/python_types.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The protocol's shapes: a model for every component schema, table record and service table that is an object, and a type for every other."""

from __future__ import annotations

from collections.abc import AsyncGenerator, Callable
from dataclasses import dataclass
from os import PathLike
from xynolog._binary_text import StandardBase64
from typing import Annotated, Literal, NewType, final
from pydantic import JsonValue, Field
from xynolog.model import WireModel
from xynolog.identifiers import AnnotationId, CallId, ConversationId, JobId, KbDid, ResourceId, RunId, TurnId, UserId
from xynolog.error_codes import BusRequestErrorCode, ControlErrorCode, JobErrorCode, TransportErrorCode

__all__ = [
    "AboutParams",
    "AboutResult",
    "AccessToken",
    "AddRepresentationResponse",
    "AddedRepresentationRole",
    "Agent",
    "AgentPerson",
    "AgentSoftware",
    "AnchorMethod",
    "AnchorRect",
    "AnchoredText",
    "AnchoredTextAbsent",
    "AnchoredTextAnswer",
    "AnchoredTextFields",
    "AnchoredTextFieldsFormat",
    "AnchoredTextFieldsRel",
    "AnchoredTextJobDone",
    "AnchoredTextJobDoneAnchoredText",
    "AnchoredTextJobParams",
    "AnchoredTextMade",
    "AnchoredTextUpload",
    "Annotation",
    "AnnotationAddedPayload",
    "AnnotationBodies",
    "AnnotationBody",
    "AnnotationBodyUpdatedPayload",
    "AnnotationContext",
    "AnnotationReference",
    "AnnotationReferenceTarget",
    "AnnotationReferenceTargetSelector",
    "AnnotationRemovedPayload",
    "AnnotationSelector",
    "AnnotationTarget",
    "AnnotationTargetType",
    "AnnotationType",
    "AnnotationsMade",
    "ApiVersion",
    "ArchivistConfig",
    "ArchivistConfigStaging",
    "ArchivistDefaultEntityTypes",
    "ArchivistDerived",
    "ArchivistDerivedFiles",
    "ArchivistEngines",
    "ArchivistEnginesActors",
    "ArchivistEnginesJobs",
    "ArchivistEnginesJobsMark",
    "ArchivistEnginesJobsYield",
    "ArchivistEventsResponse",
    "ArchivistHealth",
    "ArchivistHealthActorsItem",
    "ArchivistHealthStatus",
    "ArchivistLayout",
    "ArchivistLayoutEventFile",
    "ArchivistLayoutFiles",
    "ArchivistLayoutStreams",
    "ArchivistLayoutStreamsConversation",
    "ArchivistLayoutStreamsPrincipal",
    "ArchivistLayoutStreamsResource",
    "ArchivistLayoutStreamsVocabulary",
    "ArchivistMessages",
    "ArchivistMessagesBootItem",
    "ArchivistMessagesHttpItem",
    "ArchivistMessagesHttpItemMethod",
    "ArchivistMessagesLoggedItem",
    "ArchivistMessagesRefusalsItem",
    "ArchivistMessagesUnauthorized",
    "ArchivistMessagesUnsentItem",
    "ArchivistStream",
    "ArchivistStreamName",
    "ArchivistStreamsResponse",
    "AssessingJobParams",
    "AssessingJobParamsTone",
    "AssignedJobAppend",
    "AttributedEvent",
    "AuthLoginParams",
    "AuthLoginResult",
    "AuthLogoutParams",
    "AuthLogoutResult",
    "BeckonFocusEvent",
    "BeckonHoverEvent",
    "BeckonSparkleEvent",
    "BeginAuthorizationOptions",
    "Binary",
    "BindBodyOperation",
    "BindBodyOperationOp",
    "BindBodyUpdated",
    "BindInitiateCommand",
    "BindUpdateBodyCommand",
    "BodyOperation",
    "BodyOperationAdd",
    "BodyOperationAddOp",
    "BodyOperationRemove",
    "BodyOperationRemoveOp",
    "BodyOperationReplace",
    "BodyOperationReplaceOp",
    "BodyPurpose",
    "BrowseAnnotationHistoryRequest",
    "BrowseAnnotationHistoryResult",
    "BrowseAnnotationRequest",
    "BrowseAnnotationResult",
    "BrowseClickEvent",
    "BrowseConversationsRequest",
    "BrowseConversationsResult",
    "BrowseDirectoryFailed",
    "BrowseDirectoryRequest",
    "BrowseDirectoryRequestSort",
    "BrowseDirectoryResult",
    "BrowseDirectoryResultResponse",
    "BrowseEnginesRequest",
    "BrowseEnginesResult",
    "BrowseEnginesResultResponse",
    "BrowseEntityTypeClickedEvent",
    "BrowseEntityTypesRequest",
    "BrowseEntityTypesResult",
    "BrowseEventsRequest",
    "BrowseEventsResult",
    "BrowseExternalNavigateEvent",
    "BrowseKbRequest",
    "BrowseKbResult",
    "BrowseLinkClickedEvent",
    "BrowsePanelOpenEvent",
    "BrowsePanelToggleEvent",
    "BrowseProfilesRequest",
    "BrowseProfilesResult",
    "BrowseProfilesResultResponse",
    "BrowseResourceCloseEvent",
    "BrowseResourceOpenEvent",
    "BrowseResourceReorderEvent",
    "BrowseResourceRequest",
    "BrowseResourceResult",
    "BrowseResourceResultResponse",
    "BrowseResourceViewedEvent",
    "BrowseResourcesRequest",
    "BrowseResourcesResult",
    "BrowseRouterPushEvent",
    "BrowseTagSchemasRequest",
    "BrowseTagSchemasResult",
    "BusEmitAccepted",
    "BusEmitRequest",
    "BusEventMessage",
    "BusEventMessageEvent",
    "BusFrame",
    "BusPingMessage",
    "BusPingMessageEvent",
    "BusReplyBounds",
    "BusReplyBoundsRepliesValueValueBy",
    "BusReplyBoundsRepliesValueValueGrows",
    "BusReplyBoundsRepliesValueValueNever",
    "BusResumeGap",
    "BusResumeGapMetadata",
    "BusResumeGapReason",
    "BusStreamMessage",
    "BusSubscribeRequest",
    "BusSubscribeRequestScopedItem",
    "ByteSource",
    "ByteStream",
    "CacheState",
    "CacheStateFailed",
    "CacheStatePending",
    "CacheStateReady",
    "CacheStatus",
    "CancelAcceptedJobAppend",
    "Cancelled",
    "CancelledJobAppend",
    "ChannelName",
    "ClaimOptions",
    "ClaimRefusal",
    "ClientConnectionStates",
    "ClientConnectionStatesStatesItem",
    "ClientOptionDefaults",
    "ClientOptionDefaultsDefaultsItem",
    "ClientOptionDefaultsDefaultsItemSchemaDateTime",
    "ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat",
    "ClientOptionDefaultsDefaultsItemSchemaDateTimeType",
    "ClientOptionDefaultsDefaultsItemSchemaDecided",
    "ClientOptionDefaultsDefaultsItemSchemaDecidedDecided",
    "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember",
    "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter",
    "ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn",
    "ClientOptionDefaultsDefaultsItemSchemaReference",
    "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided",
    "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided",
    "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember",
    "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter",
    "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn",
    "ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter",
    "ClientOptionDefaultsDefaultsItemSchemaTypeParameter",
    "ClientRefresh",
    "ClientRefreshQueriesItem",
    "ClientRefreshQueriesItemAsks",
    "ClientRefreshQueriesItemAsksPer",
    "ClientRefreshQueriesItemAsksValue",
    "ClientRefreshQueriesItemReads",
    "ClientRefreshQueriesItemReadsPer",
    "ClientRefreshQueriesItemReadsValue",
    "ClientRefreshRefreshItem",
    "ClientRefreshRefreshItemOn",
    "ClientRefreshRefreshItemOnNames",
    "ClientRefreshRefreshItemOnReach",
    "ClientRefreshRefreshItemOnWhen",
    "ClientRefreshRefreshItemStream",
    "ClientRefreshRefreshItemStreamStream",
    "ClientSecretForm",
    "ClientSecretFormGrantType",
    "ClientTesting",
    "ClientTestingDelayMs",
    "ClientTestingDeliveryOps",
    "ClientTestingFaultActionsItem",
    "ClientTestingRecordsItem",
    "ClientTestingScheduleLength",
    "ClientTestingSlack",
    "CloneResourceWithTokenResponse",
    "CodespaceRoot",
    "CommandError",
    "CommandErrorCode",
    "CommentingJobParams",
    "CommentingJobParamsTone",
    "CompletedJobAppend",
    "CompletedJobSettleCommand",
    "ConformanceBusFetch",
    "ConformanceCase",
    "ConformanceCaseTelemetry",
    "ConformanceCaseTier",
    "ConformanceDriverLine",
    "ConformanceDriverLineAbandoned",
    "ConformanceDriverLineClaimed",
    "ConformanceDriverLineCompleted",
    "ConformanceDriverLineEmission",
    "ConformanceDriverLineEmissionEmission",
    "ConformanceDriverLineEmissionEmissionStateFailed",
    "ConformanceDriverLineEmissionEmissionStateFailedStatus",
    "ConformanceDriverLineEmissionEmissionStatePending",
    "ConformanceDriverLineEmissionEmissionStatePendingStatus",
    "ConformanceDriverLineEmissionEmissionStateReady",
    "ConformanceDriverLineEmissionEmissionStateReadyStatus",
    "ConformanceDriverLineErrorStream",
    "ConformanceDriverLineFailed",
    "ConformanceDriverLineFrame",
    "ConformanceDriverLineFrameFrame",
    "ConformanceDriverLineMisuse",
    "ConformanceDriverLineOk",
    "ConformanceDriverLineProgress",
    "ConformanceDriverLineProgressProgress",
    "ConformanceDriverLineReady",
    "ConformanceDriverLineRefused",
    "ConformanceDriverLineSignalled",
    "ConformanceDriverLineStalled",
    "ConformanceDriverLineState",
    "ConformanceDriverLineUnsupported",
    "ConformanceFailure",
    "ConformanceHeldJob",
    "ConformanceHttpFetch",
    "ConformanceImplementations",
    "ConformanceImplementationsSdksValue",
    "ConformanceImplementationsSdksValueLive",
    "ConformanceStep",
    "ConformanceStepAbandon",
    "ConformanceStepBackend",
    "ConformanceStepBackendBackend",
    "ConformanceStepBackendTurnedAwayObject",
    "ConformanceStepBackendTurnedAwayRefused",
    "ConformanceStepCarried",
    "ConformanceStepClaimed",
    "ConformanceStepClosed",
    "ConformanceStepCompletes",
    "ConformanceStepDriver",
    "ConformanceStepError",
    "ConformanceStepFetches",
    "ConformanceStepFetchesFetchesItem",
    "ConformanceStepFrame",
    "ConformanceStepFrames",
    "ConformanceStepHolds",
    "ConformanceStepLeave",
    "ConformanceStepLet",
    "ConformanceStepObserve",
    "ConformanceStepObserveObserve",
    "ConformanceStepProgress",
    "ConformanceStepQuiet",
    "ConformanceStepReaches",
    "ConformanceStepRefused",
    "ConformanceStepScopes",
    "ConformanceStepSettles",
    "ConformanceStepSignalled",
    "ConformanceStepStalled",
    "ConformanceStepState",
    "ConformanceStepStays",
    "ConformanceStepWire",
    "ConformanceStepWireAt",
    "ConnectionIdentity",
    "ConnectionState",
    "ContentFormat",
    "ContextualSummaryResponse",
    "ContextualSummaryResponseContext",
    "ContextualSummaryResponseRelevantFields",
    "ControlCli",
    "ControlCliCommandsValue",
    "ControlCliCommandsValueFlagsValueCliOnly",
    "ControlCliCommandsValueFlagsValueFields",
    "ControlCliCommandsValueFlagsValueMethod",
    "ControlCliCommandsValuePositionalsItem",
    "ControlCliCommandsValuePositionalsItemCliOnly",
    "ControlCliCommandsValuePositionalsItemFields",
    "ControlRpcCodes",
    "ControlRpcCodesCodesItem",
    "ControlSender",
    "ControlServiceGroups",
    "ControlServiceGroupsGroupsItem",
    "Conversation",
    "ConversationCallToolsCommand",
    "ConversationEndRunCommand",
    "ConversationNamedPayload",
    "ConversationReference",
    "ConversationReturnToolCommand",
    "ConversationRun",
    "ConversationRunDetail",
    "ConversationRunState",
    "ConversationStartRunCommand",
    "ConversationSummary",
    "ConversationTurn",
    "CreateAnnotationRequest",
    "CreateFromTokenOptions",
    "CreateResourceResponse",
    "CursorsPath",
    "DelegationFailureCode",
    "Delivered",
    "DerivedFile",
    "DerivedFileShardedBy",
    "DerivedTextMediaType",
    "DeviceCode",
    "DirEntry",
    "DirectoryEntry",
    "DiscoveredKB",
    "DispatcherConfig",
    "DispatcherConfigQueue",
    "DispatcherConfigTiming",
    "DispatcherHealth",
    "DispatcherHealthQueue",
    "DispatcherHealthStatus",
    "DispatcherMessages",
    "DispatcherMessagesErrorsItem",
    "DispatcherMessagesRefusalsItem",
    "EmbeddingConfig",
    "EmbeddingRequests",
    "EmbeddingRequestsBusy",
    "EmbeddingRequestsProvidersValue",
    "Engine",
    "EngineEntry",
    "EngineLimits",
    "EngineWithLimits",
    "EnginesWithLimits",
    "EnrichedResourceEvent",
    "EntityTagChangedPayload",
    "EntityTypeAddedPayload",
    "EntityTypesProjection",
    "Envelope",
    "EphemeralEventId",
    "ErrorData",
    "ErrorResponse",
    "ErrorsCodes",
    "ErrorsCodesBusRequest",
    "ErrorsCodesBusRequestCodesItem",
    "ErrorsCodesControl",
    "ErrorsCodesControlCodesItem",
    "ErrorsCodesJob",
    "ErrorsCodesJobCodesItem",
    "ErrorsCodesTransport",
    "ErrorsCodesTransportCodesItem",
    "ErrorsCodesTransportCodesItemNoStatus",
    "ErrorsCodesTransportCodesItemStatus",
    "ErrorsCodesTransportCodesItemStatusFrom",
    "ErrorsCodesTransportCodesItemStatusLimitRefusalsItem",
    "EventMetadata",
    "Expected",
    "ExtractedText",
    "ExtractionDeclined",
    "ExtractionDeclinedReason",
    "ExtractionMethod",
    "ExtractionOutcome",
    "FailedJobAppend",
    "FailedJobSettleCommand",
    "FailureClass",
    "Fault",
    "FieldFault",
    "FileEntry",
    "FollowerFollowing",
    "FollowerFollowingSweep",
    "FragmentSelector",
    "FrameAddEntityTypeCommand",
    "FrameAddOk",
    "FrameAddOkResponse",
    "FrameAddTagSchemaCommand",
    "FrameRefusal",
    "FrameRefusalReason",
    "GatewayConfig",
    "GatewayConfigCapacity",
    "GatewayConfigIdentity",
    "GatewayConfigSignal",
    "GatewayConfigSignalType",
    "GatewayMediaToken",
    "GatewayMediaTokenClaims",
    "GatewayMediaTokenClaimsChecksum",
    "GatewayMediaTokenClaimsIss",
    "GatewayMediaTokenClaimsPurpose",
    "GatewayMediaTokenClaimsSub",
    "GatewayMediaTokenHeader",
    "GatewayMediaTokenHeaderAlg",
    "GatewayMediaTokenHeaderTyp",
    "GatewayMessages",
    "GatewayMessagesChallenges",
    "GatewayMessagesFailuresItem",
    "GatewayMessagesMessagesItem",
    "GatewayResponseHeaders",
    "GatewayResponseHeadersEveryItem",
    "GatewayResponseHeadersPreflight",
    "GatewayResponseHeadersPreflightEchoesItem",
    "GatewayResponseHeadersPreflightHeadersItem",
    "GatherAnnotationComplete",
    "GatherAnnotationOptions",
    "GatherAnnotationRequest",
    "GatherFailed",
    "GatherReferencedByRequest",
    "GatherReferencedByResult",
    "GatherResourceComplete",
    "GatherResourceFailed",
    "GatherResourceOptions",
    "GatherResourceRequest",
    "GatherResourceRequestOptions",
    "GatherSummaryRequest",
    "GatheredContext",
    "GatheredContextFocusAnnotation",
    "GatheredContextFocusAnnotationKind",
    "GatheredContextFocusAnnotationSelected",
    "GatheredContextFocusAnnotationTargetContext",
    "GatheredContextFocusResource",
    "GatheredContextFocusResourceContent",
    "GatheredContextFocusResourceKind",
    "GatheredContextMetadata",
    "GatheredContextSemanticContext",
    "GenerationJobParams",
    "GenerationJobRequest",
    "GetAnnotationHistoryResponse",
    "GetAnnotationResponse",
    "GetAnnotationsResponse",
    "GetEntityTypesResponse",
    "GetEventsResponse",
    "GetReferencedByResponse",
    "GetResourceByTokenResponse",
    "GetResourceResponse",
    "GetTagSchemasResponse",
    "GivenTextKind",
    "GivenTextUpload",
    "GraphAnnotationNode",
    "GraphCiter",
    "GraphConfig",
    "GraphConnection",
    "GraphResourceNode",
    "GraphSchema",
    "GraphSchemaNodes",
    "GraphSchemaNodesResource",
    "GraphSchemaRelationships",
    "GraphSchemaRelationshipsBelongsTo",
    "GraphSchemaStub",
    "HealthResponse",
    "HeldJobRecord",
    "HeldJobStall",
    "HighlightingJobParams",
    "HostPort",
    "HttpEndpoint",
    "HttpEndpointProtocol",
    "HttpStatus",
    "IdentifiersKinds",
    "IdentifiersKindsKindsItem",
    "IdentifiersKindsKindsItemAcceptsItem",
    "IdentifiersKindsOthersItem",
    "IdentityUser",
    "IdentityUseraddParams",
    "IdentityUseraddResult",
    "IdentityUsersListParams",
    "IdentityUsersListResult",
    "IdentityWorker",
    "IdentityWorkersGrantParams",
    "IdentityWorkersGrantResult",
    "IdentityWorkersListParams",
    "IdentityWorkersListResult",
    "IdentityWorkersRevokeParams",
    "Image",
    "IncomingReference",
    "Inference",
    "InferenceKind",
    "InferenceLimits",
    "InferenceLimitsRequest",
    "InferenceLimitsResult",
    "InferenceLimitsResultResponse",
    "InferenceProvider",
    "InferenceProviderKeys",
    "InferenceProviderKeysProvidersValue",
    "InferenceProviderKeysProvidersValueKey",
    "InferenceSpec",
    "Instrument",
    "IssuedTokens",
    "Issuer",
    "IssuerKind",
    "IssuerSpec",
    "IssuerSpecDatabase",
    "IssuerSpecDatabaseExternal",
    "JanusGraphConfig",
    "Job",
    "JobAnnouncement",
    "JobAppendCommand",
    "JobAppendEvent",
    "JobAppendOk",
    "JobAppendOkResponse",
    "JobAskCommand",
    "JobAssignedPayload",
    "JobAttempt",
    "JobCancelAcceptedPayload",
    "JobCancelRequest",
    "JobCancelResult",
    "JobCancelled",
    "JobCancelledPayload",
    "JobCheckpoint",
    "JobCheckpointCommand",
    "JobClaimCommand",
    "JobClaimReply",
    "JobClaimedResult",
    "JobComplete",
    "JobCompletedPayload",
    "JobCreateCommand",
    "JobCreatedResult",
    "JobDeclined",
    "JobDeclinedReason",
    "JobDescription",
    "JobEngines",
    "JobEnginesMark",
    "JobEnginesYield",
    "JobError",
    "JobFailed",
    "JobFailedPayload",
    "JobFailure",
    "JobFilter",
    "JobHeld",
    "JobLastAttempt",
    "JobListRequest",
    "JobListResponse",
    "JobListResult",
    "JobMade",
    "JobMetadata",
    "JobParams",
    "JobPending",
    "JobPosition",
    "JobProgress",
    "JobProgressAnalyzing",
    "JobProgressAnalyzingTags",
    "JobProgressCompleteCreated",
    "JobProgressCompleteGenerated",
    "JobProgressCompletedItemsItem",
    "JobProgressCompletedItemsItemUnderReported",
    "JobProgressCreatingAnnotations",
    "JobProgressCreatingResource",
    "JobProgressCreatingTagAnnotations",
    "JobProgressCurrent",
    "JobProgressCurrentKind",
    "JobProgressDetectingEntities",
    "JobProgressGeneratingResource",
    "JobProgressLoading",
    "JobProgressMessage",
    "JobReached",
    "JobRecord",
    "JobRegisterWorkersCommand",
    "JobRegisterWorkersResult",
    "JobRegisterWorkersResultResponse",
    "JobReleasedPayload",
    "JobReply",
    "JobReportProgressCommand",
    "JobResult",
    "JobRule",
    "JobRunning",
    "JobSettleCommand",
    "JobSettleResult",
    "JobStatusRequest",
    "JobStatusResult",
    "JobStopRequested",
    "JobStoredProgress",
    "JobStoredProgressEmpty",
    "JobTakeCommand",
    "JobTakeReply",
    "JobTakeResult",
    "JobType",
    "JobWorker",
    "JobWorkerId",
    "JobWorkersOfAccount",
    "JobWorkersRecord",
    "JobWorkersRequest",
    "JobWorkersResult",
    "JobWorkersResultResponse",
    "JobYield",
    "JobsBudgets",
    "JobsBudgetsBudgetsItem",
    "JobsState",
    "JobsStorage",
    "JobsStorageBucket",
    "JobsStorageConsumer",
    "JobsStorageStream",
    "JobsStorageWorkers",
    "KbDescription",
    "KbEndpoint",
    "KbIdentity",
    "KbIdentityConflict",
    "KbPlacement",
    "KbRead",
    "KbReadKind",
    "KbReadVerdict",
    "KbReadVerdictConflict",
    "KbReadVerdictNoVerdict",
    "KbReadVerdictRecorded",
    "KbSessionStatus",
    "KbTarget",
    "KnowledgeBase",
    "KnowledgeBaseFile",
    "KnowledgeBaseFileChange",
    "KnowledgeBaseFileEncoding",
    "KnowledgeBaseFileShardedBy",
    "KnowledgeBaseFileWrittenBy",
    "KnowledgeBaseStatus",
    "KnowledgeGraph",
    "KnowledgeGraphEdgesItem",
    "KnowledgeGraphNodesItem",
    "KnowledgeGraphViews",
    "KnowledgeIndex",
    "KnowledgeIndexKind",
    "KnowledgeIndexSpec",
    "KnowledgeIndexSpecEmbedding",
    "KnowledgeIndexSpecEmbeddingChunking",
    "KnowledgeIndexSpecGraph",
    "KnowledgeIndexSpecGraphExternal",
    "KnowledgeIndexSpecLibrarian",
    "KnowledgeIndexSpecLibrarianGather",
    "KnowledgeIndexSpecLibrarianSearch",
    "KnowledgeIndexSpecSmelter",
    "KnowledgeIndexSpecVectors",
    "KnowledgeIndexSpecVectorsExternal",
    "KnowledgeIndexSpecVectorsShared",
    "KnowledgeIndexSpecWeaver",
    "LastEventIds",
    "LeanAxioms",
    "LibrarianAnswerFormats",
    "LibrarianAnswerFormatsFormatsItem",
    "LibrarianConfig",
    "LibrarianConfigGather",
    "LibrarianConfigSearch",
    "LibrarianEngineConfig",
    "LibrarianFollowed",
    "LibrarianHealth",
    "LibrarianHealthActorsItem",
    "LibrarianHealthModels",
    "LibrarianHealthStatus",
    "LibrarianHealthStores",
    "LibrarianMessages",
    "LibrarianModelAsked",
    "LibrarianPlaces",
    "LibrarianPromptScore",
    "LibrarianPromptSuggestion",
    "LibrarianStoreAsked",
    "LimitRefusal",
    "LimitRefusalCode",
    "LimitRefusalValueCode",
    "LinkingJobParams",
    "ListConversationsResponse",
    "ListResourcesResponse",
    "LocalEndpoint",
    "LocalRoot",
    "LocalRootCurrent",
    "LocalTarget",
    "LocalTargetKind",
    "LogFormat",
    "LogLevel",
    "LogRecord",
    "LogsFollowParams",
    "LogsFollowResult",
    "MachineWorker",
    "MachineWorkerDefinedBy",
    "MadeAs",
    "MarkAnnotationRequest",
    "MarkArchiveCommand",
    "MarkCommitCommand",
    "MarkCommitOk",
    "MarkCommitOkResponse",
    "MarkCreateOk",
    "MarkCreateOkResponse",
    "MarkCreateRequest",
    "MarkDeleteCommand",
    "MarkDeleteOk",
    "MarkDeleteOkResponse",
    "MarkJobDescription",
    "MarkJobDone",
    "MarkJobFilter",
    "MarkJobFilterParams",
    "MarkJobParams",
    "MarkJobResult",
    "MarkNameConversationCommand",
    "MarkRequestedEvent",
    "MarkSubmitEvent",
    "MarkUnarchiveCommand",
    "MarkUpdateBodyCommand",
    "MarkUpdateEntityTypesCommand",
    "MatchQuality",
    "MatchResourcesRequest",
    "MatchResourcesResponse",
    "MatchResourcesResponseMatchKind",
    "MatchResourcesResult",
    "MatchSearchFailed",
    "MatchSearchOptions",
    "MatchSearchRequest",
    "MatchSearchResult",
    "McpTools",
    "McpToolsToolsItem",
    "McpToolsToolsItemArgumentsItem",
    "McpToolsToolsItemArgumentsItemArgumentMember",
    "McpToolsToolsItemArgumentsItemComponent",
    "McpToolsToolsItemArgumentsItemComponentList",
    "McpToolsToolsItemArgumentsItemComponentListListOfListOfMember",
    "McpToolsToolsItemArgumentsItemOwn",
    "McpToolsToolsItemResultMembers",
    "McpToolsToolsItemResultMembersMembersValueResultComponent",
    "McpToolsToolsItemResultMembersMembersValueResultComponentList",
    "McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember",
    "McpToolsToolsItemResultMembersMembersValueResultMember",
    "McpToolsToolsItemResultMembersMembersValueResultOwn",
    "McpToolsToolsItemResultWhole",
    "MediaTokenRequest",
    "MediaTokenResponse",
    "MediaTypesRegistry",
    "MediaTypesRegistryMediaTypesItem",
    "MediaUrl",
    "MemoryGraphConfig",
    "MemoryLimit",
    "MemoryVectorsConfig",
    "MessageUpload",
    "Metadata",
    "Motivation",
    "Neo4jGraphConfig",
    "Neo4jUri",
    "NewKnowledgeBase",
    "OcrConfidence",
    "OllamaEmbeddingConfig",
    "OneOrMoreAgents",
    "OneOrMoreStrings",
    "OneOrMoreUris",
    "OpenResource",
    "OperationName",
    "OriginLearned",
    "OutputStream",
    "PageAnchoredText",
    "PageAnchoredTextDeclined",
    "PageAnchoredTextExtracted",
    "PageAnchoredTextExtractedLinesItem",
    "PathHole",
    "PdfClass",
    "PdfCoordinate",
    "PdfTextItem",
    "PendingAnnotation",
    "PendingAuthorization",
    "PendingAuthorizationIssuer",
    "PermissionDenied",
    "PersistedEventId",
    "PrincipalProfileCommand",
    "PrincipalProfiledPayload",
    "PrincipalsRoles",
    "PrincipalsRolesRolesItem",
    "ProducedBytes",
    "Profile",
    "ProfilesProjection",
    "Progress",
    "ProgressKind",
    "ProjectConfig",
    "ProjectConfigGit",
    "ProjectConfigProject",
    "ProjectConfigSite",
    "ProtectedResourceMetadata",
    "ProtectedResourceMetadataBearerMethodsSupportedItem",
    "Provider",
    "PutAnchoredTextRequest",
    "PutBinaryRequest",
    "PutGivenTextRequest",
    "PutMessageRequest",
    "PutRepresentationRequest",
    "QdrantVectorsConfig",
    "QuotedText",
    "ReconciledSpan",
    "ReconciledSpanContextRecovered",
    "ReconciledSpanFirstOfMany",
    "ReconciledSpanFuzzyMatch",
    "ReconciledSpanUniqueMatch",
    "ReferencedByFilters",
    "ReleasedJobAppend",
    "ReleasedJobSettleCommand",
    "ReplyEventId",
    "Representation",
    "RepresentationAddedPayload",
    "RepresentationFields",
    "RepresentationNotAcceptable",
    "RepresentationNotAcceptableCode",
    "RepresentationNotFound",
    "RepresentationNotFoundCode",
    "RepresentationRel",
    "RepresentationRemovedPayload",
    "RepresentationUpload",
    "RequestFailureCode",
    "RequestId",
    "ResourceAnnotations",
    "ResourceArchivedPayload",
    "ResourceAtChecksum",
    "ResourceClonedPayload",
    "ResourceCreatedPayload",
    "ResourceCreatedPayloadGeneratedFrom",
    "ResourceDescriptor",
    "ResourceDescriptorContextItem",
    "ResourceDescriptorIdentifierObject",
    "ResourceErrorEvent",
    "ResourceMade",
    "ResourceMovedPayload",
    "ResourceOrigin",
    "ResourceRepresentation",
    "ResourceRepresentationStream",
    "ResourceSearchFilters",
    "ResourceUnarchivedPayload",
    "ResourceUpdatedPayload",
    "ResourceUpload",
    "ResourceView",
    "Resources",
    "ResourcesLimits",
    "RetryBudget",
    "RetryRules",
    "RetryRulesBoot",
    "RetryRulesFollow",
    "RetryRulesJob",
    "RetryRulesRefresh",
    "RetryRulesTransport",
    "Root",
    "RootsForgetParams",
    "RootsForgetResult",
    "RootsInitParams",
    "RootsInitParamsInference",
    "RootsInitResult",
    "RootsListParams",
    "RootsListResult",
    "RunEnd",
    "RunEndedPayload",
    "RunInstance",
    "RunService",
    "RunStartedPayload",
    "Runner",
    "Runtime",
    "RuntimeStartParams",
    "RuntimeStartResult",
    "RuntimeState",
    "RuntimeVerdict",
    "RuntimesStatusParams",
    "RuntimesStatusResult",
    "ScopedChannelName",
    "ScoredResource",
    "SdkTelemetryTelemetry",
    "SdkTelemetryTelemetryMetricsItem",
    "SdkTelemetryTelemetryMetricsItemAttributesItem",
    "SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem",
    "SdkTelemetryTelemetrySpansItem",
    "SdkTelemetryTelemetrySpansItemAttributesItem",
    "SdkTelemetryTelemetrySpansItemAttributesItemValuesItem",
    "SdkTelemetryTelemetrySpansItemTransport",
    "SearchState",
    "SecretRef",
    "Selector",
    "SemanticMatch",
    "ServiceAddress",
    "ServiceContainer",
    "ServiceEnvironmentBootRefusals",
    "ServiceEnvironmentBootRefusalsRefusalsItem",
    "ServiceEnvironmentVariables",
    "ServiceEnvironmentVariablesVariablesItem",
    "ServiceEnvironmentVariablesVariablesItemProvidedBy",
    "ServiceEnvironmentVariablesVariablesItemReadBy",
    "ServiceGroup",
    "ServiceHostParams",
    "ServiceHostResult",
    "ServiceIdentity",
    "ServiceOutput",
    "ServiceRole",
    "ServiceRunParams",
    "ServiceRunResult",
    "ServiceSignalParams",
    "ServiceSignalParamsSignal",
    "ServiceSignalResult",
    "ServiceStarted",
    "ServiceStatus",
    "ServiceStatusState",
    "ServiceTelemetryLogLines",
    "ServiceTelemetryLogLinesBus",
    "ServiceTelemetryLogLinesBusOpsItem",
    "ServiceTelemetryLogLinesBusPartsItem",
    "ServiceTelemetryLogLinesLogger",
    "ServiceTelemetryLogLinesLoggerJson",
    "ServiceTelemetryLogLinesLoggerServicesItem",
    "ServiceTelemetryLogLinesSupervisor",
    "ServiceTelemetryMessages",
    "ServiceTelemetryTelemetry",
    "ServiceTelemetryTelemetryMetricsItem",
    "ServiceTelemetryTelemetryMetricsItemAttributesItem",
    "ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem",
    "ServiceTelemetryTelemetryMetricsItemInstrument",
    "ServiceTelemetryTelemetryMetricsItemUnit",
    "ServiceTelemetryTelemetryResourceItem",
    "ServiceTelemetryTelemetrySpansItem",
    "ServiceTelemetryTelemetrySpansItemAttributesItem",
    "ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem",
    "ServiceTelemetryTelemetrySpansItemKind",
    "ServiceTelemetryTelemetrySpansItemServicesItem",
    "ServiceTelemetryTelemetrySpansItemWhen",
    "Session",
    "SessionEndReason",
    "SessionEnded",
    "SessionJoinedEvent",
    "SessionLeftEvent",
    "SessionOauth",
    "SessionOauthClientsItem",
    "SessionOauthScopes",
    "SessionState",
    "Setting",
    "SettingAppliesTo",
    "SettingLine",
    "SettingsGetParams",
    "SettingsHoverDelayChangedEvent",
    "SettingsListParams",
    "SettingsListResult",
    "SettingsLocaleChangedEvent",
    "SettingsPathParams",
    "SettingsPathParamsDocument",
    "SettingsPathResult",
    "SettingsSetParams",
    "SettingsThemeChangedEvent",
    "SettingsThemeChangedEventTheme",
    "SettingsUnsetParams",
    "SignInOutcome",
    "SignInStoreNames",
    "SignInStoreNamesDocument",
    "SignInStoreNamesLock",
    "SignInStoreNamesWindowsLockLength",
    "SignInStoreNamesWindowsLockOffsetHigh",
    "SignInStoreOwnerOnly",
    "SignInStoreOwnerOnlyDirectoryAccessList",
    "SignInStoreOwnerOnlyDirectoryMode",
    "SignedIn",
    "SmeltSettled",
    "SmeltSettledOutcome",
    "SmeltSettledReason",
    "SmelterApplied",
    "SmelterAppliedFollowsItem",
    "SmelterChunking",
    "SmelterConfig",
    "SmelterHealth",
    "SmelterHealthIndex",
    "SmelterHealthIndexStamp",
    "SmelterHealthIndexStampEmbedding",
    "SmelterHealthReconcile",
    "SmelterHealthReconcilePhase",
    "SmelterHealthStatus",
    "SmelterMessages",
    "SmelterMessagesLoggedItem",
    "SmelterReconcileSummary",
    "SpecificResource",
    "StackApiVersion",
    "StackKnowledgeBase",
    "StackKnowledgeBaseKind",
    "StackKnowledgeBaseSpec",
    "StackKnowledgeBaseSpecArchivist",
    "StackKnowledgeBaseSpecDispatcher",
    "StackKnowledgeBaseSpecGateway",
    "StackKnowledgeBaseSpecIssuer",
    "StackKnowledgeBaseSpecIssuerExternal",
    "StackKnowledgeBaseSpecIssuerShared",
    "StackKnowledgeBaseSpecMessaging",
    "StackKnowledgeBaseSpecMessagingExternal",
    "StackKnowledgeBaseSpecMessagingJobs",
    "StackKnowledgeBaseSpecMessagingSignal",
    "StackStartParams",
    "StackStartParamsOllamaCache",
    "StackStartResult",
    "StackStopParams",
    "StackStopResult",
    "StatusResponse",
    "StatusResponseFeatures",
    "StatusSnapshotParams",
    "StatusSnapshotResult",
    "StewardFollowed",
    "StewardRulePart",
    "StewardRules",
    "StewardRulesDefinitionsItem",
    "StewardRulesDefinitionsItemWaysItem",
    "StewardRulesRulesItem",
    "StewardRulesRulesItemFor",
    "StewardRulesRulesItemForWord",
    "StewardRulesRulesItemHolds",
    "StewardRulesRulesItemMake",
    "StewardRulesRulesItemRetry",
    "StewardWords",
    "StewardWordsFactsItem",
    "StewardWordsFactsItemMadeBy",
    "StewardWordsFactsItemOfItem",
    "StewardWordsFactsItemWord",
    "StewardWordsPeopleItem",
    "StewardWordsPeopleItemOfItem",
    "StewardWordsPeopleItemWord",
    "StorageUriEntry",
    "StoredEventResponse",
    "StoredSession",
    "SupportedMediaType",
    "SvgSelector",
    "System",
    "TabCheck",
    "TabCheckGone",
    "TabCheckReady",
    "TabCheckUnknown",
    "TabVerdict",
    "TagCategory",
    "TagSchema",
    "TagSchemaAddedPayload",
    "TagSchemasProjection",
    "TaggingJobParams",
    "Target",
    "TextPositionSelector",
    "TextQuoteSelector",
    "TextSpan",
    "TextualBody",
    "ToolArgument",
    "ToolArguments",
    "ToolCall",
    "ToolCallMade",
    "ToolCallOutcome",
    "ToolCallResult",
    "ToolCallsMade",
    "ToolReturnedPayload",
    "ToolsCalledPayload",
    "TraceCarrier",
    "TurnAddedPayload",
    "UnitCursor",
    "UnscopedChannelName",
    "UpdateAnnotationBodyRequest",
    "UploadProgress",
    "UploadProgressFinished",
    "UploadProgressProgress",
    "UploadProgressStarted",
    "UserAction",
    "UserResponse",
    "VectorStore",
    "VectorStoreKind",
    "VectorStoreSpec",
    "VectorsConfig",
    "VoyageEmbeddingConfig",
    "WeaveApplied",
    "WeaveRebuildCommand",
    "WeaverConfig",
    "WeaverFolded",
    "WeaverFoldedFollowsItem",
    "WeaverHealth",
    "WeaverHealthReconcile",
    "WeaverHealthReconcilePhase",
    "WeaverHealthReconcileSummary",
    "WeaverHealthStatus",
    "WeaverMessages",
    "WorkerActiveJob",
    "WorkerAnswerFormats",
    "WorkerAnswerFormatsFormatsItem",
    "WorkerConfig",
    "WorkerEngineConfig",
    "WorkerEngineHealth",
    "WorkerGenerationChoices",
    "WorkerGenerationChoicesStructuresItem",
    "WorkerGenerationChoicesTasksItem",
    "WorkerHealth",
    "WorkerHealthStatus",
    "WorkerKnowledgeBase",
    "WorkerKnowledgeBaseConfig",
    "WorkerKnowledgeBaseConfigIdentity",
    "WorkerKnowledgeBaseHealth",
    "WorkerKnowledgeBaseHealthState",
    "WorkerMessages",
    "WorkerMessagesBootItem",
    "WorkerMessagesBootItemOwnBootRefusal",
    "WorkerMessagesBootItemSharedBootRefusal",
    "WorkerMessagesDetailsItem",
    "WorkerMessagesErrorsItem",
    "WorkerMessagesFactoryItem",
    "WorkerMessagesJob",
    "WorkerMessagesSaidItem",
    "WorkerMessagesStopDetailsItem",
    "WorkerMessagesWaitsItem",
    "WorkerModelEngineConfig",
    "WorkerName",
    "WorkerPool",
    "WorkerPoolKind",
    "WorkerPoolSpec",
    "WorkerPoolSpecWorker",
    "WorkerPoolSpecWorkersItem",
    "WorkerReaderEngineConfig",
    "WorkerVitals",
    "WorkersAddParams",
    "WorkersGiveParams",
    "WorkersListParams",
    "WorkersListResult",
    "WorkersRemoveParams",
    "WorkersWithdrawParams",
    "WorkloadStatus",
    "WorkloadStatusLedger",
    "WorkloadStatusQueue",
    "YieldAddTurnCommand",
    "YieldCloneCreateCommand",
    "YieldCloneCreated",
    "YieldClonePersistCommand",
    "YieldClonePersistOk",
    "YieldCloneResourceRequest",
    "YieldCloneTokenRequest",
    "YieldCreateCommand",
    "YieldCreateCommandGeneratedFrom",
    "YieldCreateOk",
    "YieldJobDescription",
    "YieldJobDone",
    "YieldJobFilter",
    "YieldJobFilterParams",
    "YieldJobParams",
    "YieldJobRequest",
    "YieldJobResult",
    "YieldUpdateCommand",
    "YieldUpdateOk",
    "YieldedResource",
]

type ApiVersion = Annotated[
    Literal["control.xynolog.org/v1alpha1"],
    Field(
        description="The group and version of the control API. Every request's params state it; a launcher refuses a version it does not speak with control.unsupported-api-version, and names the ones it does."
    ),
]


class AboutParams(WireModel, frozen=True, extra="forbid"):
    """
    launcher.about's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]


class AboutResult(WireModel, frozen=True, extra="forbid"):
    """
    What the launcher is. A client asks this first, to learn whether it speaks to the launcher it found.
    """

    version: Annotated[
        str | None, Field(description="The version stamped into the launcher at build. Absent from a development build, which states none.")
    ] = None
    development: Annotated[bool, Field(description="Whether this is a development build: one with no version stamped.")]
    commit: Annotated[str | None, Field(description="The commit it was built from, when stamped: its full object name.")] = None
    built: Annotated[str | None, Field(description="When it was built, when stamped.")] = None
    api_versions: Annotated[
        list[str],
        Field(alias="apiVersions", description="Each version of the control API it speaks. A client that speaks none of them stops here."),
    ]
    image_registry: Annotated[str, Field(alias="imageRegistry", description="The registry its catalog's images come from.")]


AccessToken = NewType("AccessToken", str)
"""
An access token, as its issuer issued it: short-lived, and what a session's transport sends as a Bearer token. Opaque to a client, which reads nothing in it but its expiry.
"""

type OneOrMoreStrings = Annotated[
    str | list[str], Field(description="One string, or a non-empty list of them: a JSON-LD term that may take one value or several.")
]

type OneOrMoreUris = Annotated[
    str | list[str], Field(description="One URI, or a non-empty list of them: a JSON-LD term that may name one resource or several.")
]

type RepresentationRel = Annotated[
    Literal["display", "source", "thumbnail", "preview", "optimized", "anchored-text", "other"],
    Field(
        description="What this rendition is for. `display`: what a reader shows and annotations attach to, the resource's content; a resource has one. `source`: what the display was made from, in the form it is edited in (a drawing beside its picture, Markdown beside its PDF). `thumbnail`, `preview`, `optimized`: the display made smaller or quicker to show. `anchored-text`: the content's words and where each is. `other`: none of these. Where a rendition came from is not said here."
    ),
]


class AgentPerson(WireModel, frozen=True, extra="forbid"):
    """
    A human participant, the Person branch of Agent: who they are, and nothing else.
    """

    type: Annotated[Literal["Person"], Field(alias="@type")]
    id: Annotated[str, Field(alias="@id", description="DID-shaped identifier (e.g. did:web:host:users:email%40host)")]
    name: Annotated[
        str | None,
        Field(
            description="Display name. ABSENT until resolved: a Person is identified by `@id` and nothing else, and what they are called is recorded once per change, in a log of their own, and filled in when a record is read. An artifact therefore never freezes a name, which is what lets a correction reach every artifact its subject ever wrote. Absent also means genuinely unknown — a DID this knowledge base has no profile for."
        ),
    ] = None


class AgentSoftware(WireModel, frozen=True, extra="forbid"):
    """
    A software peer, the Software branch of Agent: an agent, which is an account as a person is. It is who it is, and nothing else: the model it ran, and how that was set, are its act's `instrument`. Its `name` is no part of what the knowledge base writes: what its issuer calls it is its profile, and readers fill it in, as they do a person's.
    """

    type: Annotated[Literal["Software"], Field(alias="@type")]
    id: Annotated[
        str,
        Field(alias="@id", description="The agent's DID: did:web:<domain>:agents:<subject>, its account at the knowledge base's issuer"),
    ]
    name: Annotated[
        str | None,
        Field(
            description="What the agent is called. ABSENT until resolved: filled in from its profile when a record is read, as a Person's name is. Absent also where its issuer has given it no name. Not parsed."
        ),
    ] = None


type Agent = Annotated[
    AgentPerson | AgentSoftware,
    Field(
        description="Who did something, or asked for it: a Web Annotation / W3C PROV Agent, identified by its DID and nothing else. Discriminated by @type: Person or Software (named member schemas: AgentPerson, AgentSoftware). The two are peers, and are described alike. What an agent used is no part of who it is: an act says that in its `instrument`.",
        discriminator="type",
    ),
]


class Instrument(WireModel, frozen=True, extra="forbid"):
    """
    One thing an act was done with: a model, a text extractor, an application, a pen. It is what the one who acted says, recorded as theirs and not checked. Who acted is never said here: that is the event's `userId`, which the gateway verified.
    """

    name: Annotated[
        str,
        Field(
            description="What the thing is called. A model's is the identifier its provider gives it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code points."
        ),
    ]
    provider: Annotated[
        str | None, Field(description="Who serves the thing, where somebody does (e.g. ollama, anthropic). At most 256 code points.")
    ] = None
    version: Annotated[str | None, Field(description="Which version of the thing it was. At most 256 code points.")] = None
    settings: Annotated[
        dict[str, float | bool | str] | None,
        Field(
            description="How the thing was set (e.g. temperature, maxTokens): at most 64 settings, by names of the writer's choosing of at most 64 code points, each a number, true or false, or a text of at most 256 code points. A name a credential goes by is refused; a credential under any other name is recorded as any setting is."
        ),
    ] = None


class Representation(WireModel, frozen=True, extra="allow"):
    """
    A specific, byte-addressable rendition of a resource (file/asset/variant).
    """

    id: Annotated[str | None, Field(alias="@id", description="Stable ID for this representation.")] = None
    type: Annotated[OneOrMoreStrings | None, Field(alias="@type", description="Type(s), e.g., schema:MediaObject.")] = None
    media_type: Annotated[str, Field(alias="mediaType", description="MIME/media type (e.g., text/markdown, image/png).")]
    storage_uri: Annotated[
        str | None,
        Field(
            alias="storageUri",
            description="Working-tree URI identifying where this rendition's bytes live. Only file:// is supported (e.g. file://docs/overview.md). The single home of the storage location: maintained across moves (yield:moved relocates it), absent when the rendition has no stored bytes.",
        ),
    ] = None
    filename: str | None = None
    byte_size: Annotated[int | None, Field(alias="byteSize", description="Size of the payload in bytes.")] = None
    checksum: Annotated[
        str,
        Field(
            description="The SHA-256 of the bytes, as the Archivist computes it: 64 lower-case hexadecimal digits with nothing before them. Whatever compares the checksums of two representations compares this text."
        ),
    ]
    encoding: Annotated[str | None, Field(description="Compression/transfer encoding if applicable.")] = None
    language: Annotated[str | None, Field(description="IETF BCP 47 language tag (e.g., en, es-ES).")] = None
    width: Annotated[int | None, Field(description="Pixels (images/video).")] = None
    height: Annotated[int | None, Field(description="Pixels (images/video).")] = None
    duration: Annotated[float | None, Field(description="Seconds (audio/video).")] = None
    created: str | None = None
    modified: str | None = None
    conforms_to: Annotated[
        OneOrMoreUris | None,
        Field(alias="conformsTo", description="Profile/shape the bytes conform to (e.g., a JSON profile or SVG profile)."),
    ] = None
    tags: list[str] | None = None
    rel: RepresentationRel | None = None
    content_checksum: Annotated[
        str | None,
        Field(
            alias="contentChecksum",
            description="The checksum of the content an anchored text was read from, as its upload states. A resource shows the text of its display's present bytes alone. An event that adds one may be of a text read from content the resource had before: where this is not the display's `checksum`, the text is not what the display says. No other rendition has it.",
        ),
    ] = None
    generator: Annotated[
        Agent | None,
        Field(
            description="Who added this rendition to the resource: the verified sender of the upload, a person or software alike. Never accepted from an uploader. The display has none: the resource's `generator` made it. A rendition read from the graph, as a search's may be, does not carry it."
        ),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What this rendition was made with, each thing by its name, as the upload or command that gave its bytes states: their own word, which nothing checks. New bytes for a resource's display are a new rendition, so the display carries what they were made with, or nothing where nothing was stated. A rendition read from the graph, as a search's may be, does not carry it."
        ),
    ] = None


class AddRepresentationResponse(WireModel, frozen=True):
    """
    The representation an upload added, as the resource now holds it. Bytes the resource held already add nothing, and the answer is the representation that holds them: its `rel` and `storageUri` are its own, and may not be the upload's.
    """

    representation: Representation


type AddedRepresentationRole = Annotated[
    Literal["source", "thumbnail", "preview", "optimized", "other"],
    Field(
        description="What a file added to a resource is for, as Representation's `rel` says it. Never `display`: a resource has one, the file it was created with. Never `anchored-text`: AnchoredTextFields is what an upload states of one."
    ),
]

type AnchorMethod = Annotated[
    Literal["unique-match", "context-recovered", "first-of-many", "fuzzy-match"],
    Field(
        description="How a quoted selection was found in a text. Which word a span is found by is reconcile's rule (definitions/tables/annotations/reconcile_cases.ml)."
    ),
]


class AnchorRect(WireModel, frozen=True):
    """
    Where a clicked annotation's element is on the viewer's screen: its rectangle in viewport pixels, as a DOM rectangle states it. A viewer's own geometry: it rides a viewer's local frames, and a frame another participant's screen receives carries none.
    """

    x: Annotated[float, Field(description="The rectangle's horizontal origin.")]
    y: Annotated[float, Field(description="The rectangle's vertical origin.")]
    width: Annotated[float, Field(description="The rectangle's width.")]
    height: Annotated[float, Field(description="The rectangle's height.")]
    top: Annotated[float, Field(description="The rectangle's top edge.")]
    right: Annotated[float, Field(description="The rectangle's right edge.")]
    bottom: Annotated[float, Field(description="The rectangle's bottom edge.")]
    left: Annotated[float, Field(description="The rectangle's left edge.")]


class PdfTextItem(WireModel, frozen=True):
    """
    One positioned text run. Coordinates are PDF points with the origin at the bottom-left of the page, Y increasing upward; the flip to canvas pixels happens in the browser.
    """

    start: Annotated[int, Field(description="Offset into AnchoredText.text, in Unicode code points from its start, inclusive.")]
    end: Annotated[int, Field(description="Offset into AnchoredText.text, in Unicode code points from its start, exclusive.")]
    page: Annotated[int, Field(description="1-indexed page number.")]
    x: float
    y: float
    width: float
    height: float


class AnchoredText(WireModel, frozen=True):
    """
    Text paired with the geometry that indexes it — the minimum needed to turn a range of the text, two offsets counted in Unicode code points, into a selection, or a rectangle into a quote. Whole-resource: a producer iterates page by page, but every consumer wants one map.
    """

    text: Annotated[str, Field(description="Reading-order text of the whole resource.")]
    items: Annotated[list[PdfTextItem], Field(description="Positioned runs indexing `text`, roughly one per word.")]


class AnchoredTextAbsent(WireModel, frozen=True):
    """
    There is no coordinate map to serve, and WHY — the distinction a bare null could not carry.

    One member covers both absences because neither carries a payload; `kind` alone is the fact. Retryability is legible from the name, deliberately: a caller must not need a lookup table to decide whether to come back.
    """

    kind: Annotated[
        Literal["not-yet", "no-map"],
        Field(
            description="Discriminant, sharing the `kind` field with the ExtractedText/ExtractionDeclined members so the whole answer is one flat union.\n\n`not-yet` — the resource's media type has text that is derived by reading its content, and nobody has added a text read from the display's present bytes. RETRY.\n\n`no-map` — the resource's media type has no derived text, or the resource has no display, or none with stored bytes. TERMINAL, until it has another display."
        ),
    ]


type ExtractionMethod = Annotated[
    Literal["pdf-text-layer", "table", "form", "ocr", "transcribed"],
    Field(
        description="How a text was read: a PDF's text layer (`pdf-text-layer`), a grid written as rows (`table`), a filled form's values (`form`), pixels by OCR (`ocr`), or by somebody who wrote it out or corrected it, a person or a model (`transcribed`)."
    ),
]

type PdfClass = Annotated[
    Literal["A", "B", "C", "D", "E", "F", "G"],
    Field(
        description="The class a PDF is sorted into, which decides how its text is read. definitions/tables/worker/extraction_cases.ml states what each class is."
    ),
]


class OcrConfidence(WireModel, frozen=True):
    """
    How well an OCR engine read the pixels.
    """

    mean: Annotated[float, Field(description="Mean per-word confidence, 0-100.")]
    low_confidence_words: Annotated[int, Field(alias="lowConfidenceWords", description="Words the engine was unsure of.")]
    total_words: Annotated[int, Field(alias="totalWords")]


class ExtractedText(AnchoredText, frozen=True):
    """
    A successful extraction: the anchored text plus its provenance. The 'extracted' member of ExtractionOutcome.
    """

    kind: Annotated[
        Literal["extracted"],
        Field(
            description="Discriminant — both ExtractionOutcome members carry `kind`, single-valued: the category here, the detail in `method`."
        ),
    ]
    method: Annotated[ExtractionMethod, Field(description="How the text was extracted.")]
    pdf_class: Annotated[PdfClass | None, Field(alias="pdfClass", description="PDF classification, when the source was a PDF.")] = None
    ocr_confidence: Annotated[
        OcrConfidence | None,
        Field(alias="ocrConfidence", description="How well the engine read the pixels, when any of this text came from OCR."),
    ] = None
    unread_pages: Annotated[
        list[int] | None,
        Field(
            alias="unreadPages",
            description="1-indexed pages this extraction could not read — present only for partially covered documents (class C).",
        ),
    ] = None


type ExtractionDeclinedReason = Annotated[
    Literal["no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken"],
    Field(description="Why extraction yielded nothing, by class."),
]


class ExtractionDeclined(WireModel, frozen=True):
    """
    A named decline: extraction ran and yielded nothing, by class. A first-class, cacheable outcome — 'we ran and there was nothing' costs a full recognition pass to discover.
    """

    kind: Annotated[
        Literal["declined"],
        Field(
            description="Discriminant — both ExtractionOutcome members carry `kind`, single-valued: the category here, the detail in `declined`."
        ),
    ]
    declined: Annotated[ExtractionDeclinedReason, Field(description="Why extraction yielded nothing, by class.")]


type AnchoredTextAnswer = Annotated[
    ExtractedText | ExtractionDeclined | AnchoredTextAbsent,
    Field(
        description="What a reader gets when it asks for a resource's coordinate map: the map, a decline, or a named absence.\n\nDistinct from `ExtractionOutcome` on purpose. That type is what an extractor RETURNS, which can never be 'not yet'. This is the read answer, which can, so widening ExtractionOutcome itself would have put an impossible state into an extraction's own type.\n\nFlat, one discriminant: every member carries `kind`, rather than nesting an outcome inside a status envelope and giving the wire two `kind` fields at different depths.",
        discriminator="kind",
    ),
]

type AnchoredTextFieldsFormat = Annotated[
    Literal["application/vnd.xynolog.anchored-text+json"],
    Field(
        description="The media type of an anchored text, which no upload gives a file of another `rel`. The bytes are a PageAnchoredText."
    ),
]

type AnchoredTextFieldsRel = Literal["anchored-text"]


class AnchoredTextFields(WireModel, frozen=True):
    """
    What an upload states of an anchored text it adds to a resource. It names no place: the Archivist chooses it. The text belongs to the content it was read from, which has at most one, so the one added takes the place of that content's. The resource shows the one of its display's present bytes.
    """

    format: AnchoredTextFieldsFormat
    rel: AnchoredTextFieldsRel
    content_checksum: Annotated[
        str,
        Field(
            alias="contentChecksum",
            description="The checksum of the bytes this text was read from: the display's, or those of a content it had before, as when it was given new content while the text was read. The upload is refused where the display never had them.",
        ),
    ]
    replaces: Annotated[
        str | None,
        Field(
            description="The checksum of the anchored text this one takes the place of, which is the one read from the same bytes. Absent where there is none. The upload is refused where those bytes have another by now."
        ),
    ] = None
    job_id: Annotated[
        JobId | None,
        Field(
            alias="jobId",
            description="The job this text is made for: one that yields it, or the one that made the resource. The knowledge base takes it from the job's holder alone. Absent when the uploader adds it on their own account.",
        ),
    ] = None
    attempt: Annotated[
        str | None,
        Field(
            description="The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without. In decimal digits."
        ),
    ] = None
    language: Annotated[str | None, Field(description="IETF BCP 47 language tag (e.g., en, es-ES).")] = None
    instrument: Annotated[
        str | None,
        Field(
            description="What this file was made with, when the uploader says: a JSON-stringified array of Instrument, never empty. The knowledge base records it on the event that adds the file, as the uploader's own word, and the representation shows it. The display, and each other file, says its own."
        ),
    ] = None


type AnchoredTextJobDoneAnchoredText = Annotated[
    Literal["added", "other-media-type", "already-there", "content-unrecorded"],
    Field(
        description="What became of the text. `added`: the content has it. The rest say why nothing was added. `other-media-type`: the resource has no display, or one that is not of the job's `mediaType`. `already-there`: the content has an anchored text, and the job does not name it as the one to replace. `content-unrecorded`: the display's file holds bytes the record does not say it has, as when new content was saved there and is not recorded yet."
    ),
]


class AnchoredTextJobDone(WireModel, frozen=True, extra="forbid"):
    """
    What a `yield` job that yields an anchored text reports, where it read a text or added nothing. Where the resource has no text to read, that is added as a decline, and the job reports JobDeclined.
    """

    anchored_text: Annotated[AnchoredTextJobDoneAnchoredText, Field(alias="anchoredText")]
    content_checksum: Annotated[
        str | None,
        Field(
            alias="contentChecksum",
            description="The content this is about, on a job that was to add a resource's anchored text: the checksum of the bytes the job read, or, where it read none, of the display's by the record. Absent where the record has none to name, since the resource has no display or its file holds bytes the record does not say it has; and on any other job.",
        ),
    ] = None


type DerivedTextMediaType = Annotated[
    Literal["application/pdf"],
    Field(
        description="A media type whose text is derived: not its bytes decoded, but read from them and added to the resource as an anchored text. Each type whose `textSource` in definitions/tables/media_types/registry.ml is `derived`, and no other."
    ),
]


class AnchoredTextJobParams(WireModel, frozen=True, extra="forbid"):
    """
    The parameters of a `yield` job that yields a resource's anchored text. The resource is the description's own `resourceId`. Whoever holds the job reads the bytes the resource's display has when it begins, and adds the text to the resource as theirs, or a decline that says why they have none.
    """

    yields: Literal["anchored-text"]
    media_type: Annotated[
        DerivedTextMediaType,
        Field(
            alias="mediaType",
            description="The media type of the resource's display, without its parameters and in lower case: of the file the text is read from, which a worker says it reads. Where the display is of another type, nothing is added.",
        ),
    ]
    replaces: Annotated[
        str | None,
        Field(
            description="The checksum of the anchored text this one is to take the place of. Where the bytes the display has by then have a text that is not named here, nothing is added. Where they have none, this says nothing."
        ),
    ] = None


class AnchoredTextMade(WireModel, frozen=True, extra="forbid"):
    """
    What a job made that makes a resource's anchored text.
    """

    anchored_text: Annotated[
        str,
        Field(
            alias="anchoredText",
            description="The checksum of the text that was added for the job, or of the decline that says there is none, whatever became of it since.",
        ),
    ]


type Binary = Annotated[
    Annotated[bytes, StandardBase64()],
    Field(
        description="Bytes held whole: all of them at once, read as often as wanted. In JSON, the standard base64 of the bytes, padded (RFC 4648 section 4), as definitions/tables/json/binary_cases.ml states it."
    ),
]


class AnchoredTextUpload(AnchoredTextFields, frozen=True):
    """
    The multipart upload that adds an anchored text to a resource: the file, and its AnchoredTextFields. It is sent and forwarded as a RepresentationUpload is, and by the same routes.
    """

    file: Annotated[Binary, Field(description="The bytes, as the part carries them.")]


type AnnotationContext = Annotated[Literal["http://www.w3.org/ns/anno.jsonld"], Field(description="W3C Web Annotation JSON-LD context")]

type AnnotationType = Annotated[Literal["Annotation"], Field(description="W3C Annotation type")]

type Motivation = Annotated[
    Literal["assessing", "commenting", "highlighting", "linking", "tagging"],
    Field(description="Xynolog-supported W3C Web Annotation motivations - https://www.w3.org/TR/annotation-vocab/#motivation"),
]

type AnnotationTargetType = Annotated[
    Literal["SpecificResource"],
    Field(
        description="Stated by the annotation of a span: the target is a part of its source, which the selector picks out. An annotation of a resource as a whole states none."
    ),
]


class TextPositionSelector(WireModel, frozen=True):
    type: Literal["TextPositionSelector"]
    start: Annotated[
        int,
        Field(
            description="Offset into the resource's decoded text, exactly as decoded, in Unicode code points from its start: where the selected text starts."
        ),
    ]
    end: Annotated[
        int,
        Field(
            description="Offset into the resource's decoded text, exactly as decoded, in Unicode code points from its start: just past where the selected text ends."
        ),
    ]


class TextQuoteSelector(WireModel, frozen=True):
    type: Literal["TextQuoteSelector"]
    exact: str
    prefix: str | None = None
    suffix: str | None = None


class SvgSelector(WireModel, frozen=True):
    type: Literal["SvgSelector"]
    value: Annotated[str, Field(description="SVG markup defining the region (must include xmlns attribute)")]


class FragmentSelector(WireModel, frozen=True):
    """
    W3C Web Annotation FragmentSelector: a part of a PDF, named by RFC 3778's parameters `page` and `viewrect`, or of audio or video, named by a Media Fragments fragment. A `viewrect` here is measured from the page's bottom left corner, and not from the top left as in the RFC (contract/W3C-SELECTORS.md). The resource's media type says which of the two its value is read as, whether or not `conformsTo` does.
    """

    type: Literal["FragmentSelector"]
    value: Annotated[
        str,
        Field(description="The fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of a PDF, 't=12.5,17' of audio or video)"),
    ]
    conforms_to: Annotated[str | None, Field(alias="conformsTo", description="URI identifying the fragment syntax specification")] = None


type Selector = Annotated[
    TextPositionSelector | TextQuoteSelector | SvgSelector | FragmentSelector,
    Field(
        description="One W3C selector: a way of finding a segment of a resource. Tell them apart by `type`, which is required on each and single-valued.",
        discriminator="type",
    ),
]

type AnnotationSelector = Annotated[
    Selector | list[Selector],
    Field(
        description="What the `selector` of a target, or of a body that links to a passage, holds: one W3C selector, or several of the same segment."
    ),
]


class AnnotationTarget(WireModel, frozen=True):
    """
    W3C Web Annotation target object - source is required, selector is optional
    """

    type: AnnotationTargetType | None = None
    source: Annotated[ResourceId, Field(description="The id of the resource being annotated")]
    selector: Annotated[
        AnnotationSelector | None, Field(description="Optional selector to identify a specific segment of the source resource")
    ] = None


type BodyPurpose = Annotated[
    Literal[
        "assessing",
        "bookmarking",
        "classifying",
        "commenting",
        "describing",
        "editing",
        "highlighting",
        "identifying",
        "linking",
        "moderating",
        "questioning",
        "replying",
        "tagging",
    ],
    Field(description="W3C Web Annotation body purpose vocabulary - https://www.w3.org/TR/annotation-vocab/#motivation"),
]


class TextualBody(WireModel, frozen=True):
    type: Literal["TextualBody"]
    value: Annotated[str, Field(description="The text content (e.g., entity type name)")]
    purpose: Annotated[BodyPurpose | None, Field(description="Why this body is included")] = None
    format: Annotated[str | None, Field(description="MIME type (defaults to text/plain)")] = None
    language: Annotated[str | None, Field(description="BCP 47 language tag")] = None


class SpecificResource(WireModel, frozen=True):
    type: Literal["SpecificResource"]
    source: Annotated[ResourceId, Field(description="The id of the resource this body leads to")]
    selector: Annotated[
        AnnotationSelector | None,
        Field(
            description="The part of `source` this body leads to, where it leads to a part: a generated text's citation names the passage it cites so. Absent where it leads to the resource as a whole."
        ),
    ] = None
    purpose: Annotated[BodyPurpose | None, Field(description="Why this body is included")] = None


type AnnotationBody = Annotated[
    TextualBody | SpecificResource,
    Field(
        description="An annotation's body: a TextualBody carries text the annotation states (entity tags, descriptions, comments), a SpecificResource points at what it links to. Tell them apart by `type`, which is required on both and single-valued — a consumer never has to probe for which fields happen to be present.",
        discriminator="type",
    ),
]

type AnnotationBodies = Annotated[
    AnnotationBody | list[AnnotationBody],
    Field(
        description="What an annotation's `body` holds: one body, or a non-empty list of them. There is no empty list: an annotation with nothing to say has no `body`."
    ),
]

type OneOrMoreAgents = Annotated[
    Agent | list[Agent],
    Field(
        description="One Agent, or a non-empty list of them: the parties PROV-O and the Web Annotation model let a resource or an annotation name in one place, as one agent or several."
    ),
]


class Annotation(WireModel, frozen=True):
    context: Annotated[AnnotationContext, Field(alias="@context")]
    type: AnnotationType
    id: AnnotationId
    motivation: Motivation
    target: Annotated[
        ResourceId | AnnotationTarget,
        Field(
            description="W3C Web Annotation target: the id of the resource annotated, when the whole of it is, or an object with source and optional selector (fragment)"
        ),
    ]
    body: Annotated[
        AnnotationBodies | None,
        Field(
            description="W3C Web Annotation body. Optional per the W3C spec — annotations whose motivation alone is meaningful (highlighting) legitimately omit it. Present values are either a single body or a non-empty array of bodies; there is no empty array."
        ),
    ] = None
    creator: Annotated[
        Agent | None,
        Field(
            description="Web Annotation creator — whom the annotation was made for. DERIVED by the knowledge base at write time, never accepted from an emitter (a payload carrying it is refused): the verified emitter of the write, or, when the write cites a job, whoever that job was for. A Person for human-requested work; a Software peer for autonomous-agent work."
        ),
    ] = None
    created: Annotated[
        str,
        Field(
            description="When the annotation was MADE — the authoring moment, carried from the event that created it. Not when a projection happened to write it: a store that rebuilds from the log must preserve this value, never restamp it."
        ),
    ]
    modified: str | None = None
    generator: Annotated[
        Agent | None,
        Field(
            description="Web Annotation generator — who made the annotation: the verified emitter of the write, a person or software alike. DERIVED by the knowledge base at write time, never accepted from an emitter (a payload carrying it is refused). It is the `creator` too, unless one agent asked for the work and another did it. What the maker used is `instrument`."
        ),
    ] = None
    was_attributed_to: Annotated[
        OneOrMoreAgents | None,
        Field(
            alias="wasAttributedTo",
            description="PROV-O wasAttributedTo — every party responsible for this annotation, DERIVED by the knowledge base from `creator` and `generator`: `[creator, generator]` when one agent asked for the work and another did it; collapsed to the one agent when they are the same. Never accepted from an emitter.",
        ),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the annotation was made with, each thing by its name, as the write that made it states: its maker's own word, which nothing checks. What a later act was done with, an edit of the body among them, is on that act's own event and never here. Set by the knowledge base from the event that made the annotation: a write states it beside the annotation, and one that carries it here is refused. Xynolog's own member: the Web Annotation model has none for it."
        ),
    ] = None


class AnnotationAddedPayload(WireModel, frozen=True):
    """
    Payload for mark:added domain event
    """

    annotation: Annotation
    content_checksum: Annotated[
        str | None, Field(alias="contentChecksum", description="SHA-256 of resource content at annotation time")
    ] = None
    job_id: Annotated[
        JobId | None,
        Field(
            alias="jobId",
            description="The job this annotation was added for, as the command that carried it cited it. Absent where it cited none.",
        ),
    ] = None


type BodyOperationAddOp = Literal["add"]


class BodyOperationAdd(WireModel, frozen=True):
    op: BodyOperationAddOp
    item: AnnotationBody


type BodyOperationRemoveOp = Literal["remove"]


class BodyOperationRemove(WireModel, frozen=True):
    op: BodyOperationRemoveOp
    item: AnnotationBody


type BodyOperationReplaceOp = Literal["replace"]


class BodyOperationReplace(WireModel, frozen=True):
    op: BodyOperationReplaceOp
    old_item: Annotated[AnnotationBody, Field(alias="oldItem")]
    new_item: Annotated[AnnotationBody, Field(alias="newItem")]


type BodyOperation = Annotated[
    BodyOperationAdd | BodyOperationRemove | BodyOperationReplace,
    Field(description="One change to an annotation's bodies: a body added, a body removed, or one body replaced by another."),
]


class AnnotationBodyUpdatedPayload(WireModel, frozen=True):
    """
    Payload for mark:body-updated domain event
    """

    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]
    operations: list[BodyOperation]


class AnnotationReferenceTargetSelector(WireModel, frozen=True):
    exact: Annotated[str, Field(description="The selected text that references this resource")]


class AnnotationReferenceTarget(WireModel, frozen=True):
    source: Annotated[ResourceId, Field(description="ID of resource containing the reference")]
    selector: AnnotationReferenceTargetSelector


class AnnotationReference(WireModel, frozen=True):
    """
    An annotation elsewhere that refers to a resource.
    """

    kind: Literal["annotation"]
    id: Annotated[AnnotationId, Field(description="Reference annotation ID")]
    resource_name: Annotated[
        str | None,
        Field(
            alias="resourceName",
            description="Name of the resource containing the reference. Absent where no description of that resource is held, and where its name is empty.",
        ),
    ] = None
    target: AnnotationReferenceTarget


class AnnotationRemovedPayload(WireModel, frozen=True):
    """
    Payload for mark:removed domain event
    """

    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]


class AnnotationsMade(WireModel, frozen=True, extra="forbid"):
    """
    What a job made that annotates a resource.
    """

    annotations: Annotated[
        int,
        Field(
            description="How many annotations were added for the job and are still there. One that was there already was not added for it, so a job asked for twice makes none the second time."
        ),
    ]


class ServiceIdentity(WireModel, frozen=True, extra="forbid"):
    """
    The identity provider a service's account signs in at, by its issuer.
    """

    issuer: Annotated[str, Field(description="The issuer URL, exactly as tokens carry it in `iss`.")]


type InferenceProvider = Annotated[
    Literal["anthropic", "google", "llamacpp", "ollama", "openai", "together", "vllm"],
    Field(
        description="The inference provider: who serves the model. `anthropic`, `google`, `openai` and `together` are those companies' own APIs. `llamacpp`, `ollama` and `vllm` are servers a deployment runs or reaches, each named for the server's software. Which of them take a key, and what each is called, is definitions/tables/inference/provider_keys.ml's to say."
    ),
]


class Engine(WireModel, frozen=True, extra="forbid"):
    """
    An engine: an inference provider and a model, which software does a job or an actor's step with. An engine is not a principal: the principal that used one names it on each write it produced with it (`instrument`). A person who does a job uses none.
    """

    provider: InferenceProvider
    model: Annotated[str, Field(description="The model identifier, as the provider names it: at most 256 code points.")]


class ArchivistEnginesJobsMark(WireModel, frozen=True, extra="forbid"):
    """
    The engine for `mark` jobs of each motivation.
    """

    highlighting: Engine | None = None
    commenting: Engine | None = None
    assessing: Engine | None = None
    linking: Engine | None = None
    tagging: Engine | None = None


class ArchivistEnginesJobsYield(WireModel, frozen=True, extra="forbid"):
    """
    The engine for `yield` jobs of each thing a model yields.
    """

    resource: Engine | None = None


class ArchivistEnginesJobs(WireModel, frozen=True, extra="forbid"):
    """
    The engine each job is done with when software does it, keyed as a job description is: by `jobType`, for `mark` by motivation, and for `yield` by what is yielded.
    """

    mark: ArchivistEnginesJobsMark | None = None
    yield_: Annotated[ArchivistEnginesJobsYield | None, Field(alias="yield")] = None


class ArchivistEnginesActors(WireModel, frozen=True, extra="forbid"):
    """
    The engine each Librarian actor that calls a model asks.
    """

    gatherer: Engine | None = None
    matcher: Engine | None = None


class ArchivistEngines(WireModel, frozen=True, extra="forbid"):
    """
    The engine for each job and each Librarian actor, behind `browse:engines`: a provider and a model, and no credential. It is the knowledge base's Inference document's `engines` as they stand, with no fallback, so a job or an actor absent here has no engine.
    """

    jobs: ArchivistEnginesJobs
    actors: ArchivistEnginesActors


class ArchivistConfigStaging(WireModel, frozen=True, extra="forbid"):
    """
    The bounds on how far the staging driver may run behind the working tree, in milliseconds. A knowledge base that does not sync git stages nothing, and reads neither.
    """

    flush_ms: Annotated[
        int, Field(alias="flushMs", description="The quiet period after the last change before pending changes are staged.")
    ]
    max_wait_ms: Annotated[
        int,
        Field(
            alias="maxWaitMs",
            description="The longest a change waits to be staged while others keep arriving, measured from the oldest pending change.",
        ),
    ]


type LogLevel = Annotated[
    Literal["error", "warn", "info", "http", "debug"],
    Field(description="How much a service logs: the least severe level it writes, from error, the most severe, to debug."),
]

type LogFormat = Annotated[
    Literal["json", "simple"],
    Field(
        description="How each log line is written to stdout (definitions/tables/service_telemetry/log_lines.ml): `json`, one JSON object per line; or `simple`, a line of words followed by any metadata as JSON."
    ),
]


class ArchivistConfig(WireModel, frozen=True, extra="forbid"):
    """
    Everything the Archivist reads at boot: nothing in it is defaulted by the Archivist. The launcher writes it for the Archivist it starts, from the knowledge base's stack documents, and the Archivist reads it from the path its `--config` flag names (its image passes `/etc/xynolog/archivist.json`). Started without `--config`, or with a path that names no file, the Archivist refuses to start and says which. No secret is a value here. What the knowledge base says of itself is not here either: its name, its `site.domain` and its `git.sync` are read from the committed project file of the tree at `root`. The Archivist's other inputs are the environment variables definitions/tables/service_environment/variables.ml lists for it. A document that is not this schema's is refused at boot, by its first fault (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
    """

    gateway_url: Annotated[
        str, Field(alias="gatewayUrl", description="The URL the Archivist reaches the gateway at: its only route to the bus.")
    ]
    identity: Annotated[
        ServiceIdentity,
        Field(
            description="The issuer the Archivist's service account signs in at, and whose tokens it admits callers of its HTTP surface by."
        ),
    ]
    root: Annotated[
        str,
        Field(
            description="The knowledge base's working tree: the directory holding its folder (definitions/tables/archivist/layout.ml). The event log, the content and the committed config are under it."
        ),
    ]
    state_home: Annotated[
        str,
        Field(
            alias="stateHome",
            description="The state volume, this knowledge base's alone: the Archivist keeps the knowledge base's views and projections in it, at its top.",
        ),
    ]
    engines: ArchivistEngines
    port: Annotated[int, Field(description="The port the Archivist's HTTP surface answers on, `/health` included.")]
    skip_rebuild: Annotated[
        bool,
        Field(
            alias="skipRebuild",
            description="Whether the Archivist serves the views it finds at boot instead of rebuilding them from the event log first.",
        ),
    ]
    staging: ArchivistConfigStaging
    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    log_format: Annotated[LogFormat, Field(alias="logFormat")]


class ArchivistDefaultEntityTypes(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/archivist/default_entity_types.ml: the entity types an Archivist seeds, in the order it seeds them.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    entity_types: Annotated[list[str], Field(alias="entityTypes", description="The default entity types, in seed order.")]


type DerivedFileShardedBy = Annotated[
    Literal["resourceId", "uri"],
    Field(
        description="The key whose shard is in the path: a resource's id, or a storage-uri entry's `uri`. Absent where the path has no shard."
    ),
]


class DerivedFile(WireModel, frozen=True, extra="forbid"):
    """
    One kind of file the Archivist makes of the record and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON indented by two spaces.
    """

    what: Annotated[str, Field(description="What a file of the kind is, in prose.")]
    path: Annotated[
        str,
        Field(
            description="Its whole path from the state directory, `/`-separated. What fills each part in braces is in the table's `holes`."
        ),
    ]
    sharded_by: Annotated[DerivedFileShardedBy | None, Field(alias="shardedBy")] = None
    schema_: Annotated[JsonValue, Field(alias="schema", description="The schema its value is.")]


class ArchivistDerivedFiles(WireModel, frozen=True, extra="forbid"):
    """
    Each kind of derived file, by its name.
    """

    view: DerivedFile
    entity_types: Annotated[DerivedFile, Field(alias="entityTypes")]
    tag_schemas: Annotated[DerivedFile, Field(alias="tagSchemas")]
    profiles: DerivedFile
    storage_uri: Annotated[DerivedFile, Field(alias="storageUri")]


class PathHole(WireModel, frozen=True, extra="forbid"):
    """
    A part of a path that a table writes in braces, by its name, and what fills it.
    """

    name: Annotated[str, Field(description="Its name, as it is in the braces.")]
    what: Annotated[str, Field(description="What fills it, in prose.")]
    schema_: Annotated[JsonValue, Field(alias="schema", description="The schema of the text that fills it.")]


class ArchivistDerived(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/archivist/derived.ml: each kind of file the Archivist makes of the record, in its state directory, and can make again.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    files: ArchivistDerivedFiles
    holes: Annotated[list[PathHole], Field(description="What fills each part of a path that is in braces.")]


class EventMetadata(WireModel, frozen=True):
    """
    Metadata added at persistence time. Part of every StoredEvent. Integrity is provided by git at the commit level (when gitSync is enabled), not by in-event metadata fields.
    """

    sequence_number: Annotated[int, Field(alias="sequenceNumber", description="Monotonic position in the event log (ordering authority)")]


class StoredEventResponse(WireModel, frozen=True):
    """
    A persisted domain event with metadata. Flat shape — event fields and metadata are peers.
    """

    id: Annotated[str, Field(description="Unique event ID (UUID)")]
    type: Annotated[str, Field(description="Event type (flow verb name, e.g. mark:added)")]
    timestamp: Annotated[str, Field(description="When the event occurred")]
    user_id: Annotated[UserId, Field(alias="userId", description="DID of the user who triggered the event")]
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter did this with, each thing by its name, as the command or upload that appended this event states it: their own word, which nothing checks. Who they are, `userId`, is verified. Absent when they stated nothing, and on an event no emitter's command appended."
        ),
    ] = None
    resource_id: Annotated[
        ResourceId | None,
        Field(alias="resourceId", description="The resource whose stream the event is in. Absent from an event of any other stream."),
    ] = None
    version: Annotated[int, Field(description="Event schema version")]
    payload: Annotated[dict[str, JsonValue], Field(description="Event-type-specific payload")]
    metadata: EventMetadata


class ArchivistEventsResponse(WireModel, frozen=True):
    """
    A page of one stream's events from one sequence number, inclusive, in log order, and the sequence number of the stream's last event: the Archivist's answer to `GET /events/` and a stream's name.
    """

    events: list[StoredEventResponse]
    last_sequence: Annotated[
        int,
        Field(
            alias="lastSequence",
            description="The sequence number of the stream's last event when it was read: 0 for a stream with none, and for one that is not there. More events follow the page while its last event's number is below it.",
        ),
    ]


type ArchivistHealthStatus = Literal["ok"]

type ArchivistHealthActorsItem = Literal["stower", "browser", "cloneTokenManager"]


class ArchivistHealth(WireModel, frozen=True):
    """
    The Archivist's liveness answer: it serves, and the actors it hosts.
    """

    status: ArchivistHealthStatus
    actors: Annotated[
        list[ArchivistHealthActorsItem],
        Field(description="The record actors this process hosts: each of the enum's, once, in the order the enum lists them."),
    ]


type KnowledgeBaseFileShardedBy = Annotated[
    Literal["resourceId", "conversationId", "principalDid"],
    Field(
        description="The key whose shard is in the path: the id of the resource or of the conversation it is filed by, or a principal's DID. Absent where the path has no shard."
    ),
]

type KnowledgeBaseFileEncoding = Annotated[
    Literal["yaml", "json", "jsonLines", "text", "bytes"],
    Field(
        description="How its bytes are read. `yaml` and `json`: one value. `jsonLines`: one value to a line, compact JSON, each line ended by a single newline. `text`: UTF-8. `bytes`: as the event that records the file says, by its media type."
    ),
]

type KnowledgeBaseFileWrittenBy = Annotated[
    Literal["archivist", "person"],
    Field(description="`archivist`: the Archivist, and nobody else. `person`: a person, by hand or with a tool of theirs."),
]

type KnowledgeBaseFileChange = Annotated[
    Literal["appended", "writtenOver", "never"],
    Field(
        description="Whether a file that is there may change. `appended`: it grows, and what is in it stays. `writtenOver`: a later one takes its place. `never`: what is recorded of it is so for good, and other bytes in its place are a crash's or a hand's."
    ),
]


class KnowledgeBaseFile(WireModel, frozen=True, extra="forbid"):
    """
    One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change.
    """

    what: Annotated[str, Field(description="What a file of the kind is, in prose.")]
    path: Annotated[
        str,
        Field(
            description="Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`."
        ),
    ]
    sharded_by: Annotated[KnowledgeBaseFileShardedBy | None, Field(alias="shardedBy")] = None
    encoding: KnowledgeBaseFileEncoding
    schema_: Annotated[
        JsonValue | None,
        Field(
            alias="schema",
            description="The schema its value is, or each line's. Absent where it holds no value: where it is `text` or `bytes`.",
        ),
    ] = None
    written_by: Annotated[KnowledgeBaseFileWrittenBy, Field(alias="writtenBy")]
    change: KnowledgeBaseFileChange
    required: Annotated[bool, Field(description="Whether a folder without one is no knowledge base's.")]


class ArchivistLayoutFiles(WireModel, frozen=True, extra="forbid"):
    """
    Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base.
    """

    project_file: Annotated[KnowledgeBaseFile, Field(alias="projectFile")]
    knowledge_base: Annotated[KnowledgeBaseFile, Field(alias="knowledgeBase")]
    knowledge_index: Annotated[KnowledgeBaseFile, Field(alias="knowledgeIndex")]
    inference: KnowledgeBaseFile
    resource_events: Annotated[KnowledgeBaseFile, Field(alias="resourceEvents")]
    vocabulary_events: Annotated[KnowledgeBaseFile, Field(alias="vocabularyEvents")]
    principal_events: Annotated[KnowledgeBaseFile, Field(alias="principalEvents")]
    conversation_events: Annotated[KnowledgeBaseFile, Field(alias="conversationEvents")]
    message: KnowledgeBaseFile
    given_text: Annotated[KnowledgeBaseFile, Field(alias="givenText")]
    anchored_text: Annotated[KnowledgeBaseFile, Field(alias="anchoredText")]


class ArchivistLayoutStreamsResource(WireModel, frozen=True, extra="forbid"):
    """
    A resource's stream.
    """

    name: Annotated[
        str, Field(description="The stream's name: what follows the knowledge base's DID and a `/` in a link to what it is of.")
    ]
    directory: Annotated[str, Field(description="Its directory, from the root of the working tree.")]


class ArchivistLayoutStreamsVocabulary(WireModel, frozen=True, extra="forbid"):
    """
    The vocabulary's stream. There is one, so it is not sharded.
    """

    name: Annotated[str, Field(description="The stream's name, as a resource's is.")]
    directory: Annotated[str, Field(description="Its directory, from the root of the working tree.")]


class ArchivistLayoutStreamsPrincipal(WireModel, frozen=True, extra="forbid"):
    """
    A person's stream, or an agent's.
    """

    name: Annotated[str, Field(description="The stream's name, as a resource's is.")]
    directory: Annotated[str, Field(description="Its directory, from the root of the working tree.")]


class ArchivistLayoutStreamsConversation(WireModel, frozen=True, extra="forbid"):
    """
    A conversation's stream. Its directory also holds the files of the conversation's messages, each named by its resource's id, which is no event file's name.
    """

    name: Annotated[str, Field(description="The stream's name, as a resource's is.")]
    directory: Annotated[str, Field(description="Its directory, from the root of the working tree.")]


class ArchivistLayoutStreams(WireModel, frozen=True, extra="forbid"):
    """
    Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory.
    """

    resource: ArchivistLayoutStreamsResource
    vocabulary: ArchivistLayoutStreamsVocabulary
    principal: ArchivistLayoutStreamsPrincipal
    conversation: ArchivistLayoutStreamsConversation


class ArchivistLayoutEventFile(WireModel, frozen=True, extra="forbid"):
    """
    The files of a stream.
    """

    name: Annotated[str, Field(description="A file's name, `{number}` its number in `digits` decimal digits.")]
    digits: Annotated[int, Field(description="How many decimal digits a file's number is written in, with leading zeros.")]
    first: Annotated[int, Field(description="The first file's number. It is created, empty, with the stream's directory.")]
    max_events: Annotated[int, Field(alias="maxEvents", description="The most events a file holds.")]


class ArchivistLayout(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/archivist/layout.ml: what a knowledge base's folder is called, and every kind of file in it.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    folder: Annotated[str, Field(description="What a knowledge base's folder is called. It is at the top of the working tree.")]
    files: ArchivistLayoutFiles
    holes: Annotated[list[PathHole], Field(description="What fills each part of a path that is in braces.")]
    stack_directory: Annotated[
        str,
        Field(
            alias="stackDirectory",
            description="The directory the stack's documents are in, from the root of the working tree. The launcher reads them, and the Archivist does not.",
        ),
    ]
    streams: ArchivistLayoutStreams
    event_file: Annotated[ArchivistLayoutEventFile, Field(alias="eventFile")]


class ArchivistMessagesBootItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    refusal: Annotated[
        str,
        Field(
            description="The refusal, in place of the line's `{refusal}`. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."
        ),
    ]


class ArchivistMessagesUnsentItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    message: Annotated[
        str,
        Field(
            description="The failure's `message`. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."
        ),
    ]


type CommandErrorCode = Annotated[
    Literal["peer-unavailable", "not-found", "not-registered", "none-pending"],
    Field(
        description="Machine-readable failure class, for consumers that must BRANCH on why a command failed rather than log it. Optional and deliberately sparse: absent means 'no class declared', and every existing failure stays that way. An enum rather than a free string so the vocabulary has an owner — an unconstrained code is a mirror with no gate, and adding one should be a deliberate spec change. `message` remains the human-readable text and is unaffected. Members: `peer-unavailable` — the channel this command was sent on has no subscriber, i.e. the service that answers it has not connected yet, or it could not reach or write what it needs for an answer: the record, or its own store. Transient by nature, which is what distinguishes it from a refusal: retrying is the correct response. `not-found` — what this command named is not here: a resource, or an annotation on one, that this knowledge base as the Archivist holds it does not have, or a job the queue has no record of. A verdict, not a symptom, so unlike `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it is never the answer of a view that is missing or behind, so a consumer may act destructively on that one (the SDK deletes a restored tab). Absence is not denial: a future 'exists, but not for you' must travel as its own code, never as this one. `not-registered` — a `job:claim` for a worker that its account has not registered, or no longer. Registering again mends it. `none-pending` — a declined claim, not an error: the queue has no job that the worker takes. Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to do until a job is announced'. Emitted by `job:claim` only."
    ),
]


class ArchivistMessagesRefusalsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    operations: Annotated[
        list[str],
        Field(
            description="The operations it refuses: requests of definitions/tables/bus/registry.ml's operations that the Archivist answers. `{channel}` in the message is the one refused."
        ),
    ]
    code: CommandErrorCode | None = None
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    message: Annotated[
        str,
        Field(
            description="The failure's `message`. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."
        ),
    ]


HttpStatus = NewType("HttpStatus", int)
"""
An HTTP response's status code, as the tables state one. No API states it, so it is no component.
"""


class ArchivistMessagesUnauthorized(WireModel, frozen=True, extra="forbid"):
    """
    The refusal of every route of the HTTP surface but `/health`: a token that is missing, or not of the knowledge base's issuer and audience, or without the service role.
    """

    status: HttpStatus
    error: Annotated[str, Field(description="The body's `error`.")]
    presented: Annotated[str, Field(description="The `WWW-Authenticate` header when a token was presented.")]
    absent: Annotated[str, Field(description="The `WWW-Authenticate` header when none was.")]


type ArchivistMessagesHttpItemMethod = Annotated[Literal["GET", "PUT", "POST"], Field(description="The route's method.")]


class ArchivistMessagesHttpItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    method: ArchivistMessagesHttpItemMethod
    route: Annotated[str, Field(description="The route, as the Archivist's API names its path.")]
    status: HttpStatus
    code: Annotated[str | None, Field(description="The body's `code`, where it carries one.")] = None
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    error: Annotated[
        str,
        Field(
            description="The body's `error`. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."
        ),
    ]


class ArchivistMessagesLoggedItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    level: LogLevel
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    message: Annotated[str, Field(description="The line's message, word for word.")]
    fields: Annotated[
        dict[str, str],
        Field(
            description="The fields the line is logged with whose form is stated, by name: each a text whose `{name}` is filled as the row's `situation` says. The line may carry others."
        ),
    ]


class ArchivistMessages(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/archivist/messages.ml: the words of the Archivist's own refusals, and of the messages it logs that a reader relies on.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    boot: Annotated[
        list[ArchivistMessagesBootItem],
        Field(
            description="Each refusal to start of the Archivist's own, written in definitions/tables/service_environment/boot_refusals.ml's `line`."
        ),
    ]
    unsent: Annotated[
        list[ArchivistMessagesUnsentItem],
        Field(description="The failure a reply that cannot be sent is answered with instead, on the operation's failure channel."),
    ]
    refusals: Annotated[
        list[ArchivistMessagesRefusalsItem], Field(description="Each refusal of an operation, on the operation's failure channel.")
    ]
    unauthorized: ArchivistMessagesUnauthorized
    http: Annotated[list[ArchivistMessagesHttpItem], Field(description="Each other error a route of the HTTP surface answers with.")]
    logged: Annotated[
        list[ArchivistMessagesLoggedItem], Field(description="Each message the Archivist logs that a reader of its output relies on.")
    ]


ArchivistStreamName = NewType("ArchivistStreamName", str)
"""
What a stream of the record is called, by what it is of: `resources/` and a resource's id, `vocabulary`, `principals/` and the DID of a person or an agent, as it is spelled, or `conversations/` and a conversation's id. `xyno:`, the knowledge base's DID, `/` and this name are the link to what the stream is of. Its pattern is `streams` in definitions/tables/archivist/layout.ml: each kind's `name`, its id's own pattern in place of the id.
"""


class ArchivistStream(WireModel, frozen=True, extra="forbid"):
    """
    One stream of the record, by its name, and where it stands: the sequence number of its last event.
    """

    name: ArchivistStreamName
    last_sequence: Annotated[
        int, Field(alias="lastSequence", description="The sequence number of the stream's last event when it was read.")
    ]


class ArchivistStreamsResponse(WireModel, frozen=True, extra="forbid"):
    """
    Every stream of the event log that holds an event, of whatever kind, each by its name with the sequence number of its last event, in no order: the Archivist's answer to `GET /events`.
    """

    streams: list[ArchivistStream]


type AssessingJobParamsTone = Annotated[
    Literal["analytical", "critical", "balanced", "constructive"], Field(description="The stance the assessments are written from.")
]


class AssessingJobParams(WireModel, frozen=True, extra="forbid"):
    """
    What an assessing job takes: passages of the resource are marked, each with an assessment of it.
    """

    motivation: Literal["assessing"]
    instructions: Annotated[str | None, Field(description="What to look for, in the caller's words. Added to the prompt.")] = None
    tone: AssessingJobParamsTone | None = None
    density: Annotated[float | None, Field(description="How many annotations to aim for per 2000 words of the resource.")] = None
    language: Annotated[str | None, Field(description="The language the annotations' own text is written in. BCP 47.")] = None
    source_language: Annotated[
        str | None, Field(alias="sourceLanguage", description="The language of the resource being read. BCP 47.")
    ] = None


type JobType = Annotated[
    Literal["mark", "yield"],
    Field(
        description="What a job does, as the verb that asks for it: `mark` annotates a resource, `yield` makes one, or makes the anchored text of one. A job description is its `jobType` and the parameters that verb takes; a `mark` job's parameters state its motivation, and a `yield` job's what it yields."
    ),
]

type JobYield = Annotated[
    Literal["resource", "anchored-text"],
    Field(
        description="What a `yield` job yields. `resource`: a new resource, made from a gathered context. `anchored-text`: the text of a resource that is there, with the place of each word, which is added to it."
    ),
]

JobAttempt = NewType("JobAttempt", int)
"""
One time that somebody took a job, counted from 1 by the dispatcher. It is open from when they took it until they gave the job back or said how it ended. A job that is taken again is in a new attempt, whoever takes it.
"""

type JobRule = Annotated[
    Literal["resource-text"],
    Field(
        description="A rule by which the Steward asks for jobs, by its name in definitions/tables/steward/rules.ml. `resource-text`: every resource that is not archived has its text."
    ),
]


class JobAssignedPayload(WireModel, frozen=True):
    """
    Payload for job:assigned: somebody took the job, by its id or by a claim, and holds it from here until an event says that this attempt is over. A write that cites the job is taken from its holder alone, and is attributed to its requester, by this event.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    job_type: Annotated[JobType, Field(alias="jobType")]
    yields: Annotated[JobYield | None, Field(description="What the job yields. On a `yield` job, and on no other.")] = None
    annotation_id: Annotated[
        AnnotationId | None,
        Field(
            alias="annotationId",
            description="The annotation the job is about: that of a `yield` job whose context is focused on one. Absent for any other.",
        ),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What whoever sent the request this event records did that with, each thing by its name: their own word, which nothing checks. It stands here because the event's own `userId` is the dispatcher's. Absent when they said nothing."
        ),
    ] = None
    attempt: Annotated[JobAttempt, Field(description="The attempt that begins here.")]
    holder: Annotated[UserId, Field(description="The DID of whoever took the job.")]
    requester: Annotated[
        UserId,
        Field(
            description="The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for."
        ),
    ]
    rule: Annotated[JobRule | None, Field(description="The rule that asked for the job. Absent where somebody asked for it.")] = None
    asked_of: Annotated[
        UserId | None,
        Field(alias="askedOf", description="The DID of the one principal the job was asked of by name. Absent, anybody could take it."),
    ] = None


class AssignedJobAppend(WireModel, frozen=True, extra="forbid"):
    """
    A `job:assigned` to append.
    """

    type: Literal["job:assigned"]
    payload: JobAssignedPayload


class AttributedEvent(StoredEventResponse, frozen=True):
    """
    A persisted event as a history reply carries it: the stored event, and the agent its `userId` identifies. The agent is derived when the reply is made — the DID read into a Person or a Software agent, and its `name` filled in from the knowledge base's profiles — and is stored nowhere. An agent with no profile carries no `name`.
    """

    agent: Annotated[Agent, Field(description="Who `userId` is.")]


type KbPlacement = Annotated[
    Literal["local", "codespace"],
    Field(
        description="Where a knowledge base's stack runs: on this machine (local), or in a GitHub codespace whose knowledge base is forwarded here (codespace)."
    ),
]


class Target(WireModel, frozen=True, extra="forbid"):
    """
    Which knowledge base an operation acts on: a local clone's stack, or a codespace's. The launcher resolves it as the command line resolves --root and --repo, and refuses a choice it would have to guess.
    """

    kind: Annotated[
        KbPlacement,
        Field(
            description="Where the stack runs: on this machine (local), or on a GitHub codespace whose knowledge base is forwarded here (codespace)."
        ),
    ]
    root: Annotated[
        str | None,
        Field(
            description="For a local target: the knowledge base's clone, by path or by the basename of a registered root, as --root takes it. Absent: the local stack the command line chooses with --runtime, standing where the control server was started."
        ),
    ] = None
    repo: Annotated[str | None, Field(description="For a codespace target: the GitHub repository, as --repo takes it.")] = None


type Runtime = Annotated[
    Literal["container", "podman", "docker"],
    Field(
        description="A container runtime the launcher drives, as --runtime names it: Apple container, Podman or Docker, listed in the order the launcher prefers them when nothing chooses one, which is the order runtimes.status answers them in."
    ),
]


class AuthLoginParams(WireModel, frozen=True, extra="forbid"):
    """
    auth.login's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: Annotated[
        Target | None,
        Field(
            description="Which knowledge base's stack. Absent: the one the command line chooses, standing where the control server was started."
        ),
    ] = None
    runtime: Annotated[Runtime | None, Field(description="Keep to the local stacks, as --runtime does.")] = None


class AuthLoginResult(WireModel, frozen=True, extra="forbid"):
    """
    A completed sign-in, kept in the launcher's sign-in store. No token is in it.
    """

    key: Annotated[str, Field(description="The stack's key in the sign-in store.")]
    who: Annotated[str, Field(description="Who the gateway says is signed in: their email, else their DID.")]
    issuer: Annotated[str, Field(description="The issuer the knowledge base named, where the person signed in.")]


class AuthLogoutParams(WireModel, frozen=True, extra="forbid"):
    """
    auth.logout's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: Annotated[
        Target | None,
        Field(
            description="Which knowledge base's stack. Absent: the one the command line chooses, standing where the control server was started."
        ),
    ] = None
    runtime: Annotated[Runtime | None, Field(description="Keep to the local stacks, as --runtime does.")] = None


class AuthLogoutResult(WireModel, frozen=True, extra="forbid"):
    """
    The launcher's session for a stack, ended. Desktop's own session is not touched.
    """

    key: Annotated[str | None, Field(description="The stack's key in the sign-in store. Absent when no stack is recorded.")] = None
    was_signed_in: Annotated[bool, Field(alias="wasSignedIn", description="Whether a session was stored. false: nothing was done.")]
    revoked: Annotated[
        bool,
        Field(
            description="Whether the issuer revoked the session's refresh token. false with wasSignedIn: the local token is forgotten, and the refresh token stays valid at the issuer until it expires."
        ),
    ]


class BeckonFocusEvent(WireModel, frozen=True):
    """
    Emitted to draw attention to a resource: to one of its annotations, or, with no annotation, to the resource as a whole. The resource is always named. A focus on an annotation scrolls a viewer showing that resource to it, and a viewer showing a different resource ignores it — a deliberate ignore rather than a silent no-op. A focus on the resource as a whole brings that resource forward, opened if it is not open, at its top.
    """

    annotation_id: Annotated[AnnotationId | None, Field(alias="annotationId")] = None
    resource_id: Annotated[
        ResourceId,
        Field(
            alias="resourceId",
            description="The resource this focus applies to, always named. With an annotation it is a guard: a viewer showing a different resource ignores the event. With none it is the resource the focus brings forward.",
        ),
    ]


class BeckonHoverEvent(WireModel, frozen=True):
    """
    Emitted when an annotation is hovered over for beckoning
    """

    annotation_id: Annotated[AnnotationId | None, Field(alias="annotationId")]


class BeckonSparkleEvent(WireModel, frozen=True):
    """
    Emitted when a sparkle effect is triggered on an annotation
    """

    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]


type HttpEndpointProtocol = Annotated[Literal["http", "https"], Field(description="What the gateway is reached over.")]


class HttpEndpoint(WireModel, frozen=True):
    """
    A knowledge base reached through its gateway, over HTTP. The gateway's origin is the protocol, the host in lowercase and the port; a host that is not a host's name is refused before it is put into a URL (definitions/tables/session/gateway_url_cases.ml).
    """

    kind: Annotated[Literal["http"], Field(description="Discriminant: the endpoint is a gateway reached over HTTP.")]
    host: Annotated[str, Field(description="The gateway's host, as a person or the launcher gave it.")]
    port: Annotated[int, Field(description="The gateway's port.")]
    protocol: HttpEndpointProtocol


class BeginAuthorizationOptions(WireModel, frozen=True, extra="forbid"):
    """
    What starting an authorization-code grant is told: the knowledge base to sign in to, where the issuer sends the person back, and, re-authenticating, which registered knowledge base it is and what the person believed they chose.
    """

    target: HttpEndpoint
    redirect_uri: Annotated[str, Field(alias="redirectUri", description="Where the issuer sends the person back to.")]
    kb_id: Annotated[
        str | None,
        Field(alias="kbId", description="The registered knowledge base being re-authenticated, rather than a new address connected to."),
    ] = None
    expected_did: Annotated[
        KbDid | None,
        Field(alias="expectedDid", description="The knowledge base's DID the person believed they chose: verified after, never assumed."),
    ] = None
    expected_name: Annotated[
        str | None,
        Field(alias="expectedName", description="The knowledge base's name the person believed they chose: verified after, never assumed."),
    ] = None


type BindBodyOperationOp = Annotated[Literal["add", "remove", "replace"], Field(description="The type of body operation")]


class BindBodyOperation(WireModel, frozen=True):
    """
    One edit to a linking annotation's body list: add or remove a body item, or replace an existing one.
    """

    op: BindBodyOperationOp
    item: Annotated[AnnotationBody | None, Field(description="Body item for add operations")] = None
    old_item: Annotated[AnnotationBody | None, Field(alias="oldItem", description="Previous body item for replace operations")] = None
    new_item: Annotated[AnnotationBody | None, Field(alias="newItem", description="Replacement body item for replace operations")] = None


class BindBodyUpdated(WireModel, frozen=True):
    """
    Void success reply emitted on the bind:body-updated channel after bind:update-body has been applied, matched to the originating command by correlationId.
    """


class BindInitiateCommand(WireModel, frozen=True):
    """
    Command payload sent on the bind:initiate bus channel to start a bind flow.
    """

    annotation_id: Annotated[AnnotationId, Field(alias="annotationId", description="Branded AnnotationId of the annotation being bound")]
    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="Branded ResourceId of the resource being bound to")]
    default_title: Annotated[str, Field(alias="defaultTitle", description="Default title for the bound annotation")]
    entity_types: Annotated[list[str], Field(alias="entityTypes", description="Entity types to associate with the annotation")]


class BindUpdateBodyCommand(WireModel, frozen=True):
    """
    Command payload sent on the bind:update-body bus channel to modify annotation bodies.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    annotation_id: Annotated[
        AnnotationId, Field(alias="annotationId", description="Branded AnnotationId of the annotation whose body is being updated")
    ]
    resource_id: Annotated[
        ResourceId, Field(alias="resourceId", description="Branded ResourceId of the resource the annotation belongs to")
    ]
    operations: Annotated[list[BindBodyOperation], Field(description="Ordered body-list edits to apply.")]


class BrowseAnnotationHistoryRequest(WireModel, frozen=True):
    """
    Request to browse the history of an annotation
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]


class GetAnnotationHistoryResponse(WireModel, frozen=True):
    events: list[AttributedEvent]
    total: int
    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class BrowseAnnotationHistoryResult(WireModel, frozen=True):
    """
    Result of browsing annotation history
    """

    response: GetAnnotationHistoryResponse


class BrowseAnnotationRequest(WireModel, frozen=True):
    """
    Request to browse a single annotation
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]


type ResourceDescriptorContextItem = str | dict[str, JsonValue]


class ResourceDescriptorIdentifierObject(WireModel, frozen=True, extra="allow"):
    id: Annotated[str | None, Field(alias="@id")] = None
    value: str | None = None
    scheme: str | None = None


type MadeAs = Annotated[
    Literal["message", "instructions", "tool-definitions"],
    Field(
        description="What a resource was made as, when it was made for a conversation: a `message` of one, or a text a model was given, its `instructions` or its `tool-definitions`. It is the Archivist's word, written when the resource is made, and names no conversation: which one points to the resource is in the conversation's own log."
    ),
]

type OriginLearned = Annotated[
    Literal["given", "read", "stated"],
    Field(
        description="How the address a resource came from was learned, in the word of whoever yielded the resource. 'given': the application the content was in handed the address over with it. 'read': the address was looked for, as in the page a browser had in front, so it may be the wrong one. 'stated': a person typed the address, or corrected it. Never defaulted: an address whose learning is not known is not recorded."
    ),
]


class ResourceOrigin(WireModel, frozen=True, extra="forbid"):
    """
    The address a resource came from, and how that address was learned. A whole page and a passage of it have the same one: nothing here says which the resource is. It is the word of whoever yielded the resource: the knowledge base records it and does not check it.
    """

    address: Annotated[
        str,
        Field(
            description="Where the content was: any absolute URI, a web page's (`https:`) or a mail message's (`message:`) among them. A reader makes a link of it only when it knows the scheme to be safe to open."
        ),
    ]
    learned: OriginLearned


class ResourceDescriptor(WireModel, frozen=True, extra="allow"):
    """
    Metadata about a resource (1:1 with its URI). JSON-LD subject is @id. Link to concrete bytes via representations.
    """

    context: Annotated[
        str | dict[str, JsonValue] | list[ResourceDescriptorContextItem],
        Field(alias="@context", description="JSON-LD context; URI, object, or array of these."),
    ]
    id: Annotated[ResourceId, Field(alias="@id", description="The id of the resource being described.")]
    type: Annotated[OneOrMoreStrings | None, Field(alias="@type", description="Type(s) of the resource (IRIs/CURIEs via @context).")] = None
    name: str
    description: str | None = None
    identifier: Annotated[
        str | list[str] | ResourceDescriptorIdentifierObject | None, Field(description="Persistent identifiers (e.g., DOI, URN).")
    ] = None
    about: Annotated[OneOrMoreStrings | None, Field(description="Topics (IRIs or strings).")] = None
    same_as: Annotated[list[str] | None, Field(alias="sameAs", description="Equivalent/authoritative references.")] = None
    is_part_of: Annotated[list[str] | None, Field(alias="isPartOf")] = None
    has_part: Annotated[list[str] | None, Field(alias="hasPart")] = None
    license: str | None = None
    version: str | None = None
    date_created: Annotated[str | None, Field(alias="dateCreated")] = None
    date_modified: Annotated[str | None, Field(alias="dateModified")] = None
    was_derived_from: Annotated[
        ResourceId | list[ResourceId] | None,
        Field(alias="wasDerivedFrom", description="W3C PROV: the resource, or resources, this one was derived from, each by its id"),
    ] = None
    was_attributed_to: Annotated[
        OneOrMoreAgents | None,
        Field(
            alias="wasAttributedTo",
            description="W3C PROV — every party responsible for this resource, derived by the knowledge base at creation from verified identities: `[requester, generator]` for a resource a job made, collapsed to the one agent when the requester made it. Never accepted from an emitter.",
        ),
    ] = None
    generator: Annotated[
        Agent | None,
        Field(
            description="Who made this resource (W3C Web Annotation model): the verified emitter of the write that created it, a person or software alike. Never accepted from an emitter. What the maker used is `instrument`. A descriptor read from the graph, as a search's may be, does not carry it."
        ),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the resource was made with, each thing by its name, as the upload or command that made it states: its maker's own word, which nothing checks. It says how the resource came to be, so new content leaves it as it is; what the new content was made with is on the resource's display. A clone's is its own, and never its source's. A descriptor read from the record carries it when one was stated. One read from the graph, as a search's may be, does not carry it."
        ),
    ] = None
    conforms_to: Annotated[
        OneOrMoreUris | None, Field(alias="conformsTo", description="Profile/shape URI this resource description conforms to.")
    ] = None
    available_formats: Annotated[
        list[str] | None, Field(alias="availableFormats", description="Convenience set summarizing media types across representations.")
    ] = None
    representations: Annotated[
        Representation | list[Representation],
        Field(
            description="Managed or referenced byte-level renditions of this resource, each with its `rel`. The one whose `rel` is `display` is the resource's content."
        ),
    ]
    archived: Annotated[bool | None, Field(description="Application-specific: Whether this resource is archived")] = None
    entity_types: Annotated[
        list[str] | None, Field(alias="entityTypes", description="Application-specific: Entity types for this resource")
    ] = None
    is_draft: Annotated[bool | None, Field(alias="isDraft", description="Application-specific: Whether this resource is a draft")] = None
    made_as: Annotated[
        MadeAs | None,
        Field(
            alias="madeAs",
            description="What the resource was made as, when it was made for a conversation, as its `yield:created` records it. Absent for any other: a clone of a message is a document of its own, and a document a turn points to stays one.",
        ),
    ] = None
    source_annotation_id: Annotated[
        AnnotationId | None,
        Field(alias="sourceAnnotationId", description="Application-specific: ID of annotation that triggered generation"),
    ] = None
    source_resource_id: Annotated[
        ResourceId | None, Field(alias="sourceResourceId", description="Application-specific: ID of source resource for clones/derivatives")
    ] = None
    originated_from: Annotated[
        ResourceOrigin | None,
        Field(
            alias="originatedFrom",
            description="The address this resource came from and how it was learned, as its `yield:created` records them. It says how the resource came to be, so new content leaves it as it is. A descriptor read from the record carries it when one was stated. One read from the graph, as a search's may be, does not carry it. A clone has none of its own; its source, `sourceResourceId`, may.",
        ),
    ] = None


class GetAnnotationResponse(WireModel, frozen=True):
    annotation: Annotation
    resource: ResourceDescriptor | None
    resolved_resource: Annotated[ResourceDescriptor | None, Field(alias="resolvedResource")]


class BrowseAnnotationResult(WireModel, frozen=True):
    """
    Result of browsing a single annotation
    """

    response: GetAnnotationResponse


class BrowseClickEvent(WireModel, frozen=True):
    """
    An annotation was clicked — open it: the viewer selects its entry in the annotations panel and relays a focus signal to scroll to it. The annotation id is the whole address; it identifies exactly one annotation on exactly one resource, so no resource field is carried and none is needed to scope the event. Motivation is NOT on the wire either: the viewer derives it from the annotation the id names, so the wire states the fact once. A viewer that has not loaded that annotation finds nothing and does nothing. Emitted locally by every clickable annotation surface, and over the wire by a driver opening an annotation on another participant's screen.
    """

    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]
    anchor_rect: Annotated[AnchorRect | None, Field(alias="anchorRect")] = None


class BrowseConversationsRequest(WireModel, frozen=True):
    """
    Request for a page of the knowledge base's conversations, the one with the latest turn first.
    """

    conversation_ids: Annotated[
        list[ConversationId] | None,
        Field(
            alias="conversationIds",
            description="Which conversations to list. Absent for all of them. One the knowledge base does not hold is left out.",
        ),
    ] = None
    offset: Annotated[int | None, Field(description="How many of the conversations are passed over before the page begins.")] = None
    limit: Annotated[int | None, Field(description="The most conversations a page has.")] = None


class ConversationSummary(WireModel, frozen=True, extra="forbid"):
    """
    A conversation, as a list of them shows it.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    title: Annotated[
        str, Field(description="What to call the conversation: the name it was given, or else the name of its first turn's message.")
    ]
    began: Annotated[str, Field(description="When its first turn was recorded.")]
    last_added_to: Annotated[
        str, Field(alias="lastAddedTo", description="When its latest turn was recorded. Neither a run nor a new name moves it.")
    ]
    writers: Annotated[
        list[Agent], Field(description="Who has written in it: whoever added a turn, each once, in the order of their first.")
    ]


class ListConversationsResponse(WireModel, frozen=True):
    """
    One page of the knowledge base's conversations.
    """

    conversations: Annotated[
        list[ConversationSummary],
        Field(description="The conversation with the latest turn first, and by id where two were added to at one moment."),
    ]
    total: Annotated[int, Field(description="How many conversations the request asks for in all, and not only on this page.")]
    offset: Annotated[int, Field(description="How many were passed over before this page, as the request stated.")]
    limit: Annotated[int, Field(description="The limit the page was made with.")]


class BrowseConversationsResult(WireModel, frozen=True):
    """
    Result of browsing conversations
    """

    response: ListConversationsResponse


class CommandError(WireModel, frozen=True):
    """
    Error response for failed bus commands. Replaces native Error objects on the EventBus so payloads are serializable and OpenAPI-typed.
    """

    code: Annotated[
        CommandErrorCode | None,
        Field(
            description="Machine-readable failure class, for consumers that must BRANCH on why a command failed rather than log it. Optional and deliberately sparse: absent means 'no class declared', and every existing failure stays that way. An enum rather than a free string so the vocabulary has an owner — an unconstrained code is a mirror with no gate, and adding one should be a deliberate spec change. `message` remains the human-readable text and is unaffected. Members: `peer-unavailable` — the channel this command was sent on has no subscriber, i.e. the service that answers it has not connected yet, or it could not reach or write what it needs for an answer: the record, or its own store. Transient by nature, which is what distinguishes it from a refusal: retrying is the correct response. `not-found` — what this command named is not here: a resource, or an annotation on one, that this knowledge base as the Archivist holds it does not have, or a job the queue has no record of. A verdict, not a symptom, so unlike `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it is never the answer of a view that is missing or behind, so a consumer may act destructively on that one (the SDK deletes a restored tab). Absence is not denial: a future 'exists, but not for you' must travel as its own code, never as this one. `not-registered` — a `job:claim` for a worker that its account has not registered, or no longer. Registering again mends it. `none-pending` — a declined claim, not an error: the queue has no job that the worker takes. Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to do until a job is announced'. Emitted by `job:claim` only."
        ),
    ] = None
    message: Annotated[str, Field(description="Human-readable error message")]
    details: Annotated[str | None, Field(description="Optional additional context (stack trace, field name, etc.)")] = None


class BrowseDirectoryFailed(CommandError, frozen=True):
    """
    The payload of `browse:directory-failed`: a CommandError that names the directory that could not be read.
    """

    path: Annotated[str, Field(description="The path the read was asked for.")]


type BrowseDirectoryRequestSort = Literal["name", "mtime", "annotationCount"]


class BrowseDirectoryRequest(WireModel, frozen=True):
    """
    Request to browse a directory listing
    """

    path: str
    sort: BrowseDirectoryRequestSort | None = None


class FileEntry(WireModel, frozen=True, extra="forbid"):
    type: Literal["file"]
    name: Annotated[str, Field(description="Entry name (basename)")]
    path: Annotated[str, Field(description="Path relative to project root")]
    size: Annotated[int, Field(description="File size in bytes")]
    mtime: Annotated[str, Field(description="Last modified time (ISO 8601)")]
    tracked: Annotated[bool, Field(description="True if this file is a tracked resource in the Knowledge Base")]
    resource_id: Annotated[ResourceId | None, Field(alias="resourceId", description="Resource ID (only when tracked is true)")] = None
    entity_types: Annotated[
        list[str] | None, Field(alias="entityTypes", description="Entity types assigned to this resource (only when tracked is true)")
    ] = None
    annotation_count: Annotated[
        int | None, Field(alias="annotationCount", description="Number of annotations on this resource (only when tracked is true)")
    ] = None
    creator: Annotated[
        str | None,
        Field(
            description="DID of the resource's creator — the first of its derived `wasAttributedTo`, the requester as the knowledge base recorded it (only when tracked is true)"
        ),
    ] = None


class DirEntry(WireModel, frozen=True, extra="forbid"):
    type: Literal["dir"]
    name: Annotated[str, Field(description="Entry name (basename)")]
    path: Annotated[str, Field(description="Path relative to project root")]
    mtime: Annotated[str, Field(description="Last modified time (ISO 8601)")]


type DirectoryEntry = Annotated[
    FileEntry | DirEntry,
    Field(
        description="One entry in a directory listing: a file, which may carry the resource it was ingested as, or a subdirectory. Tell them apart by `type`, which is required on both and single-valued.",
        discriminator="type",
    ),
]


class BrowseDirectoryResultResponse(WireModel, frozen=True, extra="forbid"):
    """
    A listing of a directory of the working tree, as the Archivist answers `browse:directory-requested` with it (contract/ARCHIVIST.md).
    """

    path: Annotated[str, Field(description="The directory path that was listed, relative to project root")]
    entries: list[DirectoryEntry]


class BrowseDirectoryResult(WireModel, frozen=True):
    """
    Result of browsing a directory listing
    """

    response: BrowseDirectoryResultResponse


class BrowseEnginesRequest(WireModel, frozen=True):
    """
    Request for the knowledge base's engines: those its Inference document names
    """


class EngineEntry(WireModel, frozen=True, extra="forbid"):
    """
    One of the knowledge base's engines: a provider and a model its Inference document names. An engine is not a principal: whoever takes a job does it, under their own account, and names on each write the engine they used, if any. Who takes which jobs, and with what engine, the dispatcher says (`job:workers-requested`).
    """

    engine: Engine


class BrowseEnginesResultResponse(WireModel, frozen=True):
    engines: list[EngineEntry]


class BrowseEnginesResult(WireModel, frozen=True):
    """
    The knowledge base's engines: those its Inference document names.
    """

    response: BrowseEnginesResultResponse


class BrowseEntityTypeClickedEvent(WireModel, frozen=True):
    """
    Emitted when an entity type is clicked in the browse panel
    """

    entity_type: Annotated[str, Field(alias="entityType")]


class BrowseEntityTypesRequest(WireModel, frozen=True):
    """
    Request to browse available entity types
    """


class GetEntityTypesResponse(WireModel, frozen=True):
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class BrowseEntityTypesResult(WireModel, frozen=True):
    """
    Result of browsing entity types
    """

    response: GetEntityTypesResponse


class BrowseEventsRequest(WireModel, frozen=True):
    """
    Request to browse events for a resource
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    type: str | None = None
    user_id: Annotated[UserId | None, Field(alias="userId")] = None
    limit: int | None = None


class GetEventsResponse(WireModel, frozen=True):
    events: list[AttributedEvent]
    total: int
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class BrowseEventsResult(WireModel, frozen=True):
    """
    Result of browsing events for a resource
    """

    response: GetEventsResponse


class BrowseExternalNavigateEvent(WireModel, frozen=True):
    """
    Emitted when navigation to an external URL is requested
    """

    url: str
    resource_id: Annotated[ResourceId | None, Field(alias="resourceId")] = None


class BrowseKbRequest(WireModel, frozen=True):
    """
    Request for the knowledge base's description of itself
    """


class KbDescription(WireModel, frozen=True):
    """
    What a knowledge base says about itself, answered by the Archivist from its committed project file and the working tree it holds. The only source clients use for a knowledge base's name and domain.
    """

    name: Annotated[
        str, Field(description="The committed project.name, or the knowledge base directory's name when it commits no project file.")
    ]
    domain: Annotated[
        str,
        Field(
            description="The committed site.domain: the knowledge base's permanent identity. Its did is 'did:web:' + this domain (kbDid in @xynolog/core). It names WHICH knowledge base this is, not which running copy: a local clone and a codespace of one repo report the same domain, so use it to verify what you connected to, never to select among copies. A knowledge base that commits no project file declares none, and is refused with browse:kb-failed."
        ),
    ]
    git_branch: Annotated[
        str | None,
        Field(
            alias="gitBranch",
            description="The working tree's current git branch. Absent when the knowledge base does not sync git (`git.sync` in its committed project file), and when its tree is not a git checkout.",
        ),
    ] = None


class BrowseKbResult(WireModel, frozen=True):
    """
    Result of browse:kb-requested
    """

    response: KbDescription


class BrowseLinkClickedEvent(WireModel, frozen=True):
    """
    Emitted when a link is clicked in the browse panel
    """

    href: str
    label: str | None = None


class BrowsePanelOpenEvent(WireModel, frozen=True):
    """
    Emitted when a browse panel is opened
    """

    panel: str
    scroll_to_annotation_id: Annotated[AnnotationId | None, Field(alias="scrollToAnnotationId")] = None
    motivation: Motivation | None = None
    anchor_rect: Annotated[AnchorRect | None, Field(alias="anchorRect")] = None


class BrowsePanelToggleEvent(WireModel, frozen=True):
    """
    Emitted when a browse panel is toggled
    """

    panel: str


class BrowseProfilesRequest(WireModel, frozen=True, extra="forbid"):
    """
    Asks who some principals are, or who everybody is that the knowledge base knows by name.
    """

    dids: Annotated[
        list[UserId] | None, Field(description="The principals asked after. A reader that has more asks in parts. Absent: everybody.")
    ] = None


class BrowseProfilesResultResponse(WireModel, frozen=True, extra="forbid"):
    profiles: Annotated[list[Agent], Field(description="Each a person or a program, in the order of their DIDs' bytes.")]


class BrowseProfilesResult(WireModel, frozen=True):
    """
    The principals asked after, or everybody, each with the name the knowledge base knows them by. One it knows no name of is absent.
    """

    response: BrowseProfilesResultResponse


class BrowseResourceCloseEvent(WireModel, frozen=True):
    """
    Emitted when a resource is closed in the browse panel
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class BrowseResourceOpenEvent(WireModel, frozen=True):
    """
    Domain intent to open a resource in the viewer: emitted locally by in-app link handlers and remotely by another participant or a script; the viewer translates it to host routing (nav:push), which never crosses the wire. Deliberately not named 'navigate' — that word and the nav:* prefix belong to the host-local framework layer.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class BrowseResourceReorderEvent(WireModel, frozen=True):
    """
    Emitted when resources are reordered in the browse panel
    """

    old_index: Annotated[int, Field(alias="oldIndex")]
    new_index: Annotated[int, Field(alias="newIndex")]


class BrowseResourceRequest(WireModel, frozen=True):
    """
    Request to browse a single resource
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class BrowseResourceResultResponse(WireModel, frozen=True, extra="forbid"):
    resource: ResourceDescriptor
    last_sequence: Annotated[
        int,
        Field(
            alias="lastSequence",
            description="The sequence number of the resource's last event. A graph read that follows a write waits for the graph projection to reach it.",
        ),
    ]


class BrowseResourceResult(WireModel, frozen=True):
    """
    A resource's descriptor, and the sequence number of the last of its events the descriptor reflects. Its annotations are not here: their number follows the document's, so they are read over HTTP (`GET /resources/{id}/annotations`).
    """

    response: BrowseResourceResultResponse


class BrowseResourceViewedEvent(WireModel, frozen=True):
    """
    REPORT that a resource has loaded in a viewer — emitted on arrival by ANY means: a followed cue, an in-app link, the back button, a typed URL. Deliberately distinct from the imperative browse:resource-open: drive and report never share a channel, or the driver hears its own commands and one viewer's arrival steers another's page.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class BrowseResourcesRequest(WireModel, frozen=True):
    """
    Request to browse resources with optional filtering and pagination
    """

    archived: bool | None = None
    entity_type: Annotated[str | None, Field(alias="entityType")] = None
    made_for_conversation: Annotated[
        bool | None,
        Field(
            alias="madeForConversation",
            description="True for the resources that were made for a conversation alone, its messages and the texts models were given, and false for all the others. Absent for every resource.",
        ),
    ] = None
    offset: Annotated[
        int | None, Field(description="How many of the resources the filters admit are passed over before the page begins.")
    ] = None
    limit: Annotated[int | None, Field(description="The most resources a page has.")] = None


class ListResourcesResponse(WireModel, frozen=True):
    resources: list[ResourceDescriptor]
    total: int
    offset: int
    limit: int


class BrowseResourcesResult(WireModel, frozen=True):
    """
    Result of browsing resources
    """

    response: ListResourcesResponse


class BrowseRouterPushEvent(WireModel, frozen=True):
    """
    Emitted when the browse panel requests a router navigation
    """

    path: str
    reason: str | None = None


class BrowseTagSchemasRequest(WireModel, frozen=True):
    """
    Request to browse registered tag schemas
    """


class TagCategory(WireModel, frozen=True):
    """
    A single category within a tag schema (e.g. 'Issue' in IRAC, 'distinguished' in legal-citation-treatment). Each category carries methodology-bound semantics: a name, a description, and examples used in the LLM prompt.
    """

    name: str
    description: str
    examples: list[str]


class TagSchema(WireModel, frozen=True):
    """
    A structural-analysis schema (e.g. legal-irac, scientific-imrad, argument-toulmin). Defines a methodology framework as an id, name, description, domain hint, and an ordered list of categories. KBs and their skills register schemas with the runtime registry via `frame.addTagSchema(...)` at session start.
    """

    id: str
    name: str
    description: str
    domain: Annotated[
        str,
        Field(
            description="Free-form domain hint (e.g. 'legal', 'scientific', 'general'). Used in the LLM prompt to tune the model's analysis voice. KB authors choose."
        ),
    ]
    tags: list[TagCategory]


class GetTagSchemasResponse(WireModel, frozen=True):
    tag_schemas: Annotated[list[TagSchema], Field(alias="tagSchemas")]


class BrowseTagSchemasResult(WireModel, frozen=True):
    """
    Result of browsing tag schemas
    """

    response: GetTagSchemasResponse


class BusEmitAccepted(WireModel, frozen=True):
    """
    Result of publishing one event. `subscribers` is the number of observers attached to the target subject at dispatch — the GLOBAL subject for an unscoped emit, the scoped one when `scope` is set. Zero means the signal reached nobody: /bus/subscribe enforces no channel allowlist and the emit handler publishes unconditionally, so a client can emit a channel no participant subscribes to and otherwise receive a clean 202 with no way to tell. Deliberately NOT named `delivered`: this is the count at dispatch, and a subscriber may still drop the frame downstream, so the field is named after what the server can actually observe.
    """

    subscribers: Annotated[
        int | None,
        Field(
            description="Observers on the target subject when the event was dispatched. ABSENT means the gateway could not count: under a broker signal plane (the KnowledgeBase document's `spec.messaging.signal.type: nats`) the event is published to a fabric whose observers the gateway cannot see. The one zero a broker plane states is a registry operation's request with a `correlationId` that reached nobody, which the broker itself reports (no responders). Never defaulted: a zero here is the claim that nobody was listening, and a gateway that did not observe that never makes it."
        ),
    ] = None


class BusEmitRequest(WireModel, frozen=True):
    """
    One event for the bus. `channel` names a channel of the bus registry (definitions/tables/bus/registry.ml) and `payload` must match the schema the registry's `validate` names for it. `scope` publishes a resource-bound broadcast to that resource's subscribers only; everything else is unscoped. `clientId` and `correlationId` are routing facts beside the payload, never inside it.
    """

    channel: Annotated[str, Field(description="A channel of the bus registry.")]
    payload: Annotated[
        dict[str, JsonValue],
        Field(
            description="The channel's payload, validated against the schema its registry entry names. `_userId` is the gateway's to write: whatever a caller puts there is replaced."
        ),
    ]
    scope: Annotated[
        ResourceId | None,
        Field(
            description="The resource scope of a resource-bound broadcast. Publishers of those broadcasts only; a command or request never carries one."
        ),
    ] = None
    client_id: Annotated[
        str | None,
        Field(
            alias="clientId",
            description="The address this request's reply is delivered to: the emit claims `correlationId` for this clientId and the verified principal. Required when `channel` is a registry operation's request and a correlationId is present; ignored otherwise. An empty string counts as absent.",
        ),
    ] = None
    correlation_id: Annotated[
        str | None,
        Field(
            alias="correlationId",
            description="Pairs a reply with its request. On a registry operation's request it claims the id: a second claim of a live id is refused with 409. Replies carry it back on the frame, never in the payload.",
        ),
    ] = None


type BusEventMessageEvent = Literal["bus-event"]

PersistedEventId = NewType("PersistedEventId", str)
"""
`p-<scope>-<sequenceNumber>` — the id of a persisted event delivered on a scoped subscription, or of the `bus:resume-gap` that stands for every event up to that one. Resumable: send it back as that scope's `lastEventId`. Stable across connections, so a client dedups by it.
"""

ReplyEventId = NewType("ReplyEventId", str)
"""
`e-<channel>:<correlationId>` — the id of a frame that carries a correlationId. Deterministic: the same reply has the same id on every connection, so a copy arriving on two connections (a reconnect overlap, or a replay of a retained reply) dedups. Never a resumption watermark.
"""

EphemeralEventId = NewType("EphemeralEventId", str)
"""
`e-<publishId>` — the id of any other frame, given once when the frame is published: the same on every connection that carries it, through every replica, so a copy arriving on two connections (a reconnect overlap) dedups. Never a resumption watermark.
"""


class BusFrame(WireModel, frozen=True, extra="forbid"):
    """
    One frame of the bus stream, as the `data` line of a `bus-event` message carries it (JSON-serialised on one line). `payload` is the channel's payload as its registry entry declares it. A frame on a scoped subscription carries the scope it was published on; a correlated reply carries the `correlationId` of the request it answers.
    """

    channel: Annotated[str, Field(description="A channel of the bus registry (definitions/tables/bus/registry.ml).")]
    correlation_id: Annotated[
        str | None,
        Field(alias="correlationId", description="The request this frame answers. Present on correlated replies; absent otherwise."),
    ] = None
    payload: Annotated[
        dict[str, JsonValue],
        Field(
            description="The channel's payload. A replayed persisted event is the stored event itself, whose `metadata.sequenceNumber` the message id carries."
        ),
    ]
    scope: Annotated[
        ResourceId | None,
        Field(
            description="The resource scope the frame was published on. Present exactly when it arrived through a `scoped` entry of the subscription."
        ),
    ] = None


class BusEventMessage(WireModel, frozen=True, extra="forbid"):
    """
    A bus frame on the stream: `event: bus-event`, an `id:` line, and one `data:` line holding the JSON-serialised BusFrame. This schema describes the message with `data` already parsed.
    """

    event: BusEventMessageEvent
    id: PersistedEventId | ReplyEventId | EphemeralEventId
    data: BusFrame


type BusPingMessageEvent = Literal["ping"]


class BusPingMessage(WireModel, frozen=True, extra="forbid"):
    """
    The heartbeat: `event: ping` with an empty `data:` line. The first is written once the stream has caught up (after any replay), then one every `x-xynolog-limits.heartbeatSeconds`. It carries no id, so it never disturbs a client's last-seen ids.
    """

    event: BusPingMessageEvent
    data: str


class BusReplyBoundsRepliesValueValueBy(WireModel, frozen=True, extra="forbid"):
    """
    A list or map bounded by a member of the request.
    """

    by: Annotated[
        str,
        Field(
            description="The way to the member of the request that bounds it, an array or an integer with a maximum: the names of the members it is within and its own, joined by dots."
        ),
    ]


class BusReplyBoundsRepliesValueValueNever(WireModel, frozen=True, extra="forbid"):
    """
    A list or map of a schema the reply shares with another operation's, which this one never states.
    """

    never: Annotated[str, Field(description="Why it never states it.")]


class BusReplyBoundsRepliesValueValueGrows(WireModel, frozen=True, extra="forbid"):
    """
    A list or map not yet bounded, which grows.
    """

    grows: Annotated[str, Field(description="What it grows with.")]


class BusReplyBounds(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/bus/reply_bounds.ml: each list or map an operation's reply carries that its own schema does not bound, and what bounds it.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    replies: Annotated[
        dict[
            str, dict[str, BusReplyBoundsRepliesValueValueBy | BusReplyBoundsRepliesValueValueNever | BusReplyBoundsRepliesValueValueGrows]
        ],
        Field(description="Each operation, by its request's channel."),
    ]


class BusResumeGapMetadata(WireModel, frozen=True, extra="forbid"):
    """
    Where the gap stands in the resource's record. Stated with `no-last-event-id`, and with no other reason.
    """

    sequence_number: Annotated[
        int,
        Field(
            alias="sequenceNumber",
            description="The gap stands for every event up to this one, and those after it follow on the stream. The message's id carries it (PersistedEventId), so it is sent back as the scope's `lastEventId`. 0 when the gap stands before the first event.",
        ),
    ]


type BusResumeGapReason = Annotated[
    Literal["no-last-event-id", "unparseable-last-event-id", "scope-mismatch", "retention-exceeded", "query-error"],
    Field(
        description="`no-last-event-id`: the entry carried no watermark. `unparseable-last-event-id`: the watermark is not a PersistedEventId. `scope-mismatch`: it names another scope. `retention-exceeded`: the record no longer holds the events after it (what it still holds is replayed first). `query-error`: the record could not be read, for an entry with a watermark or with none."
    ),
]


class BusResumeGap(WireModel, frozen=True, extra="forbid"):
    """
    The payload of `bus:resume-gap`: the client cannot trust that it has every persisted event of a scope and must refetch what it caches for it. Either the scope's `lastEventId` could not be honoured, or its entry carried none, and events may have been recorded after the client last asked and before the stream carried the scope. Written by the gateway, never by a participant.
    """

    scope: Annotated[ResourceId, Field(description="The scope of the subscription entry it is about.")]
    last_seen_id: Annotated[
        str | None, Field(alias="lastSeenId", description="The watermark the entry carried. Absent when it carried none.")
    ] = None
    metadata: BusResumeGapMetadata | None = None
    reason: BusResumeGapReason


type BusStreamMessage = Annotated[
    BusEventMessage | BusPingMessage,
    Field(description="Every message the bus stream carries. A client ignores an `event` it does not know; the gateway writes no other."),
]


class BusSubscribeRequestScopedItem(WireModel, frozen=True, extra="forbid"):
    scope: Annotated[ResourceId, Field(description="Resource scope (a resourceId).")]
    channels: Annotated[list[str], Field(description="Channels to subscribe within this scope.")]
    last_event_id: Annotated[
        str | None,
        Field(
            alias="lastEventId",
            description="This scope's last-seen PersistedEventId. The gateway replays this scope's persisted events after it — those on the entry's channels — before the live tail, and writes a scoped `bus:resume-gap` (BusResumeGap) when it cannot cover the gap. Absent for a scope the client has been given no such id on: the gateway then writes a `bus:resume-gap` whose id is one.",
        ),
    ] = None


class BusSubscribeRequest(WireModel, frozen=True, extra="forbid"):
    """
    Subscription matrix for the bus stream. `global` channels are delivered unscoped; each `scoped` entry subscribes the connection to one resource scope's channels, optionally resuming from that scope's last-seen persisted event id. At least one global channel or one scoped entry is required, and no scope may appear in two entries.
    """

    global_: Annotated[list[str] | None, Field(alias="global", description="Unscoped channels to subscribe to.")] = None
    pending_replies: Annotated[
        list[str] | None,
        Field(
            alias="pendingReplies",
            description="Correlation ids of requests this client still awaits a reply to. The gateway writes every reply it still retains for them (for `x-xynolog-limits.replyRetentionSeconds` after it was published) as an ordinary frame with its ReplyEventId, so a reply that also arrived live dedups client-side. A client can have no more pending than it may have unanswered requests, so this bound is also the number of unanswered requests `POST /bus/emit` allows a client.",
        ),
    ] = None
    scoped: Annotated[
        list[BusSubscribeRequestScopedItem] | None,
        Field(description="Per-resource-scope subscriptions, at most 512 on one connection. Scopes must be unique across entries."),
    ] = None
    client_id: Annotated[
        str,
        Field(
            alias="clientId",
            description="Routing address for correlated replies: a UUID minted once per bus-client lifetime — per actor, not per connection, so it survives a reconnect and two overlapping connections share it. A correlated reply is delivered to a connection only when its request was emitted under the same clientId by the same principal. Not authentication — the bearer token stays that — and never echoed into any payload or broadcast frame.",
        ),
    ]


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class ProducedBytes:
    """
    Bytes the SDK opens and reads, from the first byte, each time they are sent.
    """

    open: Callable[[], AsyncGenerator[bytes]]
    """Open the bytes afresh: each opening gives every one of them, from the first, and is closed by whoever opened it."""
    length: int | None
    """How many bytes each opening gives: None where it is not stated."""


type ByteSource = PathLike[str] | ProducedBytes
"""
Bytes an upload sends: the same bytes each time it sends them, from the first, in order. Their length is stated when it is known and stated by nothing when it is not. Every SDK takes them in either of two kinds, told apart by who holds them. Produced bytes the caller gives as a way to open them: the SDK opens them afresh for each sending and reads them once, and whoever opened them releases what they opened, so a file larger than memory can be sent, which bytes kept whole in memory could not be, and an upload sent again has its bytes again, which a ByteStream, read once, would not. Held bytes are a handle the host holds, such as a file, and their length is the size it has when the upload begins: one upload has one length, which every sending of it states, so a sending that finds the handle another size fails the upload as bytes that give other than their length do. Where the host's own network stack sends such a handle with the rest of the body, as a browser's does, no code of the SDK reads it; elsewhere the SDK reads it through the host's own means of reading it, as it reads produced bytes.

`PathLike[str]`: A file the host holds, by its path: the SDK opens and reads it, from the first byte, each time it is sent, and its length is its size.

`ProducedBytes`: Bytes the SDK opens and reads, from the first byte, each time they are sent.
"""

type ByteStream = AsyncGenerator[bytes]
"""
Bytes read once, in order, as they arrive, released by whoever holds them.
"""


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class CacheStatePending:
    """
    No value yet.
    """

    status: Literal["pending"]


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class CacheStateReady[V]:
    """
    The key holds a value.
    """

    status: Literal["ready"]
    value: V
    """The value the key holds."""


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class CacheStateFailed:
    """
    The key holds no value, and its fetch failed.
    """

    status: Literal["failed"]
    error: Exception
    """The failure: the SDK's own error."""


type CacheState[V] = Annotated[CacheStatePending | CacheStateReady[V] | CacheStateFailed, Field(discriminator="status")]
"""
Where a live query's key stands, told apart by `status`, CacheStatus's (contract/CACHE-SEMANTICS.md): pending, with no value yet; ready, with its value, a V; or failed, with the SDK's error. A V is what the query holds, the cache's.
"""

type CacheStatus = Annotated[
    Literal["pending", "ready", "failed"],
    Field(
        description="Where a live query's key stands (contract/CACHE-SEMANTICS.md): pending, with no value yet; ready, with a stored value; or failed, a value-less key's failure, which is an emission and not the stream's end."
    ),
]


class JobCancelAcceptedPayload(WireModel, frozen=True):
    """
    Payload for job:cancel-accepted: somebody asked for a stop of a job that is held. Its holder still holds it, and says how the attempt ended. Nothing is tried again after this.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    job_type: Annotated[JobType, Field(alias="jobType")]
    yields: Annotated[JobYield | None, Field(description="What the job yields. On a `yield` job, and on no other.")] = None
    annotation_id: Annotated[
        AnnotationId | None,
        Field(
            alias="annotationId",
            description="The annotation the job is about: that of a `yield` job whose context is focused on one. Absent for any other.",
        ),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What whoever sent the request this event records did that with, each thing by its name: their own word, which nothing checks. It stands here because the event's own `userId` is the dispatcher's. Absent when they said nothing."
        ),
    ] = None
    attempt: Annotated[JobAttempt, Field(description="The attempt that was open.")]
    holder: Annotated[UserId, Field(description="The DID of whoever held the job.")]
    cancel_requested_by: Annotated[UserId, Field(alias="cancelRequestedBy", description="The DID of whoever asked for the stop.")]


class CancelAcceptedJobAppend(WireModel, frozen=True, extra="forbid"):
    """
    A `job:cancel-accepted` to append.
    """

    type: Literal["job:cancel-accepted"]
    payload: JobCancelAcceptedPayload


type RequestId = Annotated[
    str | int, Field(description="The request a notification is about: the JSON-RPC id its client gave it, as the client gave it.")
]


class Cancelled(WireModel, frozen=True, extra="forbid"):
    """
    The client gives up on one of its requests. The launcher answers that request with control.cancelled, unless it has answered it already; a cancellation of a request it does not know is ignored.
    """

    request_id: Annotated[RequestId, Field(alias="requestId")]
    reason: Annotated[str | None, Field(description="Why, for the launcher's diagnostics.")] = None


class ResourceMade(WireModel, frozen=True, extra="forbid"):
    """
    What a job made that makes a resource.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="The resource.")]
    resource_name: Annotated[str, Field(alias="resourceName", description="What it is called.")]


type JobMade = Annotated[
    AnnotationsMade | ResourceMade | AnchoredTextMade,
    Field(
        description="What was made for a job, by the record and by nobody's word. It has no discriminant of its own: the job beside it says what it makes, and the three share no member."
    ),
]


class JobCancelledPayload(WireModel, frozen=True):
    """
    Payload for job:cancelled: the job stopped, because somebody asked. Its holder let go of it after that, or nobody held it and it ended at once, without `attempt` and `holder`.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    job_type: Annotated[JobType, Field(alias="jobType")]
    yields: Annotated[JobYield | None, Field(description="What the job yields. On a `yield` job, and on no other.")] = None
    annotation_id: Annotated[
        AnnotationId | None,
        Field(
            alias="annotationId",
            description="The annotation the job is about: that of a `yield` job whose context is focused on one. Absent for any other.",
        ),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What whoever sent the request this event records did that with, each thing by its name: their own word, which nothing checks. It stands here because the event's own `userId` is the dispatcher's. Absent when they said nothing."
        ),
    ] = None
    attempt: Annotated[JobAttempt | None, Field(description="The attempt that is over, if one was open.")] = None
    holder: Annotated[UserId | None, Field(description="The DID of whoever let go of the job.")] = None
    requester: Annotated[
        UserId,
        Field(
            description="The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for."
        ),
    ]
    rule: Annotated[JobRule | None, Field(description="The rule that asked for the job. Absent where somebody asked for it.")] = None
    asked_of: Annotated[
        UserId | None,
        Field(alias="askedOf", description="The DID of the one principal the job was asked of by name. Absent, anybody could take it."),
    ] = None
    cancel_requested_by: Annotated[UserId, Field(alias="cancelRequestedBy", description="The DID of whoever asked for the stop.")]
    made: Annotated[
        JobMade | None,
        Field(
            description="What was made for the job by then. The Archivist fills it in from the record, whatever the command said. Absent when a job that makes a resource or a text made none."
        ),
    ] = None


class CancelledJobAppend(WireModel, frozen=True, extra="forbid"):
    """
    A `job:cancelled` to append.
    """

    type: Literal["job:cancelled"]
    payload: JobCancelledPayload


type ChannelName = Annotated[
    Literal[
        "yield:created",
        "yield:cloned",
        "yield:updated",
        "yield:moved",
        "yield:representation-added",
        "yield:representation-removed",
        "yield:turn-added",
        "yield:create",
        "yield:clone-persist",
        "yield:update",
        "yield:clone",
        "yield:clone-token-requested",
        "yield:clone-resource-requested",
        "yield:clone-create",
        "yield:create-ok",
        "yield:create-failed",
        "yield:clone-persist-ok",
        "yield:clone-persist-failed",
        "yield:update-ok",
        "yield:update-failed",
        "yield:clone-token-generated",
        "yield:clone-token-failed",
        "yield:clone-resource-result",
        "yield:clone-resource-failed",
        "yield:clone-created",
        "yield:clone-create-failed",
        "yield:add-turn",
        "yield:add-turn-ok",
        "yield:add-turn-failed",
        "mark:added",
        "mark:removed",
        "mark:body-updated",
        "mark:entity-tag-added",
        "mark:entity-tag-removed",
        "mark:archived",
        "mark:unarchived",
        "mark:conversation-named",
        "mark:create-request",
        "mark:delete",
        "mark:update-body",
        "mark:archive",
        "mark:unarchive",
        "mark:update-entity-types",
        "mark:create-ok",
        "mark:create-failed",
        "mark:commit",
        "mark:commit-ok",
        "mark:commit-failed",
        "mark:delete-ok",
        "mark:delete-failed",
        "mark:archive-ok",
        "mark:archive-failed",
        "mark:unarchive-ok",
        "mark:unarchive-failed",
        "mark:update-entity-types-ok",
        "mark:update-entity-types-failed",
        "mark:name-conversation",
        "mark:name-conversation-ok",
        "mark:name-conversation-failed",
        "mark:body-update-failed",
        "mark:requested",
        "mark:submit",
        "mark:create-error",
        "mark:delete-error",
        "bind:body-error",
        "frame:entity-type-added",
        "frame:tag-schema-added",
        "frame:add-entity-type",
        "frame:add-tag-schema",
        "frame:entity-type-add-ok",
        "frame:entity-type-add-failed",
        "frame:tag-schema-add-ok",
        "frame:tag-schema-add-failed",
        "principal:profiled",
        "principal:profile",
        "bind:initiate",
        "bind:update-body",
        "bind:body-updated",
        "bind:body-update-failed",
        "match:search-requested",
        "match:search-results",
        "match:search-failed",
        "match:resources-requested",
        "match:resources-result",
        "match:resources-failed",
        "match:limits-requested",
        "match:limits-result",
        "match:limits-failed",
        "gather:requested",
        "gather:complete",
        "gather:failed",
        "gather:resource-requested",
        "gather:resource-complete",
        "gather:resource-failed",
        "gather:summary-requested",
        "gather:summary-result",
        "gather:summary-failed",
        "gather:referenced-by-requested",
        "gather:referenced-by-result",
        "gather:referenced-by-failed",
        "gather:limits-requested",
        "gather:limits-result",
        "gather:limits-failed",
        "browse:resource-requested",
        "browse:resource-result",
        "browse:resource-failed",
        "browse:resources-requested",
        "browse:resources-result",
        "browse:resources-failed",
        "browse:annotation-requested",
        "browse:annotation-result",
        "browse:annotation-failed",
        "browse:events-requested",
        "browse:events-result",
        "browse:events-failed",
        "browse:annotation-history-requested",
        "browse:annotation-history-result",
        "browse:annotation-history-failed",
        "browse:entity-types-requested",
        "browse:entity-types-result",
        "browse:entity-types-failed",
        "browse:tag-schemas-requested",
        "browse:tag-schemas-result",
        "browse:tag-schemas-failed",
        "browse:engines-requested",
        "browse:engines-result",
        "browse:engines-failed",
        "browse:profiles-requested",
        "browse:profiles-result",
        "browse:profiles-failed",
        "browse:kb-requested",
        "browse:kb-result",
        "browse:kb-failed",
        "browse:directory-requested",
        "browse:directory-result",
        "browse:directory-failed",
        "browse:conversations-requested",
        "browse:conversations-result",
        "browse:conversations-failed",
        "browse:click",
        "browse:resource-open",
        "browse:resource-viewed",
        "browse:entity-type-clicked",
        "panel:toggle",
        "panel:open",
        "panel:close",
        "shell:sidebar-toggle",
        "tabs:close",
        "tabs:reorder",
        "nav:link-clicked",
        "nav:push",
        "nav:external",
        "beckon:hover",
        "beckon:focus",
        "beckon:sparkle",
        "job:assigned",
        "job:cancel-accepted",
        "job:released",
        "job:completed",
        "job:failed",
        "job:cancelled",
        "job:append",
        "job:append-ok",
        "job:append-failed",
        "job:report-progress",
        "job:checkpoint",
        "job:announce",
        "job:status-requested",
        "job:list-requested",
        "job:create",
        "job:ask",
        "job:take",
        "job:claim",
        "job:settle",
        "job:cancel-requested",
        "job:register-workers",
        "job:workers-requested",
        "job:status-result",
        "job:status-failed",
        "job:list-result",
        "job:list-failed",
        "job:created",
        "job:create-failed",
        "job:ask-ok",
        "job:ask-failed",
        "job:take-ok",
        "job:take-failed",
        "job:claimed",
        "job:claim-failed",
        "job:settle-ok",
        "job:settle-failed",
        "job:cancel-ok",
        "job:cancel-failed",
        "job:register-workers-ok",
        "job:register-workers-failed",
        "job:workers-result",
        "job:workers-failed",
        "conversation:run-started",
        "conversation:tools-called",
        "conversation:tool-returned",
        "conversation:run-ended",
        "conversation:start-run",
        "conversation:start-run-ok",
        "conversation:start-run-failed",
        "conversation:call-tools",
        "conversation:call-tools-ok",
        "conversation:call-tools-failed",
        "conversation:return-tool",
        "conversation:return-tool-ok",
        "conversation:return-tool-failed",
        "conversation:end-run",
        "conversation:end-run-ok",
        "conversation:end-run-failed",
        "weave:applied",
        "smelt:settled",
        "weave:rebuild",
        "weave:rebuild-ok",
        "weave:rebuild-failed",
        "settings:theme-changed",
        "settings:line-numbers-toggled",
        "settings:locale-changed",
        "settings:hover-delay-changed",
        "bus:resume-gap",
        "session:joined",
        "session:left",
    ],
    Field(
        description="A channel of the bus, by its name: each of definitions/tables/bus/registry.ml's channels, in its order. Which a channel is decides what it carries."
    ),
]


class ClaimOptions(WireModel, frozen=True, extra="forbid"):
    """
    How long a worker's claims wait for what they wait on. A wait left out is definitions/tables/client/timing.ml's of the same name.
    """

    job_claim_timeout_ms: Annotated[
        int | None,
        Field(
            alias="jobClaimTimeoutMs",
            description="How long it waits for the dispatcher's answer to a claim, a registration or an end, in milliseconds.",
        ),
    ] = None
    held_job_stall_ms: Annotated[
        int | None,
        Field(alias="heldJobStallMs", description="How long a held job may show no activity before it is called stalled, in milliseconds."),
    ] = None
    held_job_stall_check_ms: Annotated[
        int | None,
        Field(alias="heldJobStallCheckMs", description="How often it looks at how long a held job has shown no activity, in milliseconds."),
    ] = None
    mark_commit_timeout_ms: Annotated[
        int | None,
        Field(
            alias="markCommitTimeoutMs",
            description="How long it waits for the record to acknowledge a commit of annotations before it sends the batch again, in milliseconds. A commit has twice this in all.",
        ),
    ] = None
    mark_commit_again_ms: Annotated[
        int | None,
        Field(
            alias="markCommitAgainMs",
            description="How long it waits before it sends a batch of annotations again, after a sending that failed otherwise than for want of time, in milliseconds.",
        ),
    ] = None


class ClaimRefusal(WireModel, frozen=True, extra="forbid"):
    """
    A claim refused for a reason other than that nothing is pending, which is no fault: what a worker's claims say on `refused` (contract/WORKER-CONTRACT.md § Claiming). A `bus.not-registered` is none of these either: the client registers its workers again, and claims again.
    """

    code: Annotated[
        BusRequestErrorCode | None,
        Field(
            description="The bus code the reply was read as, or null when the refusal was the worker's own: a reply its schema does not allow. Never a code the reply did not state, and never `bus.none-pending`."
        ),
    ]
    message: Annotated[str, Field(description="What the refusal said.")]


type ConnectionState = Annotated[
    Literal["initial", "connecting", "open", "reconnecting", "degraded", "unauthenticated", "closed"],
    Field(
        description="Where a client's stream is: one of the states of definitions/tables/client/connection_states.ml, which says what each means and where it moves."
    ),
]


class ClientConnectionStatesStatesItem(WireModel, frozen=True, extra="forbid"):
    state: ConnectionState
    meaning: Annotated[str, Field(description="What the state is, in prose.")]
    moves: Annotated[
        list[ConnectionState], Field(description="The states it can move to, in ConnectionState's order; none for a terminal state.")
    ]


class ClientConnectionStates(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/client/connection_states.ml: where a client's stream can be, and where it can move from each.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    states: Annotated[
        list[ClientConnectionStatesStatesItem],
        Field(description="Each state, in ConnectionState's order, what it means, and the states it can move to."),
    ]


class ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter(WireModel, frozen=True, extra="forbid"):
    type_parameter: Annotated[
        str,
        Field(
            alias="typeParameter",
            description="A type parameter of the state unit the member is of, by its name: what it is, the unit's maker says.",
        ),
    ]


class ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember(WireModel, frozen=True, extra="forbid"):
    member: Annotated[
        str,
        Field(
            description="A member beside the function, whose value is of an enum: the schema is what the function's `takes` names for it."
        ),
    ]


class ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter(WireModel, frozen=True, extra="forbid"):
    parameter: Annotated[
        str,
        Field(
            description="Another parameter of the function, whose value names a channel or an operation of definitions/tables/bus/registry.ml: the schema is what the registry states the channel, or the operation's request or result, carries."
        ),
    ]


type ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn = Annotated[
    Literal["takes", "channels", "request", "result"],
    Field(
        description="The table that names the schema: `takes`, the member's own, by each of the enum's values in its order; `channels`, what definitions/tables/bus/registry.ml states a channel carries; `request` and `result`, what it states an operation's request or its result carries."
    ),
]


class ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided(WireModel, frozen=True, extra="forbid"):
    """
    What a value decides: the schema a table names for it.
    """

    by: Annotated[
        ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember
        | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter,
        Field(description="What decides it."),
    ]
    in_: Annotated[ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedIn, Field(alias="in")]


class ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided(WireModel, frozen=True, extra="forbid"):
    decided: ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecided


class ClientOptionDefaultsDefaultsItemSchemaReference(WireModel, frozen=True, extra="forbid"):
    ref: Annotated[
        str,
        Field(
            alias="$ref",
            description="The $id of a component, a member within one, or a client type of definitions/schemas/client/types: an object is always one of these, so that it is named.",
        ),
    ]
    type_arguments: Annotated[
        dict[
            str,
            ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter
            | ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided,
        ]
        | None,
        Field(
            alias="typeArguments",
            description="What each of the client type's type parameters is here, by its name: a type parameter of the unit it is given in, or a schema a value decides; one for each the client type's x-xynolog-typeParameters states, and only where it states any.",
        ),
    ] = None


type ClientOptionDefaultsDefaultsItemSchemaDateTimeType = Annotated[
    Literal["integer", "string", "boolean"], Field(description="The value's type, where no component states one.")
]

type ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat = Annotated[
    Literal["date-time"], Field(description="The string's format, where it has one: `date-time` is an RFC 3339 time.")
]


class ClientOptionDefaultsDefaultsItemSchemaDateTime(WireModel, frozen=True, extra="forbid"):
    type: ClientOptionDefaultsDefaultsItemSchemaDateTimeType
    minimum: Annotated[int | None, Field(description="The least an integer may be.")] = None
    maximum: Annotated[int | None, Field(description="The most an integer may be.")] = None
    format: ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat | None = None
    description: Annotated[str, Field(description="What the value is.")]


class ClientOptionDefaultsDefaultsItemSchemaTypeParameter(WireModel, frozen=True, extra="forbid"):
    type_parameter: Annotated[
        str,
        Field(
            alias="typeParameter",
            description="A type parameter of the state unit the member is of, by its name: what it is, the unit's maker says.",
        ),
    ]


class ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember(WireModel, frozen=True, extra="forbid"):
    member: Annotated[
        str,
        Field(
            description="A member beside the function, whose value is of an enum: the schema is what the function's `takes` names for it."
        ),
    ]


class ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter(WireModel, frozen=True, extra="forbid"):
    parameter: Annotated[
        str,
        Field(
            description="Another parameter of the function, whose value names a channel or an operation of definitions/tables/bus/registry.ml: the schema is what the registry states the channel, or the operation's request or result, carries."
        ),
    ]


type ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn = Annotated[
    Literal["takes", "channels", "request", "result"],
    Field(
        description="The table that names the schema: `takes`, the member's own, by each of the enum's values in its order; `channels`, what definitions/tables/bus/registry.ml states a channel carries; `request` and `result`, what it states an operation's request or its result carries."
    ),
]


class ClientOptionDefaultsDefaultsItemSchemaDecidedDecided(WireModel, frozen=True, extra="forbid"):
    """
    What a value decides: the schema a table names for it.
    """

    by: Annotated[
        ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember | ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter,
        Field(description="What decides it."),
    ]
    in_: Annotated[ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn, Field(alias="in")]


class ClientOptionDefaultsDefaultsItemSchemaDecided(WireModel, frozen=True, extra="forbid"):
    decided: ClientOptionDefaultsDefaultsItemSchemaDecidedDecided


class ClientOptionDefaultsDefaultsItem(WireModel, frozen=True, extra="forbid"):
    method: Annotated[
        str,
        Field(
            description="What takes the option, as definitions/tables/client/surface.ml names it: a namespace's method, or a module's function, the two joined by a dot."
        ),
    ]
    parameter: Annotated[str, Field(description="The parameter it is, or the parameter whose member it is.")]
    option: Annotated[
        str | None,
        Field(description="The member of the parameter it is, where the parameter is an object of options. Absent: the parameter itself."),
    ] = None
    value: JsonValue
    schema_: Annotated[
        ClientOptionDefaultsDefaultsItemSchemaReference
        | ClientOptionDefaultsDefaultsItemSchemaDateTime
        | ClientOptionDefaultsDefaultsItemSchemaTypeParameter
        | ClientOptionDefaultsDefaultsItemSchemaDecided
        | None,
        Field(alias="schema", description="What the parameter is. Left out where it is the SDK's own: its error, which no schema states."),
    ] = None
    sends: Annotated[
        str | None,
        Field(
            description="Where in the request the method sends it, as a JSON Pointer into a case's `sends`. Absent: the option is not sent, and only changes what the client does."
        ),
    ] = None
    docs: Annotated[str, Field(description="What the option is, in prose.")]


class ClientOptionDefaults(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/client/option_defaults.ml: what a public option of a Xynolog client is when its caller leaves it out, where the client, not the service, decides.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    defaults: Annotated[list[ClientOptionDefaultsDefaultsItem], Field(description="Each default, once.")]


type ClientRefreshQueriesItemAsksPer = Annotated[
    Literal["resource", "annotation", "filters", "resource-filters", "conversation", "conversation-run"],
    Field(description="What one is kept per; absent, the knowledge base has one."),
]


class ClientRefreshQueriesItemAsksValue(WireModel, frozen=True, extra="forbid"):
    """
    A reference to the schema of its value.
    """

    ref: Annotated[
        str,
        Field(alias="$ref", description="The $id of the schema of what its cache holds for a key: a component, or a member within one."),
    ]


class ClientRefreshQueriesItemAsks(WireModel, frozen=True, extra="forbid"):
    """
    A live query that asks an operation of the registry, by its request's channel.
    """

    name: Annotated[str, Field(description="A query, by its name.")]
    per: ClientRefreshQueriesItemAsksPer | None = None
    asks: Annotated[str, Field(description="The channel's name.")]
    persisted: Annotated[Literal[True] | None, Field(description="Its answers are kept across a client's lives.")] = None
    value: ClientRefreshQueriesItemAsksValue
    docs: Annotated[str, Field(description="What it is, in prose.")]


type ClientRefreshQueriesItemReadsPer = Annotated[
    Literal["resource", "annotation", "filters", "resource-filters", "conversation", "conversation-run"],
    Field(description="What one is kept per; absent, the knowledge base has one."),
]


class ClientRefreshQueriesItemReadsValue(WireModel, frozen=True, extra="forbid"):
    """
    A reference to the schema of its value.
    """

    ref: Annotated[
        str,
        Field(alias="$ref", description="The $id of the schema of what its cache holds for a key: a component, or a member within one."),
    ]


class ClientRefreshQueriesItemReads(WireModel, frozen=True, extra="forbid"):
    """
    A live query that reads a GET of the gateway's API.
    """

    name: Annotated[str, Field(description="A query, by its name.")]
    per: ClientRefreshQueriesItemReadsPer | None = None
    reads: Annotated[str, Field(description="The GET of the gateway's API it reads.")]
    persisted: Annotated[Literal[True] | None, Field(description="Its answers are kept across a client's lives.")] = None
    value: ClientRefreshQueriesItemReadsValue
    docs: Annotated[str, Field(description="What it is, in prose.")]


type ClientRefreshQueriesItem = ClientRefreshQueriesItemAsks | ClientRefreshQueriesItemReads

type ClientRefreshRefreshItemOnWhen = Annotated[
    Literal["enriched", "unenriched"], Field(description="Which of a channel's two ways of event the row is for.")
]

type ClientRefreshRefreshItemOnReach = Annotated[
    Literal["subject", "held"], Field(description="Which keys the row reaches: the event's subject, or every key held.")
]


class ClientRefreshRefreshItemOnNames(WireModel, frozen=True, extra="forbid"):
    """
    Where in the event a subject row finds what it names.
    """

    resource: Annotated[
        str | None,
        Field(description="A way into the event's payload: the names of the members it passes through and of its own, joined by dots."),
    ] = None
    annotation: Annotated[
        str | None,
        Field(description="A way into the event's payload: the names of the members it passes through and of its own, joined by dots."),
    ] = None
    conversation: Annotated[
        str | None,
        Field(description="A way into the event's payload: the names of the members it passes through and of its own, joined by dots."),
    ] = None
    run: Annotated[
        str | None,
        Field(description="A way into the event's payload: the names of the members it passes through and of its own, joined by dots."),
    ] = None


class ClientRefreshRefreshItemOn(WireModel, frozen=True, extra="forbid"):
    """
    A row for a channel's events.
    """

    on: Annotated[str, Field(description="The channel's name.")]
    when: ClientRefreshRefreshItemOnWhen | None = None
    reach: ClientRefreshRefreshItemOnReach | None = None
    names: ClientRefreshRefreshItemOnNames | None = None
    carries: Annotated[
        str | None,
        Field(description="A way into the event's payload: the names of the members it passes through and of its own, joined by dots."),
    ] = None
    refetches: Annotated[list[str] | None, Field(description="The queries asked again.")] = None
    writes: Annotated[list[str] | None, Field(description="The queries whose new value the event carries.")] = None
    removes: Annotated[list[str] | None, Field(description="The queries whose entity the event says is gone.")] = None
    docs: Annotated[str, Field(description="What it is, in prose.")]


type ClientRefreshRefreshItemStreamStream = Annotated[
    Literal["reopened", "unreadable"],
    Field(description="`reopened`, the stream open again after a drop; or `unreadable`, an event that cannot be read."),
]


class ClientRefreshRefreshItemStream(WireModel, frozen=True, extra="forbid"):
    """
    A row for what befalls the stream itself.
    """

    stream: ClientRefreshRefreshItemStreamStream
    reach: Annotated[
        ClientRefreshRefreshItemOnReach | None, Field(description="Which keys the row reaches: the event's subject, or every key held.")
    ] = None
    refetches: Annotated[list[str] | None, Field(description="The queries asked again.")] = None
    docs: Annotated[str, Field(description="What it is, in prose.")]


type ClientRefreshRefreshItem = ClientRefreshRefreshItemOn | ClientRefreshRefreshItemStream


class ClientRefresh(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/client/refresh.ml: what a Xynolog client asks again for, and when.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    queries: Annotated[list[ClientRefreshQueriesItem], Field(description="The live queries.")]
    refresh: Annotated[list[ClientRefreshRefreshItem], Field(description="A row per trigger.")]


type ClientSecretFormGrantType = Annotated[
    Literal["client_credentials"], Field(description="The grant, definitions/tables/session/client_assertion_cases.ml's grantType.")
]


class ClientSecretForm(WireModel, frozen=True):
    """
    The form a service account that holds a client secret posts to its issuer's token endpoint for a client-credentials grant: its client id and secret in the body (RFC 6749 §2.3.1). An account that holds a key proves itself by the client assertion of definitions/tables/session/client_assertion_cases.ml instead.
    """

    grant_type: ClientSecretFormGrantType
    client_id: Annotated[str, Field(description="The account's client id.")]
    client_secret: Annotated[str, Field(description="The account's client secret.")]


class ClientTestingFaultActionsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The fault's type's name.")]
    kind: Annotated[str, Field(description="The word that names the fault in a request log.")]
    docs: Annotated[str, Field(description="What it is, in prose.")]
    holds: Annotated[list[str], Field(description="The whole numbers the fault carries, by name.")]


class ClientTestingDelayMs(WireModel, frozen=True, extra="forbid"):
    docs: Annotated[str, Field(description="What it is, in prose.")]
    minimum: Annotated[int, Field(description="The fewest milliseconds a drawn delay is.")]
    maximum: Annotated[int, Field(description="The most milliseconds a drawn delay is.")]


class ClientTestingScheduleLength(WireModel, frozen=True, extra="forbid"):
    docs: Annotated[str, Field(description="What it is, in prose.")]
    minimum: Annotated[int, Field(description="The fewest faults a drawn schedule is of.")]
    maximum: Annotated[int, Field(description="The most faults a drawn schedule is of.")]


class ClientTestingSlack(WireModel, frozen=True, extra="forbid"):
    docs: Annotated[str, Field(description="What it is, in prose.")]
    times: Annotated[int, Field(description="How many times its reckoned bound a case is given.")]


class ClientTestingDeliveryOps(WireModel, frozen=True, extra="forbid"):
    docs: Annotated[str, Field(description="What it is, in prose.")]
    ops: Annotated[list[str], Field(description="The steps an interleaving is of.")]


class ClientTestingRecordsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The record's type's name.")]
    docs: Annotated[str, Field(description="What it is, in prose.")]
    members: Annotated[list[str], Field(description="The record's members, named as definitions/tables/client/surface.ml names members.")]


class ClientTesting(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/client/testing.ml: the testing kit every SDK ships.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    fault_actions: Annotated[
        list[ClientTestingFaultActionsItem], Field(alias="faultActions", description="What a faulty transport does to a request.")
    ]
    delay_ms: Annotated[ClientTestingDelayMs, Field(alias="delayMs")]
    schedule_length: Annotated[ClientTestingScheduleLength, Field(alias="scheduleLength")]
    slack: ClientTestingSlack
    delivery_ops: Annotated[ClientTestingDeliveryOps, Field(alias="deliveryOps")]
    records: Annotated[list[ClientTestingRecordsItem], Field(description="The kit's records.")]


class CloneResourceWithTokenResponse(WireModel, frozen=True):
    token: Annotated[str, Field(description="Generated clone token")]
    expires_at: Annotated[str, Field(alias="expiresAt", description="ISO 8601 timestamp when token expires")]
    resource: ResourceDescriptor


class CodespaceRoot(WireModel, frozen=True, extra="forbid"):
    """
    A codespace root: a codespace stack recorded on this machine.
    """

    placement: Annotated[
        Literal["codespace"], Field(description="Its stack runs in a GitHub codespace whose knowledge base is forwarded here.")
    ]
    repo: Annotated[
        str, Field(description="owner/name GitHub slug — present for codespace placements, where the repo is the stack's identity")
    ]
    codespace: Annotated[str, Field(description="The codespace's name.")]
    registered: Annotated[bool, Field(description="Whether the registry (roots.json) records it.")]
    did: Annotated[
        KbDid | None,
        Field(
            description='The KB\'s did:web identifier, from its committed project file — "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no domain has no identity to publish, and the launcher refuses to start it rather than inventing or defaulting one. NOT unique on a machine: a did names the knowledge base, not a running copy of it, so a local clone and a codespace of the same repo legitimately share one and both are listed. host:port is the unique field (at most one entry per address), so consumers look up by ADDRESS and use the did to VERIFY that the copy they reached is the KB they meant — an address alone cannot say which KB is which, and an identity alone cannot say which copy.'
        ),
    ] = None
    site_name: Annotated[
        str | None, Field(alias="siteName", description="Human-readable site name from the KB's project file (site.siteName), for display")
    ] = None
    codespace_state: Annotated[
        str | None,
        Field(alias="codespaceState", description="GitHub's word for the codespace's state (Available, Shutdown), when gh answered."),
    ] = None
    forward_port: Annotated[
        int | None,
        Field(alias="forwardPort", description="The port on this machine its knowledge base is forwarded to, when one is recorded."),
    ] = None
    forwarded: Annotated[bool | None, Field(description="Whether the recorded forward is alive.")] = None
    reachable: Annotated[bool | None, Field(description="Whether its knowledge base answers through the forward.")] = None


type CommentingJobParamsTone = Annotated[
    Literal["scholarly", "explanatory", "conversational", "technical"], Field(description="The voice the comments are written in.")
]


class CommentingJobParams(WireModel, frozen=True, extra="forbid"):
    """
    What a commenting job takes: passages of the resource are marked, each with a comment on it.
    """

    motivation: Literal["commenting"]
    instructions: Annotated[str | None, Field(description="What to look for, in the caller's words. Added to the prompt.")] = None
    tone: CommentingJobParamsTone | None = None
    density: Annotated[float | None, Field(description="How many annotations to aim for per 2000 words of the resource.")] = None
    language: Annotated[str | None, Field(description="The language the annotations' own text is written in. BCP 47.")] = None
    source_language: Annotated[
        str | None, Field(alias="sourceLanguage", description="The language of the resource being read. BCP 47.")
    ] = None


class MarkJobDone(WireModel, frozen=True, extra="forbid"):
    """
    What a `mark` job reports when it has done its work, whatever its motivation. How many annotations were made is no part of it: the record says that.
    """

    found: Annotated[int, Field(description="How many annotations were proposed, before any was checked against the text.")]
    errors: Annotated[int | None, Field(description="How many of the proposed could not be anchored in the text. Absent means none.")] = (
        None
    )
    by_category: Annotated[
        dict[str, int] | None,
        Field(alias="byCategory", description="The annotations persisted per category. A tagging job's; absent from every other."),
    ] = None
    under_reported_pieces: Annotated[
        int | None,
        Field(
            alias="underReportedPieces",
            description="Total floor-accepted under-reported pieces across the job's units. Absent means none — the per-unit evidence rides the terminal progress frame's completedItems; this keeps the result self-describing without the progress stream.",
        ),
    ] = None
    unchecked_pieces: Annotated[
        int | None,
        Field(
            alias="uncheckedPieces",
            description="Pieces whose yield was to be checked against a count and was not: the count failed, was cut off, or answered no count. What they found was kept unchecked. Absent means none: every piece that was to be checked was. A job whose provider checks no yield has none.",
        ),
    ] = None


class YieldJobDone(WireModel, frozen=True, extra="forbid"):
    """
    What a `yield` job that yields a resource reports when it has made it. Which resource that is, is no part of it: the record says that.
    """

    truncated: Annotated[
        bool,
        Field(
            description="True when the work stopped at its length limit: the resource is cut off, not complete. Required, because whoever made it always knows: software that a model wrote it for, by the provider's stopReason ('max_tokens' → true)."
        ),
    ]
    citations: Annotated[
        int,
        Field(
            description="The citations made: the annotations committed on the generated resource, each linking a claim to what it cites. 0 when the job did not ask for `cite`."
        ),
    ]
    citations_dropped: Annotated[
        int,
        Field(
            alias="citationsDropped",
            description="The citations written in the document uploaded that were not made, whatever the reason: a source the context did not show, a claim that could not be placed in the document, or a source the claim had named already. 0 when the job did not ask for `cite`.",
        ),
    ]


type JobDeclinedReason = Annotated[
    Literal["no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken", "empty"],
    Field(
        description="Why the resource could not be read. A CODE, not a sentence: the client owns the wording, so a browser renders it in the user's language and the CLI renders English terminal copy from the same value. A prose `message` composed server-side would be English everywhere."
    ),
]


class JobDeclined(WireModel, frozen=True, extra="forbid"):
    """
    Result of a job that completed without doing its work because the resource could not be read. Distinct from a failure: nothing went wrong, there was simply no text to work with — an encrypted or damaged PDF, a scan whose text could not be recognized, or a document that yielded nothing. A job that was to add a resource's anchored text completes so when there is none to add, and the decline is added in its place. The reasons are the extraction vocabulary the Smelter reports on `smelt:settled`, MINUS `no-extractor`: a media type that can never yield text (a zip, an image) is a bad request rather than a decline, so a worker asked to detect over one throws and the job fails. Everything here is a resource-specific outcome — the same media type would have succeeded on a different document.
    """

    declined: Annotated[
        Literal[True],
        Field(description="Always true. It is what tells a decline from the result of a job that did its work, which never carries it."),
    ]
    reason: JobDeclinedReason
    content_checksum: Annotated[
        str | None,
        Field(
            alias="contentChecksum",
            description="The content this is about, on a job that was to add a resource's anchored text: the checksum of the bytes the job read, or, where it read none, of the display's by the record. Absent where the record has none to name, since the resource has no display or its file holds bytes the record does not say it has; and on any other job.",
        ),
    ] = None


type JobResult = Annotated[
    MarkJobDone | YieldJobDone | AnchoredTextJobDone | JobDeclined,
    Field(
        description="What the holder of a job says of it once it is done: a `mark` job's counts, how a `yield` job's resource was written or what became of the anchored text it was to add, or a decline from any. A result has no discriminant of its own: the job says which it is, and the four share no member, so each is told from the others by what it alone carries. What was made is no part of it: the record says that (JobMade)."
    ),
]


class JobCompletedPayload(WireModel, frozen=True):
    """
    Payload for job:completed: its holder said that the job is done.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    job_type: Annotated[JobType, Field(alias="jobType")]
    yields: Annotated[JobYield | None, Field(description="What the job yields. On a `yield` job, and on no other.")] = None
    annotation_id: Annotated[
        AnnotationId | None,
        Field(
            alias="annotationId",
            description="The annotation the job is about: that of a `yield` job whose context is focused on one. Absent for any other.",
        ),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What whoever sent the request this event records did that with, each thing by its name: their own word, which nothing checks. It stands here because the event's own `userId` is the dispatcher's. Absent when they said nothing."
        ),
    ] = None
    attempt: Annotated[JobAttempt, Field(description="The attempt that is over.")]
    holder: Annotated[UserId, Field(description="The DID of whoever did the job.")]
    made: Annotated[
        JobMade | None,
        Field(
            description="What was made for the job by then. The Archivist fills it in from the record, whatever the command said. Absent when a job that makes a resource or a text made none."
        ),
    ] = None
    result: Annotated[JobResult | None, Field(description="The holder's own account of the work, when they gave one.")] = None


class CompletedJobAppend(WireModel, frozen=True, extra="forbid"):
    """
    A `job:completed` to append.
    """

    type: Literal["job:completed"]
    payload: JobCompletedPayload


class CompletedJobSettleCommand(WireModel, frozen=True, extra="forbid"):
    """
    Its holder says that a job is done.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    job_id: Annotated[JobId, Field(alias="jobId")]
    attempt: Annotated[JobAttempt, Field(description="The sender's attempt, which this ends.")]
    outcome: Literal["completed"]
    result: Annotated[
        JobResult | None,
        Field(
            description="What the holder has to say of the work. A program states it, and a person need not. One of another kind of job than this one is refused. What was made is no part of it: the record says that."
        ),
    ] = None


class ConformanceBusFetch(WireModel, frozen=True, extra="forbid"):
    """
    A request on the bus a live case expects the client to make, on this channel; `as` names its correlation id, for the backend to answer.
    """

    fetch: Annotated[str, Field(description="The request's channel, a request of definitions/tables/bus/registry.ml.")]
    payload: JsonValue | None = None
    as_: Annotated[str, Field(alias="as", description="The request's correlation id, for the backend's answer.")]


type GatewayConfigSignalType = Literal["in-process", "nats"]

type ConformanceCaseTier = Annotated[
    Literal["fleet", "parity"],
    Field(
        description="A live case's tier: `fleet`, what every SDK with a live layer does, or `parity`, what one that implements all of CACHE-SEMANTICS does."
    ),
]

type ConformanceCaseTelemetry = Annotated[
    Literal["recorded", "dropped"],
    Field(
        description="Run the client exporting to an OTLP receiver, with an OpenTelemetry tracer installed. `recorded`: its sampler records every span, and once the client has exited what it exported is held to definitions/tables/sdk_telemetry/telemetry.ml; a worker case also holds the worker to a trace of its own for each job it ran (conformance/worker/README.md). `dropped`: its sampler drops every span (OTEL_TRACES_SAMPLER `always_off`), and once the client has exited it has exported the table's metrics and no span. Absent, the client runs with no tracer installed and exports nothing."
    ),
]


class ConformanceStepLet(WireModel, frozen=True, extra="forbid"):
    """
    Name values for later steps.
    """

    let: Annotated[dict[str, JsonValue], Field(description="Each name, and the value it takes.")]


class ConformanceStepDriver(WireModel, frozen=True, extra="forbid"):
    """
    Ask the driver for an operation. It must succeed, with `returns` when given, or fail with `fails`. With `as`, the step does not wait: a later `settles` step does.
    """

    driver: Annotated[str, Field(description='The operation (conformance/sdk/README.md, "Operations").')]
    with_: Annotated[dict[str, JsonValue] | None, Field(alias="with", description="The operation's arguments.")] = None
    returns: JsonValue | None = None
    fails: JsonValue | None = None
    as_: Annotated[str | None, Field(alias="as", description="The operation's name, for the `settles` or `abandon` step that ends it.")] = (
        None
    )


class ConformanceStepAbandon(WireModel, frozen=True, extra="forbid"):
    """
    Abandon an operation started with `as`, as its caller would.
    """

    abandon: Annotated[str, Field(description="The operation.")]


class ConformanceStepSettles(WireModel, frozen=True, extra="forbid"):
    """
    An operation started with `as` settles: it succeeded, with `returns` when given; or failed with `fails`; or, `abandoned`, it ended because the case abandoned it and reported nothing.
    """

    settles: Annotated[str, Field(description="The operation.")]
    returns: JsonValue | None = None
    fails: JsonValue | None = None
    abandoned: Annotated[Literal[True] | None, Field(description="It ended because the case abandoned it.")] = None


type ConformanceStepWireAt = Annotated[
    Literal["arrival", "answer", "live"],
    Field(description="When it is read: on arrival, once answered (the default), or once its stream has caught up."),
]


class ConformanceStepWire(WireModel, frozen=True, extra="forbid"):
    """
    The next request the client put on the wire is this operation, with each field given.
    """

    wire: Annotated[str, Field(description="The operation of the gateway's API, by its method and path.")]
    at: ConformanceStepWireAt | None = None
    status: Annotated[HttpStatus | None, Field(description="The status it was answered with.")] = None
    params: JsonValue | None = None
    body: JsonValue | None = None
    token: JsonValue | None = None
    headers: Annotated[
        dict[str, JsonValue] | None,
        Field(description="The request's headers named here, each as a pattern; headers not named are not compared."),
    ] = None
    answer: JsonValue | None = None
    as_: Annotated[str | None, Field(alias="as", description="The request's name, for a later step.")] = None
    follows: Annotated[str | None, Field(description="A request named earlier, which was answered before this one arrived.")] = None
    waited: Annotated[str | None, Field(description="A request named earlier, answered with a Retry-After, which this one waited out.")] = (
        None
    )


class ConformanceStepCarried(WireModel, frozen=True, extra="forbid"):
    """
    The stream a wire step named has carried this frame to the client.
    """

    carried: Annotated[str, Field(description="The stream.")]
    is_: Annotated[JsonValue, Field(alias="is")]


class ConformanceStepClosed(WireModel, frozen=True, extra="forbid"):
    """
    The request a `wire` step named has ended with no answer reaching the client: the client closed it, or the proxy kept the gateway's answer from it (`answer-lost`).
    """

    closed: Annotated[str, Field(description="The request.")]


class ConformanceStepProgress(WireModel, frozen=True, extra="forbid"):
    """
    An upload started with `as`, and not yet settled, has reported all of it sent: every report states the same total, none states less than the one before, and the last states the total.
    """

    progress: Annotated[str, Field(description="The upload.")]


class ConformanceStepState(WireModel, frozen=True, extra="forbid"):
    """
    The transport comes to report this state.
    """

    state: Annotated[ConnectionState, Field(description="The state.")]


class ConformanceStepStays(WireModel, frozen=True, extra="forbid"):
    """
    The transport is in this state and has reported no other since the case last read its state.
    """

    stays: Annotated[ConnectionState, Field(description="The state.")]


class ConformanceStepFrame(WireModel, frozen=True, extra="forbid"):
    """
    The next frame the client delivers on this channel is this one.
    """

    frame: Annotated[str, Field(description="The channel.")]
    is_: Annotated[JsonValue, Field(alias="is")]


class ConformanceStepFrames(WireModel, frozen=True, extra="forbid"):
    """
    The client delivers this many more frames on this channel. What they are is held, as every frame is, to what the gateway sent.
    """

    frames: Annotated[str, Field(description="The channel.")]
    count: Annotated[int, Field(description="How many more.")]


class ConformanceStepError(WireModel, frozen=True, extra="forbid"):
    """
    The next failure on the client's error stream is this one.
    """

    error: JsonValue


type ConformanceStepBackendBackend = Annotated[
    Literal[
        "listen",
        "emit",
        "record",
        "content",
        "description",
        "annotations",
        "representation",
        "conversation",
        "conversation-run",
        "uploaded",
        "added",
        "address-opened",
        "refuse",
        "unanswered",
        "answer-lost",
        "hold",
        "release",
        "rechunk",
        "carry",
        "cut",
        "down",
        "up",
        "archivist",
    ],
    Field(description="The directive."),
]

type ConformanceStepBackendTurnedAwayRefused = Annotated[
    Literal["refused"], Field(description="A client refuses the payload: it reads none of it.")
]


class ConformanceStepBackendTurnedAwayObject(WireModel, frozen=True, extra="forbid"):
    read_without: Annotated[
        list[str],
        Field(
            alias="readWithout",
            description="The members a client reads the payload without, each named by the names of the members it is within and its own joined by dots: what it holds there is no value it recognizes, which a reader leaves out.",
        ),
    ]


class ConformanceStepBackend(WireModel, frozen=True, extra="forbid"):
    """
    The backend does something (conformance/sdk/README.md, "Backend directives").
    """

    backend: ConformanceStepBackendBackend
    with_: Annotated[dict[str, JsonValue] | None, Field(alias="with", description="The directive's arguments.")] = None
    turned_away: Annotated[
        ConformanceStepBackendTurnedAwayRefused | ConformanceStepBackendTurnedAwayObject | None,
        Field(
            alias="turnedAway",
            description='On an `emit` alone: its payload is one a client turns away, and how (conformance/sdk/README.md, "Backend directives"). Every corpus walk reads it, and reads every other payload whole.',
        ),
    ] = None


class ConformanceStepQuiet(WireModel, frozen=True, extra="forbid"):
    """
    The client puts nothing more on the wire for this many milliseconds.
    """

    quiet: Annotated[int, Field(description="How long, in milliseconds.")]


class ConformanceStepObserveObserve(WireModel, frozen=True, extra="forbid"):
    """
    The live query.
    """

    query: Annotated[str, Field(description="The live query, by its name in definitions/tables/client/refresh.ml.")]
    resource: JsonValue | None = None
    annotation: JsonValue | None = None
    conversation: JsonValue | None = None
    run: JsonValue | None = None
    search: JsonValue | None = None
    filters: JsonValue | None = None


class ConformanceStepObserve(WireModel, frozen=True, extra="forbid"):
    """
    Live: an observer, named by `as`, begins observing a live query.
    """

    observe: ConformanceStepObserveObserve
    as_: Annotated[str, Field(alias="as", description="The observer.")]


class ConformanceStepLeave(WireModel, frozen=True, extra="forbid"):
    """
    Live: the observer stops observing.
    """

    leave: Annotated[str, Field(description="The observer.")]


class ConformanceStepReaches(WireModel, frozen=True, extra="forbid"):
    """
    Live: the observer comes to hold this state.
    """

    reaches: Annotated[str, Field(description="The observer.")]
    state: JsonValue


class ConformanceStepHolds(WireModel, frozen=True, extra="forbid"):
    """
    Live: the state the observer holds now is this one.
    """

    holds: Annotated[str, Field(description="The observer.")]
    state: JsonValue


class ConformanceStepCompletes(WireModel, frozen=True, extra="forbid"):
    """
    Live: the observer's live query completes.
    """

    completes: Annotated[str, Field(description="The observer.")]


class ConformanceHttpFetch(WireModel, frozen=True, extra="forbid"):
    """
    A read over HTTP a live case expects the client to make: an operation of the gateway's API by its method and path, with the values its path and its query carry. The stand-in Archivist answers it from what the case seeded.
    """

    fetch: Annotated[str, Field(description="The operation, by its method and path.")]
    params: JsonValue | None = None
    status: Annotated[int | None, Field(description="The status it was answered: 200 where the case does not say.")] = None


type ConformanceStepFetchesFetchesItem = ConformanceBusFetch | ConformanceHttpFetch


class ConformanceStepFetches(WireModel, frozen=True, extra="forbid"):
    """
    Live: the next requests the client makes of a service are these, in whatever order it makes them.
    """

    fetches: Annotated[list[ConformanceStepFetchesFetchesItem], Field(description="The requests.")]


class ConformanceStepScopes(WireModel, frozen=True, extra="forbid"):
    """
    Live: the client's stream comes to name exactly these scopes.
    """

    scopes: Annotated[list[JsonValue], Field(description="The scopes.")]


class ConformanceStepClaimed(WireModel, frozen=True, extra="forbid"):
    """
    A worker case: the next job the worker reports as claimed, as it read the record.
    """

    claimed: JsonValue


class ConformanceStepRefused(WireModel, frozen=True, extra="forbid"):
    """
    A worker case: the next refusal of a claim the worker reports.
    """

    refused: JsonValue


class ConformanceStepSignalled(WireModel, frozen=True, extra="forbid"):
    """
    A worker case: the next held job whose cancellation the worker says was signalled.
    """

    signalled: JsonValue


class ConformanceStepStalled(WireModel, frozen=True, extra="forbid"):
    """
    A worker case: the next held job the worker says has stalled.
    """

    stalled: JsonValue


type ConformanceStep = Annotated[
    ConformanceStepLet
    | ConformanceStepDriver
    | ConformanceStepAbandon
    | ConformanceStepSettles
    | ConformanceStepWire
    | ConformanceStepCarried
    | ConformanceStepClosed
    | ConformanceStepProgress
    | ConformanceStepState
    | ConformanceStepStays
    | ConformanceStepFrame
    | ConformanceStepFrames
    | ConformanceStepError
    | ConformanceStepBackend
    | ConformanceStepQuiet
    | ConformanceStepObserve
    | ConformanceStepLeave
    | ConformanceStepReaches
    | ConformanceStepHolds
    | ConformanceStepCompletes
    | ConformanceBusFetch
    | ConformanceHttpFetch
    | ConformanceStepFetches
    | ConformanceStepScopes
    | ConformanceStepClaimed
    | ConformanceStepRefused
    | ConformanceStepSignalled
    | ConformanceStepStalled,
    Field(
        description='One step of a case of the conformance corpus (definitions/schemas/conformance/conformance_case.ml): each is told apart by the member only it requires. conformance/sdk/README.md, "A case", says what each does.'
    ),
]


class ConformanceCase(WireModel, frozen=True, extra="forbid"):
    """
    One case of the conformance corpus: a scenario every SDK's driver is put through, a JSON file of conformance/sdk/wire, conformance/sdk/live or conformance/worker/cases named by the case. What the client is asked to do, what the backend does around it, and the transcript a conforming client produces. conformance/sdk/README.md explains each step; the compiler holds every case of the corpus to this schema.
    """

    about: Annotated[str, Field(description="What the case holds a client to, in a sentence.")]
    source: Annotated[str, Field(description="Where the protocol or the spec states it.")]
    planes: Annotated[
        list[GatewayConfigSignalType] | None, Field(description="The signal planes the case runs on. Absent, it runs on both.")
    ] = None
    tier: ConformanceCaseTier | None = None
    telemetry: ConformanceCaseTelemetry | None = None
    steps: Annotated[list[ConformanceStep], Field(description="The steps, run in order.")]


class ConformanceDriverLineReady(WireModel, frozen=True, extra="forbid"):
    """
    The driver can take operations.
    """

    ready: Annotated[Literal[True], Field(description="Written once.")]


class ConformanceDriverLineOk(WireModel, frozen=True, extra="forbid"):
    """
    The operation succeeded.
    """

    id: Annotated[int, Field(description="The operation's id.")]
    ok: JsonValue


type FailureClass = Annotated[
    Literal["transient", "deterministic", "withheld"],
    Field(
        description="The class of a job's failure, stated by its holder, where the failure is still typed: at the gateway it is already text, and classing a failure by its text is what this exists to avoid. Each value is a claim. 'transient': nothing about the request was judged (the worker's own bound ran out, the provider said not now), so another attempt may succeed. 'deterministic': the same request cannot succeed on a second attempt. 'withheld': the model's provider had the request and withheld its answer, by a refusal or a content filter, and the same request is withheld again; nothing broke. A 'deterministic' or a 'withheld' failure is not retried, whatever retry budget is left. ABSENT means the failure was not classified, which is not the claim 'transient' makes; it is retried as a transient one is. Only a failure known to be deterministic or withheld is called so: calling a transient failure either one halves reliability, where the reverse costs one wasted attempt."
    ),
]


class ConformanceFailure(WireModel, frozen=True, extra="forbid"):
    """
    A failure as an SDK reports it to the suite (conformance/sdk/README.md, "The driver protocol"): its code, the status when a server stated one, and a job failure's class when it has one; and the SDK's own words for it.
    """

    code: Annotated[str | None, Field(description="The SDK's code for it, from definitions/tables/errors/codes.ml.")] = None
    status: Annotated[HttpStatus | None, Field(description="The HTTP status, when a server stated one.")] = None
    failure_class: Annotated[FailureClass | None, Field(alias="failureClass", description="A job failure's class, when it has one.")] = None
    detail: Annotated[str, Field(description="The SDK's words, for a person; nothing compares it.")]


class ConformanceDriverLineFailed(WireModel, frozen=True, extra="forbid"):
    """
    The SDK failed the operation.
    """

    id: Annotated[int, Field(description="The operation's id.")]
    error: Annotated[ConformanceFailure, Field(description="The failure.")]


class ConformanceDriverLineAbandoned(WireModel, frozen=True, extra="forbid"):
    """
    The suite abandoned the operation, and the SDK reported nothing else.
    """

    id: Annotated[int, Field(description="The operation's id.")]
    abandoned: Annotated[Literal[True], Field(description="It was abandoned.")]


class ConformanceDriverLineUnsupported(WireModel, frozen=True, extra="forbid"):
    """
    The driver has no such operation. It says so at once, before it reads its next operation.
    """

    id: Annotated[int, Field(description="The operation's id.")]
    unsupported: Annotated[Literal[True], Field(description="It has none.")]


class ConformanceDriverLineMisuse(WireModel, frozen=True, extra="forbid"):
    """
    The suite's arguments made no sense: the suite's mistake, never the SDK's.
    """

    id: Annotated[int, Field(description="The operation's id.")]
    misuse: Annotated[str, Field(description="What made no sense.")]


class ConformanceDriverLineState(WireModel, frozen=True, extra="forbid"):
    """
    The transport's connection state changed.
    """

    state: Annotated[
        str,
        Field(
            description="The state it is in now: one a case's `state` step names (definitions/schemas/conformance/conformance_step.ml), or another the case never waits for."
        ),
    ]


class TraceCarrier(WireModel, frozen=True, extra="forbid"):
    """
    A W3C trace context, as a relayed frame's trace field carries it (definitions/tables/bus/registry.ml `trace`) and a held job states it as its `trace`: the trace a frame was sent under, so its reader's work is recorded in the same trace.
    """

    traceparent: Annotated[str, Field(description="W3C `traceparent` (`00-<traceId>-<spanId>-<flags>`).")]
    tracestate: Annotated[str | None, Field(description="W3C `tracestate`, when the trace has one.")] = None


class ConformanceDriverLineFrameFrame(WireModel, frozen=True, extra="forbid"):
    """
    The frame.
    """

    channel: Annotated[str, Field(description="The channel.")]
    payload: JsonValue | None = None
    correlation_id: Annotated[str | None, Field(alias="correlationId", description="The frame's correlation id, when it has one.")] = None
    scope: Annotated[ResourceId | None, Field(description="The frame's scope, when it has one.")] = None
    trace: Annotated[
        TraceCarrier | None,
        Field(
            description="The trace the frame was delivered in (definitions/schemas/client/types/delivered.ml `trace`), when it was delivered in one: absent when its subscriber was handed none."
        ),
    ] = None


class ConformanceDriverLineFrame(WireModel, frozen=True, extra="forbid"):
    """
    A frame was delivered on a channel the driver listens to.
    """

    frame: ConformanceDriverLineFrameFrame


class ConformanceDriverLineErrorStream(WireModel, frozen=True, extra="forbid"):
    """
    The error stream carried a failure.
    """

    error: Annotated[ConformanceFailure, Field(description="The failure.")]


class ConformanceDriverLineProgressProgress(WireModel, frozen=True, extra="forbid"):
    """
    The report.
    """

    upload: Annotated[int, Field(description="The `upload` operation's id.")]
    bytes_uploaded: Annotated[int, Field(alias="bytesUploaded", description="How many bytes it has sent.")]
    total_bytes: Annotated[
        int | None, Field(alias="totalBytes", description="How many it will send. Absent for an upload whose source states no length.")
    ] = None


class ConformanceDriverLineProgress(WireModel, frozen=True, extra="forbid"):
    """
    An upload reported how much of it has been sent.
    """

    progress: ConformanceDriverLineProgressProgress


type ConformanceDriverLineEmissionEmissionStatePendingStatus = Annotated[Literal["pending"], Field(description="Nothing to show yet.")]


class ConformanceDriverLineEmissionEmissionStatePending(WireModel, frozen=True, extra="forbid"):
    status: ConformanceDriverLineEmissionEmissionStatePendingStatus


type ConformanceDriverLineEmissionEmissionStateReadyStatus = Annotated[Literal["ready"], Field(description="A value to show.")]


class ConformanceDriverLineEmissionEmissionStateReady(WireModel, frozen=True, extra="forbid"):
    status: ConformanceDriverLineEmissionEmissionStateReadyStatus
    value: JsonValue


type ConformanceDriverLineEmissionEmissionStateFailedStatus = Annotated[Literal["failed"], Field(description="The query failed.")]


class ConformanceDriverLineEmissionEmissionStateFailed(WireModel, frozen=True, extra="forbid"):
    status: ConformanceDriverLineEmissionEmissionStateFailedStatus
    error: Annotated[ConformanceFailure, Field(description="The failure.")]


class ConformanceDriverLineEmissionEmission(WireModel, frozen=True, extra="forbid"):
    """
    The emission.
    """

    observer: Annotated[str, Field(description="The observer.")]
    state: Annotated[
        ConformanceDriverLineEmissionEmissionStatePending
        | ConformanceDriverLineEmissionEmissionStateReady
        | ConformanceDriverLineEmissionEmissionStateFailed,
        Field(description="The state."),
    ]


class ConformanceDriverLineEmission(WireModel, frozen=True, extra="forbid"):
    """
    The live driver: an observer was given a state.
    """

    emission: ConformanceDriverLineEmissionEmission


class ConformanceDriverLineCompleted(WireModel, frozen=True, extra="forbid"):
    """
    The live driver: the observer's live query completed.
    """

    completed: Annotated[str, Field(description="The observer.")]


class JobParams(WireModel, frozen=True, extra="allow"):
    """
    A job's parameters, as everybody is told them: those of its JobDescription, but for the `context` a job makes a resource from, which its holder alone is given; and what the dispatcher adds. It adds `resourceId`, the resource the job is about: the one the description names, or, for a job that yields a resource, the one its context focuses on. For a `yield` job whose context focuses on an annotation it adds `annotationId`, that annotation's id. For a tagging job it adds `schema`, the tag schema its `schemaId` names, so that whoever holds the job needs no registry. Nothing else the asker sent is changed or removed.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    annotation_id: Annotated[
        AnnotationId | None,
        Field(
            alias="annotationId",
            description="The annotation a `yield` job's context focuses on: the reference the resource is generated for. Absent when the context focuses on a resource, and from every job that has no context.",
        ),
    ] = None
    schema_: Annotated[
        TagSchema | None,
        Field(
            alias="schema",
            description="The tag schema a tagging job's `schemaId` names, as the knowledge base registered it when the job was created. On a tagging job, and on no other.",
        ),
    ] = None


class UnitCursor(WireModel, frozen=True):
    """
    The furthest a single unit got, and what it had counted when it got there. A unit left partway is resumed from its cursor rather than redone. A finished unit keeps its cursor: `next` at the length of the text, `size` the size its last piece was cut at, and its final `found`, `emitted` and `errors`, so that an attempt that skips the unit still counts it. A cursor never says a unit is finished, wherever it stands: `completedUnits` does. A unit is an entity type for a linking job, a category for a tagging job, and the job's own motivation for every other — which is why a unit-grain checkpoint alone is too coarse: those three have exactly one unit, so nothing could be recorded until the whole document was done.

    MERGE IS MONOTONE PER UNIT, not a union. `completedUnits` is a set and converges under concurrent snapshots because a set only grows; a cursor converges only if a stale snapshot can never move it backward.

    IT CARRIES THE UNIT'S RUNNING TALLIES TOO, and they are required. A resumed unit counts only the chunks it actually runs, so without them a retry's terminal record reports the remainder of the document as if it were the whole — measured at a `found` of 19 where the document yielded 25. The position and the tallies are ONE observation of the same committed chunk; splitting them would let a resume take the saving and still report a number nobody can trust.
    """

    next: Annotated[
        int,
        Field(
            description="Unicode code points of the text consumed once the last COMMITTED chunk completed — the resume position, and the length of the text for a unit whose last chunk it was. Deliberately the chunk's `next`, never its `at`: the checkpoint must not lead the log, so it records where a chunk that is already durable ended, not where the in-flight one began. Recording `at` would make a resume re-run the chunk it already paid for."
        ),
    ]
    size: Annotated[
        int,
        Field(
            description="The token size that last committed chunk was cut at — the calibration the attempt paid for over the chunks before it. A resume seeds from this and then takes ONE adaptive step, as if the last outcome were a failure, which it was: the job died. Seeding alone would re-cut the failing piece identically; opening at the default would discard the calibration."
        ),
    ]
    found: Annotated[
        int,
        Field(
            description="Items detection has returned for this unit through the last committed chunk — the numerator a resumed attempt continues from rather than restarting at zero. Counts what was proposed, before dedupe."
        ),
    ]
    emitted: Annotated[
        int,
        Field(
            description="Annotations actually committed for this unit through the last committed chunk, after dedupe. With `found` and `errors` it is what the job's terminal result reports, so a resumed unit seeds all three and its record describes the whole document rather than one attempt's share."
        ),
    ]
    errors: Annotated[
        int,
        Field(
            description="Items detection returned for this unit through the last committed chunk that could not be anchored in the text. Carried with the other two tallies so that a resumed job reports the whole document's, and not only its last attempt's."
        ),
    ]


class HighlightingJobParams(WireModel, frozen=True, extra="forbid"):
    """
    What a highlighting job takes: passages of the resource worth a reader's attention are marked, with no text of the job's own.
    """

    motivation: Literal["highlighting"]
    instructions: Annotated[str | None, Field(description="What to look for, in the caller's words. Added to the prompt.")] = None
    density: Annotated[float | None, Field(description="How many annotations to aim for per 2000 words of the resource.")] = None
    source_language: Annotated[
        str | None, Field(alias="sourceLanguage", description="The language of the resource being read. BCP 47.")
    ] = None


class LinkingJobParams(WireModel, frozen=True, extra="forbid"):
    """
    What a linking job takes: mentions of the named entity types are marked as references, each unresolved until it is bound to a resource.
    """

    motivation: Literal["linking"]
    entity_types: Annotated[
        list[str], Field(alias="entityTypes", description="The entity types to find mentions of. Each is one the knowledge base registers.")
    ]
    include_descriptive_references: Annotated[
        bool | None,
        Field(
            alias="includeDescriptiveReferences",
            description='Whether a description that stands for an entity ("the wily hero") counts as a mention of it, beside its name.',
        ),
    ] = None
    language: Annotated[str | None, Field(description="The language the annotations' own text is written in. BCP 47.")] = None
    source_language: Annotated[
        str | None, Field(alias="sourceLanguage", description="The language of the resource being read. BCP 47.")
    ] = None


class TaggingJobParams(WireModel, frozen=True, extra="forbid"):
    """
    What a tagging job takes: passages of the resource are marked with categories of one tag schema.
    """

    motivation: Literal["tagging"]
    schema_id: Annotated[str, Field(alias="schemaId", description="The tag schema to tag by. It is one the knowledge base registers.")]
    categories: Annotated[list[str], Field(description="The categories of that schema to tag with.")]
    language: Annotated[str | None, Field(description="The language the annotations' own text is written in. BCP 47.")] = None
    source_language: Annotated[
        str | None, Field(alias="sourceLanguage", description="The language of the resource being read. BCP 47.")
    ] = None


type MarkJobParams = Annotated[
    HighlightingJobParams | CommentingJobParams | AssessingJobParams | LinkingJobParams | TaggingJobParams,
    Field(
        description="The parameters of a `mark` job, told apart by `motivation`. Each motivation takes its own parameters and no others: a parameter a job does not take is refused where the job is created.",
        discriminator="motivation",
    ),
]

type SupportedMediaType = Annotated[
    Literal[
        "text/plain",
        "text/markdown",
        "text/html",
        "text/css",
        "text/csv",
        "text/xml",
        "application/json",
        "application/xml",
        "application/yaml",
        "application/x-yaml",
        "application/pdf",
        "application/msword",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        "application/vnd.ms-excel",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        "application/vnd.ms-powerpoint",
        "application/vnd.openxmlformats-officedocument.presentationml.presentation",
        "application/zip",
        "application/gzip",
        "application/x-tar",
        "application/x-7z-compressed",
        "application/octet-stream",
        "application/wasm",
        "image/png",
        "image/jpeg",
        "image/gif",
        "image/webp",
        "image/svg+xml",
        "image/bmp",
        "image/tiff",
        "image/x-icon",
        "application/vnd.apple.drawing",
        "application/vnd.xynolog.anchored-text+json",
        "video/mp4",
        "video/mpeg",
        "video/webm",
        "video/ogg",
        "video/quicktime",
        "video/x-msvideo",
        "audio/mpeg",
        "audio/wav",
        "audio/ogg",
        "audio/webm",
        "audio/aac",
        "audio/flac",
        "audio/mp4",
        "text/javascript",
        "application/javascript",
        "text/x-typescript",
        "application/typescript",
        "text/x-python",
        "text/x-java",
        "text/x-c",
        "text/x-c++",
        "text/x-csharp",
        "text/x-go",
        "text/x-rust",
        "text/x-ruby",
        "text/x-php",
        "text/x-swift",
        "text/x-kotlin",
        "text/x-shell",
        "font/woff",
        "font/woff2",
        "font/ttf",
        "font/otf",
    ],
    Field(
        description="Base MIME types (no parameters) admitted by Xynolog. Membership is the create/yield gate — every member is storable, nameable, and uploadable. What more the system can do with a type (render, annotate, extract text, author) is curated per type in @xynolog/core's media-type registry, which is keyed by this enum."
    ),
]


class GenerationJobRequest(WireModel, frozen=True):
    """
    What a `yield` job that yields a resource is asked to make: every parameter of GenerationJobParams but its `context`, the input the resource is made from. It is what everybody is told of the job.
    """

    yields: Annotated[
        Literal["resource"],
        Field(description="What the job yields: a resource. A job that yields a resource's anchored text takes other parameters."),
    ]
    title: Annotated[str, Field(description="What the resource it makes is called. Not empty, and at most 1024 code points.")]
    storage_uri: Annotated[
        str,
        Field(
            alias="storageUri",
            description="Storage URI for the generated resource's content — AUTHORITATIVE: the worker writes exactly here and never derives a location from the title. Not empty, and there is no fallback: the gateway refuses a `job:create` whose storageUri is. No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone. The Archivist refuses the content otherwise, once it is made.",
        ),
    ]
    prompt: Annotated[str | None, Field(description="Refining instruction, composed with `task` (task = what, prompt = how).")] = None
    entity_types: Annotated[
        list[str] | None,
        Field(
            alias="entityTypes",
            description="Entity-type tags to stamp on the synthesized resource. Used both as a prompt bias for the generation worker and as the `entityTypes` set on the resulting resource.",
        ),
    ] = None
    language: Annotated[
        str | None,
        Field(
            description="Annotation/resource body locale — language the generated resource is written in (typically the user's UI locale). BCP-47."
        ),
    ] = None
    source_language: Annotated[
        str | None,
        Field(
            alias="sourceLanguage",
            description="Source-resource locale — language of the resource being referenced, used in the prompt so the LLM understands embedded source-context snippets when source ≠ target language. BCP-47.",
        ),
    ] = None
    temperature: Annotated[
        float | None,
        Field(
            description="Sampling temperature for the generation, sent where the engine's provider takes one (WORKER-SERVICE.md Y2). An Anthropic engine sends none, whatever the job says (D20)."
        ),
    ] = None
    max_tokens: Annotated[
        int | None, Field(alias="maxTokens", description="Output token budget forwarded to the model. Length never determines structure.")
    ] = None
    output_media_type: Annotated[
        SupportedMediaType | None,
        Field(
            alias="outputMediaType",
            description="Requested media type of the generated resource's content. Default `text/markdown` at the worker, which validates it against its supported output set and FAILS the job for anything it can't write — not a silent fallback.",
        ),
    ] = None
    task: Annotated[
        str | None,
        Field(
            description="What the model is asked to produce — the prompt's framing verb. The examples are the values the worker has tested framings for, the `tasks` of definitions/tables/worker/generation_choices.ml; any other string is used VERBATIM as the framing instruction (loud degrade: the worker warns, never silently falls back). Unset ⇒ 'resource'."
        ),
    ] = None
    structure: Annotated[
        str | None,
        Field(
            description='How the output is internally segmented — shape for text-bearing media, subordinate to `outputMediaType` (never its peer). The examples are the values the worker has directives of its own for, the `structures` of definitions/tables/worker/generation_choices.ml; any other string becomes a freeform "organize as: …" directive (loud degrade). Unset ⇒ NO structure directive at all — the task framing and the model determine shape.'
        ),
    ] = None
    cite: Annotated[
        bool | None,
        Field(
            description="Ask the model to cite its sources, by the ids the gathered context labels its passages with. The model wraps the words a source supports as `[[<id>: <claim>]]`, the ids of several sources separated by commas; a bare `[[<id>]]` is replaced by the source's name. The worker checks every id against the gathered context (an id it did not show is dropped, with a warning), takes every token out of the stored content, and mints a W3C linking annotation on the new resource over exactly the words each token cites."
        ),
    ] = None


type GatheredContextFocusAnnotationKind = Literal["annotation"]


class GatheredContextFocusAnnotationSelected(WireModel, frozen=True):
    """
    Text context around the annotation target
    """

    before: Annotated[str | None, Field(description="Text appearing before the selected passage")] = None
    text: Annotated[str, Field(description="The selected text passage (the annotation target)")]
    after: Annotated[str | None, Field(description="Text appearing after the selected passage")] = None


class GatheredContextFocusAnnotationTargetContext(WireModel, frozen=True):
    """
    Context about the annotation's link target. Dormant — produced/exposed but not yet consumed.
    """

    content: str
    summary: str | None = None


class GatheredContextFocusAnnotation(WireModel, frozen=True):
    """
    Annotation-anchored focus.
    """

    kind: GatheredContextFocusAnnotationKind
    annotation: Annotated[Annotation, Field(description="The annotation this context was gathered for")]
    source_resource: Annotated[ResourceDescriptor, Field(alias="sourceResource", description="The resource containing the annotation")]
    selected: GatheredContextFocusAnnotationSelected | None = None
    user_hint: Annotated[
        str | None,
        Field(alias="userHint", description="User-provided hint to supplement or replace the selected text for search and generation"),
    ] = None
    target_resource: Annotated[
        ResourceDescriptor | None,
        Field(
            alias="targetResource",
            description="The resource the annotation links to, if it is a resolved reference. Dormant capability — produced/exposed but not yet consumed.",
        ),
    ] = None
    target_context: Annotated[GatheredContextFocusAnnotationTargetContext | None, Field(alias="targetContext")] = None


type GatheredContextFocusResourceKind = Literal["resource"]


class GatheredContextFocusResourceContent(WireModel, frozen=True):
    """
    Resource content (included when requested)
    """

    main: Annotated[str | None, Field(description="Content of the focal resource")] = None
    related: Annotated[dict[str, str] | None, Field(description="Map of related resource IDs to their content")] = None


class GatheredContextFocusResource(WireModel, frozen=True):
    """
    Whole-resource focus.
    """

    kind: GatheredContextFocusResourceKind
    resource: Annotated[ResourceDescriptor, Field(description="The resource this context was gathered for")]
    summary: str | None = None
    suggested_references: Annotated[list[str] | None, Field(alias="suggestedReferences")] = None
    content: GatheredContextFocusResourceContent | None = None


class GraphResourceNode(WireModel, frozen=True):
    """
    A resource's presence in the gathered knowledge graph.
    """

    id: Annotated[ResourceId, Field(description="The resource's ResourceId")]
    type: Literal["resource"]
    label: Annotated[str, Field(description="The resource's display name — its raw id when the resource's view was missing at build time")]
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes", description="Entity types on the resource")] = None
    metadata: dict[str, JsonValue] | None = None


class GraphAnnotationNode(WireModel, frozen=True):
    """
    An annotation's graph presence. The node IS the annotation as the graph holds it, so the W3C object is required: its target's selectors are there, which is what lets a client place context annotations without a second fetch, and a link in its body is without the passage it names, which `browse:annotation-requested` gives. Citations ride here too: an inbound reference is its linking annotation, anchored by an `annotation-of` edge to the resource it lives on and a `cites` edge to the focal resource.
    """

    id: Annotated[AnnotationId, Field(description="The AnnotationId — the same value as annotation.id")]
    type: Literal["annotation"]
    label: Annotated[str, Field(description="The annotation's motivation, as a display label")]
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes", description="Entity types carried by the annotation")] = None
    annotation: Annotation
    metadata: dict[str, JsonValue] | None = None


type KnowledgeGraphNodesItem = Annotated[GraphResourceNode | GraphAnnotationNode, Field(discriminator="type")]


class KnowledgeGraphEdgesItem(WireModel, frozen=True):
    source: str
    target: str
    type: Annotated[
        str,
        Field(
            description="Edge kind: `annotation-of` (an annotation → the resource it lives on), `cites` (a citing linking annotation → the focal resource), or `link` (a resource → a resource it links to)"
        ),
    ]
    bidirectional: Annotated[
        bool | None,
        Field(
            description="Whether the connection goes both ways. Absent on a `link` edge found through what cites a resource, which says nothing of the way back"
        ),
    ] = None
    metadata: dict[str, JsonValue] | None = None


class KnowledgeGraph(WireModel, frozen=True):
    """
    Knowledge graph gathered for an LLM context — a shared backbone in which resources AND annotations are typed nodes, connected by typed (optionally bidirectional) edges. The flat views the matcher and generation read, KnowledgeGraphViews, are derived from these nodes and edges.
    """

    nodes: list[KnowledgeGraphNodesItem]
    edges: list[KnowledgeGraphEdgesItem]
    truncated: Annotated[
        bool | None,
        Field(
            description="Whether one of the graph's bounds kept something within the depth asked for out of it: the most nodes it holds, 500; the most edges, 1000; or, beyond the first link out, the most resource nodes, 200. Present, and true, only then"
        ),
    ] = None


class SemanticMatch(WireModel, frozen=True):
    text: Annotated[str, Field(description="The chunk text that matched")]
    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="Source resource ID")]
    resource_name: Annotated[
        str,
        Field(
            alias="resourceName",
            description="The source resource's display name, resolved from its view at gather time. Required: a match card must name its source, and corpus matches routinely come from outside the graph neighborhood, so there is no node to borrow a name from. A match whose source no longer resolves to a view is dropped by the producer rather than served nameless.",
        ),
    ]
    annotation_id: Annotated[
        AnnotationId | None, Field(alias="annotationId", description="Source annotation ID, if the match is from an annotation")
    ] = None
    score: Annotated[float, Field(description="Cosine similarity score (0-1)")]
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes", description="Entity types on the matched passage")] = None
    machine_read: Annotated[
        bool | None,
        Field(
            alias="machineRead",
            description="True when this passage's text was recognized from pixels (OCR of a scanned page) rather than read from the document. Absent means read directly — the common case — so the flag is only present where it changes how the text should be trusted. It travels with the passage because a consumer receives the chunk with no document attached and cannot recompute how the text was obtained.",
        ),
    ] = None


class GatheredContextSemanticContext(WireModel, frozen=True):
    """
    Semantically similar passages from across the knowledge base, found via vector search
    """

    similar: Annotated[list[SemanticMatch], Field(description="Passages ranked by cosine similarity to the focal text")]
    excluded_entity_types: Annotated[
        list[str] | None,
        Field(
            alias="excludedEntityTypes",
            description="Entity types excluded from this recall — a record of how `similar` was filtered (e.g. ['Question'] so answer-generation never surfaces prior questions). Absent when no exclusion was applied.",
        ),
    ] = None


class GatheredContextMetadata(WireModel, frozen=True):
    """
    Context metadata about the focal anchor and its source
    """

    resource_type: Annotated[
        str | None, Field(alias="resourceType", description="Type of source resource (e.g., 'document', 'image', 'video')")
    ] = None
    language: Annotated[str | None, Field(description="BCP 47 language tag of source content")] = None
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes", description="Entity types associated with the focal anchor")] = (
        None
    )
    entity_type_frequencies: Annotated[
        dict[str, int] | None,
        Field(
            alias="entityTypeFrequencies",
            description="How many of the knowledge base's resources carry each of `entityTypes` (for IDF-like weighting): one no resource carries is not named. A KB-wide statistic, not a neighborhood property — kept here rather than on the graph.",
        ),
    ] = None


class GatheredContext(WireModel, frozen=True):
    """
    Context gathered for a gather.* call — consumed by yield.* (generation) and the matcher. A shared base (graph, semanticContext, metadata, inferredRelationshipSummary) plus a discriminated `focus` that names the anchor: an annotation or a whole resource.
    """

    focus: Annotated[
        GatheredContextFocusAnnotation | GatheredContextFocusResource, Field(description="The gather anchor. Discriminated on `kind`.")
    ]
    graph: Annotated[
        KnowledgeGraph,
        Field(
            description="Knowledge graph backbone — resources AND annotations as typed nodes. The flattened views (connections, citedBy, siblings) are derived from this."
        ),
    ]
    semantic_context: Annotated[GatheredContextSemanticContext | None, Field(alias="semanticContext")] = None
    metadata: GatheredContextMetadata
    inferred_relationship_summary: Annotated[
        str | None,
        Field(
            alias="inferredRelationshipSummary",
            description="LLM-generated summary of the focal anchor's relationships in the knowledge graph",
        ),
    ] = None


class GenerationJobParams(GenerationJobRequest, frozen=True):
    """
    The parameters of a `yield` job that yields a resource: what it is asked to make (GenerationJobRequest) and the gathered context it is made from. The job's resource is derived from `context.focus` by the dispatcher (resource focus → focus.resource; annotation focus → focus.sourceResource, with the worker binding to focus.annotation), and the dispatcher refuses a parameter this schema does not name.
    """

    context: Annotated[
        GatheredContext,
        Field(
            description="The gathered context that grounds the generation. Its `focus` names the anchor: the DISPATCHER derives the job's resourceId from it (resource focus → focus.resource; annotation focus → focus.sourceResource, with the worker auto-binding to focus.annotation) and REJECTS a caller-supplied id — the context is authoritative. Under `cite`, the ids its embedding carries are the only valid citation targets."
        ),
    ]


type YieldJobParams = Annotated[
    GenerationJobParams | AnchoredTextJobParams,
    Field(description="The parameters of a `yield` job, told apart by what it `yields`.", discriminator="yields"),
]


class ConformanceHeldJob(WireModel, frozen=True, extra="forbid"):
    """
    A job a worker driver's worker holds, as its claimed line reports it (conformance/worker/README.md, "The worker driver"): every member of its HeldJobRecord, as the worker read the record, and the held job's `description`.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    job_type: Annotated[JobType, Field(alias="jobType")]
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    params: JobParams
    attempt: Annotated[
        JobAttempt, Field(description="The attempt in which the worker holds it. Everything it says or writes for the job names it.")
    ]
    completed_units: Annotated[
        list[str],
        Field(alias="completedUnits", description="The units a worker has finished, merged across checkpoints and failures as a set."),
    ]
    unit_cursors: Annotated[
        dict[str, UnitCursor],
        Field(
            alias="unitCursors",
            description="The furthest each unit begun got, keyed by unit, with what it had counted there. A finished unit keeps its cursor: where it ended, and its final counts.",
        ),
    ]
    retry_count: Annotated[int, Field(alias="retryCount")]
    max_retries: Annotated[
        int,
        Field(
            alias="maxRetries",
            description="How many transient failures the queue retries, which definitions/tables/jobs/budgets.ml states for each kind of job.",
        ),
    ]
    description: Annotated[
        MarkJobParams | YieldJobParams,
        Field(
            description="The params the worker hands out, as its verb's: a `mark` job's MarkJobParams, a `yield` job's YieldJobParams, without what the dispatcher adds (contract/WORKER-CONTRACT.md R3)."
        ),
    ]


class ConformanceDriverLineClaimed(WireModel, frozen=True, extra="forbid"):
    """
    A worker driver: its worker claimed a job.
    """

    claimed: Annotated[ConformanceHeldJob, Field(description="The job the worker holds.")]


class ConformanceDriverLineRefused(WireModel, frozen=True, extra="forbid"):
    """
    A worker driver: a claim was refused.
    """

    refused: Annotated[
        ConformanceFailure, Field(description="The refusal: with a code when the bus refused it, with none when the worker did.")
    ]


class ConformanceDriverLineSignalled(WireModel, frozen=True, extra="forbid"):
    """
    A worker driver: a held job's cancellation was signalled.
    """

    signalled: Annotated[str, Field(description="The job's id.")]


class ConformanceDriverLineStalled(WireModel, frozen=True, extra="forbid"):
    """
    A worker driver: a held job stalled.
    """

    stalled: Annotated[str, Field(description="The job's id.")]


type ConformanceDriverLine = Annotated[
    ConformanceDriverLineReady
    | ConformanceDriverLineOk
    | ConformanceDriverLineFailed
    | ConformanceDriverLineAbandoned
    | ConformanceDriverLineUnsupported
    | ConformanceDriverLineMisuse
    | ConformanceDriverLineState
    | ConformanceDriverLineFrame
    | ConformanceDriverLineErrorStream
    | ConformanceDriverLineProgress
    | ConformanceDriverLineEmission
    | ConformanceDriverLineCompleted
    | ConformanceDriverLineClaimed
    | ConformanceDriverLineRefused
    | ConformanceDriverLineSignalled
    | ConformanceDriverLineStalled,
    Field(
        description='A line a conformance driver writes on its standard output, one JSON object each (conformance/sdk/README.md, "The driver protocol"; conformance/worker/README.md, "The worker driver"): that it is ready, an operation\'s outcome, or what its client observed as it happened. The suite refuses any other line.'
    ),
]

type LocalTargetKind = Annotated[Literal["local"], Field(description="Only a local stack.")]


class LocalTarget(WireModel, frozen=True, extra="forbid"):
    """
    A local knowledge base, named explicitly: the operations that act on one local stack and never resolve one for the caller (identity administration, a service's run).
    """

    kind: LocalTargetKind
    root: Annotated[str, Field(description="The knowledge base's clone, by its path.")]


class ConformanceImplementationsSdksValueLive(WireModel, frozen=True, extra="forbid"):
    """
    How its live driver is started, and the tier of the live corpus the SDK is held to.
    """

    command: Annotated[
        list[str],
        Field(
            description="How its live driver is started. A command and its arguments, as the harness starts it. An argument that starts with ./ or ../ is a path, resolved against the manifest's own directory; every other is passed as written."
        ),
    ]
    tier: Annotated[
        ConformanceCaseTier,
        Field(
            description="A live case's tier: `fleet`, what every SDK with a live layer does, or `parity`, what one that implements all of CACHE-SEMANTICS does."
        ),
    ]


class ConformanceImplementationsSdksValue(WireModel, frozen=True, extra="forbid"):
    """
    One SDK's drivers.
    """

    wire: Annotated[
        list[str] | None,
        Field(
            description="How its wire driver is started. A command and its arguments, as the harness starts it. An argument that starts with ./ or ../ is a path, resolved against the manifest's own directory; every other is passed as written."
        ),
    ] = None
    live: ConformanceImplementationsSdksValueLive | None = None
    worker: Annotated[
        list[str] | None,
        Field(
            description="How its worker driver is started, when the SDK has a worker's surface (conformance/worker/README.md). A command and its arguments, as the harness starts it. An argument that starts with ./ or ../ is a path, resolved against the manifest's own directory; every other is passed as written."
        ),
    ] = None
    exempt: Annotated[
        dict[str, str] | None,
        Field(
            description="The wire cases its driver cannot be put through, by the case's name, each with why. The suite holds an exemption as it holds a case: the driver must answer unsupported to what the case asks, or the exemption is stale."
        ),
    ] = None


class ConformanceImplementations(WireModel, frozen=True, extra="forbid"):
    """
    The implementations manifest: the file a run of the conformance harness is given with --implementations, naming what the run holds to Protocol. Every service is run by the xynolog launcher, from the image the knowledge base's stack documents name (contract/LAUNCHER-CONTROL.md, service.run): an implementation is a knowledge base whose documents name its images, and another implementation is another manifest. Each SDK's drivers are programs the harness starts itself, since none is a service. There is no default manifest. The compiler reads this schema in the table dialect and derives its model (Tables.Conformance_implementations), for the harness to decode a manifest by.
    """

    launcher: Annotated[
        list[str],
        Field(
            description="How the launcher's control API is served: the xynolog command, run with control. A command and its arguments, as the harness starts it. An argument that starts with ./ or ../ is a path, resolved against the manifest's own directory; every other is passed as written."
        ),
    ]
    target: Annotated[
        LocalTarget,
        Field(
            description="The knowledge base whose stack documents name each service's image, and whose stack runs the record and index the suites need. A relative root is resolved against the manifest's own directory."
        ),
    ]
    sdks: Annotated[
        dict[str, ConformanceImplementationsSdksValue],
        Field(
            description="Each SDK's drivers, by the SDK's name: the programs the SDK and worker suites talk to in its place (conformance/sdk/README.md, \"The driver protocol\")."
        ),
    ]
    model_catalogue: Annotated[
        str | None,
        Field(
            alias="modelCatalogue",
            description="The model catalogue the implementation supplies, by its path; a relative one is resolved against the manifest's own directory. The Librarian's and the worker service's documents name one, so a run of either suite without it refuses to start.",
        ),
    ] = None


class ConnectionIdentity(WireModel, frozen=True, extra="forbid"):
    """
    Who the knowledge base at an address says it is, asked with a token just issued, before any entry is made for it.
    """

    did: Annotated[KbDid, Field(description="The did it reports for itself.")]
    description: Annotated[KbDescription, Field(description="What it says of itself.")]


ContentFormat = NewType("ContentFormat", str)
"""
Content format as a MIME type, optionally with parameters. The base type (everything before the first ';') MUST be a SupportedMediaType; parameters such as charset are preserved as metadata. It holds no ASCII control code but a tab: a file is answered with it as its Content-Type, which carries none. Semantic validation happens in code at the create/yield boundary — there is deliberately no pattern here, the vocabulary lives in SupportedMediaType. Examples: text/plain, text/plain; charset=iso-8859-1, text/markdown; charset=windows-1252, image/png, application/pdf
"""


class ContextualSummaryResponseRelevantFields(WireModel, frozen=True, extra="forbid"):
    """
    What the summary is of: the resource the annotation is on, and the annotation's entity types.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    resource_name: Annotated[str, Field(alias="resourceName")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class ContextualSummaryResponseContext(WireModel, frozen=True):
    before: str | None = None
    selected: str
    after: str | None = None


class ContextualSummaryResponse(WireModel, frozen=True):
    summary: str
    relevant_fields: Annotated[ContextualSummaryResponseRelevantFields, Field(alias="relevantFields")]
    context: ContextualSummaryResponseContext


class ControlCliCommandsValuePositionalsItemFields(WireModel, frozen=True, extra="forbid"):
    """
    An operand that becomes params fields.
    """

    name: Annotated[str, Field(description="The operand, as its usage writes it.")]
    fields: Annotated[list[str], Field(description="The params fields it becomes, each `<method>.<field path>`.")]


class ControlCliCommandsValuePositionalsItemCliOnly(WireModel, frozen=True, extra="forbid"):
    """
    An operand the API has no place for.
    """

    name: Annotated[str, Field(description="The operand, as its usage writes it.")]
    cli_only: Annotated[str, Field(alias="cliOnly", description="Why it has no place in the API.")]


type ControlCliCommandsValuePositionalsItem = ControlCliCommandsValuePositionalsItemFields | ControlCliCommandsValuePositionalsItemCliOnly


class ControlCliCommandsValueFlagsValueFields(WireModel, frozen=True, extra="forbid"):
    """
    An option that becomes params fields.
    """

    fields: Annotated[list[str], Field(description="The params fields it becomes, each `<method>.<field path>`.")]
    notes: Annotated[str | None, Field(description="What else a reader of the row must know.")] = None


class ControlCliCommandsValueFlagsValueMethod(WireModel, frozen=True, extra="forbid"):
    """
    An option that selects a method.
    """

    method: Annotated[str, Field(description="The method's name.")]


class ControlCliCommandsValueFlagsValueCliOnly(WireModel, frozen=True, extra="forbid"):
    """
    An option the API has no place for.
    """

    cli_only: Annotated[str, Field(alias="cliOnly", description="Why it has no place in the API.")]


class ControlCliCommandsValue(WireModel, frozen=True, extra="forbid"):
    """
    A command.
    """

    parser: Annotated[str, Field(description="The Go function in cli/internal/launcher whose switch reads the command's options.")]
    method: Annotated[str, Field(description="The method's name.")]
    positionals: Annotated[
        list[ControlCliCommandsValuePositionalsItem] | None, Field(description="The command's operands, which no switch reads by name.")
    ] = None
    flags: Annotated[
        dict[
            str,
            ControlCliCommandsValueFlagsValueFields | ControlCliCommandsValueFlagsValueMethod | ControlCliCommandsValueFlagsValueCliOnly,
        ],
        Field(description="Each option, by its flag."),
    ]


class ControlCli(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/control/cli.ml: every option of the launcher commands the control API covers, and what it is in the API.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    commands: Annotated[dict[str, ControlCliCommandsValue], Field(description="Each command, by its name.")]


class FieldFault(WireModel, frozen=True, extra="forbid"):
    """
    One fault in a request's params, named where it is.
    """

    field: Annotated[
        str, Field(description="Where in the params the fault is, as a JSON pointer (RFC 6901); empty for the params as a whole.")
    ]
    message: Annotated[str, Field(description="What is wrong there.")]


class ErrorData(WireModel, frozen=True, extra="forbid"):
    """
    The data of a control error: the launcher's code for the failure, one of definitions/tables/errors/codes.ml's control group, and what a client can act on. A request's failure is never only a message.
    """

    code: Annotated[
        ControlErrorCode, Field(description="Why the request failed: a code of the control group of definitions/tables/errors/codes.ml.")
    ]
    retryable: Annotated[
        bool,
        Field(
            description="Whether the same request can succeed sent again unchanged, once something outside it changes: a start finishes, a runtime is installed, a stack comes up."
        ),
    ]
    fields: Annotated[list[FieldFault] | None, Field(description="For params the contract refuses: each fault, where it is.")] = None
    choices: Annotated[
        list[Target] | None,
        Field(
            description="For control.target-required and control.target-ambiguous: each target the request could have meant, to send again with one."
        ),
    ] = None
    supported: Annotated[list[str] | None, Field(description="For control.unsupported-api-version: each version this launcher speaks.")] = (
        None
    )
    may_still_run: Annotated[
        bool | None,
        Field(
            alias="mayStillRun",
            description="For control.cancelled, and always there: whether the operation had begun, so that it, or what it started, may still be running. false: it never ran, and never will.",
        ),
    ] = None


class ControlRpcCodesCodesItem(WireModel, frozen=True, extra="forbid"):
    number: Annotated[int, Field(description="The JSON-RPC error's code.")]
    name: Annotated[str, Field(description="Its name, as every SDK names it.")]
    docs: Annotated[str, Field(description="When the launcher answers with it, in prose, by the contract's rules.")]
    data: Annotated[ErrorData | None, Field(description="The data every answer under it carries, whatever failed.")] = None


class ControlRpcCodes(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/control/rpc_codes.ml: the JSON-RPC error codes the control API answers with.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    codes: list[ControlRpcCodesCodesItem]


type ControlSender = Annotated[
    Literal["client", "launcher"],
    Field(
        description="Which side of the control API sends a message: the client, whose notifications arrive on the launcher's stdin, or the launcher, whose notifications leave on its stdout (LAUNCHER-CONTROL.md F1)."
    ),
]

type ServiceGroup = Annotated[
    Literal["record", "index", "issuer", "knowledge-workers", "providers", "telemetry"],
    Field(
        description="A group of services, as xynolog status reports them and --group names them: a knowledge base's record and its index, the issuer that signs its accounts in, the knowledge workers that do its jobs, the providers of its models, and the telemetry that watches them all."
    ),
]

type ServiceRole = Annotated[
    Literal[
        "gateway",
        "archivist",
        "dispatcher",
        "messaging",
        "librarian",
        "smelter",
        "weaver",
        "graph",
        "vectors",
        "identity",
        "identity-store",
        "worker",
        "inference",
        "embedding",
        "collector",
        "traces",
        "metrics",
    ],
    Field(
        description="One service of a stack, as xynolog status names it: its role, whatever product fills it. Each is in one ServiceGroup, as definitions/tables/control/service_groups.ml states, and these are in that table's order. The compiler holds the two to each other, and RunService's to these."
    ),
]


class ControlServiceGroupsGroupsItem(WireModel, frozen=True, extra="forbid"):
    group: Annotated[ServiceGroup, Field(description="The group.")]
    roles: Annotated[list[ServiceRole], Field(description="Its roles, in the order status reads them.")]


class ControlServiceGroups(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/control/service_groups.ml: each service group's roles.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    groups: list[ControlServiceGroupsGroupsItem]


class ResourceAtChecksum(WireModel, frozen=True, extra="forbid"):
    """
    A resource, and the content it had when it was pointed to: the checksum of its display, as the Archivist read it from its record.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    content_checksum: Annotated[str, Field(alias="contentChecksum", description="SHA-256 of the content")]


class ConversationTurn(WireModel, frozen=True, extra="forbid"):
    """
    A turn of a conversation, as its log recorded it.
    """

    turn_id: Annotated[TurnId, Field(alias="turnId")]
    prior_turn_id: Annotated[
        TurnId | None,
        Field(
            alias="priorTurnId",
            description="The turn this one comes after. Absent for a turn that comes after none: the conversation's first, or a second beginning of it.",
        ),
    ] = None
    message: Annotated[ResourceAtChecksum, Field(description="The resource that is the turn's message, and the content it then had.")]
    run_id: Annotated[
        RunId | None,
        Field(alias="runId", description="The run of a model that made the message. The turn ends it. Absent when no run did."),
    ] = None
    by: Annotated[Agent, Field(description="Who added the turn: the event's `userId`.")]
    instrument: Annotated[
        list[Instrument] | None, Field(description="What they added it with, by their own account. Absent when they said nothing.")
    ] = None
    added: Annotated[str, Field(description="When the turn was recorded.")]


type ConversationRunState = Annotated[
    Literal["open", "answered", "failed", "stopped"],
    Field(
        description="How a run stands: `answered`, once a turn has its answer; `failed` or `stopped`, as it was ended; and `open` until then. An open run is under way, or was cut off, and nothing in the record tells the two apart."
    ),
]


class ConversationRun(WireModel, frozen=True, extra="forbid"):
    """
    A run of a model over a conversation, as the conversation's log recorded it: what it was given, and how it stands. Its calls are in ConversationRunDetail.
    """

    run_id: Annotated[RunId, Field(alias="runId")]
    answers_turn_id: Annotated[TurnId, Field(alias="answersTurnId", description="The turn the run answers.")]
    given: Annotated[
        list[ResourceAtChecksum],
        Field(
            description="Each text the model was given beside the conversation, its instructions and its tool definitions, in the order it was given them. Empty when it was given none."
        ),
    ]
    shown_from_turn_id: Annotated[
        TurnId,
        Field(
            alias="shownFromTurnId",
            description="The oldest turn whose message the model was shown: a turn on the way back from the one it answers, or that one.",
        ),
    ]
    calls_shown_from_turn_id: Annotated[
        TurnId | None,
        Field(
            alias="callsShownFromTurnId",
            description="The oldest turn from which on the model was also shown the tool calls and results of the runs that made the messages it was shown. Absent when it was shown none.",
        ),
    ] = None
    by: Annotated[Agent, Field(description="Who started the run: the event's `userId`.")]
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What they ran, by their own account: the model and its settings, and the application. Absent when they said nothing."
        ),
    ] = None
    started: Annotated[str, Field(description="When the run's start was recorded.")]
    state: ConversationRunState
    ended: Annotated[
        str | None, Field(description="When what ended the run was recorded: its turn, or its end. Absent while it is open.")
    ] = None
    reason: Annotated[
        str | None, Field(description="Why, in words: a failure's message, or what cut the run off. Absent when there is nothing to say.")
    ] = None


class Conversation(WireModel, frozen=True, extra="forbid"):
    """
    A conversation, as its log adds it up: its turns, and the runs of a model over it with how each stands. The words of its messages are their resources', and what a run called is in ConversationRunDetail.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    title: Annotated[
        str, Field(description="What to call the conversation: the name it was given, or else the name of its first turn's message.")
    ]
    name: Annotated[str | None, Field(description="The name it was given last. Absent when it was given none.")] = None
    turns: Annotated[
        list[ConversationTurn],
        Field(
            description="Its turns, in the order they were recorded. Each says which it comes after, so two that come after one turn are two branches."
        ),
    ]
    runs: Annotated[list[ConversationRun], Field(description="Its runs, in the order they were started.")]


type ToolArgument = Annotated[
    JsonValue,
    Field(description="A value within a tool call's arguments: any JSON, with no member, at any depth, under a name a credential goes by."),
]

ToolArguments = NewType("ToolArguments", dict[str, ToolArgument])
"""
A tool call's arguments, by name, as the model gave them, in no model API's shape. A member under a name a credential goes by is refused, however deep in them it is; a credential under any other name is recorded as any argument is.
"""


class ToolCall(WireModel, frozen=True, extra="forbid"):
    """
    A model's call of a tool: which tool, and with what.
    """

    call_id: Annotated[CallId, Field(alias="callId")]
    tool: Annotated[str, Field(description="The tool's name, as the model was given it.")]
    arguments: ToolArguments


class ConversationCallToolsCommand(WireModel, frozen=True):
    """
    Bus command to record the tool calls a model made at once. It is sent before any of them is run, and a call whose recording is refused is not made.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    run_id: Annotated[RunId, Field(alias="runId")]
    said: Annotated[
        str | None, Field(description="What the model said beside its calls, in its own words. Absent when it said nothing.")
    ] = None
    calls: Annotated[list[ToolCall], Field(description="Each call, in the order the model made them.")]
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None


type RunEnd = Annotated[
    Literal["failed", "stopped"],
    Field(description="How a run ended without an answer: it `failed`, or somebody `stopped` it. A run that answers is ended by its turn."),
]


class ConversationEndRunCommand(WireModel, frozen=True):
    """
    Bus command to record that a run ended without an answer. An application that starts again sends one for each run it left open.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    run_id: Annotated[RunId, Field(alias="runId")]
    outcome: RunEnd
    reason: Annotated[
        str | None, Field(description="Why, in words: a failure's message, or what cut the run off. Absent when there is nothing to say.")
    ] = None
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None


class ConversationNamedPayload(WireModel, frozen=True):
    """
    Payload for mark:conversation-named domain event: a conversation was given a name, in place of any it had.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    name: Annotated[str, Field(description="What the conversation is called.")]


class ConversationReference(WireModel, frozen=True):
    """
    A conversation that refers to a resource: the resource is the message of one of its turns, or a text a model was given in it. It is one entry, however many of its turns and runs refer to the resource.
    """

    kind: Literal["conversation"]
    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    title: Annotated[
        str | None,
        Field(description="What to call the conversation, as Conversation's `title` is. Absent where the Archivist did not say."),
    ] = None


type ToolCallOutcome = Annotated[
    Literal["returned", "failed", "declined"],
    Field(
        description="What became of a tool call: the tool `returned`, it `failed`, or the person `declined` the call, so that it was never made."
    ),
]


class ConversationReturnToolCommand(WireModel, frozen=True):
    """
    Bus command to record what became of one tool call, and what the model is told of it.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    run_id: Annotated[RunId, Field(alias="runId")]
    call_id: Annotated[CallId, Field(alias="callId")]
    outcome: ToolCallOutcome
    told: Annotated[
        str, Field(description="What the model was told of it, word for word: the tool's result, its failure, or that the person declined.")
    ]
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None


class ToolCallResult(WireModel, frozen=True, extra="forbid"):
    """
    What became of a tool call, and what the model was told, as the conversation's log recorded it.
    """

    outcome: ToolCallOutcome
    told: Annotated[
        str, Field(description="What the model was told of it, word for word: the tool's result, its failure, or that the person declined.")
    ]
    by: Annotated[Agent, Field(description="Who recorded it: the event's `userId`.")]
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What they recorded it with, by their own account: the application, or the program that ran the tool. Absent when they said nothing."
        ),
    ] = None
    returned: Annotated[str, Field(description="When it was recorded.")]


class ToolCallMade(WireModel, frozen=True, extra="forbid"):
    """
    A tool call of a run, with what became of it.
    """

    call_id: Annotated[CallId, Field(alias="callId")]
    tool: Annotated[str, Field(description="The tool's name, as the model was given it.")]
    arguments: ToolArguments
    result: Annotated[
        ToolCallResult | None, Field(description="What became of it. Absent until that is recorded: the call was cut off, or is under way.")
    ] = None


class ToolCallsMade(WireModel, frozen=True, extra="forbid"):
    """
    The tools a model called at once in a run, and what it said beside them.
    """

    said: Annotated[
        str | None, Field(description="What the model said beside its calls, in its own words. Absent when it said nothing.")
    ] = None
    calls: Annotated[list[ToolCallMade], Field(description="Each call, in the order the model made them.")]
    by: Annotated[Agent, Field(description="Who recorded the calls: the event's `userId`.")]
    instrument: Annotated[
        list[Instrument] | None, Field(description="What the calls were made with, by their own account. Absent when they said nothing.")
    ] = None
    called: Annotated[str, Field(description="When the calls were recorded, before any was run.")]


class ConversationRunDetail(WireModel, frozen=True, extra="forbid"):
    """
    A run of a model over a conversation, with each tool it called.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    run: ConversationRun
    steps: Annotated[list[ToolCallsMade], Field(description="Each time the model called tools, in order.")]


class ConversationStartRunCommand(WireModel, frozen=True):
    """
    Bus command to record that a model is being given a conversation to answer. It is sent before the model is asked.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    run_id: Annotated[RunId, Field(alias="runId")]
    answers_turn_id: Annotated[TurnId, Field(alias="answersTurnId", description="The turn the run answers.")]
    given_resource_ids: Annotated[
        list[ResourceId],
        Field(
            alias="givenResourceIds",
            description="Each text the model is given beside the conversation, by the resource that holds it, in the order it is given them: one that `POST /given-texts` made. Empty when it is given none.",
        ),
    ]
    shown_from_turn_id: Annotated[
        TurnId,
        Field(
            alias="shownFromTurnId",
            description="The oldest turn whose message the model was shown: a turn on the way back from the one it answers, or that one.",
        ),
    ]
    calls_shown_from_turn_id: Annotated[
        TurnId | None,
        Field(
            alias="callsShownFromTurnId",
            description="The oldest turn from which on the model was also shown the tool calls and results of the runs that made the messages it was shown. Absent when it was shown none.",
        ),
    ] = None
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None


class CreateAnnotationRequest(WireModel, frozen=True):
    motivation: Motivation
    target: AnnotationTarget
    body: Annotated[
        AnnotationBodies | None,
        Field(
            description="Optional body. Omit for annotations whose motivation alone is meaningful (highlighting) or whose user-supplied content is empty. Shape matches Annotation.body."
        ),
    ] = None


class CreateFromTokenOptions(WireModel, frozen=True, extra="forbid"):
    """
    What creating a resource from a clone token is told: the token, the clone's name and text, where its text goes, what it was made with, and whether the source is archived once the clone exists.
    """

    token: str
    name: Annotated[str, Field(description="What the copy is called. Not empty, and at most 1024 code points.")]
    content: Annotated[str, Field(description="The clone's text, uploaded as its content.")]
    storage_uri: Annotated[
        str,
        Field(
            alias="storageUri",
            description="Where the content lives (file://... for local). Required — the client names the location; the server does not derive one. No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone.",
        ),
    ]
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    archive_original: Annotated[bool | None, Field(alias="archiveOriginal")] = None


class CreateResourceResponse(WireModel, frozen=True):
    """
    The id of the resource an upload created. The Archivist answers it (200) once it has stored the bytes and recorded the resource, and the gateway forwards it (202), so the id is the one the record minted and its creation event is persisted. What remains asynchronous is downstream projection: graph, views and vectors settle afterwards.
    """

    resource_id: Annotated[
        ResourceId, Field(alias="resourceId", description="The id of the newly created resource, as the record minted it.")
    ]


CursorsPath = NewType("CursorsPath", str)
"""
The file a follower of the record keeps its cursors in: for each log of the record it follows, the sequence number of the last event of it taken (contract/TRANSPORT-CONTRACT.md § What repairs a passing frame). A file of the service's own disk, never of the knowledge base: a service that finds none starts each log as it starts one with no cursor, so losing it costs time and never correctness.
"""

type DelegationFailureCode = Annotated[
    JobErrorCode | BusRequestErrorCode | TransportErrorCode,
    Field(
        description="Why a delegated job's follower ended without its result: how the job ended (`job`, contract/JOBS.md § Following a job), or why a request of the follower failed (`busRequest`, `transport`). Each SDK's errors of those vocabularies carry it, as each states them."
    ),
]


class Delivered[P](WireModel, frozen=True, extra="forbid"):
    """
    A frame delivered on a channel, its payload a P, what the channel carries: with its envelope, who emitted it and the trace its reader's work continues, each absent where there is none.
    """

    payload: Annotated[P, Field(description="The frame's payload, as its channel's typed read gives it.")]
    correlation_id: Annotated[
        str | None,
        Field(alias="correlationId", description="The request this frame answers. Present on correlated replies; absent otherwise."),
    ] = None
    scope: Annotated[ResourceId | None, Field(description="The resource scope it was published on; absent when it names none.")] = None
    user_id: Annotated[
        UserId | None,
        Field(
            alias="userId",
            description="Who emitted it: the user the gateway stamped on its payload (definitions/tables/bus/registry.ml `stamps`).",
        ),
    ] = None
    trace: Annotated[
        TraceCarrier | None,
        Field(
            description="The trace its reader's work continues: the trace it was sent under (definitions/tables/bus/registry.ml `trace`). A frame sent under no trace is received in a `bus.recv:{channel}` span with no parent (definitions/tables/sdk_telemetry/telemetry.ml), and its trace is that span's when the installed OpenTelemetry tracer records it; it is absent when no tracer is installed or the sampler drops the span, since a trace nothing recorded has nothing to join. A held job is the exception: it always states a trace (WORKER-CONTRACT T1)."
        ),
    ] = None


class DeviceCode(WireModel, frozen=True, extra="forbid"):
    """
    What a device-authorization grant (RFC 8628) shows the person signing in: the code they enter, and where.
    """

    user_code: Annotated[str, Field(alias="userCode", description="The code the person enters at the issuer.")]
    verification_uri: Annotated[str, Field(alias="verificationUri", description="Where the person enters it.")]
    verification_uri_complete: Annotated[
        str | None,
        Field(
            alias="verificationUriComplete",
            description="Where the person goes to sign in with the code already entered, when the issuer gives one.",
        ),
    ] = None
    expires_in: Annotated[int, Field(alias="expiresIn", description="How many seconds the code stays good for.")]


class DiscoveredKB(WireModel, frozen=True):
    """
    One knowledge base the Xynolog launcher manages on this machine: the address it is reached at, and which it is. Endpoints and identity only — never credentials; login remains the consumer's per-KB business.
    """

    host: Annotated[
        str,
        Field(
            description='Hostname the KB is reachable on from this machine (always "localhost" — local stacks bind locally and codespace KBs arrive through a local port forward)'
        ),
    ]
    port: Annotated[
        int,
        Field(
            description="Local TCP port of the KB's API (the gateway port for a local stack; the allocated forward port for a codespace stack)"
        ),
    ]
    placement: Annotated[
        KbPlacement,
        Field(
            description='Where the stack actually runs. "local": containers on this machine. "codespace": a GitHub-hosted VM whose KB is port-forwarded here.'
        ),
    ]
    repo: Annotated[
        str | None, Field(description="owner/name GitHub slug — present for codespace placements, where the repo is the stack's identity")
    ] = None
    did: Annotated[
        KbDid,
        Field(
            description='The KB\'s did:web identifier, from its committed project file — "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no domain has no identity to publish, and the launcher refuses to start it rather than inventing or defaulting one. NOT unique on a machine: a did names the knowledge base, not a running copy of it, so a local clone and a codespace of the same repo legitimately share one and both are listed. host:port is the unique field (at most one entry per address), so consumers look up by ADDRESS and use the did to VERIFY that the copy they reached is the KB they meant — an address alone cannot say which KB is which, and an identity alone cannot say which copy.'
        ),
    ]
    site_name: Annotated[
        str | None, Field(alias="siteName", description="Human-readable site name from the KB's project file (site.siteName), for display")
    ] = None
    managed_by: Annotated[
        str, Field(alias="managedBy", description='The agent that owns this entry\'s lifecycle (the launcher writes "xynolog-launcher").')
    ]


class KbIdentity(WireModel, frozen=True, extra="forbid"):
    """
    A knowledge base's committed identity (`project.name` and `site.domain` in its project file), as a service's document names the knowledge base it serves. Its telemetry names it by its DID (`xynolog.kb`, definitions/tables/service_telemetry/telemetry.ml).
    """

    name: Annotated[str, Field(description="Its name. The gateway publishes it as its resource metadata's `resource_name`.")]
    domain: Annotated[
        str,
        Field(
            description="Its did:web domain: its permanent identity, the source of the audience its tokens must carry, and the authority its people and agents are named under."
        ),
    ]


class DispatcherConfigQueue(WireModel, frozen=True, extra="forbid"):
    """
    The JetStream broker holding the job queue, whose layout is definitions/tables/jobs/storage.ml.
    """

    servers: Annotated[str, Field(description="The broker's address (`host:port`, or several, comma-separated).")]
    user_env: Annotated[
        str | None, Field(alias="userEnv", description="The environment variable holding the broker user, when the broker requires one.")
    ] = None
    password_env: Annotated[
        str | None,
        Field(alias="passwordEnv", description="The environment variable holding the broker password, when the broker requires one."),
    ] = None


class DispatcherConfigTiming(WireModel, frozen=True, extra="forbid"):
    """
    The queue's clocks, in milliseconds. None of them is on how long a job is held. The launcher writes the values a deployment runs with; a test harness shrinks them.
    """

    ask_again_ms: Annotated[
        int, Field(alias="askAgainMs", description="How soon the Steward asks again for what it could not read or ask for.")
    ]
    ack_wait_ms: Annotated[
        int,
        Field(
            alias="ackWaitMs",
            description="How long the broker waits, after this dispatcher stops renewing a job's lease, before redelivering its message.",
        ),
    ]
    retention_ms: Annotated[
        int,
        Field(
            alias="retentionMs",
            description="How long the queue keeps a job once it has ended, and a job record that does not decode after its last write. Past it no list and no status gives the job.",
        ),
    ]
    retention_sweep_ms: Annotated[
        int,
        Field(
            alias="retentionSweepMs",
            description="How often the jobs and records past `retentionMs` are announced as let go of, and deleted, and how often the Steward looks at every resource.",
        ),
    ]
    progress_write_interval_ms: Annotated[
        int,
        Field(
            alias="progressWriteIntervalMs",
            description="The least time between two progress writes for one job. A report that comes sooner waits, in place of any that waits already, and is written when this has passed.",
        ),
    ]
    boot_deadline_ms: Annotated[
        int,
        Field(
            alias="bootDeadlineMs",
            description="How long the dispatcher waits at boot for the broker before it exits, so that a restart policy can retry.",
        ),
    ]


class DispatcherConfig(WireModel, frozen=True, extra="forbid"):
    """
    Everything the dispatcher reads at boot: nothing in it is defaulted by the dispatcher. The launcher writes it for the dispatcher it starts, from the knowledge base's stack documents, and the dispatcher reads it from the path its `--config` flag names (its image passes `/etc/xynolog/dispatcher.json`). Started without `--config`, or with a path that names no file, the dispatcher refuses to start and says which. Secrets are never values here: a field that needs one names the environment variable holding it. The dispatcher's other inputs are the environment variables definitions/tables/service_environment/variables.ml lists for it, and the ones this document names. A document that is not this schema's is refused at boot, by its first fault (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
    """

    kb: KbIdentity
    gateway_url: Annotated[
        str, Field(alias="gatewayUrl", description="The URL the dispatcher reaches the gateway at: its only route to the bus.")
    ]
    identity: Annotated[ServiceIdentity, Field(description="The issuer the dispatcher's service account signs in at.")]
    queue: DispatcherConfigQueue
    port: Annotated[int, Field(description="The port the dispatcher answers `/health` on.")]
    timing: DispatcherConfigTiming
    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    log_format: Annotated[LogFormat, Field(alias="logFormat")]


type DispatcherHealthStatus = Literal["ok"]

type DispatcherHealthQueue = Annotated[Literal["jetstream"], Field(description="The queue it holds.")]


class DispatcherHealth(WireModel, frozen=True, extra="forbid"):
    """
    The dispatcher's liveness answer. It answers only once its queue has connected and its bus pumps are attached, so a 200 means it can take work.
    """

    status: DispatcherHealthStatus
    queue: DispatcherHealthQueue


class DispatcherMessagesRefusalsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    operations: Annotated[
        list[str],
        Field(
            description="The operations it refuses: requests of definitions/tables/bus/registry.ml's operations that the dispatcher answers."
        ),
    ]
    code: Annotated[
        CommandErrorCode | None,
        Field(
            description="Machine-readable failure class, for consumers that must BRANCH on why a command failed rather than log it. Optional and deliberately sparse: absent means 'no class declared', and every existing failure stays that way. An enum rather than a free string so the vocabulary has an owner — an unconstrained code is a mirror with no gate, and adding one should be a deliberate spec change. `message` remains the human-readable text and is unaffected. Members: `peer-unavailable` — the channel this command was sent on has no subscriber, i.e. the service that answers it has not connected yet, or it could not reach or write what it needs for an answer: the record, or its own store. Transient by nature, which is what distinguishes it from a refusal: retrying is the correct response. `not-found` — what this command named is not here: a resource, or an annotation on one, that this knowledge base as the Archivist holds it does not have, or a job the queue has no record of. A verdict, not a symptom, so unlike `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it is never the answer of a view that is missing or behind, so a consumer may act destructively on that one (the SDK deletes a restored tab). Absence is not denial: a future 'exists, but not for you' must travel as its own code, never as this one. `not-registered` — a `job:claim` for a worker that its account has not registered, or no longer. Registering again mends it. `none-pending` — a declined claim, not an error: the queue has no job that the worker takes. Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to do until a job is announced'. Emitted by `job:claim` only."
        ),
    ] = None
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    message: Annotated[
        str,
        Field(
            description="The failure's `message`. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."
        ),
    ]


class DispatcherMessagesErrorsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    error: Annotated[
        str,
        Field(
            description="The `error` it writes into the job. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."
        ),
    ]
    failure_class: Annotated[FailureClass, Field(alias="failureClass")]


class DispatcherMessages(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/dispatcher/messages.ml: the words of the dispatcher's own refusals, and of the errors it writes into a job.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    refusals: Annotated[
        list[DispatcherMessagesRefusalsItem],
        Field(description="Each refusal the dispatcher makes itself, on the operation's failure channel."),
    ]
    errors: Annotated[
        list[DispatcherMessagesErrorsItem], Field(description="Each error the dispatcher ends a job with in words of its own.")
    ]


class OllamaEmbeddingConfig(WireModel, frozen=True, extra="forbid"):
    """
    An embedding model served by an Ollama.
    """

    type: Literal["ollama"]
    model: Annotated[str, Field(description="The model asked for, by the name the Ollama serves it under.")]
    base_url: Annotated[str, Field(alias="baseUrl", description="The address the Ollama's API is reached at (`http://host:11434`).")]


class VoyageEmbeddingConfig(WireModel, frozen=True, extra="forbid"):
    """
    An embedding model served by Voyage AI. No service has been run against Voyage itself.
    """

    type: Literal["voyage"]
    model: Annotated[str, Field(description="The model asked for, by Voyage's name for it.")]
    endpoint: Annotated[str, Field(description="The whole address of Voyage's embeddings call (`https://api.voyageai.com/v1/embeddings`).")]
    api_key_env: Annotated[
        str, Field(alias="apiKeyEnv", description="The environment variable holding the Voyage API key. The key is never a value here.")
    ]


type EmbeddingConfig = Annotated[
    OllamaEmbeddingConfig | VoyageEmbeddingConfig,
    Field(
        description="The embedding provider a service asks for vectors, and what that kind of provider needs to be asked: one of the providers `xynolog-vectors` has, told apart by `type`. Two services that share an index name the same provider and the same model: a vector is compared only with vectors of the model that made it. A secret is never a value here: a provider's key is named by the environment variable that holds it.",
        discriminator="type",
    ),
]


class EmbeddingRequestsProvidersValue(WireModel, frozen=True, extra="forbid"):
    texts_per_request: Annotated[
        int,
        Field(
            alias="textsPerRequest",
            description="How many texts one request carries, at most: a batch is cut into slices of this many, each one request, in the order of the texts.",
        ),
    ]
    at_once: Annotated[
        int,
        Field(alias="atOnce", description="How many requests are made of the provider at once, however many resources are being indexed."),
    ]


class EmbeddingRequestsBusy(WireModel, frozen=True, extra="forbid"):
    """
    A request for the vectors of documents that the provider answers busy is asked again, after each wait in turn, while the request's own time allows the wait. A provider busy at every asking fails the request with that status. A query is asked once.
    """

    statuses: Annotated[list[int], Field(description="The statuses by which a provider says it is busy.")]
    again_after_seconds: Annotated[list[int], Field(alias="againAfterSeconds", description="The wait before each asking again, in order.")]


class EmbeddingRequests(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/embedding/requests.ml: how a service asks its embedding provider for the vectors of many texts.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    providers: Annotated[
        dict[str, EmbeddingRequestsProvidersValue],
        Field(description="How each kind of provider is asked, by its `type` (EmbeddingConfig): every kind, and no other."),
    ]
    request_seconds: Annotated[
        int,
        Field(
            alias="requestSeconds",
            description="How long each request has, counted from when it is sent and not from when its batch began. Asking a busy provider again is within it.",
        ),
    ]
    busy: EmbeddingRequestsBusy
    start_again: Annotated[
        int,
        Field(
            alias="startAgain",
            description="How many times, at most, a starting service asks again a provider that answered 404, taken to be still fetching the model, or could not be reached, taken to be still starting: within the time the service has to start.",
        ),
    ]


class InferenceLimits(WireModel, frozen=True):
    """
    A model's ceilings as its engine has learned them: from the provider itself where the provider states them (WORKER-SERVICE.md: Ollama's /api/show, M2; Anthropic's Models API, M5; Google's models.get, M6; the window of Together's model list, M8), and otherwise from the model catalogue the service's document names (B4): all of an OpenAI model's (M7), and what a Together model writes and the most input it takes. contextTokens is the most input a model takes, and maxOutputTokens the most it writes. Ollama has one window for both and no separate ceiling on either, so it reports the window as both: maxOutputTokens === contextTokens is read as a shared window.
    """

    context_tokens: Annotated[
        int,
        Field(
            alias="contextTokens",
            description="The most input the model takes, in tokens. Ollama: its window, which what it writes shares. OpenAI and Together: the window too, where nothing states that the model takes less input than that.",
        ),
    ]
    max_output_tokens: Annotated[
        int,
        Field(
            alias="maxOutputTokens",
            description="Maximum output tokens per generation. Equal to contextTokens when the provider has a single shared window.",
        ),
    ]
    accepts_temperature: Annotated[
        bool | None,
        Field(
            alias="acceptsTemperature",
            description="Whether this engine accepts a caller-supplied sampling temperature (Anthropic: false, since under version 2026-10-21 of its API, which every request of an Anthropic engine names, the provider refuses a temperature on every model, WORKER-SERVICE.md M5; Ollama: always true, M2; Google, OpenAI and Together: what the model catalogue says, M6 to M8). Consumers treat only an explicit false as 'hide temperature controls' — absence means no claim.",
        ),
    ] = None


class EngineLimits(WireModel, frozen=True, extra="forbid"):
    """
    The discovered limits of one engine.
    """

    engine: Engine
    limits: InferenceLimits


class EngineWithLimits(WireModel, frozen=True, extra="forbid"):
    """
    One of the knowledge base's engines as a client joins it: the entry `browse:engines-result` names, with the inference limits the service holding its credentials reported. A client asks each such service for its limits; an engine no service reported has no `limits`.
    """

    engine: Engine
    limits: InferenceLimits | None = None


EnginesWithLimits = NewType("EnginesWithLimits", list[EngineWithLimits])
"""
The knowledge base's engines, in the order `browse:engines-result` names them, each with the limits reported for it.
"""


class EnrichedResourceEvent(StoredEventResponse, frozen=True):
    """
    Wire format for persisted events delivered over the bus SSE stream (GET /bus/subscribe). Extends StoredEventResponse with optional enrichment fields the EventStore populates from the materialized view at publish time (persistence → view → enrich → notification). Subscribers read the enrichment fields directly to update local caches without an additional fetch.
    """

    annotation: Annotated[
        Annotation | None,
        Field(
            description="Populated for events that mutate an annotation (mark:added, mark:body-updated, mark:removed). Carries the post-materialization annotation as it exists in the view, so subscribers can update local caches in-place without refetching. Absent for events that don't touch annotations."
        ),
    ] = None


class EntityTagChangedPayload(WireModel, frozen=True):
    """
    Payload for mark:entity-tag-added and mark:entity-tag-removed domain events
    """

    entity_type: Annotated[str, Field(alias="entityType")]


class EntityTypeAddedPayload(WireModel, frozen=True):
    """
    Payload for frame:entity-type-added domain event, in the vocabulary's stream: no resourceId, and its fan-out is global to the KB.
    """

    entity_type: Annotated[str, Field(alias="entityType")]


class EntityTypesProjection(WireModel, frozen=True, extra="forbid"):
    """
    The knowledge base's entity-type vocabulary: `entityTypes` of definitions/tables/archivist/derived.ml, the sum of the `frame:entity-type-added` events. Written as JSON indented by two spaces.
    """

    entity_types: Annotated[list[str], Field(alias="entityTypes", description="Every entity type added, each once, sorted.")]


class Envelope(WireModel, frozen=True, extra="forbid"):
    """
    What a frame carries beside its channel and its payload, as an emitter gives it: BusFrame's correlation id, and the scope it is published on, each absent when the frame carries none.
    """

    correlation_id: Annotated[
        str | None,
        Field(alias="correlationId", description="The request this frame answers. Present on correlated replies; absent otherwise."),
    ] = None
    scope: Annotated[ResourceId | None, Field(description="The resource scope to publish the frame on; absent to publish on none.")] = None


class ErrorResponse(WireModel, frozen=True):
    """
    The body of every error the gateway answers, whatever the status and whatever the route — including a path it does not serve.
    """

    error: Annotated[str, Field(description="What went wrong, in a sentence.")]
    code: Annotated[str | None, Field(description="A machine-readable class, when the route defines one.")] = None
    hint: Annotated[str | None, Field(description="What the caller can do about it, when there is something to say.")] = None
    details: JsonValue | None = None


class ErrorsCodesBusRequestCodesItem(WireModel, frozen=True, extra="forbid"):
    code: Annotated[str, Field(description="The code, as every SDK names it.")]
    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]
    wire: Annotated[
        CommandErrorCode | None,
        Field(
            description="Machine-readable failure class, for consumers that must BRANCH on why a command failed rather than log it. Optional and deliberately sparse: absent means 'no class declared', and every existing failure stays that way. An enum rather than a free string so the vocabulary has an owner — an unconstrained code is a mirror with no gate, and adding one should be a deliberate spec change. `message` remains the human-readable text and is unaffected. Members: `peer-unavailable` — the channel this command was sent on has no subscriber, i.e. the service that answers it has not connected yet, or it could not reach or write what it needs for an answer: the record, or its own store. Transient by nature, which is what distinguishes it from a refusal: retrying is the correct response. `not-found` — what this command named is not here: a resource, or an annotation on one, that this knowledge base as the Archivist holds it does not have, or a job the queue has no record of. A verdict, not a symptom, so unlike `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it is never the answer of a view that is missing or behind, so a consumer may act destructively on that one (the SDK deletes a restored tab). Absence is not denial: a future 'exists, but not for you' must travel as its own code, never as this one. `not-registered` — a `job:claim` for a worker that its account has not registered, or no longer. Registering again mends it. `none-pending` — a declined claim, not an error: the queue has no job that the worker takes. Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to do until a job is announced'. Emitted by `job:claim` only."
        ),
    ] = None


class ErrorsCodesBusRequest(WireModel, frozen=True, extra="forbid"):
    """
    Why a bus request did not resolve.
    """

    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]
    unrecognized_failure: Annotated[str, Field(alias="unrecognizedFailure", description="The code, as every SDK names it.")]
    codes: Annotated[
        list[ErrorsCodesBusRequestCodesItem],
        Field(description="Each code, and the wire's `CommandError.code` it restates, where it restates one."),
    ]


type LimitRefusalValueCode = Annotated[
    Literal["streams", "emit-rate", "unanswered-requests", "capacity", "refusal-rate"],
    Field(
        description="`streams`: the principal already holds as many streams as its coefficient of `x-xynolog-limits.streamsPerPrincipal` allows. `emit-rate`: the principal's emits have used its bucket, whose rate and burst are its coefficient of `x-xynolog-limits.emitsPerPrincipal`, per gateway process. `unanswered-requests`: the client already awaits as many replies as `BusSubscribeRequest.pendingReplies` may name. `capacity`: the gateway holds as many queued bytes as it can. `refusal-rate`: the request's credential was refused, and the requests its holder has had refused have used their allowance; it answers only a request whose token has already failed verification, so it says what a 401 says, and a client that can renew its token renews it and sends the request again rather than waiting (contract/TRANSPORT-CONTRACT.md § A refused credential)."
    ),
]


class ErrorsCodesTransportCodesItemStatusLimitRefusalsItem(WireModel, frozen=True, extra="forbid"):
    status: HttpStatus
    code: LimitRefusalValueCode


class ErrorsCodesTransportCodesItemStatus(WireModel, frozen=True, extra="forbid"):
    """
    A code read from one HTTP status.
    """

    code: Annotated[str, Field(description="The code, as every SDK names it.")]
    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]
    status: HttpStatus
    limit_refusals: Annotated[
        list[ErrorsCodesTransportCodesItemStatusLimitRefusalsItem] | None,
        Field(
            alias="limitRefusals",
            description="The limit refusals read as this code and not as the code of their status: each a status and the LimitRefusal `code` it carries, as a row of definitions/tables/gateway/messages.ml states them.",
        ),
    ] = None


class ErrorsCodesTransportCodesItemStatusFrom(WireModel, frozen=True, extra="forbid"):
    """
    A code read from every HTTP status at or above one.
    """

    code: Annotated[str, Field(description="The code, as every SDK names it.")]
    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]
    status_from: Annotated[HttpStatus, Field(alias="statusFrom")]


class ErrorsCodesTransportCodesItemNoStatus(WireModel, frozen=True, extra="forbid"):
    """
    A code no HTTP status is read as.
    """

    code: Annotated[str, Field(description="The code, as every SDK names it.")]
    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]


type ErrorsCodesTransportCodesItem = (
    ErrorsCodesTransportCodesItemStatus | ErrorsCodesTransportCodesItemStatusFrom | ErrorsCodesTransportCodesItemNoStatus
)


class ErrorsCodesTransport(WireModel, frozen=True, extra="forbid"):
    """
    The transport-neutral failure vocabulary.
    """

    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]
    unclassified: Annotated[str, Field(description="The code, as every SDK names it.")]
    codes: Annotated[list[ErrorsCodesTransportCodesItem], Field(description="Each code, and the HTTP statuses it is read from.")]


class ErrorsCodesJobCodesItem(WireModel, frozen=True, extra="forbid"):
    code: Annotated[str, Field(description="The code, as every SDK names it.")]
    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]


class ErrorsCodesJob(WireModel, frozen=True, extra="forbid"):
    """
    A vocabulary that states nothing of its codes but each one's docs: here, why a job its client follows ended without a result.
    """

    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]
    codes: list[ErrorsCodesJobCodesItem]


class ErrorsCodesControlCodesItem(WireModel, frozen=True, extra="forbid"):
    code: Annotated[str, Field(description="The code, as every SDK names it.")]
    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]
    rpc: Annotated[
        int, Field(description="The JSON-RPC error's code an answer carries it under: a number of definitions/tables/control/rpc_codes.ml.")
    ]
    retryable: Annotated[
        bool,
        Field(
            description="Whether the same request can succeed sent again unchanged, once something outside it changes (contract/LAUNCHER-CONTROL.md E3): what ErrorData's retryable says of it when it is answered under its rpc. Under a code of definitions/tables/control/rpc_codes.ml that states its data, the data is that row's."
        ),
    ]


class ErrorsCodesControl(WireModel, frozen=True, extra="forbid"):
    """
    Why a request of the launcher's control API failed: each code, the JSON-RPC code an answer carries it under, and whether a request that fails with it is retryable.
    """

    docs: Annotated[str, Field(description="Its documentation, in prose: what a generated type or member says of it.")]
    codes: list[ErrorsCodesControlCodesItem]


class ErrorsCodes(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/errors/codes.ml: the error codes a Xynolog client reports, in one vocabulary for each kind of failure.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    bus_request: Annotated[ErrorsCodesBusRequest, Field(alias="busRequest")]
    transport: ErrorsCodesTransport
    job: ErrorsCodesJob
    session: Annotated[
        ErrorsCodesJob,
        Field(
            description="A vocabulary that states nothing of its codes but each one's docs: here, why a job its client follows ended without a result."
        ),
    ]
    sign_in: Annotated[
        ErrorsCodesJob,
        Field(
            alias="signIn",
            description="A vocabulary that states nothing of its codes but each one's docs: here, why a job its client follows ended without a result.",
        ),
    ]
    kb_identity: Annotated[
        ErrorsCodesJob,
        Field(
            alias="kbIdentity",
            description="A vocabulary that states nothing of its codes but each one's docs: here, why a job its client follows ended without a result.",
        ),
    ]
    span_refusal: Annotated[
        ErrorsCodesJob,
        Field(
            alias="spanRefusal",
            description="A vocabulary that states nothing of its codes but each one's docs: here, why a job its client follows ended without a result.",
        ),
    ]
    control: ErrorsCodesControl


class Expected(WireModel, frozen=True, extra="forbid"):
    """
    What a person believed they were signing in to: the did and the name of the row they clicked, or of the entry they signed in to again.
    """

    did: Annotated[KbDid, Field(description="The did they believed it has.")]
    name: Annotated[str | None, Field(description="The name they believed it has. Absent when they had none.")] = None


type ExtractionOutcome = Annotated[
    ExtractedText | ExtractionDeclined,
    Field(
        description="The full outcome of text extraction for one representation. Discriminated on `kind`: 'extracted' — the anchored text with its provenance; 'declined' — a named decline. ocrConfidence is extraction quality for operators, deliberately not anchor confidence.",
        discriminator="kind",
    ),
]


class JobFailedPayload(WireModel, frozen=True):
    """
    Payload for job:failed: an attempt ended without the work done, by its holder's word. The judgments are kept beside the words, since nobody can work them out of the words again.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    job_type: Annotated[JobType, Field(alias="jobType")]
    yields: Annotated[JobYield | None, Field(description="What the job yields. On a `yield` job, and on no other.")] = None
    annotation_id: Annotated[
        AnnotationId | None,
        Field(
            alias="annotationId",
            description="The annotation the job is about: that of a `yield` job whose context is focused on one. Absent for any other.",
        ),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What whoever sent the request this event records did that with, each thing by its name: their own word, which nothing checks. It stands here because the event's own `userId` is the dispatcher's. Absent when they said nothing."
        ),
    ] = None
    attempt: Annotated[JobAttempt, Field(description="The attempt that is over.")]
    holder: Annotated[UserId, Field(description="The DID of whoever held the job.")]
    error: Annotated[str, Field(description="What went wrong, in words.")]
    failure_class: Annotated[FailureClass | None, Field(alias="failureClass")] = None
    will_retry: Annotated[
        bool,
        Field(
            alias="willRetry",
            description="Whether the job waits again, as the dispatcher decided. Without it a reader of the log cannot tell one job that is tried several times from several that failed.",
        ),
    ]
    made: Annotated[
        JobMade | None,
        Field(
            description="What was made for the job by then. The Archivist fills it in from the record, whatever the command said. Absent when a job that makes a resource or a text made none."
        ),
    ] = None


class FailedJobAppend(WireModel, frozen=True, extra="forbid"):
    """
    A `job:failed` to append.
    """

    type: Literal["job:failed"]
    payload: JobFailedPayload


JobError = NewType("JobError", str)
"""
What went wrong with a job, in words, for whoever asked for it. A client that has more to say cuts it to this.
"""


class FailedJobSettleCommand(WireModel, frozen=True, extra="forbid"):
    """
    Its holder says that they could not do a job. The dispatcher decides whether it is tried again.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    job_id: Annotated[JobId, Field(alias="jobId")]
    attempt: Annotated[JobAttempt, Field(description="The sender's attempt, which this ends.")]
    outcome: Literal["failed"]
    error: JobError
    failure_class: Annotated[FailureClass | None, Field(alias="failureClass")] = None
    completed_units: Annotated[
        list[str] | None,
        Field(
            alias="completedUnits",
            description="The units whose annotations are all recorded. A later attempt skips them. The queue adds them to those it has.",
        ),
    ] = None
    unit_cursors: Annotated[
        dict[str, UnitCursor] | None,
        Field(
            alias="unitCursors",
            description="The furthest each unit begun got, keyed by unit, with what it had counted there. A unit named in `completedUnits` is stated here too, by the cursor it ended at. A cursor never says a unit is finished; only `completedUnits` does. The queue keeps the furthest of each unit, so one that is said late moves none backward.",
        ),
    ] = None


type FrameRefusalReason = Annotated[
    Literal["lacks", "malformed"],
    Field(
        description="Why a reader refused a frame, for its first fault: `lacks`, a member it lacks; `malformed`, a member that is not of its shape. A reader's rule (definitions/tables/bus/frame_cases.ml)."
    ),
]


class Fault(WireModel, frozen=True, extra="forbid"):
    """
    The first fault a value has as its schema allows: where it is, and why (contract/TRANSPORT-CONTRACT.md § Identity). What a refusal of a frame, a payload or an answer names.
    """

    member: Annotated[
        str,
        Field(
            description="The way from the value to its first fault: the names of the members it is within, and its own, joined by dots; empty for the value itself."
        ),
    ]
    reason: Annotated[FrameRefusalReason, Field(description="Why it is at fault.")]


type FollowerFollowingSweep = Annotated[
    Literal["pending", "running", "done", "due"],
    Field(
        description="The latest sweep's phase: `pending` before its stream first opens, `running`, `done`, or `due` where the record could not be listed and the sweep is tried again."
    ),
]


class FollowerFollowing(WireModel, frozen=True, extra="forbid"):
    """
    How far a follower of the record has followed it, as every follower says it at its health port (WEAVER.md § Health, SMELTER.md § Health).
    """

    sweep: FollowerFollowingSweep
    stopped: Annotated[int, Field(description="How many resources' logs a failed taking has stopped until the next sweep.")]
    refused: Annotated[int, Field(description="How many events it refused as recorded since it started.")]
    stream_drops: Annotated[int, Field(alias="streamDrops", description="How many times its stream has dropped since it started.")]


class FrameAddEntityTypeCommand(WireModel, frozen=True):
    """
    Bus command to add a new entity type to the KB's vocabulary. Carried on the `frame:add-entity-type` channel — Frame is the schema-layer flow that owns vocabulary writes.
    """

    tag: str
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None


class FrameAddOkResponse(WireModel, frozen=True):
    """
    What the command did to the KB's vocabulary.
    """

    changed: Annotated[
        bool,
        Field(
            description="Whether the vocabulary changed. False when it had the entity type, or an equal tag schema under the same id: nothing was recorded, and no event follows."
        ),
    ]


class FrameAddOk(WireModel, frozen=True):
    """
    Success reply to a command that adds to the KB's vocabulary, matched to the originating command by correlationId.
    """

    response: FrameAddOkResponse


class FrameAddTagSchemaCommand(WireModel, frozen=True):
    """
    Bus command to register a tag schema with the KB's runtime registry. Carried on the `frame:add-tag-schema` channel — Frame is the schema-layer flow that owns vocabulary writes. Most-recent registration of a given `schema.id` wins; the projection reflects the latest content. Identical re-registrations are silent; differing content overwrites and logs a warning.
    """

    schema_: Annotated[TagSchema, Field(alias="schema")]
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None


class FrameRefusal(WireModel, frozen=True, extra="forbid"):
    """
    A frame refused, given to its readers in its place: by its transport, for its first fault as BusFrame, or by its channel's typed read, for its payload's first fault as its channel's (contract/TRANSPORT-CONTRACT.md § Frames). A transport's own, never on the wire.
    """

    channel: Annotated[str, Field(description="The channel the frame names.")]
    member: Annotated[str, Field(description="The way from the frame to its first fault; a fault of its payload is within `payload`.")]
    reason: Annotated[FrameRefusalReason, Field(description="Why it is at fault.")]
    payload: JsonValue | None = None
    scope: Annotated[ResourceId | None, Field(description="The resource whose scope it was delivered on; absent when it names none.")] = (
        None
    )
    correlation_id: Annotated[
        str | None,
        Field(
            alias="correlationId",
            description="The frame's correlation id, when it carries one BusFrame allows: a request awaiting the reply it names is told of the refusal at once.",
        ),
    ] = None


class GatewayConfigIdentity(WireModel, frozen=True, extra="forbid"):
    """
    The issuer this knowledge base trusts.
    """

    issuer: Annotated[str, Field(description="The issuer URL, exactly as tokens carry it in `iss`.")]
    subject_claim: Annotated[
        str, Field(alias="subjectClaim", description="The claim a person's DID is built from: `did:web:<domain>:users:<its value>`.")
    ]


class ServiceAddress(WireModel, frozen=True, extra="forbid"):
    """
    The host and port a service listens at.
    """

    host: str
    port: int


class GatewayConfigSignal(WireModel, frozen=True, extra="forbid"):
    """
    The signal plane: `in-process`, one gateway on its own fabric; or `nats`, the fabric every replica on one broker shares, which requires `servers` and a broker with JetStream.
    """

    type: GatewayConfigSignalType
    servers: Annotated[
        str | None, Field(description="The broker's address (`host:port`, or several, comma-separated). Required for `nats`.")
    ] = None
    user_env: Annotated[
        str | None, Field(alias="userEnv", description="The environment variable holding the broker user, when the broker requires one.")
    ] = None
    password_env: Annotated[
        str | None,
        Field(alias="passwordEnv", description="The environment variable holding the broker password, when the broker requires one."),
    ] = None


class GatewayConfigCapacity(WireModel, frozen=True, extra="forbid"):
    """
    What this gateway process can hold, from the memory its deployment gives it. `queuedBytes`: the bytes queued for all its streams together; at it, a new stream is refused with 503 (`AtCapacity`, code `capacity`) until the queues drain — each stream's own bound is `x-xynolog-limits.pendingWriteBytes`. `connections`: the connections it holds open at once; one past it is closed unanswered. The launcher derives both from the memory it gives the gateway's container.
    """

    queued_bytes: Annotated[int, Field(alias="queuedBytes")]
    connections: int


class GatewayConfig(WireModel, frozen=True, extra="forbid"):
    """
    Everything the gateway reads at boot: nothing in it is defaulted by the gateway. The launcher writes it for the gateway it starts — from the knowledge base's committed identity and its stack documents — and a gateway started any other way is given the same document at the path its `--config` flag names (the image passes `/etc/xynolog/gateway.json`). Started without `--config`, or with a path that names no file, the gateway refuses to start and says which. Secrets are never values here: a field that needs one names the environment variable holding it. The gateway's other inputs are the environment variables definitions/tables/service_environment/variables.ml lists for it, and the ones this document names. A document that is not this schema's is refused at boot, by its first fault (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
    """

    kb: KbIdentity
    port: Annotated[int, Field(description="The port the gateway listens on, on every address the host has: IPv4 and IPv6.")]
    public_url: Annotated[
        str,
        Field(
            alias="publicUrl", description="The URL clients reach this gateway at: the `servers` entry of the OpenAPI document it serves."
        ),
    ]
    identity: GatewayConfigIdentity
    archivist: Annotated[ServiceAddress, Field(description="Where the Archivist listens.")]
    signal: GatewayConfigSignal
    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    log_format: Annotated[LogFormat, Field(alias="logFormat")]
    capacity: GatewayConfigCapacity


type GatewayMediaTokenHeaderAlg = Literal["HS256"]

type GatewayMediaTokenHeaderTyp = Literal["JWT"]


class GatewayMediaTokenHeader(WireModel, frozen=True, extra="forbid"):
    """
    Its JOSE header, exactly.
    """

    alg: GatewayMediaTokenHeaderAlg
    typ: GatewayMediaTokenHeaderTyp


type GatewayMediaTokenClaimsPurpose = Literal["media"]

type GatewayMediaTokenClaimsIss = Literal["{domain}"]

type GatewayMediaTokenClaimsSub = Literal["{resourceId}"]

type GatewayMediaTokenClaimsChecksum = Literal["{checksum}"]


class GatewayMediaTokenClaims(WireModel, frozen=True, extra="forbid"):
    """
    Its claims beside `iat` and `exp`, each filled as the table says.
    """

    purpose: GatewayMediaTokenClaimsPurpose
    iss: GatewayMediaTokenClaimsIss
    sub: GatewayMediaTokenClaimsSub
    checksum: GatewayMediaTokenClaimsChecksum


class GatewayMediaToken(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/gateway/media_token.ml: what a media token is.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    header: GatewayMediaTokenHeader
    claims: GatewayMediaTokenClaims
    lifetime_seconds: Annotated[int, Field(alias="lifetimeSeconds", description="`exp` less `iat`.")]


class GatewayMessagesMessagesItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    status: HttpStatus
    code: Annotated[
        str | None,
        Field(
            description="Its `code`, where it carries one: a LimitRefusal's, or the transport code definitions/tables/errors/codes.ml names for its status."
        ),
    ] = None
    situation: Annotated[str, Field(description="When the gateway answers it, and what fills each `{name}` of its texts.")]
    error: Annotated[
        str, Field(description="Its text. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies.")
    ]
    hint: Annotated[str | None, Field(description="Its `hint`, where it carries one.")] = None


class GatewayMessagesFailuresItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    code: Annotated[str, Field(description="Its `code`.")]
    situation: Annotated[str, Field(description="When the gateway answers it, and what fills each `{name}` of its texts.")]
    message: Annotated[
        str, Field(description="Its text. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies.")
    ]


class GatewayMessagesChallenges(WireModel, frozen=True, extra="forbid"):
    """
    The `WWW-Authenticate` of a 401.
    """

    no_credential: Annotated[
        str,
        Field(
            alias="noCredential",
            description="For a request that presents no credential. The challenge. `{origin}` is the origin the Unauthorized response names: `http://` and the request's `Host`, or, for a request that names none, the gateway's `publicUrl`.",
        ),
    ]
    refused: Annotated[
        str,
        Field(
            description="For a request whose credential, a bearer token or a media token, is refused. The challenge. `{origin}` is the origin the Unauthorized response names: `http://` and the request's `Host`, or, for a request that names none, the gateway's `publicUrl`."
        ),
    ]


class GatewayMessages(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/gateway/messages.ml: the words of the gateway's own refusals.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    messages: Annotated[list[GatewayMessagesMessagesItem], Field(description="Each refusal the gateway makes itself.")]
    failures: Annotated[
        list[GatewayMessagesFailuresItem],
        Field(description="Each failure frame the gateway delivers itself, on the stream of the client whose request it answers."),
    ]
    challenges: GatewayMessagesChallenges


class GatewayResponseHeadersEveryItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="A header's name, as HTTP spells it; a receiver reads it in any case.")]
    value: Annotated[str, Field(description="Its value, exactly.")]


class GatewayResponseHeadersPreflightHeadersItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="A header's name, as HTTP spells it; a receiver reads it in any case.")]
    value: Annotated[str, Field(description="Its value, exactly.")]


class GatewayResponseHeadersPreflightEchoesItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="A header's name, as HTTP spells it; a receiver reads it in any case.")]
    of: Annotated[str, Field(description="The request's header whose value it carries.")]


class GatewayResponseHeadersPreflight(WireModel, frozen=True, extra="forbid"):
    """
    How the gateway answers an `OPTIONS` request.
    """

    status: HttpStatus
    headers: Annotated[
        list[GatewayResponseHeadersPreflightHeadersItem],
        Field(description="Each header it carries beside those of `every`, and its value."),
    ]
    echoes: Annotated[
        list[GatewayResponseHeadersPreflightEchoesItem],
        Field(description="Each header it carries when the request carries the header it echoes, with that header's value."),
    ]
    vary: Annotated[str, Field(description="The value of the `Vary` it carries when it echoes a header: the request headers it echoes.")]


class GatewayResponseHeaders(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/gateway/response_headers.ml: the headers on every response the gateway sends.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    every: Annotated[list[GatewayResponseHeadersEveryItem], Field(description="Each header every response carries, and its value.")]
    request_id: Annotated[str, Field(alias="requestId", description="The header that names the request.")]
    absent: Annotated[list[str], Field(description="Each header no response carries.")]
    preflight: GatewayResponseHeadersPreflight


class GatherAnnotationComplete(WireModel, frozen=True):
    """
    Completion payload emitted on the gather:annotation-complete bus channel when annotation context gathering finishes.
    """

    annotation_id: Annotated[
        AnnotationId, Field(alias="annotationId", description="Branded AnnotationId of the annotation whose context was gathered")
    ]
    response: Annotated[
        GatheredContext, Field(description="The gathered annotation context (unified GatheredContext, focus.kind:'annotation')")
    ]


class GatherAnnotationOptions(WireModel, frozen=True):
    """
    Optional configuration for an annotation-focus gather, which windows text around a mark. Distinct from the resource-focus options (depth / maxResources / includeContent / includeSummary), which traverse the resource graph.
    """

    include_source_context: Annotated[
        bool | None, Field(alias="includeSourceContext", description="Whether to include source context in the gathered result")
    ] = None
    include_target_context: Annotated[
        bool | None, Field(alias="includeTargetContext", description="Whether to include target context in the gathered result")
    ] = None
    context_window: Annotated[
        int | None,
        Field(
            alias="contextWindow",
            description="How much of the text on each side of the annotation to include, counted in Unicode code points",
        ),
    ] = None


class GatherAnnotationRequest(WireModel, frozen=True):
    """
    Request payload sent on the gather:requested bus channel to gather context for an annotation.
    """

    annotation_id: Annotated[
        AnnotationId, Field(alias="annotationId", description="Branded AnnotationId of the annotation to gather context for")
    ]
    resource_id: Annotated[
        ResourceId, Field(alias="resourceId", description="Branded ResourceId of the resource the annotation belongs to")
    ]
    options: GatherAnnotationOptions | None = None


class GatherFailed(CommandError, frozen=True):
    """
    The payload of `gather:failed`: a CommandError that names the annotation whose context could not be gathered.
    """

    annotation_id: Annotated[AnnotationId, Field(alias="annotationId", description="The annotation the gather was asked for.")]


class GatherReferencedByRequest(WireModel, frozen=True):
    """
    Request for a page of the annotations elsewhere, and the conversations, that refer to a resource. The Librarian answers from the graph.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    motivation: Annotated[
        Motivation | None,
        Field(
            description="The one motivation the annotations answered have. A conversation has none, so where one is stated annotations alone are answered. Where none is, every annotation and every conversation that refers to the resource is."
        ),
    ] = None
    offset: Annotated[int | None, Field(description="How many of what refers to the resource are passed over before the page begins.")] = (
        None
    )
    limit: Annotated[int | None, Field(description="The most entries a page has.")] = None


type IncomingReference = Annotated[
    AnnotationReference | ConversationReference,
    Field(
        description="What refers to a resource from elsewhere: an annotation, or a conversation. Tell them apart by `kind`.",
        discriminator="kind",
    ),
]


class GetReferencedByResponse(WireModel, frozen=True):
    """
    One page of the annotations elsewhere, and the conversations, that refer to a resource.
    """

    referenced_by: Annotated[list[IncomingReference], Field(alias="referencedBy")]
    total: Annotated[
        int,
        Field(
            description="How many annotations and conversations refer to the resource in all, or annotations alone, of the motivation the request states, where it states one, and not only on this page."
        ),
    ]
    offset: Annotated[
        int, Field(description="How many of what refers to the resource were passed over before this page, as the request stated.")
    ]
    limit: Annotated[int, Field(description="The limit the page was made with.")]


class GatherReferencedByResult(WireModel, frozen=True):
    """
    A page of the annotations elsewhere that refer to a resource
    """

    response: GetReferencedByResponse


class GatherResourceComplete(WireModel, frozen=True):
    """
    Completion payload emitted on the gather:resource-complete bus channel when resource context gathering finishes.
    """

    resource_id: Annotated[
        ResourceId, Field(alias="resourceId", description="Branded ResourceId of the resource whose context was gathered")
    ]
    response: Annotated[
        GatheredContext, Field(description="The gathered resource context (unified GatheredContext, focus.kind:'resource')")
    ]


class GatherResourceFailed(CommandError, frozen=True):
    """
    The payload of `gather:resource-failed`: a CommandError that names the resource whose context could not be gathered.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="The resource the gather was asked for.")]


class GatherResourceOptions(WireModel, frozen=True, extra="forbid"):
    """
    What gathering the context of a resource is told beside the resource: GatherResourceRequestOptions, each member of which a caller may leave out. definitions/tables/client/surface.ml's `gather.resource` cases state what is sent for one left out.
    """

    depth: Annotated[
        int | None,
        Field(
            description="How many links out from the resource the knowledge graph reaches, nearest first: 1 is what the resource links to and what cites it, and each further link out adds what those link to and what cites them"
        ),
    ] = None
    max_resources: Annotated[
        int | None,
        Field(
            alias="maxResources",
            description="The most resources the context takes, the resource it is gathered around among them, and the most passages like it",
        ),
    ] = None
    include_content: Annotated[
        bool | None, Field(alias="includeContent", description="Whether to include resource content in the gathered result")
    ] = None
    include_summary: Annotated[
        bool | None, Field(alias="includeSummary", description="Whether to include resource summaries in the gathered result")
    ] = None
    exclude_entity_types: Annotated[
        list[str] | None,
        Field(
            alias="excludeEntityTypes",
            description="Entity types to exclude from the semantic recall built into this context (caller-supplied; e.g. a chat consumer passes ['Question'] so prior questions never ground answer generation). Optional; default none.",
        ),
    ] = None


class GatherResourceRequestOptions(WireModel, frozen=True):
    """
    Gathering configuration
    """

    depth: Annotated[
        int,
        Field(
            description="How many links out from the resource the knowledge graph reaches, nearest first: 1 is what the resource links to and what cites it, and each further link out adds what those link to and what cites them"
        ),
    ]
    max_resources: Annotated[
        int,
        Field(
            alias="maxResources",
            description="The most resources the context takes, the resource it is gathered around among them, and the most passages like it",
        ),
    ]
    include_content: Annotated[
        bool, Field(alias="includeContent", description="Whether to include resource content in the gathered result")
    ]
    include_summary: Annotated[
        bool, Field(alias="includeSummary", description="Whether to include resource summaries in the gathered result")
    ]
    exclude_entity_types: Annotated[
        list[str] | None,
        Field(
            alias="excludeEntityTypes",
            description="Entity types to exclude from the semantic recall built into this context (caller-supplied; e.g. a chat consumer passes ['Question'] so prior questions never ground answer generation). Optional; default none.",
        ),
    ] = None


class GatherResourceRequest(WireModel, frozen=True):
    """
    Request payload sent on the gather:resource-requested bus channel to gather context for a resource.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="Branded ResourceId of the resource to gather context for")]
    options: GatherResourceRequestOptions


class GatherSummaryRequest(WireModel, frozen=True):
    """
    Request to generate an AI summary of an annotation
    """

    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class GetAnnotationsResponse(WireModel, frozen=True):
    annotations: list[Annotation]
    total: Annotated[int, Field(description="Total number of annotations")]
    motivation: Annotated[Motivation | None, Field(description="Motivation filter applied (if any)")] = None


class GetResourceByTokenResponse(WireModel, frozen=True):
    source_resource: Annotated[ResourceDescriptor, Field(alias="sourceResource")]
    expires_at: Annotated[str, Field(alias="expiresAt", description="ISO 8601 timestamp when token expires")]


class GetResourceResponse(WireModel, frozen=True):
    """
    A resource's description, in JSON-LD: its descriptor, which lists its representations, and all its annotations.
    """

    resource: ResourceDescriptor
    annotations: Annotated[
        list[Annotation], Field(description="All annotations for the resource (highlights, references, assessments, etc.)")
    ]


type GivenTextKind = Annotated[
    Literal["instructions", "tool-definitions"],
    Field(
        description="Which text a model is given beside a conversation: its `instructions`, or its `tool-definitions`. Each is what the text's resource was made as."
    ),
]


class GivenTextUpload(WireModel, frozen=True):
    """
    The multipart upload of a text a model is given beside a conversation: its instructions, or the definitions of its tools. A client sends it to the gateway's `POST /given-texts`, which forwards it untouched to the Archivist's route of the same path. The same text is one resource, whoever sends it and for whichever conversation, so an upload says nothing else of it.
    """

    made_as: Annotated[GivenTextKind, Field(alias="madeAs")]
    file: Annotated[
        Binary,
        Field(
            description="The text, in UTF-8. Tool definitions are JSON, spelled in any way: the knowledge base keeps them as canonical JSON, so that the same tools are the same text."
        ),
    ]


class GraphCiter(WireModel, frozen=True, extra="forbid"):
    """
    A resource an annotation on which cites a knowledge graph's main resource.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    resource_name: Annotated[
        str, Field(alias="resourceName", description="Its node's label, or its id where the graph has no node for it.")
    ]


Neo4jUri = NewType("Neo4jUri", str)
"""
Where a Neo4j listens, and how it is reached: the scheme picks the connection. `bolt://` is Bolt (`bolt://host:7687`); `bolt+s://` is Bolt encrypted, with the server's certificate verified. There is no `bolt+ssc://`: a server's certificate is verified or the connection is refused, since encryption to a server nobody verified proves nothing about who answers. A private certificate authority is trusted through the system certificates of the container that connects. `http://` or `https://` is the server's Query API (`http://host:7474`). A service that speaks Bolt only refuses an HTTP address when it starts.
"""


class Neo4jGraphConfig(WireModel, frozen=True, extra="forbid"):
    """
    A graph kept in a Neo4j database.
    """

    type: Literal["neo4j"]
    uri: Neo4jUri
    username: Annotated[str, Field(description="The user the service connects as.")]
    password_env: Annotated[
        str,
        Field(
            alias="passwordEnv", description="The environment variable holding that user's password. The password is never a value here."
        ),
    ]
    database: Annotated[str, Field(description="Which of the server's databases holds the graph.")]


class JanusGraphConfig(WireModel, frozen=True, extra="forbid"):
    """
    A graph kept in a JanusGraph server, asked in Gremlin over HTTP, so the server must serve HTTP. No service has been run against one.
    """

    type: Literal["janusgraph"]
    host: Annotated[str, Field(description="The server's host.")]
    port: Annotated[int, Field(description="The port its Gremlin endpoint answers HTTP on.")]


class MemoryGraphConfig(WireModel, frozen=True, extra="forbid"):
    """
    A graph held in the memory of the one process that is given it: for a test. It cannot be shared between processes, so a service that writes the graph for another to read, or reads what another wrote, refuses it.
    """

    type: Literal["memory"]


type GraphConfig = Annotated[
    Neo4jGraphConfig | JanusGraphConfig | MemoryGraphConfig,
    Field(
        description="The graph database a service writes or reads, and what that kind of database needs to be reached: one of the kinds `xynolog-graph` has a store for, told apart by `type`. A secret is never a value here: a database's password is named by the environment variable that holds it.",
        discriminator="type",
    ),
]


class GraphConnection(WireModel, frozen=True, extra="forbid"):
    """
    An edge out of a knowledge graph's main resource that is no citation, and the node at its other end.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    resource_name: Annotated[
        str,
        Field(
            alias="resourceName",
            description="The name of the edge's target: its node's label, or its id where the graph has no node for it.",
        ),
    ]
    entity_types: Annotated[
        list[str],
        Field(alias="entityTypes", description="The entity types of the target's node, none where it has no node or its node states none."),
    ]
    bidirectional: Annotated[bool, Field(description="The edge's flag, false where it states none.")]


class GraphSchemaNodesResource(WireModel, frozen=True, extra="forbid"):
    """
    A kind of node: its label, the codec row it holds, the property it is one of its kind by, and the properties a reader finds one by.
    """

    label: Annotated[str, Field(description="Its label.")]
    row: Annotated[
        str | None,
        Field(
            description="The part of definitions/tables/graph/codec_cases.ml whose `properties` and `json` are the node's properties. A node without one holds its key alone."
        ),
    ] = None
    key: Annotated[str, Field(description="The property no two nodes of its kind share.")]
    lookups: Annotated[list[str], Field(description="The properties other than its key that a reader finds a node of its kind by.")]


class GraphSchemaNodes(WireModel, frozen=True, extra="forbid"):
    """
    Each kind of node the graph holds.
    """

    resource: GraphSchemaNodesResource
    annotation: Annotated[
        GraphSchemaNodesResource,
        Field(
            description="A kind of node: its label, the codec row it holds, the property it is one of its kind by, and the properties a reader finds one by."
        ),
    ]
    entity_type: Annotated[
        GraphSchemaNodesResource,
        Field(
            alias="entityType",
            description="A kind of node: its label, the codec row it holds, the property it is one of its kind by, and the properties a reader finds one by.",
        ),
    ]
    conversation: Annotated[
        GraphSchemaNodesResource,
        Field(
            description="A kind of node: its label, the codec row it holds, the property it is one of its kind by, and the properties a reader finds one by."
        ),
    ]
    turn: Annotated[
        GraphSchemaNodesResource,
        Field(
            description="A kind of node: its label, the codec row it holds, the property it is one of its kind by, and the properties a reader finds one by."
        ),
    ]


class GraphSchemaRelationshipsBelongsTo(WireModel, frozen=True, extra="forbid"):
    """
    A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says.
    """

    type: Annotated[str, Field(description="Its type.")]
    from_: Annotated[str, Field(alias="from", description="The kind of node it goes from, by its name under `nodes`.")]
    to: Annotated[str, Field(description="The kind of node it goes to, by its name under `nodes`.")]
    says: Annotated[str, Field(description="What one says.")]


class GraphSchemaRelationships(WireModel, frozen=True, extra="forbid"):
    """
    Each kind of relationship the graph holds.
    """

    belongs_to: Annotated[GraphSchemaRelationshipsBelongsTo, Field(alias="belongsTo")]
    references: Annotated[
        GraphSchemaRelationshipsBelongsTo,
        Field(description="A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says."),
    ]
    tagged_as: Annotated[
        GraphSchemaRelationshipsBelongsTo,
        Field(
            alias="taggedAs",
            description="A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says.",
        ),
    ]
    part_of: Annotated[
        GraphSchemaRelationshipsBelongsTo,
        Field(
            alias="partOf",
            description="A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says.",
        ),
    ]
    comes_after: Annotated[
        GraphSchemaRelationshipsBelongsTo,
        Field(
            alias="comesAfter",
            description="A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says.",
        ),
    ]
    has_message: Annotated[
        GraphSchemaRelationshipsBelongsTo,
        Field(
            alias="hasMessage",
            description="A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says.",
        ),
    ]
    was_given: Annotated[
        GraphSchemaRelationshipsBelongsTo,
        Field(
            alias="wasGiven",
            description="A kind of relationship: its type, the kind of node it goes from and the kind it goes to, and what it says.",
        ),
    ]


class GraphSchemaStub(WireModel, frozen=True, extra="forbid"):
    """
    What a relationship goes to and the graph has not been given yet: a node of its kind that holds its key and the marker, `true`, and nothing else. A node without the marker is no stub.
    """

    node: Annotated[str, Field(description="The kind of node a stub is, by its name under `nodes`.")]
    marker: Annotated[str, Field(description="The property that marks a stub.")]


class GraphSchema(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/graph/schema.ml: the shape of the graph a store keeps, as a reader of the store finds it.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    nodes: GraphSchemaNodes
    relationships: GraphSchemaRelationships
    stub: GraphSchemaStub


class HealthResponse(WireModel, frozen=True):
    """
    Liveness: the process is up and serving. It asks nothing of the Archivist or the broker — a gateway that cannot reach them refuses to start, so one that answers here got past both at boot.
    """

    status: str
    message: str
    version: str
    timestamp: str


class HeldJobRecord(WireModel, frozen=True, extra="forbid"):
    """
    The job a worker holds, as its claim hands it: read from the job that `job:claimed` carries, its attempt, its metadata's id, type, units, cursors and retries, and its params, with the resource they name and with the `context` that stands beside a job that yields a resource. A unit the job has not reached is no member of `completedUnits` and no key of `unitCursors`.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    job_type: Annotated[JobType, Field(alias="jobType")]
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    params: JobParams
    attempt: Annotated[
        JobAttempt, Field(description="The attempt in which the worker holds it. Everything it says or writes for the job names it.")
    ]
    completed_units: Annotated[
        list[str],
        Field(alias="completedUnits", description="The units a worker has finished, merged across checkpoints and failures as a set."),
    ]
    unit_cursors: Annotated[
        dict[str, UnitCursor],
        Field(
            alias="unitCursors",
            description="The furthest each unit begun got, keyed by unit, with what it had counted there. A finished unit keeps its cursor: where it ended, and its final counts.",
        ),
    ]
    retry_count: Annotated[int, Field(alias="retryCount")]
    max_retries: Annotated[
        int,
        Field(
            alias="maxRetries",
            description="How many transient failures the queue retries, which definitions/tables/jobs/budgets.ml states for each kind of job.",
        ),
    ]


class HeldJobStall(WireModel, frozen=True, extra="forbid"):
    """
    A held job that showed no activity for `heldJobStallMs` (contract/WORKER-CONTRACT.md V2): what a worker's claims say on `stalled`. What its host does then is the host's.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    job_type: Annotated[JobType, Field(alias="jobType")]
    held_since: Annotated[str, Field(alias="heldSince", description="When the worker was handed the job.")]
    last_activity_at: Annotated[
        str,
        Field(
            alias="lastActivityAt", description="When the job last showed activity: its claim, a progress report, a checkpoint or a commit."
        ),
    ]
    silent_for_ms: Annotated[int, Field(alias="silentForMs", description="How long it has shown none, in milliseconds.")]
    threshold_ms: Annotated[int, Field(alias="thresholdMs", description="The `heldJobStallMs` it was held to, in milliseconds.")]


class HostPort(WireModel, frozen=True, extra="forbid"):
    """
    Where somebody else's daemon listens.
    """

    host: Annotated[str, Field(description="A host name or address the stack's containers can reach.")]
    port: Annotated[int, Field(description="The port it listens on.")]


class IdentifiersKindsKindsItemAcceptsItem(WireModel, frozen=True, extra="forbid"):
    id: Annotated[str, Field(description="A string the kind's rule is asked about.")]
    why: Annotated[str, Field(description="What the case shows, in prose.")]


class IdentifiersKindsKindsItem(WireModel, frozen=True, extra="forbid"):
    schema_: Annotated[str, Field(alias="schema", description="The component under components/schemas that states the kind, by name.")]
    properties: Annotated[
        list[str],
        Field(
            description="The property names that always carry the kind: none when every name that carries it also carries something else."
        ),
    ]
    accepts: Annotated[list[IdentifiersKindsKindsItemAcceptsItem], Field(description="Strings the kind's rule takes.")]
    refuses: Annotated[list[IdentifiersKindsKindsItemAcceptsItem], Field(description="Strings the kind's rule does not take.")]


class IdentifiersKindsOthersItem(WireModel, frozen=True, extra="forbid"):
    property: Annotated[str, Field(description="A property named like an id.")]
    docs: Annotated[str, Field(description="What it carries instead.")]


class IdentifiersKinds(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/identifiers/kinds.ml: the kinds of id the protocol names, the properties that carry each, and the properties named like an id that carry something else.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    kinds: list[IdentifiersKindsKindsItem]
    others: list[IdentifiersKindsOthersItem]


class IdentityUser(WireModel, frozen=True, extra="forbid"):
    """
    An account in a knowledge base's launcher-managed identity realm. Passwords and tokens are never included.
    """

    email: Annotated[str, Field(description="The account's sign-in name, normally its email address.")]
    identity: Annotated[str, Field(description="The identity the account acts under in Xynolog.")]
    enabled: Annotated[bool, Field(description="Whether the identity provider currently allows this account to sign in.")]


class IdentityUseraddParams(WireModel, frozen=True, extra="forbid"):
    """
    Create one account in the launcher-managed Keycloak realm for a specific local knowledge base.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion")]
    target: LocalTarget
    email: Annotated[str, Field(description="The email address that will sign in to this knowledge base.")]
    password: Annotated[
        str | None,
        Field(
            description="The user's password. Secret: carried only in this local control request, never in progress, diagnostics, or persistent state."
        ),
    ] = None
    generate_password: Annotated[
        bool, Field(alias="generatePassword", description="Generate a random password in the launcher and return it once in the result.")
    ]


class IdentityUseraddResult(WireModel, frozen=True, extra="forbid"):
    """
    The created account's sign-in identity. A generated password is present only in this one answer and is not stored by the launcher.
    """

    email: Annotated[str, Field(description="The account's email address.")]
    identity: Annotated[str, Field(description="The identity the account acts under in Xynolog.")]
    created: Annotated[bool, Field(description="Whether a new account was created.")]
    generated_password: Annotated[
        str | None,
        Field(
            alias="generatedPassword",
            description="The generated password, returned once so the operator can share it with the user. Absent when the operator supplied the password.",
        ),
    ] = None


class IdentityUsersListParams(WireModel, frozen=True, extra="forbid"):
    """
    List accounts in one local knowledge base's launcher-managed Keycloak realm.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion")]
    target: LocalTarget


class IdentityUsersListResult(WireModel, frozen=True, extra="forbid"):
    """
    Accounts in the selected knowledge base's launcher-managed identity realm.
    """

    users: Annotated[list[IdentityUser], Field(description="Accounts, sorted by sign-in name.")]


WorkerName = NewType("WorkerName", str)
"""
What a worker is called: one to forty lower-case letters, digits and inner hyphens. It names one worker of a machine, its container there, and its account at each knowledge base it serves, whose issuer calls it by this name.
"""


class IdentityWorker(WireModel, frozen=True, extra="forbid"):
    """
    The account of a worker somebody else runs, in a knowledge base's launcher-managed identity realm. Its key is never included.
    """

    name: WorkerName
    identity: Annotated[str, Field(description="The identity the account acts under in Xynolog.")]
    enabled: Annotated[bool, Field(description="Whether the identity provider currently allows this account to sign in.")]


class IdentityWorkersGrantParams(WireModel, frozen=True, extra="forbid"):
    """
    Let a worker somebody else runs in to one local knowledge base's launcher-managed Keycloak realm, by the public half of its key.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: LocalTarget
    name: Annotated[
        WorkerName,
        Field(description="What the worker is called at this knowledge base. A name this machine's own worker has there is refused."),
    ]
    key: Annotated[
        str,
        Field(
            description="The public half of the worker's key, as xynolog worker key prints it on the machine that runs the worker: a JWK Set of one RSA key, or its PEM. A private key is refused, and nothing is registered."
        ),
    ]


class IdentityWorkersGrantResult(WireModel, frozen=True, extra="forbid"):
    """
    The account the worker was let in by, and what whoever runs it needs to have it serve this knowledge base: xynolog worker kb add takes the last three. None of it is secret.
    """

    worker: IdentityWorker
    created: Annotated[
        bool,
        Field(
            description="Whether the account is new. false: the name had one, which now holds this key, and the worker is the same one in the record."
        ),
    ]
    did: KbDid
    gateway: Annotated[str, Field(description="The base URL the knowledge base's documents state for its gateway.")]
    client_id: Annotated[str, Field(alias="clientId", description="The client the worker signs in as there.")]


class IdentityWorkersListParams(WireModel, frozen=True, extra="forbid"):
    """
    List the workers other people run that one local knowledge base's launcher-managed Keycloak realm lets in.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: LocalTarget


class IdentityWorkersListResult(WireModel, frozen=True, extra="forbid"):
    """
    The workers other people run that the selected knowledge base lets in. This machine's own are workers.list's.
    """

    workers: Annotated[list[IdentityWorker], Field(description="Their accounts, sorted by name.")]


class IdentityWorkersRevokeParams(WireModel, frozen=True, extra="forbid"):
    """
    Take back what identity.workers.grant gave.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: LocalTarget
    name: Annotated[WorkerName, Field(description="The worker, as this knowledge base calls it.")]


Image = NewType("Image", str)
"""
The container image a service runs, as a registry names it: `ghcr.io/xynolog/xynolog-gateway:26.12.0`.
"""

type StackApiVersion = Annotated[
    Literal["xynolog.org/v1alpha1"],
    Field(
        description="The group and version of Xynolog's kinds. The group names who defines a kind, under the domain the knowledge bases' DIDs use; which knowledge base a document is about is said inside it."
    ),
]

type InferenceKind = Literal["Inference"]


class Metadata(WireModel, frozen=True, extra="forbid"):
    """
    What names a document, as Kubernetes names an object. Documents refer to one another by `name`.
    """

    name: Annotated[
        str,
        Field(
            description="The document's name: lower-case letters, digits and `-`, beginning and ending with a letter or digit. It names the document, never the knowledge base."
        ),
    ]
    namespace: Annotated[str | None, Field(description="The Kubernetes namespace the document belongs in. The launcher reads none.")] = None
    labels: Annotated[dict[str, str] | None, Field(description="Kubernetes labels. The launcher reads none.")] = None
    annotations: Annotated[dict[str, str] | None, Field(description="Kubernetes annotations. The launcher reads none.")] = None


class SecretRef(WireModel, frozen=True, extra="forbid"):
    """
    A secret the document names and does not hold. The launcher hands it to the service that needs it, from where the reference says it is.
    """

    from_env: Annotated[
        str,
        Field(
            alias="fromEnv",
            description="The environment variable that holds the secret where the launcher runs. Unset, the start that needs it is refused.",
        ),
    ]


class Provider(WireModel, frozen=True, extra="forbid"):
    """
    How an inference provider is reached.
    """

    base_url: Annotated[
        str | None,
        Field(
            alias="baseURL",
            description="Where the provider's API is reached. Anthropic's own API, and the shared Ollama, are stated by no baseURL.",
        ),
    ] = None
    api_key: Annotated[SecretRef | None, Field(alias="apiKey")] = None


class InferenceSpec(WireModel, frozen=True, extra="forbid"):
    """
    The providers, and the engine for each job and each Librarian actor.
    """

    providers: Annotated[dict[InferenceProvider, Provider], Field(description="Each provider an engine names, and how it is reached.")]
    engines: Annotated[
        ArchivistEngines,
        Field(description="The engine each job is done with when software does it, and the engine each Librarian actor asks."),
    ]


class Inference(WireModel, frozen=True, extra="forbid"):
    """
    The engines a machine uses for a knowledge base: the providers it reaches, and the provider and model each job and each Librarian actor is done with. A knowledge base's repository may carry several, one for each provider, and a machine chooses one.
    """

    api_version: Annotated[StackApiVersion, Field(alias="apiVersion")]
    kind: InferenceKind
    metadata: Metadata
    spec: InferenceSpec


class InferenceLimitsRequest(WireModel, frozen=True):
    """
    Request for the inference limits of the engines the librarian holds a client for, on gather:limits-requested and match:limits-requested. Whoever runs a worker says the limits of its engine as it registers it (JobWorker).
    """


class InferenceLimitsResultResponse(WireModel, frozen=True):
    limits: list[EngineLimits]


class InferenceLimitsResult(WireModel, frozen=True):
    """
    The inference limits one service discovered for the engines it holds a client for. An engine whose discovery is currently unavailable is absent.
    """

    response: InferenceLimitsResultResponse


type InferenceProviderKeysProvidersValueKey = Annotated[
    Literal["always", "where-set", "never"],
    Field(
        description="Whether it takes a key. `always`: it takes one, and a client of it is not made without one. `where-set`: it takes one where whoever runs its server set one, and a client of it is made with one or without. `never`: it takes none, and a client of it is made without one."
    ),
]


class InferenceProviderKeysProvidersValue(WireModel, frozen=True, extra="forbid"):
    key: InferenceProviderKeysProvidersValueKey
    called: Annotated[
        str,
        Field(
            description="What the provider is called where a service's words name it, as its makers write its name: no two providers are called one name."
        ),
    ]


class InferenceProviderKeys(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/inference/provider_keys.ml: which inference providers take a key, and what each is called.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    providers: Annotated[
        dict[InferenceProvider, InferenceProviderKeysProvidersValue],
        Field(description="Each provider, by its name (InferenceProvider): every provider, and no other."),
    ]


class IssuedTokens(WireModel, frozen=True, extra="forbid"):
    """
    The tokens an issuer issued at the end of a sign-in.
    """

    access: Annotated[str, Field(description="The access token: short-lived, sent as a Bearer token.")]
    refresh: Annotated[str, Field(description="The refresh token: what renews the access token without another sign-in.")]


type IssuerKind = Literal["Issuer"]

MemoryLimit = NewType("MemoryLimit", str)
"""
The memory ceiling: a whole number of gigabytes or megabytes, `8G` or `512M`.
"""


class ResourcesLimits(WireModel, frozen=True, extra="forbid"):
    """
    The most a container may use.
    """

    memory: MemoryLimit


class Resources(WireModel, frozen=True, extra="forbid"):
    """
    What a container is given, in Kubernetes' spelling.
    """

    limits: ResourcesLimits


class Runner(WireModel, frozen=True):
    """
    Who runs a daemon: the launcher, from `image` with `resources`, or somebody else, reached at `external`. Exactly one of the two.
    """


class IssuerSpecDatabaseExternal(WireModel, frozen=True, extra="forbid"):
    """
    A database somebody else runs.
    """

    host: Annotated[str, Field(description="A host name or address the issuer can reach.")]
    port: Annotated[int, Field(description="The port it listens on.")]
    password: SecretRef


class IssuerSpecDatabase(Runner, frozen=True):
    """
    The database the issuer keeps its realms in.
    """

    type: Annotated[str, Field(description="The database's driver: `postgres`.")]
    name: Annotated[
        str,
        Field(
            description="The database the issuer keeps its realms in: a lowercase PostgreSQL identifier, as PostgreSQL itself names an unquoted one. On a PostgreSQL the launcher runs, the launcher creates it; on one somebody else runs (`external`), it must already exist there."
        ),
    ]
    user: Annotated[str, Field(description="The user the issuer signs in as.")]
    image: Image | None = None
    resources: Resources | None = None
    port: Annotated[
        int | None,
        Field(
            description="The port a PostgreSQL the launcher runs is published on, on this machine, where the issuer reaches it. One somebody else runs is reached at `external`."
        ),
    ] = None
    external: IssuerSpecDatabaseExternal | None = None


class IssuerSpec(WireModel, frozen=True, extra="forbid"):
    """
    The issuer, where it is published, and the database it keeps its realms in.
    """

    type: Annotated[str, Field(description="The issuer's driver: `keycloak`.")]
    image: Image
    resources: Resources
    port: Annotated[
        int,
        Field(
            description="The port the issuer is published on, on this machine: the origin of every realm's `iss`, so the one number wherever the issuer is reached."
        ),
    ]
    database: IssuerSpecDatabase


class Issuer(WireModel, frozen=True, extra="forbid"):
    """
    The issuer the launcher runs for the knowledge bases on a machine, with a realm for each, and the database it keeps their realms in. It belongs to no knowledge base, so its document is kept in the launcher's state home, in `stack/issuer.yaml`, not in a knowledge base's repository. A knowledge base trusts it by naming `shared`; one trusting somebody else's issuer names it at `external`.
    """

    api_version: Annotated[StackApiVersion, Field(alias="apiVersion")]
    kind: IssuerKind
    metadata: Metadata
    spec: IssuerSpec


class JobMetadata(WireModel, frozen=True, extra="forbid"):
    """
    What the dispatcher records about a job beside its parameters. `completedUnits` and `unitCursors` appear once a worker has checkpointed. `retryCount` counts the times the queue has put the job back to pending after a failure it classes as transient.
    """

    id: Annotated[
        JobId,
        Field(
            description="The job's id: `job-` followed by 32 lowercase hex digits, which are derived from what is asked for: by definitions/tables/jobs/id_cases.ml where somebody asked for the job, and by definitions/tables/steward/id_cases.ml where a `rule` did."
        ),
    ]
    type: JobType
    user_id: Annotated[
        UserId,
        Field(
            alias="userId",
            description="The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for.",
        ),
    ]
    rule: Annotated[JobRule | None, Field(description="The rule that asked for the job. Absent where somebody asked for it.")] = None
    asked_of: Annotated[
        UserId | None,
        Field(
            alias="askedOf",
            description="The DID of the one principal who may take the job: it was asked of them by name. Absent: anybody may.",
        ),
    ] = None
    created: Annotated[str, Field(description="When the job was created, as an ISO 8601 timestamp.")]
    revision: Annotated[
        int,
        Field(
            description="How many times the job has been written: 1 when it is created, and one more at every write after. Of two copies of a job, the one with the higher revision is the later, whichever arrived last."
        ),
    ]
    retry_count: Annotated[int, Field(alias="retryCount")]
    max_retries: Annotated[
        int,
        Field(
            alias="maxRetries",
            description="How many transient failures the queue retries, which definitions/tables/jobs/budgets.ml states for each kind of job.",
        ),
    ]
    completed_units: Annotated[
        list[str] | None,
        Field(alias="completedUnits", description="The units a worker has finished, merged across checkpoints and failures as a set."),
    ] = None
    unit_cursors: Annotated[
        dict[str, UnitCursor] | None,
        Field(
            alias="unitCursors",
            description="The furthest each unit begun got, keyed by unit, with what it had counted there. A finished unit keeps its cursor: where it ended, and its final counts.",
        ),
    ] = None


class JobLastAttempt(WireModel, frozen=True, extra="forbid"):
    """
    The last time a job was taken that is over: why the job waits again, or is being done again. It was given back, or it failed and is to be tried once more, and then `error` says why.
    """

    attempt: Annotated[JobAttempt, Field(description="Which it was.")]
    holder: Annotated[UserId, Field(description="The DID of whoever held the job in it.")]
    ended_at: Annotated[str, Field(alias="endedAt", description="When it ended, as an ISO 8601 timestamp.")]
    error: Annotated[JobError | None, Field(description="What went wrong. Absent when the job was given back.")] = None
    failure_class: Annotated[FailureClass | None, Field(alias="failureClass")] = None


class JobPending(WireModel, frozen=True, extra="forbid"):
    """
    A job that waits for somebody to take it.
    """

    status: Literal["pending"]
    metadata: JobMetadata
    params: JobParams
    last_attempt: Annotated[
        JobLastAttempt | None, Field(alias="lastAttempt", description="Absent while nobody has taken the job before.")
    ] = None


class JobProgressLoading(WireModel, frozen=True):
    """
    Loading the resource content.
    """

    code: Literal["loading"]


class JobProgressAnalyzing(WireModel, frozen=True):
    """
    Analyzing the content.
    """

    code: Literal["analyzing"]


class JobProgressAnalyzingTags(WireModel, frozen=True):
    """
    Analyzing the content against the tag schema.
    """

    code: Literal["analyzing-tags"]


class JobProgressGeneratingResource(WireModel, frozen=True):
    """
    The resource is being generated.
    """

    code: Literal["generating-resource"]


class JobProgressCreatingResource(WireModel, frozen=True):
    """
    Writing the generated resource.
    """

    code: Literal["creating-resource"]


class JobProgressCompleteGenerated(WireModel, frozen=True):
    """
    That a generation is written. Which resource it is, the job says once it is complete. `truncated` is the same bit `YieldJobDone.truncated` carries.
    """

    code: Literal["complete-generated"]
    truncated: Annotated[bool, Field(description="True when the work stopped at its length limit: the resource is cut off, not complete.")]


class JobProgressDetectingEntities(WireModel, frozen=True):
    """
    Entity detection, one entity type at a time.
    """

    code: Literal["detecting-entities"]
    entity_type: Annotated[str, Field(alias="entityType", description="Entity type currently being detected")]


class JobProgressCreatingAnnotations(WireModel, frozen=True):
    """
    Writing detected annotations back to the resource.
    """

    code: Literal["creating-annotations"]
    count: Annotated[int, Field(description="How many annotations are being created")]


class JobProgressCreatingTagAnnotations(WireModel, frozen=True):
    """
    Writing detected tag annotations back to the resource.
    """

    code: Literal["creating-tag-annotations"]
    count: Annotated[int, Field(description="How many annotations are being created")]


class JobProgressCompleteCreated(WireModel, frozen=True):
    """
    Terminal success summary.
    """

    code: Literal["complete-created"]
    count: Annotated[int, Field(description="How many annotations were created")]
    motivation: Annotated[
        Motivation, Field(description="The motivation of the job, and so of what it created. A client words it in its own language.")
    ]


type JobProgressMessage = Annotated[
    JobProgressLoading
    | JobProgressAnalyzing
    | JobProgressAnalyzingTags
    | JobProgressGeneratingResource
    | JobProgressCreatingResource
    | JobProgressCompleteGenerated
    | JobProgressDetectingEntities
    | JobProgressCreatingAnnotations
    | JobProgressCreatingTagAnnotations
    | JobProgressCompleteCreated,
    Field(
        description="What a running job is doing right now, as a code plus typed params — never a prose sentence. The producer reports what happened; each client renders it in the user's language (react-ui from its translations, the Go launcher from its English map). One named schema per code, discriminated on `code`, so generated clients get typed variants and copy-map completeness is statically checkable. The vocabulary is every report Xynolog's worker makes (contract/WORKER-SERVICE.md, D16 to D19, Y8 and W11); extending it means adding a named variant here and copy in every client, gated by the locale-completeness check.",
        discriminator="code",
    ),
]

type JobProgressCurrentKind = Annotated[
    Literal["entity-type", "category"],
    Field(description="What sort of thing `value` is. Adding a variant means adding client copy for it in every locale."),
]


class JobProgressCurrent(WireModel, frozen=True):
    """
    What the run is working on right now. `kind` is a CODE the client renders a localized name for; `value` is KB data (an entity type, a tag category) shown verbatim. Absent on flows that iterate nothing, such as generation.
    """

    kind: JobProgressCurrentKind
    value: Annotated[str, Field(description="The item itself, shown verbatim and never translated.")]


class JobProgressCompletedItemsItemUnderReported(WireModel, frozen=True):
    """
    Present only when pieces of this unit were accepted at the subdivision floor while a count call said more was present. The unit completed, but incompletely — this carries the EVIDENCE (found vs counted, over how many pieces), never a judgment against any expected yield. Absent means complete: genuinely absent, not defaulted.
    """

    pieces: Annotated[int, Field(description="Floor-accepted pieces in this unit.")]
    found: Annotated[int, Field(description="Annotations extraction did find on those pieces — every span write-time-verified.")]
    counted: Annotated[int, Field(description="Mentions the count calls reported across those pieces (approximate by nature).")]


class JobProgressCompletedItemsItem(WireModel, frozen=True):
    value: Annotated[str, Field(description="The item, shown verbatim.")]
    found_count: Annotated[int, Field(alias="foundCount", description="Annotations found for it.")]
    persisted_count: Annotated[
        int | None,
        Field(
            alias="persistedCount",
            description="Annotations actually persisted for it — post-dedupe and post-durability-acknowledgement, so it counts what the event log holds, not what was proposed. Beside foundCount this is the per-unit yield the sizing work is judged by. Present on flows whose units persist as they complete (a linking job); the tagging flow reports the same fact as byCategory on its result, because its annotations are built after the per-category loop.",
        ),
    ] = None
    under_reported: Annotated[JobProgressCompletedItemsItemUnderReported | None, Field(alias="underReported")] = None


class JobProgress(WireModel, frozen=True):
    """
    Progress report from a running job. The required field is `percentage`; `message` carries the coded phase and the rest are optional job-shape fields. This is the single progress shape for every job type — annotation workers and generation alike. That the work is over is no progress: `job:settle` says that. A flow that iterates a user-chosen list (entity types for references, categories for tags) reports its position as one `current`/`processed`/`total` triple, the same shape for both, so a client never needs to know which flow it is drawing.
    """

    percentage: Annotated[float, Field(description="Completion percentage (0-100)")]
    message: Annotated[
        JobProgressMessage | None,
        Field(
            description="What the job is doing right now, as a code plus typed params; the client renders the sentence. Optional: pure percentage heartbeats carry none, and consumers render nothing message-shaped when it is absent."
        ),
    ] = None
    current: JobProgressCurrent | None = None
    processed: Annotated[
        int | None,
        Field(description="Items completed so far, zero-based — the item in `current` is the one after these. Paired with `total`."),
    ] = None
    total: Annotated[int | None, Field(description="Items this run will process in all.")] = None
    entities_found: Annotated[int | None, Field(alias="entitiesFound", description="Entities found so far (a linking job)")] = None
    entities_expected: Annotated[
        int | None,
        Field(
            alias="entitiesExpected",
            description="Cumulative mentions the count-verifier priced across the pieces accepted so far — the denominator for a real progress bar (found of ~expected). Approximate by nature (the count saturates on very large pieces) and monotonically growing within a run. ABSENT when the provider does not verify detection yield, or before any piece has been priced: no claim, never zero.",
        ),
    ] = None
    entities_emitted: Annotated[int | None, Field(alias="entitiesEmitted", description="Annotations emitted so far (a linking job)")] = None
    completed_items: Annotated[
        list[JobProgressCompletedItemsItem] | None,
        Field(
            alias="completedItems",
            description="Per-item results for the items already finished, for the UI's completed log. Generic across flows for the same reason `current` is.",
        ),
    ] = None


class JobStoredProgressEmpty(WireModel, frozen=True, extra="forbid"):
    pass


type JobStoredProgress = Annotated[
    JobProgress | JobStoredProgressEmpty,
    Field(
        description="How far an attempt at a job got: the last JobProgress its holder reported, or an empty object where they reported none."
    ),
]

JobWorkerId = NewType("JobWorkerId", str)
"""
The id of one worker of an account, which its program makes when it starts, anew each time. A worker is its account and its id together.
"""


class JobStopRequested(WireModel, frozen=True, extra="forbid"):
    """
    That somebody asked for a job to be stopped. Of a job that is held it is a request: its holder ends it. The first that asked is kept.
    """

    by: Annotated[UserId, Field(description="The DID of whoever asked.")]
    at: Annotated[str, Field(description="When, as an ISO 8601 timestamp.")]


class JobRunning(WireModel, frozen=True, extra="forbid"):
    """
    A job that somebody holds. It is theirs until they say how it ended or give it back, however long that is.
    """

    status: Literal["running"]
    metadata: JobMetadata
    params: JobParams
    attempt: Annotated[JobAttempt, Field(description="Which it is.")]
    holder: Annotated[UserId, Field(description="The DID of whoever took the job.")]
    started_at: Annotated[str, Field(alias="startedAt", description="When they took it, as an ISO 8601 timestamp.")]
    progress: JobStoredProgress
    heard_at: Annotated[
        str,
        Field(
            alias="heardAt",
            description="When the dispatcher last heard of the work from the holder: a report, a checkpoint, or their taking it. As an ISO 8601 timestamp. Nothing goes by it: it is for whoever looks at the job.",
        ),
    ]
    worker: Annotated[
        JobWorkerId | None, Field(description="Which of the holder's workers claimed it. Absent when the holder took it by its id.")
    ] = None
    cancel_requested: Annotated[JobStopRequested | None, Field(alias="cancelRequested")] = None
    last_attempt: Annotated[
        JobLastAttempt | None, Field(alias="lastAttempt", description="Absent while nobody has taken the job before.")
    ] = None


class JobComplete(WireModel, frozen=True, extra="forbid"):
    """
    A job that is done, by its holder's word.
    """

    status: Literal["complete"]
    metadata: JobMetadata
    params: JobParams
    attempt: Annotated[JobAttempt, Field(description="Which it is.")]
    holder: Annotated[UserId, Field(description="The DID of whoever took the job.")]
    started_at: Annotated[str, Field(alias="startedAt", description="When they took it, as an ISO 8601 timestamp.")]
    progress: JobStoredProgress
    completed_at: Annotated[str, Field(alias="completedAt", description="When it ended, as an ISO 8601 timestamp.")]
    cancel_requested: Annotated[JobStopRequested | None, Field(alias="cancelRequested")] = None
    made: Annotated[
        JobMade | None,
        Field(description="What was made for the job, by the record. Absent when a job that makes a resource or a text made none."),
    ] = None
    result: Annotated[JobResult | None, Field(description="The holder's own account of the work. Absent when they gave none.")] = None


class JobFailed(WireModel, frozen=True, extra="forbid"):
    """
    A job that failed and is not tried again. One that nobody took is one whose resource the knowledge base does not have.
    """

    status: Literal["failed"]
    metadata: JobMetadata
    params: JobParams
    attempt: Annotated[JobAttempt | None, Field(description="Which it is.")] = None
    holder: Annotated[UserId | None, Field(description="The DID of whoever took the job.")] = None
    started_at: Annotated[str | None, Field(alias="startedAt", description="When they took it, as an ISO 8601 timestamp.")] = None
    progress: JobStoredProgress | None = None
    completed_at: Annotated[str, Field(alias="completedAt", description="When it failed, as an ISO 8601 timestamp.")]
    cancel_requested: Annotated[JobStopRequested | None, Field(alias="cancelRequested")] = None
    made: Annotated[
        JobMade | None,
        Field(description="What was made for the job, by the record. Absent when a job that makes a resource or a text made none."),
    ] = None
    error: JobError
    failure_class: Annotated[FailureClass | None, Field(alias="failureClass")] = None


class JobCancelled(WireModel, frozen=True, extra="forbid"):
    """
    A job that stopped because somebody asked: before anybody took it, or once its holder let go of it. Who stopped is its `holder`, and who asked is in `cancelRequested`.
    """

    status: Literal["cancelled"]
    metadata: JobMetadata
    params: JobParams
    attempt: Annotated[JobAttempt | None, Field(description="Which it is.")] = None
    holder: Annotated[UserId | None, Field(description="The DID of whoever took the job.")] = None
    started_at: Annotated[str | None, Field(alias="startedAt", description="When they took it, as an ISO 8601 timestamp.")] = None
    progress: JobStoredProgress | None = None
    completed_at: Annotated[str, Field(alias="completedAt", description="When it stopped, as an ISO 8601 timestamp.")]
    cancel_requested: Annotated[JobStopRequested, Field(alias="cancelRequested")]
    made: Annotated[
        JobMade | None,
        Field(description="What was made for the job, by the record. Absent when a job that makes a resource or a text made none."),
    ] = None


type Job = Annotated[
    JobPending | JobRunning | JobComplete | JobFailed | JobCancelled,
    Field(
        description="A job as the dispatcher holds it, and as everybody is given it: stored, answered, listed and announced alike, so that one `metadata.revision` is one job. Its `status` decides what else it says. What a job that yields a resource is to make it from, its `context`, is never in it: it stands beside the job where the queue stores it, in a JobRecord, and where whoever holds it is given it (`job:take-ok`, `job:claimed`).",
        discriminator="status",
    ),
]


class JobAnnouncement(WireModel, frozen=True):
    """
    How a job stands, which the dispatcher tells every client each time it has written a change of one: asked for, taken, its progress recorded, asked to stop, waiting again, or ended; when a job that waits may be claimed that was passed over; and when the queue lets go of one. It says what a status would. One may be said more than once, and two that carry a job may arrive in either order: the one whose job has the higher `metadata.revision` is the later. That the queue has let go of a job is the last said of it.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="The dispatcher's service DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    job_id: Annotated[JobId, Field(alias="jobId", description="The job's id, its `metadata.id`.")]
    job: Annotated[
        Job | None, Field(description="The job. Absent: the queue has let go of it, or never had one of this id, and has it no longer.")
    ] = None


class JobReleasedPayload(WireModel, frozen=True):
    """
    Payload for job:released: its holder gave the job back. It waits again, and no retry is spent.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    job_type: Annotated[JobType, Field(alias="jobType")]
    yields: Annotated[JobYield | None, Field(description="What the job yields. On a `yield` job, and on no other.")] = None
    annotation_id: Annotated[
        AnnotationId | None,
        Field(
            alias="annotationId",
            description="The annotation the job is about: that of a `yield` job whose context is focused on one. Absent for any other.",
        ),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What whoever sent the request this event records did that with, each thing by its name: their own word, which nothing checks. It stands here because the event's own `userId` is the dispatcher's. Absent when they said nothing."
        ),
    ] = None
    attempt: Annotated[JobAttempt, Field(description="The attempt that is over.")]
    holder: Annotated[UserId, Field(description="The DID of whoever gave the job back.")]


class ReleasedJobAppend(WireModel, frozen=True, extra="forbid"):
    """
    A `job:released` to append.
    """

    type: Literal["job:released"]
    payload: JobReleasedPayload


type JobAppendEvent = Annotated[
    AssignedJobAppend | CancelAcceptedJobAppend | ReleasedJobAppend | CompletedJobAppend | FailedJobAppend | CancelledJobAppend,
    Field(description="One event of a job, as the dispatcher has the Archivist append it.", discriminator="type"),
]


class JobAppendCommand(WireModel, frozen=True):
    """
    The dispatcher has the Archivist append one event of a job to the log of the job's resource, and is told how the job stands by that log. The event is appended only if the log has as many of the job's events as the dispatcher knew when it decided. Without an event it asks alone.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="The dispatcher's service DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    resource_id: Annotated[
        ResourceId,
        Field(
            alias="resourceId",
            description="The job's resource, whose log has the job's events: for a job that makes a resource, the one it is made from.",
        ),
    ]
    job_id: Annotated[JobId, Field(alias="jobId")]
    after: Annotated[
        int,
        Field(
            description="How many of the job's events the dispatcher knows of: those that this command appends, and the making of the job's resource, which counts as one."
        ),
    ]
    event: JobAppendEvent | None = None


class JobAppendOkResponse(WireModel, frozen=True):
    """
    How a job stands by the log of its resource, with the command's event appended if it was. Whoever asked works out from this whether it was, and what they did not know.
    """

    count: Annotated[
        int, Field(description="How many of the job's events the log has now, the making of the job's resource counted as one.")
    ]
    events: Annotated[
        list[StoredEventResponse],
        Field(
            description="The events of the job's last attempt, in the order of the log: its `job:assigned`, and what came after it. Of a job that nobody has taken, the one that says it was cancelled, if it was."
        ),
    ]
    made: Annotated[
        JobMade | None,
        Field(description="What was made for the job so far. Absent when nothing was made of a job that makes a resource or a text."),
    ] = None


class JobAppendOk(WireModel, frozen=True):
    """
    The Archivist's answer to `job:append`, matched to it by correlationId.
    """

    response: JobAppendOkResponse


class MarkJobDescription(WireModel, frozen=True, extra="forbid"):
    """
    A `mark` job: annotate one resource for one motivation.
    """

    job_type: Annotated[Literal["mark"], Field(alias="jobType")]
    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="The resource to annotate.")]
    params: MarkJobParams


class YieldJobDescription(WireModel, frozen=True, extra="forbid"):
    """
    A `yield` job, which makes what its `params` say it `yields`. One that yields an anchored text names the resource whose text it is, in `resourceId`. One that yields a resource names none: it is about the resource its context focuses on, which the Dispatcher reads from `params.context.focus`.
    """

    job_type: Annotated[Literal["yield"], Field(alias="jobType")]
    resource_id: Annotated[
        ResourceId | None,
        Field(alias="resourceId", description="The resource whose anchored text is yielded. On a job that yields one, and on no other."),
    ] = None
    params: YieldJobParams


type JobDescription = Annotated[
    MarkJobDescription | YieldJobDescription,
    Field(
        description="What a job is: its `jobType` and enough parameters to be well formed. A `mark` job names its resource and, in its parameters, its motivation. A `yield` job says what it yields, and names its context or its resource.",
        discriminator="job_type",
    ),
]


class JobAskCommand(WireModel, frozen=True, extra="forbid"):
    """
    Have the queue hold a job that a rule asks for. Only a service may send it. The job is not the sender's: `requester` is whom it is for, and `rule` says that they did not ask for it. The sender gives the job its id, so an ask that is sent twice is one job: where the queue has a job of that id, however it stands, nothing is changed.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    job_id: Annotated[
        JobId,
        Field(
            alias="jobId",
            description="The id the job is to have, which its sender derives from what is asked for (definitions/tables/steward/id_cases.ml).",
        ),
    ]
    requester: Annotated[
        UserId,
        Field(
            description="The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for."
        ),
    ]
    rule: Annotated[JobRule, Field(description="The rule that asks for the job.")]
    job: Annotated[JobDescription, Field(description="What is asked for.")]


class JobCancelRequest(WireModel, frozen=True, extra="forbid"):
    """
    Ask for one job to be stopped, by its id. One that waits is cancelled. One that is held stays with its holder, who is told of this and says how it ended.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    job_id: Annotated[JobId, Field(alias="jobId")]


class JobReply(WireModel, frozen=True, extra="forbid"):
    """
    The answer to whoever ended their attempt at a job, or asked for a job to be stopped. Of an end, `accepted` says that the attempt is over as its holder said: done, failed or let go. Of a stop, that it is asked for, or that the job is cancelled.
    """

    accepted: Annotated[
        bool, Field(description="Whether what was asked is so now, by this request or already. If it is not, the job beside it says why.")
    ]
    job: Annotated[Job, Field(description="The job as it stands.")]


class JobCancelResult(WireModel, frozen=True, extra="forbid"):
    """
    The reply to a `job:cancel-requested`.
    """

    response: JobReply


class JobCheckpoint(WireModel, frozen=True, extra="forbid"):
    """
    What a held job states when it checkpoints (`job:checkpoint`, contract/JOBS.md § Checkpoints): the units finished, and the furthest each unit begun got.
    """

    completed_units: Annotated[
        list[str],
        Field(
            alias="completedUnits",
            description="The units whose annotations are all recorded. A later attempt skips them. The queue adds them to those it has.",
        ),
    ]
    unit_cursors: Annotated[
        dict[str, UnitCursor] | None,
        Field(
            alias="unitCursors",
            description="The furthest each unit begun got, keyed by unit, with what it had counted there. A unit named in `completedUnits` is stated here too, by the cursor it ended at. A cursor never says a unit is finished; only `completedUnits` does. The queue keeps the furthest of each unit, so one that is said late moves none backward.",
        ),
    ] = None


class JobCheckpointCommand(WireModel, frozen=True, extra="forbid"):
    """
    The holder of a job says what of it is done for good, so that a later attempt goes on from there. It is taken from the holder alone, for the attempt that is open, and is not answered.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    job_id: Annotated[JobId, Field(alias="jobId")]
    attempt: Annotated[JobAttempt, Field(description="The sender's attempt.")]
    completed_units: Annotated[
        list[str],
        Field(
            alias="completedUnits",
            description="The units whose annotations are all recorded. A later attempt skips them. The queue adds them to those it has.",
        ),
    ]
    unit_cursors: Annotated[
        dict[str, UnitCursor] | None,
        Field(
            alias="unitCursors",
            description="The furthest each unit begun got, keyed by unit, with what it had counted there. A unit named in `completedUnits` is stated here too, by the cursor it ended at. A cursor never says a unit is finished; only `completedUnits` does. The queue keeps the furthest of each unit, so one that is said late moves none backward.",
        ),
    ] = None


class JobClaimCommand(WireModel, frozen=True, extra="forbid"):
    """
    One of the sender's workers asks for the next job it takes. What it takes is in the account's registration, and a worker that is not in it is given none. A worker that holds a job is given that one again.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    worker: Annotated[JobWorkerId, Field(description="The worker's id, as the account registered it.")]


class JobClaimReply(WireModel, frozen=True, extra="forbid"):
    """
    The answer to a claim: a job, which the worker holds from now on.
    """

    job: JobRunning
    context: Annotated[
        GatheredContext | None, Field(description="What a job that yields a resource is to make it from. On such a job, and on no other.")
    ] = None


class JobClaimedResult(WireModel, frozen=True, extra="forbid"):
    """
    The reply to a `job:claim` that was given a job.
    """

    response: JobClaimReply


class JobCreateCommand(WireModel, frozen=True, extra="forbid"):
    """
    Ask for a job. It is for whoever sends this. Its id comes from them, the job's resource and `key`, so an ask that is sent twice is one job.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    key: Annotated[
        str,
        Field(
            description="What tells this ask from every other of the same person for the same resource. Their client makes one for each ask, and sends the same one again when it has no answer."
        ),
    ]
    asked_of: Annotated[
        UserId | None,
        Field(
            alias="askedOf",
            description="The DID of the one principal who may take the job: it was asked of them by name. Absent: anybody may.",
        ),
    ] = None
    job: Annotated[JobDescription, Field(description="What is asked for.")]


class JobCreatedResult(WireModel, frozen=True, extra="forbid"):
    """
    The reply to a `job:create`, or to a `job:ask`: the job, which the queue has.
    """

    response: Job


class JobEnginesMark(WireModel, frozen=True, extra="forbid"):
    """
    The engine for `mark` jobs of each motivation.
    """

    highlighting: Engine | None = None
    commenting: Engine | None = None
    assessing: Engine | None = None
    linking: Engine | None = None
    tagging: Engine | None = None


class JobEnginesYield(WireModel, frozen=True, extra="forbid"):
    """
    The engine for `yield` jobs of each thing a model yields.
    """

    resource: Engine | None = None


class JobEngines(WireModel, frozen=True, extra="forbid"):
    """
    The engine each job is done with when software does it, keyed as a job description is: by `jobType`, for `mark` by motivation, and for `yield` by what is yielded.
    """

    mark: JobEnginesMark | None = None
    yield_: Annotated[JobEnginesYield | None, Field(alias="yield")] = None


class JobFailure(WireModel, frozen=True, extra="forbid"):
    """
    What an attempt that failed states beside its error: what it had reached, and the failure's class when its holder knows it.
    """

    completed_units: Annotated[
        list[str] | None,
        Field(
            alias="completedUnits",
            description="The units whose annotations are all recorded. A later attempt skips them. The queue adds them to those it has.",
        ),
    ] = None
    unit_cursors: Annotated[
        dict[str, UnitCursor] | None,
        Field(
            alias="unitCursors",
            description="The furthest each unit begun got, keyed by unit, with what it had counted there. A unit named in `completedUnits` is stated here too, by the cursor it ended at. A cursor never says a unit is finished; only `completedUnits` does. The queue keeps the furthest of each unit, so one that is said late moves none backward.",
        ),
    ] = None
    failure_class: Annotated[FailureClass | None, Field(alias="failureClass")] = None


class MarkJobFilterParams(WireModel, frozen=True, extra="forbid"):
    motivation: Motivation


class MarkJobFilter(WireModel, frozen=True, extra="forbid"):
    """
    `mark` jobs of one motivation.
    """

    job_type: Annotated[Literal["mark"], Field(alias="jobType")]
    params: MarkJobFilterParams


class YieldJobFilterParams(WireModel, frozen=True, extra="forbid"):
    yields: JobYield
    media_type: Annotated[
        DerivedTextMediaType | None,
        Field(
            alias="mediaType", description="The type of file whose text is yielded. Stated where that is what is yielded, and nowhere else."
        ),
    ] = None


class YieldJobFilter(WireModel, frozen=True, extra="forbid"):
    """
    `yield` jobs that yield one thing: a resource, or the anchored text of a file of one media type.
    """

    job_type: Annotated[Literal["yield"], Field(alias="jobType")]
    params: YieldJobFilterParams


type JobFilter = Annotated[
    MarkJobFilter | YieldJobFilter,
    Field(
        description="Some jobs, named by fields of the job description: a partial description, at the description's own paths. A job matches when every field stated here equals the job's. A `mark` filter always states its motivation.",
        discriminator="job_type",
    ),
]


class JobHeld(WireModel, frozen=True, extra="forbid"):
    """
    That a worker of an account holds a job, which it claimed.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    worker: Annotated[
        JobWorkerId, Field(description="The worker that claimed it. One that its program does not know is of an earlier run of it.")
    ]
    attempt: Annotated[JobAttempt, Field(description="The attempt in which it holds the job.")]


class JobPosition(WireModel, frozen=True, extra="forbid"):
    """
    A place in the order jobs are listed in, just after one job: oldest `metadata.created` first, and by id among equals. It stays where it is whatever becomes of that job.
    """

    created: Annotated[str, Field(description="The job's `metadata.created`.")]
    id: Annotated[JobId, Field(description="The job's `metadata.id`.")]


class JobListRequest(WireModel, frozen=True, extra="forbid"):
    """
    Asks for one page of the jobs the queue has, oldest first: the open ones, and each that ended, for as long as the queue keeps it.
    """

    resource_id: Annotated[
        ResourceId | None,
        Field(
            alias="resourceId",
            description="Only the jobs asked for of this resource, their `params.resourceId`. Absent: the whole knowledge base's.",
        ),
    ] = None
    after: Annotated[
        JobPosition | None,
        Field(
            description="Where the page begins: with the first job after this place, the `next` of the page before. Absent: with the oldest job."
        ),
    ] = None
    limit: Annotated[int, Field(description="The most jobs the page has.")]


class JobListResponse(WireModel, frozen=True, extra="forbid"):
    """
    One page of the jobs the queue has.
    """

    jobs: Annotated[
        list[Job],
        Field(description="The page: each job as `job:status-result` gives it, oldest `metadata.created` first, and by id among equals."),
    ]
    total: Annotated[
        int, Field(description="How many jobs the queue had, of the resource the request names where it names one, when the page was read.")
    ]
    limit: Annotated[int, Field(description="The request's.")]
    next: Annotated[
        JobPosition | None,
        Field(
            description="Where the next page begins, for its request's `after`: the place of the last job this page gives or passes over. Absent: no job comes after it. A page with a `next` may have fewer jobs than its `limit`, or none."
        ),
    ] = None


class JobListResult(WireModel, frozen=True):
    """
    The reply to `job:list-requested`.
    """

    response: JobListResponse


class JobReached(WireModel, frozen=True, extra="forbid"):
    """
    What whoever gives a job back states they had reached: the units finished, and the furthest each unit begun got.
    """

    completed_units: Annotated[
        list[str] | None,
        Field(
            alias="completedUnits",
            description="The units whose annotations are all recorded. A later attempt skips them. The queue adds them to those it has.",
        ),
    ] = None
    unit_cursors: Annotated[
        dict[str, UnitCursor] | None,
        Field(
            alias="unitCursors",
            description="The furthest each unit begun got, keyed by unit, with what it had counted there. A unit named in `completedUnits` is stated here too, by the cursor it ended at. A cursor never says a unit is finished; only `completedUnits` does. The queue keeps the furthest of each unit, so one that is said late moves none backward.",
        ),
    ] = None


class JobRecord(WireModel, frozen=True, extra="forbid"):
    """
    One job as the queue stores it: the job, and beside it what its holder alone is told and what the dispatcher knows of the record. Where the queue keeps these records is the job storage layout, definitions/tables/jobs/storage.ml.
    """

    job: Job
    context: Annotated[
        GatheredContext | None,
        Field(
            description="What a job that yields a resource makes it from: the `context` of its `job:create`. On such a job, and on no other."
        ),
    ] = None
    events: Annotated[
        int,
        Field(
            description="How many of the job's events the log of its resource had when the dispatcher was last told, the making of the job's resource counted as one."
        ),
    ]
    made: Annotated[JobMade | None, Field(description="What was made for the job, as the dispatcher was last told.")] = None


class JobWorker(WireModel, frozen=True, extra="forbid"):
    """
    One of the things an account runs that take jobs: what it takes, and what it does them with.
    """

    id: Annotated[
        JobWorkerId | None,
        Field(
            description="By which it claims. Absent: it takes no job now, as when its program has stopped, and what stands here is what it takes when it does."
        ),
    ] = None
    accepts: Annotated[list[JobFilter], Field(description="The jobs it takes: each that matches any one of these.")]
    engine: Annotated[
        Engine | None, Field(description="The provider and the model it does them with. Absent for one that uses no model.")
    ] = None
    limits: Annotated[
        InferenceLimits | None, Field(description="What that model takes and writes at most. Absent while its provider has not said.")
    ] = None


class JobRegisterWorkersCommand(WireModel, frozen=True, extra="forbid"):
    """
    An account says which workers it runs, all of them, in place of what it said last. It is answered with the jobs they hold.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    client: Annotated[str, Field(description="The client that says it, by an id it makes when it begins. Its numbers count from there.")]
    number: Annotated[
        int,
        Field(
            description="Which of its client's registrations this is, counted from 1. One with a lower number than the last of that client changes nothing."
        ),
    ]
    workers: Annotated[list[JobWorker], Field(description="Every worker of the account. None: it runs none any more.")]


class JobRegisterWorkersResultResponse(WireModel, frozen=True, extra="forbid"):
    held: list[JobHeld]


class JobRegisterWorkersResult(WireModel, frozen=True, extra="forbid"):
    """
    The reply to `job:register-workers`: what the account's workers hold, whichever registration they claimed under. A job that the account took by its id is not among them.
    """

    response: JobRegisterWorkersResultResponse


class JobReportProgressCommand(WireModel, frozen=True, extra="forbid"):
    """
    The holder of a job says how far they are. It is taken from the holder alone, for the attempt that is open, and is not answered.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    job_id: Annotated[JobId, Field(alias="jobId")]
    attempt: Annotated[JobAttempt, Field(description="The sender's attempt.")]
    progress: JobProgress


class ReleasedJobSettleCommand(WireModel, frozen=True, extra="forbid"):
    """
    Its holder lets go of a job. It waits for somebody again, and has spent no retry. If a stop was asked for, it is cancelled.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    job_id: Annotated[JobId, Field(alias="jobId")]
    attempt: Annotated[JobAttempt, Field(description="The sender's attempt, which this ends.")]
    outcome: Literal["released"]
    completed_units: Annotated[
        list[str] | None,
        Field(
            alias="completedUnits",
            description="The units whose annotations are all recorded. A later attempt skips them. The queue adds them to those it has.",
        ),
    ] = None
    unit_cursors: Annotated[
        dict[str, UnitCursor] | None,
        Field(
            alias="unitCursors",
            description="The furthest each unit begun got, keyed by unit, with what it had counted there. A unit named in `completedUnits` is stated here too, by the cursor it ended at. A cursor never says a unit is finished; only `completedUnits` does. The queue keeps the furthest of each unit, so one that is said late moves none backward.",
        ),
    ] = None


type JobSettleCommand = Annotated[
    CompletedJobSettleCommand | FailedJobSettleCommand | ReleasedJobSettleCommand,
    Field(
        description="The holder of a job ends their attempt at it: it is done, it failed, or they give it back. It is taken from the holder alone, and for the attempt that is open.",
        discriminator="outcome",
    ),
]


class JobSettleResult(WireModel, frozen=True, extra="forbid"):
    """
    The reply to a `job:settle`.
    """

    response: JobReply


class JobStatusRequest(WireModel, frozen=True):
    """
    Request to check the status of a job
    """

    job_id: Annotated[JobId, Field(alias="jobId")]


class JobStatusResult(WireModel, frozen=True, extra="forbid"):
    """
    The reply to `job:status-requested`: the job as it stands.
    """

    response: Job


class JobTakeCommand(WireModel, frozen=True, extra="forbid"):
    """
    Take one job, by its id. It is the sender's from then on, for as long as they like. Taking a job that one holds gives it again.
    """

    user_id: Annotated[
        UserId | None, Field(alias="_userId", description="The emitter's verified DID, injected by the gateway. Clients do not set this.")
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    job_id: Annotated[JobId, Field(alias="jobId")]
    last_attempt: Annotated[
        int,
        Field(
            alias="lastAttempt",
            description="The last attempt at the job that is over, as the sender knows the job: its `lastAttempt.attempt`, and 0 where it has none. A job that waits is given only while that is so, so that a copy of this that comes late takes nothing.",
        ),
    ]


class JobTakeReply(WireModel, frozen=True, extra="forbid"):
    """
    The answer to whoever takes a job by its id. `accepted` says that they hold it. If they do not, the job says who does, whom it was asked of, or how it ended, and nothing stands beside it.
    """

    accepted: Annotated[
        bool, Field(description="Whether what was asked is so now, by this request or already. If it is not, the job beside it says why.")
    ]
    job: Annotated[Job, Field(description="The job as it stands.")]
    context: Annotated[
        GatheredContext | None, Field(description="What a job that yields a resource is to make it from. On such a job, and on no other.")
    ] = None
    made: Annotated[
        JobMade | None, Field(description="What was made for the job so far, for a holder who takes it again. Absent when that is nothing.")
    ] = None


class JobTakeResult(WireModel, frozen=True, extra="forbid"):
    """
    The reply to a `job:take`.
    """

    response: JobTakeReply


class JobWorkersOfAccount(WireModel, frozen=True, extra="forbid"):
    """
    The workers one account runs, as it said last. It says what the account takes, and not that it is there now.
    """

    account: Annotated[UserId, Field(description="The account's DID, which holds what its workers claim.")]
    registered_at: Annotated[str, Field(alias="registeredAt", description="When it said so, as an ISO 8601 timestamp.")]
    workers: list[JobWorker]


class JobWorkersRecord(WireModel, frozen=True, extra="forbid"):
    """
    What an account said last of its workers, as the queue stores it: with the client that said it and its number, by which a copy that comes late is told. Where the queue keeps these records is the job storage layout, definitions/tables/jobs/storage.ml.
    """

    said: JobWorkersOfAccount
    client: Annotated[str, Field(description="The client that says it, by an id it makes when it begins. Its numbers count from there.")]
    number: Annotated[
        int,
        Field(
            description="Which of its client's registrations this is, counted from 1. One with a lower number than the last of that client changes nothing."
        ),
    ]


class JobWorkersRequest(WireModel, frozen=True, extra="forbid"):
    """
    Asks who takes jobs here, and which.
    """


class JobWorkersResultResponse(WireModel, frozen=True, extra="forbid"):
    accounts: list[JobWorkersOfAccount]


class JobWorkersResult(WireModel, frozen=True, extra="forbid"):
    """
    The reply to `job:workers-requested`: each account that has said what it takes.
    """

    response: JobWorkersResultResponse


class JobsBudgetsBudgetsItem(WireModel, frozen=True, extra="forbid"):
    job_type: Annotated[JobType, Field(alias="jobType")]
    yields: Annotated[JobYield | None, Field(description="What the job yields. On a `yield` job, and on no other.")] = None
    max_retries: Annotated[
        int,
        Field(
            alias="maxRetries",
            description="How many times a failed attempt of a job of this kind may be retried: its record's `metadata.maxRetries`.",
        ),
    ]


class JobsBudgets(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/jobs/budgets.ml: the retry budget of each kind of job.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    budgets: Annotated[list[JobsBudgetsBudgetsItem], Field(description="One row for each kind of job.")]


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class JobsState:
    """
    The jobs of a knowledge base, or of one of its resources, as a client that follows them all knows them: every job the queue has, the open ones and each that ended, for as long as the queue keeps it.
    """

    jobs: list[Job]
    """The jobs, whoever asked for them: oldest `metadata.created` first, and by id among equals."""
    is_listed: bool
    """Whether the jobs have been listed yet. Until they have, `jobs` holds only what the client has learned of so far, and says nothing of the rest. True once a first listing is whole, and from then on."""
    failure: Exception | None = None
    """Why the client last failed to list the jobs: the SDK's own error. `jobs` may be out of date meanwhile. Absent once a listing is whole."""


class JobsStorageStream(WireModel, frozen=True, extra="forbid"):
    """
    The work-queue stream every job is published into.
    """

    name: str
    subject_root: Annotated[
        str,
        Field(
            alias="subjectRoot",
            description="The root of the subjects the stream captures: a job is published on `<subjectRoot>.<jobType>`.",
        ),
    ]


class JobsStorageConsumer(WireModel, frozen=True, extra="forbid"):
    """
    The durable consumer that delivers each job to the dispatcher holding its lease.
    """

    durable_name: Annotated[str, Field(alias="durableName")]
    max_ack_pending: Annotated[
        int,
        Field(
            alias="maxAckPending",
            description="How many messages the broker delivers before one of them is acknowledged. `-1` is any number.",
        ),
    ]


class JobsStorageBucket(WireModel, frozen=True, extra="forbid"):
    """
    The KV bucket that keeps one record per job, keyed by the job's id.
    """

    name: str
    record: Annotated[str, Field(description="The component schema each of the bucket's values is.")]


class JobsStorageWorkers(WireModel, frozen=True, extra="forbid"):
    """
    The KV bucket that keeps what each account said last of its workers, keyed by the SHA-256 of the account's DID.
    """

    name: str
    record: Annotated[str, Field(description="The component schema each of the bucket's values is.")]


class JobsStorage(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/jobs/storage.ml: where the job queue keeps its state on the broker.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    stream: JobsStorageStream
    consumer: JobsStorageConsumer
    bucket: JobsStorageBucket
    workers: JobsStorageWorkers


class LocalEndpoint(WireModel, frozen=True):
    """
    A knowledge base the host process has loaded and reaches through a transport with no wire.
    """

    kind: Annotated[Literal["local"], Field(description="Discriminant: the endpoint is in the host process.")]
    kb_id: Annotated[
        str, Field(alias="kbId", description="Which loaded knowledge base, named by an id that means something to the host process alone.")
    ]


type KbEndpoint = Annotated[
    HttpEndpoint | LocalEndpoint,
    Field(
        description="How a knowledge base is reached: a gateway over HTTP, or a knowledge base the host process has loaded. Told apart by `kind`. Only what builds a transport, or signs in at an issuer, reads it.",
        discriminator="kind",
    ),
]


class KbIdentityConflict(WireModel, frozen=True, extra="forbid"):
    """
    A different knowledge base answers at a registered address. Both dids, because neither alone says what to do: a person has to recognise which knowledge base they registered and which one answers. What the session's signals raise (definitions/tables/client/surface.ml's `sessionSignals`).
    """

    expected_did: Annotated[KbDid, Field(alias="expectedDid", description="The did the entry records.")]
    observed_did: Annotated[KbDid, Field(alias="observedDid", description="The did the knowledge base that answered reported.")]


class KbRead(WireModel, frozen=True):
    """
    When a knowledge base last described itself, and what it said beyond its name. A client shows it as current only while a session to the knowledge base is live, and as of `at` otherwise.
    """

    at: Annotated[str, Field(description="When the description arrived.")]
    git_branch: Annotated[
        str | None,
        Field(
            alias="gitBranch",
            description="The branch of the knowledge base's working tree then. Absent when the working tree was not a git checkout.",
        ),
    ] = None


type KbReadKind = Annotated[
    Literal["recorded", "conflict", "no-verdict"], Field(description="What reading the active knowledge base against its entry concluded.")
]


class KbReadVerdictRecorded(WireModel, frozen=True, extra="forbid"):
    """
    It answered as that entry, and its name and branch are on the entry now.
    """

    kind: Literal["recorded"]


class KbReadVerdictConflict(WireModel, frozen=True, extra="forbid"):
    """
    A different knowledge base answered. Its did and the name it gave itself are here and nowhere else: the entry is as it was.
    """

    kind: Literal["conflict"]
    observed_did: Annotated[KbDid, Field(alias="observedDid", description="The did the knowledge base that answered reported.")]
    observed_name: Annotated[str, Field(alias="observedName", description="The name the knowledge base that answered gave itself.")]


class KbReadVerdictNoVerdict(WireModel, frozen=True, extra="forbid"):
    """
    It did not answer, or could not say who it is. Evidence of nothing.
    """

    kind: Literal["no-verdict"]


type KbReadVerdict = Annotated[
    KbReadVerdictRecorded | KbReadVerdictConflict | KbReadVerdictNoVerdict,
    Field(
        description="What a knowledge base said when it was asked to describe itself, read against the entry it was asked as.",
        discriminator="kind",
    ),
]

type KbSessionStatus = Annotated[
    Literal["authenticated", "expired", "signed-out"],
    Field(
        description="What the credential stored for a knowledge base says, read without asking anyone: `authenticated`, a token is stored and has not expired; `expired`, a token is stored and has expired; `signed-out`, nothing is stored."
    ),
]


class KbTarget(WireModel, frozen=True):
    """
    Where to connect to a knowledge base: an endpoint, and the labels a client keeps of it. It carries no identity: which knowledge base answers at an address is known only once it has been reached with a token and asked, so a target is what every caller can build before then, and a session's whole input. A client keeps it locally; it is never sent.
    """

    id: Annotated[
        str,
        Field(
            description="The key the client stores a session's credentials under. Two sessions that share one storage have two ids, or each overwrites the other's tokens. Whoever builds the target chooses it; none is made up."
        ),
    ]
    label: Annotated[
        str, Field(description="What a person reads the knowledge base as. Once the knowledge base has described itself, its own name.")
    ]
    endpoint: KbEndpoint


class NewKnowledgeBase(WireModel, frozen=True):
    """
    What registering a knowledge base takes: everything a registered one holds but its id, which the client's list makes. It has a did, because registering follows a sign-in: the knowledge base has already said what it is.
    """

    label: Annotated[
        str, Field(description="What a person reads the knowledge base as. Once the knowledge base has described itself, its own name.")
    ]
    endpoint: KbEndpoint
    did: Annotated[KbDid, Field(description="The did the knowledge base reported of itself.")]
    last_read: Annotated[
        KbRead | None,
        Field(
            alias="lastRead",
            description="The last time the knowledge base described itself. Absent until it has, in an answer that carried this entry's did.",
        ),
    ] = None


class KnowledgeBase(KbTarget, NewKnowledgeBase, frozen=True):
    """
    A registered knowledge base: a target, and what registering it took, the identity the knowledge base reported of itself when it was reached (`did`) among it. What a client's list of knowledge bases holds. A did says which knowledge base, not which running copy: a clone and a codespace of one repository are one knowledge base at two addresses and report one did. So an entry is looked up by its endpoint, and its did is what an answer is verified against; nothing selects by did. Its `label` and `lastRead` are written only from an answer that carried its did.
    """


type SessionState = Annotated[
    Literal["valid", "expired", "unverified", "none"],
    Field(
        description="valid: the stack's gateway accepts the stored token. expired: it refuses it (a refresh, or xynolog login, renews it). unverified: the stack did not answer. none: nothing is stored."
    ),
]


class Session(WireModel, frozen=True, extra="forbid"):
    """
    The launcher's own stored sign-in for a stack (xynolog login), never Desktop's. No token is in it.
    """

    state: SessionState
    email: Annotated[str | None, Field(description="The email the session was signed in as, when the store records one.")] = None


type ServiceStatusState = Annotated[
    Literal["running", "stopped", "reachable", "unreachable", "absent", "not-configured", "unknown"],
    Field(
        description="running: its container runs. stopped: its container exists and does not run (containerState says how). reachable, unreachable: somebody else runs it, and its endpoint answers or does not. absent: there is no container of it. not-configured: the stack's documents ask for none. unknown: the runtime that would run it did not answer, so nothing of it was inspected."
    ),
]


class ServiceContainer(WireModel, frozen=True, extra="forbid"):
    """
    The container a service runs in, as the launcher recorded it when it started it: not as the stack's documents describe it now, which may have changed since. These four members are all that is said of it. The launcher passes secrets in a container's environment, so no answer holds its environment, its mounts or its arguments.
    """

    name: Annotated[str, Field(description="The container's name, as its runtime lists it.")]
    image: Annotated[
        Image, Field(description="The image it was started from, with its digest when the launcher was given one or verified one.")
    ]
    memory: Annotated[MemoryLimit, Field(description="The most memory it may use.")]
    started_at: Annotated[str, Field(alias="startedAt", description="When the launcher recorded its start.")]


class ServiceStatus(WireModel, frozen=True, extra="forbid"):
    """
    One service, as xynolog status reads it: where it runs, its state, and whether it answers. Nothing is reported that the launcher did not observe: an endpoint is named only when the stack's record or the descriptor names one, and a page to open only when the service answers.
    """

    role: Annotated[ServiceRole, Field(description="The service, as xynolog status names it.")]
    worker: Annotated[
        WorkerName | None,
        Field(description="For the role worker: which of the machine's workers, each of which is a service of its own here."),
    ] = None
    group: Annotated[
        ServiceGroup, Field(description="The group it belongs to: its role's, as definitions/tables/control/service_groups.ml states it.")
    ]
    product: Annotated[str | None, Field(description="The product its driver names (Neo4j, Keycloak), when its record names a driver.")] = (
        None
    )
    runs_on: Annotated[
        str | None,
        Field(
            alias="runsOn",
            description="Where it runs: the runtime its container runs under, external (somebody else runs it), or host (a process on this machine). Absent when nothing runs it.",
        ),
    ] = None
    state: ServiceStatusState
    container_state: Annotated[
        str | None,
        Field(alias="containerState", description="The runtime's own word for a container that is not running (exited, created)."),
    ] = None
    container: Annotated[
        ServiceContainer | None,
        Field(
            description="The container it runs in, when state is running or stopped and the launcher recorded all of this when it started it. Absent where there is no container to describe: somebody else runs the service, a process on this machine does, its container is gone or was never asked for, or the runtime did not answer."
        ),
    ] = None
    healthy: Annotated[bool, Field(description="Whether its health endpoint answers.")]
    counted: Annotated[
        bool,
        Field(
            description="Whether its health counts toward its knowledge base's: a service the documents ask for none of, and a telemetry backend --no-observe leaves out, do not."
        ),
    ]
    probe: Annotated[str | None, Field(description="The endpoint the launcher asks its health of: an http URL, or tcp://host:port.")] = None
    page: Annotated[
        str | None,
        Field(
            description="The page a person opens: the interfaces of Neo4j, Qdrant, Jaeger and Prometheus, the collector's metrics readout. Present only when the service answers. The collector's OTLP receiver is never one. It carries no secret: a page that asks for a password or a key asks the person."
        ),
    ] = None
    realm: Annotated[
        str | None, Field(description="For the issuer the knowledge base signs in at, when it is the machine's: its realm there.")
    ] = None
    serves: Annotated[
        list[str] | None,
        Field(description="For a service several knowledge bases share: the name of each it serves, as knowledgeBases names them."),
    ] = None


class WorkloadStatusLedger(WireModel, frozen=True, extra="forbid"):
    """
    The Gateway's request tracking: correlation IDs it currently holds so replies can be routed to the app client that sent each request, and the tracking capacity.
    """

    claims: Annotated[
        int,
        Field(
            description="Number of request IDs currently held to route replies to their requesting app clients. Includes requests still waiting for a reply and recently answered requests still within the tracking window."
        ),
    ]
    capacity: Annotated[int, Field(description="The maximum number of IDs held in this Gateway's local tracking projection.")]


class WorkloadStatusQueue(WireModel, frozen=True, extra="forbid"):
    """
    Current Dispatcher depth and, when a worker has emitted counters, the work completed and failed, summed over the workers of this machine. These are different measurements and time windows.
    """

    pending: Annotated[int, Field(description="Jobs that nobody holds yet.")]
    running: Annotated[int, Field(description="Jobs that somebody holds, a worker or a person.")]
    completed: Annotated[int | None, Field(description="Jobs completed, by each worker since it started.")] = None
    failed: Annotated[int | None, Field(description="Jobs finally failed, by each worker since it started.")] = None


class WorkloadStatus(WireModel, frozen=True, extra="forbid"):
    """
    A knowledge base's operational readings from Collector metrics. Request-tracking occupancy and queue depth are current gauges; completed and failed are the workers' counters, each since its own process started. Missing readings are unknown, never zero.
    """

    ledger: WorkloadStatusLedger | None = None
    queue: WorkloadStatusQueue | None = None


class KnowledgeBaseStatus(WireModel, frozen=True, extra="forbid"):
    """
    One knowledge base's stack as xynolog status reads it: what it is, where it runs, and each of its own services. The services every knowledge base shares are reported once, in the snapshot's shared list.
    """

    name: Annotated[
        str,
        Field(
            description="What the snapshot calls the knowledge base: the last segment of its DID, or the whole DID where two would share one, or its key."
        ),
    ]
    key: Annotated[str, Field(description="The knowledge base's key on this machine, which names its containers and its state.")]
    recorded: Annotated[bool, Field(description="Whether a stack of it is recorded. When none is, its services are found by name.")]
    placement: KbPlacement
    root: Annotated[str | None, Field(description="Its clone, for a local stack.")] = None
    repo: Annotated[
        str | None, Field(description="owner/name GitHub slug — present for codespace placements, where the repo is the stack's identity")
    ] = None
    did: Annotated[
        KbDid | None,
        Field(
            description='The KB\'s did:web identifier, from its committed project file — "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no domain has no identity to publish, and the launcher refuses to start it rather than inventing or defaulting one. NOT unique on a machine: a did names the knowledge base, not a running copy of it, so a local clone and a codespace of the same repo legitimately share one and both are listed. host:port is the unique field (at most one entry per address), so consumers look up by ADDRESS and use the did to VERIFY that the copy they reached is the KB they meant — an address alone cannot say which KB is which, and an identity alone cannot say which copy.'
        ),
    ] = None
    site_name: Annotated[
        str | None, Field(alias="siteName", description="Human-readable site name from the KB's project file (site.siteName), for display")
    ] = None
    identity_error: Annotated[
        str | None, Field(alias="identityError", description="Why its identity could not be read from its clone, when it could not.")
    ] = None
    kb: Annotated[
        DiscoveredKB | None,
        Field(
            description="The knowledge base at its address on this machine. Absent when no stack of it is recorded, when it has no identity, when a codespace's is not forwarded here, and when another stack holds the address."
        ),
    ] = None
    runtime: Annotated[Runtime | None, Field(description="The runtime its record names.")] = None
    starts_under: Annotated[
        Runtime | None,
        Field(
            alias="startsUnder",
            description="The runtime a start of it that names none would use: the one its record names, else the machine's choice (runtimes.status's chosen). Absent for a codespace's, and when there is none.",
        ),
    ] = None
    gateway: Annotated[str | None, Field(description="The base URL of its gateway, from its record.")] = None
    secret_store: Annotated[
        str | None,
        Field(
            alias="secretStore",
            description="Where the values the launcher generates for it are kept, as xynolog settings secret-store describes it.",
        ),
    ] = None
    lan: Annotated[str | None, Field(description="This machine's address on the network, when the stack is started with network lan.")] = (
        None
    )
    starting: Annotated[
        bool, Field(description="Whether a xynolog start of it holds its start lock: its services are not ready, whatever they report.")
    ]
    session: Session | None = None
    healthy: Annotated[bool, Field(description="Whether each of its counted services, and the issuer it signs in at, answers.")]
    services: Annotated[
        list[ServiceStatus],
        Field(
            description="Its own services, group by group, then the issuer it signs in at. Empty for a codespace's, whose services its own launcher reports."
        ),
    ]
    workload: Annotated[
        WorkloadStatus | None,
        Field(
            description="The ledger and job queue readings the launcher can attribute to this knowledge base. A missing reading means the Collector has not reported that metric, not that its value is zero."
        ),
    ] = None


class KnowledgeGraphViews(WireModel, frozen=True, extra="forbid"):
    """
    The flat views of a knowledge graph's main resource: what it is connected to, which resources cite it, and the entity types of the other annotations on it. No message carries them: each reader derives them from the graph, as definitions/tables/librarian/derive_views_cases.ml states.
    """

    connections: Annotated[
        list[GraphConnection], Field(description="One for each edge from the main resource that is no citation, in the order of the edges.")
    ]
    cited_by: Annotated[
        list[GraphCiter],
        Field(alias="citedBy", description="One for each resource that cites the main resource, in the order of its first citation."),
    ]
    cited_by_count: Annotated[int, Field(alias="citedByCount", description="How many resources cite the main resource.")]
    sibling_entity_types: Annotated[
        list[str],
        Field(
            alias="siblingEntityTypes",
            description="The entity types of the annotations on the main resource but the focal one, each once, in the order they are first stated.",
        ),
    ]


type KnowledgeIndexKind = Literal["KnowledgeIndex"]


class KnowledgeIndexSpecGraphExternal(WireModel, frozen=True, extra="forbid"):
    """
    A graph store somebody else runs.
    """

    uri: Neo4jUri
    password: SecretRef


class KnowledgeIndexSpecGraph(Runner, frozen=True):
    """
    The graph store the Weaver writes and the Librarian reads. The knowledge base's graph is in the database its DID names (definitions/tables/graph/database_cases.ml): a Neo4j the launcher runs makes it when it first starts, and one somebody else runs must already hold it.
    """

    type: Annotated[str, Field(description="The graph store's driver: `neo4j`.")]
    username: Annotated[str, Field(description="The user the services sign in to the store as.")]
    image: Image | None = None
    resources: Resources | None = None
    external: KnowledgeIndexSpecGraphExternal | None = None


class KnowledgeIndexSpecVectorsShared(WireModel, frozen=True, extra="forbid"):
    """
    The vector store the launcher runs for the knowledge bases on a machine (the state home's VectorStore document). Each knowledge base keeps its index in collections of its own there, so nothing is said of it here.
    """


class KnowledgeIndexSpecVectorsExternal(WireModel, frozen=True, extra="forbid"):
    """
    A vector store somebody else runs, with the token each service presents to it: the Smelter's may make, write and delete this knowledge base's collections, and the Librarian's may read them.
    """

    host: Annotated[str, Field(description="A host name or address the stack's containers can reach.")]
    port: Annotated[int, Field(description="The port its REST API listens on.")]
    smelter_token: Annotated[SecretRef, Field(alias="smelterToken")]
    librarian_token: Annotated[SecretRef, Field(alias="librarianToken")]


class KnowledgeIndexSpecVectors(WireModel, frozen=True, extra="forbid"):
    """
    The vector store the Smelter writes and the Librarian reads: the one the launcher runs for the knowledge bases on a machine, at `shared`; one of the knowledge base's own the launcher runs, from `image` with `resources`; or somebody else's, at `external`. Exactly one of the three.
    """

    type: Annotated[str, Field(description="The vector store's driver: `qdrant`.")]
    shared: KnowledgeIndexSpecVectorsShared | None = None
    image: Image | None = None
    resources: Resources | None = None
    external: KnowledgeIndexSpecVectorsExternal | None = None


class KnowledgeIndexSpecEmbeddingChunking(WireModel, frozen=True, extra="forbid"):
    """
    How a text is cut before it is embedded.
    """

    chunk_size: Annotated[int, Field(alias="chunkSize", description="The size of a piece.")]
    overlap: Annotated[int, Field(description="How much of one piece the next repeats.")]


class KnowledgeIndexSpecEmbedding(WireModel, frozen=True, extra="forbid"):
    """
    The model that turns text into vectors. Vectors made by one model are not comparable with another's, so the model is the index's.
    """

    type: Annotated[str, Field(description="Who serves the model: `ollama`, or `voyage`.")]
    model: Annotated[str, Field(description="The model, as its provider names it.")]
    chunking: KnowledgeIndexSpecEmbeddingChunking
    endpoint: Annotated[
        str | None, Field(description="Where the provider's API is reached. The shared Ollama is stated by no endpoint.")
    ] = None
    api_key: Annotated[SecretRef | None, Field(alias="apiKey")] = None


class KnowledgeIndexSpecLibrarianGather(WireModel, frozen=True, extra="forbid"):
    """
    How a gather waits.
    """

    settle_timeout_ms: Annotated[
        int, Field(alias="settleTimeoutMs", description="How long a gather waits for the Smelter to settle a resource, in milliseconds.")
    ]


class KnowledgeIndexSpecLibrarianSearch(WireModel, frozen=True, extra="forbid"):
    """
    What a search by meaning keeps.
    """

    semantic_floor: Annotated[float, Field(alias="semanticFloor", description="The least similarity a hit by meaning must have.")]


class KnowledgeIndexSpecLibrarian(WireModel, frozen=True, extra="forbid"):
    """
    The Librarian: it answers gathers and searches from the indexes.
    """

    image: Image
    resources: Resources
    gather: KnowledgeIndexSpecLibrarianGather
    search: KnowledgeIndexSpecLibrarianSearch


class KnowledgeIndexSpecSmelter(WireModel, frozen=True, extra="forbid"):
    """
    The Smelter: it writes the vectors.
    """

    image: Image
    resources: Resources


class KnowledgeIndexSpecWeaver(WireModel, frozen=True, extra="forbid"):
    """
    The Weaver: it writes the graph.
    """

    image: Image
    resources: Resources


class KnowledgeIndexSpec(WireModel, frozen=True, extra="forbid"):
    """
    The indexes, the services that keep and read them, and the knowledge base they index.
    """

    knowledge_base: Annotated[
        str, Field(alias="knowledgeBase", description="The name of the KnowledgeBase document whose record this indexes.")
    ]
    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    graph: KnowledgeIndexSpecGraph
    vectors: KnowledgeIndexSpecVectors
    embedding: KnowledgeIndexSpecEmbedding
    librarian: KnowledgeIndexSpecLibrarian
    smelter: KnowledgeIndexSpecSmelter
    weaver: KnowledgeIndexSpecWeaver


class KnowledgeIndex(WireModel, frozen=True, extra="forbid"):
    """
    What a knowledge base's record is indexed into, and the services that keep and read the indexes: the Weaver's graph, the Smelter's vectors, and the Librarian that answers from them. Each can be rebuilt from the record.
    """

    api_version: Annotated[StackApiVersion, Field(alias="apiVersion")]
    kind: KnowledgeIndexKind
    metadata: Metadata
    spec: KnowledgeIndexSpec


LastEventIds = NewType("LastEventIds", dict[ResourceId, PersistedEventId])
"""
Where a knowledge base's stream was: for each scope, a resource's id, the id of the last recorded event delivered on it.
"""

LeanAxioms = NewType("LeanAxioms", list[str])
"""
What of Lean's a case that Lean writes is there for: declarations of lean/, by their names. An implementation that fails the case has one of these wrong. Each case of a table that Lean writes states them.
"""


class LibrarianAnswerFormatsFormatsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[
        str, Field(description="A prompt that asks for elements, as definitions/tables/librarian/prompt_cases.ml's `elements` names it.")
    ]
    about: Annotated[str, Field(description="What an element is, in prose.")]
    element: Annotated[JsonValue, Field(description="The JSON Schema of one element of the answer.")]


class LibrarianAnswerFormats(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/librarian/answer_formats.ml: the element of the array each prompt that asks for elements asks a model for.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    formats: list[LibrarianAnswerFormatsFormatsItem]


class QdrantVectorsConfig(WireModel, frozen=True, extra="forbid"):
    """
    A vector index kept in a Qdrant server, asked over its REST API with a token.
    """

    type: Literal["qdrant"]
    host: Annotated[str, Field(description="The server's host.")]
    port: Annotated[int, Field(description="The port its REST API listens on.")]
    token_env: Annotated[
        str,
        Field(
            alias="tokenEnv",
            description="The environment variable holding the token the service presents to the server on every request, which says what of the index it may read and write. The token is never a value here.",
        ),
    ]


class MemoryVectorsConfig(WireModel, frozen=True, extra="forbid"):
    """
    A vector index held in the memory of the one process that is given it: for a test. It cannot be shared between processes, so a service that writes the index for another to search, or searches what another wrote, refuses it.
    """

    type: Literal["memory"]


type VectorsConfig = Annotated[
    QdrantVectorsConfig | MemoryVectorsConfig,
    Field(
        description="The vector index a service writes or searches, and what that kind of index needs to be reached: one of the kinds `xynolog-vectors` has a store for, told apart by `type`.",
        discriminator="type",
    ),
]


class LibrarianEngineConfig(WireModel, frozen=True, extra="forbid"):
    """
    The engine a Librarian actor asks: which it is, and where its provider is reached.
    """

    engine: Engine
    base_url: Annotated[str, Field(alias="baseUrl", description="The address the provider's API is reached at.")]
    api_key_env: Annotated[
        str | None,
        Field(
            alias="apiKeyEnv",
            description="The environment variable holding the provider's API key, for a provider that takes one (definitions/tables/inference/provider_keys.ml): required for one that always does.",
        ),
    ] = None


class LibrarianConfigGather(WireModel, frozen=True, extra="forbid"):
    """
    The bound on a gather.
    """

    settle_timeout_ms: Annotated[
        int,
        Field(
            alias="settleTimeoutMs",
            description="How long one request waits for the Smelter, in milliseconds: for the text of a resource whose text is derived, and, in a gather around a resource, for its decision on the resource, before the request is answered without the text or the similar passages.",
        ),
    ]


class LibrarianConfigSearch(WireModel, frozen=True, extra="forbid"):
    """
    The bound on a search by meaning.
    """

    semantic_floor: Annotated[float, Field(alias="semanticFloor", description="The least similarity a hit by meaning must have.")]


class LibrarianConfig(WireModel, frozen=True, extra="forbid"):
    """
    Everything a Librarian reads at boot: nothing in it is defaulted by the Librarian. Whoever starts a Librarian writes it, from the knowledge base's stack documents, and the Librarian reads it from the path its `--config` flag names. This schema is the contract, and a Librarian needs no launcher. Started without `--config`, or with a path that names no file, the Librarian refuses to start and says which. No secret is a value here: the graph database's password, an embedding provider's key and a model provider's key are each named by the environment variable that holds it, and the Librarian's own service account is `XYNOLOG_OIDC_CLIENT_ID` and `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not this schema's is refused at boot, by its first fault (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
    """

    kb: KbIdentity
    gateway_url: Annotated[
        str, Field(alias="gatewayUrl", description="The URL the Librarian reaches the gateway at: its route to the bus.")
    ]
    identity: Annotated[ServiceIdentity, Field(description="The issuer the Librarian's service account signs in at.")]
    archivist: Annotated[
        ServiceAddress,
        Field(description="Where the Archivist listens. The Librarian reads a resource's bytes from it, as its service account."),
    ]
    graph: GraphConfig
    vectors: VectorsConfig
    embedding: EmbeddingConfig
    matcher: LibrarianEngineConfig
    gatherer: LibrarianEngineConfig
    model_catalogue: Annotated[
        str,
        Field(
            alias="modelCatalogue",
            description="The path of a model catalogue file: what each model of a provider can take, for the providers whose own APIs do not say (`google`, `openai`, `together`). A Librarian whose matcher or gatherer is of one of those providers refuses to start where the file cannot be read, and where it states nothing of that model. A Librarian with no such model does not read it.",
        ),
    ]
    gather: LibrarianConfigGather
    search: LibrarianConfigSearch
    port: Annotated[int, Field(description="The port the Librarian answers `/health` on.")]
    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    log_format: Annotated[LogFormat, Field(alias="logFormat")]


class LibrarianFollowed(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/librarian/followed.ml: the signals a Librarian follows.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    signals: Annotated[list[str], Field(description="Each signal the Librarian follows.")]


type LibrarianHealthStatus = Literal["ok"]

type LibrarianHealthActorsItem = Literal["matcher", "gatherer"]

type LibrarianStoreAsked = Annotated[
    Literal["answered", "failed"],
    Field(
        description="How the last thing a Librarian asked of one of its stores ended (LIBRARIAN.md § Health). Reaching a store at its start is such a thing, so none is ever unasked."
    ),
]


class LibrarianHealthStores(WireModel, frozen=True, extra="forbid"):
    """
    How the last thing it asked of each of its stores ended.
    """

    graph: Annotated[LibrarianStoreAsked, Field(description="Its graph database.")]
    vectors: Annotated[LibrarianStoreAsked, Field(description="Its vector index. One that says it has no such collection answered.")]


type LibrarianModelAsked = Annotated[
    Literal["unasked", "answered", "failed"],
    Field(
        description="How the last thing a Librarian asked of one of its models ended (LIBRARIAN.md § Health): `unasked` of one it has asked nothing since it started."
    ),
]


class LibrarianHealthModels(WireModel, frozen=True, extra="forbid"):
    """
    How the last thing it asked of each of its models ended.
    """

    embedding: Annotated[
        LibrarianModelAsked, Field(description="The model that makes the vector of a search's words, by its last embedding.")
    ]
    matcher: Annotated[
        LibrarianModelAsked, Field(description="The model that scores the candidates of a reference, by its last generation.")
    ]
    gatherer: Annotated[
        LibrarianModelAsked, Field(description="The model that writes what a gather and a summary carry, by its last generation.")
    ]


class LibrarianHealth(WireModel, frozen=True, extra="forbid"):
    """
    The Librarian's health answer (LIBRARIAN.md § Health): six members, each from what the Librarian holds, for it asks nothing of the gateway, its stores or its models to answer. `status` is `ok` whenever it answers, and says what else is so in the members beside it. Its port opens last, after it has begun to take requests from the bus, so a Librarian whose health answers has begun to answer.
    """

    status: LibrarianHealthStatus
    kb: Annotated[
        KbDid,
        Field(
            description="The DID of the knowledge base it serves: the one its document names, which that knowledge base said it is before the Librarian reached its stores."
        ),
    ]
    actors: Annotated[list[LibrarianHealthActorsItem], Field(description="The two actors it runs, `matcher` and `gatherer`.")]
    stream: Annotated[
        ConnectionState,
        Field(
            description="The state of its own stream of the bus, one of definitions/tables/client/connection_states.ml's. Requests reach it while it is `open`."
        ),
    ]
    stores: LibrarianHealthStores
    models: LibrarianHealthModels


class WorkerMessagesBootItemOwnBootRefusal(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    refusal: Annotated[
        str,
        Field(
            description="The refusal, in place of the line's `{refusal}`. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."
        ),
    ]


class WorkerMessagesBootItemSharedBootRefusal(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written. What fills its text is the shared row's.")]
    boot_refusal: Annotated[
        str,
        Field(
            alias="bootRefusal",
            description="The `name` of the row of definitions/tables/service_environment/boot_refusals.ml's `refusals` that is this refusal, with `{service}` and `{schema}` the service's and its document's, as its table's `$comment` names them.",
        ),
    ]


type WorkerMessagesBootItem = WorkerMessagesBootItemOwnBootRefusal | WorkerMessagesBootItemSharedBootRefusal


class SmelterMessagesLoggedItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    level: LogLevel
    situation: Annotated[
        str, Field(description="When it is written, what fills each `{name}` of its fields, and what each fact it carries says.")
    ]
    message: Annotated[str, Field(description="The line's message, word for word.")]
    fields: Annotated[
        dict[str, str],
        Field(
            description="The facts the line is logged with whose form is stated, by name: each a text whose `{name}` is filled as the row's `situation` says. A fact that is a number is its decimal digits."
        ),
    ]
    carries: Annotated[
        list[str],
        Field(
            description="The facts the line is logged with beside `fields`, whose value the row's `situation` says and whose form is not stated. The line may carry others."
        ),
    ]


class LibrarianMessages(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/librarian/messages.ml: the words of a Librarian's refusals to start on its document or its environment, of the failures it answers that are the Librarian's own, and of the messages it logs that a reader relies on.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    boot: Annotated[
        list[WorkerMessagesBootItem],
        Field(
            description="Each refusal to start on its document or its environment, written in definitions/tables/service_environment/boot_refusals.ml's `line`."
        ),
    ]
    failures: Annotated[
        list[ArchivistMessagesUnsentItem],
        Field(description="Each failure of a request that is the Librarian's own, on the request's failure channel."),
    ]
    logged: Annotated[
        list[SmelterMessagesLoggedItem], Field(description="Each message the Librarian logs that a reader of its output relies on.")
    ]


class LibrarianPlaces(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/librarian/places.ml: how many requests of one channel a Librarian answers at once, and how many wait.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    requests: Annotated[list[str], Field(description="Each request the two bounds are of: each has places of its own.")]
    at_once: Annotated[int, Field(alias="atOnce", description="How many requests of one channel are answered at once, at most.")]
    waiting: Annotated[int, Field(description="How many requests of one channel wait, at most, beside those being answered.")]


class LibrarianPromptScore(WireModel, frozen=True, extra="forbid"):
    candidate: float
    score: float


class LibrarianPromptSuggestion(WireModel, frozen=True, extra="forbid"):
    suggestion: str


type LimitRefusalCode = Annotated[
    Literal["streams", "emit-rate", "unanswered-requests", "capacity", "refusal-rate"],
    Field(
        description="`streams`: the principal already holds as many streams as its coefficient of `x-xynolog-limits.streamsPerPrincipal` allows. `emit-rate`: the principal's emits have used its bucket, whose rate and burst are its coefficient of `x-xynolog-limits.emitsPerPrincipal`, per gateway process. `unanswered-requests`: the client already awaits as many replies as `BusSubscribeRequest.pendingReplies` may name. `capacity`: the gateway holds as many queued bytes as it can. `refusal-rate`: the request's credential was refused, and the requests its holder has had refused have used their allowance; it answers only a request whose token has already failed verification, so it says what a 401 says, and a client that can renew its token renews it and sends the request again rather than waiting (contract/TRANSPORT-CONTRACT.md § A refused credential)."
    ),
]


class LimitRefusal(WireModel, frozen=True):
    """
    An ErrorResponse that names, in `code`, the limit the request met.
    """

    error: Annotated[str, Field(description="What went wrong, in a sentence.")]
    code: LimitRefusalCode
    hint: Annotated[str | None, Field(description="What the caller can do about it, when there is something to say.")] = None
    details: JsonValue | None = None


type LocalRootCurrent = Annotated[
    Literal["cwd", "xynolog-root"],
    Field(description="How the control server's own directory selects it, when it does — standing in it (cwd), or XYNOLOG_ROOT."),
]


class LocalRoot(WireModel, frozen=True, extra="forbid"):
    """
    A local root: a clone of a knowledge base on this machine, registered, with a stack recorded, or both.
    """

    placement: Annotated[Literal["local"], Field(description="Its stack runs on this machine.")]
    path: Annotated[str, Field(description="The clone's path.")]
    present: Annotated[
        bool, Field(description="Whether the directory exists. A registered root whose directory is gone is kept, and says so.")
    ]
    current: LocalRootCurrent | None = None
    registered: Annotated[bool, Field(description="Whether the registry (roots.json) records it.")]
    recorded: Annotated[
        bool,
        Field(
            description="Whether a stack of it is recorded on this machine, whether or not any of its containers run. status.snapshot says whether it runs."
        ),
    ]
    last_used: Annotated[
        str | None, Field(alias="lastUsed", description="When a command last used it, in RFC 3339, as the registry records it.")
    ] = None
    did: Annotated[
        KbDid | None,
        Field(
            description='The KB\'s did:web identifier, from its committed project file — "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no domain has no identity to publish, and the launcher refuses to start it rather than inventing or defaulting one. NOT unique on a machine: a did names the knowledge base, not a running copy of it, so a local clone and a codespace of the same repo legitimately share one and both are listed. host:port is the unique field (at most one entry per address), so consumers look up by ADDRESS and use the did to VERIFY that the copy they reached is the KB they meant — an address alone cannot say which KB is which, and an identity alone cannot say which copy.'
        ),
    ] = None
    site_name: Annotated[
        str | None, Field(alias="siteName", description="Human-readable site name from the KB's project file (site.siteName), for display")
    ] = None
    identity_error: Annotated[
        str | None, Field(alias="identityError", description="Why its identity could not be read from its clone, when it could not.")
    ] = None
    config: Annotated[str | None, Field(description="The Inference document a start of it runs, as the registry records it.")] = None
    configs: Annotated[
        list[str] | None,
        Field(description="When its directory is present: the Inference documents its clone has, as start --config names them."),
    ] = None


type OutputStream = Annotated[Literal["stdout", "stderr"], Field(description="Which of a container's streams a line was on.")]


class LogRecord(WireModel, frozen=True, extra="forbid"):
    """
    One line one of a stack's services wrote. The launcher removes from it each secret value the launcher generated or read; anything else the service wrote is the client's to handle. The launcher keeps no copy.
    """

    request_id: Annotated[RequestId, Field(alias="requestId")]
    service: Annotated[ServiceRole, Field(description="The role whose container wrote the line.")]
    worker: Annotated[WorkerName | None, Field(description="For the role worker: which of the machine's workers wrote the line.")] = None
    stream: Annotated[OutputStream, Field(description="Which of the container's streams the line was on.")]
    line: Annotated[str, Field(description="The line, without its newline.")]
    received_at: Annotated[
        str,
        Field(
            alias="receivedAt",
            description="When the launcher read the line, in RFC 3339 with its fraction: a container's own lines carry the time it wrote them, if any.",
        ),
    ]


class LogsFollowParams(WireModel, frozen=True, extra="forbid"):
    """
    logs.follow's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: Annotated[
        Target | None,
        Field(
            description="Which knowledge base's stack. Absent: the one the command line chooses, standing where the control server was started."
        ),
    ] = None
    runtime: Annotated[Runtime | None, Field(description="Keep to the local stacks, as --runtime does.")] = None
    service: Annotated[
        str | None, Field(description="Just this service's container, as --service names it. Absent: each Xynolog service the stack runs.")
    ] = None
    worker: Annotated[
        WorkerName | None,
        Field(description="Just this one worker, as --worker names it. Refused beside service, whose worker is every worker."),
    ] = None


class LogsFollowResult(WireModel, frozen=True, extra="forbid"):
    """
    A follow whose every source ended on its own. A follow the client cancels is answered with control.cancelled.
    """

    services: Annotated[list[ServiceRole], Field(description="The roles whose containers were followed.")]


type MachineWorkerDefinedBy = Annotated[
    Literal["machine", "knowledge-base"],
    Field(
        description="Whose file states its models. machine: this machine's WorkerPool document, which gives it the same models everywhere. knowledge-base: each knowledge base's own Inference document. The worker local does a knowledge base's jobs with the document its stack starts on, and any other with the document of its own name, where the stack starts on another."
    ),
]


class WorkerKnowledgeBase(WireModel, frozen=True, extra="forbid"):
    """
    What one worker of this machine is to one knowledge base: whether it is switched on there, and the models it does the jobs with.
    """

    did: KbDid
    root: Annotated[
        str | None,
        Field(
            description="Its clone on this machine. Absent for a knowledge base somebody else runs, which xynolog worker kb add put on the worker's list."
        ),
    ] = None
    on: Annotated[
        bool,
        Field(
            description="Whether the worker is switched on there. Where it is not, its account there is locked, so it signs in to nothing and reads nothing; at an issuer somebody else runs, that is theirs to do. For a knowledge base that has never started, it is what its first start will do: local, and each worker this machine provides whose every provider the knowledge base's own document names, are on."
        ),
    ]
    jobs: Annotated[
        JobEngines,
        Field(description="The model it does each job with there, of the jobs a model does. It claims none of those that is absent here."),
    ]


class MachineWorker(WireModel, frozen=True, extra="forbid"):
    """
    One worker this machine can run, and the knowledge bases here it can serve. Whether it runs is its service's, in status.snapshot.
    """

    name: WorkerName
    defined_by: Annotated[MachineWorkerDefinedBy, Field(alias="definedBy")]
    knowledge_bases: Annotated[
        list[WorkerKnowledgeBase],
        Field(alias="knowledgeBases", description="Each knowledge base it serves or can be switched on for. Empty: there is none."),
    ]


class MarkAnnotationRequest(WireModel, frozen=True, extra="forbid"):
    """
    What writing an annotation is handed: the annotation, and the job it is for, where it is for one. MarkCreateRequest is the message that is sent of it, with the job beside the annotation and not in it.
    """

    motivation: Motivation
    target: AnnotationTarget
    body: Annotated[
        AnnotationBodies | None,
        Field(
            description="Optional body. Omit for annotations whose motivation alone is meaningful (highlighting) or whose user-supplied content is empty. Shape matches Annotation.body."
        ),
    ] = None
    job_id: Annotated[
        JobId | None,
        Field(alias="jobId", description="The job this annotation is written for. Absent when it is written on its writer's own account."),
    ] = None
    attempt: Annotated[
        JobAttempt | None,
        Field(description="The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without."),
    ] = None


class MarkArchiveCommand(WireModel, frozen=True):
    """
    Bus command to archive a resource.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class MarkCommitCommand(WireModel, frozen=True):
    """
    Bus command to persist a detection unit's annotations as one acknowledged batch. It is answered only after every annotation is in the event log, so a worker can gate unit completion on durability rather than on emission. The batch is the unit: a partial commit is reported as a failure, and the worker retries the whole unit, which is safe because annotation ids are deterministic: content-addressed, so re-emitting one is a no-op.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    job_id: Annotated[
        JobId | None,
        Field(
            alias="jobId",
            description="The job this batch is written for. The knowledge base takes it from the job's holder alone, and records whoever the job is for as who asked for these annotations. Absent when the sender writes on their own account.",
        ),
    ] = None
    attempt: Annotated[
        JobAttempt | None,
        Field(description="The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without."),
    ] = None
    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="Resource every annotation in this batch targets.")]
    annotations: Annotated[
        list[Annotation],
        Field(
            description="The unit's annotations, already built with deterministic ids. Re-committing an identical batch is a no-op rather than a duplicate."
        ),
    ]


class MarkCommitOkResponse(WireModel, frozen=True):
    """
    What the commit persisted.
    """

    persisted: Annotated[
        int,
        Field(
            description="Annotations the command named that are durable in the event log. Equals the batch size on success, on a first commit and on a retry alike — the commit appends only what the resource does not already hold and, of a job's batch, what nobody has removed from it since the job was first assigned, so a wholly-redundant retry has still succeeded and says so. Not an append tally: a caller must never have to read a 0 as 'all good'."
        ),
    ]
    annotation_ids: Annotated[
        list[AnnotationId],
        Field(
            alias="annotationIds",
            description="Ids the batch covers, whether appended now, already present, or removed since the job was first assigned.",
        ),
    ]


class MarkCommitOk(WireModel, frozen=True):
    """
    Durability acknowledgement for a mark:commit batch: every annotation named by the command is in the event log at the moment this is emitted.
    """

    response: MarkCommitOkResponse


class MarkCreateOkResponse(WireModel, frozen=True):
    """
    The created annotation's identity.
    """

    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]


class MarkCreateOk(WireModel, frozen=True):
    """
    Success reply after creating an annotation, matched to the originating command by correlationId.
    """

    response: MarkCreateOkResponse


class MarkCreateRequest(WireModel, frozen=True):
    """
    Raw annotation creation intent — bus handler assembles the W3C annotation
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    request: CreateAnnotationRequest
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    job_id: Annotated[
        JobId | None,
        Field(
            alias="jobId",
            description="The job this annotation is written for. The knowledge base takes it from the job's holder alone, and records whoever the job is for as who asked for it. Absent when the sender writes on their own account.",
        ),
    ] = None
    attempt: Annotated[
        JobAttempt | None,
        Field(description="The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without."),
    ] = None


class MarkDeleteCommand(WireModel, frozen=True):
    """
    Bus command to delete an annotation.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]
    resource_id: Annotated[ResourceId | None, Field(alias="resourceId")] = None


class MarkDeleteOkResponse(WireModel, frozen=True):
    """
    The deleted annotation's identity.
    """

    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]


class MarkDeleteOk(WireModel, frozen=True):
    """
    Success reply after deleting an annotation, matched to the originating command by correlationId.
    """

    response: MarkDeleteOkResponse


type MarkJobResult = Annotated[
    MarkJobDone | JobDeclined,
    Field(
        description="What the holder of a `mark` job says of it once it is done: its counts, or a decline. Neither names its kind: a decline is the one with `declined`."
    ),
]


class MarkNameConversationCommand(WireModel, frozen=True):
    """
    Bus command to name a conversation, in place of any name it has.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    name: Annotated[str, Field(description="What the conversation is called.")]
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None


class MarkRequestedEvent(WireModel, frozen=True):
    """
    Emitted when the user requests a new mark (annotation) on a resource
    """

    source: Annotated[
        ResourceId,
        Field(
            description="The '@id' of the resource the mark belongs to (W3C target.source). Routes the event to the right viewer/state unit when a host mounts many viewers on one session."
        ),
    ]
    selector: Annotated[AnnotationSelector, Field(description="One or more W3C selectors")]
    motivation: Motivation


class MarkSubmitEvent(WireModel, frozen=True):
    """
    Emitted when a mark is submitted with its annotation body
    """

    source: Annotated[
        ResourceId,
        Field(
            description="The '@id' of the resource the mark belongs to (W3C target.source). Routes the submit to the state unit bound to that resource — without it, N mounted units each create the annotation (N copies on N resources)."
        ),
    ]
    motivation: Motivation
    selector: Annotated[AnnotationSelector, Field(description="One or more W3C selectors")]
    body: Annotated[
        AnnotationBodies | None,
        Field(
            description="Optional body. Omit for annotations whose motivation alone is meaningful (e.g. highlighting) or whose user-supplied content is empty (e.g. an assessing annotation saved without comment text). Shape matches Annotation.body."
        ),
    ] = None


class MarkUnarchiveCommand(WireModel, frozen=True):
    """
    Bus command to unarchive a previously archived resource.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class MarkUpdateBodyCommand(WireModel, frozen=True):
    """
    Bus command to update an annotation's body with patch operations.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    annotation_id: Annotated[AnnotationId, Field(alias="annotationId")]
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    operations: list[BodyOperation]


class MarkUpdateEntityTypesCommand(WireModel, frozen=True):
    """
    Bus command to replace the entity types on a resource.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    current_entity_types: Annotated[list[str], Field(alias="currentEntityTypes")]
    updated_entity_types: Annotated[list[str], Field(alias="updatedEntityTypes")]


type MatchQuality = Annotated[
    Literal["normalized", "case-insensitive", "fuzzy"],
    Field(
        description="Which looser search found a quoted selection, stated of a span whose `anchorMethod` is `fuzzy-match` and only then. Which search finds it is reconcile's rule (definitions/tables/annotations/reconcile_cases.ml)."
    ),
]


class MatchResourcesRequest(WireModel, frozen=True):
    """
    Request to search the knowledge base's resources by text. The Librarian answers: it matches the text lexically, and when nothing matches, by meaning.
    """

    search: Annotated[str, Field(description="The text to search for.")]
    archived: bool | None = None
    entity_type: Annotated[str | None, Field(alias="entityType")] = None
    offset: Annotated[
        int | None, Field(description="How many of the resources the search finds are passed over before the page begins.")
    ] = None
    limit: Annotated[int | None, Field(description="The most resources a page has.")] = None


type MatchResourcesResponseMatchKind = Annotated[
    Literal["lexical", "semantic"],
    Field(
        description="What kind of answer this is: 'lexical' — the resources matched the query text; 'semantic' — no lexical match existed, and these resources discuss the query per the vector index. Required so every producer labels its answer; a UI can render semantic results as a different kind of page ('no title matches, but these documents discuss it')."
    ),
]


class MatchResourcesResponse(WireModel, frozen=True):
    """
    One page of the resources a text search found, and which kind of answer it is.
    """

    resources: list[ResourceDescriptor]
    total: Annotated[int, Field(description="How many resources the search found in all, and not only on this page.")]
    offset: Annotated[
        int, Field(description="How many of the resources the search found were passed over before this page, as the request stated.")
    ]
    limit: Annotated[int, Field(description="The limit the search was made with.")]
    match_kind: Annotated[MatchResourcesResponseMatchKind, Field(alias="matchKind")]


class MatchResourcesResult(WireModel, frozen=True):
    """
    Result of searching resources by text
    """

    response: MatchResourcesResponse


class MatchSearchFailed(CommandError, frozen=True):
    """
    The payload of `match:search-failed`: a CommandError that names the reference whose candidates could not be searched for.
    """

    reference_id: Annotated[AnnotationId, Field(alias="referenceId", description="The reference the search was asked for.")]


class MatchSearchOptions(WireModel, frozen=True, extra="forbid"):
    """
    What a search for what a reference could refer to is told beside the reference and its context: MatchSearchRequest's other members. definitions/tables/client/surface.ml's `match.search` cases state what is sent for one left out.
    """

    limit: Annotated[int | None, Field(description="Maximum number of candidate results to return")] = None
    use_semantic_scoring: Annotated[
        bool | None, Field(alias="useSemanticScoring", description="Enable semantic similarity scoring in addition to keyword matching")
    ] = None


class MatchSearchRequest(WireModel, frozen=True):
    """
    Request payload sent on the match:search-request bus channel to find candidate matches.
    """

    resource_id: Annotated[
        ResourceId,
        Field(
            alias="resourceId",
            description="Resource ID the reference annotation belongs to. Used to scope result events on the EventBus so the events-stream delivers them to participants viewing this resource.",
        ),
    ]
    reference_id: Annotated[AnnotationId, Field(alias="referenceId", description="Annotation ID of the reference to search candidates for")]
    context: Annotated[GatheredContext, Field(description="Gathered context for the reference annotation")]
    limit: Annotated[int | None, Field(description="Maximum number of candidate results to return")] = None
    use_semantic_scoring: Annotated[
        bool | None, Field(alias="useSemanticScoring", description="Enable semantic similarity scoring in addition to keyword matching")
    ] = None


class ScoredResource(ResourceDescriptor, frozen=True):
    """
    A resource returned by a search, carrying its relevance score and the reason it matched.
    """

    score: Annotated[float | None, Field(description="Relevance score assigned by the matcher; higher is a better candidate.")] = None
    match_reason: Annotated[str | None, Field(alias="matchReason", description="Human-readable reason for the match.")] = None


class MatchSearchResult(WireModel, frozen=True):
    """
    Search results payload emitted on match:search-results SSE channel.
    """

    reference_id: Annotated[AnnotationId, Field(alias="referenceId")]
    response: Annotated[list[ScoredResource], Field(description="The scored candidates, best first.")]


class McpToolsToolsItemArgumentsItemArgumentMember(WireModel, frozen=True, extra="forbid"):
    """
    A member of a component, required when the component requires it, unless optional says why the tool leaves it out.
    """

    from_: Annotated[str, Field(alias="from", description="The component.")]
    member: Annotated[str, Field(description="A property of the component, by its name.")]
    optional: Annotated[str | None, Field(description="Why the tool leaves out a member the component requires.")] = None


class McpToolsToolsItemArgumentsItemComponent(WireModel, frozen=True, extra="forbid"):
    """
    A whole component, by the argument's own name.
    """

    name: Annotated[str, Field(description="The argument's name.")]
    required: Annotated[bool, Field(description="Whether the tool requires it.")]
    schema_: Annotated[str, Field(alias="schema", description="The component.")]


class McpToolsToolsItemArgumentsItemComponentListListOfListOfMember(WireModel, frozen=True, extra="forbid"):
    """
    A member of a component.
    """

    from_: Annotated[str, Field(alias="from", description="The component.")]
    member: Annotated[str, Field(description="A property of the component, by its name.")]


class McpToolsToolsItemArgumentsItemComponentList(WireModel, frozen=True, extra="forbid"):
    """
    A list of a component, or of a member of one, by the argument's own name.
    """

    name: Annotated[str, Field(description="The argument's name.")]
    required: Annotated[bool, Field(description="Whether the tool requires it.")]
    list_of: Annotated[
        str | McpToolsToolsItemArgumentsItemComponentListListOfListOfMember,
        Field(alias="listOf", description="A list of a component, or of a member of one."),
    ]


class McpToolsToolsItemArgumentsItemOwn(WireModel, frozen=True, extra="forbid"):
    """
    An argument of the tool's own, by its name.
    """

    name: Annotated[str, Field(description="The argument's name.")]
    required: Annotated[bool, Field(description="Whether the tool requires it.")]
    own: Annotated[JsonValue, Field(description="The MCP layer's own schema, not the spec's.")]


type McpToolsToolsItemArgumentsItem = (
    McpToolsToolsItemArgumentsItemArgumentMember
    | McpToolsToolsItemArgumentsItemComponent
    | McpToolsToolsItemArgumentsItemComponentList
    | McpToolsToolsItemArgumentsItemOwn
)


class McpToolsToolsItemResultWhole(WireModel, frozen=True, extra="forbid"):
    """
    A whole component.
    """

    component: Annotated[str, Field(description="The component.")]


class McpToolsToolsItemResultMembersMembersValueResultMember(WireModel, frozen=True, extra="forbid"):
    """
    A member of a component.
    """

    from_: Annotated[str, Field(alias="from", description="The component.")]
    member: Annotated[str, Field(description="A property of the component, by its name.")]
    required: Annotated[bool, Field(description="Whether the tool requires it.")]


class McpToolsToolsItemResultMembersMembersValueResultComponent(WireModel, frozen=True, extra="forbid"):
    """
    A whole component.
    """

    required: Annotated[bool, Field(description="Whether the tool requires it.")]
    schema_: Annotated[str, Field(alias="schema", description="The component.")]


class McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember(WireModel, frozen=True, extra="forbid"):
    """
    A member of a component.
    """

    from_: Annotated[str, Field(alias="from", description="The component.")]
    member: Annotated[str, Field(description="A property of the component, by its name.")]


class McpToolsToolsItemResultMembersMembersValueResultComponentList(WireModel, frozen=True, extra="forbid"):
    """
    A list of a component, or of a member of one.
    """

    required: Annotated[bool, Field(description="Whether the tool requires it.")]
    list_of: Annotated[
        str | McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember,
        Field(alias="listOf", description="A list of a component, or of a member of one."),
    ]


class McpToolsToolsItemResultMembersMembersValueResultOwn(WireModel, frozen=True, extra="forbid"):
    """
    A member of the tool's own.
    """

    required: Annotated[bool, Field(description="Whether the tool requires it.")]
    own: Annotated[JsonValue, Field(description="The MCP layer's own schema, not the spec's.")]


class McpToolsToolsItemResultMembers(WireModel, frozen=True, extra="forbid"):
    """
    An object of members, by name.
    """

    members: Annotated[
        dict[
            str,
            McpToolsToolsItemResultMembersMembersValueResultMember
            | McpToolsToolsItemResultMembersMembersValueResultComponent
            | McpToolsToolsItemResultMembersMembersValueResultComponentList
            | McpToolsToolsItemResultMembersMembersValueResultOwn,
        ],
        Field(description="Each member, by its name."),
    ]


class McpToolsToolsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The tool's name, as tools/list gives it.")]
    title: Annotated[str, Field(description="The tool's title, and its annotations' title.")]
    description: Annotated[str, Field(description="What the tool does, for a model.")]
    calls: Annotated[list[str], Field(description="The client methods the tool calls. A tool that calls none takes no kb.")]
    read_only: Annotated[
        Literal[True] | None, Field(alias="readOnly", description="The tool changes nothing: its readOnlyHint. Absent, it may.")
    ] = None
    destructive: Annotated[
        Literal[True] | None, Field(description="The tool may destroy what it changes: its destructiveHint. Absent, it does not.")
    ] = None
    arguments: Annotated[list[McpToolsToolsItemArgumentsItem], Field(description="The tool's arguments, besides kb.")]
    result: Annotated[
        McpToolsToolsItemResultWhole | McpToolsToolsItemResultMembers | None,
        Field(description="The tool's structured result. A tool with none answers in text alone."),
    ] = None


class McpTools(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/mcp/tools.ml: the tools `xynolog mcp` serves, each with the client methods it calls and its arguments and result by where the spec states them, and every client method no tool calls.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    kb: Annotated[
        JsonValue, Field(description="The argument added to every tool that calls a client method: which knowledge base the call is for.")
    ]
    tools: Annotated[list[McpToolsToolsItem], Field(description="Each tool, in the order tools/list gives them.")]
    left_out: Annotated[
        dict[str, str], Field(alias="leftOut", description="Every client method no tool calls, by <namespace>.<method>, with why.")
    ]


class MediaTokenRequest(WireModel, frozen=True):
    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="The resource whose file the token opens.")]
    checksum: Annotated[
        str,
        Field(
            description="The one file of it that the token opens: the `checksum` of its Representation. Whether the resource has it is not looked up."
        ),
    ]


class MediaTokenResponse(WireModel, frozen=True):
    token: Annotated[
        str,
        Field(
            description="The media token, for the `token` query parameter of `GET /api/resources/{id}`, beside the `checksum` it was asked for."
        ),
    ]
    expires_in_seconds: Annotated[
        int,
        Field(alias="expiresInSeconds", description="How long the token is good for, from when it was minted: its `exp` less its `iat`."),
    ]


class MediaTypesRegistryMediaTypesItem(WireModel, frozen=True, extra="forbid"):
    media_type: Annotated[SupportedMediaType, Field(alias="mediaType")]
    extension: Annotated[str, Field(description="A file extension, with its dot.")]
    label: Annotated[str, Field(description="The name a person reads.")]
    render: Annotated[
        str,
        Field(
            description="The viewer a reader mounts, one of `render`. It does not say that every reader can show every file of the type: one that cannot show a file says so, and offers its download."
        ),
    ]
    anchoring: Annotated[str, Field(description="The annotation model, one of `anchoring`.")]
    text_source: Annotated[str, Field(alias="textSource", description="Where its text comes from, one of `textSource`.")]
    authorable: bool
    uploadable: bool
    generatable: bool


class MediaTypesRegistry(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/media_types/registry.ml: the media types a knowledge base admits, and what the system can do with each.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    render: Annotated[list[str], Field(description="The viewers a reader mounts.")]
    anchoring: Annotated[list[str], Field(description="The annotation models.")]
    text_source: Annotated[list[str], Field(alias="textSource", description="Where a type's text comes from.")]
    extension_aliases: Annotated[
        dict[str, str],
        Field(alias="extensionAliases", description="Each extension another stands for, by the extension that stands for it."),
    ]
    media_types: Annotated[
        list[MediaTypesRegistryMediaTypesItem], Field(alias="mediaTypes", description="One row for each member of SupportedMediaType.")
    ]


class MediaUrl(WireModel, frozen=True, extra="forbid"):
    """
    An address that opens one file of a resource by itself, for what is given an address and nothing else: an image, a media player, a download link (contract/TRANSPORT-HTTP.md, An address that opens one file).
    """

    url: Annotated[
        str, Field(description="The address, under the client's own base URL. Whoever holds it can read the file until it ends.")
    ]
    expires_in_seconds: Annotated[
        int,
        Field(
            alias="expiresInSeconds",
            description="How long the address is good for, from when the gateway minted the token in it. A read begun by then is answered whole.",
        ),
    ]


class MessageUpload(WireModel, frozen=True):
    """
    The multipart upload of a turn with its message. A client sends it to the gateway's `PUT /conversations/{conversationId}/turns/{turnId}`, which forwards it untouched to the Archivist's route of the same path. The Archivist makes the message a resource, chooses where its file goes, and adds the turn. The two ids of the path name the turn, so an upload sent again under them is the same one.
    """

    name: Annotated[
        str,
        Field(
            description="The message's name, as its resource has it. The first turn's is the conversation's title until the conversation is named."
        ),
    ]
    file: Annotated[Binary, Field(description="The message's bytes, as the part carries them.")]
    format: Annotated[str, Field(description="Media type of the message (e.g. text/markdown)")]
    prior_turn_id: Annotated[
        TurnId | None,
        Field(
            alias="priorTurnId",
            description="The turn this one comes after. Absent for a turn that comes after none: the conversation's first, or a second beginning of it.",
        ),
    ] = None
    run_id: Annotated[
        RunId | None,
        Field(alias="runId", description="The run of a model that made the message. The turn ends it. Absent when no run did."),
    ] = None
    instrument: Annotated[
        str | None,
        Field(
            description="What the message was written with, when the uploader says: a JSON-stringified array of Instrument, never empty. The knowledge base records it on the event that makes the resource and on the one that adds the turn, as the uploader's own word."
        ),
    ] = None


class OpenResource(WireModel, frozen=True):
    """
    A resource open in a knowledge base: which resource, the name it is shown by, when it was opened and its place among the others open there. A registry shows them by their places, and two in one place by when each was opened, first first.
    """

    id: Annotated[ResourceId, Field(description="The resource.")]
    name: Annotated[str, Field(description="The name the resource is shown by.")]
    opened_at: Annotated[
        int,
        Field(
            alias="openedAt",
            description="When the resource was opened, in milliseconds since the Unix epoch. Opening it again while it is open changes neither this nor its place.",
        ),
    ]
    order: Annotated[
        int,
        Field(
            description="The resource's place among those open in the knowledge base. One opened is given the place after the last taken, so a place freed by closing one is not given twice; a move gives each its place in the new order, counted from 0."
        ),
    ]
    media_type: Annotated[
        str | None,
        Field(alias="mediaType", description="The resource's media type, which its icon is chosen by. Absent when it is not known."),
    ] = None
    storage_uri: Annotated[
        str | None,
        Field(
            alias="storageUri",
            description="Where the resource is in the knowledge base's working tree, as a URI (file://docs/overview.md). Absent when it is not known.",
        ),
    ] = None


type OperationName = Annotated[
    Literal[
        "bind:update-body",
        "browse:resource-requested",
        "browse:resources-requested",
        "browse:annotation-requested",
        "browse:annotation-history-requested",
        "browse:events-requested",
        "browse:entity-types-requested",
        "browse:tag-schemas-requested",
        "browse:engines-requested",
        "browse:profiles-requested",
        "browse:kb-requested",
        "browse:directory-requested",
        "browse:conversations-requested",
        "frame:add-entity-type",
        "frame:add-tag-schema",
        "gather:requested",
        "gather:resource-requested",
        "gather:summary-requested",
        "gather:referenced-by-requested",
        "gather:limits-requested",
        "job:create",
        "job:ask",
        "job:status-requested",
        "job:list-requested",
        "job:take",
        "job:claim",
        "job:settle",
        "job:cancel-requested",
        "job:register-workers",
        "job:workers-requested",
        "job:append",
        "conversation:start-run",
        "conversation:call-tools",
        "conversation:return-tool",
        "conversation:end-run",
        "mark:create-request",
        "mark:commit",
        "mark:delete",
        "mark:archive",
        "mark:unarchive",
        "mark:update-entity-types",
        "mark:name-conversation",
        "match:search-requested",
        "match:resources-requested",
        "match:limits-requested",
        "weave:rebuild",
        "yield:create",
        "yield:clone-persist",
        "yield:update",
        "yield:clone-create",
        "yield:clone-resource-requested",
        "yield:clone-token-requested",
        "yield:add-turn",
    ],
    Field(
        description="A request/reply operation of the bus, by its request channel: each of definitions/tables/bus/registry.ml's operations, in its order. Which an operation is decides what its request, its result and its failure carry."
    ),
]


class PageAnchoredTextExtractedLinesItem(WireModel, frozen=True, extra="forbid"):
    """
    Words that share a page, a baseline and a height.
    """

    p: Annotated[int, Field(description="The page, counted from 1.")]
    y: Annotated[float, Field(description="The words' vertical position in PDF points, from the bottom of the page.")]
    h: Annotated[float, Field(description="The words' height in PDF points.")]
    words: Annotated[
        list[list[float]],
        Field(
            description="Each word as `[x, width, start, end]`: its horizontal position and width in PDF points, and the offsets of its text in `text`, which are whole numbers of Unicode code points from the start of `text`."
        ),
    ]


class PageAnchoredTextExtracted(WireModel, frozen=True, extra="forbid"):
    """
    A text, where each of its words is on the pages, and how the text was read.
    """

    text: Annotated[str, Field(description="Reading-order text of the whole resource.")]
    lines: Annotated[
        list[PageAnchoredTextExtractedLinesItem],
        Field(
            description="Where each word of `text` is, line by line. The words of a line are packed under what they share, and a line's place in the list says nothing of its place in the text."
        ),
    ]
    method: Annotated[ExtractionMethod, Field(description="How the text was extracted.")]
    pdf_class: Annotated[PdfClass | None, Field(alias="pdfClass", description="PDF classification, when the source was a PDF.")] = None
    ocr_confidence: Annotated[
        OcrConfidence | None,
        Field(alias="ocrConfidence", description="How well the engine read the pixels, when any of this text came from OCR."),
    ] = None
    unread_pages: Annotated[
        list[int] | None,
        Field(
            alias="unreadPages",
            description="1-indexed pages this extraction could not read — present only for partially covered documents (class C).",
        ),
    ] = None


class PageAnchoredTextDeclined(WireModel, frozen=True, extra="forbid"):
    """
    A decline: the content was read, and gave no text.
    """

    declined: Annotated[ExtractionDeclinedReason, Field(description="Why extraction yielded nothing, by class.")]


type PageAnchoredText = Annotated[
    PageAnchoredTextExtracted | PageAnchoredTextDeclined,
    Field(
        description="What the bytes of an anchored text are, as JSON, where its words have places on pages: the text with each word's place, the words packed in lines, or a decline naming why there is no text. definitions/tables/text/unpack_cases.ml states the ExtractionOutcome each unpacks to, and what is refused that no schema can state."
    ),
]


class PdfCoordinate(WireModel, frozen=True, extra="forbid"):
    """
    A rectangle on a page of a PDF, in PDF points from the page's bottom-left corner, y increasing upward: what the value of a PDF's FragmentSelector names. RFC 3778, whose parameters that value has, measures from the top left corner instead.
    """

    page: Annotated[int, Field(description="The page the rectangle is on.")]
    x: Annotated[float, Field(description="The rectangle's left edge.")]
    y: Annotated[float, Field(description="The rectangle's bottom edge.")]
    width: Annotated[float, Field(description="The rectangle's width.")]
    height: Annotated[float, Field(description="The rectangle's height.")]


class PendingAnnotation(WireModel, frozen=True, extra="forbid"):
    """
    The annotation a mark state unit is composing, from the selection a request asked for, until it is submitted or cancelled.
    """

    selector: AnnotationSelector
    motivation: Motivation


class PendingAuthorizationIssuer(WireModel, frozen=True):
    """
    The issuer the knowledge base trusts, and the endpoints of it a client uses.
    """

    issuer: Annotated[str, Field(description="The issuer's identifier.")]
    authorization: Annotated[str, Field(description="The issuer's authorization endpoint, where the person is sent.")]
    token: Annotated[str, Field(description="The issuer's token endpoint, where the code is exchanged.")]
    device: Annotated[
        str | None, Field(description="The issuer's device authorization endpoint (RFC 8628). Absent when the issuer has none.")
    ] = None
    revocation: Annotated[
        str | None, Field(description="The issuer's revocation endpoint (RFC 7009). Absent when the issuer has none.")
    ] = None


class PendingAuthorization(WireModel, frozen=True):
    """
    What a sign-in by a page redirect remembers across the trip to the issuer and back: the verifier and the state the issuer's response must match, where the person was connecting, what they believed they were connecting to, and the issuer's endpoints, so its completion asks nothing twice.
    """

    state: Annotated[str, Field(description="What the issuer's response must carry back to belong to this sign-in: random, as base64url.")]
    verifier: Annotated[
        str, Field(description="The PKCE code verifier (RFC 7636) the authorization code is exchanged with: random, as base64url.")
    ]
    redirect_uri: Annotated[
        str, Field(alias="redirectUri", description="Where the issuer sends the person back to, named again when the code is exchanged.")
    ]
    target: Annotated[HttpEndpoint, Field(description="Where the person was connecting.")]
    issuer: PendingAuthorizationIssuer
    kb_id: Annotated[
        str | None, Field(alias="kbId", description="The registered knowledge base being signed in to again. Absent when it is none.")
    ] = None
    expected_did: Annotated[
        KbDid | None,
        Field(
            alias="expectedDid",
            description="The did of what the person believed they clicked, checked against the answer and never assumed. Absent when they named nothing.",
        ),
    ] = None
    expected_name: Annotated[
        str | None,
        Field(alias="expectedName", description="The name of what the person believed they clicked. Absent when they named nothing."),
    ] = None


class PermissionDenied(WireModel, frozen=True, extra="forbid"):
    """
    A request was refused for lack of permission. What the session's signals raise (definitions/tables/client/surface.ml's `sessionSignals`).
    """

    detail: Annotated[str | None, Field(description="The refusal's own message, untranslated; null when it gave none.")]


class PrincipalProfileCommand(WireModel, frozen=True):
    """
    Bus command saying what a principal is called. The gateway publishes it when a principal ACTS, carrying the display name it just verified on its token, a person's or an agent's. Nobody else may emit it, so a profile is its issuer's word and never its owner's own. The Stower persists it as principal:profiled, and only when the name differs from the latest one recorded for that DID — so the log holds one line per name a principal has had, not one per act. A name is a fact ABOUT an identity, never part of the record of an act: no artifact carries it, and readers resolve it from the profiles projection. Published for a person and for an agent alike; never for a request that merely reads.
    """

    user_id: Annotated[
        UserId | None,
        Field(
            alias="_userId",
            description="The principal's DID, injected by the /bus/emit gateway from the verified token. Clients do not set this.",
        ),
    ] = None
    name: Annotated[
        str,
        Field(
            description="The display name: the issuer's `name` claim, as verified on the token that carried an act. A token with no name produces no command: the issuer is where a principal's name is set, and the name last recorded stays."
        ),
    ]


class PrincipalProfiledPayload(WireModel, frozen=True):
    """
    Payload for principal:profiled — what this principal is called, as the issuer's verified `name` claim said, recorded once per change in that principal's own stream. The event's `userId` is the principal's DID; this payload is the fact about it. Provenance never reads it: every artifact joins on the DID alone, and this is projected into `profiles` of definitions/tables/archivist/derived.ml for readers to resolve against. Two lines for one DID mean the name changed, and the timestamps say when — which is why no artifact ever had to freeze a copy.
    """

    name: Annotated[str, Field(description="The display name as of this event: the issuer's verified `name` claim.")]


class PrincipalsRolesRolesItem(WireModel, frozen=True, extra="forbid"):
    role: Annotated[str, Field(description="The role, as the token carries it.")]
    docs: Annotated[str, Field(description="What it grants, in prose.")]


class PrincipalsRoles(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/principals/roles.ml: the claims a token carries for the gateway to read its holder's roles and kind by, and each role.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    roles_claim: Annotated[str, Field(alias="rolesClaim", description="The claim whose value is a flat array of the account's roles.")]
    roles: Annotated[list[PrincipalsRolesRolesItem], Field(description="Each role the gateway reads.")]
    kind_claim: Annotated[str, Field(alias="kindClaim", description="The claim that says what kind of account the token's is.")]
    agent_kind: Annotated[
        str,
        Field(
            alias="agentKind",
            description="What the kind claim holds on an agent's account. A person's account carries any other value, or none.",
        ),
    ]


class Profile(WireModel, frozen=True, extra="forbid"):
    """
    What a principal is called, and since when: the profile its latest `principal:profiled` event gives.
    """

    name: Annotated[str, Field(description="The name its issuer last gave it.")]
    since: Annotated[str, Field(description="The timestamp of the event that gave it.")]


class ProfilesProjection(WireModel, frozen=True, extra="forbid"):
    """
    What the principals of a knowledge base are called: `profiles` of definitions/tables/archivist/derived.ml, the sum of the `principal:profiled` events. The Archivist writes it, and reads it to name the principals a reply mentions. Written as JSON indented by two spaces.
    """

    profiles: Annotated[
        dict[str, Profile],
        Field(
            description="Each principal's current profile, keyed by its DID, in the order of the DIDs' bytes, whatever order their streams were read in."
        ),
    ]


type ProgressKind = Annotated[
    Literal["log", "note", "ok", "warn", "fail", "banner", "section", "stamp", "command", "output"],
    Field(
        description="What the line is: narration (log, note), an outcome (ok, warn, fail), a heading (banner, section), a timestamp (stamp), a runtime command about to run (command), or text the operation printed (output)."
    ),
]


class Progress(WireModel, frozen=True, extra="forbid"):
    """
    One line of what an operation is doing, as the command line would tell a person, without colour. A secret value the launcher generated or read never appears in one.
    """

    request_id: Annotated[RequestId, Field(alias="requestId")]
    kind: ProgressKind
    text: Annotated[str, Field(description="The line.")]


class ProjectConfigProject(WireModel, frozen=True, extra="forbid"):
    """
    The knowledge base's name.
    """

    name: Annotated[str, Field(description="The knowledge base's name, which decides where its state is kept.")]
    version: Annotated[str | None, Field(description="A version the knowledge base's author gives it. Nothing changes it.")] = None


class ProjectConfigGit(WireModel, frozen=True, extra="forbid"):
    """
    How the knowledge base's changes reach git.
    """

    sync: Annotated[bool, Field(description="Whether changes to the working tree and the event log are staged in git as they are made.")]


class ProjectConfigSite(WireModel, frozen=True, extra="forbid"):
    """
    The knowledge base's identity.
    """

    domain: Annotated[
        str,
        Field(
            description="The knowledge base's permanent identity, in did:web's colon-path form (`owner.github.io:repo`): stamped into every event it records, so never a machine's address and never changed. Spelled as its DID spells it (definitions/schemas/components/schemas/kb_did.ml)."
        ),
    ]
    site_name: Annotated[str, Field(alias="siteName", description="The name people see for the knowledge base.")]


class ProjectConfig(WireModel, frozen=True, extra="forbid"):
    """
    A knowledge base's committed project file, `projectFile` of definitions/tables/archivist/layout.ml: its name, whether its changes are staged in git, and its permanent identity. A deployment's documents never restate any of it.
    """

    project: ProjectConfigProject
    git: ProjectConfigGit
    site: ProjectConfigSite


type ProtectedResourceMetadataBearerMethodsSupportedItem = Literal["header"]


class ProtectedResourceMetadata(WireModel, frozen=True, extra="forbid"):
    """
    OAuth 2.0 Protected Resource Metadata (RFC 9728): which authorization server this knowledge base trusts, served at /.well-known/oauth-protected-resource so a client — a desktop app, an MCP client — learns where to send a user to sign in without configuration. A 401 from any protected route points here in its WWW-Authenticate challenge.
    """

    resource: Annotated[
        str,
        Field(
            description="This knowledge base's resource identifier: its did:web identity resolved to an https URL (did:web:example.github.io:my-kb identifies https://example.github.io/my-kb). This is the exact value a token's aud claim must carry. It is an identifier, not an address — nothing dereferences it, and a knowledge base reached over http in local development still names itself by the https form, which is what makes the value stable across every host, port and proxy it is reached through."
        ),
    ]
    authorization_servers: Annotated[
        list[str], Field(description="Issuer identifiers whose tokens this resource accepts — the configured identity issuer.")
    ]
    bearer_methods_supported: Annotated[
        list[ProtectedResourceMetadataBearerMethodsSupportedItem],
        Field(description="How a bearer token reaches this resource: the Authorization header only."),
    ]
    resource_name: Annotated[str | None, Field(description="The knowledge base's name, for a client's sign-in prompt.")] = None


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class PutAnchoredTextRequest:
    """
    What uploading a resource's anchored text is handed: its bytes, a PageAnchoredText, and what the upload states of them. The transport states the rest of AnchoredTextFields, which is the same for every one: its `format` and its `rel`. AnchoredTextUpload is the multipart body the content transport sends of it.
    """

    file: ByteSource
    """The bytes, opened for each sending of the upload."""
    instrument: list[Instrument] | None = None
    """What this rendition was made with, each thing by its name, as the upload or command that gave its bytes states: their own word, which nothing checks. New bytes for a resource's display are a new rendition, so the display carries what they were made with, or nothing where nothing was stated. A rendition read from the graph, as a search's may be, does not carry it."""
    job_id: JobId | None = None
    """The job this text is made for: one that yields it, or the one that made the resource. Absent when it is added on its uploader's own account."""
    attempt: JobAttempt | None = None
    """The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without."""
    content_checksum: str
    """The checksum of the bytes this text was read from: the display's, or those of a content it had before, as when it was given new content while the text was read. The upload is refused where the display never had them."""
    replaces: str | None = None
    """The checksum of the anchored text this one takes the place of, which is the one read from the same bytes. Absent where there is none. The upload is refused where those bytes have another by now."""
    language: str | None = None
    """IETF BCP 47 language tag (e.g., en, es-ES)."""


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class PutRepresentationRequest:
    """
    What uploading one more file of a resource is handed: its bytes, and what the upload states of them. RepresentationUpload is the multipart body the content transport sends of it.
    """

    file: ByteSource
    """The bytes, opened for each sending of the upload."""
    format: str
    """Media type of the file (e.g. application/pdf, image/png): one the media-type registry has."""
    rel: AddedRepresentationRole
    storage_uri: str
    """Where the file goes in the working tree (file://...). No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone."""
    language: str | None = None
    """IETF BCP 47 language tag (e.g., en, es-ES)."""
    instrument: list[Instrument] | None = None
    """What this rendition was made with, each thing by its name, as the upload or command that gave its bytes states: their own word, which nothing checks. New bytes for a resource's display are a new rendition, so the display carries what they were made with, or nothing where nothing was stated. A rendition read from the graph, as a search's may be, does not carry it."""


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class PutBinaryRequest:
    """
    What uploading a resource is handed: its bytes, what the upload states of them, and, for a clone, its token. Each member is as a caller holds it; ResourceUpload is the multipart body the content transport sends of it.
    """

    name: str
    """What the resource is called, for people to read. Not empty, and at most 1024 code points."""
    file: ByteSource
    """The bytes of the resource's display, opened for each sending of the upload: the multipart body's `file` part each time."""
    format: str
    """Media type of the content (e.g. text/plain, text/markdown, image/png)"""
    storage_uri: str
    """Where the content lives (file://... for local). Required — the client names the location; the server does not derive one. No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone."""
    language: str | None = None
    """IETF BCP 47 language tag (e.g., en, es-ES)."""
    representations: list[PutRepresentationRequest] | None = None
    """Further files of the resource, beside the display: the multipart body's `representation` parts and its `representationFields`."""
    entity_types: list[str] | None = None
    source_annotation_id: AnnotationId | None = None
    source_resource_id: ResourceId | None = None
    generation_prompt: str | None = None
    """What whoever made the content was asked for, in the words they were asked in."""
    originated_from: ResourceOrigin | None = None
    instrument: list[Instrument] | None = None
    """What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."""
    job_id: JobId | None = None
    """The job this resource is made for. Absent when it is made on its uploader's own account."""
    attempt: JobAttempt | None = None
    """The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without."""
    is_draft: bool | None = None
    clone_token: str | None = None
    """A clone token from `yield:clone-token-requested`. With it, the resource is created as a clone of the token's source, inheriting its entity types; `language`, `entityTypes`, `originatedFrom`, `sourceAnnotationId`, `sourceResourceId` and `generationPrompt` are then not read. `instrument` is: it says what the clone was made with."""
    archive_original: bool | None = None


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class PutGivenTextRequest:
    """
    What uploading a text a model is given is handed: its bytes, and which text it is. GivenTextUpload is the multipart body the content transport sends of it.
    """

    made_as: GivenTextKind
    file: ByteSource
    """The text's bytes, opened for each sending of the upload."""


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class PutMessageRequest:
    """
    What uploading a turn with its message is handed beside the conversation's id and the turn's: the message's bytes, and what the upload states of them and of the turn. Each member is as a caller holds it; MessageUpload is the multipart body the content transport sends of it.
    """

    name: str
    """The message's name, as its resource has it. The first turn's is the conversation's title until the conversation is named."""
    file: ByteSource
    """The message's bytes, opened for each sending of the upload: the multipart body's `file` part each time."""
    format: str
    """Media type of the message (e.g. text/markdown)"""
    prior_turn_id: TurnId | None = None
    """The turn this one comes after. Absent for a turn that comes after none: the conversation's first, or a second beginning of it."""
    run_id: RunId | None = None
    """The run of a model that made the message. The turn ends it. Absent when no run did."""
    instrument: list[Instrument] | None = None
    """What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."""


class QuotedText(WireModel, frozen=True, extra="forbid"):
    """
    Words of a text, as a selection quotes them: the words themselves, and maybe the text just before and just after them, which tell apart the places they occur.
    """

    exact: Annotated[str, Field(description="The words quoted.")]
    prefix: Annotated[str | None, Field(description="The text just before them.")] = None
    suffix: Annotated[str | None, Field(description="The text just after them.")] = None


class ReconciledSpanUniqueMatch(WireModel, frozen=True, extra="forbid"):
    """
    The text has the words in exactly one place.
    """

    start: Annotated[int, Field(description="The offset the span starts at, in Unicode code points from the text's start.")]
    end: Annotated[int, Field(description="The offset just past the span, in Unicode code points from the text's start.")]
    exact: Annotated[str, Field(description="The words quoted.")]
    prefix: Annotated[str | None, Field(description="The text just before them.")] = None
    suffix: Annotated[str | None, Field(description="The text just after them.")] = None
    anchor_method: Annotated[Literal["unique-match"], Field(alias="anchorMethod")]


class ReconciledSpanContextRecovered(WireModel, frozen=True, extra="forbid"):
    """
    The text has the words in more than one place, and the span is the first that fits every hint the quote gave.
    """

    start: Annotated[int, Field(description="The offset the span starts at, in Unicode code points from the text's start.")]
    end: Annotated[int, Field(description="The offset just past the span, in Unicode code points from the text's start.")]
    exact: Annotated[str, Field(description="The words quoted.")]
    prefix: Annotated[str | None, Field(description="The text just before them.")] = None
    suffix: Annotated[str | None, Field(description="The text just after them.")] = None
    anchor_method: Annotated[Literal["context-recovered"], Field(alias="anchorMethod")]


class ReconciledSpanFirstOfMany(WireModel, frozen=True, extra="forbid"):
    """
    The text has the words in more than one place, and the span is the first, since the quote gave no hint or none fits.
    """

    start: Annotated[int, Field(description="The offset the span starts at, in Unicode code points from the text's start.")]
    end: Annotated[int, Field(description="The offset just past the span, in Unicode code points from the text's start.")]
    exact: Annotated[str, Field(description="The words quoted.")]
    prefix: Annotated[str | None, Field(description="The text just before them.")] = None
    suffix: Annotated[str | None, Field(description="The text just after them.")] = None
    anchor_method: Annotated[Literal["first-of-many"], Field(alias="anchorMethod")]


class ReconciledSpanFuzzyMatch(WireModel, frozen=True, extra="forbid"):
    """
    The text has the words nowhere, and a looser search found the span: `matchQuality` names which.
    """

    start: Annotated[int, Field(description="The offset the span starts at, in Unicode code points from the text's start.")]
    end: Annotated[int, Field(description="The offset just past the span, in Unicode code points from the text's start.")]
    exact: Annotated[str, Field(description="The words quoted.")]
    prefix: Annotated[str | None, Field(description="The text just before them.")] = None
    suffix: Annotated[str | None, Field(description="The text just after them.")] = None
    anchor_method: Annotated[Literal["fuzzy-match"], Field(alias="anchorMethod")]
    match_quality: Annotated[MatchQuality, Field(alias="matchQuality")]


type ReconciledSpan = Annotated[
    ReconciledSpanUniqueMatch | ReconciledSpanContextRecovered | ReconciledSpanFirstOfMany | ReconciledSpanFuzzyMatch,
    Field(
        description="Where a quoted selection was found in a text, and how it was found, told apart by `anchorMethod`, one of AnchorMethod's words: a fuzzy match also names its search, `matchQuality`, and no other states one.",
        discriminator="anchor_method",
    ),
]


class ReferencedByFilters(WireModel, frozen=True, extra="forbid"):
    """
    What a reading of what refers to a resource is told beside the resource: GatherReferencedByRequest's other members. definitions/tables/client/surface.ml's `gather.referencedBy` cases state what is sent for one left out.
    """

    motivation: Annotated[
        Motivation | None,
        Field(
            description="The one motivation the annotations answered have. A conversation has none, so where one is stated annotations alone are answered. Where none is, every annotation and every conversation that refers to the resource is."
        ),
    ] = None
    offset: Annotated[int | None, Field(description="How many of what refers to the resource are passed over before the page begins.")] = (
        None
    )
    limit: Annotated[int | None, Field(description="The most entries a page has.")] = None


class RepresentationAddedPayload(WireModel, frozen=True):
    """
    Payload for yield:representation-added domain event
    """

    representation: Representation
    job_id: Annotated[
        JobId | None,
        Field(
            alias="jobId",
            description="The job an anchored text was added for, as its upload cited it. Absent where it cited none, and for any other file.",
        ),
    ] = None


class RepresentationFields(WireModel, frozen=True):
    """
    What an upload states of a file it adds to a resource beside its display.
    """

    format: Annotated[str, Field(description="Media type of the file (e.g. application/pdf, image/png): one the media-type registry has.")]
    rel: AddedRepresentationRole
    storage_uri: Annotated[
        str,
        Field(
            alias="storageUri",
            description="Where the file goes in the working tree (file://...). No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone.",
        ),
    ]
    language: Annotated[str | None, Field(description="IETF BCP 47 language tag (e.g., en, es-ES).")] = None
    instrument: Annotated[
        str | None,
        Field(
            description="What this file was made with, when the uploader says: a JSON-stringified array of Instrument, never empty. The knowledge base records it on the event that adds the file, as the uploader's own word, and the representation shows it. The display, and each other file, says its own."
        ),
    ] = None


type RepresentationNotAcceptableCode = Annotated[
    Literal["not-yet", "no-such-type"], Field(description="A machine-readable class, when the route defines one.")
]


class RepresentationNotAcceptable(WireModel, frozen=True):
    """
    The 406 of a read of a resource's bytes: an ErrorResponse whose `code` says why none of the resource's representations is of a media type the read's `Accept` allows, and so whether to come back.

    `not-yet` — an anchored text would do, the resource's display is of a type whose text is derived by reading it, and nobody has added a text read from its present bytes. The same read is answered once somebody has.

    `no-such-type` — the resource has nothing the read allows, and no text to wait for.
    """

    error: Annotated[str, Field(description="What went wrong, in a sentence.")]
    code: RepresentationNotAcceptableCode
    hint: Annotated[str | None, Field(description="What the caller can do about it, when there is something to say.")] = None
    details: JsonValue | None = None


type RepresentationNotFoundCode = Annotated[
    Literal["resource", "representation"], Field(description="A machine-readable class, when the route defines one.")
]


class RepresentationNotFound(WireModel, frozen=True):
    """
    The 404 of a read of a resource's bytes: an ErrorResponse whose `code` says which half of the lookup failed — `resource` when the record holds no such resource, `representation` when it holds the resource but not its bytes, or no representation with the checksum asked for. Each reader answers the two differently.
    """

    error: Annotated[str, Field(description="What went wrong, in a sentence.")]
    code: RepresentationNotFoundCode
    hint: Annotated[str | None, Field(description="What the caller can do about it, when there is something to say.")] = None
    details: JsonValue | None = None


class RepresentationRemovedPayload(WireModel, frozen=True):
    """
    Payload for yield:representation-removed domain event
    """

    checksum: Annotated[str, Field(description="Checksum of the representation to remove")]


class RepresentationUpload(RepresentationFields, frozen=True):
    """
    The multipart upload that adds a representation to a resource: the file, and its RepresentationFields. A client sends it to the gateway's `POST /resources/{id}/representations`; the gateway forwards it untouched to the Archivist's, which stores the bytes and records the representation.
    """

    file: Annotated[Binary, Field(description="The bytes, as the part carries them.")]


type RequestFailureCode = Annotated[
    BusRequestErrorCode | TransportErrorCode,
    Field(
        description="Why a request of a client failed: a live query, a cache's load, or a read asked afresh. A request over the bus fails with a code of `busRequest`; one its transport could not carry, or one over HTTP, with a code of `transport`. Each SDK's errors of those two vocabularies carry it, as each states them."
    ),
]


class ResourceAnnotations(WireModel, frozen=True, extra="forbid"):
    """
    The annotations on one resource, as its materialized view holds them.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    annotations: Annotated[
        list[Annotation],
        Field(
            description="Each annotation as the `mark:added` event that recorded it carried it, with the body changes recorded since applied. In the order they were first recorded."
        ),
    ]
    version: Annotated[int, Field(description="How many of the resource's events the view has applied.")]
    updated_at: Annotated[
        str, Field(alias="updatedAt", description="The timestamp of the last event applied; the empty string before any.")
    ]


class ResourceArchivedPayload(WireModel, frozen=True):
    """
    Payload for mark:archived domain event
    """

    reason: str | None = None


class ResourceClonedPayload(WireModel, frozen=True):
    """
    Payload for yield:cloned domain event
    """

    name: str
    format: ContentFormat
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    content_byte_size: Annotated[int | None, Field(alias="contentByteSize")] = None
    storage_uri: Annotated[
        str | None,
        Field(
            alias="storageUri",
            description="Where the clone's bytes are, on the resource's display Representation — the same single home `yield:created` writes to.",
        ),
    ] = None
    parent_resource_id: Annotated[ResourceId, Field(alias="parentResourceId")]
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    language: str | None = None
    generator: Annotated[
        Agent,
        Field(
            description="Who made the clone: its verified emitter, a person or software alike. Set by the knowledge base at write time, never sent by the emitter."
        ),
    ]
    creator: Annotated[
        Agent,
        Field(
            description="Who asked for the clone. A clone fulfils no job, so this is its emitter, as `generator` is. Set by the knowledge base at write time, never sent by the emitter."
        ),
    ]
    was_attributed_to: Annotated[
        OneOrMoreAgents,
        Field(
            alias="wasAttributedTo",
            description="PROV-O wasAttributedTo, derived at write time: the cloner alone. The value the resource view carries.",
        ),
    ]


class ResourceCreatedPayloadGeneratedFrom(WireModel, frozen=True):
    """
    What this resource was generated from: the resource, and the annotation on it when the generation was for one. The resource's descriptor names the resource as `wasDerivedFrom`.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    annotation_id: Annotated[AnnotationId | None, Field(alias="annotationId")] = None


class ResourceCreatedPayload(WireModel, frozen=True):
    """
    Payload for yield:created domain event
    """

    name: str
    format: ContentFormat
    content_checksum: Annotated[str, Field(alias="contentChecksum", description="SHA-256 of content")]
    content_byte_size: Annotated[int | None, Field(alias="contentByteSize")] = None
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    storage_uri: Annotated[
        str | None,
        Field(
            alias="storageUri",
            description="The creating instruction's URI, recorded on the event. Append-only, so this value never changes — the LOCATION the projection serves is maintained across moves and lives on the resource's display, relocated by yield:moved. Optional: a resource may have no bytes. Working-tree URI, only file:// is supported (e.g. file://docs/overview.md).",
        ),
    ] = None
    language: str | None = None
    is_draft: Annotated[bool | None, Field(alias="isDraft")] = None
    job_id: Annotated[
        JobId | None,
        Field(
            alias="jobId",
            description="The job this resource was made in fulfilment of, when its create cited one. A write that cites the same job on this resource, by the one who made it, is attributed to that job's requester: the `creator` here.",
        ),
    ] = None
    generated_from: Annotated[ResourceCreatedPayloadGeneratedFrom | None, Field(alias="generatedFrom")] = None
    generation_prompt: Annotated[str | None, Field(alias="generationPrompt")] = None
    originated_from: Annotated[
        ResourceOrigin | None,
        Field(
            alias="originatedFrom",
            description="The address this resource came from and how it was learned, as the create stated them. The resource's descriptor carries the same. Absent when the create stated none.",
        ),
    ] = None
    made_as: Annotated[
        MadeAs | None,
        Field(
            alias="madeAs",
            description="What this resource was made as, when it was made for a conversation. The Archivist's own word, of an upload that only it may make one by: no other command or upload carries it. Absent for any other resource.",
        ),
    ] = None
    generator: Annotated[
        Agent,
        Field(
            description="Who made this resource: the verified emitter of the create, a person or software alike. Set by the knowledge base at write time, never sent by the emitter."
        ),
    ]
    creator: Annotated[
        Agent,
        Field(
            description="Who requested this resource — derived by the knowledge base at write time, never sent by the emitter. For a resource created in fulfilment of a job, the requester recorded on that job's job:assigned; otherwise the emitter itself."
        ),
    ]
    was_attributed_to: Annotated[
        OneOrMoreAgents,
        Field(
            alias="wasAttributedTo",
            description="PROV-O wasAttributedTo, derived at write time from `creator` and the executor: both parties when they differ, one when they are the same. The value the resource view carries; readers do not re-derive it.",
        ),
    ]


class ResourceErrorEvent(WireModel, frozen=True):
    """
    A client-local notice that a command on a resource failed, for a UI to show: the payload of `mark:create-error`, `mark:delete-error` and `bind:body-error`. Emitted by the caller that awaited the command, which knows whose command failed on which resource. The `*-failed` wire replies are correlation plumbing and are not for this.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="The resource the command addressed.")]
    message: Annotated[str, Field(description="Human-readable error message.")]


class ResourceMovedPayload(WireModel, frozen=True):
    """
    Payload for yield:moved domain event
    """

    from_uri: Annotated[str, Field(alias="fromUri", description="Previous file:// URI: the `storageUri` of the representation that moved.")]
    to_uri: Annotated[str, Field(alias="toUri", description="New file:// URI")]


class ResourceRepresentation(WireModel, frozen=True, extra="forbid"):
    """
    A resource's bytes as the content transport answers them, whole, with the media type it answered with.
    """

    data: Annotated[Binary, Field(description="The bytes, whole.")]
    content_type: Annotated[str, Field(alias="contentType", description="The media type the content transport answered with.")]


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class ResourceRepresentationStream:
    """
    A resource's bytes as the content transport answers them, read as they arrive, with the media type it answered with.
    """

    stream: ByteStream
    """The bytes, in order, as they arrive: read once."""
    content_type: str
    """The media type the content transport answered with."""


class ResourceSearchFilters(WireModel, frozen=True, extra="forbid"):
    """
    What a text search for resources is told beside its text: MatchResourcesRequest's other members. definitions/tables/client/surface.ml's `match.resources` cases state what is sent for one left out.
    """

    archived: bool | None = None
    entity_type: Annotated[str | None, Field(alias="entityType")] = None
    offset: Annotated[
        int | None, Field(description="How many of the resources the search finds are passed over before the page begins.")
    ] = None
    limit: Annotated[int | None, Field(description="The most resources a page has.")] = None


class ResourceUnarchivedPayload(WireModel, frozen=True):
    """
    Payload for mark:unarchived domain event (empty payload)
    """


class ResourceUpdatedPayload(WireModel, frozen=True):
    """
    Payload for yield:updated domain event
    """

    content_checksum: Annotated[str, Field(alias="contentChecksum", description="SHA-256 of new content")]
    content_byte_size: Annotated[int | None, Field(alias="contentByteSize")] = None


class ResourceUpload(WireModel, frozen=True):
    """
    The multipart upload that creates a resource. A client sends it to the gateway's `POST /resources`; the gateway forwards it untouched to the Archivist's `POST /resources`, which stores the bytes and records the resource. One body, two hops. Who made the resource and who asked for it are never sent: the knowledge base derives `generator`, `creator` and `wasAttributedTo` from the verified uploader and the cited job.
    """

    name: Annotated[str, Field(description="What the resource is called, for people to read. Not empty, and at most 1024 code points.")]
    file: Annotated[Binary, Field(description="The bytes, as the part carries them: the resource's display.")]
    representation: Annotated[
        list[Binary] | None,
        Field(
            description="Further files of the resource, a part each: its representations beside the display. Each is stored and recorded as `POST /resources/{id}/representations` does."
        ),
    ] = None
    representation_fields: Annotated[
        str | None,
        Field(
            alias="representationFields",
            description="What the `representation` parts are: a JSON-stringified array of RepresentationFields, one for each part, in the parts' order. Absent when there is none.",
        ),
    ] = None
    format: Annotated[str, Field(description="Media type of the content (e.g. text/plain, text/markdown, image/png)")]
    storage_uri: Annotated[
        str,
        Field(
            alias="storageUri",
            description="Where the content lives (file://... for local). Required — the client names the location; the server does not derive one. No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone.",
        ),
    ]
    language: Annotated[str | None, Field(description="IETF BCP 47 language tag (e.g., en, es-ES).")] = None
    entity_types: Annotated[str | None, Field(alias="entityTypes", description="JSON-stringified array of entity type names")] = None
    source_annotation_id: Annotated[
        AnnotationId | None,
        Field(
            alias="sourceAnnotationId",
            description="The annotation the content was made for, when it was made for one. Nested into generatedFrom.annotationId on the persisted event.",
        ),
    ] = None
    source_resource_id: Annotated[
        ResourceId | None,
        Field(
            alias="sourceResourceId",
            description="The resource the content was made from, which that annotation is on. Nested into generatedFrom.resourceId on the persisted event.",
        ),
    ] = None
    generation_prompt: Annotated[
        str | None,
        Field(alias="generationPrompt", description="What whoever made the content was asked for, in the words they were asked in."),
    ] = None
    originated_from: Annotated[
        str | None,
        Field(
            alias="originatedFrom",
            description="The address the content came from and how it was learned: a JSON-stringified ResourceOrigin. Absent when the uploader knows none.",
        ),
    ] = None
    instrument: Annotated[
        str | None,
        Field(
            description="What the content was made with, when the uploader says: a JSON-stringified array of Instrument, never empty. The knowledge base records it on the event that creates the resource, as the uploader's own word. Each file of `representation` states its own in `representationFields`."
        ),
    ] = None
    job_id: Annotated[
        JobId | None,
        Field(
            alias="jobId",
            description="The job this resource is made for, of which it is the one resource. The knowledge base takes it from the job's holder alone, and records whoever the job is for as who asked for it. Absent when the uploader makes it on their own account.",
        ),
    ] = None
    attempt: Annotated[
        str | None,
        Field(
            description="The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without. In decimal digits."
        ),
    ] = None
    is_draft: Annotated[str | None, Field(alias="isDraft", description="'true' or 'false' — whether the resource is a draft")] = None
    clone_token: Annotated[
        str | None,
        Field(
            alias="cloneToken",
            description="A clone token from `yield:clone-token-requested`. With it, the resource is created as a clone of the token's source, inheriting its entity types; `language`, `entityTypes`, `originatedFrom`, `sourceAnnotationId`, `sourceResourceId` and `generationPrompt` are then not read. `instrument` is: it says what the clone was made with.",
        ),
    ] = None
    archive_original: Annotated[
        str | None, Field(alias="archiveOriginal", description="With `cloneToken`: 'true' archives the source once the clone exists.")
    ] = None


class ResourceView(WireModel, frozen=True, extra="forbid"):
    """
    A resource's materialized view: `view` of definitions/tables/archivist/derived.ml, which the Archivist writes and every reader of that file reads. It is what the resource's events add up to, and is rebuilt from the event log whenever it is missing. Written as JSON indented by two spaces, by writing a sibling temporary file and renaming it onto the path, so a reader sees a whole document or none.
    """

    resource: ResourceDescriptor
    annotations: ResourceAnnotations
    last_sequence: Annotated[
        int,
        Field(
            alias="lastSequence",
            description="The sequence number of the last event applied. A graph read that follows a write waits for the graph projection to reach it.",
        ),
    ]


class RetryBudget(WireModel, frozen=True, extra="forbid"):
    """
    A retry budget: how many `attempts` are allowed, with a backoff that starts at `initialDelayMs` and doubles to `maxDelayMs`.
    """

    attempts: Annotated[int, Field(description="How many attempts the budget allows.")]
    initial_delay_ms: Annotated[int, Field(alias="initialDelayMs", description="The delay before the second attempt, in milliseconds.")]
    max_delay_ms: Annotated[int, Field(alias="maxDelayMs", description="The longest delay between attempts, in milliseconds.")]


class RetryRulesBoot(WireModel, frozen=True, extra="forbid"):
    """
    A boot pass or a bus request, asked about a response's status.
    """

    statuses: Annotated[list[HttpStatus], Field(description="The statuses the rule retries, in ascending order.")]


class RetryRulesJob(WireModel, frozen=True, extra="forbid"):
    """
    A job's retry budget, asked about a response's status.
    """

    statuses: Annotated[list[HttpStatus], Field(description="The statuses the rule retries, in ascending order.")]
    status_from: Annotated[
        HttpStatus,
        Field(alias="statusFrom", description="Every status at or above this one is retried too. It is above every status of `statuses`."),
    ]


class RetryRulesTransport(WireModel, frozen=True, extra="forbid"):
    """
    An HTTP client's request, asked about a response's status, the request's method, and whether it carries an `Idempotency-Key`. It is retried at one of `statuses` when it carries a key or its method is one of `idempotentMethods`, and at no other status.
    """

    statuses: Annotated[list[HttpStatus], Field(description="The statuses the rule retries, in ascending order.")]
    idempotent_methods: Annotated[
        list[str],
        Field(
            alias="idempotentMethods",
            description="The methods a repeat of which cannot cause a second effect (RFC 9110 § 9.2.2), in capitals. A request's method is read in any case.",
        ),
    ]


class RetryRulesRefresh(WireModel, frozen=True, extra="forbid"):
    """
    Exchanging a refresh token at its issuer, asked about the issuer's answer.
    """

    statuses: Annotated[list[HttpStatus], Field(description="The statuses the rule retries, in ascending order.")]
    status_from: Annotated[
        HttpStatus,
        Field(alias="statusFrom", description="Every status at or above this one is retried too. It is above every status of `statuses`."),
    ]
    no_response: Annotated[
        bool, Field(alias="noResponse", description="Whether the exchange is retried when the issuer gave no answer at all.")
    ]


class RetryRulesFollow(WireModel, frozen=True, extra="forbid"):
    """
    A request its sender sends again itself, asked about the code it failed with: a job's follower's ask for the job's status (`job:status-requested`, contract/JOBS.md § Following a job), and a held job's commit (`mark:commit`, contract/WORKER-CONTRACT.md § Committing annotations).
    """

    codes: Annotated[
        list[RequestFailureCode],
        Field(
            description="The codes such a request is sent again at, in the order definitions/tables/errors/codes.ml states them, its vocabularies in order. Any other ends the follower with that code. A commit is also sent again, once, after `error` (contract/WORKER-CONTRACT.md A5)."
        ),
    ]


class RetryRules(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/retry/rules.ml: what each of the five retry rules retries, as sets. definitions/tables/retry/cases.ml's rows are examples of them.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    boot: RetryRulesBoot
    job: RetryRulesJob
    transport: RetryRulesTransport
    refresh: RetryRulesRefresh
    follow: RetryRulesFollow


type Root = Annotated[
    LocalRoot | CodespaceRoot,
    Field(
        description="One knowledge base this machine knows: a local clone that is registered or has a stack recorded here, or a codespace stack recorded here. Registration, the directory, the stack and the forward are separate facts, each stated as it is. Told apart by `placement`, a KbPlacement: a local root names its clone's path, and a codespace root its repository and codespace.",
        discriminator="placement",
    ),
]


class RootsForgetParams(WireModel, frozen=True, extra="forbid"):
    """
    roots.forget's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    root: Annotated[
        str, Field(description="The registered root to forget: its path, or its basename when only one registered root has it.")
    ]


class RootsForgetResult(WireModel, frozen=True, extra="forbid"):
    """
    A forgotten registry row. Only the row is removed: no file of the clone, and none of its persistent stack state.
    """

    path: Annotated[str, Field(description="The forgotten root's path.")]
    directory_missing: Annotated[bool, Field(alias="directoryMissing", description="Whether its directory was already gone.")]
    persistent_state: Annotated[
        str | None,
        Field(
            alias="persistentState",
            description="The key whose persistent stack state remains, when some does and no surviving root shares its DID: xynolog clean --root <key> removes it.",
        ),
    ] = None


type RootsInitParamsInference = Annotated[
    Literal["anthropic", "ollama"], Field(description="Inference provider for the generated local stack documents.")
]


class RootsInitParams(WireModel, frozen=True, extra="forbid"):
    """
    roots.init's params: the local directory, permanent identity, and optional configuration inputs xynolog init takes.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion")]
    path: Annotated[str, Field(description="Existing local directory in which to create the knowledge base.")]
    domain: Annotated[
        str,
        Field(
            description="The permanent did:web domain, in colon-path form, such as owner.github.io:repo, spelled as its DID spells it (definitions/schemas/components/schemas/kb_did.ml)."
        ),
    ]
    name: Annotated[str | None, Field(description="Project name. Absent: the directory basename.")] = None
    site_name: Annotated[str | None, Field(alias="siteName", description="Human-readable site name. Absent: the project name.")] = None
    inference: RootsInitParamsInference | None = None
    model: Annotated[str | None, Field(description="The primary model bound to roles and jobs.")] = None
    model_light: Annotated[str | None, Field(alias="modelLight", description="A light model example emitted in the generated config.")] = (
        None
    )
    embedding: Annotated[str | None, Field(description="Ollama embedding model name, without the ollama: prefix.")] = None
    config_name: Annotated[str | None, Field(alias="configName", description="Inference document name. Absent: the provider name.")] = None
    anthropic_endpoint: Annotated[str | None, Field(alias="anthropicEndpoint", description="Anthropic API base URL.")] = None
    ollama_base: Annotated[str | None, Field(alias="ollamaBase", description="Local Ollama API base URL.")] = None
    ollama_registry: Annotated[str | None, Field(alias="ollamaRegistry", description="Ollama registry base URL.")] = None


class RootsInitResult(WireModel, frozen=True, extra="forbid"):
    """
    The local directory where xynolog init created and registered the knowledge base.
    """

    path: str


class RootsListParams(WireModel, frozen=True, extra="forbid"):
    """
    roots.list's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]


class RootsListResult(WireModel, frozen=True, extra="forbid"):
    """
    Every knowledge base this machine knows, as xynolog roots lists them: the local roots first, then the codespace stacks.
    """

    roots: Annotated[list[Root], Field(description="Each root.")]
    warnings: Annotated[
        list[str] | None,
        Field(description="What xynolog roots warns of without failing: an invalid XYNOLOG_ROOT, a clone whose project file is refused."),
    ] = None


class RunEndedPayload(WireModel, frozen=True):
    """
    Payload for conversation:run-ended domain event: a run ended without an answer.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    run_id: Annotated[RunId, Field(alias="runId")]
    outcome: RunEnd
    reason: Annotated[
        str | None, Field(description="Why, in words: a failure's message, or what cut the run off. Absent when there is nothing to say.")
    ] = None


RunInstance = NewType("RunInstance", str)
"""
A run's instance, by the name its caller gave it: unique among the target's instances that run on this machine. A second dispatcher beside the first is another instance. The launcher names the instance's container from the target's key and this name.
"""

type RunService = Annotated[
    Literal["archivist", "dispatcher", "gateway", "librarian", "smelter", "weaver", "worker"],
    Field(
        description="One of a knowledge base's own services, which service.run runs: the seven Xynolog services, as definitions/tables/service_telemetry/telemetry.ml names them. The compiler holds the two lists to each other."
    ),
]


class RunStartedPayload(WireModel, frozen=True):
    """
    Payload for conversation:run-started domain event: a model was given a conversation to answer. With the texts it was given, the turns from the oldest it was shown to the one it answers, and the calls and results of their runs, what it read can be put together again.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    run_id: Annotated[RunId, Field(alias="runId")]
    answers_turn_id: Annotated[TurnId, Field(alias="answersTurnId", description="The turn the run answers.")]
    given: Annotated[
        list[ResourceAtChecksum],
        Field(
            description="Each text the model was given beside the conversation, its instructions and its tool definitions, in the order it was given them. Empty when it was given none."
        ),
    ]
    shown_from_turn_id: Annotated[
        TurnId,
        Field(
            alias="shownFromTurnId",
            description="The oldest turn whose message the model was shown: a turn on the way back from the one it answers, or that one.",
        ),
    ]
    calls_shown_from_turn_id: Annotated[
        TurnId | None,
        Field(
            alias="callsShownFromTurnId",
            description="The oldest turn from which on the model was also shown the tool calls and results of the runs that made the messages it was shown. Absent when it was shown none.",
        ),
    ] = None


class RuntimeStartParams(WireModel, frozen=True, extra="forbid"):
    """
    runtime.start's params: what xynolog runtime start takes.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    runtime: Annotated[Runtime, Field(description="The container runtime to start.")]


class RuntimeStartResult(WireModel, frozen=True, extra="forbid"):
    """
    runtime.start's result: the runtime, which answers. A runtime that answered already is answered at once.
    """

    runtime: Runtime


type RuntimeVerdict = Annotated[
    Literal["answers", "refuses", "no-verdict"],
    Field(
        description="Whether a container runtime answers the launcher's check of it: answers: the check succeeded. refuses: the check ran and failed: the runtime's service or daemon is not running. no-verdict: the check did not end within its bound, or could not be run, as for a runtime this machine does not have."
    ),
]


class RuntimeState(WireModel, frozen=True, extra="forbid"):
    """
    One container runtime the launcher drives: whether this machine has it, and whether it answers.
    """

    name: Runtime
    found: Annotated[bool, Field(description="Whether it is on the launcher's PATH.")]
    verdict: RuntimeVerdict


class RuntimesStatusParams(WireModel, frozen=True, extra="forbid"):
    """
    runtimes.status's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]


class RuntimesStatusResult(WireModel, frozen=True, extra="forbid"):
    """
    The container runtimes the launcher drives, whether each answers, and which one a start that names none would use.
    """

    runtimes: Annotated[
        list[RuntimeState],
        Field(
            description="Each container runtime it drives, in the order it prefers them: whether this machine has it, and whether it answers."
        ),
    ]
    preference: Annotated[
        Runtime | None, Field(description="The machine's saved choice: xynolog settings runtime. Absent when none is saved.")
    ] = None
    chosen: Annotated[
        Runtime | None,
        Field(
            description="The runtime a start that names none uses for a knowledge base whose record names none, and for a service several knowledge bases share when no knowledge base's start starts it: the preference, else the first of runtimes this machine has. Absent when there is none."
        ),
    ] = None


type ScopedChannelName = Annotated[
    Literal[
        "yield:representation-added",
        "yield:representation-removed",
        "mark:added",
        "mark:removed",
        "mark:body-updated",
        "mark:entity-tag-added",
        "mark:entity-tag-removed",
        "mark:archived",
        "mark:unarchived",
        "job:assigned",
        "job:cancel-accepted",
        "job:released",
        "job:completed",
        "job:failed",
        "job:cancelled",
    ],
    Field(
        description="A channel a resource's scope carries, by its name: each of definitions/tables/bus/registry.ml's channels that its `audience.scoped` lists, in the registry's order. One is read for a resource."
    ),
]

type SdkTelemetryTelemetrySpansItemTransport = Annotated[
    Literal["bus", "content"],
    Field(description="The transport the row comes from: `bus`, the stream and emits; `content`, uploads and reads."),
]

type ServiceTelemetryTelemetrySpansItemKind = Annotated[
    Literal["client", "consumer", "internal", "producer", "server"], Field(description="The span's kind, in OTLP's words.")
]

type SdkTelemetryTelemetrySpansItemAttributesItemValuesItem = str | bool


class SdkTelemetryTelemetrySpansItemAttributesItem(WireModel, frozen=True, extra="forbid"):
    """
    An attribute a row carries.
    """

    key: Annotated[str, Field(description="The attribute's key.")]
    only: Annotated[
        str | None, Field(description="When alone the attribute is carried: a row's attribute without it is carried every time.")
    ] = None
    values: Annotated[
        list[SdkTelemetryTelemetrySpansItemAttributesItemValuesItem] | None,
        Field(description="The only values it carries, each of the type it is carried as: a string or a boolean."),
    ] = None


class SdkTelemetryTelemetrySpansItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The row's name; `{channel}` in it is the bus channel, and `{jobType}` the job's type.")]
    transport: SdkTelemetryTelemetrySpansItemTransport
    kind: ServiceTelemetryTelemetrySpansItemKind
    meaning: Annotated[str, Field(description="What the row says.")]
    attributes: Annotated[list[SdkTelemetryTelemetrySpansItemAttributesItem], Field(description="The attributes the span carries.")]


type ServiceTelemetryTelemetryMetricsItemInstrument = Annotated[
    Literal["counter", "up-down counter", "gauge", "histogram"], Field(description="The metric's instrument.")
]

type SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem = str | bool


class SdkTelemetryTelemetryMetricsItemAttributesItem(WireModel, frozen=True, extra="forbid"):
    """
    An attribute a row carries.
    """

    key: Annotated[str, Field(description="The attribute's key.")]
    only: Annotated[
        str | None, Field(description="When alone the attribute is carried: a row's attribute without it is carried every time.")
    ] = None
    values: Annotated[
        list[SdkTelemetryTelemetryMetricsItemAttributesItemValuesItem] | None,
        Field(description="The only values it carries, each of the type it is carried as: a string or a boolean."),
    ] = None


class SdkTelemetryTelemetryMetricsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The row's name; `{channel}` in it is the bus channel, and `{jobType}` the job's type.")]
    transport: Annotated[
        SdkTelemetryTelemetrySpansItemTransport,
        Field(description="The transport the row comes from: `bus`, the stream and emits; `content`, uploads and reads."),
    ]
    instrument: ServiceTelemetryTelemetryMetricsItemInstrument
    meaning: Annotated[str, Field(description="What the row says.")]
    attributes: Annotated[list[SdkTelemetryTelemetryMetricsItemAttributesItem], Field(description="The attributes the span carries.")]


class SdkTelemetryTelemetry(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/sdk_telemetry/telemetry.ml: the telemetry a Xynolog SDK's transports export over OTLP: its spans and metrics, the transport each comes from, and the attributes each carries.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    spans: list[SdkTelemetryTelemetrySpansItem]
    metrics: list[SdkTelemetryTelemetryMetricsItem]


class SearchState[R](WireModel, frozen=True, extra="forbid"):
    """
    A search pipeline's state: the results of the last query answered, and whether a query is still on its way. What a result is, R, is the search's source's.
    """

    results: Annotated[list[R], Field(description="The last answered query's results, as its source gives them.")]
    is_searching: Annotated[bool, Field(alias="isSearching", description="Whether a query is on its way.")]


type ServiceTelemetryTelemetrySpansItemServicesItem = Annotated[
    Literal["archivist", "dispatcher", "gateway", "librarian", "smelter", "weaver", "worker"],
    Field(description="A Xynolog service, by its name."),
]


class ServiceEnvironmentBootRefusalsRefusalsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    refusal: Annotated[
        str, Field(description="Its text. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies.")
    ]


class ServiceEnvironmentBootRefusals(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/service_environment/boot_refusals.ml: what a service writes when it refuses to start on its configuration document or its environment.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    services: Annotated[list[ServiceTelemetryTelemetrySpansItemServicesItem], Field(description="The services that refuse to start so.")]
    line: Annotated[
        str, Field(description="The one line the service writes to stderr, its refusal in place of `{refusal}`, before it exits.")
    ]
    exit_code: Annotated[int, Field(alias="exitCode", description="The status it exits with.")]
    refusals: Annotated[list[ServiceEnvironmentBootRefusalsRefusalsItem], Field(description="Each refusal.")]


type ServiceEnvironmentVariablesVariablesItemReadBy = Annotated[
    Literal["service", "opentelemetry"], Field(description="What reads it: the service's own code, or the OpenTelemetry SDK.")
]

type ServiceEnvironmentVariablesVariablesItemProvidedBy = Annotated[
    Literal["launcher", "image", "operator"], Field(description="What sets it where the launcher runs the service.")
]


class ServiceEnvironmentVariablesVariablesItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The variable's name.")]
    services: Annotated[list[ServiceTelemetryTelemetrySpansItemServicesItem], Field(description="The services that read it.")]
    read_by: Annotated[ServiceEnvironmentVariablesVariablesItemReadBy, Field(alias="readBy")]
    sdk: Annotated[bool, Field(description="Whether every Xynolog SDK reads it, in every process it runs in.")]
    provided_by: Annotated[ServiceEnvironmentVariablesVariablesItemProvidedBy, Field(alias="providedBy")]
    required: Annotated[bool, Field(description="Whether the service refuses to start without it.")]
    effect: Annotated[str, Field(description="What it does.")]


class ServiceEnvironmentVariables(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/service_environment/variables.ml: every environment variable a Xynolog service reads, beside its configuration document.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    variables: list[ServiceEnvironmentVariablesVariablesItem]


class ServiceHostParams(WireModel, frozen=True, extra="forbid"):
    """
    service.host's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    runtime: Annotated[
        Runtime | None,
        Field(description="The container runtime to ask, as --runtime names it. Absent: the machine's (runtimes.status's chosen)."),
    ] = None


class ServiceHostResult(WireModel, frozen=True, extra="forbid"):
    """
    Where this machine and a run's instance meet, under a runtime: the address the launcher publishes an instance's ports on, and the address the instance reaches this machine's listeners at. A caller writes it into a document before the run.
    """

    runtime: Runtime
    address: Annotated[
        str, Field(description="The host address: an IP address or a host name, as the launcher's own stack dials it under this runtime.")
    ]


class ServiceOutput(WireModel, frozen=True, extra="forbid"):
    """
    notifications/serviceOutput: one line a run's instance wrote, from its start, every line, in the order of its stream, as the instance wrote it. The launcher gives an instance none of its own secrets (R2), and keeps no copy.
    """

    request_id: Annotated[RequestId, Field(alias="requestId")]
    instance: RunInstance
    stream: OutputStream
    line: Annotated[str, Field(description="The line, without its newline.")]


class ServiceRunParams(WireModel, frozen=True, extra="forbid"):
    """
    service.run's params: one instance of one of a knowledge base's own services, run once from the image the target's stack documents name, unsupervised, on the caller's document, arguments and environment. contract/LAUNCHER-CONTROL.md, R1-R8.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: Annotated[
        LocalTarget,
        Field(
            description="The knowledge base whose stack documents name the service's image, and whose stack the instance belongs to: stack.stop of it removes the instance too."
        ),
    ]
    runtime: Annotated[
        Runtime | None,
        Field(
            description="The container runtime to ask, as --runtime names it. Absent: the one the stack's record names, else the first installed one."
        ),
    ] = None
    service: Annotated[RunService, Field(description="The service whose image runs.")]
    instance: RunInstance
    document: Annotated[
        str | None,
        Field(
            description="The configuration document's text, written as it is, at the path the image's own arguments name: it need not be JSON. Absent: no file is at that path."
        ),
    ] = None
    args: Annotated[
        list[str] | None,
        Field(
            description="The arguments the image's program is given in place of the image's own (--config and the document's path). Absent: the image's own."
        ),
    ] = None
    environment: Annotated[
        dict[str, str],
        Field(
            description="Every variable the instance is given beside the image's own, by name: nothing of the launcher's is added (R2). Empty: none."
        ),
    ]
    mounts: Annotated[
        list[str],
        Field(
            description="Directories of this machine, each mounted read-write at its own path, so that a path the document names is the same inside the instance and out (R4). Empty: none."
        ),
    ]
    path_first: Annotated[
        list[str],
        Field(
            alias="pathFirst",
            description="Directories put before the image's PATH, in order, each mounted at its own path. Empty: the image's PATH as it is.",
        ),
    ]
    ports: Annotated[
        list[int],
        Field(description="The ports the instance listens on, each published at the same number on the host address (R3). Empty: none."),
    ]


class ServiceRunResult(WireModel, frozen=True, extra="forbid"):
    """
    A run that ended: its instance exited. Sent once the instance's container has exited, after all of its output.
    """

    instance: RunInstance
    exit_code: Annotated[
        int,
        Field(
            alias="exitCode",
            description="The instance's exit status: the service's own, since nothing supervises it (R1). An instance a signal ended exits with 128 and the signal's number: 143 for SIGTERM, 137 for SIGKILL.",
        ),
    ]
    ran_ms: Annotated[int, Field(alias="ranMs", description="Milliseconds from its container's start to its exit.")]


type ServiceSignalParamsSignal = Annotated[
    Literal["term", "kill"],
    Field(
        description="term: SIGTERM, and SIGKILL 30 seconds later if it has not exited. kill: SIGKILL, so nothing it would settle on the way out is settled."
    ),
]


class ServiceSignalParams(WireModel, frozen=True, extra="forbid"):
    """
    service.signal's params: a signal for a run's instance.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: Annotated[
        LocalTarget,
        Field(
            description="The knowledge base whose stack documents name the service's image, and whose stack the instance belongs to: stack.stop of it removes the instance too."
        ),
    ]
    runtime: Annotated[
        Runtime | None,
        Field(
            description="The container runtime to ask, as --runtime names it. Absent: the one the stack's record names, else the first installed one."
        ),
    ] = None
    instance: RunInstance
    signal: ServiceSignalParamsSignal


class ServiceSignalResult(WireModel, frozen=True, extra="forbid"):
    """
    A signal sent, or not needed. The instance's exit is its run's answer, not this one.
    """

    delivered: Annotated[
        bool,
        Field(
            description="Whether the instance still ran when the signal came. false: it has exited, and its run's answer is on its way; nothing was sent."
        ),
    ]


class ServiceStarted(WireModel, frozen=True, extra="forbid"):
    """
    notifications/serviceStarted: a run's instance is running. Sent once, before any of its output.
    """

    request_id: Annotated[RequestId, Field(alias="requestId")]
    instance: RunInstance
    container: Annotated[str, Field(description="The runtime's name for the instance's container.")]
    document_path: Annotated[
        str | None,
        Field(
            alias="documentPath",
            description="Where the instance reads its document: the path the image's own arguments name. Present when the run gave a document.",
        ),
    ] = None
    address: Annotated[
        str, Field(description="The host address the instance's ports are published on, as service.host names it for the run's runtime.")
    ]


type ServiceTelemetryLogLinesLoggerServicesItem = Literal["archivist", "dispatcher", "gateway"]


class ServiceTelemetryLogLinesLoggerJson(WireModel, frozen=True, extra="forbid"):
    """
    A line of the `json` format.
    """

    first: Annotated[list[str], Field(description="Its first members, in order.")]
    request_id: Annotated[str, Field(alias="requestId", description="The member that names the request a line was logged while answering.")]
    trace: Annotated[list[str], Field(description="The members that name the active trace and span, in that order.")]
    last: Annotated[str, Field(description="Its last member: the moment.")]


class ServiceTelemetryLogLinesLogger(WireModel, frozen=True, extra="forbid"):
    """
    The lines of a service's logger.
    """

    services: Annotated[
        list[ServiceTelemetryLogLinesLoggerServicesItem], Field(description="The services whose document names a LogFormat.")
    ]
    json_: Annotated[ServiceTelemetryLogLinesLoggerJson, Field(alias="json")]
    simple: Annotated[str, Field(description="A line of the `simple` format.")]


class ServiceTelemetryLogLinesBusPartsItem(WireModel, frozen=True, extra="forbid"):
    part: Annotated[str, Field(description="What it shows.")]
    text: Annotated[str, Field(description="Its text.")]
    characters: Annotated[int | None, Field(description="How many characters of it are shown, from its first.")] = None


type ServiceTelemetryLogLinesBusOpsItem = Literal["EMIT", "RECV", "SSE", "PUT", "GET", "LINGER"]


class ServiceTelemetryLogLinesBus(WireModel, frozen=True, extra="forbid"):
    """
    A line of the bus log.
    """

    line: Annotated[str, Field(description="Its head.")]
    parts: Annotated[
        list[ServiceTelemetryLogLinesBusPartsItem], Field(description="What follows the head, in order, each where there is one.")
    ]
    ops: Annotated[list[ServiceTelemetryLogLinesBusOpsItem], Field(description="Each operation a line names.")]
    linger_note: Annotated[str, Field(alias="lingerNote", description="What a LINGER line says after its channel.")]


class ServiceTelemetryLogLinesSupervisor(WireModel, frozen=True, extra="forbid"):
    """
    The line the supervisor writes when it starts a service.
    """

    line: Annotated[str, Field(description="The line.")]
    counted: Annotated[str, Field(description="What a service counts the lines that hold of, for each of its lives.")]


class ServiceTelemetryLogLines(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/service_telemetry/log_lines.ml: the lines a service writes to its log, and the line of its supervisor it counts.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    logger: ServiceTelemetryLogLinesLogger
    bus: ServiceTelemetryLogLinesBus
    supervisor: ServiceTelemetryLogLinesSupervisor


class ServiceTelemetryMessages(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/service_telemetry/messages.ml: the words of the messages more than one service logs that a reader relies on.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    services: Annotated[
        list[ServiceTelemetryTelemetrySpansItemServicesItem], Field(description="The services that log every message of `logged`.")
    ]
    logged: Annotated[list[SmelterMessagesLoggedItem], Field(description="Each message every one of `services` logs.")]


class ServiceTelemetryTelemetryResourceItem(WireModel, frozen=True, extra="forbid"):
    """
    An attribute of the resource the services' spans and metrics are exported under.
    """

    key: Annotated[str, Field(description="The attribute's key.")]
    services: Annotated[list[ServiceTelemetryTelemetrySpansItemServicesItem], Field(description="The services that export the row.")]
    meaning: Annotated[str, Field(description="What the attribute says.")]
    default: Annotated[str | None, Field(description="Its value when nothing says another, with `{service}` the service's name.")] = None


type ServiceTelemetryTelemetrySpansItemWhen = Annotated[
    Literal["export", "traffic", "supervised", "fatal"], Field(description="When the row arrives.")
]

type ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem = str | bool


class ServiceTelemetryTelemetrySpansItemAttributesItem(WireModel, frozen=True, extra="forbid"):
    """
    An attribute a row carries.
    """

    key: Annotated[str, Field(description="The attribute's key.")]
    only: Annotated[
        str | None, Field(description="When alone the attribute is carried: a row's attribute without it is carried every time.")
    ] = None
    values: Annotated[
        list[ServiceTelemetryTelemetrySpansItemAttributesItemValuesItem] | None,
        Field(description="The only values it carries, each of the type it is carried as: a string or a boolean."),
    ] = None


class ServiceTelemetryTelemetrySpansItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The row's name; `{channel}` in it is the bus channel, and `{jobType}` the job's type.")]
    services: Annotated[list[ServiceTelemetryTelemetrySpansItemServicesItem], Field(description="The services that export the row.")]
    kind: Annotated[ServiceTelemetryTelemetrySpansItemKind, Field(description="The span's kind, in OTLP's words.")]
    when: ServiceTelemetryTelemetrySpansItemWhen
    meaning: Annotated[str, Field(description="What the row says.")]
    attributes: Annotated[list[ServiceTelemetryTelemetrySpansItemAttributesItem], Field(description="The attributes the span carries.")]


type ServiceTelemetryTelemetryMetricsItemUnit = Annotated[
    Literal["ms", "s", "By"],
    Field(
        description="What its values are in, as UCUM writes it: the unit the metric is exported with. Absent where its values count things, and it is exported with none."
    ),
]

type ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem = str | bool


class ServiceTelemetryTelemetryMetricsItemAttributesItem(WireModel, frozen=True, extra="forbid"):
    """
    An attribute a row carries.
    """

    key: Annotated[str, Field(description="The attribute's key.")]
    only: Annotated[
        str | None, Field(description="When alone the attribute is carried: a row's attribute without it is carried every time.")
    ] = None
    values: Annotated[
        list[ServiceTelemetryTelemetryMetricsItemAttributesItemValuesItem] | None,
        Field(description="The only values it carries, each of the type it is carried as: a string or a boolean."),
    ] = None


class ServiceTelemetryTelemetryMetricsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The row's name; `{channel}` in it is the bus channel, and `{jobType}` the job's type.")]
    services: Annotated[list[ServiceTelemetryTelemetrySpansItemServicesItem], Field(description="The services that export the row.")]
    instrument: Annotated[ServiceTelemetryTelemetryMetricsItemInstrument, Field(description="The metric's instrument.")]
    unit: ServiceTelemetryTelemetryMetricsItemUnit | None = None
    when: Annotated[ServiceTelemetryTelemetrySpansItemWhen, Field(description="When the row arrives.")]
    planes: Annotated[list[GatewayConfigSignalType] | None, Field(description="The only signal planes a gateway row arrives on.")] = None
    meaning: Annotated[str, Field(description="What the row says.")]
    attributes: Annotated[list[ServiceTelemetryTelemetryMetricsItemAttributesItem], Field(description="The attributes the span carries.")]


class ServiceTelemetryTelemetry(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/service_telemetry/telemetry.ml: the telemetry each Xynolog service exports over OTLP: its spans and metrics, the services that export each, and the attributes each carries.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    sdk: Annotated[
        dict[ServiceTelemetryTelemetrySpansItemServicesItem, list[str]],
        Field(
            description="The services that reach the bus through an SDK, and for each the SDK transports it uses, or of a transport it uses part of, the rows it exports."
        ),
    ]
    resource: list[ServiceTelemetryTelemetryResourceItem]
    spans: list[ServiceTelemetryTelemetrySpansItem]
    metrics: list[ServiceTelemetryTelemetryMetricsItem]


type SessionEndReason = Annotated[
    Literal["expired", "refused"],
    Field(
        description="Why a session ended: `expired`, the issuer refused to renew its token; `refused`, the gateway refused a token its issuer had just issued."
    ),
]


class SessionEnded(WireModel, frozen=True, extra="forbid"):
    """
    A session ended, and why. What the session's signals raise (definitions/tables/client/surface.ml's `sessionSignals`).
    """

    reason: Annotated[SessionEndReason, Field(description="Why it ended.")]


class SessionJoinedEvent(WireModel, frozen=True):
    """
    A participant opened a live connection to this KB — an SSE stream on /bus/subscribe. Presence is CONNECTION lifecycle, not login: a token can be minted and sit unused, so what this reports is that someone is WATCHING. One person with two tabs produces two of these, which is why connectionId is required — the DID alone cannot tell two connections apart, and a consumer that counts DIDs will undercount viewers.
    """

    participant: Annotated[
        UserId,
        Field(
            description="DID of the authenticated principal on that connection. A person or a software agent — the bus does not distinguish."
        ),
    ]
    connection_id: Annotated[
        str,
        Field(
            alias="connectionId",
            description="Identifies this connection for its lifetime. The matching session:left carries the same value.",
        ),
    ]


class SessionLeftEvent(WireModel, frozen=True):
    """
    A participant's live connection to this KB ended — the SSE stream aborted. Carries the same connectionId as the session:joined that opened it, so a consumer tracking who is present can retire the right connection rather than assuming one per participant.
    """

    participant: Annotated[UserId, Field(description="DID of the authenticated principal on that connection.")]
    connection_id: Annotated[str, Field(alias="connectionId", description="The connectionId announced by the matching session:joined.")]


class SessionOauthClientsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="What the client is named by in every SDK.")]
    id: Annotated[str, Field(description="The client id the realm registers.")]
    docs: Annotated[str, Field(description="Its documentation, in prose.")]


class SessionOauthScopes(WireModel, frozen=True, extra="forbid"):
    """
    What every sign-in asks for.
    """

    value: Annotated[str, Field(description="The scopes, separated by a space.")]
    docs: Annotated[str, Field(description="Its documentation, in prose.")]


class SessionOauth(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/session/oauth.ml: the clients a Xynolog client signs in to the issuer as, and the scope every sign-in asks for.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    clients: Annotated[list[SessionOauthClientsItem], Field(description="The clients the realm registers.")]
    scopes: SessionOauthScopes


type SettingAppliesTo = Annotated[
    Literal["machine", "knowledge-base"], Field(description="What it applies to: every knowledge base on this machine, or one.")
]


class SettingLine(WireModel, frozen=True, extra="forbid"):
    """
    One value of a setting, and where it came from, as xynolog settings shows it. A secret's value is never one: a secret setting shows where the value is kept.
    """

    value: Annotated[str, Field(description="The value in effect.")]
    source: Annotated[str, Field(description="Where it came from: a record, a document, the default.")]


class Setting(WireModel, frozen=True, extra="forbid"):
    """
    One setting the launcher keeps, as xynolog settings shows it.
    """

    name: Annotated[str, Field(description="Its name, as xynolog settings takes it.")]
    default: Annotated[
        bool, Field(description="Whether this is the machine-wide form of a knowledge-base setting (secret-store --default).")
    ]
    applies_to: Annotated[SettingAppliesTo, Field(alias="appliesTo")]
    values: Annotated[list[SettingLine], Field(description="The values in effect, one per line xynolog settings shows.")]
    settable: Annotated[bool, Field(description="Whether settings.set and settings.unset change it.")]
    changed_by: Annotated[str | None, Field(alias="changedBy", description="For one they do not: how it is changed instead.")] = None


class SettingsGetParams(WireModel, frozen=True, extra="forbid"):
    """
    settings.get's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    name: Annotated[str, Field(description="The setting, as xynolog settings names it.")]
    default: Annotated[bool | None, Field(description="The machine-wide form of a knowledge-base setting: --default.")] = None
    root: Annotated[
        str | None,
        Field(
            description="A knowledge base's clone, by path or by the basename of a registered root, as --root takes it. Absent: the clone the control server was started in."
        ),
    ] = None


class SettingsHoverDelayChangedEvent(WireModel, frozen=True):
    """
    Emitted when the hover delay setting changes
    """

    hover_delay_ms: Annotated[int, Field(alias="hoverDelayMs")]


class SettingsListParams(WireModel, frozen=True, extra="forbid"):
    """
    settings.list's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    root: Annotated[
        str | None,
        Field(
            description="A knowledge base's clone, by path or by the basename of a registered root, as --root takes it. Absent: the clone the control server was started in."
        ),
    ] = None


class SettingsListResult(WireModel, frozen=True, extra="forbid"):
    """
    Every setting the launcher keeps: the machine's, then the knowledge base's.
    """

    root: Annotated[str | None, Field(description="The knowledge base whose settings are listed, when one resolved.")] = None
    unresolved: Annotated[str | None, Field(description="Why no knowledge base resolved, when none did: its settings are not listed.")] = (
        None
    )
    settings: Annotated[list[Setting], Field(description="Each setting.")]


class SettingsLocaleChangedEvent(WireModel, frozen=True):
    """
    Emitted when the UI locale setting changes
    """

    locale: str


type SettingsPathParamsDocument = Annotated[
    Literal["worker", "issuer", "vectors"], Field(description="Whose document: the worker's, the issuer's or the vector store's.")
]


class SettingsPathParams(WireModel, frozen=True, extra="forbid"):
    """
    settings.path's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    document: SettingsPathParamsDocument


class SettingsPathResult(WireModel, frozen=True, extra="forbid"):
    """
    Where a machine document is. When there is none, it is written from the launcher's catalog first, as a start writes it; one that does not hold is refused, as a start refuses it.
    """

    path: Annotated[str, Field(description="The document's path.")]


class SettingsSetParams(WireModel, frozen=True, extra="forbid"):
    """
    settings.set's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    name: Annotated[str, Field(description="The setting, as xynolog settings names it.")]
    default: Annotated[bool | None, Field(description="The machine-wide form of a knowledge-base setting: --default.")] = None
    root: Annotated[
        str | None,
        Field(
            description="A knowledge base's clone, by path or by the basename of a registered root, as --root takes it. Absent: the clone the control server was started in."
        ),
    ] = None
    value: Annotated[str, Field(description="The value, checked as a start would check it.")]


type SettingsThemeChangedEventTheme = Literal["light", "dark", "system"]


class SettingsThemeChangedEvent(WireModel, frozen=True):
    """
    Emitted when the UI theme setting changes
    """

    theme: SettingsThemeChangedEventTheme


class SettingsUnsetParams(WireModel, frozen=True, extra="forbid"):
    """
    settings.unset's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    name: Annotated[str, Field(description="The setting, as xynolog settings names it.")]
    default: Annotated[bool | None, Field(description="The machine-wide form of a knowledge-base setting: --default.")] = None
    root: Annotated[
        str | None,
        Field(
            description="A knowledge base's clone, by path or by the basename of a registered root, as --root takes it. Absent: the clone the control server was started in."
        ),
    ] = None


class SignInOutcome(WireModel, frozen=True, extra="forbid"):
    """
    The entry a sign-in landed on, and what the person believed, so a host can set the two against each other and say when they differ. The sign-in stands either way: the knowledge base that answered is the one reached.
    """

    kb: Annotated[KnowledgeBase, Field(description="The entry the sign-in made or signed in to again.")]
    expected: Annotated[
        Expected | None, Field(description="What the person believed they were signing in to. Absent when they named nothing.")
    ] = None


class SignInStoreNamesDocument(WireModel, frozen=True, extra="forbid"):
    """
    The store's name in the state home.
    """

    value: Annotated[str, Field(description="The name: lowercase letters and hyphens, then `.json`.")]
    docs: str


class SignInStoreNamesLock(WireModel, frozen=True, extra="forbid"):
    """
    The lock's name in the state home.
    """

    value: Annotated[str, Field(description="The name: lowercase letters and hyphens, then `.lock`.")]
    docs: str


class SignInStoreNamesWindowsLockOffsetHigh(WireModel, frozen=True, extra="forbid"):
    """
    The high 32 bits of the offset of the first byte a Windows writer locks (LockFileEx's OffsetHigh).
    """

    value: int
    docs: str


class SignInStoreNamesWindowsLockLength(WireModel, frozen=True, extra="forbid"):
    """
    How many bytes a Windows writer locks, from that offset.
    """

    value: int
    docs: str


class SignInStoreNames(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/sign_in_store/names.ml: the names of the store's files in the state home, and where on its lock a Windows writer locks.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    document: SignInStoreNamesDocument
    lock: SignInStoreNamesLock
    windows_lock_offset_high: Annotated[SignInStoreNamesWindowsLockOffsetHigh, Field(alias="windowsLockOffsetHigh")]
    windows_lock_length: Annotated[SignInStoreNamesWindowsLockLength, Field(alias="windowsLockLength")]


class SignInStoreOwnerOnlyDirectoryMode(WireModel, frozen=True, extra="forbid"):
    """
    A mode, on a system that has modes.
    """

    value: Annotated[str, Field(description="The mode, in octal.")]
    docs: str


class SignInStoreOwnerOnlyDirectoryAccessList(WireModel, frozen=True, extra="forbid"):
    """
    An access list, on Windows.
    """

    value: Annotated[str, Field(description="The access list in SDDL, with `{owner}` where the owner's SID goes.")]
    docs: str


class SignInStoreOwnerOnly(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/sign_in_store/owner_only.ml: how a writer keeps a directory and a file to its owner.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    directory_mode: Annotated[SignInStoreOwnerOnlyDirectoryMode, Field(alias="directoryMode")]
    file_mode: Annotated[SignInStoreOwnerOnlyDirectoryMode, Field(alias="fileMode", description="A mode, on a system that has modes.")]
    directory_access_list: Annotated[SignInStoreOwnerOnlyDirectoryAccessList, Field(alias="directoryAccessList")]
    file_access_list: Annotated[
        SignInStoreOwnerOnlyDirectoryAccessList, Field(alias="fileAccessList", description="An access list, on Windows.")
    ]


class StoredSession(WireModel, frozen=True):
    """
    What is kept of a sign-in: the tokens an issuer issued, the client they were issued to, and the issuer's endpoints a renewal and a sign-out need, learned once at sign-in so no session asks again. TOKENS, never a password. A stored value that lacks a member it requires is no session.
    """

    access: Annotated[AccessToken, Field(description="The access token: short-lived, sent as a Bearer token.")]
    refresh: Annotated[str, Field(description="The refresh token: what renews the access token at the issuer without another sign-in.")]
    client_id: Annotated[
        str, Field(alias="clientId", description="The client the tokens were issued to, which a renewal and a revocation name.")
    ]
    token_endpoint: Annotated[
        str, Field(alias="tokenEndpoint", description="The issuer's token endpoint, where the refresh grant is made.")
    ]
    revocation_endpoint: Annotated[
        str | None,
        Field(
            alias="revocationEndpoint",
            description="The issuer's revocation endpoint (RFC 7009), where a sign-out tells it to forget the refresh token. Absent when the issuer has none.",
        ),
    ] = None
    person_key: Annotated[
        str | None,
        Field(
            alias="personKey",
            description="Who the gateway said the sign-in's person is, as the key their caches and stream position are kept under (`lastEventIdKeyPrefix`), never the did itself. Written once the gateway names the person, on the sign-in whose token it was asked about; a renewal keeps it, a new sign-in starts without it, and forgetting the sign-in, however it is forgotten, reads it first to delete what is kept under it. Absent for a sign-in whose gateway has not yet named its person.",
        ),
    ] = None


class SignedIn(WireModel, frozen=True, extra="forbid"):
    """
    What a completed sign-in learned, as a registry is handed it to record: where it was, who the knowledge base there says it is, the tokens, and what the person believed they were signing in to.
    """

    endpoint: Annotated[KbEndpoint, Field(description="Where the sign-in was.")]
    description: Annotated[KbDescription, Field(description="What the knowledge base said of itself, asked with the new token.")]
    session: Annotated[StoredSession, Field(description="The tokens, as a registry keeps them.")]
    kb_id: Annotated[
        str | None, Field(alias="kbId", description="The registered knowledge base the person signed in to again. Absent when it is none.")
    ] = None
    expected_did: Annotated[
        KbDid | None,
        Field(alias="expectedDid", description="The did of what the person believed they clicked. Absent when they named nothing."),
    ] = None
    expected_name: Annotated[
        str | None,
        Field(alias="expectedName", description="The name of what the person believed they clicked. Absent when they named nothing."),
    ] = None


type SmeltSettledOutcome = Literal["indexed", "skipped"]

type SmeltSettledReason = Annotated[
    Literal["no-extractor", "empty", "no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken"],
    Field(description="Why the content was skipped."),
]


class SmeltSettled(WireModel, frozen=True):
    """
    The payload of `smelt:settled`: the Smelter's decision for one resource's content, keyed by the checksum of the bytes it inspected. `indexed`: the content is in the vector index. `skipped`: it declined, and `reason` says why.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="The resource whose content was inspected.")]
    content_checksum: Annotated[str, Field(alias="contentChecksum", description="The checksum of the bytes inspected.")]
    outcome: SmeltSettledOutcome
    reason: SmeltSettledReason | None = None


type SmelterAppliedFollowsItem = Annotated[
    Literal["resource", "vocabulary", "principal", "conversation"],
    Field(
        description="What the stream is of. `streams` in definitions/tables/archivist/layout.ml says what a stream of each kind is called and where it is kept."
    ),
]


class SmelterApplied(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/smelter/applied.ml: the events of the record a Smelter applies.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    follows: Annotated[
        list[SmelterAppliedFollowsItem],
        Field(description="The streams of the record a Smelter follows, by what they are of: every stream of each kind named."),
    ]
    events: Annotated[list[str], Field(description="Each event the Smelter applies.")]


class SmelterChunking(WireModel, frozen=True, extra="forbid"):
    """
    The two numbers a text is cut by before it is embedded, both in tokens, a token being taken as four code points.
    """

    chunk_size: Annotated[int, Field(alias="chunkSize", description="The size of a chunk.")]
    overlap: Annotated[int, Field(description="How much of a chunk the next one repeats.")]


class SmelterConfig(WireModel, frozen=True, extra="forbid"):
    """
    Everything a Smelter reads at boot: nothing in it is defaulted by the Smelter. Whoever starts a Smelter writes it, from the knowledge base's stack documents, and the Smelter reads it from the path its `--config` flag names. This schema is the contract, and a Smelter needs no launcher. Started without `--config`, or with a path that names no file, the Smelter refuses to start and says which. No secret is a value here: an embedding provider's key is named by the environment variable that holds it, and the Smelter's own service account is `XYNOLOG_OIDC_CLIENT_ID` and `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not this schema's is refused at boot, by its first fault (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
    """

    kb: KbIdentity
    gateway_url: Annotated[str, Field(alias="gatewayUrl", description="The URL the Smelter reaches the gateway at: its route to the bus.")]
    identity: Annotated[ServiceIdentity, Field(description="The issuer the Smelter's service account signs in at.")]
    archivist: Annotated[
        ServiceAddress,
        Field(description="Where the Archivist listens. The Smelter reads a resource's bytes from it, as its service account."),
    ]
    embedding: EmbeddingConfig
    vectors: VectorsConfig
    chunking: SmelterChunking
    cursors_path: Annotated[CursorsPath, Field(alias="cursorsPath")]
    port: Annotated[int, Field(description="The port the Smelter answers `/health` on.")]
    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    log_format: Annotated[LogFormat, Field(alias="logFormat")]


type SmelterHealthStatus = Literal["ok"]

type SmelterHealthReconcilePhase = Literal["pending", "running", "done", "failed"]


class SmelterReconcileSummary(WireModel, frozen=True, extra="forbid"):
    """
    What a Smelter's reconcile came to (SMELTER.md § Reconcile), as its health reports a pass that is done (SmelterHealth's `reconcile.summary`). The first four add up to how many resources it set out to index, less any whose indexing was no longer wanted when its turn came.
    """

    resources_embedded: Annotated[int, Field(alias="resourcesEmbedded", description="How many resources it set out to index were indexed.")]
    resources_skipped: Annotated[
        dict[str, int],
        Field(
            alias="resourcesSkipped",
            description="How many were skipped, by the reason each was skipped for: a reason `smelt:settled` carries (SmeltSettled).",
        ),
    ]
    resources_unavailable: Annotated[int, Field(alias="resourcesUnavailable", description="How many could not be read.")]
    resources_failed: Annotated[int, Field(alias="resourcesFailed", description="How many failed.")]
    resources_restamped: Annotated[
        int, Field(alias="resourcesRestamped", description="How many resources it planned to rewrite the entity types of.")
    ]
    resource_vectors_deleted: Annotated[
        int, Field(alias="resourceVectorsDeleted", description="How many resources it planned to take out of the index.")
    ]
    annotations_embedded: Annotated[int, Field(alias="annotationsEmbedded", description="How many annotations it planned to index.")]
    annotations_restamped: Annotated[
        int, Field(alias="annotationsRestamped", description="How many annotations it planned to rewrite the entity types of.")
    ]
    annotation_vectors_deleted: Annotated[
        int, Field(alias="annotationVectorsDeleted", description="How many annotations it planned to take out of the index.")
    ]
    resources_eligible: Annotated[
        int, Field(alias="resourcesEligible", description="How many resources of the catalog are of a media type that has text.")
    ]
    resources_indexed: Annotated[int, Field(alias="resourcesIndexed", description="How many resources have points when it ends.")]


class SmelterHealthReconcile(WireModel, frozen=True, extra="forbid"):
    """
    How far the latest reconcile has got: the pass's `summary` when it is done, or its `error` when it failed.
    """

    phase: SmelterHealthReconcilePhase
    summary: Annotated[SmelterReconcileSummary | None, Field(description="What the pass came to.")] = None
    error: Annotated[str | None, Field(description="Why it failed.")] = None


class SmelterHealthIndexStampEmbedding(WireModel, frozen=True, extra="forbid"):
    """
    The embedding provider's kind and model.
    """

    type: str
    model: str


class SmelterHealthIndexStamp(WireModel, frozen=True, extra="forbid"):
    """
    The model and the cut it makes an index by.
    """

    embedding: SmelterHealthIndexStampEmbedding
    chunking: SmelterChunking


class SmelterHealthIndex(WireModel, frozen=True, extra="forbid"):
    """
    What the Smelter holds its index to, and what this start did for that.
    """

    stamp: SmelterHealthIndexStamp
    made_anew: Annotated[
        bool,
        Field(
            alias="madeAnew",
            description="Whether this start made the index again, as it does where the index stated another stamp, or none.",
        ),
    ]


class SmelterHealth(WireModel, frozen=True, extra="forbid"):
    """
    The Smelter's health answer (SMELTER.md § Health): seven members, each from what the Smelter holds, for it asks nothing of the gateway, its embedding provider or its vector database to answer. `status` is `ok` whenever it answers, and says what else is so in the members beside it.
    """

    status: SmelterHealthStatus
    kb: Annotated[
        KbDid,
        Field(
            description="The DID of the knowledge base it serves: the one its settings name, which that knowledge base said it is before the Smelter reached its index."
        ),
    ]
    stream: Annotated[
        ConnectionState,
        Field(
            description="The state of its own stream of the record, one of definitions/tables/client/connection_states.ml's. Events are delivered to it while it is `open`."
        ),
    ]
    following: Annotated[
        FollowerFollowing,
        Field(description="How far it has followed the record. Its sweep is also `due` where its start's reconcile failed."),
    ]
    events_processed: Annotated[
        int,
        Field(
            alias="eventsProcessed",
            description="How many events it has applied since it started: events of the kinds that do something, and not refused. Neither an event taken as nothing nor the work of a reconcile or a rebuild is counted.",
        ),
    ]
    reconcile: SmelterHealthReconcile
    index: SmelterHealthIndex


class SmelterMessages(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/smelter/messages.ml: the words of the messages the Smelter logs that a reader relies on.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    logged: Annotated[
        list[SmelterMessagesLoggedItem], Field(description="Each message the Smelter logs that a reader of its output relies on.")
    ]


type StackKnowledgeBaseKind = Literal["KnowledgeBase"]


class StackKnowledgeBaseSpecGateway(WireModel, frozen=True, extra="forbid"):
    """
    The Gateway: where every client and every service reaches the knowledge base.
    """

    image: Image
    resources: Resources
    port: Annotated[int, Field(description="The port the Gateway is published on.")]
    public_url: Annotated[
        str,
        Field(
            alias="publicURL",
            description="Where clients reach the Gateway: the server its API document names. A service of the stack reaches it where the launcher places it, on `port`.",
        ),
    ]


class StackKnowledgeBaseSpecDispatcher(WireModel, frozen=True, extra="forbid"):
    """
    The Dispatcher: it hands queued jobs to workers.
    """

    image: Image
    resources: Resources


class StackKnowledgeBaseSpecArchivist(WireModel, frozen=True, extra="forbid"):
    """
    The Archivist: it keeps the knowledge base's record in its working tree.
    """

    image: Image
    resources: Resources
    address: Annotated[
        HostPort | None,
        Field(
            description="Where the stack's services reach the Archivist, when that is somewhere the launcher cannot see. Absent, they reach it where the launcher places it."
        ),
    ] = None


class StackKnowledgeBaseSpecMessagingJobs(WireModel, frozen=True, extra="forbid"):
    """
    The Dispatcher's queue.
    """

    type: Annotated[str, Field(description="The queue's driver: `jetstream`.")]


class StackKnowledgeBaseSpecMessagingSignal(WireModel, frozen=True, extra="forbid"):
    """
    The Gateway's signal plane.
    """

    type: Annotated[str, Field(description="`in-process`, one Gateway on its own fabric, or `nats`, on the broker.")]


class StackKnowledgeBaseSpecMessagingExternal(WireModel, frozen=True, extra="forbid"):
    """
    A broker somebody else runs, serving this knowledge base alone: a second knowledge base on it would share the job queue and, on a `nats` signal plane, the frames and the gateway's record of pending replies. The launcher refuses to start a knowledge base whose `servers` another knowledge base on its machine names.
    """

    servers: Annotated[str, Field(description="Where it listens: `host:port`.")]
    user: SecretRef
    password: SecretRef


class StackKnowledgeBaseSpecMessaging(Runner, frozen=True):
    """
    The broker the job queue and the signal plane share: the launcher's, run from `image`, or somebody else's, at `external`.
    """

    jobs: StackKnowledgeBaseSpecMessagingJobs
    signal: StackKnowledgeBaseSpecMessagingSignal
    image: Image | None = None
    resources: Resources | None = None
    external: StackKnowledgeBaseSpecMessagingExternal | None = None


class StackKnowledgeBaseSpecIssuerShared(WireModel, frozen=True, extra="forbid"):
    """
    The issuer the launcher runs for the knowledge bases on a machine (the state home's Issuer document). The launcher creates the knowledge base's realm in it.
    """

    access_token_lifespan: Annotated[
        int,
        Field(
            alias="accessTokenLifespan",
            description="How long a token the realm mints stays valid, in seconds: the window in which a disabled account can still act.",
        ),
    ]


class StackKnowledgeBaseSpecIssuerExternal(WireModel, frozen=True, extra="forbid"):
    """
    An issuer somebody else runs.
    """

    type: Annotated[str, Field(description="`oidc`, or `keycloak`.")]
    url: Annotated[str, Field(description="The URL in its tokens' `iss` claim.")]


class StackKnowledgeBaseSpecIssuer(WireModel, frozen=True, extra="forbid"):
    """
    The issuer the knowledge base trusts: the one the launcher runs for the knowledge bases on a machine, at `shared`, with the knowledge base's own realm in it, or somebody else's, at `external`.
    """

    shared: StackKnowledgeBaseSpecIssuerShared | None = None
    external: StackKnowledgeBaseSpecIssuerExternal | None = None
    subject_claim: Annotated[
        str, Field(alias="subjectClaim", description="The claim a person's DID is built from: did:web:<site domain>:users:<its value>.")
    ]


class StackKnowledgeBaseSpec(WireModel, frozen=True, extra="forbid"):
    """
    The knowledge base's services, and how each runs.
    """

    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    gateway: StackKnowledgeBaseSpecGateway
    dispatcher: StackKnowledgeBaseSpecDispatcher
    archivist: StackKnowledgeBaseSpecArchivist
    messaging: StackKnowledgeBaseSpecMessaging
    issuer: StackKnowledgeBaseSpecIssuer


class StackKnowledgeBase(WireModel, frozen=True, extra="forbid"):
    """
    A knowledge base's record and the services that keep it: the Gateway, the Dispatcher, the Archivist, and the broker between them. They live and die with the knowledge base.
    """

    api_version: Annotated[StackApiVersion, Field(alias="apiVersion")]
    kind: StackKnowledgeBaseKind
    metadata: Metadata
    spec: StackKnowledgeBaseSpec


type StackStartParamsOllamaCache = Annotated[
    Literal["host", "volume"],
    Field(
        description="Where a started Ollama keeps its models, as --ollama-cache names it. Absent: the host's ~/.ollama when there is one, else the named volume — what the command line's prompt does when nobody answers it."
    ),
]


class StackStartParams(WireModel, frozen=True, extra="forbid"):
    """
    stack.start's params: what xynolog start takes, but its help and its narration switches.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: Annotated[
        Target | None,
        Field(
            description="Which knowledge base's stack. Absent: the one the command line chooses, standing where the control server was started."
        ),
    ] = None
    runtime: Annotated[
        Runtime | None,
        Field(
            description="The container runtime to ask, as --runtime names it; a start that succeeds saves it as the machine's choice. Absent: the one the stack's record names, else runtimes.status's chosen."
        ),
    ] = None
    config: Annotated[
        str | None,
        Field(
            description="The Inference document to run, as --config names it. Absent: the knowledge base's recorded preference, else the default."
        ),
    ] = None
    service: Annotated[str | None, Field(description="Just this one service, as --service names it.")] = None
    group: Annotated[ServiceGroup | None, Field(description="Just this one group of services, as --group names it.")] = None
    worker: Annotated[
        WorkerName | None,
        Field(description="Just this one worker, as --worker names it. Refused beside service or group, whose worker is every worker."),
    ] = None
    codespace_name: Annotated[
        str | None,
        Field(alias="codespaceName", description="For a codespace target: which of the repository's codespaces, as --codespace names it."),
    ] = None
    machine: Annotated[str | None, Field(description="For a codespace target being created: its VM class, as --machine names it.")] = None
    idle_timeout: Annotated[
        str | None,
        Field(
            alias="idleTimeout", description="For a codespace target being created: inactivity before it stops, as --idle-timeout takes it."
        ),
    ] = None
    retention_period: Annotated[
        str | None,
        Field(
            alias="retentionPeriod",
            description="For a codespace target being created: how long a stopped codespace is kept, as --retention-period takes it.",
        ),
    ] = None
    observe: Annotated[
        bool | None,
        Field(description="Whether to start the telemetry backends, Jaeger and Prometheus. false is --no-observe. Absent: true."),
    ] = None
    ollama_cache: Annotated[StackStartParamsOllamaCache | None, Field(alias="ollamaCache")] = None
    dry_run: Annotated[
        bool | None,
        Field(
            alias="dryRun",
            description="Whether to run nothing, and report each runtime command a start would run as a command progress line.",
        ),
    ] = None


class StackStartResult(WireModel, frozen=True, extra="forbid"):
    """
    A start that ran to its end: the stack as status reads it afterwards. A start that failed is an error, whatever it started before it did; its progress lines say what it did.
    """

    dry_run: Annotated[bool, Field(alias="dryRun", description="Whether the start ran nothing.")]
    knowledge_base: Annotated[
        KnowledgeBaseStatus | None,
        Field(
            alias="knowledgeBase",
            description="The started knowledge base's stack, as status reads it after the start. Absent from a dry run, and from a start of services no knowledge base owns.",
        ),
    ] = None
    shared: Annotated[
        list[ServiceStatus] | None, Field(description="The shared services, as status reads them after the start. Absent from a dry run.")
    ] = None


class StackStopParams(WireModel, frozen=True, extra="forbid"):
    """
    stack.stop's params: what xynolog stop takes, but its help.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: Annotated[
        Target | None,
        Field(
            description="Which knowledge base's stack. Absent: the one the command line chooses, standing where the control server was started."
        ),
    ] = None
    runtime: Annotated[
        Runtime | None,
        Field(
            description="The container runtime to ask, as --runtime names it. Absent: the one the stack's record names, else every installed one."
        ),
    ] = None
    service: Annotated[str | None, Field(description="Just this one service, as --service names it.")] = None
    group: Annotated[ServiceGroup | None, Field(description="Just this one group of services, as --group names it.")] = None
    worker: Annotated[
        WorkerName | None,
        Field(description="Just this one worker, as --worker names it. Refused beside service or group, whose worker is every worker."),
    ] = None
    delete: Annotated[
        bool | None,
        Field(
            description="For a codespace target: destroy the codespace, state and all, and forget its record. The command line's --delete. Refused without deleteConfirmed."
        ),
    ] = None
    delete_confirmed: Annotated[
        bool | None,
        Field(
            alias="deleteConfirmed",
            description="That the person confirmed the deletion: delete is refused with control.confirmation-required without it.",
        ),
    ] = None
    dry_run: Annotated[
        bool | None,
        Field(
            alias="dryRun",
            description="Whether to stop nothing, and report each runtime command a stop would run as a command progress line.",
        ),
    ] = None


class StackStopResult(WireModel, frozen=True, extra="forbid"):
    """
    A stop that ran to its end: what status reads afterwards. A stop that failed is an error.
    """

    dry_run: Annotated[bool, Field(alias="dryRun", description="Whether the stop stopped nothing.")]
    knowledge_bases: Annotated[
        list[KnowledgeBaseStatus] | None,
        Field(
            alias="knowledgeBases",
            description="The knowledge bases still recorded, as status reads them after the stop. Absent from a dry run.",
        ),
    ] = None
    shared: Annotated[
        list[ServiceStatus] | None, Field(description="The shared services, as status reads them after the stop. Absent from a dry run.")
    ] = None


class StatusResponseFeatures(WireModel, frozen=True):
    semantic_content: Annotated[str, Field(alias="semanticContent")]
    collaboration: str


class StatusResponse(WireModel, frozen=True):
    status: str
    version: str
    features: StatusResponseFeatures
    message: str
    authenticated_as: Annotated[str | None, Field(alias="authenticatedAs")] = None


class StatusSnapshotParams(WireModel, frozen=True, extra="forbid"):
    """
    status.snapshot's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    target: Annotated[
        Target | None,
        Field(
            description="Which knowledge base's stack. Absent: the one the command line chooses, standing where the control server was started."
        ),
    ] = None
    runtime: Annotated[
        Runtime | None,
        Field(
            description="The container runtime to ask, as --runtime names it. Absent: the one the stack's record names, else every installed one."
        ),
    ] = None


class StatusSnapshotResult(WireModel, frozen=True, extra="forbid"):
    """
    What xynolog status reports: each knowledge base with its own services, and each service the knowledge bases share, once, with the knowledge bases it serves.
    """

    knowledge_bases: Annotated[
        list[KnowledgeBaseStatus],
        Field(
            alias="knowledgeBases",
            description="The target's stack; with no target, the stack of the knowledge base the control server stands in, else every recorded one.",
        ),
    ]
    shared: Annotated[
        list[ServiceStatus],
        Field(
            description="The services every knowledge base shares, group by group, and those the machine serves for the knowledge bases that name them."
        ),
    ]


class StewardFollowed(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/steward/followed.ml: the events of the record that have the Steward look at a resource.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    events: list[str]


class StewardRulePart(WireModel, frozen=True, extra="forbid"):
    """
    One part of the left side of a rule of the Steward's, or of a way for a word of the rules to be so: that a word is so of some variables, or that it is not.
    """

    not_: Annotated[Literal[True] | None, Field(alias="not", description="Stated where the word must not be so.")] = None
    word: Annotated[str, Field(description="A fact of definitions/tables/steward/words.ml, or a word that is defined.")]
    of: Annotated[list[str], Field(description="Its variables, in order.")]


class StewardRulesDefinitionsItemWaysItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="What this way is called.")]
    where: Annotated[list[StewardRulePart], Field(description="All of these are so. Each is of variables that the word is of.")]


class StewardRulesDefinitionsItem(WireModel, frozen=True, extra="forbid"):
    """
    One word that is no fact, and the ways for it to be so. It is made of facts, and of the words that are defined before it.
    """

    word: Annotated[str, Field(description="What it is called. No fact and no other word is called so.")]
    of: Annotated[list[str], Field(description="Its variables, in order.")]
    ways: Annotated[
        list[StewardRulesDefinitionsItemWaysItem],
        Field(description="It is so where all of `where` is so in one of these, of whatever its variables stand for, and nowhere else."),
    ]


class StewardRulesRulesItemHolds(WireModel, frozen=True, extra="forbid"):
    """
    What must be so in each case.
    """

    word: Annotated[str, Field(description="A fact of definitions/tables/steward/words.ml, or a word that is defined.")]
    of: Annotated[list[str], Field(description="Its variables, in order.")]


class StewardRulesRulesItemMake(WireModel, frozen=True, extra="forbid"):
    """
    The job that makes it so, of the values the variables have.
    """

    job_type: Annotated[JobType, Field(alias="jobType")]
    yields: Annotated[JobYield | None, Field(description="What the job yields. On a `yield` job, and on no other.")] = None
    of: Annotated[list[str], Field(description="Its variables, in order.")]


type StewardRulesRulesItemForWord = Literal["creator"]


class StewardRulesRulesItemFor(WireModel, frozen=True, extra="forbid"):
    """
    Whom the job is for.
    """

    word: StewardRulesRulesItemForWord
    of: Annotated[list[str], Field(description="Its variables, in order.")]


class StewardRulesRulesItemRetry(WireModel, frozen=True, extra="forbid"):
    """
    When the same thing is asked for again, after a job for it failed for a passing reason.
    """

    count: Annotated[int, Field(description="How many of its jobs may fail so. After the last, the thing is not asked for again.")]
    every_ms: Annotated[int, Field(alias="everyMs", description="How long after each such failure.")]


class StewardRulesRulesItem(WireModel, frozen=True, extra="forbid"):
    """
    One rule: for each way to give its variables values that makes all of `where` so, `holds` must be so. Where it is not, the Steward asks for `make`.
    """

    name: Annotated[str, Field(description="The rule's name, which each job it asks for carries as its `rule`.")]
    where: Annotated[list[StewardRulePart], Field(description="Which cases it is about: all of these are so. Their order says nothing.")]
    holds: StewardRulesRulesItemHolds
    make: StewardRulesRulesItemMake
    for_: Annotated[StewardRulesRulesItemFor, Field(alias="for")]
    retry: StewardRulesRulesItemRetry


class StewardRules(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/steward/rules.ml: the rules by which the Steward asks for jobs, and what the words of them say.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    definitions: Annotated[
        list[StewardRulesDefinitionsItem],
        Field(description="The words that the rules use and that are no facts, each after those it is made of."),
    ]
    rules: list[StewardRulesRulesItem]
    pause_after_count: Annotated[
        int,
        Field(
            alias="pauseAfterCount",
            description="After how many of a rule's jobs in a row have failed for a passing reason, of whatever things, the rule pauses.",
        ),
    ]


type StewardWordsFactsItemWord = Literal["resource", "archived", "content", "decoded", "derived", "anchored"]

type StewardWordsFactsItemOfItem = Literal["resource", "content"]


class StewardWordsFactsItemMadeBy(WireModel, frozen=True, extra="forbid"):
    """
    The kind of job that makes it so, of the same variables. Absent where no job does.
    """

    job_type: Annotated[JobType, Field(alias="jobType")]
    yields: Annotated[JobYield | None, Field(description="What the job yields. On a `yield` job, and on no other.")] = None


class StewardWordsFactsItem(WireModel, frozen=True, extra="forbid"):
    word: StewardWordsFactsItemWord
    of: Annotated[list[StewardWordsFactsItemOfItem], Field(description="What each of its variables stands for, in order.")]
    means: Annotated[str, Field(description="What it says, of the variables `r`, a resource, and `c`, a content.")]
    made_by: Annotated[StewardWordsFactsItemMadeBy | None, Field(alias="madeBy")] = None


type StewardWordsPeopleItemWord = Literal["creator"]

type StewardWordsPeopleItemOfItem = Literal["resource", "content"]


class StewardWordsPeopleItem(WireModel, frozen=True, extra="forbid"):
    word: StewardWordsPeopleItemWord
    of: Annotated[list[StewardWordsPeopleItemOfItem], Field(description="What each of its variables stands for, in order.")]
    means: Annotated[str, Field(description="What it says, of the variables `r`, a resource, and `c`, a content.")]


class StewardWords(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/steward/words.ml: the words that the Steward's rules are made of in the end, and what each says.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    facts: Annotated[
        list[StewardWordsFactsItem],
        Field(description="What a Steward reads, of the record or of the registry of media types, and is so or not."),
    ]
    people: Annotated[list[StewardWordsPeopleItem], Field(description="Who may be named by what they are to a resource.")]


class StorageUriEntry(WireModel, frozen=True, extra="forbid"):
    """
    One entry of the storage-uri index: `storageUri` of definitions/tables/archivist/derived.ml. It answers which resource holds the file at a place in the working tree, as its display or as another of its representations. Written as JSON indented by two spaces, `uri` first.
    """

    uri: Annotated[
        str,
        Field(
            description="The one URI of a path in the working tree: `file://` and the path from the knowledge base's root, with no `/` before it and no empty or `.` part, however the record spells it."
        ),
    ]
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


type System = Annotated[
    Literal["macos", "windows", "other"],
    Field(
        description="What a state home differs by (definitions/schemas/sign_in_store/README.md): macOS, Windows, and every other system."
    ),
]


class TabCheckGone(WireModel, frozen=True, extra="forbid"):
    """
    The knowledge base said the resource does not exist.
    """

    verdict: Literal["gone"]


class TabCheckReady(WireModel, frozen=True, extra="forbid"):
    """
    The knowledge base has the resource, and said what it is called now.
    """

    verdict: Literal["ready"]
    name: Annotated[str, Field(description="The name the knowledge base gave the resource.")]
    media_type: Annotated[str | None, Field(alias="mediaType", description="The media type of its display. Absent when it said none.")] = (
        None
    )


class TabCheckUnknown(WireModel, frozen=True, extra="forbid"):
    """
    The check found out nothing.
    """

    verdict: Literal["unknown"]


type TabCheck = Annotated[
    TabCheckGone | TabCheckReady | TabCheckUnknown,
    Field(
        description="What checking one open resource against its knowledge base concluded. `gone` is the only verdict that closes it, and it means the knowledge base said the resource does not exist, not that the check failed: a failed transport, a timeout and a peer that is down are each `unknown`, and an unknown resource stays open.",
        discriminator="verdict",
    ),
]

type TabVerdict = Annotated[
    Literal["gone", "ready", "unknown"], Field(description="What checking an open resource against its knowledge base concluded.")
]


class TagSchemaAddedPayload(WireModel, frozen=True):
    """
    Payload for frame:tag-schema-added domain event, in the vocabulary's stream: no resourceId, and its fan-out is global to the KB.
    """

    schema_: Annotated[TagSchema, Field(alias="schema")]


class TagSchemasProjection(WireModel, frozen=True, extra="forbid"):
    """
    The knowledge base's tag schemas: `tagSchemas` of definitions/tables/archivist/derived.ml, the sum of the `frame:tag-schema-added` events. Written as JSON indented by two spaces.
    """

    tag_schemas: Annotated[
        list[TagSchema],
        Field(
            alias="tagSchemas",
            description="Every tag schema added, sorted by `id`. A schema added again under an `id` replaces the one held.",
        ),
    ]


class TextSpan(WireModel, frozen=True, extra="forbid"):
    """
    A span of a text: the code points from `start` up to but not including `end`, the words they are, and maybe the text just before and just after them.
    """

    start: Annotated[int, Field(description="The offset the span starts at, in Unicode code points from the text's start.")]
    end: Annotated[int, Field(description="The offset just past the span, in Unicode code points from the text's start.")]
    exact: Annotated[str, Field(description="The words quoted.")]
    prefix: Annotated[str | None, Field(description="The text just before them.")] = None
    suffix: Annotated[str | None, Field(description="The text just after them.")] = None


class ToolReturnedPayload(WireModel, frozen=True):
    """
    Payload for conversation:tool-returned domain event: what became of one tool call, and what the model was told.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    run_id: Annotated[RunId, Field(alias="runId")]
    call_id: Annotated[CallId, Field(alias="callId")]
    outcome: ToolCallOutcome
    told: Annotated[
        str, Field(description="What the model was told of it, word for word: the tool's result, its failure, or that the person declined.")
    ]


class ToolsCalledPayload(WireModel, frozen=True):
    """
    Payload for conversation:tools-called domain event: a model called tools, all at once. It is recorded before any of them is run.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    run_id: Annotated[RunId, Field(alias="runId")]
    said: Annotated[
        str | None, Field(description="What the model said beside its calls, in its own words. Absent when it said nothing.")
    ] = None
    calls: Annotated[list[ToolCall], Field(description="Each call, in the order the model made them.")]


class TurnAddedPayload(WireModel, frozen=True):
    """
    Payload for yield:turn-added domain event: a message joined a conversation.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    turn_id: Annotated[TurnId, Field(alias="turnId")]
    prior_turn_id: Annotated[
        TurnId | None,
        Field(
            alias="priorTurnId",
            description="The turn this one comes after. Absent for a turn that comes after none: the conversation's first, or a second beginning of it.",
        ),
    ] = None
    message: Annotated[ResourceAtChecksum, Field(description="The resource that is the turn's message, and the content it then had.")]
    run_id: Annotated[
        RunId | None,
        Field(alias="runId", description="The run of a model that made the message. The turn ends it. Absent when no run did."),
    ] = None


type UnscopedChannelName = Annotated[
    Literal[
        "yield:created",
        "yield:cloned",
        "yield:updated",
        "yield:moved",
        "yield:turn-added",
        "yield:create",
        "yield:clone-persist",
        "yield:update",
        "yield:clone",
        "yield:clone-token-requested",
        "yield:clone-resource-requested",
        "yield:clone-create",
        "yield:create-ok",
        "yield:create-failed",
        "yield:clone-persist-ok",
        "yield:clone-persist-failed",
        "yield:update-ok",
        "yield:update-failed",
        "yield:clone-token-generated",
        "yield:clone-token-failed",
        "yield:clone-resource-result",
        "yield:clone-resource-failed",
        "yield:clone-created",
        "yield:clone-create-failed",
        "yield:add-turn",
        "yield:add-turn-ok",
        "yield:add-turn-failed",
        "mark:conversation-named",
        "mark:create-request",
        "mark:delete",
        "mark:update-body",
        "mark:archive",
        "mark:unarchive",
        "mark:update-entity-types",
        "mark:create-ok",
        "mark:create-failed",
        "mark:commit",
        "mark:commit-ok",
        "mark:commit-failed",
        "mark:delete-ok",
        "mark:delete-failed",
        "mark:archive-ok",
        "mark:archive-failed",
        "mark:unarchive-ok",
        "mark:unarchive-failed",
        "mark:update-entity-types-ok",
        "mark:update-entity-types-failed",
        "mark:name-conversation",
        "mark:name-conversation-ok",
        "mark:name-conversation-failed",
        "mark:body-update-failed",
        "mark:requested",
        "mark:submit",
        "mark:create-error",
        "mark:delete-error",
        "bind:body-error",
        "frame:entity-type-added",
        "frame:tag-schema-added",
        "frame:add-entity-type",
        "frame:add-tag-schema",
        "frame:entity-type-add-ok",
        "frame:entity-type-add-failed",
        "frame:tag-schema-add-ok",
        "frame:tag-schema-add-failed",
        "principal:profiled",
        "principal:profile",
        "bind:initiate",
        "bind:update-body",
        "bind:body-updated",
        "bind:body-update-failed",
        "match:search-requested",
        "match:search-results",
        "match:search-failed",
        "match:resources-requested",
        "match:resources-result",
        "match:resources-failed",
        "match:limits-requested",
        "match:limits-result",
        "match:limits-failed",
        "gather:requested",
        "gather:complete",
        "gather:failed",
        "gather:resource-requested",
        "gather:resource-complete",
        "gather:resource-failed",
        "gather:summary-requested",
        "gather:summary-result",
        "gather:summary-failed",
        "gather:referenced-by-requested",
        "gather:referenced-by-result",
        "gather:referenced-by-failed",
        "gather:limits-requested",
        "gather:limits-result",
        "gather:limits-failed",
        "browse:resource-requested",
        "browse:resource-result",
        "browse:resource-failed",
        "browse:resources-requested",
        "browse:resources-result",
        "browse:resources-failed",
        "browse:annotation-requested",
        "browse:annotation-result",
        "browse:annotation-failed",
        "browse:events-requested",
        "browse:events-result",
        "browse:events-failed",
        "browse:annotation-history-requested",
        "browse:annotation-history-result",
        "browse:annotation-history-failed",
        "browse:entity-types-requested",
        "browse:entity-types-result",
        "browse:entity-types-failed",
        "browse:tag-schemas-requested",
        "browse:tag-schemas-result",
        "browse:tag-schemas-failed",
        "browse:engines-requested",
        "browse:engines-result",
        "browse:engines-failed",
        "browse:profiles-requested",
        "browse:profiles-result",
        "browse:profiles-failed",
        "browse:kb-requested",
        "browse:kb-result",
        "browse:kb-failed",
        "browse:directory-requested",
        "browse:directory-result",
        "browse:directory-failed",
        "browse:conversations-requested",
        "browse:conversations-result",
        "browse:conversations-failed",
        "browse:click",
        "browse:resource-open",
        "browse:resource-viewed",
        "browse:entity-type-clicked",
        "panel:toggle",
        "panel:open",
        "panel:close",
        "shell:sidebar-toggle",
        "tabs:close",
        "tabs:reorder",
        "nav:link-clicked",
        "nav:push",
        "nav:external",
        "beckon:hover",
        "beckon:focus",
        "beckon:sparkle",
        "job:append",
        "job:append-ok",
        "job:append-failed",
        "job:report-progress",
        "job:checkpoint",
        "job:announce",
        "job:status-requested",
        "job:list-requested",
        "job:create",
        "job:ask",
        "job:take",
        "job:claim",
        "job:settle",
        "job:cancel-requested",
        "job:register-workers",
        "job:workers-requested",
        "job:status-result",
        "job:status-failed",
        "job:list-result",
        "job:list-failed",
        "job:created",
        "job:create-failed",
        "job:ask-ok",
        "job:ask-failed",
        "job:take-ok",
        "job:take-failed",
        "job:claimed",
        "job:claim-failed",
        "job:settle-ok",
        "job:settle-failed",
        "job:cancel-ok",
        "job:cancel-failed",
        "job:register-workers-ok",
        "job:register-workers-failed",
        "job:workers-result",
        "job:workers-failed",
        "conversation:run-started",
        "conversation:tools-called",
        "conversation:tool-returned",
        "conversation:run-ended",
        "conversation:start-run",
        "conversation:start-run-ok",
        "conversation:start-run-failed",
        "conversation:call-tools",
        "conversation:call-tools-ok",
        "conversation:call-tools-failed",
        "conversation:return-tool",
        "conversation:return-tool-ok",
        "conversation:return-tool-failed",
        "conversation:end-run",
        "conversation:end-run-ok",
        "conversation:end-run-failed",
        "weave:applied",
        "smelt:settled",
        "weave:rebuild",
        "weave:rebuild-ok",
        "weave:rebuild-failed",
        "settings:theme-changed",
        "settings:line-numbers-toggled",
        "settings:locale-changed",
        "settings:hover-delay-changed",
        "bus:resume-gap",
        "session:joined",
        "session:left",
    ],
    Field(
        description="A channel no resource's scope carries, by its name: each of definitions/tables/bus/registry.ml's channels that its `audience.scoped` does not list, in the registry's order. One is read for no resource."
    ),
]


class UpdateAnnotationBodyRequest(WireModel, frozen=True):
    resource_id: Annotated[
        ResourceId, Field(alias="resourceId", description="Resource ID containing the annotation (required for O(1) Layer 3 lookup)")
    ]
    operations: Annotated[list[BodyOperation], Field(description="Array of body modification operations to apply")]


class UploadProgressStarted(WireModel, frozen=True, extra="forbid"):
    """
    The upload began.
    """

    phase: Literal["started"]
    total_bytes: Annotated[
        int | None,
        Field(
            alias="totalBytes",
            description="How many bytes the upload is: the length of its ByteSource, or of all of them together. Absent when one states none.",
        ),
    ] = None


class UploadProgressProgress(WireModel, frozen=True, extra="forbid"):
    """
    Bytes were sent.
    """

    phase: Literal["progress"]
    bytes_uploaded: Annotated[int, Field(alias="bytesUploaded", description="How many bytes are sent so far.")]
    total_bytes: Annotated[
        int | None,
        Field(
            alias="totalBytes",
            description="How many bytes the upload is: the length of its ByteSource, or of all of them together. Absent when one states none.",
        ),
    ] = None


class UploadProgressFinished(WireModel, frozen=True, extra="forbid"):
    """
    The upload ended: the resource it made, or added a representation to.
    """

    phase: Literal["finished"]
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


type UploadProgress = Annotated[
    UploadProgressStarted | UploadProgressProgress | UploadProgressFinished,
    Field(
        description="What an upload reports as it goes, told apart by `phase`: that it began, with its size when its ByteSource states one, then the bytes sent so far, then the resource they are of. An upload of several files reports them as one: its size is all of theirs, stated when every ByteSource states its own. An upload with a source that states no length reports none: a size it made up would be a size the caller could not tell from a true one.",
        discriminator="phase",
    ),
]


class UserAction(WireModel, frozen=True, extra="forbid"):
    """
    A sign-in waits for a person: open the verification page and enter the code. The code is sent here and nowhere else — in no progress line, no log record and no diagnostic.
    """

    request_id: Annotated[RequestId, Field(alias="requestId")]
    verification_uri: Annotated[str, Field(alias="verificationUri", description="The page where the person enters the code.")]
    verification_uri_complete: Annotated[
        str | None, Field(alias="verificationUriComplete", description="The page with the code already in it, when the issuer offers one.")
    ] = None
    user_code: Annotated[str, Field(alias="userCode", description="The code the person enters.")]
    expires_in_seconds: Annotated[
        int, Field(alias="expiresInSeconds", description="How long the code is good for, from when it was issued.")
    ]


class UserResponse(WireModel, frozen=True):
    """
    The authenticated principal, as this knowledge base names it.

    The `did` is the identity: it is what the bus stamps on every event, what resource creation is attributed to, and what a client must compare against to recognise its own work in the data. It is the only identifier: a row id would appear nowhere else in the system and correlate with nothing.

    The remaining fields exist to be displayed, and all of them come from the token's own claims.
    """

    did: Annotated[
        UserId,
        Field(
            description="The authenticated principal's DID: `did:web:<domain>:agents:<subject>` for an agent, whose token's `kind` claim is `agent`, and `did:web:<domain>:users:<subject>` for a person, where the subject is the issuer claim the knowledge base names its principals by (`identity.subjectClaim`)."
        ),
    ]
    email: Annotated[
        str | None, Field(description="The address the token carries, when it carries one: an agent's account need not have one.")
    ]
    name: str | None
    image: str | None
    domain: Annotated[str, Field(description="The knowledge base's domain: the authority the principal is named under.")]


type VectorStoreKind = Literal["VectorStore"]


class VectorStoreSpec(WireModel, frozen=True, extra="forbid"):
    """
    The vector store, and where it is published.
    """

    type: Annotated[str, Field(description="The vector store's driver: `qdrant`.")]
    image: Image
    resources: Resources
    port: Annotated[
        int,
        Field(
            description="The port the vector store is published on, on this machine, where every knowledge base's Smelter and Librarian reach it."
        ),
    ]


class VectorStore(WireModel, frozen=True, extra="forbid"):
    """
    The vector store the launcher runs for the knowledge bases on a machine, each knowledge base's index in collections of its own. It belongs to no knowledge base, so its document is kept in the launcher's state home, in `stack/vectors.yaml`, not in a knowledge base's repository. A knowledge base keeps its index in it by naming `shared` at `spec.vectors`.
    """

    api_version: Annotated[StackApiVersion, Field(alias="apiVersion")]
    kind: VectorStoreKind
    metadata: Metadata
    spec: VectorStoreSpec


class WeaveApplied(WireModel, frozen=True):
    """
    The payload of `weave:applied`: the Weaver has applied a resource's events to the graph up to this sequence number. Emitted after applying an event, or a batch's last event.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="The resource whose events were applied.")]
    sequence_number: Annotated[int, Field(alias="sequenceNumber", description="The resource-stream sequence of the last applied event.")]


class WeaveRebuildCommand(WireModel, frozen=True):
    """
    Bus command to rebuild the graph projection from the event log — the whole graph when resourceId is absent, one resource when present. Served by the Weaver; replaces direct rebuild access, which does not survive the Weaver's container split.
    """

    resource_id: Annotated[
        ResourceId | None,
        Field(alias="resourceId", description="When present, rebuild only this resource; otherwise clear and rebuild the entire graph."),
    ] = None
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None


class WeaverConfig(WireModel, frozen=True, extra="forbid"):
    """
    Everything a Weaver reads at boot: nothing in it is defaulted by the Weaver. The launcher writes it for the Weaver it starts, from the knowledge base's stack documents, and the Weaver reads it from the path its `--config` flag names (its image passes `/etc/xynolog/weaver.json`). Whoever starts a Weaver another way writes the same document: this schema is the contract, and a Weaver needs no launcher. Started without `--config`, or with a path that names no file, the Weaver refuses to start and says which. No secret is a value here: the graph database's password is named by the environment variable that holds it, and the Weaver's own service account is `XYNOLOG_OIDC_CLIENT_ID` and `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not this schema's is refused at boot, by its first fault (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
    """

    kb: KbIdentity
    gateway_url: Annotated[str, Field(alias="gatewayUrl", description="The URL the Weaver reaches the gateway at: its route to the bus.")]
    identity: Annotated[ServiceIdentity, Field(description="The issuer the Weaver's service account signs in at.")]
    archivist: Annotated[
        ServiceAddress,
        Field(
            description="Where the Archivist listens. The Weaver reads the record by position from it, and a resource's annotations, as its service account."
        ),
    ]
    graph: GraphConfig
    cursors_path: Annotated[CursorsPath, Field(alias="cursorsPath")]
    port: Annotated[int, Field(description="The port the Weaver answers `/health` on.")]
    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    log_format: Annotated[LogFormat, Field(alias="logFormat")]


type WeaverFoldedFollowsItem = Annotated[
    Literal["resource", "vocabulary", "principal", "conversation"],
    Field(
        description="What the stream is of. `streams` in definitions/tables/archivist/layout.ml says what a stream of each kind is called and where it is kept."
    ),
]


class WeaverFolded(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/weaver/folded.ml: the events of the record a Weaver's fold applies.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    follows: Annotated[
        list[WeaverFoldedFollowsItem],
        Field(description="The streams of the record a Weaver follows, by what they are of: every stream of each kind named."),
    ]
    events: Annotated[list[str], Field(description="Each event the Weaver's fold applies.")]


type WeaverHealthStatus = Literal["ok"]

type WeaverHealthReconcilePhase = Literal["pending", "running", "done", "failed"]


class WeaverHealthReconcileSummary(WireModel, frozen=True, extra="forbid"):
    """
    What the pass found and did.
    """

    resources_checked: Annotated[int, Field(alias="resourcesChecked", description="How many resources it checked.")]
    conversations_checked: Annotated[int, Field(alias="conversationsChecked", description="How many conversations it checked.")]
    divergent: Annotated[int, Field(description="How many of either were divergent: the graph held them otherwise than the record.")]
    healed: Annotated[int, Field(description="How many of the divergent it rebuilt.")]
    heal_failures: Annotated[
        int,
        Field(alias="healFailures", description="How many it did not heal, because the rebuild stopped at an event it could not apply."),
    ]
    orphaned: Annotated[
        int,
        Field(
            description="How many orphaned views it found: resources the catalog lists and the record holds no events for. Each is counted, and not healed."
        ),
    ]


class WeaverHealthReconcile(WireModel, frozen=True, extra="forbid"):
    """
    How far the reconcile its first sweep is followed by has got (WEAVER.md § Reconcile): the pass's `summary` when it is done, or its `error` when it failed.
    """

    phase: WeaverHealthReconcilePhase
    summary: WeaverHealthReconcileSummary | None = None
    error: Annotated[str | None, Field(description="Why it failed.")] = None


class WeaverHealth(WireModel, frozen=True, extra="forbid"):
    """
    The Weaver's health answer (WEAVER.md § Health). `status` is `ok` whenever the Weaver answers: it says nothing of whether the Weaver can reach the gateway or the graph.
    """

    status: WeaverHealthStatus
    kb: Annotated[
        KbDid,
        Field(
            description="The DID of the knowledge base it serves: the one its settings name, which that knowledge base said it is before the Weaver connected to the graph database."
        ),
    ]
    following: FollowerFollowing
    reconcile: WeaverHealthReconcile


class WeaverMessages(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/weaver/messages.ml: the words of the Weaver's refusals to start, and of the messages it logs that a reader relies on.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    boot: Annotated[
        list[WorkerMessagesBootItem],
        Field(
            description="Each refusal to start whose words are stated, written in definitions/tables/service_environment/boot_refusals.ml's `line`."
        ),
    ]
    logged: Annotated[
        list[SmelterMessagesLoggedItem], Field(description="Each message the Weaver logs that a reader of its output relies on.")
    ]


class WorkerActiveJob(WireModel, frozen=True, extra="forbid"):
    """
    The job an engine holds: which it is, of what type, and since when.
    """

    job_id: Annotated[JobId, Field(alias="jobId")]
    type: JobType
    since: Annotated[str, Field(description="When it was handed the job.")]


class WorkerAnswerFormatsFormatsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="A motivation a `mark` job takes, or `count`.")]
    about: Annotated[str, Field(description="What an element is, in prose.")]
    element: Annotated[JsonValue, Field(description="The JSON Schema of one element of the answer.")]


class WorkerAnswerFormats(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/worker/answer_formats.ml: the element of the array each kind of detection asks a model for.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    formats: list[WorkerAnswerFormatsFormatsItem]


class WorkerKnowledgeBaseConfigIdentity(WireModel, frozen=True, extra="forbid"):
    """
    Where the worker signs in for this knowledge base, and as which client.
    """

    issuer: Annotated[str, Field(description="The issuer URL, exactly as tokens carry it in `iss`.")]
    client_id: Annotated[
        str,
        Field(
            alias="clientId",
            description="The client the issuer holds the public half of the worker's key on: the worker's account at this knowledge base. What the worker is called there is the `name` the issuer puts in that account's token.",
        ),
    ]


class WorkerModelEngineConfig(WireModel, frozen=True, extra="forbid"):
    """
    An engine a worker runs that has a model: which it is, the jobs the worker claims to do with it, and where its provider is reached.
    """

    engine: Engine
    jobs: Annotated[
        list[JobFilter],
        Field(
            description="The jobs the worker claims to do with this engine, as a claim names them (`job:claim`'s `accepts`): it claims with these filters and no other. None is for an anchored text, which the worker refuses at boot (definitions/tables/worker/messages.ml's `text-by-a-model`)."
        ),
    ]
    base_url: Annotated[str, Field(alias="baseUrl", description="The address the provider's API is reached at.")]
    api_key_env: Annotated[
        str | None,
        Field(
            alias="apiKeyEnv",
            description="The environment variable holding the provider's API key, for a provider that takes one (definitions/tables/inference/provider_keys.ml): required for one that always does.",
        ),
    ] = None


class WorkerReaderEngineConfig(WireModel, frozen=True, extra="forbid"):
    """
    An engine a worker runs that reads files for their text, with the programs its image carries. It has no model, and so no provider, address or key (`contract/WORKER-SERVICE.md` § Giving a resource its text).
    """

    reads: Annotated[
        list[DerivedTextMediaType],
        Field(
            description="The types of file it reads. The worker claims, for each, the jobs that yield the anchored text of a file of that type, and with this engine no other job."
        ),
    ]


type WorkerEngineConfig = Annotated[
    WorkerModelEngineConfig | WorkerReaderEngineConfig,
    Field(
        description="One engine a worker runs: a model, or the programs that read files for their text. The two share no member: an entry that states `reads` is one that reads files, and any other has a model."
    ),
]


class WorkerKnowledgeBaseConfig(WireModel, frozen=True, extra="forbid"):
    """
    One knowledge base a worker does jobs for: which it is, where its gateway is, the account the worker signs in as there, and the engines it offers it. The worker signs in, confirms the knowledge base and claims at each knowledge base apart from every other.
    """

    domain: Annotated[
        str,
        Field(
            description="The knowledge base's did:web domain, as it answers `browse:kb-requested`: which knowledge base this is. The worker confirms it there before it claims, and refuses a knowledge base that answers another domain, or none."
        ),
    ]
    gateway_url: Annotated[
        str,
        Field(
            alias="gatewayUrl",
            description="The URL the worker reaches the knowledge base's gateway at: its route to the bus and to a resource's bytes, and the only address of the knowledge base it holds.",
        ),
    ]
    identity: WorkerKnowledgeBaseConfigIdentity
    engines: Annotated[
        list[WorkerEngineConfig],
        Field(
            description="The engines the worker offers this knowledge base, and the jobs it does with each: its own choice, on its own providers' keys. It claims each engine's jobs there for it, so a job no engine here is used for is not claimed at this knowledge base."
        ),
    ]


class WorkerConfig(WireModel, frozen=True, extra="forbid"):
    """
    Everything a worker reads at boot: nothing in it is defaulted by the worker. The launcher writes one for each worker of the machine, from the knowledge bases that worker is switched on for: each local one as its start places it, from its stack documents, and each added by `xynolog worker kb add`. The models are the worker's own where the machine defines it, and the knowledge base's where that does. The worker reads it from the path its `--config` flag names (its image passes `/etc/xynolog/worker.json`). Whoever starts a worker another way writes the same document: this schema is the contract, and a worker needs no launcher. Started without `--config`, or with a path that names no file, the worker refuses to start and says which. No secret is a value here: a provider's key is named by the environment variable that holds it, and the key the worker signs in with at every knowledge base is `XYNOLOG_OIDC_CLIENT_KEY` in its environment, an RSA private key; each knowledge base names the client that holds its public half there. A document that is not this schema's is refused at boot, by its first fault (definitions/tables/service_environment/boot_refusals.ml's `invalid`).
    """

    knowledge_bases: Annotated[
        list[WorkerKnowledgeBaseConfig],
        Field(
            alias="knowledgeBases",
            description="The knowledge bases this worker does jobs for. At each it signs in, confirms which knowledge base it reached and claims for its engines, apart from every other: one knowledge base's trouble stops that knowledge base's work alone (`contract/WORKER-SERVICE.md` § Knowledge bases). No two name one `domain`, which the worker refuses at boot.",
        ),
    ]
    model_catalogue: Annotated[
        str,
        Field(
            alias="modelCatalogue",
            description="The path of a model catalogue file: what each model of a provider can take, for the providers whose own APIs do not say (`google`, `openai`, `together`). A worker with an engine of one of those providers refuses to start where the file cannot be read, and where it states nothing of that engine's model. A worker with no such engine does not read it.",
        ),
    ]
    port: Annotated[int, Field(description="The port the worker answers `/health` on.")]
    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    log_format: Annotated[LogFormat, Field(alias="logFormat")]


class WorkerEngineHealth(WireModel, frozen=True, extra="forbid"):
    """
    One engine at one knowledge base: which it is, the jobs it claims, and what its claims can say of themselves (WORKER-CONTRACT V1).
    """

    engine: Annotated[
        Engine | None, Field(description="The provider and model. Absent for one that reads files for their text, which has none.")
    ] = None
    jobs: Annotated[list[JobFilter], Field(description="The jobs it takes, as it is listed with them where it claims.")]
    last_queued_event_at: Annotated[
        str | None, Field(alias="lastQueuedEventAt", description="When it last heard of a job that waits, one it takes or not, or null.")
    ]
    last_claim_at: Annotated[
        str | None,
        Field(alias="lastClaimAt", description="When it was last given a job, or null. A claim answered with none pending is not one."),
    ]
    last_finished_at: Annotated[str | None, Field(alias="lastFinishedAt", description="When a job it held last settled, or null.")]
    last_activity_at: Annotated[str | None, Field(alias="lastActivityAt", description="When it was last active, or null.")]
    active_job: Annotated[WorkerActiveJob | None, Field(alias="activeJob", description="The job it holds, or null.")]
    jobs_completed: Annotated[int, Field(alias="jobsCompleted", description="How many jobs it has completed since the service started.")]


class WorkerGenerationChoicesTasksItem(WireModel, frozen=True, extra="forbid"):
    value: Annotated[str, Field(description="What the job states.")]
    label: Annotated[str, Field(description="What a client calls it, where it offers it.")]
    asks: Annotated[str, Field(description="What the model is asked for, in prose.")]


class WorkerGenerationChoicesStructuresItem(WireModel, frozen=True, extra="forbid"):
    value: Annotated[str, Field(description="What the job states.")]
    label: Annotated[str, Field(description="What a client calls it, where it offers it.")]
    asks: Annotated[str, Field(description="What the model is asked for, in prose.")]


class WorkerGenerationChoices(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/worker/generation_choices.ml: the values of a generation's `task` and `structure` a worker has words of its own for.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    tasks: Annotated[list[WorkerGenerationChoicesTasksItem], Field(description="The values of GenerationJobRequest's `task`, in order.")]
    unset_task: Annotated[str, Field(alias="unsetTask", description="The one of `tasks` a job that states no `task` is given.")]
    structures: Annotated[
        list[WorkerGenerationChoicesStructuresItem],
        Field(description="The values of GenerationJobRequest's `structure`, in order. A job that states none is asked for none."),
    ]


type WorkerHealthStatus = Literal["ok"]

type WorkerKnowledgeBaseHealthState = Annotated[
    Literal["starting", "working", "refused"],
    Field(
        description="`starting`: signing in, opening its stream, confirming it, or waiting to start again. `working`: confirmed, its engines claiming. `refused`: refused, until the service is started again."
    ),
]


class WorkerKnowledgeBaseHealth(WireModel, frozen=True, extra="forbid"):
    """
    One knowledge base the worker serves, as its health says it. `did` and `engines` are there while it is `working`, and only then.
    """

    domain: Annotated[str, Field(description="The entry's `domain`.")]
    state: WorkerKnowledgeBaseHealthState
    did: Annotated[str | None, Field(description="The agent's DID at this knowledge base, as its gateway named it.")] = None
    engines: Annotated[list[WorkerEngineHealth] | None, Field(description="One entry for each of the entry's engines, in its order.")] = (
        None
    )


class WorkerHealth(WireModel, frozen=True, extra="forbid"):
    """
    The Worker service's health answer (WORKER-SERVICE H1). It answers only once a knowledge base of its document is confirmed, so a 200 means it is working somewhere.
    """

    status: WorkerHealthStatus
    knowledge_bases: Annotated[
        list[WorkerKnowledgeBaseHealth],
        Field(alias="knowledgeBases", description="One entry for each of the document's `knowledgeBases`, in its order."),
    ]


class WorkerMessagesJob(WireModel, frozen=True, extra="forbid"):
    """
    How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's motivation, and `{yields}` what a yield job yields.
    """

    mark: str
    yield_: Annotated[str, Field(alias="yield")]


class WorkerMessagesErrorsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    error: Annotated[
        str,
        Field(
            description="The error. `{job}` in it is the job, as `job` names it. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."
        ),
    ]


class WorkerMessagesFactoryItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    refused: Annotated[
        str,
        Field(description="The refusal. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."),
    ]


class WorkerMessagesDetailsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    detail: Annotated[
        str,
        Field(description="The detail. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."),
    ]


class WorkerMessagesWaitsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    said: Annotated[
        str,
        Field(
            description="The wait, as the refusal stated it. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."
        ),
    ]


class WorkerMessagesSaidItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    said: Annotated[
        str,
        Field(description="The words. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies."),
    ]


class WorkerMessagesStopDetailsItem(WireModel, frozen=True, extra="forbid"):
    name: Annotated[str, Field(description="The situation's name.")]
    situation: Annotated[str, Field(description="When it is written, and what fills each `{name}` of its text.")]
    said: Annotated[
        str, Field(description="The part. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies.")
    ]


class WorkerMessages(WireModel, frozen=True, extra="forbid"):
    """
    definitions/tables/worker/messages.ml: the words of a Worker service's refusals to start, of the errors it fails a job with, of the refusals of the factory that makes an engine's client, and of the messages it logs that a reader relies on.
    """

    comment: Annotated[str, Field(alias="$comment", description="The rule the table states, in prose.")]
    boot: Annotated[
        list[WorkerMessagesBootItem],
        Field(description="Each refusal to start, written in definitions/tables/service_environment/boot_refusals.ml's `line`."),
    ]
    job: WorkerMessagesJob
    errors: Annotated[
        list[WorkerMessagesErrorsItem],
        Field(description="Each error a job is failed with that is the worker's own: the `error` of its `job:settle`."),
    ]
    factory: Annotated[
        list[WorkerMessagesFactoryItem],
        Field(
            description="Each refusal of the factory that makes an engine's client, which a service's refusal to start carries as its `{refused}`."
        ),
    ]
    details: Annotated[list[WorkerMessagesDetailsItem], Field(description="Each `{detail}` of `unreadable`.")]
    waits: Annotated[list[WorkerMessagesWaitsItem], Field(description="Each `{said}` of `wait-stated`.")]
    said: Annotated[
        list[WorkerMessagesSaidItem],
        Field(
            description="Each hole of an error that has words of its own: the `{source}` of an error of learning a model's limits, by provider, and the `{said}` of `pdf-cut-off` and `pdf-uncompiled`, where the compiler had none."
        ),
    ]
    stop_details: Annotated[
        list[WorkerMessagesStopDetailsItem],
        Field(
            alias="stopDetails",
            description="Each part of the `{why}` of `withheld` and of `generation-failed`, in the order of its rows: a part is there where its `situation` holds, and `{why}` is empty where none does.",
        ),
    ]
    logged: Annotated[
        list[SmelterMessagesLoggedItem],
        Field(
            description="Each message a Worker service logs that a reader of its output relies on, among them what its inference drivers and its limits answers log, which a Librarian logs too."
        ),
    ]


type WorkerPoolKind = Literal["WorkerPool"]


class WorkerPoolSpecWorker(WireModel, frozen=True, extra="forbid"):
    """
    What each worker of this machine runs, whoever defines it.
    """

    image: Image
    resources: Resources


class WorkerPoolSpecWorkersItem(WireModel, frozen=True, extra="forbid"):
    """
    A worker.
    """

    name: Annotated[WorkerName, Field(description="What it is called. `local` is each knowledge base's own.")]
    providers: Annotated[dict[InferenceProvider, Provider], Field(description="Each provider an engine names, and how it is reached.")]
    jobs: JobEngines


class WorkerPoolSpec(WireModel, frozen=True, extra="forbid"):
    """
    How each worker runs, and the workers this machine provides.
    """

    log_level: Annotated[LogLevel, Field(alias="logLevel")]
    worker: WorkerPoolSpecWorker
    workers: Annotated[
        list[WorkerPoolSpecWorkersItem] | None,
        Field(
            description="The workers this machine provides, each with models of its own, the same at every knowledge base. Absent: there are only those the knowledge bases define. The launcher refuses a name stated twice here or defined by a knowledge base on this machine, an engine whose provider the worker states none of, and a worker with no engine."
        ),
    ] = None


class WorkerPool(WireModel, frozen=True, extra="forbid"):
    """
    The workers that do knowledge bases' jobs on one machine: how each runs, and those the machine itself provides. They are shared, not any knowledge base's, so their document is kept in the launcher's state home, in `stack/workers.yaml`, not in a knowledge base's repository. A knowledge base's Inference documents define the others: `local`, which does its jobs with the one its stack starts on, and one for each other document that gives a job an engine and whose name a worker can have, called by that name. Each worker is a process and an account of its own, and serves the knowledge bases it is switched on for. A worker needs only the Gateway, and an account of its own at each knowledge base's issuer.
    """

    api_version: Annotated[StackApiVersion, Field(alias="apiVersion")]
    kind: WorkerPoolKind
    metadata: Metadata
    spec: WorkerPoolSpec


class WorkerVitals(WireModel, frozen=True, extra="forbid"):
    """
    What a worker can say of itself at any moment (contract/WORKER-CONTRACT.md V1): what a worker's claims hand it as `vitals`, and what the worker service answers of each engine beside the engine and its jobs (definitions/schemas/worker/worker_engine_health.ml).
    """

    last_queued_event_at: Annotated[
        str | None, Field(alias="lastQueuedEventAt", description="When it last heard of a job that waits, one it takes or not, or null.")
    ]
    last_claim_at: Annotated[
        str | None,
        Field(alias="lastClaimAt", description="When it was last given a job, or null. A claim answered with none pending is not one."),
    ]
    last_finished_at: Annotated[str | None, Field(alias="lastFinishedAt", description="When a job it held last settled, or null.")]
    last_activity_at: Annotated[str | None, Field(alias="lastActivityAt", description="When it was last active, or null.")]
    active_job: Annotated[WorkerActiveJob | None, Field(alias="activeJob", description="The job it holds, or null.")]
    jobs_completed: Annotated[int, Field(alias="jobsCompleted", description="How many jobs it has completed since the service started.")]


class WorkersAddParams(WireModel, frozen=True, extra="forbid"):
    """
    workers.add's params: a worker's name, and the models it is given. The launcher writes both into this machine's WorkerPool document, where a person can change them.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    name: Annotated[
        WorkerName,
        Field(
            description="What the new worker is called. A name that a worker of this machine has, or one a knowledge base here defines, is refused."
        ),
    ]
    inference: Annotated[RootsInitParamsInference, Field(description="The provider of its models.")]
    model: Annotated[
        str | None, Field(description="The model it does each job with. Absent: the one roots.init binds for the provider.")
    ] = None


class WorkersGiveParams(WireModel, frozen=True, extra="forbid"):
    """
    workers.give's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    name: Annotated[WorkerName, Field(description="The worker to switch on.")]
    target: LocalTarget


class WorkersListParams(WireModel, frozen=True, extra="forbid"):
    """
    workers.list's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]


class WorkersListResult(WireModel, frozen=True, extra="forbid"):
    """
    The workers this machine can run: those its WorkerPool document states, and those the knowledge bases registered here define.
    """

    workers: Annotated[list[MachineWorker], Field(description="Each worker once: local first, then the others by name.")]


class WorkersRemoveParams(WireModel, frozen=True, extra="forbid"):
    """
    workers.remove's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    name: Annotated[
        WorkerName,
        Field(
            description="The worker to remove: one this machine's document states. One a knowledge base defines is switched off with workers.withdraw."
        ),
    ]


class WorkersWithdrawParams(WireModel, frozen=True, extra="forbid"):
    """
    workers.withdraw's params.
    """

    api_version: Annotated[ApiVersion, Field(alias="apiVersion", description="The version of the control API the request is written to.")]
    name: Annotated[WorkerName, Field(description="The worker to switch off.")]
    target: LocalTarget


class YieldAddTurnCommand(WireModel, frozen=True):
    """
    Bus command to add a turn whose message is a resource the knowledge base already holds. A message that is not there yet is uploaded with its turn, at `PUT /conversations/{conversationId}/turns/{turnId}`.
    """

    conversation_id: Annotated[ConversationId, Field(alias="conversationId")]
    turn_id: Annotated[TurnId, Field(alias="turnId")]
    prior_turn_id: Annotated[
        TurnId | None,
        Field(
            alias="priorTurnId",
            description="The turn this one comes after. Absent for a turn that comes after none: the conversation's first, or a second beginning of it.",
        ),
    ] = None
    resource_id: Annotated[ResourceId, Field(alias="resourceId", description="The resource that is the turn's message.")]
    run_id: Annotated[
        RunId | None,
        Field(alias="runId", description="The run of a model that made the message. The turn ends it. Absent when no run did."),
    ] = None
    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None


class YieldCloneCreateCommand(WireModel, frozen=True):
    """
    Bus command to create a cloned resource from a clone token. The copy's bytes are a file of the working tree BEFORE this command is emitted, because bytes never travel over the bus — the command carries the storage coordinates, never content. A copy whose bytes are uploaded is made by the upload, which carries the token.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    token: str
    name: Annotated[str, Field(description="What the copy is called. Not empty, and at most 1024 code points.")]
    storage_uri: Annotated[
        str,
        Field(
            alias="storageUri",
            description="Where the caller already wrote the clone's bytes — an instruction, not a copy of the stored fact (that lives on the clone's display). It names a file that is there already and that no resource holds, by whatever name of the place, though the file be gone. Working-tree URI, only file:// is supported.",
        ),
    ]
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    byte_size: Annotated[int, Field(alias="byteSize")]
    format: ContentFormat
    archive_original: Annotated[bool | None, Field(alias="archiveOriginal")] = None


class YieldedResource(WireModel, frozen=True):
    """
    The resource a yield command wrote, by its id.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class YieldCloneCreated(WireModel, frozen=True):
    """
    Success response after creating a cloned resource.
    """

    response: YieldedResource


class YieldClonePersistCommand(WireModel, frozen=True):
    """
    Command: take a clone's file, which is in the working tree already, into the record and append `yield:cloned`.

    The INNER half of the clone flow. `yield:clone-create` reaches the CloneTokenManager, which alone can validate the token and read the source's entity types; it then emits this so the Stower — the only appendEvent caller — writes the domain event.

    Distinct from `yield:create` because a clone is a distinct operation, not a creation with an extra field. It REQUIRES a parent, and that requirement is what a separate command expresses: an optional `parentResourceId` on the create command could not say that a clone without a parent is not a clone. `ResourceClonedPayload` requires it for the same reason.

    Generated resources are NOT clones: they carry provenance in `generatedFrom` and stay on `yield:create`.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Injected by the gateway from the authenticated principal; never supplied by a wire caller."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    name: Annotated[str, Field(description="What the copy is called. Not empty, and at most 1024 code points.")]
    storage_uri: Annotated[
        str,
        Field(
            alias="storageUri",
            description="The caller's instruction for WHERE the bytes are: a file that is there already and that no resource holds, by whatever name of the place, though the file be gone. The stored location lives on the clone's display, the one home of a storage URI.",
        ),
    ]
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    byte_size: Annotated[int, Field(alias="byteSize")]
    format: ContentFormat
    language: str | None = None
    entity_types: Annotated[
        list[str] | None,
        Field(
            alias="entityTypes",
            description="Inherited from the source resource by the CloneTokenManager, which is the only party that knows the token is valid.",
        ),
    ] = None
    parent_resource_id: Annotated[
        ResourceId,
        Field(
            alias="parentResourceId",
            description="The resource this one is cloned FROM. Required: it is what makes this a clone rather than a creation.",
        ),
    ]


class YieldClonePersistOk(WireModel, frozen=True):
    """
    Success reply after cloning a resource, matched to the originating command by correlationId.
    """

    response: Annotated[YieldedResource, Field(description="The clone's identity — a new resource, distinct from its parent.")]


class YieldCloneResourceRequest(WireModel, frozen=True):
    """
    Bus command to request cloning a resource using a clone token.
    """

    token: str


class YieldCloneTokenRequest(WireModel, frozen=True):
    """
    Bus command to request a clone token for a resource.
    """

    resource_id: Annotated[ResourceId, Field(alias="resourceId")]


class YieldCreateCommandGeneratedFrom(WireModel, frozen=True):
    resource_id: Annotated[ResourceId | None, Field(alias="resourceId")] = None
    annotation_id: Annotated[AnnotationId | None, Field(alias="annotationId")] = None


class YieldCreateCommand(WireModel, frozen=True):
    """
    Bus command to create a yielded resource in the knowledge base. Who made it and who asked for it are never sent: the knowledge base derives `generator`, `creator` and `wasAttributedTo` from the verified emitter and the cited job.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    job_id: Annotated[
        JobId | None,
        Field(
            alias="jobId",
            description="The job this resource is made for, of which it is the one resource. The knowledge base takes it from the job's holder alone, and records whoever the job is for as who asked for it. Absent when the sender makes it on their own account.",
        ),
    ] = None
    attempt: Annotated[
        JobAttempt | None,
        Field(description="The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without."),
    ] = None
    name: Annotated[str, Field(description="What the resource is called. Not empty, and at most 1024 code points.")]
    storage_uri: Annotated[
        str,
        Field(
            alias="storageUri",
            description="The caller's instruction for WHERE the bytes are — not a copy of the stored fact. The stored location lives on the resource's display (`Representation.storageUri`), which is its single home; this field is the message that puts it there. It names a file that is there already and that no resource holds, by whatever name of the place, though the file be gone. Working-tree URI, only file:// is supported (e.g. file://docs/overview.md).",
        ),
    ]
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    byte_size: Annotated[int, Field(alias="byteSize")]
    format: ContentFormat
    language: str | None = None
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    is_draft: Annotated[bool | None, Field(alias="isDraft")] = None
    generated_from: Annotated[YieldCreateCommandGeneratedFrom | None, Field(alias="generatedFrom")] = None
    generation_prompt: Annotated[str | None, Field(alias="generationPrompt")] = None
    originated_from: Annotated[
        ResourceOrigin | None,
        Field(
            alias="originatedFrom",
            description="The address the content came from and how it was learned. Absent when the emitter knows none.",
        ),
    ] = None


class YieldCreateOk(WireModel, frozen=True):
    """
    Success reply after creating a yielded resource, matched to the originating command by correlationId.
    """

    response: Annotated[YieldedResource, Field(description="The created resource's identity.")]


type YieldJobRequest = Annotated[
    GenerationJobRequest | AnchoredTextJobParams,
    Field(
        description="What a `yield` job is asked to make, as everybody is told it, told apart by what it `yields`: all of its parameters but the `context` a resource is made from.",
        discriminator="yields",
    ),
]

type YieldJobResult = Annotated[
    YieldJobDone | AnchoredTextJobDone | JobDeclined,
    Field(
        description="What the holder of a `yield` job says of it once it is done: how its resource was written, what became of the anchored text it was to add, or a decline. None names its kind: each is told by what it alone carries, a decline by `declined`."
    ),
]


class YieldUpdateCommand(WireModel, frozen=True):
    """
    Bus command to record new bytes of a resource's display.
    """

    user_id: Annotated[
        UserId | None,
        Field(alias="_userId", description="Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this."),
    ] = None
    instrument: Annotated[
        list[Instrument] | None,
        Field(
            description="What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it."
        ),
    ] = None
    resource_id: Annotated[ResourceId, Field(alias="resourceId")]
    storage_uri: Annotated[
        str,
        Field(
            alias="storageUri",
            description="Where the new bytes are: the place of the resource's display, which an update leaves where it is. Any other is refused. Working-tree URI, only file:// is supported (e.g. file://docs/overview.md).",
        ),
    ]
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    byte_size: Annotated[int, Field(alias="byteSize")]


class YieldUpdateOk(WireModel, frozen=True):
    """
    Success reply after updating a yielded resource, matched to the originating command by correlationId.
    """

    response: Annotated[YieldedResource, Field(description="The updated resource's identity.")]
