# Generated from the model of each table of protocol/specs/src, its schemas, its OpenAPI documents and its conformance corpus; do not edit.
# Regenerate: make generate (codegen/lib/loaders/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""Protocol's printed tree, read into xynolog's types: each table as its type, each schema by its
`$id` and each OpenAPI document as the JSON it is, and each suite of the conformance corpus, its
cases by name. Each function reads the tree at `root`, where a test suite lays it.
"""

from __future__ import annotations

from collections.abc import Callable, Mapping
from pathlib import Path
from types import MappingProxyType
from typing import Annotated, Final, Literal

from pydantic import Field, JsonValue
from xynolog.model import WireModel
from xynolog.types import (
    ArchivistDefaultEntityTypes,
    ArchivistDerived,
    ArchivistLayout,
    ArchivistMessages,
    BusReplyBounds,
    ClientConnectionStates,
    ClientOptionDefaults,
    ClientRefresh,
    ClientTesting,
    ControlCli,
    ControlRpcCodes,
    ControlServiceGroups,
    DispatcherMessages,
    EmbeddingRequests,
    ErrorsCodes,
    GatewayMediaToken,
    GatewayMessages,
    GatewayResponseHeaders,
    GraphSchema,
    IdentifiersKinds,
    InferenceProviderKeys,
    JobsBudgets,
    JobsStorage,
    LibrarianAnswerFormats,
    LibrarianFollowed,
    LibrarianMessages,
    LibrarianPlaces,
    McpTools,
    MediaTypesRegistry,
    PrincipalsRoles,
    RetryRules,
    SdkTelemetryTelemetry,
    ServiceEnvironmentBootRefusals,
    ServiceEnvironmentVariables,
    ServiceTelemetryLogLines,
    ServiceTelemetryMessages,
    ServiceTelemetryTelemetry,
    SessionOauth,
    SignInStoreNames,
    SignInStoreOwnerOnly,
    SmelterApplied,
    SmelterMessages,
    StewardFollowed,
    StewardRules,
    StewardWords,
    WeaverFolded,
    WeaverMessages,
    WorkerAnswerFormats,
    WorkerGenerationChoices,
    WorkerMessages,
)

from xynolog_protocol_data._printed import read_cases, read_json, read_model

__all__ = [
    "AnnotationsBuilderCasesCasesItem",
    "AnnotationsBuilderCasesMotivation",
    "AnnotationsBuilderCasesPdfBuilt",
    "AnnotationsBuilderCasesPdfRefused",
    "AnnotationsBuilderCasesResourcesItem",
    "AnnotationsBuilderCasesSpan",
    "AnnotationsBuilderCasesTable",
    "AnnotationsBuilderCasesTextBuilt",
    "AnnotationsBuilderCasesTextRefused",
    "AnnotationsBuilderCasesUnstated",
    "AnnotationsIdCasesCasesItem",
    "AnnotationsIdCasesDerived",
    "AnnotationsIdCasesMotivation",
    "AnnotationsIdCasesRefused",
    "AnnotationsIdCasesTable",
    "AnnotationsMediaFragmentCasesFound",
    "AnnotationsMediaFragmentCasesReadItem",
    "AnnotationsMediaFragmentCasesRegion",
    "AnnotationsMediaFragmentCasesTable",
    "AnnotationsMediaFragmentCasesUnit",
    "AnnotationsMediaFragmentCasesWrittenItem",
    "AnnotationsPdfFragmentCasesPdfCoordinate",
    "AnnotationsPdfFragmentCasesReadItem",
    "AnnotationsPdfFragmentCasesRefused",
    "AnnotationsPdfFragmentCasesTable",
    "AnnotationsPdfFragmentCasesWritten",
    "AnnotationsPdfFragmentCasesWrittenItem",
    "AnnotationsPdfLocateCasesCasesItem",
    "AnnotationsPdfLocateCasesClaimsItem",
    "AnnotationsPdfLocateCasesLanded",
    "AnnotationsPdfLocateCasesLandingItem",
    "AnnotationsPdfLocateCasesPdfCoordinate",
    "AnnotationsPdfLocateCasesSpan",
    "AnnotationsPdfLocateCasesTable",
    "AnnotationsReaderCasesCasesItem",
    "AnnotationsReaderCasesReads",
    "AnnotationsReaderCasesTable",
    "AnnotationsReconcileCasesCasesItem",
    "AnnotationsReconcileCasesTable",
    "AnnotationsRegionCasesCircle",
    "AnnotationsRegionCasesPointsItem",
    "AnnotationsRegionCasesPolygon",
    "AnnotationsRegionCasesRect",
    "AnnotationsRegionCasesShape",
    "AnnotationsRegionCasesShapesItem",
    "AnnotationsRegionCasesTable",
    "AnnotationsRegionCasesWrittenItem",
    "AnnotationsSvgSizeCasesCasesItem",
    "AnnotationsSvgSizeCasesSize",
    "AnnotationsSvgSizeCasesTable",
    "AnnotationsTextUnderCasesAnswered",
    "AnnotationsTextUnderCasesCasesItem",
    "AnnotationsTextUnderCasesPdfCoordinate",
    "AnnotationsTextUnderCasesRefused",
    "AnnotationsTextUnderCasesTable",
    "ArchivistAcceptCasesAnswer",
    "ArchivistAcceptCasesCasesItem",
    "ArchivistAcceptCasesDescribed",
    "ArchivistAcceptCasesGiven",
    "ArchivistAcceptCasesRefused",
    "ArchivistAcceptCasesRepresentationNotAcceptableCode",
    "ArchivistAcceptCasesRepresentationRel",
    "ArchivistAcceptCasesRepresentationsItem",
    "ArchivistAcceptCasesTable",
    "ArchivistAskCasesAsked",
    "ArchivistAskCasesCasesItem",
    "ArchivistAskCasesComesTo",
    "ArchivistAskCasesRecorded",
    "ArchivistAskCasesRecordedItem",
    "ArchivistAskCasesRefused",
    "ArchivistAskCasesTable",
    "ArchivistConversationFileCasesGivenItem",
    "ArchivistConversationFileCasesGivenTextKind",
    "ArchivistConversationFileCasesMessagesItem",
    "ArchivistConversationFileCasesTable",
    "ArchivistEventRuleCasesCasesItem",
    "ArchivistEventRuleCasesComesTo",
    "ArchivistEventRuleCasesConversation",
    "ArchivistEventRuleCasesMisfit",
    "ArchivistEventRuleCasesTable",
    "ArchivistEventRuleCasesView",
    "ArchivistEventRuleCasesVocabulary",
    "ArchivistExampleCasesCasesItem",
    "ArchivistExampleCasesContentItem",
    "ArchivistExampleCasesConversationsItem",
    "ArchivistExampleCasesDerivedItem",
    "ArchivistExampleCasesFilesItem",
    "ArchivistExampleCasesTable",
    "ArchivistLeanAskCasesArchivistAskCasesAsked",
    "ArchivistLeanAskCasesArchivistAskCasesComesTo",
    "ArchivistLeanAskCasesArchivistAskCasesRecordedItem",
    "ArchivistLeanAskCasesCasesItem",
    "ArchivistLeanAskCasesRecorded",
    "ArchivistLeanAskCasesRefused",
    "ArchivistLeanAskCasesTable",
    "ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo",
    "ArchivistLeanEventRuleCasesCasesItem",
    "ArchivistLeanEventRuleCasesConversation",
    "ArchivistLeanEventRuleCasesMisfit",
    "ArchivistLeanEventRuleCasesTable",
    "ArchivistLeanEventRuleCasesView",
    "ArchivistLeanEventRuleCasesVocabulary",
    "ArchivistShardCasesCasesItem",
    "ArchivistShardCasesTable",
    "BusAnswerCasesAnswers",
    "BusAnswerCasesBusFrame",
    "BusAnswerCasesCasesItem",
    "BusAnswerCasesFails",
    "BusAnswerCasesHandled",
    "BusAnswerCasesOperationName",
    "BusAnswerCasesRaises",
    "BusAnswerCasesTable",
    "BusEventIdCasesBusFrame",
    "BusEventIdCasesCasesItem",
    "BusEventIdCasesEphemeral",
    "BusEventIdCasesId",
    "BusEventIdCasesPersisted",
    "BusEventIdCasesReply",
    "BusEventIdCasesTable",
    "BusFrameCasesBusFrame",
    "BusFrameCasesCasesItem",
    "BusFrameCasesDelivered",
    "BusFrameCasesFrameRefusalReason",
    "BusFrameCasesFrameRefused",
    "BusFrameCasesLineRefused",
    "BusFrameCasesPayload",
    "BusFrameCasesRequest",
    "BusFrameCasesTable",
    "BusFrameCasesTold",
    "BusLogCasesCasesItem",
    "BusLogCasesTable",
    "BusRegistryAudience",
    "BusRegistryBusRegistryDocs",
    "BusRegistryBusRegistryKind",
    "BusRegistryChannelOrder",
    "BusRegistryChannelsItem",
    "BusRegistryComment",
    "BusRegistryDoc",
    "BusRegistryDocs",
    "BusRegistryEffect",
    "BusRegistryEmpty",
    "BusRegistryEnvelope",
    "BusRegistryEventNameItem",
    "BusRegistryInProcess",
    "BusRegistryInstrument",
    "BusRegistryKind",
    "BusRegistryLeadItem",
    "BusRegistryMayEmit",
    "BusRegistryObject",
    "BusRegistryOperationsItem",
    "BusRegistryRolesItem",
    "BusRegistrySchema",
    "BusRegistrySection",
    "BusRegistryServiceTelemetryTelemetryServicesItem",
    "BusRegistryStamps",
    "BusRegistryStoredEvent",
    "BusRegistryStream",
    "BusRegistryTable",
    "BusRegistryTakesNoneItem",
    "BusRegistryTrace",
    "BusRegistryVoid",
    "ClientClockCasesCasesItem",
    "ClientClockCasesCounted",
    "ClientClockCasesGiven",
    "ClientClockCasesItemStepsItem",
    "ClientClockCasesObject",
    "ClientClockCasesPass",
    "ClientClockCasesPassPass",
    "ClientClockCasesStepsItem",
    "ClientClockCasesSubject",
    "ClientClockCasesTable",
    "ClientRegistryTable",
    "ClientShapeCasesCasesItem",
    "ClientShapeCasesFrameRefusalReason",
    "ClientShapeCasesShapeAccepted",
    "ClientShapeCasesShapeRefused",
    "ClientShapeCasesTable",
    "ClientStateUnitsAnswer",
    "ClientStateUnitsAnswerSearch",
    "ClientStateUnitsAnswers",
    "ClientStateUnitsBusDestroyed",
    "ClientStateUnitsCasesItem",
    "ClientStateUnitsCorrelationId",
    "ClientStateUnitsCorrelationIdObject",
    "ClientStateUnitsDeliver",
    "ClientStateUnitsDispose",
    "ClientStateUnitsEnded",
    "ClientStateUnitsExpect",
    "ClientStateUnitsFixtures",
    "ClientStateUnitsHeard",
    "ClientStateUnitsHeardItem",
    "ClientStateUnitsInvoke",
    "ClientStateUnitsMadeValue",
    "ClientStateUnitsNothingSent",
    "ClientStateUnitsObject",
    "ClientStateUnitsPass",
    "ClientStateUnitsReopen",
    "ClientStateUnitsSay",
    "ClientStateUnitsSearched",
    "ClientStateUnitsSentCount",
    "ClientStateUnitsSentPayloads",
    "ClientStateUnitsStepsItem",
    "ClientStateUnitsStepsItemPass",
    "ClientStateUnitsTable",
    "ClientStateUnitsTransport",
    "ClientSurfaceBy",
    "ClientSurfaceByMember",
    "ClientSurfaceByParameter",
    "ClientSurfaceCallback",
    "ClientSurfaceCancels",
    "ClientSurfaceCasesItem",
    "ClientSurfaceClockItem",
    "ClientSurfaceConstant",
    "ClientSurfaceContent",
    "ClientSurfaceDecided",
    "ClientSurfaceEmit",
    "ClientSurfaceFixtures",
    "ClientSurfaceFunction",
    "ClientSurfaceGateway",
    "ClientSurfaceGives",
    "ClientSurfaceGivesValue",
    "ClientSurfaceHanded",
    "ClientSurfaceIn",
    "ClientSurfaceItemMembersItem",
    "ClientSurfaceItemValueSchema",
    "ClientSurfaceItemVia",
    "ClientSurfaceItems",
    "ClientSurfaceLocal",
    "ClientSurfaceMembersItem",
    "ClientSurfaceMethodsItem",
    "ClientSurfaceModulesItem",
    "ClientSurfaceModulesItemMembersItem",
    "ClientSurfaceModulesItemMembersItemFunction",
    "ClientSurfaceModulesItemMembersItemType",
    "ClientSurfaceNamedValue",
    "ClientSurfaceNames",
    "ClientSurfaceNamespacesItem",
    "ClientSurfaceObserves",
    "ClientSurfaceParametersItem",
    "ClientSurfaceReader",
    "ClientSurfaceReference",
    "ClientSurfaceRequest",
    "ClientSurfaceReturns",
    "ClientSurfaceReturnsFunction",
    "ClientSurfaceReturnsHanded",
    "ClientSurfaceReturnsStream",
    "ClientSurfaceScalar",
    "ClientSurfaceSchema",
    "ClientSurfaceSettles",
    "ClientSurfaceShape",
    "ClientSurfaceShapes",
    "ClientSurfaceSignature",
    "ClientSurfaceStateUnitsItem",
    "ClientSurfaceStorage",
    "ClientSurfaceStorageMembersItem",
    "ClientSurfaceStream",
    "ClientSurfaceTable",
    "ClientSurfaceThenItem",
    "ClientSurfaceThenItemContent",
    "ClientSurfaceThenItemRequest",
    "ClientSurfaceType",
    "ClientSurfaceTypeArgumentsValue",
    "ClientSurfaceTypeParametersItem",
    "ClientSurfaceValue",
    "ClientSurfaceValueSchema",
    "ClientSurfaceVia",
    "ClientSurfaceWatched",
    "ClientSurfaceWire",
    "ClientSurfaceWireMembersItem",
    "ClientSurfaceWorkerItem",
    "ClientTimingItemValue",
    "ClientTimingRecord",
    "ClientTimingRetryBudget",
    "ClientTimingTable",
    "ClientTimingTimingItem",
    "ControlLeanSequenceCasesBegins",
    "ControlLeanSequenceCasesCasesItem",
    "ControlLeanSequenceCasesClose",
    "ControlLeanSequenceCasesControlRequestCasesAnswer",
    "ControlLeanSequenceCasesControlRequestCasesData",
    "ControlLeanSequenceCasesControlRequestCasesError",
    "ControlLeanSequenceCasesControlRequestCasesItemAnswer",
    "ControlLeanSequenceCasesControlSequenceCasesDoes",
    "ControlLeanSequenceCasesControlSequenceCasesSeenItem",
    "ControlLeanSequenceCasesControlSequenceCasesStepsItem",
    "ControlLeanSequenceCasesError",
    "ControlLeanSequenceCasesExits",
    "ControlLeanSequenceCasesFinish",
    "ControlLeanSequenceCasesGiveUpTurn",
    "ControlLeanSequenceCasesLine",
    "ControlLeanSequenceCasesResult",
    "ControlLeanSequenceCasesTable",
    "ControlLeanSequenceCasesTell",
    "ControlLeanSequenceCasesTold",
    "ControlMethodsControlSender",
    "ControlMethodsMethodsItem",
    "ControlMethodsNotificationsItem",
    "ControlMethodsTable",
    "ControlRequestCasesAnswer",
    "ControlRequestCasesCasesItem",
    "ControlRequestCasesData",
    "ControlRequestCasesError",
    "ControlRequestCasesErrorError",
    "ControlRequestCasesResult",
    "ControlRequestCasesTable",
    "ControlSequenceCasesBegins",
    "ControlSequenceCasesCasesItem",
    "ControlSequenceCasesClose",
    "ControlSequenceCasesControlRequestCasesAnswer",
    "ControlSequenceCasesControlRequestCasesData",
    "ControlSequenceCasesControlRequestCasesError",
    "ControlSequenceCasesControlRequestCasesItemAnswer",
    "ControlSequenceCasesDoes",
    "ControlSequenceCasesError",
    "ControlSequenceCasesExits",
    "ControlSequenceCasesFinish",
    "ControlSequenceCasesGiveUpTurn",
    "ControlSequenceCasesLine",
    "ControlSequenceCasesResult",
    "ControlSequenceCasesSeenItem",
    "ControlSequenceCasesStepsItem",
    "ControlSequenceCasesTable",
    "ControlSequenceCasesTell",
    "ControlSequenceCasesTold",
    "FollowerFollowCasesBusRegistryKind",
    "FollowerFollowCasesCasesItem",
    "FollowerFollowCasesDeliver",
    "FollowerFollowCasesDrop",
    "FollowerFollowCasesFailsItem",
    "FollowerFollowCasesFold",
    "FollowerFollowCasesHow",
    "FollowerFollowCasesRecord",
    "FollowerFollowCasesRecordRecord",
    "FollowerFollowCasesRefusesItem",
    "FollowerFollowCasesReopen",
    "FollowerFollowCasesStart",
    "FollowerFollowCasesStepsItem",
    "FollowerFollowCasesTable",
    "FollowerFollowCasesValueItem",
    "FollowerFollowCasesWithNoCursor",
    "GraphCodecCasesAnnotationRead",
    "GraphCodecCasesAnnotationStored",
    "GraphCodecCasesAnnotationUpdated",
    "GraphCodecCasesAnnotationUpdatedRefused",
    "GraphCodecCasesCasesItem",
    "GraphCodecCasesConversationStored",
    "GraphCodecCasesConversationStoredProperties",
    "GraphCodecCasesInstrument",
    "GraphCodecCasesJson",
    "GraphCodecCasesMadeAs",
    "GraphCodecCasesMotivation",
    "GraphCodecCasesProperties",
    "GraphCodecCasesRead",
    "GraphCodecCasesReadProperties",
    "GraphCodecCasesRefused",
    "GraphCodecCasesResourceRead",
    "GraphCodecCasesResourceReadRead",
    "GraphCodecCasesResourceReadReadProperties",
    "GraphCodecCasesResourceReadRefused",
    "GraphCodecCasesResourceStored",
    "GraphCodecCasesResourceStoredRefused",
    "GraphCodecCasesStored",
    "GraphCodecCasesStoredJson",
    "GraphCodecCasesStoredProperties",
    "GraphCodecCasesTable",
    "GraphCodecCasesTurnStored",
    "GraphCodecCasesTurnStoredProperties",
    "GraphCodecCasesUpdated",
    "GraphCodecCasesUpdates",
    "GraphDatabaseCasesCasesItem",
    "GraphDatabaseCasesTable",
    "GraphStoreCasesAnnotationDeleted",
    "GraphStoreCasesAnnotationRead",
    "GraphStoreCasesAnnotationStored",
    "GraphStoreCasesAnnotationUpdated",
    "GraphStoreCasesAnnotationsOfResource",
    "GraphStoreCasesAnswers",
    "GraphStoreCasesAnswersItem",
    "GraphStoreCasesAnswersValue",
    "GraphStoreCasesCasesItem",
    "GraphStoreCasesCleared",
    "GraphStoreCasesConnections",
    "GraphStoreCasesConversationDeleted",
    "GraphStoreCasesConversationRead",
    "GraphStoreCasesConversationReadAnswers",
    "GraphStoreCasesEntityTypesCounted",
    "GraphStoreCasesEntityTypesCountedAnswersItem",
    "GraphStoreCasesGraphCodecCasesUpdates",
    "GraphStoreCasesKind",
    "GraphStoreCasesMotivation",
    "GraphStoreCasesReadsItem",
    "GraphStoreCasesReferencedBy",
    "GraphStoreCasesResourceChanged",
    "GraphStoreCasesResourceDeleted",
    "GraphStoreCasesResourceRead",
    "GraphStoreCasesResourceStored",
    "GraphStoreCasesResourcesListed",
    "GraphStoreCasesTable",
    "GraphStoreCasesTextsGiven",
    "GraphStoreCasesTurnStored",
    "GraphStoreCasesTurnsItem",
    "GraphStoreCasesWritesItem",
    "IdentifiersLinkCasesAnnotation",
    "IdentifiersLinkCasesConversation",
    "IdentifiersLinkCasesKnowledgeBase",
    "IdentifiersLinkCasesLinksItem",
    "IdentifiersLinkCasesNames",
    "IdentifiersLinkCasesPrincipal",
    "IdentifiersLinkCasesRefusedItem",
    "IdentifiersLinkCasesResource",
    "IdentifiersLinkCasesSpellingsItem",
    "IdentifiersLinkCasesTable",
    "IdentifiersLinkCasesVocabulary",
    "InferenceDriverCasesAnswersItem",
    "InferenceDriverCasesAskingsItem",
    "InferenceDriverCasesCountedItem",
    "InferenceDriverCasesElements",
    "InferenceDriverCasesFailure",
    "InferenceDriverCasesInferenceProvider",
    "InferenceDriverCasesItemAnswersItem",
    "InferenceDriverCasesLimitsItem",
    "InferenceDriverCasesModelsValue",
    "InferenceDriverCasesProvidersValue",
    "InferenceDriverCasesRequestsItem",
    "InferenceDriverCasesService",
    "InferenceDriverCasesTable",
    "InferenceDriverCasesUnmadeItem",
    "JobsFilterCasesCasesItem",
    "JobsFilterCasesJob",
    "JobsFilterCasesJobType",
    "JobsFilterCasesJobYield",
    "JobsFilterCasesMotivation",
    "JobsFilterCasesParams",
    "JobsFilterCasesTable",
    "JobsIdCasesCasesItem",
    "JobsIdCasesTable",
    "JobsRetryCasesCasesItem",
    "JobsRetryCasesFailureClass",
    "JobsRetryCasesTable",
    "JobsTurnCasesAskedOf",
    "JobsTurnCasesCasesItem",
    "JobsTurnCasesJobType",
    "JobsTurnCasesJobYield",
    "JobsTurnCasesQueueItem",
    "JobsTurnCasesStatus",
    "JobsTurnCasesTable",
    "JsonBinaryCasesCasesItem",
    "JsonBinaryCasesTable",
    "JsonNumberCasesCasesItem",
    "JsonNumberCasesTable",
    "KbIdentityCasesCasesItem",
    "KbIdentityCasesTable",
    "LibrarianDeriveViewsCasesCasesItem",
    "LibrarianDeriveViewsCasesGraphCiter",
    "LibrarianDeriveViewsCasesGraphConnection",
    "LibrarianDeriveViewsCasesKnowledgeGraphViews",
    "LibrarianDeriveViewsCasesTable",
    "LibrarianKnowledgeGraphCasesAnswers",
    "LibrarianKnowledgeGraphCasesCasesItem",
    "LibrarianKnowledgeGraphCasesConnectionsItem",
    "LibrarianKnowledgeGraphCasesFails",
    "LibrarianKnowledgeGraphCasesFailsFails",
    "LibrarianKnowledgeGraphCasesFurtherValue",
    "LibrarianKnowledgeGraphCasesGraph",
    "LibrarianKnowledgeGraphCasesResourceAnnotations",
    "LibrarianKnowledgeGraphCasesResourceView",
    "LibrarianKnowledgeGraphCasesTable",
    "LibrarianPromptCasesAnnotationSummary",
    "LibrarianPromptCasesAnnotationSummaryFrom",
    "LibrarianPromptCasesCandidatesItem",
    "LibrarianPromptCasesCasesItem",
    "LibrarianPromptCasesElements",
    "LibrarianPromptCasesFrom",
    "LibrarianPromptCasesMotivation",
    "LibrarianPromptCasesObject",
    "LibrarianPromptCasesReferenceSuggestions",
    "LibrarianPromptCasesReferenceSuggestionsFrom",
    "LibrarianPromptCasesRelationship",
    "LibrarianPromptCasesRelationshipFrom",
    "LibrarianPromptCasesResourceSummary",
    "LibrarianPromptCasesResourceSummaryFrom",
    "LibrarianPromptCasesScore",
    "LibrarianPromptCasesTable",
    "LibrarianPromptCasesText",
    "LibrarianPromptCasesTextItem",
    "LibrarianReplyCasesCasesItem",
    "LibrarianReplyCasesScores",
    "LibrarianReplyCasesScoresItem",
    "LibrarianReplyCasesSuggestions",
    "LibrarianReplyCasesTable",
    "LibrarianScoreCasesAnswers",
    "LibrarianScoreCasesByIdValue",
    "LibrarianScoreCasesByName",
    "LibrarianScoreCasesCasesItem",
    "LibrarianScoreCasesFailed",
    "LibrarianScoreCasesFails",
    "LibrarianScoreCasesGraph",
    "LibrarianScoreCasesHits",
    "LibrarianScoreCasesHitsItem",
    "LibrarianScoreCasesLibrarianPromptScore",
    "LibrarianScoreCasesModel",
    "LibrarianScoreCasesModelFails",
    "LibrarianScoreCasesObject",
    "LibrarianScoreCasesResults",
    "LibrarianScoreCasesResultsItem",
    "LibrarianScoreCasesTable",
    "LibrarianScoreCasesVectors",
    "LibrarianScoreCasesViewsValue",
    "LibrarianSearchCasesAnswers",
    "LibrarianSearchCasesAnswersAnswers",
    "LibrarianSearchCasesAnswersItem",
    "LibrarianSearchCasesAsked",
    "LibrarianSearchCasesCasesItem",
    "LibrarianSearchCasesEmbedding",
    "LibrarianSearchCasesEmbeddingAnswers",
    "LibrarianSearchCasesEmbeddingFails",
    "LibrarianSearchCasesFails",
    "LibrarianSearchCasesGraph",
    "LibrarianSearchCasesHydratedItem",
    "LibrarianSearchCasesIndex",
    "LibrarianSearchCasesIndexAnswers",
    "LibrarianSearchCasesIndexAnswersAsked",
    "LibrarianSearchCasesIndexFails",
    "LibrarianSearchCasesItemGraph",
    "LibrarianSearchCasesItemGraphAnswers",
    "LibrarianSearchCasesItemGraphFails",
    "LibrarianSearchCasesMatchResourcesResponseMatchKind",
    "LibrarianSearchCasesPage",
    "LibrarianSearchCasesPagePage",
    "LibrarianSearchCasesPreview",
    "LibrarianSearchCasesPreviewPreview",
    "LibrarianSearchCasesResourceAnnotations",
    "LibrarianSearchCasesResourceView",
    "LibrarianSearchCasesSearch",
    "LibrarianSearchCasesSearchSearch",
    "LibrarianSearchCasesSearchSearchFails",
    "LibrarianSearchCasesServedValue",
    "LibrarianSearchCasesServedValueAnswers",
    "LibrarianSearchCasesServedValueFails",
    "LibrarianSearchCasesTable",
    "LibrarianSearchCasesView",
    "LibrarianSearchCasesViewAnswers",
    "LibrarianSearchCasesViewFails",
    "LibrarianWindowCasesAround",
    "LibrarianWindowCasesAroundAround",
    "LibrarianWindowCasesCasesItem",
    "LibrarianWindowCasesContext",
    "LibrarianWindowCasesContextContext",
    "LibrarianWindowCasesGathered",
    "LibrarianWindowCasesGatheredGathered",
    "LibrarianWindowCasesGatheredGatheredContext",
    "LibrarianWindowCasesGatheredGatheredRefused",
    "LibrarianWindowCasesRefused",
    "LibrarianWindowCasesTable",
    "LibrarianWindowCasesWindow",
    "LocalesRegistryLocalesItem",
    "LocalesRegistryTable",
    "LocalesTagCasesCasesItem",
    "LocalesTagCasesTable",
    "MediaTypesCasesCloneFormatItem",
    "MediaTypesCasesStorageFileNameItem",
    "MediaTypesCasesTable",
    "MediaTypesCasesTextSourceItem",
    "PrincipalsCasesPeopleItem",
    "PrincipalsCasesTable",
    "PrincipalsKindCasesCasesItem",
    "PrincipalsKindCasesKind",
    "PrincipalsKindCasesTable",
    "PrincipalsNamingCasesCasesItem",
    "PrincipalsNamingCasesProfile",
    "PrincipalsNamingCasesTable",
    "ResourcesReaderCasesCasesItem",
    "ResourcesReaderCasesRead",
    "ResourcesReaderCasesReason",
    "ResourcesReaderCasesRefused",
    "ResourcesReaderCasesTable",
    "RetryCasesBoot",
    "RetryCasesFollow",
    "RetryCasesJob",
    "RetryCasesRefresh",
    "RetryCasesRetryAfterItem",
    "RetryCasesRulesItem",
    "RetryCasesTable",
    "RetryCasesTransport",
    "SCHEMA_IDS",
    "SDK_CASES",
    "SessionCacheCasesAnnotation",
    "SessionCacheCasesAnnotationKeptItem",
    "SessionCacheCasesAnnotations",
    "SessionCacheCasesAnnotationsKeptItem",
    "SessionCacheCasesCasesItem",
    "SessionCacheCasesEntityTypes",
    "SessionCacheCasesEntityTypesKeptItem",
    "SessionCacheCasesEntriesItem",
    "SessionCacheCasesHeldItem",
    "SessionCacheCasesKeptItem",
    "SessionCacheCasesPlacesItem",
    "SessionCacheCasesRefusedWritesItem",
    "SessionCacheCasesRefusedWritesItemAnnotation",
    "SessionCacheCasesRefusedWritesItemAnnotationHeldItem",
    "SessionCacheCasesRefusedWritesItemAnnotationWritten",
    "SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem",
    "SessionCacheCasesRefusedWritesItemAnnotations",
    "SessionCacheCasesRefusedWritesItemAnnotationsHeldItem",
    "SessionCacheCasesRefusedWritesItemAnnotationsWritten",
    "SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem",
    "SessionCacheCasesRefusedWritesItemEntityTypes",
    "SessionCacheCasesRefusedWritesItemEntityTypesHeldItem",
    "SessionCacheCasesRefusedWritesItemEntityTypesWritten",
    "SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem",
    "SessionCacheCasesRefusedWritesItemResource",
    "SessionCacheCasesRefusedWritesItemResourceHeldItem",
    "SessionCacheCasesRefusedWritesItemResourceWritten",
    "SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem",
    "SessionCacheCasesRefusedWritesItemTagSchemas",
    "SessionCacheCasesRefusedWritesItemTagSchemasHeldItem",
    "SessionCacheCasesRefusedWritesItemTagSchemasWritten",
    "SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem",
    "SessionCacheCasesResource",
    "SessionCacheCasesTable",
    "SessionCacheCasesTagSchemas",
    "SessionCacheCasesTagSchemasKeptItem",
    "SessionCacheCasesWritesItem",
    "SessionCacheCasesWritesItemAnnotation",
    "SessionCacheCasesWritesItemAnnotationHeldItem",
    "SessionCacheCasesWritesItemAnnotationWritten",
    "SessionCacheCasesWritesItemAnnotationWrittenEntriesItem",
    "SessionCacheCasesWritesItemAnnotations",
    "SessionCacheCasesWritesItemAnnotationsHeldItem",
    "SessionCacheCasesWritesItemAnnotationsWritten",
    "SessionCacheCasesWritesItemEntityTypes",
    "SessionCacheCasesWritesItemEntityTypesHeldItem",
    "SessionCacheCasesWritesItemEntityTypesWritten",
    "SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem",
    "SessionCacheCasesWritesItemResource",
    "SessionCacheCasesWritesItemTagSchemas",
    "SessionCacheCasesWritesItemTagSchemasHeldItem",
    "SessionCacheCasesWritesItemTagSchemasWritten",
    "SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem",
    "SessionCacheCasesWritten",
    "SessionCacheCasesWrittenEntriesItem",
    "SessionCasesClaims",
    "SessionCasesEnds",
    "SessionCasesGatewayItem",
    "SessionCasesIssuerItem",
    "SessionCasesItemThen",
    "SessionCasesRefreshScheduleItem",
    "SessionCasesRefusalItem",
    "SessionCasesRefused",
    "SessionCasesSessionEndReason",
    "SessionCasesStartupItem",
    "SessionCasesStored",
    "SessionCasesTable",
    "SessionCasesThen",
    "SessionCasesTokenExpiryItem",
    "SessionClientAssertionCasesCasesItem",
    "SessionClientAssertionCasesClaims",
    "SessionClientAssertionCasesHeader",
    "SessionClientAssertionCasesJwk",
    "SessionClientAssertionCasesTable",
    "SessionClientAssertionCasesThumbprintsItem",
    "SessionGatewayUrlCasesCasesItem",
    "SessionGatewayUrlCasesTable",
    "SessionOpenResourceCasesCasesItem",
    "SessionOpenResourceCasesKb",
    "SessionOpenResourceCasesResourcesValue",
    "SessionOpenResourceCasesTable",
    "SessionPersistedCasesBy",
    "SessionPersistedCasesCrossTabItem",
    "SessionPersistedCasesFirst",
    "SessionPersistedCasesForgetItem",
    "SessionPersistedCasesGateway",
    "SessionPersistedCasesInProcessItem",
    "SessionPersistedCasesInProcessItemStored",
    "SessionPersistedCasesItemStored",
    "SessionPersistedCasesKeysItem",
    "SessionPersistedCasesPeopleValue",
    "SessionPersistedCasesRemoves",
    "SessionPersistedCasesResumeFromItem",
    "SessionPersistedCasesSignedIn",
    "SessionPersistedCasesStartupItem",
    "SessionPersistedCasesStored",
    "SessionPersistedCasesTable",
    "SessionRegistryCasesActivationsItem",
    "SessionRegistryCasesBy",
    "SessionRegistryCasesCasesItem",
    "SessionRegistryCasesForgetsItem",
    "SessionRegistryCasesOpenResourceOrderItem",
    "SessionRegistryCasesOpenWrittenElsewhereItem",
    "SessionRegistryCasesTable",
    "SessionRegistryCasesViewedWrittenElsewhereItem",
    "SessionRegistryCasesWrittenElsewhereItem",
    "SessionRegistryErrorsCasesCasesItem",
    "SessionRegistryErrorsCasesClosingItem",
    "SessionRegistryErrorsCasesOwn",
    "SessionRegistryErrorsCasesSaidItem",
    "SessionRegistryErrorsCasesTable",
    "SessionRegistryErrorsCasesTransport",
    "SessionRegistryErrorsCasesWhile",
    "SessionStoredCacheKeyPrefix",
    "SessionStoredCacheKeyPrefixExample",
    "SessionStoredExample",
    "SessionStoredKeysItem",
    "SessionStoredLastEventIdKeyPrefix",
    "SessionStoredSessionKeyPrefix",
    "SessionStoredTable",
    "SessionStoredWholeKey",
    "SignInStoreCasesCasesItem",
    "SignInStoreCasesDoes",
    "SignInStoreCasesIssues",
    "SignInStoreCasesKept",
    "SignInStoreCasesLayoutItem",
    "SignInStoreCasesMeanwhile",
    "SignInStoreCasesRenewalsItem",
    "SignInStoreCasesSystem",
    "SignInStoreCasesTable",
    "SignInStoreCasesWhen",
    "SmelterReconcileCasesAnchoredText",
    "SmelterReconcileCasesAnnotationsItem",
    "SmelterReconcileCasesCasesItem",
    "SmelterReconcileCasesCatalogItem",
    "SmelterReconcileCasesDeclinedItem",
    "SmelterReconcileCasesEmbed",
    "SmelterReconcileCasesEmbedAnnotation",
    "SmelterReconcileCasesIndex",
    "SmelterReconcileCasesItemAnnotationsItem",
    "SmelterReconcileCasesPurge",
    "SmelterReconcileCasesPurgeAnnotation",
    "SmelterReconcileCasesResourcesItem",
    "SmelterReconcileCasesRestamp",
    "SmelterReconcileCasesRestampAnnotation",
    "SmelterReconcileCasesTable",
    "SmelterReconcileCasesWorkItem",
    "StackCasesCasesItem",
    "StackCasesDocumentAccepted",
    "StackCasesDocumentRefused",
    "StackCasesPatchAccepted",
    "StackCasesPatchRefused",
    "StackCasesReason",
    "StackCasesSchema",
    "StackCasesTable",
    "StewardIdCasesCasesItem",
    "StewardIdCasesTable",
    "StewardLookCasesAbout",
    "StewardLookCasesAsks",
    "StewardLookCasesCasesItem",
    "StewardLookCasesDoes",
    "StewardLookCasesEvent",
    "StewardLookCasesFailureClass",
    "StewardLookCasesGivesUp",
    "StewardLookCasesLater",
    "StewardLookCasesLogItem",
    "StewardLookCasesNothing",
    "StewardLookCasesQueueItem",
    "StewardLookCasesResource",
    "StewardLookCasesStatus",
    "StewardLookCasesTable",
    "StewardLookCasesWaits",
    "StewardPauseCasesAsksFor",
    "StewardPauseCasesCasesItem",
    "StewardPauseCasesFailureClass",
    "StewardPauseCasesQueueItem",
    "StewardPauseCasesRulesItem",
    "StewardPauseCasesStatus",
    "StewardPauseCasesTable",
    "StewardRuleCasesCasesItem",
    "StewardRuleCasesDisplay",
    "StewardRuleCasesJobType",
    "StewardRuleCasesJobYield",
    "StewardRuleCasesLacksItem",
    "StewardRuleCasesRecordItem",
    "StewardRuleCasesStewardRulePart",
    "StewardRuleCasesStewardRulesDefinitionsItem",
    "StewardRuleCasesStewardRulesFor",
    "StewardRuleCasesStewardRulesHolds",
    "StewardRuleCasesStewardRulesMake",
    "StewardRuleCasesStewardRulesRetry",
    "StewardRuleCasesStewardRulesRulesItem",
    "StewardRuleCasesStewardRulesWaysItem",
    "StewardRuleCasesTable",
    "TABLES",
    "TextAnchoredTextCasesAbsent",
    "TextAnchoredTextCasesAbsentAbsent",
    "TextAnchoredTextCasesCasesItem",
    "TextAnchoredTextCasesTable",
    "TextAnchoredTextCasesTaken",
    "TextChunkCasesCasesItem",
    "TextChunkCasesChunking",
    "TextChunkCasesCutsItem",
    "TextChunkCasesRefusedItem",
    "TextChunkCasesSmelterChunking",
    "TextChunkCasesTable",
    "TextDecodeCasesCasesItem",
    "TextDecodeCasesRefused",
    "TextDecodeCasesTable",
    "TextDecodeCasesText",
    "TextEncodingCasesBytes",
    "TextEncodingCasesCasesItem",
    "TextEncodingCasesEveryByte",
    "TextEncodingCasesRefused",
    "TextEncodingCasesTable",
    "TextOffsetCasesCasesItem",
    "TextOffsetCasesSpansItem",
    "TextOffsetCasesTable",
    "TextUnpackCasesCasesItem",
    "TextUnpackCasesRefused",
    "TextUnpackCasesTable",
    "TextUnpackCasesUnpacked",
    "VectorsPayloadCasesAnnotationStampRead",
    "VectorsPayloadCasesAnnotationStampReadAnnotationStampRead",
    "VectorsPayloadCasesAnnotationStampReadPayload",
    "VectorsPayloadCasesAnnotationStampReadStamp",
    "VectorsPayloadCasesAnnotationStored",
    "VectorsPayloadCasesAnnotationStoredAnnotationStored",
    "VectorsPayloadCasesCasesItem",
    "VectorsPayloadCasesChunksItem",
    "VectorsPayloadCasesCollection",
    "VectorsPayloadCasesCollections",
    "VectorsPayloadCasesCollectionsNamed",
    "VectorsPayloadCasesCollectionsNamedCollectionsNamed",
    "VectorsPayloadCasesDeclineStored",
    "VectorsPayloadCasesDeclineStoredDeclineStored",
    "VectorsPayloadCasesDeclineStoredPoint",
    "VectorsPayloadCasesDeclineStoredPointPayload",
    "VectorsPayloadCasesDeclined",
    "VectorsPayloadCasesMotivation",
    "VectorsPayloadCasesNames",
    "VectorsPayloadCasesPayload",
    "VectorsPayloadCasesPoint",
    "VectorsPayloadCasesPointPayload",
    "VectorsPayloadCasesPointResult",
    "VectorsPayloadCasesPointsItem",
    "VectorsPayloadCasesResourceStored",
    "VectorsPayloadCasesResourceStoredResourceStored",
    "VectorsPayloadCasesResources",
    "VectorsPayloadCasesResult",
    "VectorsPayloadCasesResultRead",
    "VectorsPayloadCasesResultReadPayload",
    "VectorsPayloadCasesResultReadResult",
    "VectorsPayloadCasesResultReadResultRead",
    "VectorsPayloadCasesStamp",
    "VectorsPayloadCasesStampRead",
    "VectorsPayloadCasesStampReadPayload",
    "VectorsPayloadCasesStampReadStamp",
    "VectorsPayloadCasesStampReadStampRead",
    "VectorsPayloadCasesTable",
    "VectorsStoreCasesAnnotationDeleted",
    "VectorsStoreCasesAnnotationEntityTypesRewritten",
    "VectorsStoreCasesAnnotationPut",
    "VectorsStoreCasesAnnotationStampsListed",
    "VectorsStoreCasesAnnotationStampsListedAnswersValue",
    "VectorsStoreCasesAnnotationsOfResourceDeleted",
    "VectorsStoreCasesAnnotationsSearched",
    "VectorsStoreCasesAnnotationsSearchedAnswersItem",
    "VectorsStoreCasesAnnotationsSearchedFilter",
    "VectorsStoreCasesAnswersItem",
    "VectorsStoreCasesAnswersValue",
    "VectorsStoreCasesCasesItem",
    "VectorsStoreCasesChunksItem",
    "VectorsStoreCasesCounted",
    "VectorsStoreCasesDeclinedListed",
    "VectorsStoreCasesDeclinedListedAnswersValue",
    "VectorsStoreCasesEntityTypesRewritten",
    "VectorsStoreCasesFilter",
    "VectorsStoreCasesIndexStampRead",
    "VectorsStoreCasesMadeAnew",
    "VectorsStoreCasesMotivation",
    "VectorsStoreCasesReadsItem",
    "VectorsStoreCasesResourceDeclined",
    "VectorsStoreCasesResourceDeleted",
    "VectorsStoreCasesResourcePut",
    "VectorsStoreCasesResourcesSearched",
    "VectorsStoreCasesSearchedByResource",
    "VectorsStoreCasesStampRead",
    "VectorsStoreCasesStampsListed",
    "VectorsStoreCasesTable",
    "VectorsStoreCasesWritesItem",
    "VectorsTokenCasesAccessItem",
    "VectorsTokenCasesCasesItem",
    "VectorsTokenCasesClaims",
    "VectorsTokenCasesLibrarian",
    "VectorsTokenCasesSmelter",
    "VectorsTokenCasesTable",
    "WORKER_CASES",
    "WeaverFoldCasesCasesItem",
    "WeaverFoldCasesConversationsItem",
    "WeaverFoldCasesGraph",
    "WeaverFoldCasesTable",
    "WeaverFoldCasesTurnsItem",
    "WorkerChunkPlanCasesAskedItem",
    "WorkerChunkPlanCasesBounds",
    "WorkerChunkPlanCasesBudget",
    "WorkerChunkPlanCasesBudgetBudget",
    "WorkerChunkPlanCasesCasesItem",
    "WorkerChunkPlanCasesFails",
    "WorkerChunkPlanCasesItems",
    "WorkerChunkPlanCasesLimits",
    "WorkerChunkPlanCasesNextSize",
    "WorkerChunkPlanCasesOutcome",
    "WorkerChunkPlanCasesOutcomesItem",
    "WorkerChunkPlanCasesPieces",
    "WorkerChunkPlanCasesPiecesItem",
    "WorkerChunkPlanCasesRaises",
    "WorkerChunkPlanCasesRecovered",
    "WorkerChunkPlanCasesRefused",
    "WorkerChunkPlanCasesRepliesItem",
    "WorkerChunkPlanCasesResult",
    "WorkerChunkPlanCasesResultResult",
    "WorkerChunkPlanCasesSizing",
    "WorkerChunkPlanCasesTable",
    "WorkerChunkPlanCasesWorkerFailureClassCasesFailure",
    "WorkerChunkPlanCasesWorkerFailureClassCasesStatus",
    "WorkerChunkPlanCasesWorkerFailureClassCasesVerdict",
    "WorkerCitationCasesCasesItem",
    "WorkerCitationCasesCitationsItem",
    "WorkerCitationCasesContextsItem",
    "WorkerCitationCasesFormat",
    "WorkerCitationCasesResolved",
    "WorkerCitationCasesTable",
    "WorkerExtractionCasesBytes",
    "WorkerExtractionCasesBytesDeclined",
    "WorkerExtractionCasesCasesItem",
    "WorkerExtractionCasesExtractionDeclinedReason",
    "WorkerExtractionCasesExtractionMethod",
    "WorkerExtractionCasesFileDeclined",
    "WorkerExtractionCasesHeldBeside",
    "WorkerExtractionCasesLength",
    "WorkerExtractionCasesPdfClass",
    "WorkerExtractionCasesRead",
    "WorkerExtractionCasesTable",
    "WorkerExtractionCasesUtf8",
    "WorkerFailureClassCasesCasesItem",
    "WorkerFailureClassCasesFailure",
    "WorkerFailureClassCasesFailureClass",
    "WorkerFailureClassCasesObject",
    "WorkerFailureClassCasesStatus",
    "WorkerFailureClassCasesTable",
    "WorkerFailureClassCasesVerdict",
    "WorkerParserCasesCasesItem",
    "WorkerParserCasesCount",
    "WorkerParserCasesElements",
    "WorkerParserCasesFails",
    "WorkerParserCasesItemsItem",
    "WorkerParserCasesMention",
    "WorkerParserCasesMotivation",
    "WorkerParserCasesPassage",
    "WorkerParserCasesRead",
    "WorkerParserCasesReadRead",
    "WorkerParserCasesRefused",
    "WorkerParserCasesReply",
    "WorkerParserCasesTable",
    "WorkerParserCasesText",
    "WorkerParserCasesWorkerFailureClassCasesFailure",
    "WorkerParserCasesWorkerFailureClassCasesStatus",
    "WorkerParserCasesWorkerFailureClassCasesVerdict",
    "WorkerPromptCasesAnthropic",
    "WorkerPromptCasesCasesItem",
    "WorkerPromptCasesMark",
    "WorkerPromptCasesOllama",
    "WorkerPromptCasesOptions",
    "WorkerPromptCasesRepair",
    "WorkerPromptCasesRequestsItem",
    "WorkerPromptCasesTable",
    "WorkerPromptCasesYield",
    "annotations_builder_cases",
    "annotations_id_cases",
    "annotations_media_fragment_cases",
    "annotations_pdf_fragment_cases",
    "annotations_pdf_locate_cases",
    "annotations_reader_cases",
    "annotations_reconcile_cases",
    "annotations_region_cases",
    "annotations_svg_size_cases",
    "annotations_text_under_cases",
    "archivist_accept_cases",
    "archivist_ask_cases",
    "archivist_conversation_file_cases",
    "archivist_default_entity_types",
    "archivist_derived",
    "archivist_event_rule_cases",
    "archivist_example_cases",
    "archivist_layout",
    "archivist_lean_ask_cases",
    "archivist_lean_event_rule_cases",
    "archivist_messages",
    "archivist_openapi",
    "archivist_shard_cases",
    "bus_answer_cases",
    "bus_event_id_cases",
    "bus_frame_cases",
    "bus_log_cases",
    "bus_registry",
    "bus_reply_bounds",
    "client_clock_cases",
    "client_connection_states",
    "client_option_defaults",
    "client_refresh",
    "client_registry",
    "client_shape_cases",
    "client_state_units",
    "client_surface",
    "client_testing",
    "client_timing",
    "control_cli",
    "control_lean_sequence_cases",
    "control_methods",
    "control_request_cases",
    "control_rpc_codes",
    "control_sequence_cases",
    "control_service_groups",
    "dispatcher_messages",
    "embedding_requests",
    "errors_codes",
    "follower_follow_cases",
    "gateway_media_token",
    "gateway_messages",
    "gateway_response_headers",
    "graph_codec_cases",
    "graph_database_cases",
    "graph_schema",
    "graph_store_cases",
    "identifiers_kinds",
    "identifiers_link_cases",
    "inference_driver_cases",
    "inference_provider_keys",
    "jobs_budgets",
    "jobs_filter_cases",
    "jobs_id_cases",
    "jobs_retry_cases",
    "jobs_storage",
    "jobs_turn_cases",
    "json_binary_cases",
    "json_number_cases",
    "kb_identity_cases",
    "librarian_answer_formats",
    "librarian_derive_views_cases",
    "librarian_followed",
    "librarian_knowledge_graph_cases",
    "librarian_messages",
    "librarian_places",
    "librarian_prompt_cases",
    "librarian_reply_cases",
    "librarian_score_cases",
    "librarian_search_cases",
    "librarian_window_cases",
    "locales_registry",
    "locales_tag_cases",
    "mcp_tools",
    "media_types_cases",
    "media_types_registry",
    "openapi",
    "principals_cases",
    "principals_kind_cases",
    "principals_naming_cases",
    "principals_roles",
    "resources_reader_cases",
    "retry_cases",
    "retry_rules",
    "schema",
    "sdk_suite",
    "sdk_telemetry_telemetry",
    "service_environment_boot_refusals",
    "service_environment_variables",
    "service_telemetry_log_lines",
    "service_telemetry_messages",
    "service_telemetry_telemetry",
    "session_cache_cases",
    "session_cases",
    "session_client_assertion_cases",
    "session_gateway_url_cases",
    "session_oauth",
    "session_open_resource_cases",
    "session_persisted_cases",
    "session_registry_cases",
    "session_registry_errors_cases",
    "session_stored",
    "sign_in_store_cases",
    "sign_in_store_names",
    "sign_in_store_owner_only",
    "smelter_applied",
    "smelter_messages",
    "smelter_reconcile_cases",
    "stack_cases",
    "steward_followed",
    "steward_id_cases",
    "steward_look_cases",
    "steward_pause_cases",
    "steward_rule_cases",
    "steward_rules",
    "steward_words",
    "text_anchored_text_cases",
    "text_chunk_cases",
    "text_decode_cases",
    "text_encoding_cases",
    "text_offset_cases",
    "text_unpack_cases",
    "vectors_payload_cases",
    "vectors_store_cases",
    "vectors_token_cases",
    "weaver_fold_cases",
    "weaver_folded",
    "weaver_messages",
    "worker_answer_formats",
    "worker_chunk_plan_cases",
    "worker_citation_cases",
    "worker_extraction_cases",
    "worker_failure_class_cases",
    "worker_generation_choices",
    "worker_messages",
    "worker_parser_cases",
    "worker_prompt_cases",
    "worker_suite",
]


class AnnotationsBuilderCasesUnstated(WireModel, frozen=True, extra="forbid"):
    cases: list[str]
    resources: list[str]


type AnnotationsBuilderCasesMotivation = Literal["assessing", "commenting", "highlighting", "linking", "tagging"]


class AnnotationsBuilderCasesTextBuilt(WireModel, frozen=True, extra="forbid"):
    why: str
    text: str
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: AnnotationsBuilderCasesMotivation
    span: JsonValue
    body: JsonValue | None = None
    annotation: JsonValue


class AnnotationsBuilderCasesSpan(WireModel, frozen=True, extra="forbid"):
    start: float
    end: float
    exact: str
    prefix: str | None = None
    suffix: str | None = None


class AnnotationsBuilderCasesTextRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    text: str
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: AnnotationsBuilderCasesMotivation
    span: AnnotationsBuilderCasesSpan
    body: JsonValue | None = None
    refused: str


class AnnotationsBuilderCasesPdfBuilt(WireModel, frozen=True, extra="forbid"):
    why: str
    anchored: JsonValue
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: AnnotationsBuilderCasesMotivation
    span: JsonValue
    body: JsonValue | None = None
    annotation: JsonValue


class AnnotationsBuilderCasesPdfRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    anchored: JsonValue
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: AnnotationsBuilderCasesMotivation
    span: AnnotationsBuilderCasesSpan
    body: JsonValue | None = None
    refused: str


type AnnotationsBuilderCasesCasesItem = (
    AnnotationsBuilderCasesTextBuilt
    | AnnotationsBuilderCasesTextRefused
    | AnnotationsBuilderCasesPdfBuilt
    | AnnotationsBuilderCasesPdfRefused
)


class AnnotationsBuilderCasesResourcesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: AnnotationsBuilderCasesMotivation
    body: JsonValue | None = None
    annotation: JsonValue


class AnnotationsBuilderCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    unstated: AnnotationsBuilderCasesUnstated
    builders: list[str]
    cases: list[AnnotationsBuilderCasesCasesItem]
    resources: list[AnnotationsBuilderCasesResourcesItem]


type AnnotationsIdCasesMotivation = Literal["assessing", "commenting", "highlighting", "linking", "tagging"]


class AnnotationsIdCasesDerived(WireModel, frozen=True, extra="forbid"):
    why: str
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: AnnotationsIdCasesMotivation
    anchor: str
    body: JsonValue | None = None
    id: str


class AnnotationsIdCasesRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: AnnotationsIdCasesMotivation
    anchor: str
    body: JsonValue
    refused: Literal[True]


type AnnotationsIdCasesCasesItem = AnnotationsIdCasesDerived | AnnotationsIdCasesRefused


class AnnotationsIdCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[AnnotationsIdCasesCasesItem]


type AnnotationsMediaFragmentCasesUnit = Literal["pixel", "percent"]


class AnnotationsMediaFragmentCasesRegion(WireModel, frozen=True, extra="forbid"):
    unit: AnnotationsMediaFragmentCasesUnit
    x: int
    y: int
    width: int
    height: int


class AnnotationsMediaFragmentCasesFound(WireModel, frozen=True, extra="forbid"):
    start: float
    end: float | None
    region: AnnotationsMediaFragmentCasesRegion | None


class AnnotationsMediaFragmentCasesReadItem(WireModel, frozen=True, extra="forbid"):
    why: str
    fragment: str
    found: AnnotationsMediaFragmentCasesFound | None


class AnnotationsMediaFragmentCasesWrittenItem(WireModel, frozen=True, extra="forbid"):
    why: str
    start: float
    end: float
    fragment: str | None


class AnnotationsMediaFragmentCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    read: list[AnnotationsMediaFragmentCasesReadItem]
    written: list[AnnotationsMediaFragmentCasesWrittenItem]


class AnnotationsPdfFragmentCasesPdfCoordinate(WireModel, frozen=True, extra="forbid"):
    page: int
    x: float
    y: float
    width: float
    height: float


class AnnotationsPdfFragmentCasesReadItem(WireModel, frozen=True, extra="forbid"):
    why: str
    selector: JsonValue
    rectangle: AnnotationsPdfFragmentCasesPdfCoordinate | None


class AnnotationsPdfFragmentCasesWritten(WireModel, frozen=True, extra="forbid"):
    why: str
    rectangle: AnnotationsPdfFragmentCasesPdfCoordinate
    selector: JsonValue


class AnnotationsPdfFragmentCasesRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    rectangle: JsonValue
    refused: Literal[True]


type AnnotationsPdfFragmentCasesWrittenItem = AnnotationsPdfFragmentCasesWritten | AnnotationsPdfFragmentCasesRefused


class AnnotationsPdfFragmentCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    functions: list[str]
    read: list[AnnotationsPdfFragmentCasesReadItem]
    written: list[AnnotationsPdfFragmentCasesWrittenItem]


class AnnotationsPdfLocateCasesSpan(WireModel, frozen=True, extra="forbid"):
    start: int
    end: int


class AnnotationsPdfLocateCasesPdfCoordinate(WireModel, frozen=True, extra="forbid"):
    page: int
    x: float
    y: float
    width: float
    height: float


class AnnotationsPdfLocateCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    anchored: JsonValue
    span: AnnotationsPdfLocateCasesSpan
    overlapping: list[JsonValue]
    rects: list[AnnotationsPdfLocateCasesPdfCoordinate]
    fragments: list[str]


class AnnotationsPdfLocateCasesClaimsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    text: str
    claim: str
    spans: list[AnnotationsPdfLocateCasesSpan]


class AnnotationsPdfLocateCasesLanded(WireModel, frozen=True, extra="forbid"):
    page: int
    x: float
    y: float


class AnnotationsPdfLocateCasesLandingItem(WireModel, frozen=True, extra="forbid"):
    why: str
    text: str
    items: list[JsonValue]
    claim: str
    landed: AnnotationsPdfLocateCasesLanded
    span: AnnotationsPdfLocateCasesSpan | None


class AnnotationsPdfLocateCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[AnnotationsPdfLocateCasesCasesItem]
    claims: list[AnnotationsPdfLocateCasesClaimsItem]
    landing: list[AnnotationsPdfLocateCasesLandingItem]


class AnnotationsReaderCasesReads(WireModel, frozen=True, extra="forbid"):
    body_source: Annotated[str | None, Field(alias="bodySource")]
    is_body_resolved: Annotated[bool, Field(alias="isBodyResolved")]
    target_source: Annotated[str, Field(alias="targetSource")]
    target_selector: Annotated[JsonValue | None, Field(alias="targetSelector")]
    is_highlight: Annotated[bool, Field(alias="isHighlight")]
    is_reference: Annotated[bool, Field(alias="isReference")]
    is_assessment: Annotated[bool, Field(alias="isAssessment")]
    is_comment: Annotated[bool, Field(alias="isComment")]
    is_tag: Annotated[bool, Field(alias="isTag")]
    comment_text: Annotated[str | None, Field(alias="commentText")]
    is_stub_reference: Annotated[bool, Field(alias="isStubReference")]
    is_resolved_reference: Annotated[bool, Field(alias="isResolvedReference")]
    exact_text: Annotated[str, Field(alias="exactText")]
    annotation_exact_text: Annotated[str, Field(alias="annotationExactText")]
    text_quote_selector: Annotated[JsonValue | None, Field(alias="textQuoteSelector")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    tag_category: Annotated[str | None, Field(alias="tagCategory")]
    tag_schema_id: Annotated[str | None, Field(alias="tagSchemaId")]


class AnnotationsReaderCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    annotation: JsonValue
    reads: AnnotationsReaderCasesReads


class AnnotationsReaderCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    readers: list[str]
    cases: list[AnnotationsReaderCasesCasesItem]


class AnnotationsReconcileCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    text: str
    quoted: JsonValue
    reconciled: JsonValue | None


class AnnotationsReconcileCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[AnnotationsReconcileCasesCasesItem]


class AnnotationsRegionCasesRect(WireModel, frozen=True, extra="forbid"):
    x: float
    y: float
    width: float
    height: float


class AnnotationsRegionCasesCircle(WireModel, frozen=True, extra="forbid"):
    cx: float
    cy: float
    r: float


class AnnotationsRegionCasesPointsItem(WireModel, frozen=True, extra="forbid"):
    x: float
    y: float


class AnnotationsRegionCasesPolygon(WireModel, frozen=True, extra="forbid"):
    points: list[AnnotationsRegionCasesPointsItem]


type AnnotationsRegionCasesShape = AnnotationsRegionCasesRect | AnnotationsRegionCasesCircle | AnnotationsRegionCasesPolygon


class AnnotationsRegionCasesShapesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    svg: str
    shape: AnnotationsRegionCasesShape | None


class AnnotationsRegionCasesWrittenItem(WireModel, frozen=True, extra="forbid"):
    why: str
    shape: AnnotationsRegionCasesShape
    svg: str


class AnnotationsRegionCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    shapes: list[AnnotationsRegionCasesShapesItem]
    written: list[AnnotationsRegionCasesWrittenItem]


class AnnotationsSvgSizeCasesSize(WireModel, frozen=True, extra="forbid"):
    width: float
    height: float


class AnnotationsSvgSizeCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    width: str | None
    height: str | None
    view_box: Annotated[str | None, Field(alias="viewBox")]
    size: AnnotationsSvgSizeCasesSize


class AnnotationsSvgSizeCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[AnnotationsSvgSizeCasesCasesItem]


class AnnotationsTextUnderCasesPdfCoordinate(WireModel, frozen=True, extra="forbid"):
    page: int
    x: float
    y: float
    width: float
    height: float


class AnnotationsTextUnderCasesAnswered(WireModel, frozen=True, extra="forbid"):
    why: str
    anchored: JsonValue
    rect: AnnotationsTextUnderCasesPdfCoordinate
    under: str


class AnnotationsTextUnderCasesRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    anchored: JsonValue
    rect: AnnotationsTextUnderCasesPdfCoordinate
    refused: str


type AnnotationsTextUnderCasesCasesItem = AnnotationsTextUnderCasesAnswered | AnnotationsTextUnderCasesRefused


class AnnotationsTextUnderCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[AnnotationsTextUnderCasesCasesItem]


type ArchivistAcceptCasesRepresentationRel = Literal["display", "source", "thumbnail", "preview", "optimized", "anchored-text", "other"]


class ArchivistAcceptCasesRepresentationsItem(WireModel, frozen=True, extra="forbid"):
    name: str
    rel: ArchivistAcceptCasesRepresentationRel
    media_type: Annotated[str, Field(alias="mediaType")]


class ArchivistAcceptCasesGiven(WireModel, frozen=True, extra="forbid"):
    given: str


class ArchivistAcceptCasesDescribed(WireModel, frozen=True, extra="forbid"):
    described: Literal[True]


type ArchivistAcceptCasesRepresentationNotAcceptableCode = Literal["not-yet", "no-such-type"]


class ArchivistAcceptCasesRefused(WireModel, frozen=True, extra="forbid"):
    refused: ArchivistAcceptCasesRepresentationNotAcceptableCode


type ArchivistAcceptCasesAnswer = ArchivistAcceptCasesGiven | ArchivistAcceptCasesDescribed | ArchivistAcceptCasesRefused


class ArchivistAcceptCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    representations: list[ArchivistAcceptCasesRepresentationsItem]
    accept: list[str]
    answer: ArchivistAcceptCasesAnswer


class ArchivistAcceptCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ArchivistAcceptCasesCasesItem]


class ArchivistAskCasesAsked(WireModel, frozen=True, extra="forbid"):
    operation: str
    user_id: Annotated[str, Field(alias="userId")]
    payload: JsonValue


class ArchivistAskCasesRecordedItem(WireModel, frozen=True, extra="forbid"):
    type: str
    user_id: Annotated[str, Field(alias="userId")]
    instrument: JsonValue | None = None
    payload: JsonValue


class ArchivistAskCasesRecorded(WireModel, frozen=True, extra="forbid"):
    recorded: list[ArchivistAskCasesRecordedItem]


class ArchivistAskCasesRefused(WireModel, frozen=True, extra="forbid"):
    refusal: str
    filled: dict[str, str]


type ArchivistAskCasesComesTo = ArchivistAskCasesRecorded | ArchivistAskCasesRefused


class ArchivistAskCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    events: list[JsonValue]
    asked: ArchivistAskCasesAsked
    comes_to: Annotated[ArchivistAskCasesComesTo, Field(alias="comesTo")]


class ArchivistAskCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    resources: list[JsonValue]
    cases: list[ArchivistAskCasesCasesItem]


class ArchivistConversationFileCasesMessagesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    conversation_id: Annotated[str, Field(alias="conversationId")]
    turn_id: Annotated[str, Field(alias="turnId")]
    resource_id: Annotated[str, Field(alias="resourceId")]


type ArchivistConversationFileCasesGivenTextKind = Literal["instructions", "tool-definitions"]


class ArchivistConversationFileCasesGivenItem(WireModel, frozen=True, extra="forbid"):
    why: str
    made_as: Annotated[ArchivistConversationFileCasesGivenTextKind, Field(alias="madeAs")]
    sent: str
    kept: str
    name: str
    format: str
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    resource_id: Annotated[str, Field(alias="resourceId")]


class ArchivistConversationFileCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    messages: list[ArchivistConversationFileCasesMessagesItem]
    given: list[ArchivistConversationFileCasesGivenItem]


class ArchivistEventRuleCasesView(WireModel, frozen=True, extra="forbid"):
    view: JsonValue


class ArchivistEventRuleCasesVocabulary(WireModel, frozen=True, extra="forbid"):
    entity_types: Annotated[JsonValue, Field(alias="entityTypes")]
    tag_schemas: Annotated[JsonValue, Field(alias="tagSchemas")]


class ArchivistEventRuleCasesConversation(WireModel, frozen=True, extra="forbid"):
    conversation: JsonValue
    runs: list[JsonValue]


class ArchivistEventRuleCasesMisfit(WireModel, frozen=True, extra="forbid"):
    does_not_fit: Annotated[Literal[True], Field(alias="doesNotFit")]


type ArchivistEventRuleCasesComesTo = (
    ArchivistEventRuleCasesView | ArchivistEventRuleCasesVocabulary | ArchivistEventRuleCasesConversation | ArchivistEventRuleCasesMisfit
)


class ArchivistEventRuleCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    events: list[JsonValue]
    comes_to: Annotated[ArchivistEventRuleCasesComesTo, Field(alias="comesTo")]


class ArchivistEventRuleCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ArchivistEventRuleCasesCasesItem]


class ArchivistExampleCasesContentItem(WireModel, frozen=True, extra="forbid"):
    path: str
    text: str


class ArchivistExampleCasesFilesItem(WireModel, frozen=True, extra="forbid"):
    path: str
    text: str
    value: JsonValue | None = None


class ArchivistExampleCasesDerivedItem(WireModel, frozen=True, extra="forbid"):
    path: str
    value: JsonValue


class ArchivistExampleCasesConversationsItem(WireModel, frozen=True, extra="forbid"):
    conversation: JsonValue
    runs: list[JsonValue]


class ArchivistExampleCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    content: list[ArchivistExampleCasesContentItem]
    files: list[ArchivistExampleCasesFilesItem]
    derived: list[ArchivistExampleCasesDerivedItem]
    conversations: list[ArchivistExampleCasesConversationsItem]


class ArchivistExampleCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ArchivistExampleCasesCasesItem]


class ArchivistLeanAskCasesArchivistAskCasesAsked(WireModel, frozen=True, extra="forbid"):
    operation: str
    user_id: Annotated[str, Field(alias="userId")]
    payload: JsonValue


class ArchivistLeanAskCasesArchivistAskCasesRecordedItem(WireModel, frozen=True, extra="forbid"):
    type: str
    user_id: Annotated[str, Field(alias="userId")]
    instrument: JsonValue | None = None
    payload: JsonValue


class ArchivistLeanAskCasesRecorded(WireModel, frozen=True, extra="forbid"):
    recorded: list[ArchivistLeanAskCasesArchivistAskCasesRecordedItem]


class ArchivistLeanAskCasesRefused(WireModel, frozen=True, extra="forbid"):
    refusal: str
    filled: dict[str, str]


type ArchivistLeanAskCasesArchivistAskCasesComesTo = ArchivistLeanAskCasesRecorded | ArchivistLeanAskCasesRefused


class ArchivistLeanAskCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    axioms: list[str]
    events: list[JsonValue]
    asked: ArchivistLeanAskCasesArchivistAskCasesAsked
    comes_to: Annotated[ArchivistLeanAskCasesArchivistAskCasesComesTo, Field(alias="comesTo")]


class ArchivistLeanAskCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ArchivistLeanAskCasesCasesItem]


class ArchivistLeanEventRuleCasesView(WireModel, frozen=True, extra="forbid"):
    view: JsonValue


class ArchivistLeanEventRuleCasesVocabulary(WireModel, frozen=True, extra="forbid"):
    entity_types: Annotated[JsonValue, Field(alias="entityTypes")]
    tag_schemas: Annotated[JsonValue, Field(alias="tagSchemas")]


class ArchivistLeanEventRuleCasesConversation(WireModel, frozen=True, extra="forbid"):
    conversation: JsonValue
    runs: list[JsonValue]


class ArchivistLeanEventRuleCasesMisfit(WireModel, frozen=True, extra="forbid"):
    does_not_fit: Annotated[Literal[True], Field(alias="doesNotFit")]


type ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo = (
    ArchivistLeanEventRuleCasesView
    | ArchivistLeanEventRuleCasesVocabulary
    | ArchivistLeanEventRuleCasesConversation
    | ArchivistLeanEventRuleCasesMisfit
)


class ArchivistLeanEventRuleCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    axioms: list[str]
    events: list[JsonValue]
    comes_to: Annotated[ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo, Field(alias="comesTo")]


class ArchivistLeanEventRuleCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ArchivistLeanEventRuleCasesCasesItem]


class ArchivistShardCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    key: str
    shard: str


class ArchivistShardCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ArchivistShardCasesCasesItem]


type BusAnswerCasesOperationName = Literal[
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
]


class BusAnswerCasesBusFrame(WireModel, frozen=True, extra="forbid"):
    channel: str
    correlation_id: Annotated[str | None, Field(alias="correlationId")] = None
    payload: JsonValue
    scope: str | None = None


class BusAnswerCasesAnswers(WireModel, frozen=True, extra="forbid"):
    answers: JsonValue


class BusAnswerCasesFails(WireModel, frozen=True, extra="forbid"):
    fails: JsonValue


class BusAnswerCasesRaises(WireModel, frozen=True, extra="forbid"):
    raises: str


type BusAnswerCasesHandled = BusAnswerCasesAnswers | BusAnswerCasesFails | BusAnswerCasesRaises


class BusAnswerCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    operation: BusAnswerCasesOperationName
    frame: BusAnswerCasesBusFrame
    handled: BusAnswerCasesHandled | None = None
    sends: BusAnswerCasesBusFrame | None


class BusAnswerCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[BusAnswerCasesCasesItem]


class BusEventIdCasesBusFrame(WireModel, frozen=True, extra="forbid"):
    channel: str
    correlation_id: Annotated[str | None, Field(alias="correlationId")] = None
    payload: JsonValue
    scope: str | None = None


class BusEventIdCasesPersisted(WireModel, frozen=True, extra="forbid"):
    persisted: str


class BusEventIdCasesReply(WireModel, frozen=True, extra="forbid"):
    reply: str


class BusEventIdCasesEphemeral(WireModel, frozen=True, extra="forbid"):
    ephemeral: Literal[True]


type BusEventIdCasesId = BusEventIdCasesPersisted | BusEventIdCasesReply | BusEventIdCasesEphemeral


class BusEventIdCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    frame: BusEventIdCasesBusFrame
    id: BusEventIdCasesId


class BusEventIdCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[BusEventIdCasesCasesItem]


class BusFrameCasesBusFrame(WireModel, frozen=True, extra="forbid"):
    channel: str
    correlation_id: Annotated[str | None, Field(alias="correlationId")] = None
    payload: JsonValue
    scope: str | None = None


class BusFrameCasesDelivered(WireModel, frozen=True, extra="forbid"):
    why: str
    frame: BusFrameCasesBusFrame
    read: JsonValue | None = None


type BusFrameCasesFrameRefusalReason = Literal["lacks", "malformed"]

type BusFrameCasesTold = Literal["readers", "failure-report"]

type BusFrameCasesPayload = Literal["as it came", "none"]

type BusFrameCasesRequest = Literal["fails", "waits"]


class BusFrameCasesFrameRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    frame: JsonValue
    refused: Literal[True]
    member: str
    reason: BusFrameCasesFrameRefusalReason
    told: BusFrameCasesTold
    payload: BusFrameCasesPayload
    correlation_id: Annotated[str | None, Field(alias="correlationId")] = None
    request: BusFrameCasesRequest | None = None


class BusFrameCasesLineRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    data: str
    refused: Literal[True]
    member: str
    reason: BusFrameCasesFrameRefusalReason
    told: BusFrameCasesTold
    payload: Literal["none"]
    correlation_id: Annotated[str | None, Field(alias="correlationId")] = None
    request: BusFrameCasesRequest | None = None


type BusFrameCasesCasesItem = BusFrameCasesDelivered | BusFrameCasesFrameRefused | BusFrameCasesLineRefused


class BusFrameCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[BusFrameCasesCasesItem]


class BusLogCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    channel: str | None = None
    payload: dict[str, JsonValue]
    shown: dict[str, JsonValue]


class BusLogCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    names: list[str]
    cases: list[BusLogCasesCasesItem]


class BusRegistryChannelOrder(WireModel, frozen=True, extra="forbid"):
    event_map: Annotated[list[str], Field(alias="eventMap")]
    schemas: list[str]


class BusRegistrySection(WireModel, frozen=True, extra="forbid"):
    section: str


class BusRegistryObject(WireModel, frozen=True, extra="forbid"):
    items: list[str]


type BusRegistryEventNameItem = str | BusRegistryObject


class BusRegistryComment(WireModel, frozen=True, extra="forbid"):
    comment: list[BusRegistryEventNameItem]


class BusRegistryDoc(WireModel, frozen=True, extra="forbid"):
    doc: list[BusRegistryEventNameItem]


type BusRegistryLeadItem = Literal[""] | BusRegistrySection | BusRegistryComment | BusRegistryDoc


class BusRegistryDocs(WireModel, frozen=True, extra="forbid"):
    lead: list[BusRegistryLeadItem]
    trailing: str


class BusRegistrySchema(WireModel, frozen=True, extra="forbid"):
    channel: str
    shape: Literal["schema"]
    schema_: Annotated[str, Field(alias="schema")]
    validate_: Annotated[str | None, Field(alias="validate")]
    docs: BusRegistryDocs
    schema_docs: Annotated[BusRegistryDocs, Field(alias="schemaDocs")]


class BusRegistryEnvelope(WireModel, frozen=True, extra="forbid"):
    channel: str
    shape: Literal["envelope"]
    schema_: Annotated[str, Field(alias="schema")]
    validate_: Annotated[str | None, Field(alias="validate")]
    docs: BusRegistryDocs
    schema_docs: Annotated[BusRegistryDocs, Field(alias="schemaDocs")]


type BusRegistryKind = Literal["resource", "vocabulary", "principal", "conversation"]


class BusRegistryStream(WireModel, frozen=True, extra="forbid"):
    kind: BusRegistryKind
    named_by: Annotated[str | None, Field(alias="namedBy")] = None


class BusRegistryStoredEvent(WireModel, frozen=True, extra="forbid"):
    channel: str
    shape: Literal["storedEvent"]
    event: str
    payload: str
    enriched: Literal[True] | None = None
    stream: BusRegistryStream
    validate_: Annotated[str | None, Field(alias="validate")]
    docs: BusRegistryDocs
    schema_docs: Annotated[BusRegistryDocs, Field(alias="schemaDocs")]


class BusRegistryVoid(WireModel, frozen=True, extra="forbid"):
    channel: str
    shape: Literal["void"]
    validate_: Annotated[str | None, Field(alias="validate")]
    docs: BusRegistryDocs
    schema_docs: Annotated[BusRegistryDocs, Field(alias="schemaDocs")]


class BusRegistryEmpty(WireModel, frozen=True, extra="forbid"):
    channel: str
    shape: Literal["empty"]
    validate_: Annotated[str | None, Field(alias="validate")]
    docs: BusRegistryDocs
    schema_docs: Annotated[BusRegistryDocs, Field(alias="schemaDocs")]


type BusRegistryChannelsItem = Annotated[
    BusRegistrySchema | BusRegistryEnvelope | BusRegistryStoredEvent | BusRegistryVoid | BusRegistryEmpty, Field(discriminator="shape")
]

type BusRegistryServiceTelemetryTelemetryServicesItem = Literal[
    "archivist", "dispatcher", "gateway", "librarian", "smelter", "weaver", "worker"
]


class BusRegistryOperationsItem(WireModel, frozen=True, extra="forbid"):
    request: str
    result: str
    failure: str
    answered_by: Annotated[BusRegistryServiceTelemetryTelemetryServicesItem, Field(alias="answeredBy")]
    docs: BusRegistryDocs


class BusRegistryBusRegistryDocs(WireModel, frozen=True, extra="forbid"):
    event_name: Annotated[list[BusRegistryEventNameItem], Field(alias="eventName")]
    enriched_events: Annotated[list[BusRegistryEventNameItem], Field(alias="enrichedEvents")]
    channel_schemas: Annotated[list[BusRegistryEventNameItem], Field(alias="channelSchemas")]
    emittable_channel: Annotated[list[BusRegistryEventNameItem], Field(alias="emittableChannel")]


class BusRegistryInProcess(WireModel, frozen=True, extra="forbid"):
    doc: list[BusRegistryEventNameItem]
    channels: list[str]


class BusRegistryBusRegistryKind(WireModel, frozen=True, extra="forbid"):
    doc: list[BusRegistryEventNameItem]
    command: list[str]
    event: list[str]


class BusRegistryAudience(WireModel, frozen=True, extra="forbid"):
    doc: list[BusRegistryEventNameItem]
    everyone: list[str]
    scoped: list[str]
    declared: list[str]


class BusRegistryEffect(WireModel, frozen=True, extra="forbid"):
    doc: list[BusRegistryEventNameItem]
    writes: list[str]
    reads: list[str]


class BusRegistryRolesItem(WireModel, frozen=True, extra="forbid"):
    role: str
    channels: list[str]


class BusRegistryMayEmit(WireModel, frozen=True, extra="forbid"):
    doc: list[BusRegistryEventNameItem]
    anyone: list[str]
    roles: list[BusRegistryRolesItem]
    nobody: list[str]
    replies: str


class BusRegistryTakesNoneItem(WireModel, frozen=True, extra="forbid"):
    why: str
    channels: list[str]


class BusRegistryInstrument(WireModel, frozen=True, extra="forbid"):
    doc: list[BusRegistryEventNameItem]
    field: str
    takes: list[str]
    takes_none: Annotated[list[BusRegistryTakesNoneItem], Field(alias="takesNone")]


class BusRegistryTrace(WireModel, frozen=True, extra="forbid"):
    meaning: str
    field: str


class BusRegistryStamps(WireModel, frozen=True, extra="forbid"):
    meaning: str
    emitter: str


class BusRegistryTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    channel_order: Annotated[BusRegistryChannelOrder, Field(alias="channelOrder")]
    channels: list[BusRegistryChannelsItem]
    operations: list[BusRegistryOperationsItem]
    docs: BusRegistryBusRegistryDocs
    in_process: Annotated[BusRegistryInProcess, Field(alias="inProcess")]
    kind: BusRegistryBusRegistryKind
    audience: BusRegistryAudience
    effect: BusRegistryEffect
    may_emit: Annotated[BusRegistryMayEmit, Field(alias="mayEmit")]
    instrument: BusRegistryInstrument
    trace: BusRegistryTrace
    stamps: BusRegistryStamps


type ClientClockCasesSubject = Literal[
    "degradedStream",
    "deviceGrant",
    "handoffLinger",
    "heldJobStall",
    "invalidationWindow",
    "refusedAccountToken",
    "refusedAgentGrant",
    "refusedAgentSignIn",
    "refusedBusRequest",
    "refusedStream",
    "renewal",
    "saveDebounce",
    "scopeLetGo",
    "scopeTaken",
    "sharedAccountToken",
    "timedOutBusRequest",
    "unansweredEmit",
    "unansweredRequest",
    "unansweredStream",
    "unreachableAgentSignIn",
]


class ClientClockCasesCounted(WireModel, frozen=True, extra="forbid"):
    counted: int


class ClientClockCasesObject(WireModel, frozen=True, extra="forbid"):
    timing: str
    times: float | None = None
    plus_ms: Annotated[int | None, Field(alias="plusMs")] = None


type ClientClockCasesPassPass = int | ClientClockCasesObject


class ClientClockCasesPass(WireModel, frozen=True, extra="forbid"):
    pass_: Annotated[ClientClockCasesPassPass, Field(alias="pass")]


type ClientClockCasesItemStepsItem = Literal["settle", "act"]

type ClientClockCasesStepsItem = ClientClockCasesItemStepsItem | ClientClockCasesCounted | ClientClockCasesPass


class ClientClockCasesGiven(WireModel, frozen=True, extra="forbid"):
    retry_after_seconds: Annotated[int | None, Field(alias="retryAfterSeconds")] = None
    lifetime_seconds: Annotated[int | None, Field(alias="lifetimeSeconds")] = None
    interval_seconds: Annotated[int | None, Field(alias="intervalSeconds")] = None
    answers: list[str] | None = None
    status: int | None = None


class ClientClockCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    subject: ClientClockCasesSubject
    case: str
    steps: list[ClientClockCasesStepsItem]
    given: ClientClockCasesGiven | None = None


class ClientClockCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ClientClockCasesCasesItem]


class ClientRegistryTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    types: dict[str, JsonValue]


class ClientShapeCasesShapeAccepted(WireModel, frozen=True, extra="forbid"):
    why: str
    schema_: Annotated[str, Field(alias="schema")]
    value: JsonValue


type ClientShapeCasesFrameRefusalReason = Literal["lacks", "malformed"]


class ClientShapeCasesShapeRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    schema_: Annotated[str, Field(alias="schema")]
    value: JsonValue
    refused: Literal[True]
    member: str
    reason: ClientShapeCasesFrameRefusalReason


type ClientShapeCasesCasesItem = ClientShapeCasesShapeAccepted | ClientShapeCasesShapeRefused


class ClientShapeCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ClientShapeCasesCasesItem]


class ClientStateUnitsFixtures(WireModel, frozen=True, extra="forbid"):
    context: JsonValue
    generation: JsonValue


type ClientStateUnitsAnswers = Literal["refuses", "never"]


class ClientStateUnitsTransport(WireModel, frozen=True, extra="forbid"):
    answers: ClientStateUnitsAnswers
    replies: dict[str, list[JsonValue]] | None = None
    delay_ms: Annotated[int | None, Field(alias="delayMs")] = None


class ClientStateUnitsObject(WireModel, frozen=True, extra="forbid"):
    timing: str
    times: float | None = None
    plus_ms: Annotated[int | None, Field(alias="plusMs")] = None


type ClientStateUnitsPass = int | ClientStateUnitsObject


class ClientStateUnitsMadeValue(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str | None, Field(alias="resourceId")] = None
    locale: str | None = None
    delay_ms: Annotated[ClientStateUnitsPass | None, Field(alias="delayMs")] = None
    debounce_ms: Annotated[int | None, Field(alias="debounceMs")] = None
    initial_query: Annotated[str | None, Field(alias="initialQuery")] = None


class ClientStateUnitsSay(WireModel, frozen=True, extra="forbid"):
    say: str
    correlation_id: Annotated[str | None, Field(alias="correlationId")] = None
    payload: JsonValue


class ClientStateUnitsDeliver(WireModel, frozen=True, extra="forbid"):
    deliver: str
    correlation_id: Annotated[str | None, Field(alias="correlationId")] = None
    payload: JsonValue


class ClientStateUnitsAnswer(WireModel, frozen=True, extra="forbid"):
    answer: str
    nth: int
    reply: str
    payload: JsonValue


class ClientStateUnitsInvoke(WireModel, frozen=True, extra="forbid"):
    invoke: str
    of: str
    args: dict[str, JsonValue]


class ClientStateUnitsStepsItemPass(WireModel, frozen=True, extra="forbid"):
    pass_: Annotated[ClientStateUnitsPass, Field(alias="pass")]


class ClientStateUnitsDispose(WireModel, frozen=True, extra="forbid"):
    dispose: str


class ClientStateUnitsAnswerSearch(WireModel, frozen=True, extra="forbid"):
    answer_search: Annotated[int, Field(alias="answerSearch")]
    results: list[str] | None


class ClientStateUnitsExpect(WireModel, frozen=True, extra="forbid"):
    expect: dict[str, dict[str, JsonValue]]


class ClientStateUnitsSentPayloads(WireModel, frozen=True, extra="forbid"):
    sent: str
    payloads: list[JsonValue]


class ClientStateUnitsSentCount(WireModel, frozen=True, extra="forbid"):
    sent: str
    count: int


class ClientStateUnitsNothingSent(WireModel, frozen=True, extra="forbid"):
    nothing_sent: Annotated[Literal[True], Field(alias="nothingSent")]


class ClientStateUnitsCorrelationIdObject(WireModel, frozen=True, extra="forbid"):
    sent: str
    nth: int


type ClientStateUnitsCorrelationId = str | ClientStateUnitsCorrelationIdObject


class ClientStateUnitsHeardItem(WireModel, frozen=True, extra="forbid"):
    channel: str
    correlation_id: Annotated[ClientStateUnitsCorrelationId | None, Field(alias="correlationId")] = None
    payload: JsonValue


class ClientStateUnitsHeard(WireModel, frozen=True, extra="forbid"):
    heard: list[ClientStateUnitsHeardItem]


class ClientStateUnitsEnded(WireModel, frozen=True, extra="forbid"):
    ended: dict[str, list[str]]


class ClientStateUnitsBusDestroyed(WireModel, frozen=True, extra="forbid"):
    bus_destroyed: Annotated[bool, Field(alias="busDestroyed")]


class ClientStateUnitsSearched(WireModel, frozen=True, extra="forbid"):
    searched: list[str]


class ClientStateUnitsReopen(WireModel, frozen=True, extra="forbid"):
    reopen: Literal[True]


type ClientStateUnitsStepsItem = (
    Literal["settle"]
    | ClientStateUnitsSay
    | ClientStateUnitsDeliver
    | ClientStateUnitsAnswer
    | ClientStateUnitsInvoke
    | ClientStateUnitsStepsItemPass
    | ClientStateUnitsDispose
    | ClientStateUnitsAnswerSearch
    | ClientStateUnitsExpect
    | ClientStateUnitsSentPayloads
    | ClientStateUnitsSentCount
    | ClientStateUnitsNothingSent
    | ClientStateUnitsHeard
    | ClientStateUnitsEnded
    | ClientStateUnitsBusDestroyed
    | ClientStateUnitsSearched
    | ClientStateUnitsReopen
)


class ClientStateUnitsCasesItem(WireModel, frozen=True, extra="forbid"):
    unit: str
    case: str
    transport: ClientStateUnitsTransport
    made: dict[str, ClientStateUnitsMadeValue]
    listen: list[str] | None = None
    steps: list[ClientStateUnitsStepsItem]


class ClientStateUnitsTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    fixtures: ClientStateUnitsFixtures
    cases: list[ClientStateUnitsCasesItem]


class ClientSurfaceShapes(WireModel, frozen=True, extra="forbid"):
    promise: str
    stream: str
    delegation: str
    upload: str
    cache: str
    signal: str
    count: str
    events: str
    claims: str


class ClientSurfaceVia(WireModel, frozen=True, extra="forbid"):
    request: str
    emit: str
    local: str
    content: str
    gateway: str
    observes: str


class ClientSurfaceFixtures(WireModel, frozen=True, extra="forbid"):
    context: JsonValue
    selector: JsonValue


type ClientSurfaceShape = Literal["promise", "stream", "delegation", "upload", "cache", "signal", "count", "events", "claims"]


class ClientSurfaceRequest(WireModel, frozen=True, extra="forbid"):
    request: str


class ClientSurfaceEmit(WireModel, frozen=True, extra="forbid"):
    emit: str


class ClientSurfaceLocal(WireModel, frozen=True, extra="forbid"):
    local: str


class ClientSurfaceContent(WireModel, frozen=True, extra="forbid"):
    content: str


class ClientSurfaceGateway(WireModel, frozen=True, extra="forbid"):
    gateway: str


class ClientSurfaceObserves(WireModel, frozen=True, extra="forbid"):
    observes: str


type ClientSurfaceItemVia = (
    ClientSurfaceRequest | ClientSurfaceEmit | ClientSurfaceLocal | ClientSurfaceContent | ClientSurfaceGateway | ClientSurfaceObserves
)


class ClientSurfaceValueSchema(WireModel, frozen=True, extra="forbid"):
    type_parameter: Annotated[str, Field(alias="typeParameter")]


class ClientSurfaceByMember(WireModel, frozen=True, extra="forbid"):
    member: str


class ClientSurfaceByParameter(WireModel, frozen=True, extra="forbid"):
    parameter: str


type ClientSurfaceBy = ClientSurfaceByMember | ClientSurfaceByParameter

type ClientSurfaceIn = Literal["takes", "channels", "request", "result"]


class ClientSurfaceDecided(WireModel, frozen=True, extra="forbid"):
    by: ClientSurfaceBy
    in_: Annotated[ClientSurfaceIn, Field(alias="in")]


class ClientSurfaceItemValueSchema(WireModel, frozen=True, extra="forbid"):
    decided: ClientSurfaceDecided


type ClientSurfaceTypeArgumentsValue = ClientSurfaceValueSchema | ClientSurfaceItemValueSchema


class ClientSurfaceReference(WireModel, frozen=True, extra="forbid"):
    ref: Annotated[str, Field(alias="$ref")]
    type_arguments: Annotated[dict[str, ClientSurfaceTypeArgumentsValue] | None, Field(alias="typeArguments")] = None


type ClientSurfaceType = Literal["integer", "string", "boolean"]


class ClientSurfaceScalar(WireModel, frozen=True, extra="forbid"):
    type: ClientSurfaceType
    minimum: int | None = None
    maximum: int | None = None
    format: Literal["date-time"] | None = None
    description: str


type ClientSurfaceSchema = ClientSurfaceReference | ClientSurfaceScalar | ClientSurfaceValueSchema | ClientSurfaceItemValueSchema


class ClientSurfaceValue(WireModel, frozen=True, extra="forbid"):
    parameter: str
    schema_: Annotated[ClientSurfaceSchema | None, Field(alias="schema")] = None
    required: bool
    absent: bool | None = None
    refused: ClientSurfaceReference | None = None


class ClientSurfaceHanded(WireModel, frozen=True, extra="forbid"):
    parameter: str
    handed: str
    schema_: Annotated[ClientSurfaceSchema, Field(alias="schema")]


class ClientSurfaceCallback(WireModel, frozen=True, extra="forbid"):
    parameter: str
    calls: ClientSurfaceSchema
    required: bool
    returns: ClientSurfaceSchema | None


type ClientSurfaceParametersItem = ClientSurfaceValue | ClientSurfaceHanded | ClientSurfaceCallback


class ClientSurfaceThenItemRequest(WireModel, frozen=True, extra="forbid"):
    request: str
    sends: JsonValue


class ClientSurfaceThenItemContent(WireModel, frozen=True, extra="forbid"):
    content: str
    sends: JsonValue


type ClientSurfaceThenItem = ClientSurfaceThenItemRequest | ClientSurfaceThenItemContent


class ClientSurfaceCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str | None = None
    args: JsonValue
    sends: JsonValue
    answers: JsonValue | None = None
    then: list[ClientSurfaceThenItem] | None = None
    correlation_id: Annotated[str | None, Field(alias="correlationId")] = None


class ClientSurfaceMethodsItem(WireModel, frozen=True, extra="forbid"):
    method: str
    shape: ClientSurfaceShape
    via: ClientSurfaceItemVia
    parameters: list[ClientSurfaceParametersItem]
    returns: ClientSurfaceSchema | None
    cases: list[ClientSurfaceCasesItem]


class ClientSurfaceNamespacesItem(WireModel, frozen=True, extra="forbid"):
    namespace: str
    docs: str
    methods: list[ClientSurfaceMethodsItem]


class ClientSurfaceNamedValue(WireModel, frozen=True, extra="forbid"):
    name: str
    why: str


class ClientSurfaceGivesValue(WireModel, frozen=True, extra="forbid"):
    form: Literal["value"]
    schema_: Annotated[ClientSurfaceSchema | None, Field(alias="schema")] = None
    absent: bool | None = None


class ClientSurfaceWatched(WireModel, frozen=True, extra="forbid"):
    form: Literal["watched"]
    schema_: Annotated[ClientSurfaceSchema | None, Field(alias="schema")] = None
    absent: bool | None = None


class ClientSurfaceStream(WireModel, frozen=True, extra="forbid"):
    form: Literal["stream"]
    schema_: Annotated[ClientSurfaceSchema | None, Field(alias="schema")] = None


class ClientSurfaceSettles(WireModel, frozen=True, extra="forbid"):
    form: Literal["settles"]


class ClientSurfaceCancels(WireModel, frozen=True, extra="forbid"):
    form: Literal["cancels"]


class ClientSurfaceReturnsHanded(WireModel, frozen=True, extra="forbid"):
    handed: str


class ClientSurfaceReturnsFunction(WireModel, frozen=True, extra="forbid"):
    function: str


class ClientSurfaceReturnsStream(WireModel, frozen=True, extra="forbid"):
    stream: ClientSurfaceSchema
    refused: ClientSurfaceReference | None = None


class ClientSurfaceItems(WireModel, frozen=True, extra="forbid"):
    list: ClientSurfaceSchema


type ClientSurfaceReturns = (
    ClientSurfaceReference
    | ClientSurfaceScalar
    | ClientSurfaceValueSchema
    | ClientSurfaceItemValueSchema
    | ClientSurfaceReturnsHanded
    | ClientSurfaceReturnsFunction
    | ClientSurfaceReturnsStream
    | ClientSurfaceItems
)


class ClientSurfaceSignature(WireModel, frozen=True, extra="forbid"):
    parameters: list[ClientSurfaceParametersItem]
    returns: ClientSurfaceReturns | None
    absent: bool | None = None


class ClientSurfaceFunction(WireModel, frozen=True, extra="forbid"):
    form: Literal["function"]
    signature: ClientSurfaceSignature | None = None


type ClientSurfaceGives = Annotated[
    ClientSurfaceGivesValue
    | ClientSurfaceWatched
    | ClientSurfaceStream
    | ClientSurfaceSettles
    | ClientSurfaceCancels
    | ClientSurfaceFunction,
    Field(discriminator="form"),
]


class ClientSurfaceMembersItem(WireModel, frozen=True, extra="forbid"):
    member: str
    named: dict[str, ClientSurfaceNamedValue] | None = None
    takes: dict[str, str] | None = None
    gives: ClientSurfaceGives


class ClientSurfaceWorkerItem(WireModel, frozen=True, extra="forbid"):
    handed: str
    docs: str
    record: str | None = None
    members: list[ClientSurfaceMembersItem]


class ClientSurfaceTypeParametersItem(WireModel, frozen=True, extra="forbid"):
    name: str
    docs: str


class ClientSurfaceItemMembersItem(WireModel, frozen=True, extra="forbid"):
    member: str
    gives: ClientSurfaceGives


class ClientSurfaceStateUnitsItem(WireModel, frozen=True, extra="forbid"):
    unit: str
    docs: str
    made: dict[str, str]
    made_by: Annotated[dict[str, str], Field(alias="madeBy")]
    type_parameters: Annotated[list[ClientSurfaceTypeParametersItem] | None, Field(alias="typeParameters")] = None
    members: list[ClientSurfaceItemMembersItem]


class ClientSurfaceWireMembersItem(WireModel, frozen=True, extra="forbid"):
    member: str
    gives: ClientSurfaceGives


class ClientSurfaceWire(WireModel, frozen=True, extra="forbid"):
    docs: str
    made: dict[str, str]
    members: list[ClientSurfaceWireMembersItem]


class ClientSurfaceStorageMembersItem(WireModel, frozen=True, extra="forbid"):
    member: str


class ClientSurfaceStorage(WireModel, frozen=True, extra="forbid"):
    docs: str
    made: dict[str, str]
    members: list[ClientSurfaceStorageMembersItem]


class ClientSurfaceReader(WireModel, frozen=True, extra="forbid"):
    member: str
    kind: Literal["reader"]


class ClientSurfaceModulesItemMembersItemFunction(WireModel, frozen=True, extra="forbid"):
    member: str
    kind: Literal["function"]
    named: dict[str, str] | None = None


class ClientSurfaceModulesItemMembersItemType(WireModel, frozen=True, extra="forbid"):
    member: str
    kind: Literal["type"]
    named: dict[str, str] | None = None
    fields_named: Annotated[dict[str, dict[str, str]] | None, Field(alias="fieldsNamed")] = None
    fields: list[str] | None = None


class ClientSurfaceNames(WireModel, frozen=True, extra="forbid"):
    replies_of: Annotated[list[str], Field(alias="repliesOf")]
    channels: list[str]


class ClientSurfaceConstant(WireModel, frozen=True, extra="forbid"):
    member: str
    kind: Literal["constant"]
    named: dict[str, str] | None = None
    names: ClientSurfaceNames | None = None
    value: JsonValue | None = None


type ClientSurfaceModulesItemMembersItem = Annotated[
    ClientSurfaceReader | ClientSurfaceModulesItemMembersItemFunction | ClientSurfaceModulesItemMembersItemType | ClientSurfaceConstant,
    Field(discriminator="kind"),
]


class ClientSurfaceModulesItem(WireModel, frozen=True, extra="forbid"):
    module: str
    docs: str
    members: list[ClientSurfaceModulesItemMembersItem]


class ClientSurfaceClockItem(WireModel, frozen=True, extra="forbid"):
    source: str
    docs: str
    type_words: Annotated[list[str], Field(alias="typeWords")]
    outside: dict[str, str]
    takes: dict[str, dict[str, list[str]]]


class ClientSurfaceTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    shapes: ClientSurfaceShapes
    via: ClientSurfaceVia
    fixtures: ClientSurfaceFixtures
    namespaces: list[ClientSurfaceNamespacesItem]
    worker: list[ClientSurfaceWorkerItem]
    state_units: Annotated[list[ClientSurfaceStateUnitsItem], Field(alias="stateUnits")]
    wire: ClientSurfaceWire
    storage: ClientSurfaceStorage
    modules: list[ClientSurfaceModulesItem]
    clock: list[ClientSurfaceClockItem]


class ClientTimingRetryBudget(WireModel, frozen=True, extra="forbid"):
    attempts: int
    initial_delay_ms: Annotated[int, Field(alias="initialDelayMs")]
    max_delay_ms: Annotated[int, Field(alias="maxDelayMs")]


type ClientTimingItemValue = int | ClientTimingRetryBudget

type ClientTimingRecord = Literal["client", "transport"]


class ClientTimingTimingItem(WireModel, frozen=True, extra="forbid"):
    name: str
    value: ClientTimingItemValue
    record: ClientTimingRecord | None = None
    member: str | None = None
    docs: str


class ClientTimingTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    timing: list[ClientTimingTimingItem]


class ControlLeanSequenceCasesLine(WireModel, frozen=True, extra="forbid"):
    what: Literal["line"]
    line: str


class ControlLeanSequenceCasesClose(WireModel, frozen=True, extra="forbid"):
    what: Literal["close"]


class ControlLeanSequenceCasesTell(WireModel, frozen=True, extra="forbid"):
    what: Literal["tell"]
    operation: int


class ControlLeanSequenceCasesGiveUpTurn(WireModel, frozen=True, extra="forbid"):
    what: Literal["give-up-turn"]
    operation: int


class ControlLeanSequenceCasesFinish(WireModel, frozen=True, extra="forbid"):
    what: Literal["finish"]
    operation: int


type ControlLeanSequenceCasesControlSequenceCasesDoes = Annotated[
    ControlLeanSequenceCasesLine
    | ControlLeanSequenceCasesClose
    | ControlLeanSequenceCasesTell
    | ControlLeanSequenceCasesGiveUpTurn
    | ControlLeanSequenceCasesFinish,
    Field(discriminator="what"),
]


class ControlLeanSequenceCasesBegins(WireModel, frozen=True, extra="forbid"):
    what: Literal["begins"]
    operation: int


class ControlLeanSequenceCasesTold(WireModel, frozen=True, extra="forbid"):
    what: Literal["told"]
    id: JsonValue


class ControlLeanSequenceCasesControlRequestCasesAnswer(WireModel, frozen=True, extra="forbid"):
    id: JsonValue
    result: Literal[True]


class ControlLeanSequenceCasesResult(WireModel, frozen=True, extra="forbid"):
    what: Literal["result"]
    answer: ControlLeanSequenceCasesControlRequestCasesAnswer


class ControlLeanSequenceCasesControlRequestCasesData(WireModel, frozen=True, extra="forbid"):
    code: str
    retryable: bool
    fields: list[str] | None = None
    supported: list[str] | None = None
    may_still_run: Annotated[bool | None, Field(alias="mayStillRun")] = None


class ControlLeanSequenceCasesControlRequestCasesError(WireModel, frozen=True, extra="forbid"):
    code: int
    data: ControlLeanSequenceCasesControlRequestCasesData | None = None


class ControlLeanSequenceCasesControlRequestCasesItemAnswer(WireModel, frozen=True, extra="forbid"):
    id: JsonValue | None
    error: ControlLeanSequenceCasesControlRequestCasesError


class ControlLeanSequenceCasesError(WireModel, frozen=True, extra="forbid"):
    what: Literal["error"]
    answer: ControlLeanSequenceCasesControlRequestCasesItemAnswer


class ControlLeanSequenceCasesExits(WireModel, frozen=True, extra="forbid"):
    what: Literal["exits"]


type ControlLeanSequenceCasesControlSequenceCasesSeenItem = Annotated[
    ControlLeanSequenceCasesBegins
    | ControlLeanSequenceCasesTold
    | ControlLeanSequenceCasesResult
    | ControlLeanSequenceCasesError
    | ControlLeanSequenceCasesExits,
    Field(discriminator="what"),
]


class ControlLeanSequenceCasesControlSequenceCasesStepsItem(WireModel, frozen=True, extra="forbid"):
    does: ControlLeanSequenceCasesControlSequenceCasesDoes
    seen: list[ControlLeanSequenceCasesControlSequenceCasesSeenItem]


class ControlLeanSequenceCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    axioms: list[str]
    steps: list[ControlLeanSequenceCasesControlSequenceCasesStepsItem]


class ControlLeanSequenceCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ControlLeanSequenceCasesCasesItem]


class ControlMethodsMethodsItem(WireModel, frozen=True, extra="forbid"):
    name: str
    params: str
    result: str
    exclusive: bool
    gives_up_turn: Annotated[bool, Field(alias="givesUpTurn")]
    sends: list[str]
    docs: str


type ControlMethodsControlSender = Literal["client", "launcher"]


class ControlMethodsNotificationsItem(WireModel, frozen=True, extra="forbid"):
    name: str
    from_: Annotated[ControlMethodsControlSender, Field(alias="from")]
    params: str
    docs: str


class ControlMethodsTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    api_version: Annotated[str, Field(alias="apiVersion")]
    error_data: Annotated[str, Field(alias="errorData")]
    methods: list[ControlMethodsMethodsItem]
    notifications: list[ControlMethodsNotificationsItem]


class ControlRequestCasesResult(WireModel, frozen=True, extra="forbid"):
    id: JsonValue
    result: Literal[True]


class ControlRequestCasesData(WireModel, frozen=True, extra="forbid"):
    code: str
    retryable: bool
    fields: list[str] | None = None
    supported: list[str] | None = None
    may_still_run: Annotated[bool | None, Field(alias="mayStillRun")] = None


class ControlRequestCasesErrorError(WireModel, frozen=True, extra="forbid"):
    code: int
    data: ControlRequestCasesData | None = None


class ControlRequestCasesError(WireModel, frozen=True, extra="forbid"):
    id: JsonValue | None
    error: ControlRequestCasesErrorError


type ControlRequestCasesAnswer = ControlRequestCasesResult | ControlRequestCasesError


class ControlRequestCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    name: str
    line: str
    answer: ControlRequestCasesAnswer | None


class ControlRequestCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ControlRequestCasesCasesItem]


class ControlSequenceCasesLine(WireModel, frozen=True, extra="forbid"):
    what: Literal["line"]
    line: str


class ControlSequenceCasesClose(WireModel, frozen=True, extra="forbid"):
    what: Literal["close"]


class ControlSequenceCasesTell(WireModel, frozen=True, extra="forbid"):
    what: Literal["tell"]
    operation: int


class ControlSequenceCasesGiveUpTurn(WireModel, frozen=True, extra="forbid"):
    what: Literal["give-up-turn"]
    operation: int


class ControlSequenceCasesFinish(WireModel, frozen=True, extra="forbid"):
    what: Literal["finish"]
    operation: int


type ControlSequenceCasesDoes = Annotated[
    ControlSequenceCasesLine
    | ControlSequenceCasesClose
    | ControlSequenceCasesTell
    | ControlSequenceCasesGiveUpTurn
    | ControlSequenceCasesFinish,
    Field(discriminator="what"),
]


class ControlSequenceCasesBegins(WireModel, frozen=True, extra="forbid"):
    what: Literal["begins"]
    operation: int


class ControlSequenceCasesTold(WireModel, frozen=True, extra="forbid"):
    what: Literal["told"]
    id: JsonValue


class ControlSequenceCasesControlRequestCasesAnswer(WireModel, frozen=True, extra="forbid"):
    id: JsonValue
    result: Literal[True]


class ControlSequenceCasesResult(WireModel, frozen=True, extra="forbid"):
    what: Literal["result"]
    answer: ControlSequenceCasesControlRequestCasesAnswer


class ControlSequenceCasesControlRequestCasesData(WireModel, frozen=True, extra="forbid"):
    code: str
    retryable: bool
    fields: list[str] | None = None
    supported: list[str] | None = None
    may_still_run: Annotated[bool | None, Field(alias="mayStillRun")] = None


class ControlSequenceCasesControlRequestCasesError(WireModel, frozen=True, extra="forbid"):
    code: int
    data: ControlSequenceCasesControlRequestCasesData | None = None


class ControlSequenceCasesControlRequestCasesItemAnswer(WireModel, frozen=True, extra="forbid"):
    id: JsonValue | None
    error: ControlSequenceCasesControlRequestCasesError


class ControlSequenceCasesError(WireModel, frozen=True, extra="forbid"):
    what: Literal["error"]
    answer: ControlSequenceCasesControlRequestCasesItemAnswer


class ControlSequenceCasesExits(WireModel, frozen=True, extra="forbid"):
    what: Literal["exits"]


type ControlSequenceCasesSeenItem = Annotated[
    ControlSequenceCasesBegins
    | ControlSequenceCasesTold
    | ControlSequenceCasesResult
    | ControlSequenceCasesError
    | ControlSequenceCasesExits,
    Field(discriminator="what"),
]


class ControlSequenceCasesStepsItem(WireModel, frozen=True, extra="forbid"):
    does: ControlSequenceCasesDoes
    seen: list[ControlSequenceCasesSeenItem]


class ControlSequenceCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    steps: list[ControlSequenceCasesStepsItem]


class ControlSequenceCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ControlSequenceCasesCasesItem]


class FollowerFollowCasesRefusesItem(WireModel, frozen=True, extra="forbid"):
    log: str
    sequence: int


class FollowerFollowCasesFailsItem(WireModel, frozen=True, extra="forbid"):
    log: str
    sequence: int
    times: int


class FollowerFollowCasesFold(WireModel, frozen=True, extra="forbid"):
    uses: list[str]
    refuses: list[FollowerFollowCasesRefusesItem]
    fails: list[FollowerFollowCasesFailsItem]


type FollowerFollowCasesBusRegistryKind = Literal["resource", "vocabulary", "principal", "conversation"]

type FollowerFollowCasesWithNoCursor = Literal["from-the-first", "own-start"]


class FollowerFollowCasesStart(WireModel, frozen=True, extra="forbid"):
    start: Literal[True]


class FollowerFollowCasesRecordRecord(WireModel, frozen=True, extra="forbid"):
    log: str
    type: str


class FollowerFollowCasesRecord(WireModel, frozen=True, extra="forbid"):
    record: FollowerFollowCasesRecordRecord


class FollowerFollowCasesDeliver(WireModel, frozen=True, extra="forbid"):
    deliver: FollowerFollowCasesRefusesItem


class FollowerFollowCasesDrop(WireModel, frozen=True, extra="forbid"):
    drop: Literal[True]


class FollowerFollowCasesReopen(WireModel, frozen=True, extra="forbid"):
    reopen: Literal[True]


type FollowerFollowCasesStepsItem = (
    FollowerFollowCasesStart | FollowerFollowCasesRecord | FollowerFollowCasesDeliver | FollowerFollowCasesDrop | FollowerFollowCasesReopen
)

type FollowerFollowCasesHow = Literal["applied", "nothing", "refused"]


class FollowerFollowCasesValueItem(WireModel, frozen=True, extra="forbid"):
    sequence: int
    how: FollowerFollowCasesHow


class FollowerFollowCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    record: dict[str, list[str]]
    fold: FollowerFollowCasesFold
    follows: list[FollowerFollowCasesBusRegistryKind]
    cursors: dict[str, int]
    with_no_cursor: Annotated[FollowerFollowCasesWithNoCursor, Field(alias="withNoCursor")]
    steps: list[FollowerFollowCasesStepsItem]
    taken: dict[str, list[FollowerFollowCasesValueItem]]
    cursors_after: Annotated[dict[str, int], Field(alias="cursorsAfter")]
    stopped: list[str]
    started_own_way: Annotated[list[str], Field(alias="startedOwnWay")]


class FollowerFollowCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[FollowerFollowCasesCasesItem]


type GraphCodecCasesMotivation = Literal["assessing", "commenting", "highlighting", "linking", "tagging"]


class GraphCodecCasesProperties(WireModel, frozen=True, extra="forbid"):
    id: str
    resource_id: Annotated[str, Field(alias="resourceId")]
    type: str
    motivation: GraphCodecCasesMotivation
    created: str
    modified: str | None = None
    exact: str | None = None
    source: str | None = None


class GraphCodecCasesInstrument(WireModel, frozen=True, extra="forbid"):
    name: str
    provider: str | None = None
    version: str | None = None
    settings: JsonValue | None = None


class GraphCodecCasesJson(WireModel, frozen=True, extra="forbid"):
    creator: JsonValue
    selector: JsonValue | None = None
    generator: JsonValue | None = None
    instrument: list[GraphCodecCasesInstrument] | None = None


class GraphCodecCasesAnnotationStored(WireModel, frozen=True, extra="forbid"):
    annotation: JsonValue
    properties: GraphCodecCasesProperties
    json_: Annotated[GraphCodecCasesJson, Field(alias="json")]
    tags: list[str]
    links_to: Annotated[str | None, Field(alias="linksTo")]
    holds: JsonValue


class GraphCodecCasesReadProperties(WireModel, frozen=True, extra="forbid"):
    id: str | None = None
    resource_id: Annotated[str | None, Field(alias="resourceId")] = None
    type: str
    motivation: GraphCodecCasesMotivation | None = None
    created: str | None = None
    modified: str | None = None
    source: str | None = None
    exact: str | None = None
    selector: str | None = None
    creator: str | None = None
    generator: str | None = None
    instrument: str | None = None


class GraphCodecCasesRead(WireModel, frozen=True, extra="forbid"):
    properties: GraphCodecCasesReadProperties
    tags: list[str]
    annotation: JsonValue


class GraphCodecCasesRefused(WireModel, frozen=True, extra="forbid"):
    properties: GraphCodecCasesReadProperties
    tags: list[str]
    refused: str


type GraphCodecCasesAnnotationRead = GraphCodecCasesRead | GraphCodecCasesRefused


class GraphCodecCasesUpdates(WireModel, frozen=True, extra="forbid"):
    body: list[JsonValue] | None = None
    modified: str | None = None
    target: JsonValue | None = None
    id: str | None = None


class GraphCodecCasesUpdated(WireModel, frozen=True, extra="forbid"):
    current: JsonValue
    updates: GraphCodecCasesUpdates
    annotation: JsonValue


class GraphCodecCasesAnnotationUpdatedRefused(WireModel, frozen=True, extra="forbid"):
    current: JsonValue
    updates: GraphCodecCasesUpdates
    refused: str


type GraphCodecCasesAnnotationUpdated = GraphCodecCasesUpdated | GraphCodecCasesAnnotationUpdatedRefused

type GraphCodecCasesMadeAs = Literal["message", "instructions", "tool-definitions"]


class GraphCodecCasesStoredProperties(WireModel, frozen=True, extra="forbid"):
    id: str
    name: str
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    format: str
    archived: bool
    created: str
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    storage_uri: Annotated[str | None, Field(alias="storageUri")] = None
    made_as: Annotated[GraphCodecCasesMadeAs | None, Field(alias="madeAs")] = None


class GraphCodecCasesStoredJson(WireModel, frozen=True, extra="forbid"):
    creator: JsonValue


class GraphCodecCasesStored(WireModel, frozen=True, extra="forbid"):
    resource: JsonValue
    properties: GraphCodecCasesStoredProperties
    json_: Annotated[GraphCodecCasesStoredJson, Field(alias="json")]
    holds: JsonValue


class GraphCodecCasesResourceStoredRefused(WireModel, frozen=True, extra="forbid"):
    resource: JsonValue
    refused: str


type GraphCodecCasesResourceStored = GraphCodecCasesStored | GraphCodecCasesResourceStoredRefused


class GraphCodecCasesResourceReadReadProperties(WireModel, frozen=True, extra="forbid"):
    id: str | None = None
    name: str | None = None
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    format: str | None = None
    archived: bool | None = None
    created: str | None = None
    content_checksum: Annotated[str | None, Field(alias="contentChecksum")] = None
    storage_uri: Annotated[str, Field(alias="storageUri")]
    made_as: Annotated[GraphCodecCasesMadeAs | None, Field(alias="madeAs")] = None
    creator: str | None = None


class GraphCodecCasesResourceReadRead(WireModel, frozen=True, extra="forbid"):
    properties: GraphCodecCasesResourceReadReadProperties
    resource: JsonValue


class GraphCodecCasesResourceReadRefused(WireModel, frozen=True, extra="forbid"):
    properties: GraphCodecCasesResourceReadReadProperties
    refused: str


type GraphCodecCasesResourceRead = GraphCodecCasesResourceReadRead | GraphCodecCasesResourceReadRefused


class GraphCodecCasesConversationStoredProperties(WireModel, frozen=True, extra="forbid"):
    id: str
    created: str


class GraphCodecCasesConversationStored(WireModel, frozen=True, extra="forbid"):
    conversation_id: Annotated[str, Field(alias="conversationId")]
    began: str
    properties: GraphCodecCasesConversationStoredProperties


class GraphCodecCasesTurnStoredProperties(WireModel, frozen=True, extra="forbid"):
    id: str
    conversation_id: Annotated[str, Field(alias="conversationId")]
    turn_id: Annotated[str, Field(alias="turnId")]


class GraphCodecCasesTurnStored(WireModel, frozen=True, extra="forbid"):
    conversation_id: Annotated[str, Field(alias="conversationId")]
    turn_id: Annotated[str, Field(alias="turnId")]
    properties: GraphCodecCasesTurnStoredProperties


class GraphCodecCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    annotation_stored: Annotated[GraphCodecCasesAnnotationStored | None, Field(alias="annotationStored")] = None
    annotation_read: Annotated[GraphCodecCasesAnnotationRead | None, Field(alias="annotationRead")] = None
    annotation_updated: Annotated[GraphCodecCasesAnnotationUpdated | None, Field(alias="annotationUpdated")] = None
    resource_stored: Annotated[GraphCodecCasesResourceStored | None, Field(alias="resourceStored")] = None
    resource_read: Annotated[GraphCodecCasesResourceRead | None, Field(alias="resourceRead")] = None
    conversation_stored: Annotated[GraphCodecCasesConversationStored | None, Field(alias="conversationStored")] = None
    turn_stored: Annotated[GraphCodecCasesTurnStored | None, Field(alias="turnStored")] = None


class GraphCodecCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[GraphCodecCasesCasesItem]


class GraphDatabaseCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    kb: str
    database: str


class GraphDatabaseCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[GraphDatabaseCasesCasesItem]


class GraphStoreCasesResourceStored(WireModel, frozen=True, extra="forbid"):
    write: Literal["resourceStored"]
    resource: JsonValue
    refused: str | None = None


class GraphStoreCasesResourceChanged(WireModel, frozen=True, extra="forbid"):
    write: Literal["resourceChanged"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    archived: bool | None = None
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    refused: str | None = None


class GraphStoreCasesResourceDeleted(WireModel, frozen=True, extra="forbid"):
    write: Literal["resourceDeleted"]
    resource_id: Annotated[str, Field(alias="resourceId")]


class GraphStoreCasesAnnotationStored(WireModel, frozen=True, extra="forbid"):
    write: Literal["annotationStored"]
    annotation: JsonValue
    refused: str | None = None


class GraphStoreCasesGraphCodecCasesUpdates(WireModel, frozen=True, extra="forbid"):
    body: list[JsonValue] | None = None
    modified: str | None = None
    target: JsonValue | None = None
    id: str | None = None


class GraphStoreCasesAnnotationUpdated(WireModel, frozen=True, extra="forbid"):
    write: Literal["annotationUpdated"]
    annotation_id: Annotated[str, Field(alias="annotationId")]
    updates: GraphStoreCasesGraphCodecCasesUpdates
    refused: str | None = None


class GraphStoreCasesAnnotationDeleted(WireModel, frozen=True, extra="forbid"):
    write: Literal["annotationDeleted"]
    annotation_id: Annotated[str, Field(alias="annotationId")]


class GraphStoreCasesTurnStored(WireModel, frozen=True, extra="forbid"):
    write: Literal["turnStored"]
    conversation_id: Annotated[str, Field(alias="conversationId")]
    turn_id: Annotated[str, Field(alias="turnId")]
    prior_turn_id: Annotated[str | None, Field(alias="priorTurnId")] = None
    resource_id: Annotated[str, Field(alias="resourceId")]
    created: str
    refused: str | None = None


class GraphStoreCasesTextsGiven(WireModel, frozen=True, extra="forbid"):
    write: Literal["textsGiven"]
    conversation_id: Annotated[str, Field(alias="conversationId")]
    resource_ids: Annotated[list[str], Field(alias="resourceIds")]
    refused: str | None = None


class GraphStoreCasesConversationDeleted(WireModel, frozen=True, extra="forbid"):
    write: Literal["conversationDeleted"]
    conversation_id: Annotated[str, Field(alias="conversationId")]


class GraphStoreCasesCleared(WireModel, frozen=True, extra="forbid"):
    write: Literal["cleared"]


type GraphStoreCasesWritesItem = Annotated[
    GraphStoreCasesResourceStored
    | GraphStoreCasesResourceChanged
    | GraphStoreCasesResourceDeleted
    | GraphStoreCasesAnnotationStored
    | GraphStoreCasesAnnotationUpdated
    | GraphStoreCasesAnnotationDeleted
    | GraphStoreCasesTurnStored
    | GraphStoreCasesTextsGiven
    | GraphStoreCasesConversationDeleted
    | GraphStoreCasesCleared,
    Field(discriminator="write"),
]


class GraphStoreCasesResourceRead(WireModel, frozen=True, extra="forbid"):
    read: Literal["resourceRead"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    answers: JsonValue | None = None


class GraphStoreCasesAnswers(WireModel, frozen=True, extra="forbid"):
    resources: list[str]
    total: int


class GraphStoreCasesResourcesListed(WireModel, frozen=True, extra="forbid"):
    read: Literal["resourcesListed"]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    search: str | None = None
    archived: bool | None = None
    offset: int
    limit: int
    answers: GraphStoreCasesAnswers


class GraphStoreCasesAnnotationRead(WireModel, frozen=True, extra="forbid"):
    read: Literal["annotationRead"]
    annotation_id: Annotated[str, Field(alias="annotationId")]
    answers: JsonValue | None = None


class GraphStoreCasesAnnotationsOfResource(WireModel, frozen=True, extra="forbid"):
    read: Literal["annotationsOfResource"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    answers: list[str]


type GraphStoreCasesMotivation = Literal["assessing", "commenting", "highlighting", "linking", "tagging"]

type GraphStoreCasesKind = Literal["annotation", "conversation"]


class GraphStoreCasesAnswersItem(WireModel, frozen=True, extra="forbid"):
    kind: GraphStoreCasesKind
    id: str


class GraphStoreCasesReferencedBy(WireModel, frozen=True, extra="forbid"):
    read: Literal["referencedBy"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: GraphStoreCasesMotivation | None = None
    answers: list[GraphStoreCasesAnswersItem]


class GraphStoreCasesTurnsItem(WireModel, frozen=True, extra="forbid"):
    turn_id: Annotated[str, Field(alias="turnId")]
    prior_turn_id: Annotated[str | None, Field(alias="priorTurnId")] = None
    resource_id: Annotated[str, Field(alias="resourceId")]


class GraphStoreCasesConversationReadAnswers(WireModel, frozen=True, extra="forbid"):
    conversation_id: Annotated[str, Field(alias="conversationId")]
    created: str
    turns: list[GraphStoreCasesTurnsItem]
    given: list[str]


class GraphStoreCasesConversationRead(WireModel, frozen=True, extra="forbid"):
    read: Literal["conversationRead"]
    conversation_id: Annotated[str, Field(alias="conversationId")]
    answers: GraphStoreCasesConversationReadAnswers | None = None


class GraphStoreCasesAnswersValue(WireModel, frozen=True, extra="forbid"):
    annotations: list[str]
    bidirectional: bool


class GraphStoreCasesConnections(WireModel, frozen=True, extra="forbid"):
    read: Literal["connections"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    answers: dict[str, GraphStoreCasesAnswersValue]


class GraphStoreCasesEntityTypesCountedAnswersItem(WireModel, frozen=True, extra="forbid"):
    type: str
    count: int


class GraphStoreCasesEntityTypesCounted(WireModel, frozen=True, extra="forbid"):
    read: Literal["entityTypesCounted"]
    answers: list[GraphStoreCasesEntityTypesCountedAnswersItem]


type GraphStoreCasesReadsItem = Annotated[
    GraphStoreCasesResourceRead
    | GraphStoreCasesResourcesListed
    | GraphStoreCasesAnnotationRead
    | GraphStoreCasesAnnotationsOfResource
    | GraphStoreCasesReferencedBy
    | GraphStoreCasesConversationRead
    | GraphStoreCasesConnections
    | GraphStoreCasesEntityTypesCounted,
    Field(discriminator="read"),
]


class GraphStoreCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    writes: list[GraphStoreCasesWritesItem]
    reads: list[GraphStoreCasesReadsItem]


class GraphStoreCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[GraphStoreCasesCasesItem]


class IdentifiersLinkCasesKnowledgeBase(WireModel, frozen=True, extra="forbid"):
    kind: Literal["knowledge-base"]


class IdentifiersLinkCasesResource(WireModel, frozen=True, extra="forbid"):
    kind: Literal["resource"]
    resource_id: Annotated[str, Field(alias="resourceId")]


class IdentifiersLinkCasesAnnotation(WireModel, frozen=True, extra="forbid"):
    kind: Literal["annotation"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    annotation_id: Annotated[str, Field(alias="annotationId")]


class IdentifiersLinkCasesVocabulary(WireModel, frozen=True, extra="forbid"):
    kind: Literal["vocabulary"]


class IdentifiersLinkCasesPrincipal(WireModel, frozen=True, extra="forbid"):
    kind: Literal["principal"]
    principal_did: Annotated[str, Field(alias="principalDid")]


class IdentifiersLinkCasesConversation(WireModel, frozen=True, extra="forbid"):
    kind: Literal["conversation"]
    conversation_id: Annotated[str, Field(alias="conversationId")]


type IdentifiersLinkCasesNames = Annotated[
    IdentifiersLinkCasesKnowledgeBase
    | IdentifiersLinkCasesResource
    | IdentifiersLinkCasesAnnotation
    | IdentifiersLinkCasesVocabulary
    | IdentifiersLinkCasesPrincipal
    | IdentifiersLinkCasesConversation,
    Field(discriminator="kind"),
]


class IdentifiersLinkCasesLinksItem(WireModel, frozen=True, extra="forbid"):
    why: str
    link: str
    knowledge_base: Annotated[str, Field(alias="knowledgeBase")]
    names: IdentifiersLinkCasesNames


class IdentifiersLinkCasesSpellingsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    spelling: str
    knowledge_base: Annotated[str, Field(alias="knowledgeBase")]
    names: IdentifiersLinkCasesNames


class IdentifiersLinkCasesRefusedItem(WireModel, frozen=True, extra="forbid"):
    why: str
    link: str


class IdentifiersLinkCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    links: list[IdentifiersLinkCasesLinksItem]
    spellings: list[IdentifiersLinkCasesSpellingsItem]
    refused: list[IdentifiersLinkCasesRefusedItem]


type InferenceDriverCasesInferenceProvider = Literal["anthropic", "google", "llamacpp", "ollama", "openai", "together", "vllm"]


class InferenceDriverCasesProvidersValue(WireModel, frozen=True, extra="forbid"):
    key_header: Annotated[str, Field(alias="keyHeader")]
    key_value: Annotated[str, Field(alias="keyValue")]
    at_once: Annotated[int, Field(alias="atOnce")]
    checks_yield: Annotated[bool, Field(alias="checksYield")]
    connect_seconds: Annotated[int, Field(alias="connectSeconds")]
    limits_seconds: Annotated[int | None, Field(alias="limitsSeconds")] = None


class InferenceDriverCasesModelsValue(WireModel, frozen=True, extra="forbid"):
    provider: InferenceDriverCasesInferenceProvider
    context_tokens: Annotated[int, Field(alias="contextTokens")]
    max_input_tokens: Annotated[int | None, Field(alias="maxInputTokens")] = None
    max_output_tokens: Annotated[int, Field(alias="maxOutputTokens")]
    accepts_temperature: Annotated[bool | None, Field(alias="acceptsTemperature")] = None
    holds_to_schema: Annotated[bool | None, Field(alias="holdsToSchema")] = None
    thinking_off: Annotated[Literal[True] | None, Field(alias="thinkingOff")] = None
    efforts: list[str] | None = None
    least_budget: Annotated[int | None, Field(alias="leastBudget")] = None


class InferenceDriverCasesFailure(WireModel, frozen=True, extra="forbid"):
    row: str
    says: str
    raises: str | None = None
    status: int | None = None
    stop_reason: Annotated[str | None, Field(alias="stopReason")] = None


class InferenceDriverCasesUnmadeItem(WireModel, frozen=True, extra="forbid"):
    why: str
    name: str
    model: str
    failure: InferenceDriverCasesFailure


class InferenceDriverCasesLimitsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    name: str
    model: str
    asked: list[str]
    status: int | None = None
    answer: JsonValue | None = None
    answer_text: Annotated[str | None, Field(alias="answerText")] = None
    limits: JsonValue | None = None
    failure: InferenceDriverCasesFailure | None = None
    logged: list[str]


type InferenceDriverCasesService = Literal["worker", "librarian"]


class InferenceDriverCasesElements(WireModel, frozen=True, extra="forbid"):
    service: InferenceDriverCasesService
    format: str


class InferenceDriverCasesRequestsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    name: str
    model: str
    prompt: str
    max_tokens: Annotated[int, Field(alias="maxTokens")]
    temperature: float
    elements: InferenceDriverCasesElements | None = None
    path: str | None = None
    body: dict[str, JsonValue] | None = None
    failure: InferenceDriverCasesFailure | None = None


class InferenceDriverCasesAnswersItem(WireModel, frozen=True, extra="forbid"):
    why: str
    name: str
    model: str
    structured: bool
    status: int | None = None
    answer: JsonValue | None = None
    answer_text: Annotated[str | None, Field(alias="answerText")] = None
    text: str | None = None
    elements: list[dict[str, JsonValue]] | None = None
    stop_reason: Annotated[str | None, Field(alias="stopReason")] = None
    input_tokens: Annotated[int | None, Field(alias="inputTokens")] = None
    output_tokens: Annotated[int | None, Field(alias="outputTokens")] = None
    failure: InferenceDriverCasesFailure | None = None
    logged: list[str]


class InferenceDriverCasesItemAnswersItem(WireModel, frozen=True, extra="forbid"):
    status: int | None = None
    headers: dict[str, str] | None = None
    date_in: Annotated[int | None, Field(alias="dateIn")] = None
    body: dict[str, JsonValue] | None = None


class InferenceDriverCasesAskingsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    name: str
    provider: InferenceDriverCasesInferenceProvider | None = None
    answers: list[InferenceDriverCasesItemAnswersItem]
    least_waits_ms: Annotated[list[int], Field(alias="leastWaitsMs")]
    most_waits_ms: Annotated[list[int] | None, Field(alias="mostWaitsMs")] = None
    fails: str | None = None


class InferenceDriverCasesCountedItem(WireModel, frozen=True, extra="forbid"):
    why: str
    name: str
    providers: list[InferenceDriverCasesInferenceProvider]
    structured: bool
    fails: str | None = None
    detail: str | None = None
    outcome: str | None = None


class InferenceDriverCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    providers: dict[InferenceDriverCasesInferenceProvider, InferenceDriverCasesProvidersValue]
    models: dict[str, InferenceDriverCasesModelsValue]
    unmade: list[InferenceDriverCasesUnmadeItem]
    limits: list[InferenceDriverCasesLimitsItem]
    requests: list[InferenceDriverCasesRequestsItem]
    answers: list[InferenceDriverCasesAnswersItem]
    askings: list[InferenceDriverCasesAskingsItem]
    counted: list[InferenceDriverCasesCountedItem]


type JobsFilterCasesJobType = Literal["mark", "yield"]

type JobsFilterCasesMotivation = Literal["assessing", "commenting", "highlighting", "linking", "tagging"]

type JobsFilterCasesJobYield = Literal["resource", "anchored-text"]


class JobsFilterCasesParams(WireModel, frozen=True, extra="forbid"):
    motivation: JobsFilterCasesMotivation | None = None
    yields: JobsFilterCasesJobYield | None = None
    media_type: Annotated[Literal["application/pdf"] | None, Field(alias="mediaType")] = None
    schema_id: Annotated[str | None, Field(alias="schemaId")] = None
    categories: list[str] | None = None
    title: str | None = None
    storage_uri: Annotated[str | None, Field(alias="storageUri")] = None
    output_media_type: Annotated[str | None, Field(alias="outputMediaType")] = None
    tone: str | None = None
    language: str | None = None
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    resource_id: Annotated[str | None, Field(alias="resourceId")] = None


class JobsFilterCasesJob(WireModel, frozen=True, extra="forbid"):
    job_type: Annotated[JobsFilterCasesJobType, Field(alias="jobType")]
    params: JobsFilterCasesParams


class JobsFilterCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    filter: JsonValue
    job: JobsFilterCasesJob
    matches: bool


class JobsFilterCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[JobsFilterCasesCasesItem]


class JobsIdCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    requester: str
    resource_id: Annotated[str, Field(alias="resourceId")]
    key: str
    id: str


class JobsIdCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[JobsIdCasesCasesItem]


type JobsRetryCasesFailureClass = Literal["transient", "deterministic", "withheld"]


class JobsRetryCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    retry_count: Annotated[int, Field(alias="retryCount")]
    max_retries: Annotated[int, Field(alias="maxRetries")]
    failure_class: Annotated[JobsRetryCasesFailureClass | None, Field(alias="failureClass")] = None
    stop_asked: Annotated[Literal[True] | None, Field(alias="stopAsked")] = None
    resource_made: Annotated[Literal[True] | None, Field(alias="resourceMade")] = None
    retries: bool


class JobsRetryCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[JobsRetryCasesCasesItem]


type JobsTurnCasesJobType = Literal["mark", "yield"]

type JobsTurnCasesJobYield = Literal["resource", "anchored-text"]

type JobsTurnCasesStatus = Literal["pending", "running", "complete", "failed", "cancelled"]

type JobsTurnCasesAskedOf = Literal["claimant", "another"]


class JobsTurnCasesQueueItem(WireModel, frozen=True, extra="forbid"):
    id: str
    job_type: Annotated[JobsTurnCasesJobType, Field(alias="jobType")]
    yields: JobsTurnCasesJobYield | None = None
    resource_id: Annotated[str, Field(alias="resourceId")]
    status: JobsTurnCasesStatus
    created: str
    rule: Literal[True] | None = None
    asked_of: Annotated[JobsTurnCasesAskedOf | None, Field(alias="askedOf")] = None
    by_hand: Annotated[Literal[True] | None, Field(alias="byHand")] = None
    makes: str | None = None
    replaces: Literal[True] | None = None
    stop_asked: Annotated[Literal[True] | None, Field(alias="stopAsked")] = None


class JobsTurnCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    queue: list[JobsTurnCasesQueueItem]
    turns: list[str]


class JobsTurnCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[JobsTurnCasesCasesItem]


class JsonBinaryCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    text: str
    bytes: str | None


class JsonBinaryCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[JsonBinaryCasesCasesItem]


class JsonNumberCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    read: str
    written: str


class JsonNumberCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[JsonNumberCasesCasesItem]


class KbIdentityCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    dir: str
    config: str | None
    refused: bool
    name: str | None
    domain: str | None
    did: str | None
    resource: str | None


class KbIdentityCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[KbIdentityCasesCasesItem]


class LibrarianDeriveViewsCasesGraphConnection(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    resource_name: Annotated[str, Field(alias="resourceName")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    bidirectional: bool


class LibrarianDeriveViewsCasesGraphCiter(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    resource_name: Annotated[str, Field(alias="resourceName")]


class LibrarianDeriveViewsCasesKnowledgeGraphViews(WireModel, frozen=True, extra="forbid"):
    connections: list[LibrarianDeriveViewsCasesGraphConnection]
    cited_by: Annotated[list[LibrarianDeriveViewsCasesGraphCiter], Field(alias="citedBy")]
    cited_by_count: Annotated[int, Field(alias="citedByCount")]
    sibling_entity_types: Annotated[list[str], Field(alias="siblingEntityTypes")]


class LibrarianDeriveViewsCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    graph: JsonValue
    resource: str
    annotation: str | None = None
    views: LibrarianDeriveViewsCasesKnowledgeGraphViews


class LibrarianDeriveViewsCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[LibrarianDeriveViewsCasesCasesItem]


class LibrarianKnowledgeGraphCasesConnectionsItem(WireModel, frozen=True, extra="forbid"):
    resource: JsonValue
    bidirectional: bool


class LibrarianKnowledgeGraphCasesFurtherValue(WireModel, frozen=True, extra="forbid"):
    connections: list[LibrarianKnowledgeGraphCasesConnectionsItem]
    referenced_by: Annotated[list[JsonValue], Field(alias="referencedBy")]


class LibrarianKnowledgeGraphCasesGraph(WireModel, frozen=True, extra="forbid"):
    resource: list[JsonValue | None]
    connections: list[LibrarianKnowledgeGraphCasesConnectionsItem]
    referenced_by: Annotated[list[JsonValue], Field(alias="referencedBy")]
    annotations: list[JsonValue]
    further: dict[str, LibrarianKnowledgeGraphCasesFurtherValue] | None = None


class LibrarianKnowledgeGraphCasesResourceAnnotations(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    annotations: list[JsonValue]
    version: int
    updated_at: Annotated[str, Field(alias="updatedAt")]


class LibrarianKnowledgeGraphCasesResourceView(WireModel, frozen=True, extra="forbid"):
    resource: JsonValue
    annotations: LibrarianKnowledgeGraphCasesResourceAnnotations
    last_sequence: Annotated[int, Field(alias="lastSequence")]


class LibrarianKnowledgeGraphCasesAnswers(WireModel, frozen=True, extra="forbid"):
    why: str
    resource: str
    depth: int | None = None
    graph: LibrarianKnowledgeGraphCasesGraph
    views: dict[str, LibrarianKnowledgeGraphCasesResourceView]
    applied: bool
    waited: int
    knowledge_graph: Annotated[JsonValue, Field(alias="knowledgeGraph")]


type LibrarianKnowledgeGraphCasesFailsFails = Literal["unknown", "behind"]


class LibrarianKnowledgeGraphCasesFails(WireModel, frozen=True, extra="forbid"):
    why: str
    resource: str
    depth: int | None = None
    graph: LibrarianKnowledgeGraphCasesGraph
    views: dict[str, LibrarianKnowledgeGraphCasesResourceView]
    applied: bool
    waited: int
    fails: LibrarianKnowledgeGraphCasesFailsFails


type LibrarianKnowledgeGraphCasesCasesItem = LibrarianKnowledgeGraphCasesAnswers | LibrarianKnowledgeGraphCasesFails


class LibrarianKnowledgeGraphCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[LibrarianKnowledgeGraphCasesCasesItem]


class LibrarianPromptCasesElements(WireModel, frozen=True, extra="forbid"):
    score: JsonValue
    reference_suggestions: Annotated[JsonValue, Field(alias="reference-suggestions")]


type LibrarianPromptCasesMotivation = Literal["assessing", "commenting", "highlighting", "linking", "tagging"]


class LibrarianPromptCasesCandidatesItem(WireModel, frozen=True, extra="forbid"):
    id: str
    name: str
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class LibrarianPromptCasesFrom(WireModel, frozen=True, extra="forbid"):
    selected: str | None = None
    hint: str | None = None
    motivation: LibrarianPromptCasesMotivation
    source: str
    body: str | None = None
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    connected: list[str]
    relationship: str | None = None
    candidates: list[LibrarianPromptCasesCandidatesItem]


class LibrarianPromptCasesObject(WireModel, frozen=True, extra="forbid"):
    repeat: str
    times: int


type LibrarianPromptCasesTextItem = str | LibrarianPromptCasesObject

type LibrarianPromptCasesText = str | list[LibrarianPromptCasesTextItem]


class LibrarianPromptCasesScore(WireModel, frozen=True, extra="forbid"):
    why: str
    prompt: Literal["score"]
    from_: Annotated[LibrarianPromptCasesFrom, Field(alias="from")]
    text: LibrarianPromptCasesText
    max_tokens: Annotated[int, Field(alias="maxTokens")]
    temperature: float


class LibrarianPromptCasesRelationshipFrom(WireModel, frozen=True, extra="forbid"):
    passage: str
    connected: list[str]
    cited_by: Annotated[list[str], Field(alias="citedBy")]
    sibling_entity_types: Annotated[list[str], Field(alias="siblingEntityTypes")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class LibrarianPromptCasesRelationship(WireModel, frozen=True, extra="forbid"):
    why: str
    prompt: Literal["relationship"]
    from_: Annotated[LibrarianPromptCasesRelationshipFrom, Field(alias="from")]
    text: LibrarianPromptCasesText
    max_tokens: Annotated[int, Field(alias="maxTokens")]
    temperature: float


class LibrarianPromptCasesResourceSummaryFrom(WireModel, frozen=True, extra="forbid"):
    name: str
    content: LibrarianPromptCasesText
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class LibrarianPromptCasesResourceSummary(WireModel, frozen=True, extra="forbid"):
    why: str
    prompt: Literal["resource-summary"]
    from_: Annotated[LibrarianPromptCasesResourceSummaryFrom, Field(alias="from")]
    text: LibrarianPromptCasesText
    max_tokens: Annotated[int, Field(alias="maxTokens")]
    temperature: float


class LibrarianPromptCasesReferenceSuggestionsFrom(WireModel, frozen=True, extra="forbid"):
    title: str
    entity_type: Annotated[str | None, Field(alias="entityType")] = None
    stub: LibrarianPromptCasesText | None = None


class LibrarianPromptCasesReferenceSuggestions(WireModel, frozen=True, extra="forbid"):
    why: str
    prompt: Literal["reference-suggestions"]
    from_: Annotated[LibrarianPromptCasesReferenceSuggestionsFrom, Field(alias="from")]
    text: LibrarianPromptCasesText
    max_tokens: Annotated[int, Field(alias="maxTokens")]
    temperature: float


class LibrarianPromptCasesAnnotationSummaryFrom(WireModel, frozen=True, extra="forbid"):
    resource: str
    before: LibrarianPromptCasesText
    selected: str
    after: LibrarianPromptCasesText
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class LibrarianPromptCasesAnnotationSummary(WireModel, frozen=True, extra="forbid"):
    why: str
    prompt: Literal["annotation-summary"]
    from_: Annotated[LibrarianPromptCasesAnnotationSummaryFrom, Field(alias="from")]
    text: LibrarianPromptCasesText
    max_tokens: Annotated[int, Field(alias="maxTokens")]
    temperature: float


type LibrarianPromptCasesCasesItem = Annotated[
    LibrarianPromptCasesScore
    | LibrarianPromptCasesRelationship
    | LibrarianPromptCasesResourceSummary
    | LibrarianPromptCasesReferenceSuggestions
    | LibrarianPromptCasesAnnotationSummary,
    Field(discriminator="prompt"),
]


class LibrarianPromptCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    elements: LibrarianPromptCasesElements
    cases: list[LibrarianPromptCasesCasesItem]


class LibrarianReplyCasesScoresItem(WireModel, frozen=True, extra="forbid"):
    candidate: int
    score: float


class LibrarianReplyCasesScores(WireModel, frozen=True, extra="forbid"):
    why: str
    reader: Literal["scores"]
    elements: list[JsonValue]
    candidates: int
    scores: list[LibrarianReplyCasesScoresItem]


class LibrarianReplyCasesSuggestions(WireModel, frozen=True, extra="forbid"):
    why: str
    reader: Literal["suggestions"]
    elements: list[JsonValue]
    suggestions: list[str] | None


type LibrarianReplyCasesCasesItem = Annotated[LibrarianReplyCasesScores | LibrarianReplyCasesSuggestions, Field(discriminator="reader")]


class LibrarianReplyCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[LibrarianReplyCasesCasesItem]


class LibrarianScoreCasesObject(WireModel, frozen=True, extra="forbid"):
    fails: str


type LibrarianScoreCasesByName = list[str] | LibrarianScoreCasesObject

type LibrarianScoreCasesByIdValue = Literal["held", "absent", "fails"]


class LibrarianScoreCasesGraph(WireModel, frozen=True, extra="forbid"):
    by_name: Annotated[LibrarianScoreCasesByName | None, Field(alias="byName")] = None
    by_entity_type: Annotated[list[str] | None, Field(alias="byEntityType")] = None
    by_id: Annotated[dict[str, LibrarianScoreCasesByIdValue] | None, Field(alias="byId")] = None


class LibrarianScoreCasesHitsItem(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    score: float


class LibrarianScoreCasesHits(WireModel, frozen=True, extra="forbid"):
    hits: list[LibrarianScoreCasesHitsItem]


class LibrarianScoreCasesFails(WireModel, frozen=True, extra="forbid"):
    fails: Literal[True]


type LibrarianScoreCasesVectors = LibrarianScoreCasesHits | LibrarianScoreCasesFails

type LibrarianScoreCasesViewsValue = Literal["held", "absent"]


class LibrarianScoreCasesLibrarianPromptScore(WireModel, frozen=True, extra="forbid"):
    candidate: float
    score: float


class LibrarianScoreCasesAnswers(WireModel, frozen=True, extra="forbid"):
    shown: list[str]
    answers: list[LibrarianScoreCasesLibrarianPromptScore]


class LibrarianScoreCasesModelFails(WireModel, frozen=True, extra="forbid"):
    shown: list[str]
    fails: Literal[True]


type LibrarianScoreCasesModel = LibrarianScoreCasesAnswers | LibrarianScoreCasesModelFails


class LibrarianScoreCasesResultsItem(WireModel, frozen=True, extra="forbid"):
    id: str
    score: float
    match_reason: Annotated[str, Field(alias="matchReason")]


class LibrarianScoreCasesResults(WireModel, frozen=True, extra="forbid"):
    why: str
    now: str
    request: JsonValue
    resources: list[JsonValue]
    graph: LibrarianScoreCasesGraph
    vectors: LibrarianScoreCasesVectors | None = None
    term: str
    views: dict[str, LibrarianScoreCasesViewsValue] | None = None
    model: LibrarianScoreCasesModel | None = None
    results: list[LibrarianScoreCasesResultsItem]


class LibrarianScoreCasesFailed(WireModel, frozen=True, extra="forbid"):
    why: str
    now: str
    request: JsonValue
    resources: list[JsonValue]
    graph: LibrarianScoreCasesGraph
    vectors: LibrarianScoreCasesVectors | None = None
    failed: str


type LibrarianScoreCasesCasesItem = LibrarianScoreCasesResults | LibrarianScoreCasesFailed


class LibrarianScoreCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[LibrarianScoreCasesCasesItem]


type LibrarianSearchCasesMatchResourcesResponseMatchKind = Literal["lexical", "semantic"]


class LibrarianSearchCasesPagePage(WireModel, frozen=True, extra="forbid"):
    resources: list[JsonValue]
    total: int
    match_kind: Annotated[LibrarianSearchCasesMatchResourcesResponseMatchKind, Field(alias="matchKind")]


class LibrarianSearchCasesAsked(WireModel, frozen=True, extra="forbid"):
    search: str
    offset: int
    limit: int
    archived: bool | None = None
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None


class LibrarianSearchCasesAnswersAnswers(WireModel, frozen=True, extra="forbid"):
    resources: list[JsonValue]
    total: int


class LibrarianSearchCasesAnswers(WireModel, frozen=True, extra="forbid"):
    asked: LibrarianSearchCasesAsked
    answers: LibrarianSearchCasesAnswersAnswers


class LibrarianSearchCasesFails(WireModel, frozen=True, extra="forbid"):
    asked: LibrarianSearchCasesAsked
    fails: Literal[True]


type LibrarianSearchCasesGraph = LibrarianSearchCasesAnswers | LibrarianSearchCasesFails


class LibrarianSearchCasesEmbeddingAnswers(WireModel, frozen=True, extra="forbid"):
    asked: str
    answers: list[float]


class LibrarianSearchCasesEmbeddingFails(WireModel, frozen=True, extra="forbid"):
    asked: str
    fails: Literal[True]


type LibrarianSearchCasesEmbedding = LibrarianSearchCasesEmbeddingAnswers | LibrarianSearchCasesEmbeddingFails


class LibrarianSearchCasesIndexAnswersAsked(WireModel, frozen=True, extra="forbid"):
    embedding: list[float]
    limit: int
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None


class LibrarianSearchCasesAnswersItem(WireModel, frozen=True, extra="forbid"):
    id: str
    resource_id: Annotated[str, Field(alias="resourceId")]
    score: float
    text: str


class LibrarianSearchCasesIndexAnswers(WireModel, frozen=True, extra="forbid"):
    asked: LibrarianSearchCasesIndexAnswersAsked
    answers: list[LibrarianSearchCasesAnswersItem]


class LibrarianSearchCasesIndexFails(WireModel, frozen=True, extra="forbid"):
    asked: LibrarianSearchCasesIndexAnswersAsked
    fails: Literal[True]


type LibrarianSearchCasesIndex = LibrarianSearchCasesIndexAnswers | LibrarianSearchCasesIndexFails


class LibrarianSearchCasesItemGraphAnswers(WireModel, frozen=True, extra="forbid"):
    answers: JsonValue | None


class LibrarianSearchCasesItemGraphFails(WireModel, frozen=True, extra="forbid"):
    fails: Literal[True]


type LibrarianSearchCasesItemGraph = LibrarianSearchCasesItemGraphAnswers | LibrarianSearchCasesItemGraphFails


class LibrarianSearchCasesResourceAnnotations(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    annotations: list[JsonValue]
    version: int
    updated_at: Annotated[str, Field(alias="updatedAt")]


class LibrarianSearchCasesResourceView(WireModel, frozen=True, extra="forbid"):
    resource: JsonValue
    annotations: LibrarianSearchCasesResourceAnnotations
    last_sequence: Annotated[int, Field(alias="lastSequence")]


class LibrarianSearchCasesViewAnswers(WireModel, frozen=True, extra="forbid"):
    answers: LibrarianSearchCasesResourceView | None


class LibrarianSearchCasesViewFails(WireModel, frozen=True, extra="forbid"):
    fails: Literal[True]


type LibrarianSearchCasesView = LibrarianSearchCasesViewAnswers | LibrarianSearchCasesViewFails


class LibrarianSearchCasesHydratedItem(WireModel, frozen=True, extra="forbid"):
    resource: str
    graph: LibrarianSearchCasesItemGraph
    view: LibrarianSearchCasesView | None = None


class LibrarianSearchCasesPage(WireModel, frozen=True, extra="forbid"):
    filters: JsonValue
    semantic_floor: Annotated[float, Field(alias="semanticFloor")]
    page: LibrarianSearchCasesPagePage
    graph: LibrarianSearchCasesGraph | None = None
    embedding: LibrarianSearchCasesEmbedding | None = None
    index: LibrarianSearchCasesIndex | None = None
    hydrated: list[LibrarianSearchCasesHydratedItem] | None = None


class LibrarianSearchCasesSearchSearchFails(WireModel, frozen=True, extra="forbid"):
    filters: JsonValue
    semantic_floor: Annotated[float, Field(alias="semanticFloor")]
    graph: LibrarianSearchCasesGraph | None = None
    embedding: LibrarianSearchCasesEmbedding | None = None
    index: LibrarianSearchCasesIndex | None = None
    hydrated: list[LibrarianSearchCasesHydratedItem] | None = None
    fails: Literal[True]


type LibrarianSearchCasesSearchSearch = LibrarianSearchCasesPage | LibrarianSearchCasesSearchSearchFails


class LibrarianSearchCasesSearch(WireModel, frozen=True, extra="forbid"):
    why: str
    search: LibrarianSearchCasesSearchSearch


class LibrarianSearchCasesServedValueAnswers(WireModel, frozen=True, extra="forbid"):
    text: str
    content_type: Annotated[str, Field(alias="contentType")]


class LibrarianSearchCasesServedValueFails(WireModel, frozen=True, extra="forbid"):
    fails: Literal[True]


type LibrarianSearchCasesServedValue = LibrarianSearchCasesServedValueAnswers | LibrarianSearchCasesServedValueFails


class LibrarianSearchCasesPreviewPreview(WireModel, frozen=True, extra="forbid"):
    resources: list[JsonValue]
    served: dict[str, LibrarianSearchCasesServedValue]
    previews: list[str | None]


class LibrarianSearchCasesPreview(WireModel, frozen=True, extra="forbid"):
    why: str
    preview: LibrarianSearchCasesPreviewPreview


type LibrarianSearchCasesCasesItem = LibrarianSearchCasesSearch | LibrarianSearchCasesPreview


class LibrarianSearchCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[LibrarianSearchCasesCasesItem]


class LibrarianWindowCasesWindow(WireModel, frozen=True, extra="forbid"):
    before: int
    after: int


class LibrarianWindowCasesContextContext(WireModel, frozen=True, extra="forbid"):
    before: str
    selected: str
    after: str


class LibrarianWindowCasesContext(WireModel, frozen=True, extra="forbid"):
    text: str
    selector: JsonValue | None = None
    window: LibrarianWindowCasesWindow
    context: LibrarianWindowCasesContextContext


class LibrarianWindowCasesRefused(WireModel, frozen=True, extra="forbid"):
    text: str
    selector: JsonValue | None = None
    window: LibrarianWindowCasesWindow
    refused: Literal[True]


type LibrarianWindowCasesAroundAround = LibrarianWindowCasesContext | LibrarianWindowCasesRefused


class LibrarianWindowCasesAround(WireModel, frozen=True, extra="forbid"):
    why: str
    around: LibrarianWindowCasesAroundAround


class LibrarianWindowCasesGatheredGatheredContext(WireModel, frozen=True, extra="forbid"):
    text: str
    selector: JsonValue | None = None
    window: int
    context: LibrarianWindowCasesContextContext | None


class LibrarianWindowCasesGatheredGatheredRefused(WireModel, frozen=True, extra="forbid"):
    text: str
    selector: JsonValue | None = None
    window: int
    refused: Literal[True]


type LibrarianWindowCasesGatheredGathered = LibrarianWindowCasesGatheredGatheredContext | LibrarianWindowCasesGatheredGatheredRefused


class LibrarianWindowCasesGathered(WireModel, frozen=True, extra="forbid"):
    why: str
    gathered: LibrarianWindowCasesGatheredGathered


type LibrarianWindowCasesCasesItem = LibrarianWindowCasesAround | LibrarianWindowCasesGathered


class LibrarianWindowCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[LibrarianWindowCasesCasesItem]


class LocalesRegistryLocalesItem(WireModel, frozen=True, extra="forbid"):
    code: str
    native_name: Annotated[str, Field(alias="nativeName")]
    english_name: Annotated[str, Field(alias="englishName")]


class LocalesRegistryTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    locales: list[LocalesRegistryLocalesItem]


class LocalesTagCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    tag: str
    language: str | None
    traditional_chinese: Annotated[bool, Field(alias="traditionalChinese")]


class LocalesTagCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[LocalesTagCasesCasesItem]


class MediaTypesCasesCloneFormatItem(WireModel, frozen=True, extra="forbid"):
    why: str
    source: str | None
    format: str


class MediaTypesCasesStorageFileNameItem(WireModel, frozen=True, extra="forbid"):
    why: str
    name: str
    format: str
    file_name: Annotated[str, Field(alias="fileName")]


class MediaTypesCasesTextSourceItem(WireModel, frozen=True, extra="forbid"):
    why: str
    format: str
    text_source: Annotated[str, Field(alias="textSource")]
    yields_geometry: Annotated[bool, Field(alias="yieldsGeometry")]
    derives_text: Annotated[bool, Field(alias="derivesText")]


class MediaTypesCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    clone_format: Annotated[list[MediaTypesCasesCloneFormatItem], Field(alias="cloneFormat")]
    storage_file_name: Annotated[list[MediaTypesCasesStorageFileNameItem], Field(alias="storageFileName")]
    text_source: Annotated[list[MediaTypesCasesTextSourceItem], Field(alias="textSource")]


class PrincipalsCasesPeopleItem(WireModel, frozen=True, extra="forbid"):
    why: str
    domain: str
    subject: str
    did: str


class PrincipalsCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    person: str
    people: list[PrincipalsCasesPeopleItem]
    agent: str
    agents: list[PrincipalsCasesPeopleItem]


type PrincipalsKindCasesKind = Literal["person", "software"]


class PrincipalsKindCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    did: str
    kind: PrincipalsKindCasesKind


class PrincipalsKindCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[PrincipalsKindCasesCasesItem]


class PrincipalsNamingCasesProfile(WireModel, frozen=True, extra="forbid"):
    name: str
    since: str


class PrincipalsNamingCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    reply: JsonValue
    profiles: dict[str, PrincipalsNamingCasesProfile]
    named: JsonValue


class PrincipalsNamingCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[PrincipalsNamingCasesCasesItem]


class ResourcesReaderCasesRead(WireModel, frozen=True, extra="forbid"):
    why: str
    resource: JsonValue
    primary_representation: Annotated[JsonValue | None, Field(alias="primaryRepresentation")] = None
    primary_media_type: Annotated[str | None, Field(alias="primaryMediaType")] = None
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


type ResourcesReaderCasesReason = Literal["lacks", "malformed"]


class ResourcesReaderCasesRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    resource: JsonValue
    refused: Literal[True]
    member: str
    reason: ResourcesReaderCasesReason


type ResourcesReaderCasesCasesItem = ResourcesReaderCasesRead | ResourcesReaderCasesRefused


class ResourcesReaderCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[ResourcesReaderCasesCasesItem]


class RetryCasesBoot(WireModel, frozen=True, extra="forbid"):
    why: str
    rule: Literal["boot"]
    status: int
    retries: bool


class RetryCasesJob(WireModel, frozen=True, extra="forbid"):
    why: str
    rule: Literal["job"]
    status: int
    retries: bool


class RetryCasesTransport(WireModel, frozen=True, extra="forbid"):
    why: str
    rule: Literal["transport"]
    status: int | None = None
    method: str | None = None
    keyed: bool | None = None
    retries: bool


class RetryCasesRefresh(WireModel, frozen=True, extra="forbid"):
    why: str
    rule: Literal["refresh"]
    status: int | None = None
    retries: bool


class RetryCasesFollow(WireModel, frozen=True, extra="forbid"):
    why: str
    rule: Literal["follow"]
    code: str
    retries: bool


type RetryCasesRulesItem = Annotated[
    RetryCasesBoot | RetryCasesJob | RetryCasesTransport | RetryCasesRefresh | RetryCasesFollow, Field(discriminator="rule")
]


class RetryCasesRetryAfterItem(WireModel, frozen=True, extra="forbid"):
    why: str
    header: str | None
    ms: int | None


class RetryCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    rules: list[RetryCasesRulesItem]
    retry_after: Annotated[list[RetryCasesRetryAfterItem], Field(alias="retryAfter")]


class SessionCacheCasesKeptItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesResource(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["resource"]
    stored: JsonValue | None = None
    stored_text: Annotated[str | None, Field(alias="storedText")] = None
    kept: list[SessionCacheCasesKeptItem]


class SessionCacheCasesAnnotationsKeptItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesAnnotations(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["annotations"]
    stored: JsonValue | None = None
    stored_text: Annotated[str | None, Field(alias="storedText")] = None
    kept: list[SessionCacheCasesAnnotationsKeptItem]


class SessionCacheCasesAnnotationKeptItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesAnnotation(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["annotation"]
    stored: JsonValue | None = None
    stored_text: Annotated[str | None, Field(alias="storedText")] = None
    kept: list[SessionCacheCasesAnnotationKeptItem]


class SessionCacheCasesEntityTypesKeptItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[str]


class SessionCacheCasesEntityTypes(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["entityTypes"]
    stored: JsonValue | None = None
    stored_text: Annotated[str | None, Field(alias="storedText")] = None
    kept: list[SessionCacheCasesEntityTypesKeptItem]


class SessionCacheCasesTagSchemasKeptItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[JsonValue]


class SessionCacheCasesTagSchemas(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["tagSchemas"]
    stored: JsonValue | None = None
    stored_text: Annotated[str | None, Field(alias="storedText")] = None
    kept: list[SessionCacheCasesTagSchemasKeptItem]


type SessionCacheCasesCasesItem = Annotated[
    SessionCacheCasesResource
    | SessionCacheCasesAnnotations
    | SessionCacheCasesAnnotation
    | SessionCacheCasesEntityTypes
    | SessionCacheCasesTagSchemas,
    Field(discriminator="query"),
]


class SessionCacheCasesHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesEntriesItem]


class SessionCacheCasesWritesItemResource(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["resource"]
    held: list[SessionCacheCasesHeldItem]
    written: SessionCacheCasesWritten


class SessionCacheCasesWritesItemAnnotationsHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesWrittenEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesWritesItemAnnotationsWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesWrittenEntriesItem]


class SessionCacheCasesWritesItemAnnotations(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["annotations"]
    held: list[SessionCacheCasesWritesItemAnnotationsHeldItem]
    written: SessionCacheCasesWritesItemAnnotationsWritten


class SessionCacheCasesWritesItemAnnotationHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesWritesItemAnnotationWrittenEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesWritesItemAnnotationWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesWritesItemAnnotationWrittenEntriesItem]


class SessionCacheCasesWritesItemAnnotation(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["annotation"]
    held: list[SessionCacheCasesWritesItemAnnotationHeldItem]
    written: SessionCacheCasesWritesItemAnnotationWritten


class SessionCacheCasesWritesItemEntityTypesHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[str]


class SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[str]


class SessionCacheCasesWritesItemEntityTypesWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem]


class SessionCacheCasesWritesItemEntityTypes(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["entityTypes"]
    held: list[SessionCacheCasesWritesItemEntityTypesHeldItem]
    written: SessionCacheCasesWritesItemEntityTypesWritten


class SessionCacheCasesWritesItemTagSchemasHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[JsonValue]


class SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[JsonValue]


class SessionCacheCasesWritesItemTagSchemasWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem]


class SessionCacheCasesWritesItemTagSchemas(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["tagSchemas"]
    held: list[SessionCacheCasesWritesItemTagSchemasHeldItem]
    written: SessionCacheCasesWritesItemTagSchemasWritten


type SessionCacheCasesWritesItem = Annotated[
    SessionCacheCasesWritesItemResource
    | SessionCacheCasesWritesItemAnnotations
    | SessionCacheCasesWritesItemAnnotation
    | SessionCacheCasesWritesItemEntityTypes
    | SessionCacheCasesWritesItemTagSchemas,
    Field(discriminator="query"),
]


class SessionCacheCasesRefusedWritesItemResourceHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesRefusedWritesItemResourceWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem]


class SessionCacheCasesRefusedWritesItemResource(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["resource"]
    held: list[SessionCacheCasesRefusedWritesItemResourceHeldItem]
    written: SessionCacheCasesRefusedWritesItemResourceWritten


class SessionCacheCasesRefusedWritesItemAnnotationsHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesRefusedWritesItemAnnotationsWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem]


class SessionCacheCasesRefusedWritesItemAnnotations(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["annotations"]
    held: list[SessionCacheCasesRefusedWritesItemAnnotationsHeldItem]
    written: SessionCacheCasesRefusedWritesItemAnnotationsWritten


class SessionCacheCasesRefusedWritesItemAnnotationHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: JsonValue


class SessionCacheCasesRefusedWritesItemAnnotationWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem]


class SessionCacheCasesRefusedWritesItemAnnotation(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["annotation"]
    held: list[SessionCacheCasesRefusedWritesItemAnnotationHeldItem]
    written: SessionCacheCasesRefusedWritesItemAnnotationWritten


class SessionCacheCasesRefusedWritesItemEntityTypesHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[str]


class SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[str]


class SessionCacheCasesRefusedWritesItemEntityTypesWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem]


class SessionCacheCasesRefusedWritesItemEntityTypes(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["entityTypes"]
    held: list[SessionCacheCasesRefusedWritesItemEntityTypesHeldItem]
    written: SessionCacheCasesRefusedWritesItemEntityTypesWritten


class SessionCacheCasesRefusedWritesItemTagSchemasHeldItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[JsonValue]


class SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem(WireModel, frozen=True, extra="forbid"):
    key: str
    value: list[JsonValue]


class SessionCacheCasesRefusedWritesItemTagSchemasWritten(WireModel, frozen=True, extra="forbid"):
    version: int
    entries: list[SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem]


class SessionCacheCasesRefusedWritesItemTagSchemas(WireModel, frozen=True, extra="forbid"):
    name: str
    query: Literal["tagSchemas"]
    held: list[SessionCacheCasesRefusedWritesItemTagSchemasHeldItem]
    written: SessionCacheCasesRefusedWritesItemTagSchemasWritten


type SessionCacheCasesRefusedWritesItem = Annotated[
    SessionCacheCasesRefusedWritesItemResource
    | SessionCacheCasesRefusedWritesItemAnnotations
    | SessionCacheCasesRefusedWritesItemAnnotation
    | SessionCacheCasesRefusedWritesItemEntityTypes
    | SessionCacheCasesRefusedWritesItemTagSchemas,
    Field(discriminator="query"),
]


class SessionCacheCasesPlacesItem(WireModel, frozen=True, extra="forbid"):
    name: str
    stored: JsonValue | None = None
    stored_text: Annotated[str | None, Field(alias="storedText")] = None
    kept: dict[str, str]


class SessionCacheCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[SessionCacheCasesCasesItem]
    writes: list[SessionCacheCasesWritesItem]
    refused_writes: Annotated[list[SessionCacheCasesRefusedWritesItem], Field(alias="refusedWrites")]
    places: list[SessionCacheCasesPlacesItem]


class SessionCasesClaims(WireModel, frozen=True, extra="forbid"):
    iat: int | None = None
    exp: int | None = None


class SessionCasesRefreshScheduleItem(WireModel, frozen=True, extra="forbid"):
    why: str
    claims: SessionCasesClaims | None = None
    token: str | None = None
    now: int
    delay: int | None


class SessionCasesTokenExpiryItem(WireModel, frozen=True, extra="forbid"):
    why: str
    token: str
    exp: int | None


type SessionCasesStored = Literal["unexpired", "expired", "none"]

type SessionCasesGatewayItem = Literal["accepts", "refuses", "unreachable"]

type SessionCasesIssuerItem = Literal["renews", "refuses", "unreachable"]

type SessionCasesEnds = Literal["signed-in", "signed-out", "unconfirmed"]

type SessionCasesSessionEndReason = Literal["expired", "refused"]


class SessionCasesThen(WireModel, frozen=True, extra="forbid"):
    asks: int
    renewals: int
    ends: SessionCasesEnds


class SessionCasesStartupItem(WireModel, frozen=True, extra="forbid"):
    why: str
    stored: SessionCasesStored
    gateway: list[SessionCasesGatewayItem]
    issuer: list[SessionCasesIssuerItem]
    asks: int
    renewals: int
    ends: SessionCasesEnds
    told: SessionCasesSessionEndReason | None
    error: str | None
    kept: bool
    then: SessionCasesThen | None = None


type SessionCasesRefused = Literal["held", "replaced"]


class SessionCasesItemThen(WireModel, frozen=True, extra="forbid"):
    asks: int
    renewals: int
    ends: SessionCasesEnds


class SessionCasesRefusalItem(WireModel, frozen=True, extra="forbid"):
    why: str
    refused: SessionCasesRefused
    issuer: list[SessionCasesIssuerItem]
    gateway: list[SessionCasesGatewayItem]
    asks: int
    renewals: int
    given: bool
    ends: SessionCasesEnds
    told: SessionCasesSessionEndReason | None
    error: str | None
    kept: bool
    then: SessionCasesItemThen | None = None


class SessionCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    told: JsonValue
    refresh_schedule: Annotated[list[SessionCasesRefreshScheduleItem], Field(alias="refreshSchedule")]
    token_expiry: Annotated[list[SessionCasesTokenExpiryItem], Field(alias="tokenExpiry")]
    startup: list[SessionCasesStartupItem]
    refusal: list[SessionCasesRefusalItem]


class SessionClientAssertionCasesJwk(WireModel, frozen=True, extra="forbid"):
    kty: str
    n: str
    e: str


class SessionClientAssertionCasesThumbprintsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    jwk: SessionClientAssertionCasesJwk
    thumbprint: str


class SessionClientAssertionCasesHeader(WireModel, frozen=True, extra="forbid"):
    alg: str
    kid: str


class SessionClientAssertionCasesClaims(WireModel, frozen=True, extra="forbid"):
    iss: str
    sub: str
    aud: str
    jti: str
    iat: int
    exp: int


class SessionClientAssertionCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    jwk: SessionClientAssertionCasesJwk
    client_id: Annotated[str, Field(alias="clientId")]
    token_endpoint: Annotated[str, Field(alias="tokenEndpoint")]
    issued_at: Annotated[int, Field(alias="issuedAt")]
    jti: str
    header: SessionClientAssertionCasesHeader
    claims: SessionClientAssertionCasesClaims


class SessionClientAssertionCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    form: list[str]
    grant_type: Annotated[Literal["client_credentials"], Field(alias="grantType")]
    assertion_type: Annotated[str, Field(alias="assertionType")]
    lifetime_seconds: Annotated[int, Field(alias="lifetimeSeconds")]
    thumbprints: list[SessionClientAssertionCasesThumbprintsItem]
    cases: list[SessionClientAssertionCasesCasesItem]


class SessionGatewayUrlCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    endpoint: JsonValue
    origin: str | None


class SessionGatewayUrlCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[SessionGatewayUrlCasesCasesItem]


type SessionOpenResourceCasesKb = Literal["itself", "unanswered"]

type SessionOpenResourceCasesResourcesValue = Literal["ready", "gone", "unanswered"]


class SessionOpenResourceCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    kb: SessionOpenResourceCasesKb
    open: list[str]
    resources: dict[str, SessionOpenResourceCasesResourcesValue]
    asked: list[str]
    still_open: Annotated[list[str], Field(alias="stillOpen")]


class SessionOpenResourceCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[SessionOpenResourceCasesCasesItem]


class SessionPersistedCasesPeopleValue(WireModel, frozen=True, extra="forbid"):
    did: str
    person_key: Annotated[str, Field(alias="personKey")]


class SessionPersistedCasesKeysItem(WireModel, frozen=True, extra="forbid"):
    why: str
    kb_id: Annotated[str, Field(alias="kbId")]
    did: str
    person_key: Annotated[str, Field(alias="personKey")]
    last_event_id_key: Annotated[str, Field(alias="lastEventIdKey")]
    cache_keys: Annotated[dict[str, str], Field(alias="cacheKeys")]


type SessionPersistedCasesBy = Literal["signOut", "removal", "signIn", "expiry", "refusal"]

type SessionPersistedCasesStored = Literal["expired", "unexpired"]

type SessionPersistedCasesSignedIn = Literal["named", "unnamed", "none"]

type SessionPersistedCasesRemoves = Literal["person", "nothing"]


class SessionPersistedCasesForgetItem(WireModel, frozen=True, extra="forbid"):
    why: str
    by: SessionPersistedCasesBy
    stored: SessionPersistedCasesStored | None = None
    signed_in: Annotated[SessionPersistedCasesSignedIn, Field(alias="signedIn")]
    open: bool
    removes: SessionPersistedCasesRemoves


type SessionPersistedCasesGateway = Literal["names", "unreachable"]

type SessionPersistedCasesFirst = Literal["kept", "fresh"]


class SessionPersistedCasesStartupItem(WireModel, frozen=True, extra="forbid"):
    why: str
    signed_in: Annotated[SessionPersistedCasesSignedIn, Field(alias="signedIn")]
    gateway: SessionPersistedCasesGateway
    first: SessionPersistedCasesFirst
    then: SessionPersistedCasesFirst
    recorded: str | None
    place: str | None
    untouched: bool | None = None


class SessionPersistedCasesItemStored(WireModel, frozen=True, extra="forbid"):
    person_key: Annotated[str | None, Field(alias="personKey")]


class SessionPersistedCasesCrossTabItem(WireModel, frozen=True, extra="forbid"):
    why: str
    stored: SessionPersistedCasesItemStored | None
    saved: bool


class SessionPersistedCasesInProcessItemStored(WireModel, frozen=True, extra="forbid"):
    person_key: Annotated[str | None, Field(alias="personKey")]


class SessionPersistedCasesInProcessItem(WireModel, frozen=True, extra="forbid"):
    why: str
    stored: SessionPersistedCasesInProcessItemStored | None
    saved: bool


class SessionPersistedCasesResumeFromItem(WireModel, frozen=True, extra="forbid"):
    why: str
    frames: list[str]
    resumes: str | None


class SessionPersistedCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    people: dict[str, SessionPersistedCasesPeopleValue]
    keys: list[SessionPersistedCasesKeysItem]
    forget_storage: Annotated[dict[str, str], Field(alias="forgetStorage")]
    forget: list[SessionPersistedCasesForgetItem]
    who_am_i: Annotated[JsonValue, Field(alias="whoAmI")]
    startup_storage: Annotated[dict[str, str], Field(alias="startupStorage")]
    startup: list[SessionPersistedCasesStartupItem]
    cross_tab: Annotated[list[SessionPersistedCasesCrossTabItem], Field(alias="crossTab")]
    in_process: Annotated[list[SessionPersistedCasesInProcessItem], Field(alias="inProcess")]
    resume_from: Annotated[list[SessionPersistedCasesResumeFromItem], Field(alias="resumeFrom")]


class SessionRegistryCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    one: JsonValue
    other: JsonValue
    same_place: Annotated[bool, Field(alias="samePlace")]


class SessionRegistryCasesOpenResourceOrderItem(WireModel, frozen=True, extra="forbid"):
    why: str
    open: list[JsonValue]
    shown: list[str]


class SessionRegistryCasesActivationsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    registered: list[str]
    active: str | None
    activates: str
    refused: bool
    active_after: Annotated[str | None, Field(alias="activeAfter")]


type SessionRegistryCasesBy = Literal["signOut", "removal"]


class SessionRegistryCasesForgetsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    by: SessionRegistryCasesBy
    registered: list[str]
    stored: list[str]
    active: str | None
    forgets: str
    refused: bool
    registered_after: Annotated[list[str], Field(alias="registeredAfter")]
    stored_after: Annotated[list[str], Field(alias="storedAfter")]
    active_after: Annotated[str | None, Field(alias="activeAfter")]


class SessionRegistryCasesWrittenElsewhereItem(WireModel, frozen=True, extra="forbid"):
    why: str
    registered: list[str]
    stored: list[str]
    active: str | None
    registered_then: Annotated[list[str], Field(alias="registeredThen")]
    stored_then: Annotated[list[str], Field(alias="storedThen")]
    active_then: Annotated[str | None, Field(alias="activeThen")]
    rewritten: list[str]
    registered_after: Annotated[list[str], Field(alias="registeredAfter")]
    active_after: Annotated[str | None, Field(alias="activeAfter")]
    session_after: Annotated[bool, Field(alias="sessionAfter")]


class SessionRegistryCasesOpenWrittenElsewhereItem(WireModel, frozen=True, extra="forbid"):
    why: str
    open: list[JsonValue]
    written: str | None
    shown: list[str]


class SessionRegistryCasesViewedWrittenElsewhereItem(WireModel, frozen=True, extra="forbid"):
    why: str
    viewed: str | None
    written: str | None
    viewed_after: Annotated[str | None, Field(alias="viewedAfter")]


class SessionRegistryCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[SessionRegistryCasesCasesItem]
    open_resource_order: Annotated[list[SessionRegistryCasesOpenResourceOrderItem], Field(alias="openResourceOrder")]
    activations: list[SessionRegistryCasesActivationsItem]
    forgets: list[SessionRegistryCasesForgetsItem]
    written_elsewhere: Annotated[list[SessionRegistryCasesWrittenElsewhereItem], Field(alias="writtenElsewhere")]
    open_written_elsewhere: Annotated[list[SessionRegistryCasesOpenWrittenElsewhereItem], Field(alias="openWrittenElsewhere")]
    viewed_written_elsewhere: Annotated[list[SessionRegistryCasesViewedWrittenElsewhereItem], Field(alias="viewedWrittenElsewhere")]


type SessionRegistryErrorsCasesWhile = Literal["opening", "active"]


class SessionRegistryErrorsCasesOwn(WireModel, frozen=True, extra="forbid"):
    own: str


class SessionRegistryErrorsCasesTransport(WireModel, frozen=True, extra="forbid"):
    transport: str
    message: str


type SessionRegistryErrorsCasesSaidItem = SessionRegistryErrorsCasesOwn | SessionRegistryErrorsCasesTransport


class SessionRegistryErrorsCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    while_: Annotated[SessionRegistryErrorsCasesWhile, Field(alias="while")]
    said: list[SessionRegistryErrorsCasesSaidItem]
    registry_errors: Annotated[list[str], Field(alias="registryErrors")]
    permission_denied: Annotated[str | None, Field(alias="permissionDenied")] = None


class SessionRegistryErrorsCasesClosingItem(WireModel, frozen=True, extra="forbid"):
    why: str
    owed: bool
    registry_errors: Annotated[list[str], Field(alias="registryErrors")]


class SessionRegistryErrorsCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[SessionRegistryErrorsCasesCasesItem]
    closing: list[SessionRegistryErrorsCasesClosingItem]


class SessionStoredKeysItem(WireModel, frozen=True, extra="forbid"):
    member: str
    key: str
    docs: str


class SessionStoredSessionKeyPrefix(WireModel, frozen=True, extra="forbid"):
    prefix: str
    docs: str


class SessionStoredExample(WireModel, frozen=True, extra="forbid"):
    kb_id: Annotated[str, Field(alias="kbId")]
    did: str
    key: str


class SessionStoredLastEventIdKeyPrefix(WireModel, frozen=True, extra="forbid"):
    prefix: str
    docs: str
    example: SessionStoredExample


class SessionStoredCacheKeyPrefixExample(WireModel, frozen=True, extra="forbid"):
    kb_id: Annotated[str, Field(alias="kbId")]
    did: str
    query: str
    key: str


class SessionStoredCacheKeyPrefix(WireModel, frozen=True, extra="forbid"):
    prefix: str
    docs: str
    example: SessionStoredCacheKeyPrefixExample


class SessionStoredWholeKey(WireModel, frozen=True, extra="forbid"):
    key: str
    docs: str


class SessionStoredTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    keys: list[SessionStoredKeysItem]
    session_key_prefix: Annotated[SessionStoredSessionKeyPrefix, Field(alias="sessionKeyPrefix")]
    last_event_id_key_prefix: Annotated[SessionStoredLastEventIdKeyPrefix, Field(alias="lastEventIdKeyPrefix")]
    cache_key_prefix: Annotated[SessionStoredCacheKeyPrefix, Field(alias="cacheKeyPrefix")]
    whole_key: Annotated[SessionStoredWholeKey, Field(alias="wholeKey")]
    stored_session: Annotated[JsonValue, Field(alias="storedSession")]
    pending_authorization: Annotated[JsonValue, Field(alias="pendingAuthorization")]
    open_resource: Annotated[JsonValue, Field(alias="openResource")]
    cache_document: Annotated[JsonValue, Field(alias="cacheDocument")]
    last_event_ids: Annotated[JsonValue, Field(alias="lastEventIds")]


type SignInStoreCasesSystem = Literal["macos", "windows", "other"]


class SignInStoreCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    os: SignInStoreCasesSystem
    home: str | None
    xdg_state_home: Annotated[str | None, Field(alias="xdgStateHome")]
    local_app_data: Annotated[str | None, Field(alias="localAppData")] = None
    dir: str | None


class SignInStoreCasesKept(WireModel, frozen=True, extra="forbid"):
    token: str
    refresh_token: Annotated[str, Field(alias="refreshToken")]


type SignInStoreCasesWhen = Literal["before", "during"]

type SignInStoreCasesDoes = Literal["renews", "signs-out"]


class SignInStoreCasesMeanwhile(WireModel, frozen=True, extra="forbid"):
    when: SignInStoreCasesWhen
    does: SignInStoreCasesDoes
    theirs: SignInStoreCasesKept | None = None


class SignInStoreCasesIssues(WireModel, frozen=True, extra="forbid"):
    token: str
    refresh_token: Annotated[str | None, Field(alias="refreshToken")] = None


class SignInStoreCasesRenewalsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    kept: SignInStoreCasesKept
    holding: str | None
    meanwhile: SignInStoreCasesMeanwhile | None
    expired: list[str]
    issues: SignInStoreCasesIssues
    spends: str | None
    leaves: SignInStoreCasesKept | None
    gives: str | None


class SignInStoreCasesLayoutItem(WireModel, frozen=True, extra="forbid"):
    why: str
    read: str
    written: str | None


class SignInStoreCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[SignInStoreCasesCasesItem]
    renewals: list[SignInStoreCasesRenewalsItem]
    layout: list[SignInStoreCasesLayoutItem]


class SmelterReconcileCasesResourcesItem(WireModel, frozen=True, extra="forbid"):
    id: str
    checksum: str | None = None
    media_type: Annotated[str | None, Field(alias="mediaType")] = None
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class SmelterReconcileCasesDeclinedItem(WireModel, frozen=True, extra="forbid"):
    id: str
    checksum: str
    media_type: Annotated[str, Field(alias="mediaType")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None


class SmelterReconcileCasesAnnotationsItem(WireModel, frozen=True, extra="forbid"):
    id: str
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class SmelterReconcileCasesIndex(WireModel, frozen=True, extra="forbid"):
    resources: list[SmelterReconcileCasesResourcesItem]
    declined: list[SmelterReconcileCasesDeclinedItem]
    annotations: list[SmelterReconcileCasesAnnotationsItem]


class SmelterReconcileCasesAnchoredText(WireModel, frozen=True, extra="forbid"):
    checksum: str
    content_checksum: Annotated[str, Field(alias="contentChecksum")]


class SmelterReconcileCasesItemAnnotationsItem(WireModel, frozen=True, extra="forbid"):
    id: str
    quote: str
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class SmelterReconcileCasesCatalogItem(WireModel, frozen=True, extra="forbid"):
    id: str
    media_type: Annotated[str | None, Field(alias="mediaType")] = None
    checksum: str | None = None
    anchored_text: Annotated[SmelterReconcileCasesAnchoredText | None, Field(alias="anchoredText")] = None
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    annotations: list[SmelterReconcileCasesItemAnnotationsItem]


class SmelterReconcileCasesEmbed(WireModel, frozen=True, extra="forbid"):
    kind: Literal["embed"]
    resource: str


class SmelterReconcileCasesRestamp(WireModel, frozen=True, extra="forbid"):
    kind: Literal["restamp"]
    resource: str


class SmelterReconcileCasesPurge(WireModel, frozen=True, extra="forbid"):
    kind: Literal["purge"]
    resource: str


class SmelterReconcileCasesEmbedAnnotation(WireModel, frozen=True, extra="forbid"):
    kind: Literal["embed-annotation"]
    annotation: str
    resource: str


class SmelterReconcileCasesPurgeAnnotation(WireModel, frozen=True, extra="forbid"):
    kind: Literal["purge-annotation"]
    annotation: str


class SmelterReconcileCasesRestampAnnotation(WireModel, frozen=True, extra="forbid"):
    kind: Literal["restamp-annotation"]
    annotation: str
    resource: str


type SmelterReconcileCasesWorkItem = Annotated[
    SmelterReconcileCasesEmbed
    | SmelterReconcileCasesRestamp
    | SmelterReconcileCasesPurge
    | SmelterReconcileCasesEmbedAnnotation
    | SmelterReconcileCasesPurgeAnnotation
    | SmelterReconcileCasesRestampAnnotation,
    Field(discriminator="kind"),
]


class SmelterReconcileCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    index: SmelterReconcileCasesIndex
    catalog: list[SmelterReconcileCasesCatalogItem]
    work: list[SmelterReconcileCasesWorkItem]


class SmelterReconcileCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[SmelterReconcileCasesCasesItem]


type StackCasesSchema = Literal["Inference", "Issuer", "KnowledgeIndex", "ProjectConfig", "StackKnowledgeBase", "VectorStore", "WorkerPool"]


class StackCasesPatchAccepted(WireModel, frozen=True, extra="forbid"):
    why: str
    schema_: Annotated[StackCasesSchema, Field(alias="schema")]
    base: str
    patch: JsonValue
    verdict: Literal["accepted"]


type StackCasesReason = Literal["unknown-field", "missing-required", "wrong-type", "not-allowed", "exactly-one"]


class StackCasesPatchRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    schema_: Annotated[StackCasesSchema, Field(alias="schema")]
    base: str
    patch: JsonValue
    verdict: Literal["refused"]
    at: str
    reason: StackCasesReason


class StackCasesDocumentAccepted(WireModel, frozen=True, extra="forbid"):
    why: str
    schema_: Annotated[StackCasesSchema, Field(alias="schema")]
    document: str
    verdict: Literal["accepted"]


class StackCasesDocumentRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    schema_: Annotated[StackCasesSchema, Field(alias="schema")]
    document: str
    verdict: Literal["refused"]
    at: str
    reason: StackCasesReason


type StackCasesCasesItem = StackCasesPatchAccepted | StackCasesPatchRefused | StackCasesDocumentAccepted | StackCasesDocumentRefused


class StackCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[StackCasesCasesItem]


class StewardIdCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    rule: str
    resource_id: Annotated[str, Field(alias="resourceId")]
    checksum: str
    number: int
    id: str


class StewardIdCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[StewardIdCasesCasesItem]


class StewardLookCasesResource(WireModel, frozen=True, extra="forbid"):
    text_source: Annotated[str, Field(alias="textSource")]
    archived: bool
    text: bool


type StewardLookCasesStatus = Literal["pending", "running", "complete", "failed", "cancelled"]

type StewardLookCasesFailureClass = Literal["transient", "deterministic", "withheld"]

type StewardLookCasesAbout = Literal["these", "others"]


class StewardLookCasesQueueItem(WireModel, frozen=True, extra="forbid"):
    job: str
    status: StewardLookCasesStatus
    by_name: Annotated[Literal[True] | None, Field(alias="byName")] = None
    by_hand: Annotated[Literal[True] | None, Field(alias="byHand")] = None
    stop_asked: Annotated[Literal[True] | None, Field(alias="stopAsked")] = None
    completed_at: Annotated[str | None, Field(alias="completedAt")] = None
    failure_class: Annotated[StewardLookCasesFailureClass | None, Field(alias="failureClass")] = None
    about: StewardLookCasesAbout | None = None


type StewardLookCasesEvent = Literal["job:assigned", "job:released", "job:completed", "job:failed", "job:cancelled"]


class StewardLookCasesLogItem(WireModel, frozen=True, extra="forbid"):
    job: str
    event: StewardLookCasesEvent
    at: str
    failure_class: Annotated[StewardLookCasesFailureClass | None, Field(alias="failureClass")] = None
    will_retry: Annotated[bool | None, Field(alias="willRetry")] = None
    about: StewardLookCasesAbout | None = None


class StewardLookCasesNothing(WireModel, frozen=True, extra="forbid"):
    nothing: Literal[True]


class StewardLookCasesWaits(WireModel, frozen=True, extra="forbid"):
    waits: str


class StewardLookCasesAsks(WireModel, frozen=True, extra="forbid"):
    asks: str


class StewardLookCasesLater(WireModel, frozen=True, extra="forbid"):
    later: str


class StewardLookCasesGivesUp(WireModel, frozen=True, extra="forbid"):
    gives_up: Annotated[str, Field(alias="givesUp")]


type StewardLookCasesDoes = (
    StewardLookCasesNothing | StewardLookCasesWaits | StewardLookCasesAsks | StewardLookCasesLater | StewardLookCasesGivesUp
)


class StewardLookCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    rule: str
    resource: StewardLookCasesResource | None = None
    queue: list[StewardLookCasesQueueItem]
    log: list[StewardLookCasesLogItem]
    does: StewardLookCasesDoes


class StewardLookCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    now: str
    cases: list[StewardLookCasesCasesItem]


type StewardPauseCasesStatus = Literal["pending", "running", "complete", "failed", "cancelled"]

type StewardPauseCasesFailureClass = Literal["transient", "deterministic", "withheld"]


class StewardPauseCasesQueueItem(WireModel, frozen=True, extra="forbid"):
    rule: str | None = None
    status: StewardPauseCasesStatus
    stop_asked: Annotated[Literal[True] | None, Field(alias="stopAsked")] = None
    completed_at: Annotated[str | None, Field(alias="completedAt")] = None
    failure_class: Annotated[StewardPauseCasesFailureClass | None, Field(alias="failureClass")] = None


type StewardPauseCasesAsksFor = Literal["everything", "one", "nothing"]


class StewardPauseCasesRulesItem(WireModel, frozen=True, extra="forbid"):
    rule: str
    asks_for: Annotated[StewardPauseCasesAsksFor, Field(alias="asksFor")]


class StewardPauseCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    queue: list[StewardPauseCasesQueueItem]
    rules: list[StewardPauseCasesRulesItem]


class StewardPauseCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[StewardPauseCasesCasesItem]


class StewardRuleCasesStewardRulePart(WireModel, frozen=True, extra="forbid"):
    not_: Annotated[Literal[True] | None, Field(alias="not")] = None
    word: str
    of: list[str]


class StewardRuleCasesStewardRulesWaysItem(WireModel, frozen=True, extra="forbid"):
    name: str
    where: list[StewardRuleCasesStewardRulePart]


class StewardRuleCasesStewardRulesDefinitionsItem(WireModel, frozen=True, extra="forbid"):
    word: str
    of: list[str]
    ways: list[StewardRuleCasesStewardRulesWaysItem]


class StewardRuleCasesStewardRulesHolds(WireModel, frozen=True, extra="forbid"):
    word: str
    of: list[str]


type StewardRuleCasesJobType = Literal["mark", "yield"]

type StewardRuleCasesJobYield = Literal["resource", "anchored-text"]


class StewardRuleCasesStewardRulesMake(WireModel, frozen=True, extra="forbid"):
    job_type: Annotated[StewardRuleCasesJobType, Field(alias="jobType")]
    yields: StewardRuleCasesJobYield | None = None
    of: list[str]


class StewardRuleCasesStewardRulesFor(WireModel, frozen=True, extra="forbid"):
    word: Literal["creator"]
    of: list[str]


class StewardRuleCasesStewardRulesRetry(WireModel, frozen=True, extra="forbid"):
    count: int
    every_ms: Annotated[int, Field(alias="everyMs")]


class StewardRuleCasesStewardRulesRulesItem(WireModel, frozen=True, extra="forbid"):
    name: str
    where: list[StewardRuleCasesStewardRulePart]
    holds: StewardRuleCasesStewardRulesHolds
    make: StewardRuleCasesStewardRulesMake
    for_: Annotated[StewardRuleCasesStewardRulesFor, Field(alias="for")]
    retry: StewardRuleCasesStewardRulesRetry


class StewardRuleCasesDisplay(WireModel, frozen=True, extra="forbid"):
    media_type: Annotated[str, Field(alias="mediaType")]
    checksum: str


class StewardRuleCasesRecordItem(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    archived: bool
    creator: str
    display: StewardRuleCasesDisplay | None = None
    texts: list[str]


class StewardRuleCasesLacksItem(WireModel, frozen=True, extra="forbid"):
    rule: str
    requester: str
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    job: JsonValue


class StewardRuleCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    record: list[StewardRuleCasesRecordItem]
    lacks: list[StewardRuleCasesLacksItem]


class StewardRuleCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    definitions: list[StewardRuleCasesStewardRulesDefinitionsItem]
    rules: list[StewardRuleCasesStewardRulesRulesItem]
    cases: list[StewardRuleCasesCasesItem]


class TextAnchoredTextCasesTaken(WireModel, frozen=True, extra="forbid"):
    why: str
    resource: JsonValue
    taken: str


type TextAnchoredTextCasesAbsentAbsent = Literal["not-yet", "no-map"]


class TextAnchoredTextCasesAbsent(WireModel, frozen=True, extra="forbid"):
    why: str
    resource: JsonValue
    absent: TextAnchoredTextCasesAbsentAbsent


type TextAnchoredTextCasesCasesItem = TextAnchoredTextCasesTaken | TextAnchoredTextCasesAbsent


class TextAnchoredTextCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[TextAnchoredTextCasesCasesItem]


class TextChunkCasesSmelterChunking(WireModel, frozen=True, extra="forbid"):
    chunk_size: Annotated[int, Field(alias="chunkSize")]
    overlap: int


class TextChunkCasesCutsItem(WireModel, frozen=True, extra="forbid"):
    at: int
    piece: str
    next: int


class TextChunkCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    text: str
    estimated_tokens: Annotated[int, Field(alias="estimatedTokens")]
    chunking: TextChunkCasesSmelterChunking
    chunks: list[str]
    cuts: list[TextChunkCasesCutsItem]


class TextChunkCasesChunking(WireModel, frozen=True, extra="forbid"):
    chunk_size: Annotated[int, Field(alias="chunkSize")]
    overlap: int


class TextChunkCasesRefusedItem(WireModel, frozen=True, extra="forbid"):
    why: str
    chunking: TextChunkCasesChunking


class TextChunkCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    defaults: TextChunkCasesSmelterChunking
    cases: list[TextChunkCasesCasesItem]
    refused: list[TextChunkCasesRefusedItem]


class TextDecodeCasesText(WireModel, frozen=True, extra="forbid"):
    why: str
    content_type: Annotated[str, Field(alias="contentType")]
    bytes: str
    text: str


class TextDecodeCasesRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    content_type: Annotated[str, Field(alias="contentType")]
    bytes: str
    refused: str


type TextDecodeCasesCasesItem = TextDecodeCasesText | TextDecodeCasesRefused


class TextDecodeCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[TextDecodeCasesCasesItem]


class TextEncodingCasesEveryByte(WireModel, frozen=True, extra="forbid"):
    encoding: str
    labels: list[str]
    every_byte: Annotated[str, Field(alias="everyByte")]


class TextEncodingCasesBytes(WireModel, frozen=True, extra="forbid"):
    encoding: str
    labels: list[str]
    bytes: str
    text: str


class TextEncodingCasesRefused(WireModel, frozen=True, extra="forbid"):
    encoding: str
    labels: list[str]
    refused: Literal[True]


type TextEncodingCasesCasesItem = TextEncodingCasesEveryByte | TextEncodingCasesBytes | TextEncodingCasesRefused


class TextEncodingCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[TextEncodingCasesCasesItem]


class TextOffsetCasesSpansItem(WireModel, frozen=True, extra="forbid"):
    exact: str
    occurrence: int
    start: int
    end: int


class TextOffsetCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    text: str
    code_points: Annotated[int, Field(alias="codePoints")]
    spans: list[TextOffsetCasesSpansItem]


class TextOffsetCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[TextOffsetCasesCasesItem]


class TextUnpackCasesUnpacked(WireModel, frozen=True, extra="forbid"):
    why: str
    packed: str
    unpacked: JsonValue


class TextUnpackCasesRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    packed: str
    refused: Literal[True]


type TextUnpackCasesCasesItem = TextUnpackCasesUnpacked | TextUnpackCasesRefused


class TextUnpackCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[TextUnpackCasesCasesItem]


class VectorsPayloadCasesResources(WireModel, frozen=True, extra="forbid"):
    distance: Literal["Cosine"]
    indexes: dict[str, str]


class VectorsPayloadCasesDeclined(WireModel, frozen=True, extra="forbid"):
    distance: Literal["Dot"]
    size: Literal[1]
    indexes: dict[str, str]


class VectorsPayloadCasesCollections(WireModel, frozen=True, extra="forbid"):
    resources: VectorsPayloadCasesResources
    annotations: VectorsPayloadCasesResources
    declined: VectorsPayloadCasesDeclined


class VectorsPayloadCasesChunksItem(WireModel, frozen=True, extra="forbid"):
    index: int
    text: str
    embedding: list[float]


class VectorsPayloadCasesPayload(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    chunk_index: Annotated[int, Field(alias="chunkIndex")]
    text: str
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str, Field(alias="mediaType")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesResult(WireModel, frozen=True, extra="forbid"):
    score: float
    resource_id: Annotated[str, Field(alias="resourceId")]
    text: str
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesPointsItem(WireModel, frozen=True, extra="forbid"):
    qdrant_id: Annotated[str, Field(alias="qdrantId")]
    payload: VectorsPayloadCasesPayload
    result: VectorsPayloadCasesResult


class VectorsPayloadCasesStamp(WireModel, frozen=True, extra="forbid"):
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str, Field(alias="mediaType")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesResourceStoredResourceStored(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    chunks: list[VectorsPayloadCasesChunksItem]
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str, Field(alias="mediaType")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[bool | None, Field(alias="machineRead")] = None
    points: list[VectorsPayloadCasesPointsItem]
    stamp: VectorsPayloadCasesStamp


class VectorsPayloadCasesResourceStored(WireModel, frozen=True, extra="forbid"):
    why: str
    resource_stored: Annotated[VectorsPayloadCasesResourceStoredResourceStored, Field(alias="resourceStored")]


type VectorsPayloadCasesMotivation = Literal["assessing", "commenting", "highlighting", "linking", "tagging"]


class VectorsPayloadCasesPointPayload(WireModel, frozen=True, extra="forbid"):
    annotation_id: Annotated[str, Field(alias="annotationId")]
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: VectorsPayloadCasesMotivation
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    text: str
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesPointResult(WireModel, frozen=True, extra="forbid"):
    score: float
    resource_id: Annotated[str, Field(alias="resourceId")]
    annotation_id: Annotated[str, Field(alias="annotationId")]
    text: str
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesPoint(WireModel, frozen=True, extra="forbid"):
    qdrant_id: Annotated[str, Field(alias="qdrantId")]
    payload: VectorsPayloadCasesPointPayload
    result: VectorsPayloadCasesPointResult


class VectorsPayloadCasesAnnotationStoredAnnotationStored(WireModel, frozen=True, extra="forbid"):
    annotation_id: Annotated[str, Field(alias="annotationId")]
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: VectorsPayloadCasesMotivation
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    text: str
    embedding: list[float]
    machine_read: Annotated[bool | None, Field(alias="machineRead")] = None
    point: VectorsPayloadCasesPoint


class VectorsPayloadCasesAnnotationStored(WireModel, frozen=True, extra="forbid"):
    why: str
    annotation_stored: Annotated[VectorsPayloadCasesAnnotationStoredAnnotationStored, Field(alias="annotationStored")]


class VectorsPayloadCasesDeclineStoredPointPayload(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str, Field(alias="mediaType")]
    reason: str


class VectorsPayloadCasesDeclineStoredPoint(WireModel, frozen=True, extra="forbid"):
    qdrant_id: Annotated[str, Field(alias="qdrantId")]
    payload: VectorsPayloadCasesDeclineStoredPointPayload


class VectorsPayloadCasesDeclineStoredDeclineStored(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str, Field(alias="mediaType")]
    reason: str
    point: VectorsPayloadCasesDeclineStoredPoint


class VectorsPayloadCasesDeclineStored(WireModel, frozen=True, extra="forbid"):
    why: str
    decline_stored: Annotated[VectorsPayloadCasesDeclineStoredDeclineStored, Field(alias="declineStored")]


class VectorsPayloadCasesStampReadPayload(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str | None, Field(alias="resourceId")] = None
    chunk_index: Annotated[int, Field(alias="chunkIndex")]
    text: str
    content_checksum: Annotated[str | None, Field(alias="contentChecksum")] = None
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str | None, Field(alias="mediaType")] = None
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesStampReadStamp(WireModel, frozen=True, extra="forbid"):
    content_checksum: Annotated[str | None, Field(alias="contentChecksum")] = None
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str | None, Field(alias="mediaType")] = None
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesStampReadStampRead(WireModel, frozen=True, extra="forbid"):
    payload: VectorsPayloadCasesStampReadPayload
    stamp: VectorsPayloadCasesStampReadStamp | None = None


class VectorsPayloadCasesStampRead(WireModel, frozen=True, extra="forbid"):
    why: str
    stamp_read: Annotated[VectorsPayloadCasesStampReadStampRead, Field(alias="stampRead")]


class VectorsPayloadCasesAnnotationStampReadPayload(WireModel, frozen=True, extra="forbid"):
    annotation_id: Annotated[str | None, Field(alias="annotationId")] = None
    resource_id: Annotated[str | None, Field(alias="resourceId")] = None
    motivation: VectorsPayloadCasesMotivation
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    text: str
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesAnnotationStampReadStamp(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str | None, Field(alias="resourceId")] = None
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class VectorsPayloadCasesAnnotationStampReadAnnotationStampRead(WireModel, frozen=True, extra="forbid"):
    payload: VectorsPayloadCasesAnnotationStampReadPayload
    stamp: VectorsPayloadCasesAnnotationStampReadStamp | None = None


class VectorsPayloadCasesAnnotationStampRead(WireModel, frozen=True, extra="forbid"):
    why: str
    annotation_stamp_read: Annotated[VectorsPayloadCasesAnnotationStampReadAnnotationStampRead, Field(alias="annotationStampRead")]


type VectorsPayloadCasesCollection = Literal["resources", "annotations"]


class VectorsPayloadCasesResultReadPayload(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    chunk_index: Annotated[int | None, Field(alias="chunkIndex")] = None
    text: str
    content_checksum: Annotated[str | None, Field(alias="contentChecksum")] = None
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str | None, Field(alias="mediaType")] = None
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    annotation_id: Annotated[str | None, Field(alias="annotationId")] = None
    motivation: VectorsPayloadCasesMotivation | None = None
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesResultReadResult(WireModel, frozen=True, extra="forbid"):
    score: float
    resource_id: Annotated[str, Field(alias="resourceId")]
    text: str
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    annotation_id: Annotated[str | None, Field(alias="annotationId")] = None
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsPayloadCasesResultReadResultRead(WireModel, frozen=True, extra="forbid"):
    collection: VectorsPayloadCasesCollection
    payload: VectorsPayloadCasesResultReadPayload
    score: float
    result: VectorsPayloadCasesResultReadResult


class VectorsPayloadCasesResultRead(WireModel, frozen=True, extra="forbid"):
    why: str
    result_read: Annotated[VectorsPayloadCasesResultReadResultRead, Field(alias="resultRead")]


class VectorsPayloadCasesNames(WireModel, frozen=True, extra="forbid"):
    resources: str
    annotations: str
    declined: str


class VectorsPayloadCasesCollectionsNamedCollectionsNamed(WireModel, frozen=True, extra="forbid"):
    kb: str
    names: VectorsPayloadCasesNames


class VectorsPayloadCasesCollectionsNamed(WireModel, frozen=True, extra="forbid"):
    why: str
    collections_named: Annotated[VectorsPayloadCasesCollectionsNamedCollectionsNamed, Field(alias="collectionsNamed")]


type VectorsPayloadCasesCasesItem = (
    VectorsPayloadCasesResourceStored
    | VectorsPayloadCasesAnnotationStored
    | VectorsPayloadCasesDeclineStored
    | VectorsPayloadCasesStampRead
    | VectorsPayloadCasesAnnotationStampRead
    | VectorsPayloadCasesResultRead
    | VectorsPayloadCasesCollectionsNamed
)


class VectorsPayloadCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    collections: VectorsPayloadCasesCollections
    cases: list[VectorsPayloadCasesCasesItem]


class VectorsStoreCasesChunksItem(WireModel, frozen=True, extra="forbid"):
    index: int
    text: str
    embedding: list[float]


class VectorsStoreCasesResourcePut(WireModel, frozen=True, extra="forbid"):
    write: Literal["resourcePut"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    chunks: list[VectorsStoreCasesChunksItem]
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str, Field(alias="mediaType")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


type VectorsStoreCasesMotivation = Literal["assessing", "commenting", "highlighting", "linking", "tagging"]


class VectorsStoreCasesAnnotationPut(WireModel, frozen=True, extra="forbid"):
    write: Literal["annotationPut"]
    annotation_id: Annotated[str, Field(alias="annotationId")]
    resource_id: Annotated[str, Field(alias="resourceId")]
    motivation: VectorsStoreCasesMotivation
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    text: str
    embedding: list[float]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsStoreCasesEntityTypesRewritten(WireModel, frozen=True, extra="forbid"):
    write: Literal["entityTypesRewritten"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class VectorsStoreCasesAnnotationEntityTypesRewritten(WireModel, frozen=True, extra="forbid"):
    write: Literal["annotationEntityTypesRewritten"]
    annotation_id: Annotated[str, Field(alias="annotationId")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class VectorsStoreCasesResourceDeleted(WireModel, frozen=True, extra="forbid"):
    write: Literal["resourceDeleted"]
    resource_id: Annotated[str, Field(alias="resourceId")]


class VectorsStoreCasesAnnotationDeleted(WireModel, frozen=True, extra="forbid"):
    write: Literal["annotationDeleted"]
    annotation_id: Annotated[str, Field(alias="annotationId")]


class VectorsStoreCasesAnnotationsOfResourceDeleted(WireModel, frozen=True, extra="forbid"):
    write: Literal["annotationsOfResourceDeleted"]
    resource_id: Annotated[str, Field(alias="resourceId")]


class VectorsStoreCasesResourceDeclined(WireModel, frozen=True, extra="forbid"):
    write: Literal["resourceDeclined"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str, Field(alias="mediaType")]
    reason: str


class VectorsStoreCasesMadeAnew(WireModel, frozen=True, extra="forbid"):
    write: Literal["madeAnew"]
    stamp: dict[str, JsonValue]


type VectorsStoreCasesWritesItem = Annotated[
    VectorsStoreCasesResourcePut
    | VectorsStoreCasesAnnotationPut
    | VectorsStoreCasesEntityTypesRewritten
    | VectorsStoreCasesAnnotationEntityTypesRewritten
    | VectorsStoreCasesResourceDeleted
    | VectorsStoreCasesAnnotationDeleted
    | VectorsStoreCasesAnnotationsOfResourceDeleted
    | VectorsStoreCasesResourceDeclined
    | VectorsStoreCasesMadeAnew,
    Field(discriminator="write"),
]


class VectorsStoreCasesFilter(WireModel, frozen=True, extra="forbid"):
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    exclude_entity_types: Annotated[list[str] | None, Field(alias="excludeEntityTypes")] = None
    resource_id: Annotated[str | None, Field(alias="resourceId")] = None
    exclude_resource_id: Annotated[str | None, Field(alias="excludeResourceId")] = None


class VectorsStoreCasesAnswersItem(WireModel, frozen=True, extra="forbid"):
    score: float
    resource_id: Annotated[str, Field(alias="resourceId")]
    text: str
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsStoreCasesResourcesSearched(WireModel, frozen=True, extra="forbid"):
    read: Literal["resourcesSearched"]
    embedding: list[float]
    limit: int
    score_threshold: Annotated[float | None, Field(alias="scoreThreshold")] = None
    filter: VectorsStoreCasesFilter | None = None
    answers: list[VectorsStoreCasesAnswersItem]


class VectorsStoreCasesAnnotationsSearchedFilter(WireModel, frozen=True, extra="forbid"):
    motivation: VectorsStoreCasesMotivation | None = None
    entity_types: Annotated[list[str] | None, Field(alias="entityTypes")] = None
    exclude_entity_types: Annotated[list[str] | None, Field(alias="excludeEntityTypes")] = None
    resource_id: Annotated[str | None, Field(alias="resourceId")] = None
    exclude_resource_id: Annotated[str | None, Field(alias="excludeResourceId")] = None


class VectorsStoreCasesAnnotationsSearchedAnswersItem(WireModel, frozen=True, extra="forbid"):
    score: float
    resource_id: Annotated[str, Field(alias="resourceId")]
    annotation_id: Annotated[str, Field(alias="annotationId")]
    text: str
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsStoreCasesAnnotationsSearched(WireModel, frozen=True, extra="forbid"):
    read: Literal["annotationsSearched"]
    embedding: list[float]
    limit: int
    score_threshold: Annotated[float | None, Field(alias="scoreThreshold")] = None
    filter: VectorsStoreCasesAnnotationsSearchedFilter | None = None
    answers: list[VectorsStoreCasesAnnotationsSearchedAnswersItem]


class VectorsStoreCasesSearchedByResource(WireModel, frozen=True, extra="forbid"):
    read: Literal["searchedByResource"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    limit: int
    score_threshold: Annotated[float | None, Field(alias="scoreThreshold")] = None
    filter: VectorsStoreCasesFilter | None = None
    answers: list[VectorsStoreCasesAnswersItem]


class VectorsStoreCasesCounted(WireModel, frozen=True, extra="forbid"):
    read: Literal["counted"]
    answers: int


class VectorsStoreCasesAnswersValue(WireModel, frozen=True, extra="forbid"):
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str, Field(alias="mediaType")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]
    machine_read: Annotated[Literal[True] | None, Field(alias="machineRead")] = None


class VectorsStoreCasesStampsListed(WireModel, frozen=True, extra="forbid"):
    read: Literal["stampsListed"]
    answers: dict[str, VectorsStoreCasesAnswersValue]


class VectorsStoreCasesStampRead(WireModel, frozen=True, extra="forbid"):
    read: Literal["stampRead"]
    resource_id: Annotated[str, Field(alias="resourceId")]
    answers: VectorsStoreCasesAnswersValue | None = None


class VectorsStoreCasesAnnotationStampsListedAnswersValue(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    entity_types: Annotated[list[str], Field(alias="entityTypes")]


class VectorsStoreCasesAnnotationStampsListed(WireModel, frozen=True, extra="forbid"):
    read: Literal["annotationStampsListed"]
    answers: dict[str, VectorsStoreCasesAnnotationStampsListedAnswersValue]


class VectorsStoreCasesDeclinedListedAnswersValue(WireModel, frozen=True, extra="forbid"):
    content_checksum: Annotated[str, Field(alias="contentChecksum")]
    anchored_text_checksum: Annotated[str | None, Field(alias="anchoredTextChecksum")] = None
    media_type: Annotated[str, Field(alias="mediaType")]
    reason: str


class VectorsStoreCasesDeclinedListed(WireModel, frozen=True, extra="forbid"):
    read: Literal["declinedListed"]
    answers: dict[str, VectorsStoreCasesDeclinedListedAnswersValue]


class VectorsStoreCasesIndexStampRead(WireModel, frozen=True, extra="forbid"):
    read: Literal["indexStampRead"]
    answers: dict[str, JsonValue] | None = None


type VectorsStoreCasesReadsItem = Annotated[
    VectorsStoreCasesResourcesSearched
    | VectorsStoreCasesAnnotationsSearched
    | VectorsStoreCasesSearchedByResource
    | VectorsStoreCasesCounted
    | VectorsStoreCasesStampsListed
    | VectorsStoreCasesStampRead
    | VectorsStoreCasesAnnotationStampsListed
    | VectorsStoreCasesDeclinedListed
    | VectorsStoreCasesIndexStampRead,
    Field(discriminator="read"),
]


class VectorsStoreCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    writes: list[VectorsStoreCasesWritesItem]
    reads: list[VectorsStoreCasesReadsItem]


class VectorsStoreCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[VectorsStoreCasesCasesItem]


class VectorsTokenCasesSmelter(WireModel, frozen=True, extra="forbid"):
    access: Literal["m"]


class VectorsTokenCasesAccessItem(WireModel, frozen=True, extra="forbid"):
    collection: str
    access: Literal["r"]


class VectorsTokenCasesLibrarian(WireModel, frozen=True, extra="forbid"):
    access: list[VectorsTokenCasesAccessItem]


class VectorsTokenCasesClaims(WireModel, frozen=True, extra="forbid"):
    smelter: VectorsTokenCasesSmelter
    librarian: VectorsTokenCasesLibrarian


class VectorsTokenCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    kb: str
    claims: VectorsTokenCasesClaims


class VectorsTokenCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[VectorsTokenCasesCasesItem]


class WeaverFoldCasesTurnsItem(WireModel, frozen=True, extra="forbid"):
    turn_id: Annotated[str, Field(alias="turnId")]
    prior_turn_id: Annotated[str | None, Field(alias="priorTurnId")] = None
    resource_id: Annotated[str, Field(alias="resourceId")]


class WeaverFoldCasesConversationsItem(WireModel, frozen=True, extra="forbid"):
    conversation_id: Annotated[str, Field(alias="conversationId")]
    created: str
    turns: list[WeaverFoldCasesTurnsItem]
    given: list[str]


class WeaverFoldCasesGraph(WireModel, frozen=True, extra="forbid"):
    resources: list[JsonValue]
    annotations: list[JsonValue]
    conversations: list[WeaverFoldCasesConversationsItem]


class WeaverFoldCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    history: list[JsonValue]
    graph: WeaverFoldCasesGraph
    applied: dict[str, int]
    refused: int | None = None


class WeaverFoldCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[WeaverFoldCasesCasesItem]


class WorkerChunkPlanCasesSizing(WireModel, frozen=True, extra="forbid"):
    grow_below: Annotated[float, Field(alias="growBelow")]
    shrink_above: Annotated[float, Field(alias="shrinkAbove")]
    grow_factor: Annotated[float, Field(alias="growFactor")]
    shrink_factor: Annotated[float, Field(alias="shrinkFactor")]


class WorkerChunkPlanCasesLimits(WireModel, frozen=True, extra="forbid"):
    context_tokens: Annotated[int, Field(alias="contextTokens")]
    max_output_tokens: Annotated[int, Field(alias="maxOutputTokens")]
    output_tokens_per_hour: Annotated[int | None, Field(alias="outputTokensPerHour")] = None


class WorkerChunkPlanCasesBudgetBudget(WireModel, frozen=True, extra="forbid"):
    size: int
    overlap: int
    floor: int
    ceiling: int
    output_budget: Annotated[int, Field(alias="outputBudget")]


class WorkerChunkPlanCasesBudget(WireModel, frozen=True, extra="forbid"):
    kind: Literal["budget"]
    why: str
    limits: WorkerChunkPlanCasesLimits
    scaffold_tokens: Annotated[int, Field(alias="scaffoldTokens")]
    types_per_call: Annotated[int, Field(alias="typesPerCall")]
    budget: WorkerChunkPlanCasesBudgetBudget


type WorkerChunkPlanCasesWorkerFailureClassCasesStatus = int | str


class WorkerChunkPlanCasesWorkerFailureClassCasesVerdict(WireModel, frozen=True, extra="forbid"):
    found: int
    counted: int
    piece_chars: Annotated[int, Field(alias="pieceChars")]


class WorkerChunkPlanCasesWorkerFailureClassCasesFailure(WireModel, frozen=True, extra="forbid"):
    name: str | None = None
    stop_reason: Annotated[str | None, Field(alias="stopReason")] = None
    aborted: Literal[True] | None = None
    status: WorkerChunkPlanCasesWorkerFailureClassCasesStatus | None = None
    salvage: list[str] | None = None
    verdict: WorkerChunkPlanCasesWorkerFailureClassCasesVerdict | None = None


class WorkerChunkPlanCasesRefused(WireModel, frozen=True, extra="forbid"):
    kind: Literal["budget"]
    why: str
    limits: WorkerChunkPlanCasesLimits
    scaffold_tokens: Annotated[int, Field(alias="scaffoldTokens")]
    types_per_call: Annotated[int, Field(alias="typesPerCall")]
    refused: WorkerChunkPlanCasesWorkerFailureClassCasesFailure


type WorkerChunkPlanCasesRecovered = int | Literal["uncut"]


class WorkerChunkPlanCasesOutcome(WireModel, frozen=True, extra="forbid"):
    recovered: WorkerChunkPlanCasesRecovered | None = None
    output_tokens: Annotated[int | None, Field(alias="outputTokens")] = None


class WorkerChunkPlanCasesBounds(WireModel, frozen=True, extra="forbid"):
    floor: int
    ceiling: int
    output_budget: Annotated[int, Field(alias="outputBudget")]


class WorkerChunkPlanCasesNextSize(WireModel, frozen=True, extra="forbid"):
    kind: Literal["step"]
    why: str
    size: int
    outcome: WorkerChunkPlanCasesOutcome
    bounds: WorkerChunkPlanCasesBounds
    next_size: Annotated[int, Field(alias="nextSize")]


class WorkerChunkPlanCasesOutcomesItem(WireModel, frozen=True, extra="forbid"):
    recovered: WorkerChunkPlanCasesRecovered | None = None
    output_tokens: Annotated[int | None, Field(alias="outputTokens")] = None
    fails: Literal[True] | None = None


class WorkerChunkPlanCasesPiecesItem(WireModel, frozen=True, extra="forbid"):
    at: int
    to: int
    size: int
    next: int


class WorkerChunkPlanCasesPieces(WireModel, frozen=True, extra="forbid"):
    kind: Literal["walk"]
    why: str
    text: str
    budget: WorkerChunkPlanCasesBudgetBudget
    outcomes: list[WorkerChunkPlanCasesOutcomesItem]
    pieces: list[WorkerChunkPlanCasesPiecesItem]
    completes: bool
    resume: JsonValue | None = None


class WorkerChunkPlanCasesItems(WireModel, frozen=True, extra="forbid"):
    items: list[str]
    output_tokens: Annotated[int | None, Field(alias="outputTokens")] = None
    counted: int | None = None


class WorkerChunkPlanCasesFails(WireModel, frozen=True, extra="forbid"):
    fails: WorkerChunkPlanCasesWorkerFailureClassCasesFailure


type WorkerChunkPlanCasesRepliesItem = WorkerChunkPlanCasesItems | WorkerChunkPlanCasesFails


class WorkerChunkPlanCasesAskedItem(WireModel, frozen=True, extra="forbid"):
    from_: Annotated[int, Field(alias="from")]
    to: int


class WorkerChunkPlanCasesResultResult(WireModel, frozen=True, extra="forbid"):
    items: list[str]
    recovered: WorkerChunkPlanCasesRecovered | None = None
    output_tokens: Annotated[int | None, Field(alias="outputTokens")] = None
    counted: list[int]
    under_reported: Annotated[list[WorkerChunkPlanCasesWorkerFailureClassCasesVerdict], Field(alias="underReported")]


class WorkerChunkPlanCasesResult(WireModel, frozen=True, extra="forbid"):
    kind: Literal["descent"]
    why: str
    piece: str
    overlap: int
    replies: list[WorkerChunkPlanCasesRepliesItem]
    asked: list[WorkerChunkPlanCasesAskedItem]
    result: WorkerChunkPlanCasesResultResult


class WorkerChunkPlanCasesRaises(WireModel, frozen=True, extra="forbid"):
    kind: Literal["descent"]
    why: str
    piece: str
    overlap: int
    replies: list[WorkerChunkPlanCasesRepliesItem]
    asked: list[WorkerChunkPlanCasesAskedItem]
    raises: int


type WorkerChunkPlanCasesCasesItem = (
    WorkerChunkPlanCasesBudget
    | WorkerChunkPlanCasesRefused
    | WorkerChunkPlanCasesNextSize
    | WorkerChunkPlanCasesPieces
    | WorkerChunkPlanCasesResult
    | WorkerChunkPlanCasesRaises
)


class WorkerChunkPlanCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    sizing: WorkerChunkPlanCasesSizing
    cases: list[WorkerChunkPlanCasesCasesItem]


type WorkerCitationCasesFormat = Literal["text/plain", "text/markdown", "application/pdf"]


class WorkerCitationCasesCitationsItem(WireModel, frozen=True, extra="forbid"):
    resource_id: Annotated[str, Field(alias="resourceId")]
    annotation_id: Annotated[str | None, Field(alias="annotationId")] = None
    start: int
    end: int
    exact: str


class WorkerCitationCasesResolved(WireModel, frozen=True, extra="forbid"):
    text: str
    citations: list[WorkerCitationCasesCitationsItem]


class WorkerCitationCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    text: str
    format: WorkerCitationCasesFormat
    context_resource_ids: Annotated[list[str], Field(alias="contextResourceIds")]
    context_annotation_ids: Annotated[list[str], Field(alias="contextAnnotationIds")]
    context_names: Annotated[dict[str, str], Field(alias="contextNames")]
    resolved: WorkerCitationCasesResolved
    dropped: list[str]


class WorkerCitationCasesContextsItem(WireModel, frozen=True, extra="forbid"):
    why: str
    context: JsonValue | None
    resource_ids: Annotated[list[str], Field(alias="resourceIds")]
    annotation_ids: Annotated[list[str], Field(alias="annotationIds")]
    names: dict[str, str]


class WorkerCitationCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[WorkerCitationCasesCasesItem]
    contexts: list[WorkerCitationCasesContextsItem]


class WorkerExtractionCasesHeldBeside(WireModel, frozen=True, extra="forbid"):
    encrypted: str
    legible_scan: Annotated[str, Field(alias="legibleScan")]
    legible_german_scan: Annotated[str, Field(alias="legibleGermanScan")]


type WorkerExtractionCasesPdfClass = Literal["A", "B", "C", "D", "E"]

type WorkerExtractionCasesExtractionMethod = Literal["pdf-text-layer", "table", "form", "ocr", "transcribed"]


class WorkerExtractionCasesRead(WireModel, frozen=True, extra="forbid"):
    why: str
    fixture: str
    language: str | None = None
    pdf_class: Annotated[WorkerExtractionCasesPdfClass, Field(alias="pdfClass")]
    method: WorkerExtractionCasesExtractionMethod
    pages_with_items: Annotated[int, Field(alias="pagesWithItems")]
    words: list[str]
    on_page: Annotated[dict[str, int] | None, Field(alias="onPage")] = None
    absent: list[str] | None = None
    rows: list[list[str]] | None = None
    unread_pages: Annotated[list[int] | None, Field(alias="unreadPages")] = None


type WorkerExtractionCasesExtractionDeclinedReason = Literal["no-text-layer", "encrypted", "corrupt", "too-large", "language-not-taken"]


class WorkerExtractionCasesFileDeclined(WireModel, frozen=True, extra="forbid"):
    why: str
    fixture: str
    language: str | None = None
    declined: WorkerExtractionCasesExtractionDeclinedReason


class WorkerExtractionCasesUtf8(WireModel, frozen=True, extra="forbid"):
    utf8: str


class WorkerExtractionCasesLength(WireModel, frozen=True, extra="forbid"):
    length: int


type WorkerExtractionCasesBytes = WorkerExtractionCasesUtf8 | WorkerExtractionCasesLength


class WorkerExtractionCasesBytesDeclined(WireModel, frozen=True, extra="forbid"):
    why: str
    bytes: WorkerExtractionCasesBytes
    declined: WorkerExtractionCasesExtractionDeclinedReason


type WorkerExtractionCasesCasesItem = WorkerExtractionCasesRead | WorkerExtractionCasesFileDeclined | WorkerExtractionCasesBytesDeclined


class WorkerExtractionCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    fixtures: str
    held_beside: Annotated[WorkerExtractionCasesHeldBeside, Field(alias="heldBeside")]
    largest_pdf_bytes: Annotated[int, Field(alias="largestPdfBytes")]
    largest_text_words: Annotated[int, Field(alias="largestTextWords")]
    largest_text_characters: Annotated[int, Field(alias="largestTextCharacters")]
    cases: list[WorkerExtractionCasesCasesItem]


type WorkerFailureClassCasesStatus = int | str


class WorkerFailureClassCasesVerdict(WireModel, frozen=True, extra="forbid"):
    found: int
    counted: int
    piece_chars: Annotated[int, Field(alias="pieceChars")]


class WorkerFailureClassCasesObject(WireModel, frozen=True, extra="forbid"):
    name: str | None = None
    stop_reason: Annotated[str | None, Field(alias="stopReason")] = None
    aborted: Literal[True] | None = None
    status: WorkerFailureClassCasesStatus | None = None
    salvage: list[str] | None = None
    verdict: WorkerFailureClassCasesVerdict | None = None


type WorkerFailureClassCasesFailure = WorkerFailureClassCasesObject | str

type WorkerFailureClassCasesFailureClass = Literal["transient", "deterministic", "withheld"]


class WorkerFailureClassCasesCasesItem(WireModel, frozen=True, extra="forbid"):
    why: str
    failure: WorkerFailureClassCasesFailure | None
    failure_class: Annotated[WorkerFailureClassCasesFailureClass | None, Field(alias="failureClass")]


class WorkerFailureClassCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[WorkerFailureClassCasesCasesItem]


type WorkerParserCasesMotivation = Literal["assessing", "commenting", "highlighting", "linking", "tagging"]


class WorkerParserCasesElements(WireModel, frozen=True, extra="forbid"):
    elements: list[JsonValue]
    stop_reason: Annotated[str, Field(alias="stopReason")]


class WorkerParserCasesText(WireModel, frozen=True, extra="forbid"):
    text: str
    stop_reason: Annotated[str, Field(alias="stopReason")]


type WorkerParserCasesReply = WorkerParserCasesElements | WorkerParserCasesText


class WorkerParserCasesFails(WireModel, frozen=True, extra="forbid"):
    fails: Literal[True]


type WorkerParserCasesCount = WorkerParserCasesElements | WorkerParserCasesText | WorkerParserCasesFails


class WorkerParserCasesPassage(WireModel, frozen=True, extra="forbid"):
    exact: str
    start: int
    end: int
    prefix: str | None = None
    suffix: str | None = None
    comment: str | None = None
    assessment: str | None = None
    category: str | None = None


class WorkerParserCasesMention(WireModel, frozen=True, extra="forbid"):
    exact: str
    entity_type: Annotated[str, Field(alias="entityType")]
    prefix: str | None = None
    suffix: str | None = None


type WorkerParserCasesItemsItem = WorkerParserCasesPassage | WorkerParserCasesMention


class WorkerParserCasesWorkerFailureClassCasesVerdict(WireModel, frozen=True, extra="forbid"):
    found: int
    counted: int
    piece_chars: Annotated[int, Field(alias="pieceChars")]


class WorkerParserCasesReadRead(WireModel, frozen=True, extra="forbid"):
    items: list[WorkerParserCasesItemsItem]
    dropped: int
    counted: list[int] | None = None
    unchecked: int | None = None
    under_reported: Annotated[list[WorkerParserCasesWorkerFailureClassCasesVerdict] | None, Field(alias="underReported")] = None


class WorkerParserCasesRead(WireModel, frozen=True, extra="forbid"):
    why: str
    motivation: WorkerParserCasesMotivation
    text: str
    category: str | None = None
    entity_type: Annotated[str | None, Field(alias="entityType")] = None
    reply: WorkerParserCasesReply
    count: WorkerParserCasesCount | None = None
    count_calls: Annotated[int | None, Field(alias="countCalls")] = None
    calls: int
    read: WorkerParserCasesReadRead


type WorkerParserCasesWorkerFailureClassCasesStatus = int | str


class WorkerParserCasesWorkerFailureClassCasesFailure(WireModel, frozen=True, extra="forbid"):
    name: str | None = None
    stop_reason: Annotated[str | None, Field(alias="stopReason")] = None
    aborted: Literal[True] | None = None
    status: WorkerParserCasesWorkerFailureClassCasesStatus | None = None
    salvage: list[str] | None = None
    verdict: WorkerParserCasesWorkerFailureClassCasesVerdict | None = None


class WorkerParserCasesRefused(WireModel, frozen=True, extra="forbid"):
    why: str
    motivation: WorkerParserCasesMotivation
    text: str
    category: str | None = None
    entity_type: Annotated[str | None, Field(alias="entityType")] = None
    reply: WorkerParserCasesReply
    count: WorkerParserCasesCount | None = None
    count_calls: Annotated[int | None, Field(alias="countCalls")] = None
    calls: int
    refused: WorkerParserCasesWorkerFailureClassCasesFailure


type WorkerParserCasesCasesItem = WorkerParserCasesRead | WorkerParserCasesRefused


class WorkerParserCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[WorkerParserCasesCasesItem]


class WorkerPromptCasesOptions(WireModel, frozen=True, extra="forbid"):
    num_predict: int
    num_ctx: int
    temperature: float


class WorkerPromptCasesOllama(WireModel, frozen=True, extra="forbid"):
    provider: Literal["ollama"]
    context_length: Annotated[int, Field(alias="contextLength")]
    options: WorkerPromptCasesOptions


class WorkerPromptCasesAnthropic(WireModel, frozen=True, extra="forbid"):
    provider: Literal["anthropic"]
    max_input_tokens: Annotated[int, Field(alias="maxInputTokens")]
    max_output_tokens: Annotated[int, Field(alias="maxOutputTokens")]
    max_tokens: Annotated[int, Field(alias="maxTokens")]
    stream: bool


type WorkerPromptCasesRequestsItem = Annotated[WorkerPromptCasesOllama | WorkerPromptCasesAnthropic, Field(discriminator="provider")]


class WorkerPromptCasesMark(WireModel, frozen=True, extra="forbid"):
    why: str
    name: str
    job: Literal["mark"]
    params: JsonValue
    schema_: Annotated[JsonValue | None, Field(alias="schema")] = None
    asks: str
    about: str | None = None
    piece: str
    prompt: str
    requests: list[WorkerPromptCasesRequestsItem]


class WorkerPromptCasesRepair(WireModel, frozen=True, extra="forbid"):
    error: str
    source: str


class WorkerPromptCasesYield(WireModel, frozen=True, extra="forbid"):
    why: str
    name: str
    job: Literal["yield"]
    params: JsonValue
    repair: WorkerPromptCasesRepair | None = None
    piece: str
    prompt: str
    requests: list[WorkerPromptCasesRequestsItem]


type WorkerPromptCasesCasesItem = Annotated[WorkerPromptCasesMark | WorkerPromptCasesYield, Field(discriminator="job")]


class WorkerPromptCasesTable(WireModel, frozen=True, extra="forbid"):
    comment: Annotated[str, Field(alias="$comment")]
    cases: list[WorkerPromptCasesCasesItem]


_SCHEMAS: Final[Mapping[str, str]] = MappingProxyType(
    {
        "https://xynolog.org/protocol/CaseTable.json": "specs/src/CaseTable.json",
        "https://xynolog.org/protocol/HttpStatus.json": "specs/src/HttpStatus.json",
        "https://xynolog.org/protocol/JsonSchema.json": "specs/src/JsonSchema.json",
        "https://xynolog.org/protocol/LeanAxioms.json": "specs/src/LeanAxioms.json",
        "https://xynolog.org/protocol/AnnotationsBuilderCases.json": "specs/src/annotations/AnnotationsBuilderCases.json",
        "https://xynolog.org/protocol/AnnotationsIdCases.json": "specs/src/annotations/AnnotationsIdCases.json",
        "https://xynolog.org/protocol/AnnotationsMediaFragmentCases.json": "specs/src/annotations/AnnotationsMediaFragmentCases.json",
        "https://xynolog.org/protocol/AnnotationsPdfFragmentCases.json": "specs/src/annotations/AnnotationsPdfFragmentCases.json",
        "https://xynolog.org/protocol/AnnotationsPdfLocateCases.json": "specs/src/annotations/AnnotationsPdfLocateCases.json",
        "https://xynolog.org/protocol/AnnotationsReaderCases.json": "specs/src/annotations/AnnotationsReaderCases.json",
        "https://xynolog.org/protocol/AnnotationsReconcileCases.json": "specs/src/annotations/AnnotationsReconcileCases.json",
        "https://xynolog.org/protocol/AnnotationsRegionCases.json": "specs/src/annotations/AnnotationsRegionCases.json",
        "https://xynolog.org/protocol/AnnotationsSvgSizeCases.json": "specs/src/annotations/AnnotationsSvgSizeCases.json",
        "https://xynolog.org/protocol/AnnotationsTextUnderCases.json": "specs/src/annotations/AnnotationsTextUnderCases.json",
        "https://xynolog.org/protocol/ArchivistAcceptCases.json": "specs/src/archivist/ArchivistAcceptCases.json",
        "https://xynolog.org/protocol/ArchivistAskCases.json": "specs/src/archivist/ArchivistAskCases.json",
        "https://xynolog.org/protocol/ArchivistConfig.json": "specs/src/archivist/ArchivistConfig.json",
        "https://xynolog.org/protocol/ArchivistConversationFileCases.json": "specs/src/archivist/ArchivistConversationFileCases.json",
        "https://xynolog.org/protocol/ArchivistDefaultEntityTypes.json": "specs/src/archivist/ArchivistDefaultEntityTypes.json",
        "https://xynolog.org/protocol/ArchivistDerived.json": "specs/src/archivist/ArchivistDerived.json",
        "https://xynolog.org/protocol/ArchivistEventRuleCases.json": "specs/src/archivist/ArchivistEventRuleCases.json",
        "https://xynolog.org/protocol/ArchivistEventsResponse.json": "specs/src/archivist/ArchivistEventsResponse.json",
        "https://xynolog.org/protocol/ArchivistExampleCases.json": "specs/src/archivist/ArchivistExampleCases.json",
        "https://xynolog.org/protocol/ArchivistHealth.json": "specs/src/archivist/ArchivistHealth.json",
        "https://xynolog.org/protocol/ArchivistLayout.json": "specs/src/archivist/ArchivistLayout.json",
        "https://xynolog.org/protocol/ArchivistLeanAskCases.json": "specs/src/archivist/ArchivistLeanAskCases.json",
        "https://xynolog.org/protocol/ArchivistLeanEventRuleCases.json": "specs/src/archivist/ArchivistLeanEventRuleCases.json",
        "https://xynolog.org/protocol/ArchivistMessages.json": "specs/src/archivist/ArchivistMessages.json",
        "https://xynolog.org/protocol/ArchivistShardCases.json": "specs/src/archivist/ArchivistShardCases.json",
        "https://xynolog.org/protocol/ArchivistStream.json": "specs/src/archivist/ArchivistStream.json",
        "https://xynolog.org/protocol/ArchivistStreamName.json": "specs/src/archivist/ArchivistStreamName.json",
        "https://xynolog.org/protocol/ArchivistStreamsResponse.json": "specs/src/archivist/ArchivistStreamsResponse.json",
        "https://xynolog.org/protocol/DerivedFile.json": "specs/src/archivist/DerivedFile.json",
        "https://xynolog.org/protocol/KnowledgeBaseFile.json": "specs/src/archivist/KnowledgeBaseFile.json",
        "https://xynolog.org/protocol/PathHole.json": "specs/src/archivist/PathHole.json",
        "https://xynolog.org/protocol/BusAnswerCases.json": "specs/src/bus/BusAnswerCases.json",
        "https://xynolog.org/protocol/BusEventIdCases.json": "specs/src/bus/BusEventIdCases.json",
        "https://xynolog.org/protocol/BusFrameCases.json": "specs/src/bus/BusFrameCases.json",
        "https://xynolog.org/protocol/BusLogCases.json": "specs/src/bus/BusLogCases.json",
        "https://xynolog.org/protocol/BusRegistry.json": "specs/src/bus/BusRegistry.json",
        "https://xynolog.org/protocol/BusReplyBounds.json": "specs/src/bus/BusReplyBounds.json",
        "https://xynolog.org/protocol/ClientClockCases.json": "specs/src/client/ClientClockCases.json",
        "https://xynolog.org/protocol/ClientConnectionStates.json": "specs/src/client/ClientConnectionStates.json",
        "https://xynolog.org/protocol/ClientFaultWords.json": "specs/src/client/ClientFaultWords.json",
        "https://xynolog.org/protocol/ClientOptionDefaults.json": "specs/src/client/ClientOptionDefaults.json",
        "https://xynolog.org/protocol/ClientRefresh.json": "specs/src/client/ClientRefresh.json",
        "https://xynolog.org/protocol/ClientRegistry.json": "specs/src/client/ClientRegistry.json",
        "https://xynolog.org/protocol/ClientShapeCases.json": "specs/src/client/ClientShapeCases.json",
        "https://xynolog.org/protocol/ClientStateUnits.json": "specs/src/client/ClientStateUnits.json",
        "https://xynolog.org/protocol/ClientSurface.json": "specs/src/client/ClientSurface.json",
        "https://xynolog.org/protocol/ClientTesting.json": "specs/src/client/ClientTesting.json",
        "https://xynolog.org/protocol/ClientTiming.json": "specs/src/client/ClientTiming.json",
        "https://xynolog.org/protocol/Expected.json": "specs/src/client/Expected.json",
        "https://xynolog.org/protocol/KbReadKind.json": "specs/src/client/KbReadKind.json",
        "https://xynolog.org/protocol/RetryBudget.json": "specs/src/client/RetryBudget.json",
        "https://xynolog.org/protocol/TabVerdict.json": "specs/src/client/TabVerdict.json",
        "https://xynolog.org/protocol/AccessToken.json": "specs/src/client/types/AccessToken.json",
        "https://xynolog.org/protocol/AnchorMethod.json": "specs/src/client/types/AnchorMethod.json",
        "https://xynolog.org/protocol/BeginAuthorizationOptions.json": "specs/src/client/types/BeginAuthorizationOptions.json",
        "https://xynolog.org/protocol/ByteSource.json": "specs/src/client/types/ByteSource.json",
        "https://xynolog.org/protocol/ByteStream.json": "specs/src/client/types/ByteStream.json",
        "https://xynolog.org/protocol/CacheState.json": "specs/src/client/types/CacheState.json",
        "https://xynolog.org/protocol/CacheStatus.json": "specs/src/client/types/CacheStatus.json",
        "https://xynolog.org/protocol/ChannelName.json": "specs/src/client/types/ChannelName.json",
        "https://xynolog.org/protocol/ClaimOptions.json": "specs/src/client/types/ClaimOptions.json",
        "https://xynolog.org/protocol/ClaimRefusal.json": "specs/src/client/types/ClaimRefusal.json",
        "https://xynolog.org/protocol/ConnectionState.json": "specs/src/client/types/ConnectionState.json",
        "https://xynolog.org/protocol/CreateFromTokenOptions.json": "specs/src/client/types/CreateFromTokenOptions.json",
        "https://xynolog.org/protocol/DelegationFailureCode.json": "specs/src/client/types/DelegationFailureCode.json",
        "https://xynolog.org/protocol/Delivered.json": "specs/src/client/types/Delivered.json",
        "https://xynolog.org/protocol/DeviceCode.json": "specs/src/client/types/DeviceCode.json",
        "https://xynolog.org/protocol/EngineWithLimits.json": "specs/src/client/types/EngineWithLimits.json",
        "https://xynolog.org/protocol/EnginesWithLimits.json": "specs/src/client/types/EnginesWithLimits.json",
        "https://xynolog.org/protocol/Envelope.json": "specs/src/client/types/Envelope.json",
        "https://xynolog.org/protocol/Fault.json": "specs/src/client/types/Fault.json",
        "https://xynolog.org/protocol/FrameRefusal.json": "specs/src/client/types/FrameRefusal.json",
        "https://xynolog.org/protocol/FrameRefusalReason.json": "specs/src/client/types/FrameRefusalReason.json",
        "https://xynolog.org/protocol/GatherResourceOptions.json": "specs/src/client/types/GatherResourceOptions.json",
        "https://xynolog.org/protocol/HeldJobRecord.json": "specs/src/client/types/HeldJobRecord.json",
        "https://xynolog.org/protocol/HeldJobStall.json": "specs/src/client/types/HeldJobStall.json",
        "https://xynolog.org/protocol/IssuedTokens.json": "specs/src/client/types/IssuedTokens.json",
        "https://xynolog.org/protocol/JobCheckpoint.json": "specs/src/client/types/JobCheckpoint.json",
        "https://xynolog.org/protocol/JobFailure.json": "specs/src/client/types/JobFailure.json",
        "https://xynolog.org/protocol/JobReached.json": "specs/src/client/types/JobReached.json",
        "https://xynolog.org/protocol/JobsState.json": "specs/src/client/types/JobsState.json",
        "https://xynolog.org/protocol/KbIdentityConflict.json": "specs/src/client/types/KbIdentityConflict.json",
        "https://xynolog.org/protocol/MarkAnnotationRequest.json": "specs/src/client/types/MarkAnnotationRequest.json",
        "https://xynolog.org/protocol/MatchQuality.json": "specs/src/client/types/MatchQuality.json",
        "https://xynolog.org/protocol/MatchSearchOptions.json": "specs/src/client/types/MatchSearchOptions.json",
        "https://xynolog.org/protocol/MediaUrl.json": "specs/src/client/types/MediaUrl.json",
        "https://xynolog.org/protocol/OperationName.json": "specs/src/client/types/OperationName.json",
        "https://xynolog.org/protocol/PdfCoordinate.json": "specs/src/client/types/PdfCoordinate.json",
        "https://xynolog.org/protocol/PendingAnnotation.json": "specs/src/client/types/PendingAnnotation.json",
        "https://xynolog.org/protocol/PermissionDenied.json": "specs/src/client/types/PermissionDenied.json",
        "https://xynolog.org/protocol/PutAnchoredTextRequest.json": "specs/src/client/types/PutAnchoredTextRequest.json",
        "https://xynolog.org/protocol/PutBinaryRequest.json": "specs/src/client/types/PutBinaryRequest.json",
        "https://xynolog.org/protocol/PutGivenTextRequest.json": "specs/src/client/types/PutGivenTextRequest.json",
        "https://xynolog.org/protocol/PutMessageRequest.json": "specs/src/client/types/PutMessageRequest.json",
        "https://xynolog.org/protocol/PutRepresentationRequest.json": "specs/src/client/types/PutRepresentationRequest.json",
        "https://xynolog.org/protocol/QuotedText.json": "specs/src/client/types/QuotedText.json",
        "https://xynolog.org/protocol/ReconciledSpan.json": "specs/src/client/types/ReconciledSpan.json",
        "https://xynolog.org/protocol/ReferencedByFilters.json": "specs/src/client/types/ReferencedByFilters.json",
        "https://xynolog.org/protocol/RequestFailureCode.json": "specs/src/client/types/RequestFailureCode.json",
        "https://xynolog.org/protocol/ResourceRepresentation.json": "specs/src/client/types/ResourceRepresentation.json",
        "https://xynolog.org/protocol/ResourceRepresentationStream.json": "specs/src/client/types/ResourceRepresentationStream.json",
        "https://xynolog.org/protocol/ResourceSearchFilters.json": "specs/src/client/types/ResourceSearchFilters.json",
        "https://xynolog.org/protocol/ScopedChannelName.json": "specs/src/client/types/ScopedChannelName.json",
        "https://xynolog.org/protocol/SearchState.json": "specs/src/client/types/SearchState.json",
        "https://xynolog.org/protocol/SessionEnded.json": "specs/src/client/types/SessionEnded.json",
        "https://xynolog.org/protocol/TextSpan.json": "specs/src/client/types/TextSpan.json",
        "https://xynolog.org/protocol/TraceCarrier.json": "specs/src/client/types/TraceCarrier.json",
        "https://xynolog.org/protocol/UnscopedChannelName.json": "specs/src/client/types/UnscopedChannelName.json",
        "https://xynolog.org/protocol/UploadProgress.json": "specs/src/client/types/UploadProgress.json",
        "https://xynolog.org/protocol/WorkerVitals.json": "specs/src/client/types/WorkerVitals.json",
        "https://xynolog.org/protocol/AddRepresentationResponse.json": "specs/src/components/schemas/AddRepresentationResponse.json",
        "https://xynolog.org/protocol/AddedRepresentationRole.json": "specs/src/components/schemas/AddedRepresentationRole.json",
        "https://xynolog.org/protocol/Agent.json": "specs/src/components/schemas/Agent.json",
        "https://xynolog.org/protocol/AgentPerson.json": "specs/src/components/schemas/AgentPerson.json",
        "https://xynolog.org/protocol/AgentSoftware.json": "specs/src/components/schemas/AgentSoftware.json",
        "https://xynolog.org/protocol/AnchorRect.json": "specs/src/components/schemas/AnchorRect.json",
        "https://xynolog.org/protocol/AnchoredText.json": "specs/src/components/schemas/AnchoredText.json",
        "https://xynolog.org/protocol/AnchoredTextAbsent.json": "specs/src/components/schemas/AnchoredTextAbsent.json",
        "https://xynolog.org/protocol/AnchoredTextAnswer.json": "specs/src/components/schemas/AnchoredTextAnswer.json",
        "https://xynolog.org/protocol/AnchoredTextFields.json": "specs/src/components/schemas/AnchoredTextFields.json",
        "https://xynolog.org/protocol/AnchoredTextJobDone.json": "specs/src/components/schemas/AnchoredTextJobDone.json",
        "https://xynolog.org/protocol/AnchoredTextJobParams.json": "specs/src/components/schemas/AnchoredTextJobParams.json",
        "https://xynolog.org/protocol/AnchoredTextMade.json": "specs/src/components/schemas/AnchoredTextMade.json",
        "https://xynolog.org/protocol/AnchoredTextUpload.json": "specs/src/components/schemas/AnchoredTextUpload.json",
        "https://xynolog.org/protocol/Annotation.json": "specs/src/components/schemas/Annotation.json",
        "https://xynolog.org/protocol/AnnotationAddedPayload.json": "specs/src/components/schemas/AnnotationAddedPayload.json",
        "https://xynolog.org/protocol/AnnotationBodies.json": "specs/src/components/schemas/AnnotationBodies.json",
        "https://xynolog.org/protocol/AnnotationBody.json": "specs/src/components/schemas/AnnotationBody.json",
        "https://xynolog.org/protocol/AnnotationBodyUpdatedPayload.json": "specs/src/components/schemas/AnnotationBodyUpdatedPayload.json",
        "https://xynolog.org/protocol/AnnotationId.json": "specs/src/components/schemas/AnnotationId.json",
        "https://xynolog.org/protocol/AnnotationReference.json": "specs/src/components/schemas/AnnotationReference.json",
        "https://xynolog.org/protocol/AnnotationRemovedPayload.json": "specs/src/components/schemas/AnnotationRemovedPayload.json",
        "https://xynolog.org/protocol/AnnotationSelector.json": "specs/src/components/schemas/AnnotationSelector.json",
        "https://xynolog.org/protocol/AnnotationTarget.json": "specs/src/components/schemas/AnnotationTarget.json",
        "https://xynolog.org/protocol/AnnotationsMade.json": "specs/src/components/schemas/AnnotationsMade.json",
        "https://xynolog.org/protocol/ArchivistEngines.json": "specs/src/components/schemas/ArchivistEngines.json",
        "https://xynolog.org/protocol/AssessingJobParams.json": "specs/src/components/schemas/AssessingJobParams.json",
        "https://xynolog.org/protocol/AssignedJobAppend.json": "specs/src/components/schemas/AssignedJobAppend.json",
        "https://xynolog.org/protocol/AttributedEvent.json": "specs/src/components/schemas/AttributedEvent.json",
        "https://xynolog.org/protocol/BeckonFocusEvent.json": "specs/src/components/schemas/BeckonFocusEvent.json",
        "https://xynolog.org/protocol/BeckonHoverEvent.json": "specs/src/components/schemas/BeckonHoverEvent.json",
        "https://xynolog.org/protocol/BeckonSparkleEvent.json": "specs/src/components/schemas/BeckonSparkleEvent.json",
        "https://xynolog.org/protocol/Binary.json": "specs/src/components/schemas/Binary.json",
        "https://xynolog.org/protocol/BindBodyOperation.json": "specs/src/components/schemas/BindBodyOperation.json",
        "https://xynolog.org/protocol/BindBodyUpdated.json": "specs/src/components/schemas/BindBodyUpdated.json",
        "https://xynolog.org/protocol/BindInitiateCommand.json": "specs/src/components/schemas/BindInitiateCommand.json",
        "https://xynolog.org/protocol/BindUpdateBodyCommand.json": "specs/src/components/schemas/BindUpdateBodyCommand.json",
        "https://xynolog.org/protocol/BodyOperation.json": "specs/src/components/schemas/BodyOperation.json",
        "https://xynolog.org/protocol/BodyOperationAdd.json": "specs/src/components/schemas/BodyOperationAdd.json",
        "https://xynolog.org/protocol/BodyOperationRemove.json": "specs/src/components/schemas/BodyOperationRemove.json",
        "https://xynolog.org/protocol/BodyOperationReplace.json": "specs/src/components/schemas/BodyOperationReplace.json",
        "https://xynolog.org/protocol/BodyPurpose.json": "specs/src/components/schemas/BodyPurpose.json",
        "https://xynolog.org/protocol/BrowseAnnotationHistoryRequest.json": "specs/src/components/schemas/BrowseAnnotationHistoryRequest.json",
        "https://xynolog.org/protocol/BrowseAnnotationHistoryResult.json": "specs/src/components/schemas/BrowseAnnotationHistoryResult.json",
        "https://xynolog.org/protocol/BrowseAnnotationRequest.json": "specs/src/components/schemas/BrowseAnnotationRequest.json",
        "https://xynolog.org/protocol/BrowseAnnotationResult.json": "specs/src/components/schemas/BrowseAnnotationResult.json",
        "https://xynolog.org/protocol/BrowseClickEvent.json": "specs/src/components/schemas/BrowseClickEvent.json",
        "https://xynolog.org/protocol/BrowseConversationsRequest.json": "specs/src/components/schemas/BrowseConversationsRequest.json",
        "https://xynolog.org/protocol/BrowseConversationsResult.json": "specs/src/components/schemas/BrowseConversationsResult.json",
        "https://xynolog.org/protocol/BrowseDirectoryFailed.json": "specs/src/components/schemas/BrowseDirectoryFailed.json",
        "https://xynolog.org/protocol/BrowseDirectoryRequest.json": "specs/src/components/schemas/BrowseDirectoryRequest.json",
        "https://xynolog.org/protocol/BrowseDirectoryResult.json": "specs/src/components/schemas/BrowseDirectoryResult.json",
        "https://xynolog.org/protocol/BrowseDirectoryResultResponse.json": "specs/src/components/schemas/BrowseDirectoryResultResponse.json",
        "https://xynolog.org/protocol/BrowseEnginesRequest.json": "specs/src/components/schemas/BrowseEnginesRequest.json",
        "https://xynolog.org/protocol/BrowseEnginesResult.json": "specs/src/components/schemas/BrowseEnginesResult.json",
        "https://xynolog.org/protocol/BrowseEntityTypeClickedEvent.json": "specs/src/components/schemas/BrowseEntityTypeClickedEvent.json",
        "https://xynolog.org/protocol/BrowseEntityTypesRequest.json": "specs/src/components/schemas/BrowseEntityTypesRequest.json",
        "https://xynolog.org/protocol/BrowseEntityTypesResult.json": "specs/src/components/schemas/BrowseEntityTypesResult.json",
        "https://xynolog.org/protocol/BrowseEventsRequest.json": "specs/src/components/schemas/BrowseEventsRequest.json",
        "https://xynolog.org/protocol/BrowseEventsResult.json": "specs/src/components/schemas/BrowseEventsResult.json",
        "https://xynolog.org/protocol/BrowseExternalNavigateEvent.json": "specs/src/components/schemas/BrowseExternalNavigateEvent.json",
        "https://xynolog.org/protocol/BrowseKbRequest.json": "specs/src/components/schemas/BrowseKbRequest.json",
        "https://xynolog.org/protocol/BrowseKbResult.json": "specs/src/components/schemas/BrowseKbResult.json",
        "https://xynolog.org/protocol/BrowseLinkClickedEvent.json": "specs/src/components/schemas/BrowseLinkClickedEvent.json",
        "https://xynolog.org/protocol/BrowsePanelOpenEvent.json": "specs/src/components/schemas/BrowsePanelOpenEvent.json",
        "https://xynolog.org/protocol/BrowsePanelToggleEvent.json": "specs/src/components/schemas/BrowsePanelToggleEvent.json",
        "https://xynolog.org/protocol/BrowseProfilesRequest.json": "specs/src/components/schemas/BrowseProfilesRequest.json",
        "https://xynolog.org/protocol/BrowseProfilesResult.json": "specs/src/components/schemas/BrowseProfilesResult.json",
        "https://xynolog.org/protocol/BrowseResourceCloseEvent.json": "specs/src/components/schemas/BrowseResourceCloseEvent.json",
        "https://xynolog.org/protocol/BrowseResourceOpenEvent.json": "specs/src/components/schemas/BrowseResourceOpenEvent.json",
        "https://xynolog.org/protocol/BrowseResourceReorderEvent.json": "specs/src/components/schemas/BrowseResourceReorderEvent.json",
        "https://xynolog.org/protocol/BrowseResourceRequest.json": "specs/src/components/schemas/BrowseResourceRequest.json",
        "https://xynolog.org/protocol/BrowseResourceResult.json": "specs/src/components/schemas/BrowseResourceResult.json",
        "https://xynolog.org/protocol/BrowseResourceViewedEvent.json": "specs/src/components/schemas/BrowseResourceViewedEvent.json",
        "https://xynolog.org/protocol/BrowseResourcesRequest.json": "specs/src/components/schemas/BrowseResourcesRequest.json",
        "https://xynolog.org/protocol/BrowseResourcesResult.json": "specs/src/components/schemas/BrowseResourcesResult.json",
        "https://xynolog.org/protocol/BrowseRouterPushEvent.json": "specs/src/components/schemas/BrowseRouterPushEvent.json",
        "https://xynolog.org/protocol/BrowseTagSchemasRequest.json": "specs/src/components/schemas/BrowseTagSchemasRequest.json",
        "https://xynolog.org/protocol/BrowseTagSchemasResult.json": "specs/src/components/schemas/BrowseTagSchemasResult.json",
        "https://xynolog.org/protocol/BusEmitAccepted.json": "specs/src/components/schemas/BusEmitAccepted.json",
        "https://xynolog.org/protocol/BusEmitRequest.json": "specs/src/components/schemas/BusEmitRequest.json",
        "https://xynolog.org/protocol/BusEventMessage.json": "specs/src/components/schemas/BusEventMessage.json",
        "https://xynolog.org/protocol/BusFrame.json": "specs/src/components/schemas/BusFrame.json",
        "https://xynolog.org/protocol/BusPingMessage.json": "specs/src/components/schemas/BusPingMessage.json",
        "https://xynolog.org/protocol/BusResumeGap.json": "specs/src/components/schemas/BusResumeGap.json",
        "https://xynolog.org/protocol/BusStreamMessage.json": "specs/src/components/schemas/BusStreamMessage.json",
        "https://xynolog.org/protocol/BusSubscribeRequest.json": "specs/src/components/schemas/BusSubscribeRequest.json",
        "https://xynolog.org/protocol/CallId.json": "specs/src/components/schemas/CallId.json",
        "https://xynolog.org/protocol/CancelAcceptedJobAppend.json": "specs/src/components/schemas/CancelAcceptedJobAppend.json",
        "https://xynolog.org/protocol/CancelledJobAppend.json": "specs/src/components/schemas/CancelledJobAppend.json",
        "https://xynolog.org/protocol/CloneResourceWithTokenResponse.json": "specs/src/components/schemas/CloneResourceWithTokenResponse.json",
        "https://xynolog.org/protocol/CommandError.json": "specs/src/components/schemas/CommandError.json",
        "https://xynolog.org/protocol/CommentingJobParams.json": "specs/src/components/schemas/CommentingJobParams.json",
        "https://xynolog.org/protocol/CompletedJobAppend.json": "specs/src/components/schemas/CompletedJobAppend.json",
        "https://xynolog.org/protocol/CompletedJobSettleCommand.json": "specs/src/components/schemas/CompletedJobSettleCommand.json",
        "https://xynolog.org/protocol/ContentFormat.json": "specs/src/components/schemas/ContentFormat.json",
        "https://xynolog.org/protocol/ContextualSummaryResponse.json": "specs/src/components/schemas/ContextualSummaryResponse.json",
        "https://xynolog.org/protocol/Conversation.json": "specs/src/components/schemas/Conversation.json",
        "https://xynolog.org/protocol/ConversationCallToolsCommand.json": "specs/src/components/schemas/ConversationCallToolsCommand.json",
        "https://xynolog.org/protocol/ConversationEndRunCommand.json": "specs/src/components/schemas/ConversationEndRunCommand.json",
        "https://xynolog.org/protocol/ConversationId.json": "specs/src/components/schemas/ConversationId.json",
        "https://xynolog.org/protocol/ConversationNamedPayload.json": "specs/src/components/schemas/ConversationNamedPayload.json",
        "https://xynolog.org/protocol/ConversationReference.json": "specs/src/components/schemas/ConversationReference.json",
        "https://xynolog.org/protocol/ConversationReturnToolCommand.json": "specs/src/components/schemas/ConversationReturnToolCommand.json",
        "https://xynolog.org/protocol/ConversationRun.json": "specs/src/components/schemas/ConversationRun.json",
        "https://xynolog.org/protocol/ConversationRunDetail.json": "specs/src/components/schemas/ConversationRunDetail.json",
        "https://xynolog.org/protocol/ConversationRunState.json": "specs/src/components/schemas/ConversationRunState.json",
        "https://xynolog.org/protocol/ConversationStartRunCommand.json": "specs/src/components/schemas/ConversationStartRunCommand.json",
        "https://xynolog.org/protocol/ConversationSummary.json": "specs/src/components/schemas/ConversationSummary.json",
        "https://xynolog.org/protocol/ConversationTurn.json": "specs/src/components/schemas/ConversationTurn.json",
        "https://xynolog.org/protocol/CreateAnnotationRequest.json": "specs/src/components/schemas/CreateAnnotationRequest.json",
        "https://xynolog.org/protocol/CreateResourceResponse.json": "specs/src/components/schemas/CreateResourceResponse.json",
        "https://xynolog.org/protocol/CursorsPath.json": "specs/src/components/schemas/CursorsPath.json",
        "https://xynolog.org/protocol/DerivedTextMediaType.json": "specs/src/components/schemas/DerivedTextMediaType.json",
        "https://xynolog.org/protocol/DirEntry.json": "specs/src/components/schemas/DirEntry.json",
        "https://xynolog.org/protocol/DirectoryEntry.json": "specs/src/components/schemas/DirectoryEntry.json",
        "https://xynolog.org/protocol/Engine.json": "specs/src/components/schemas/Engine.json",
        "https://xynolog.org/protocol/EngineEntry.json": "specs/src/components/schemas/EngineEntry.json",
        "https://xynolog.org/protocol/EngineLimits.json": "specs/src/components/schemas/EngineLimits.json",
        "https://xynolog.org/protocol/EnrichedResourceEvent.json": "specs/src/components/schemas/EnrichedResourceEvent.json",
        "https://xynolog.org/protocol/EntityTagChangedPayload.json": "specs/src/components/schemas/EntityTagChangedPayload.json",
        "https://xynolog.org/protocol/EntityTypeAddedPayload.json": "specs/src/components/schemas/EntityTypeAddedPayload.json",
        "https://xynolog.org/protocol/EntityTypesProjection.json": "specs/src/components/schemas/EntityTypesProjection.json",
        "https://xynolog.org/protocol/EphemeralEventId.json": "specs/src/components/schemas/EphemeralEventId.json",
        "https://xynolog.org/protocol/ErrorResponse.json": "specs/src/components/schemas/ErrorResponse.json",
        "https://xynolog.org/protocol/EventMetadata.json": "specs/src/components/schemas/EventMetadata.json",
        "https://xynolog.org/protocol/ExtractedText.json": "specs/src/components/schemas/ExtractedText.json",
        "https://xynolog.org/protocol/ExtractionDeclined.json": "specs/src/components/schemas/ExtractionDeclined.json",
        "https://xynolog.org/protocol/ExtractionDeclinedReason.json": "specs/src/components/schemas/ExtractionDeclinedReason.json",
        "https://xynolog.org/protocol/ExtractionMethod.json": "specs/src/components/schemas/ExtractionMethod.json",
        "https://xynolog.org/protocol/ExtractionOutcome.json": "specs/src/components/schemas/ExtractionOutcome.json",
        "https://xynolog.org/protocol/FailedJobAppend.json": "specs/src/components/schemas/FailedJobAppend.json",
        "https://xynolog.org/protocol/FailedJobSettleCommand.json": "specs/src/components/schemas/FailedJobSettleCommand.json",
        "https://xynolog.org/protocol/FailureClass.json": "specs/src/components/schemas/FailureClass.json",
        "https://xynolog.org/protocol/FileEntry.json": "specs/src/components/schemas/FileEntry.json",
        "https://xynolog.org/protocol/FragmentSelector.json": "specs/src/components/schemas/FragmentSelector.json",
        "https://xynolog.org/protocol/FrameAddEntityTypeCommand.json": "specs/src/components/schemas/FrameAddEntityTypeCommand.json",
        "https://xynolog.org/protocol/FrameAddOk.json": "specs/src/components/schemas/FrameAddOk.json",
        "https://xynolog.org/protocol/FrameAddOkResponse.json": "specs/src/components/schemas/FrameAddOkResponse.json",
        "https://xynolog.org/protocol/FrameAddTagSchemaCommand.json": "specs/src/components/schemas/FrameAddTagSchemaCommand.json",
        "https://xynolog.org/protocol/GatherAnnotationComplete.json": "specs/src/components/schemas/GatherAnnotationComplete.json",
        "https://xynolog.org/protocol/GatherAnnotationOptions.json": "specs/src/components/schemas/GatherAnnotationOptions.json",
        "https://xynolog.org/protocol/GatherAnnotationRequest.json": "specs/src/components/schemas/GatherAnnotationRequest.json",
        "https://xynolog.org/protocol/GatherFailed.json": "specs/src/components/schemas/GatherFailed.json",
        "https://xynolog.org/protocol/GatherReferencedByRequest.json": "specs/src/components/schemas/GatherReferencedByRequest.json",
        "https://xynolog.org/protocol/GatherReferencedByResult.json": "specs/src/components/schemas/GatherReferencedByResult.json",
        "https://xynolog.org/protocol/GatherResourceComplete.json": "specs/src/components/schemas/GatherResourceComplete.json",
        "https://xynolog.org/protocol/GatherResourceFailed.json": "specs/src/components/schemas/GatherResourceFailed.json",
        "https://xynolog.org/protocol/GatherResourceRequest.json": "specs/src/components/schemas/GatherResourceRequest.json",
        "https://xynolog.org/protocol/GatherResourceRequestOptions.json": "specs/src/components/schemas/GatherResourceRequestOptions.json",
        "https://xynolog.org/protocol/GatherSummaryRequest.json": "specs/src/components/schemas/GatherSummaryRequest.json",
        "https://xynolog.org/protocol/GatheredContext.json": "specs/src/components/schemas/GatheredContext.json",
        "https://xynolog.org/protocol/GenerationJobParams.json": "specs/src/components/schemas/GenerationJobParams.json",
        "https://xynolog.org/protocol/GenerationJobRequest.json": "specs/src/components/schemas/GenerationJobRequest.json",
        "https://xynolog.org/protocol/GetAnnotationHistoryResponse.json": "specs/src/components/schemas/GetAnnotationHistoryResponse.json",
        "https://xynolog.org/protocol/GetAnnotationResponse.json": "specs/src/components/schemas/GetAnnotationResponse.json",
        "https://xynolog.org/protocol/GetAnnotationsResponse.json": "specs/src/components/schemas/GetAnnotationsResponse.json",
        "https://xynolog.org/protocol/GetEntityTypesResponse.json": "specs/src/components/schemas/GetEntityTypesResponse.json",
        "https://xynolog.org/protocol/GetEventsResponse.json": "specs/src/components/schemas/GetEventsResponse.json",
        "https://xynolog.org/protocol/GetReferencedByResponse.json": "specs/src/components/schemas/GetReferencedByResponse.json",
        "https://xynolog.org/protocol/GetResourceByTokenResponse.json": "specs/src/components/schemas/GetResourceByTokenResponse.json",
        "https://xynolog.org/protocol/GetResourceResponse.json": "specs/src/components/schemas/GetResourceResponse.json",
        "https://xynolog.org/protocol/GetTagSchemasResponse.json": "specs/src/components/schemas/GetTagSchemasResponse.json",
        "https://xynolog.org/protocol/GivenTextKind.json": "specs/src/components/schemas/GivenTextKind.json",
        "https://xynolog.org/protocol/GivenTextUpload.json": "specs/src/components/schemas/GivenTextUpload.json",
        "https://xynolog.org/protocol/GraphAnnotationNode.json": "specs/src/components/schemas/GraphAnnotationNode.json",
        "https://xynolog.org/protocol/GraphCiter.json": "specs/src/components/schemas/GraphCiter.json",
        "https://xynolog.org/protocol/GraphConnection.json": "specs/src/components/schemas/GraphConnection.json",
        "https://xynolog.org/protocol/GraphResourceNode.json": "specs/src/components/schemas/GraphResourceNode.json",
        "https://xynolog.org/protocol/HealthResponse.json": "specs/src/components/schemas/HealthResponse.json",
        "https://xynolog.org/protocol/HighlightingJobParams.json": "specs/src/components/schemas/HighlightingJobParams.json",
        "https://xynolog.org/protocol/HttpEndpoint.json": "specs/src/components/schemas/HttpEndpoint.json",
        "https://xynolog.org/protocol/IncomingReference.json": "specs/src/components/schemas/IncomingReference.json",
        "https://xynolog.org/protocol/InferenceLimits.json": "specs/src/components/schemas/InferenceLimits.json",
        "https://xynolog.org/protocol/InferenceLimitsRequest.json": "specs/src/components/schemas/InferenceLimitsRequest.json",
        "https://xynolog.org/protocol/InferenceLimitsResult.json": "specs/src/components/schemas/InferenceLimitsResult.json",
        "https://xynolog.org/protocol/InferenceProvider.json": "specs/src/components/schemas/InferenceProvider.json",
        "https://xynolog.org/protocol/Instrument.json": "specs/src/components/schemas/Instrument.json",
        "https://xynolog.org/protocol/Job.json": "specs/src/components/schemas/Job.json",
        "https://xynolog.org/protocol/JobAnnouncement.json": "specs/src/components/schemas/JobAnnouncement.json",
        "https://xynolog.org/protocol/JobAppendCommand.json": "specs/src/components/schemas/JobAppendCommand.json",
        "https://xynolog.org/protocol/JobAppendEvent.json": "specs/src/components/schemas/JobAppendEvent.json",
        "https://xynolog.org/protocol/JobAppendOk.json": "specs/src/components/schemas/JobAppendOk.json",
        "https://xynolog.org/protocol/JobAppendOkResponse.json": "specs/src/components/schemas/JobAppendOkResponse.json",
        "https://xynolog.org/protocol/JobAskCommand.json": "specs/src/components/schemas/JobAskCommand.json",
        "https://xynolog.org/protocol/JobAssignedPayload.json": "specs/src/components/schemas/JobAssignedPayload.json",
        "https://xynolog.org/protocol/JobAttempt.json": "specs/src/components/schemas/JobAttempt.json",
        "https://xynolog.org/protocol/JobCancelAcceptedPayload.json": "specs/src/components/schemas/JobCancelAcceptedPayload.json",
        "https://xynolog.org/protocol/JobCancelRequest.json": "specs/src/components/schemas/JobCancelRequest.json",
        "https://xynolog.org/protocol/JobCancelResult.json": "specs/src/components/schemas/JobCancelResult.json",
        "https://xynolog.org/protocol/JobCancelled.json": "specs/src/components/schemas/JobCancelled.json",
        "https://xynolog.org/protocol/JobCancelledPayload.json": "specs/src/components/schemas/JobCancelledPayload.json",
        "https://xynolog.org/protocol/JobCheckpointCommand.json": "specs/src/components/schemas/JobCheckpointCommand.json",
        "https://xynolog.org/protocol/JobClaimCommand.json": "specs/src/components/schemas/JobClaimCommand.json",
        "https://xynolog.org/protocol/JobClaimReply.json": "specs/src/components/schemas/JobClaimReply.json",
        "https://xynolog.org/protocol/JobClaimedResult.json": "specs/src/components/schemas/JobClaimedResult.json",
        "https://xynolog.org/protocol/JobComplete.json": "specs/src/components/schemas/JobComplete.json",
        "https://xynolog.org/protocol/JobCompletedPayload.json": "specs/src/components/schemas/JobCompletedPayload.json",
        "https://xynolog.org/protocol/JobCreateCommand.json": "specs/src/components/schemas/JobCreateCommand.json",
        "https://xynolog.org/protocol/JobCreatedResult.json": "specs/src/components/schemas/JobCreatedResult.json",
        "https://xynolog.org/protocol/JobDeclined.json": "specs/src/components/schemas/JobDeclined.json",
        "https://xynolog.org/protocol/JobDescription.json": "specs/src/components/schemas/JobDescription.json",
        "https://xynolog.org/protocol/JobError.json": "specs/src/components/schemas/JobError.json",
        "https://xynolog.org/protocol/JobFailed.json": "specs/src/components/schemas/JobFailed.json",
        "https://xynolog.org/protocol/JobFailedPayload.json": "specs/src/components/schemas/JobFailedPayload.json",
        "https://xynolog.org/protocol/JobFilter.json": "specs/src/components/schemas/JobFilter.json",
        "https://xynolog.org/protocol/JobHeld.json": "specs/src/components/schemas/JobHeld.json",
        "https://xynolog.org/protocol/JobId.json": "specs/src/components/schemas/JobId.json",
        "https://xynolog.org/protocol/JobLastAttempt.json": "specs/src/components/schemas/JobLastAttempt.json",
        "https://xynolog.org/protocol/JobListRequest.json": "specs/src/components/schemas/JobListRequest.json",
        "https://xynolog.org/protocol/JobListResponse.json": "specs/src/components/schemas/JobListResponse.json",
        "https://xynolog.org/protocol/JobListResult.json": "specs/src/components/schemas/JobListResult.json",
        "https://xynolog.org/protocol/JobMade.json": "specs/src/components/schemas/JobMade.json",
        "https://xynolog.org/protocol/JobMetadata.json": "specs/src/components/schemas/JobMetadata.json",
        "https://xynolog.org/protocol/JobParams.json": "specs/src/components/schemas/JobParams.json",
        "https://xynolog.org/protocol/JobPending.json": "specs/src/components/schemas/JobPending.json",
        "https://xynolog.org/protocol/JobPosition.json": "specs/src/components/schemas/JobPosition.json",
        "https://xynolog.org/protocol/JobProgress.json": "specs/src/components/schemas/JobProgress.json",
        "https://xynolog.org/protocol/JobProgressAnalyzing.json": "specs/src/components/schemas/JobProgressAnalyzing.json",
        "https://xynolog.org/protocol/JobProgressAnalyzingTags.json": "specs/src/components/schemas/JobProgressAnalyzingTags.json",
        "https://xynolog.org/protocol/JobProgressCompleteCreated.json": "specs/src/components/schemas/JobProgressCompleteCreated.json",
        "https://xynolog.org/protocol/JobProgressCompleteGenerated.json": "specs/src/components/schemas/JobProgressCompleteGenerated.json",
        "https://xynolog.org/protocol/JobProgressCreatingAnnotations.json": "specs/src/components/schemas/JobProgressCreatingAnnotations.json",
        "https://xynolog.org/protocol/JobProgressCreatingResource.json": "specs/src/components/schemas/JobProgressCreatingResource.json",
        "https://xynolog.org/protocol/JobProgressCreatingTagAnnotations.json": "specs/src/components/schemas/JobProgressCreatingTagAnnotations.json",
        "https://xynolog.org/protocol/JobProgressDetectingEntities.json": "specs/src/components/schemas/JobProgressDetectingEntities.json",
        "https://xynolog.org/protocol/JobProgressGeneratingResource.json": "specs/src/components/schemas/JobProgressGeneratingResource.json",
        "https://xynolog.org/protocol/JobProgressLoading.json": "specs/src/components/schemas/JobProgressLoading.json",
        "https://xynolog.org/protocol/JobProgressMessage.json": "specs/src/components/schemas/JobProgressMessage.json",
        "https://xynolog.org/protocol/JobRecord.json": "specs/src/components/schemas/JobRecord.json",
        "https://xynolog.org/protocol/JobRegisterWorkersCommand.json": "specs/src/components/schemas/JobRegisterWorkersCommand.json",
        "https://xynolog.org/protocol/JobRegisterWorkersResult.json": "specs/src/components/schemas/JobRegisterWorkersResult.json",
        "https://xynolog.org/protocol/JobReleasedPayload.json": "specs/src/components/schemas/JobReleasedPayload.json",
        "https://xynolog.org/protocol/JobReply.json": "specs/src/components/schemas/JobReply.json",
        "https://xynolog.org/protocol/JobReportProgressCommand.json": "specs/src/components/schemas/JobReportProgressCommand.json",
        "https://xynolog.org/protocol/JobResult.json": "specs/src/components/schemas/JobResult.json",
        "https://xynolog.org/protocol/JobRule.json": "specs/src/components/schemas/JobRule.json",
        "https://xynolog.org/protocol/JobRunning.json": "specs/src/components/schemas/JobRunning.json",
        "https://xynolog.org/protocol/JobSettleCommand.json": "specs/src/components/schemas/JobSettleCommand.json",
        "https://xynolog.org/protocol/JobSettleResult.json": "specs/src/components/schemas/JobSettleResult.json",
        "https://xynolog.org/protocol/JobStatusRequest.json": "specs/src/components/schemas/JobStatusRequest.json",
        "https://xynolog.org/protocol/JobStatusResult.json": "specs/src/components/schemas/JobStatusResult.json",
        "https://xynolog.org/protocol/JobStopRequested.json": "specs/src/components/schemas/JobStopRequested.json",
        "https://xynolog.org/protocol/JobStoredProgress.json": "specs/src/components/schemas/JobStoredProgress.json",
        "https://xynolog.org/protocol/JobTakeCommand.json": "specs/src/components/schemas/JobTakeCommand.json",
        "https://xynolog.org/protocol/JobTakeReply.json": "specs/src/components/schemas/JobTakeReply.json",
        "https://xynolog.org/protocol/JobTakeResult.json": "specs/src/components/schemas/JobTakeResult.json",
        "https://xynolog.org/protocol/JobType.json": "specs/src/components/schemas/JobType.json",
        "https://xynolog.org/protocol/JobWorker.json": "specs/src/components/schemas/JobWorker.json",
        "https://xynolog.org/protocol/JobWorkerId.json": "specs/src/components/schemas/JobWorkerId.json",
        "https://xynolog.org/protocol/JobWorkersOfAccount.json": "specs/src/components/schemas/JobWorkersOfAccount.json",
        "https://xynolog.org/protocol/JobWorkersRecord.json": "specs/src/components/schemas/JobWorkersRecord.json",
        "https://xynolog.org/protocol/JobWorkersRequest.json": "specs/src/components/schemas/JobWorkersRequest.json",
        "https://xynolog.org/protocol/JobWorkersResult.json": "specs/src/components/schemas/JobWorkersResult.json",
        "https://xynolog.org/protocol/JobYield.json": "specs/src/components/schemas/JobYield.json",
        "https://xynolog.org/protocol/KbDescription.json": "specs/src/components/schemas/KbDescription.json",
        "https://xynolog.org/protocol/KbDid.json": "specs/src/components/schemas/KbDid.json",
        "https://xynolog.org/protocol/KbEndpoint.json": "specs/src/components/schemas/KbEndpoint.json",
        "https://xynolog.org/protocol/KbIdentity.json": "specs/src/components/schemas/KbIdentity.json",
        "https://xynolog.org/protocol/KbRead.json": "specs/src/components/schemas/KbRead.json",
        "https://xynolog.org/protocol/KbTarget.json": "specs/src/components/schemas/KbTarget.json",
        "https://xynolog.org/protocol/KnowledgeBase.json": "specs/src/components/schemas/KnowledgeBase.json",
        "https://xynolog.org/protocol/KnowledgeGraph.json": "specs/src/components/schemas/KnowledgeGraph.json",
        "https://xynolog.org/protocol/KnowledgeGraphViews.json": "specs/src/components/schemas/KnowledgeGraphViews.json",
        "https://xynolog.org/protocol/LimitRefusal.json": "specs/src/components/schemas/LimitRefusal.json",
        "https://xynolog.org/protocol/LinkingJobParams.json": "specs/src/components/schemas/LinkingJobParams.json",
        "https://xynolog.org/protocol/ListConversationsResponse.json": "specs/src/components/schemas/ListConversationsResponse.json",
        "https://xynolog.org/protocol/ListResourcesResponse.json": "specs/src/components/schemas/ListResourcesResponse.json",
        "https://xynolog.org/protocol/LocalEndpoint.json": "specs/src/components/schemas/LocalEndpoint.json",
        "https://xynolog.org/protocol/LogFormat.json": "specs/src/components/schemas/LogFormat.json",
        "https://xynolog.org/protocol/LogLevel.json": "specs/src/components/schemas/LogLevel.json",
        "https://xynolog.org/protocol/MadeAs.json": "specs/src/components/schemas/MadeAs.json",
        "https://xynolog.org/protocol/MarkArchiveCommand.json": "specs/src/components/schemas/MarkArchiveCommand.json",
        "https://xynolog.org/protocol/MarkCommitCommand.json": "specs/src/components/schemas/MarkCommitCommand.json",
        "https://xynolog.org/protocol/MarkCommitOk.json": "specs/src/components/schemas/MarkCommitOk.json",
        "https://xynolog.org/protocol/MarkCreateOk.json": "specs/src/components/schemas/MarkCreateOk.json",
        "https://xynolog.org/protocol/MarkCreateOkResponse.json": "specs/src/components/schemas/MarkCreateOkResponse.json",
        "https://xynolog.org/protocol/MarkCreateRequest.json": "specs/src/components/schemas/MarkCreateRequest.json",
        "https://xynolog.org/protocol/MarkDeleteCommand.json": "specs/src/components/schemas/MarkDeleteCommand.json",
        "https://xynolog.org/protocol/MarkDeleteOk.json": "specs/src/components/schemas/MarkDeleteOk.json",
        "https://xynolog.org/protocol/MarkJobDescription.json": "specs/src/components/schemas/MarkJobDescription.json",
        "https://xynolog.org/protocol/MarkJobDone.json": "specs/src/components/schemas/MarkJobDone.json",
        "https://xynolog.org/protocol/MarkJobFilter.json": "specs/src/components/schemas/MarkJobFilter.json",
        "https://xynolog.org/protocol/MarkJobParams.json": "specs/src/components/schemas/MarkJobParams.json",
        "https://xynolog.org/protocol/MarkJobResult.json": "specs/src/components/schemas/MarkJobResult.json",
        "https://xynolog.org/protocol/MarkNameConversationCommand.json": "specs/src/components/schemas/MarkNameConversationCommand.json",
        "https://xynolog.org/protocol/MarkRequestedEvent.json": "specs/src/components/schemas/MarkRequestedEvent.json",
        "https://xynolog.org/protocol/MarkSubmitEvent.json": "specs/src/components/schemas/MarkSubmitEvent.json",
        "https://xynolog.org/protocol/MarkUnarchiveCommand.json": "specs/src/components/schemas/MarkUnarchiveCommand.json",
        "https://xynolog.org/protocol/MarkUpdateBodyCommand.json": "specs/src/components/schemas/MarkUpdateBodyCommand.json",
        "https://xynolog.org/protocol/MarkUpdateEntityTypesCommand.json": "specs/src/components/schemas/MarkUpdateEntityTypesCommand.json",
        "https://xynolog.org/protocol/MatchResourcesRequest.json": "specs/src/components/schemas/MatchResourcesRequest.json",
        "https://xynolog.org/protocol/MatchResourcesResponse.json": "specs/src/components/schemas/MatchResourcesResponse.json",
        "https://xynolog.org/protocol/MatchResourcesResult.json": "specs/src/components/schemas/MatchResourcesResult.json",
        "https://xynolog.org/protocol/MatchSearchFailed.json": "specs/src/components/schemas/MatchSearchFailed.json",
        "https://xynolog.org/protocol/MatchSearchRequest.json": "specs/src/components/schemas/MatchSearchRequest.json",
        "https://xynolog.org/protocol/MatchSearchResult.json": "specs/src/components/schemas/MatchSearchResult.json",
        "https://xynolog.org/protocol/MediaTokenRequest.json": "specs/src/components/schemas/MediaTokenRequest.json",
        "https://xynolog.org/protocol/MediaTokenResponse.json": "specs/src/components/schemas/MediaTokenResponse.json",
        "https://xynolog.org/protocol/MessageUpload.json": "specs/src/components/schemas/MessageUpload.json",
        "https://xynolog.org/protocol/Motivation.json": "specs/src/components/schemas/Motivation.json",
        "https://xynolog.org/protocol/NewKnowledgeBase.json": "specs/src/components/schemas/NewKnowledgeBase.json",
        "https://xynolog.org/protocol/OcrConfidence.json": "specs/src/components/schemas/OcrConfidence.json",
        "https://xynolog.org/protocol/OneOrMoreAgents.json": "specs/src/components/schemas/OneOrMoreAgents.json",
        "https://xynolog.org/protocol/OneOrMoreStrings.json": "specs/src/components/schemas/OneOrMoreStrings.json",
        "https://xynolog.org/protocol/OneOrMoreUris.json": "specs/src/components/schemas/OneOrMoreUris.json",
        "https://xynolog.org/protocol/OriginLearned.json": "specs/src/components/schemas/OriginLearned.json",
        "https://xynolog.org/protocol/PageAnchoredText.json": "specs/src/components/schemas/PageAnchoredText.json",
        "https://xynolog.org/protocol/PageAnchoredTextDeclined.json": "specs/src/components/schemas/PageAnchoredTextDeclined.json",
        "https://xynolog.org/protocol/PageAnchoredTextExtracted.json": "specs/src/components/schemas/PageAnchoredTextExtracted.json",
        "https://xynolog.org/protocol/PdfClass.json": "specs/src/components/schemas/PdfClass.json",
        "https://xynolog.org/protocol/PdfTextItem.json": "specs/src/components/schemas/PdfTextItem.json",
        "https://xynolog.org/protocol/PersistedEventId.json": "specs/src/components/schemas/PersistedEventId.json",
        "https://xynolog.org/protocol/PrincipalDid.json": "specs/src/components/schemas/PrincipalDid.json",
        "https://xynolog.org/protocol/PrincipalProfileCommand.json": "specs/src/components/schemas/PrincipalProfileCommand.json",
        "https://xynolog.org/protocol/PrincipalProfiledPayload.json": "specs/src/components/schemas/PrincipalProfiledPayload.json",
        "https://xynolog.org/protocol/Profile.json": "specs/src/components/schemas/Profile.json",
        "https://xynolog.org/protocol/ProfilesProjection.json": "specs/src/components/schemas/ProfilesProjection.json",
        "https://xynolog.org/protocol/ProtectedResourceMetadata.json": "specs/src/components/schemas/ProtectedResourceMetadata.json",
        "https://xynolog.org/protocol/ReleasedJobAppend.json": "specs/src/components/schemas/ReleasedJobAppend.json",
        "https://xynolog.org/protocol/ReleasedJobSettleCommand.json": "specs/src/components/schemas/ReleasedJobSettleCommand.json",
        "https://xynolog.org/protocol/ReplyEventId.json": "specs/src/components/schemas/ReplyEventId.json",
        "https://xynolog.org/protocol/Representation.json": "specs/src/components/schemas/Representation.json",
        "https://xynolog.org/protocol/RepresentationAddedPayload.json": "specs/src/components/schemas/RepresentationAddedPayload.json",
        "https://xynolog.org/protocol/RepresentationFields.json": "specs/src/components/schemas/RepresentationFields.json",
        "https://xynolog.org/protocol/RepresentationNotAcceptable.json": "specs/src/components/schemas/RepresentationNotAcceptable.json",
        "https://xynolog.org/protocol/RepresentationNotFound.json": "specs/src/components/schemas/RepresentationNotFound.json",
        "https://xynolog.org/protocol/RepresentationRemovedPayload.json": "specs/src/components/schemas/RepresentationRemovedPayload.json",
        "https://xynolog.org/protocol/RepresentationUpload.json": "specs/src/components/schemas/RepresentationUpload.json",
        "https://xynolog.org/protocol/ResourceAnnotations.json": "specs/src/components/schemas/ResourceAnnotations.json",
        "https://xynolog.org/protocol/ResourceArchivedPayload.json": "specs/src/components/schemas/ResourceArchivedPayload.json",
        "https://xynolog.org/protocol/ResourceAtChecksum.json": "specs/src/components/schemas/ResourceAtChecksum.json",
        "https://xynolog.org/protocol/ResourceClonedPayload.json": "specs/src/components/schemas/ResourceClonedPayload.json",
        "https://xynolog.org/protocol/ResourceCreatedPayload.json": "specs/src/components/schemas/ResourceCreatedPayload.json",
        "https://xynolog.org/protocol/ResourceDescriptor.json": "specs/src/components/schemas/ResourceDescriptor.json",
        "https://xynolog.org/protocol/ResourceErrorEvent.json": "specs/src/components/schemas/ResourceErrorEvent.json",
        "https://xynolog.org/protocol/ResourceId.json": "specs/src/components/schemas/ResourceId.json",
        "https://xynolog.org/protocol/ResourceMade.json": "specs/src/components/schemas/ResourceMade.json",
        "https://xynolog.org/protocol/ResourceMovedPayload.json": "specs/src/components/schemas/ResourceMovedPayload.json",
        "https://xynolog.org/protocol/ResourceOrigin.json": "specs/src/components/schemas/ResourceOrigin.json",
        "https://xynolog.org/protocol/ResourceUnarchivedPayload.json": "specs/src/components/schemas/ResourceUnarchivedPayload.json",
        "https://xynolog.org/protocol/ResourceUpdatedPayload.json": "specs/src/components/schemas/ResourceUpdatedPayload.json",
        "https://xynolog.org/protocol/ResourceUpload.json": "specs/src/components/schemas/ResourceUpload.json",
        "https://xynolog.org/protocol/ResourceView.json": "specs/src/components/schemas/ResourceView.json",
        "https://xynolog.org/protocol/RunEnd.json": "specs/src/components/schemas/RunEnd.json",
        "https://xynolog.org/protocol/RunEndedPayload.json": "specs/src/components/schemas/RunEndedPayload.json",
        "https://xynolog.org/protocol/RunId.json": "specs/src/components/schemas/RunId.json",
        "https://xynolog.org/protocol/RunStartedPayload.json": "specs/src/components/schemas/RunStartedPayload.json",
        "https://xynolog.org/protocol/ScoredResource.json": "specs/src/components/schemas/ScoredResource.json",
        "https://xynolog.org/protocol/Selector.json": "specs/src/components/schemas/Selector.json",
        "https://xynolog.org/protocol/SemanticMatch.json": "specs/src/components/schemas/SemanticMatch.json",
        "https://xynolog.org/protocol/ServiceAddress.json": "specs/src/components/schemas/ServiceAddress.json",
        "https://xynolog.org/protocol/ServiceIdentity.json": "specs/src/components/schemas/ServiceIdentity.json",
        "https://xynolog.org/protocol/SessionJoinedEvent.json": "specs/src/components/schemas/SessionJoinedEvent.json",
        "https://xynolog.org/protocol/SessionLeftEvent.json": "specs/src/components/schemas/SessionLeftEvent.json",
        "https://xynolog.org/protocol/SettingsHoverDelayChangedEvent.json": "specs/src/components/schemas/SettingsHoverDelayChangedEvent.json",
        "https://xynolog.org/protocol/SettingsLocaleChangedEvent.json": "specs/src/components/schemas/SettingsLocaleChangedEvent.json",
        "https://xynolog.org/protocol/SettingsThemeChangedEvent.json": "specs/src/components/schemas/SettingsThemeChangedEvent.json",
        "https://xynolog.org/protocol/SmeltSettled.json": "specs/src/components/schemas/SmeltSettled.json",
        "https://xynolog.org/protocol/SpecificResource.json": "specs/src/components/schemas/SpecificResource.json",
        "https://xynolog.org/protocol/StatusResponse.json": "specs/src/components/schemas/StatusResponse.json",
        "https://xynolog.org/protocol/StorageUriEntry.json": "specs/src/components/schemas/StorageUriEntry.json",
        "https://xynolog.org/protocol/StoredEventResponse.json": "specs/src/components/schemas/StoredEventResponse.json",
        "https://xynolog.org/protocol/SupportedMediaType.json": "specs/src/components/schemas/SupportedMediaType.json",
        "https://xynolog.org/protocol/SvgSelector.json": "specs/src/components/schemas/SvgSelector.json",
        "https://xynolog.org/protocol/TagCategory.json": "specs/src/components/schemas/TagCategory.json",
        "https://xynolog.org/protocol/TagSchema.json": "specs/src/components/schemas/TagSchema.json",
        "https://xynolog.org/protocol/TagSchemaAddedPayload.json": "specs/src/components/schemas/TagSchemaAddedPayload.json",
        "https://xynolog.org/protocol/TagSchemasProjection.json": "specs/src/components/schemas/TagSchemasProjection.json",
        "https://xynolog.org/protocol/TaggingJobParams.json": "specs/src/components/schemas/TaggingJobParams.json",
        "https://xynolog.org/protocol/TextPositionSelector.json": "specs/src/components/schemas/TextPositionSelector.json",
        "https://xynolog.org/protocol/TextQuoteSelector.json": "specs/src/components/schemas/TextQuoteSelector.json",
        "https://xynolog.org/protocol/TextualBody.json": "specs/src/components/schemas/TextualBody.json",
        "https://xynolog.org/protocol/ToolArgument.json": "specs/src/components/schemas/ToolArgument.json",
        "https://xynolog.org/protocol/ToolArguments.json": "specs/src/components/schemas/ToolArguments.json",
        "https://xynolog.org/protocol/ToolCall.json": "specs/src/components/schemas/ToolCall.json",
        "https://xynolog.org/protocol/ToolCallMade.json": "specs/src/components/schemas/ToolCallMade.json",
        "https://xynolog.org/protocol/ToolCallOutcome.json": "specs/src/components/schemas/ToolCallOutcome.json",
        "https://xynolog.org/protocol/ToolCallResult.json": "specs/src/components/schemas/ToolCallResult.json",
        "https://xynolog.org/protocol/ToolCallsMade.json": "specs/src/components/schemas/ToolCallsMade.json",
        "https://xynolog.org/protocol/ToolReturnedPayload.json": "specs/src/components/schemas/ToolReturnedPayload.json",
        "https://xynolog.org/protocol/ToolsCalledPayload.json": "specs/src/components/schemas/ToolsCalledPayload.json",
        "https://xynolog.org/protocol/TurnAddedPayload.json": "specs/src/components/schemas/TurnAddedPayload.json",
        "https://xynolog.org/protocol/TurnId.json": "specs/src/components/schemas/TurnId.json",
        "https://xynolog.org/protocol/UnitCursor.json": "specs/src/components/schemas/UnitCursor.json",
        "https://xynolog.org/protocol/UpdateAnnotationBodyRequest.json": "specs/src/components/schemas/UpdateAnnotationBodyRequest.json",
        "https://xynolog.org/protocol/UserId.json": "specs/src/components/schemas/UserId.json",
        "https://xynolog.org/protocol/UserResponse.json": "specs/src/components/schemas/UserResponse.json",
        "https://xynolog.org/protocol/WeaveApplied.json": "specs/src/components/schemas/WeaveApplied.json",
        "https://xynolog.org/protocol/WeaveRebuildCommand.json": "specs/src/components/schemas/WeaveRebuildCommand.json",
        "https://xynolog.org/protocol/YieldAddTurnCommand.json": "specs/src/components/schemas/YieldAddTurnCommand.json",
        "https://xynolog.org/protocol/YieldCloneCreateCommand.json": "specs/src/components/schemas/YieldCloneCreateCommand.json",
        "https://xynolog.org/protocol/YieldCloneCreated.json": "specs/src/components/schemas/YieldCloneCreated.json",
        "https://xynolog.org/protocol/YieldClonePersistCommand.json": "specs/src/components/schemas/YieldClonePersistCommand.json",
        "https://xynolog.org/protocol/YieldClonePersistOk.json": "specs/src/components/schemas/YieldClonePersistOk.json",
        "https://xynolog.org/protocol/YieldCloneResourceRequest.json": "specs/src/components/schemas/YieldCloneResourceRequest.json",
        "https://xynolog.org/protocol/YieldCloneTokenRequest.json": "specs/src/components/schemas/YieldCloneTokenRequest.json",
        "https://xynolog.org/protocol/YieldCreateCommand.json": "specs/src/components/schemas/YieldCreateCommand.json",
        "https://xynolog.org/protocol/YieldCreateOk.json": "specs/src/components/schemas/YieldCreateOk.json",
        "https://xynolog.org/protocol/YieldJobDescription.json": "specs/src/components/schemas/YieldJobDescription.json",
        "https://xynolog.org/protocol/YieldJobDone.json": "specs/src/components/schemas/YieldJobDone.json",
        "https://xynolog.org/protocol/YieldJobFilter.json": "specs/src/components/schemas/YieldJobFilter.json",
        "https://xynolog.org/protocol/YieldJobParams.json": "specs/src/components/schemas/YieldJobParams.json",
        "https://xynolog.org/protocol/YieldJobRequest.json": "specs/src/components/schemas/YieldJobRequest.json",
        "https://xynolog.org/protocol/YieldJobResult.json": "specs/src/components/schemas/YieldJobResult.json",
        "https://xynolog.org/protocol/YieldUpdateCommand.json": "specs/src/components/schemas/YieldUpdateCommand.json",
        "https://xynolog.org/protocol/YieldUpdateOk.json": "specs/src/components/schemas/YieldUpdateOk.json",
        "https://xynolog.org/protocol/YieldedResource.json": "specs/src/components/schemas/YieldedResource.json",
        "https://xynolog.org/protocol/ConformanceBusFetch.json": "specs/src/conformance/ConformanceBusFetch.json",
        "https://xynolog.org/protocol/ConformanceCase.json": "specs/src/conformance/ConformanceCase.json",
        "https://xynolog.org/protocol/ConformanceDriverLine.json": "specs/src/conformance/ConformanceDriverLine.json",
        "https://xynolog.org/protocol/ConformanceFailure.json": "specs/src/conformance/ConformanceFailure.json",
        "https://xynolog.org/protocol/ConformanceHeldJob.json": "specs/src/conformance/ConformanceHeldJob.json",
        "https://xynolog.org/protocol/ConformanceHttpFetch.json": "specs/src/conformance/ConformanceHttpFetch.json",
        "https://xynolog.org/protocol/ConformanceImplementations.json": "specs/src/conformance/ConformanceImplementations.json",
        "https://xynolog.org/protocol/ConformanceStep.json": "specs/src/conformance/ConformanceStep.json",
        "https://xynolog.org/protocol/AboutParams.json": "specs/src/control/AboutParams.json",
        "https://xynolog.org/protocol/AboutResult.json": "specs/src/control/AboutResult.json",
        "https://xynolog.org/protocol/ApiVersion.json": "specs/src/control/ApiVersion.json",
        "https://xynolog.org/protocol/AuthLoginParams.json": "specs/src/control/AuthLoginParams.json",
        "https://xynolog.org/protocol/AuthLoginResult.json": "specs/src/control/AuthLoginResult.json",
        "https://xynolog.org/protocol/AuthLogoutParams.json": "specs/src/control/AuthLogoutParams.json",
        "https://xynolog.org/protocol/AuthLogoutResult.json": "specs/src/control/AuthLogoutResult.json",
        "https://xynolog.org/protocol/Cancelled.json": "specs/src/control/Cancelled.json",
        "https://xynolog.org/protocol/CodespaceRoot.json": "specs/src/control/CodespaceRoot.json",
        "https://xynolog.org/protocol/ControlCli.json": "specs/src/control/ControlCli.json",
        "https://xynolog.org/protocol/ControlLeanSequenceCases.json": "specs/src/control/ControlLeanSequenceCases.json",
        "https://xynolog.org/protocol/ControlMethods.json": "specs/src/control/ControlMethods.json",
        "https://xynolog.org/protocol/ControlRequestCases.json": "specs/src/control/ControlRequestCases.json",
        "https://xynolog.org/protocol/ControlRpcCodes.json": "specs/src/control/ControlRpcCodes.json",
        "https://xynolog.org/protocol/ControlSender.json": "specs/src/control/ControlSender.json",
        "https://xynolog.org/protocol/ControlSequenceCases.json": "specs/src/control/ControlSequenceCases.json",
        "https://xynolog.org/protocol/ControlServiceGroups.json": "specs/src/control/ControlServiceGroups.json",
        "https://xynolog.org/protocol/DiscoveredKB.json": "specs/src/control/DiscoveredKB.json",
        "https://xynolog.org/protocol/ErrorData.json": "specs/src/control/ErrorData.json",
        "https://xynolog.org/protocol/FieldFault.json": "specs/src/control/FieldFault.json",
        "https://xynolog.org/protocol/IdentityUser.json": "specs/src/control/IdentityUser.json",
        "https://xynolog.org/protocol/IdentityUseraddParams.json": "specs/src/control/IdentityUseraddParams.json",
        "https://xynolog.org/protocol/IdentityUseraddResult.json": "specs/src/control/IdentityUseraddResult.json",
        "https://xynolog.org/protocol/IdentityUsersListParams.json": "specs/src/control/IdentityUsersListParams.json",
        "https://xynolog.org/protocol/IdentityUsersListResult.json": "specs/src/control/IdentityUsersListResult.json",
        "https://xynolog.org/protocol/IdentityWorker.json": "specs/src/control/IdentityWorker.json",
        "https://xynolog.org/protocol/IdentityWorkersGrantParams.json": "specs/src/control/IdentityWorkersGrantParams.json",
        "https://xynolog.org/protocol/IdentityWorkersGrantResult.json": "specs/src/control/IdentityWorkersGrantResult.json",
        "https://xynolog.org/protocol/IdentityWorkersListParams.json": "specs/src/control/IdentityWorkersListParams.json",
        "https://xynolog.org/protocol/IdentityWorkersListResult.json": "specs/src/control/IdentityWorkersListResult.json",
        "https://xynolog.org/protocol/IdentityWorkersRevokeParams.json": "specs/src/control/IdentityWorkersRevokeParams.json",
        "https://xynolog.org/protocol/KbPlacement.json": "specs/src/control/KbPlacement.json",
        "https://xynolog.org/protocol/KnowledgeBaseStatus.json": "specs/src/control/KnowledgeBaseStatus.json",
        "https://xynolog.org/protocol/LocalRoot.json": "specs/src/control/LocalRoot.json",
        "https://xynolog.org/protocol/LocalTarget.json": "specs/src/control/LocalTarget.json",
        "https://xynolog.org/protocol/LogRecord.json": "specs/src/control/LogRecord.json",
        "https://xynolog.org/protocol/LogsFollowParams.json": "specs/src/control/LogsFollowParams.json",
        "https://xynolog.org/protocol/LogsFollowResult.json": "specs/src/control/LogsFollowResult.json",
        "https://xynolog.org/protocol/MachineWorker.json": "specs/src/control/MachineWorker.json",
        "https://xynolog.org/protocol/OutputStream.json": "specs/src/control/OutputStream.json",
        "https://xynolog.org/protocol/Progress.json": "specs/src/control/Progress.json",
        "https://xynolog.org/protocol/RequestId.json": "specs/src/control/RequestId.json",
        "https://xynolog.org/protocol/Root.json": "specs/src/control/Root.json",
        "https://xynolog.org/protocol/RootsForgetParams.json": "specs/src/control/RootsForgetParams.json",
        "https://xynolog.org/protocol/RootsForgetResult.json": "specs/src/control/RootsForgetResult.json",
        "https://xynolog.org/protocol/RootsInitParams.json": "specs/src/control/RootsInitParams.json",
        "https://xynolog.org/protocol/RootsInitResult.json": "specs/src/control/RootsInitResult.json",
        "https://xynolog.org/protocol/RootsListParams.json": "specs/src/control/RootsListParams.json",
        "https://xynolog.org/protocol/RootsListResult.json": "specs/src/control/RootsListResult.json",
        "https://xynolog.org/protocol/RunInstance.json": "specs/src/control/RunInstance.json",
        "https://xynolog.org/protocol/RunService.json": "specs/src/control/RunService.json",
        "https://xynolog.org/protocol/Runtime.json": "specs/src/control/Runtime.json",
        "https://xynolog.org/protocol/RuntimeStartParams.json": "specs/src/control/RuntimeStartParams.json",
        "https://xynolog.org/protocol/RuntimeStartResult.json": "specs/src/control/RuntimeStartResult.json",
        "https://xynolog.org/protocol/RuntimeState.json": "specs/src/control/RuntimeState.json",
        "https://xynolog.org/protocol/RuntimeVerdict.json": "specs/src/control/RuntimeVerdict.json",
        "https://xynolog.org/protocol/RuntimesStatusParams.json": "specs/src/control/RuntimesStatusParams.json",
        "https://xynolog.org/protocol/RuntimesStatusResult.json": "specs/src/control/RuntimesStatusResult.json",
        "https://xynolog.org/protocol/ServiceContainer.json": "specs/src/control/ServiceContainer.json",
        "https://xynolog.org/protocol/ServiceGroup.json": "specs/src/control/ServiceGroup.json",
        "https://xynolog.org/protocol/ServiceHostParams.json": "specs/src/control/ServiceHostParams.json",
        "https://xynolog.org/protocol/ServiceHostResult.json": "specs/src/control/ServiceHostResult.json",
        "https://xynolog.org/protocol/ServiceOutput.json": "specs/src/control/ServiceOutput.json",
        "https://xynolog.org/protocol/ServiceRole.json": "specs/src/control/ServiceRole.json",
        "https://xynolog.org/protocol/ServiceRunParams.json": "specs/src/control/ServiceRunParams.json",
        "https://xynolog.org/protocol/ServiceRunResult.json": "specs/src/control/ServiceRunResult.json",
        "https://xynolog.org/protocol/ServiceSignalParams.json": "specs/src/control/ServiceSignalParams.json",
        "https://xynolog.org/protocol/ServiceSignalResult.json": "specs/src/control/ServiceSignalResult.json",
        "https://xynolog.org/protocol/ServiceStarted.json": "specs/src/control/ServiceStarted.json",
        "https://xynolog.org/protocol/ServiceStatus.json": "specs/src/control/ServiceStatus.json",
        "https://xynolog.org/protocol/Session.json": "specs/src/control/Session.json",
        "https://xynolog.org/protocol/Setting.json": "specs/src/control/Setting.json",
        "https://xynolog.org/protocol/SettingLine.json": "specs/src/control/SettingLine.json",
        "https://xynolog.org/protocol/SettingsGetParams.json": "specs/src/control/SettingsGetParams.json",
        "https://xynolog.org/protocol/SettingsListParams.json": "specs/src/control/SettingsListParams.json",
        "https://xynolog.org/protocol/SettingsListResult.json": "specs/src/control/SettingsListResult.json",
        "https://xynolog.org/protocol/SettingsPathParams.json": "specs/src/control/SettingsPathParams.json",
        "https://xynolog.org/protocol/SettingsPathResult.json": "specs/src/control/SettingsPathResult.json",
        "https://xynolog.org/protocol/SettingsSetParams.json": "specs/src/control/SettingsSetParams.json",
        "https://xynolog.org/protocol/SettingsUnsetParams.json": "specs/src/control/SettingsUnsetParams.json",
        "https://xynolog.org/protocol/StackStartParams.json": "specs/src/control/StackStartParams.json",
        "https://xynolog.org/protocol/StackStartResult.json": "specs/src/control/StackStartResult.json",
        "https://xynolog.org/protocol/StackStopParams.json": "specs/src/control/StackStopParams.json",
        "https://xynolog.org/protocol/StackStopResult.json": "specs/src/control/StackStopResult.json",
        "https://xynolog.org/protocol/StatusSnapshotParams.json": "specs/src/control/StatusSnapshotParams.json",
        "https://xynolog.org/protocol/StatusSnapshotResult.json": "specs/src/control/StatusSnapshotResult.json",
        "https://xynolog.org/protocol/Target.json": "specs/src/control/Target.json",
        "https://xynolog.org/protocol/UserAction.json": "specs/src/control/UserAction.json",
        "https://xynolog.org/protocol/WorkerKnowledgeBase.json": "specs/src/control/WorkerKnowledgeBase.json",
        "https://xynolog.org/protocol/WorkersAddParams.json": "specs/src/control/WorkersAddParams.json",
        "https://xynolog.org/protocol/WorkersGiveParams.json": "specs/src/control/WorkersGiveParams.json",
        "https://xynolog.org/protocol/WorkersListParams.json": "specs/src/control/WorkersListParams.json",
        "https://xynolog.org/protocol/WorkersListResult.json": "specs/src/control/WorkersListResult.json",
        "https://xynolog.org/protocol/WorkersRemoveParams.json": "specs/src/control/WorkersRemoveParams.json",
        "https://xynolog.org/protocol/WorkersWithdrawParams.json": "specs/src/control/WorkersWithdrawParams.json",
        "https://xynolog.org/protocol/WorkloadStatus.json": "specs/src/control/WorkloadStatus.json",
        "https://xynolog.org/protocol/DispatcherConfig.json": "specs/src/dispatcher/DispatcherConfig.json",
        "https://xynolog.org/protocol/DispatcherHealth.json": "specs/src/dispatcher/DispatcherHealth.json",
        "https://xynolog.org/protocol/DispatcherMessages.json": "specs/src/dispatcher/DispatcherMessages.json",
        "https://xynolog.org/protocol/EmbeddingConfig.json": "specs/src/embedding/EmbeddingConfig.json",
        "https://xynolog.org/protocol/EmbeddingRequests.json": "specs/src/embedding/EmbeddingRequests.json",
        "https://xynolog.org/protocol/OllamaEmbeddingConfig.json": "specs/src/embedding/OllamaEmbeddingConfig.json",
        "https://xynolog.org/protocol/VoyageEmbeddingConfig.json": "specs/src/embedding/VoyageEmbeddingConfig.json",
        "https://xynolog.org/protocol/ErrorsCodes.json": "specs/src/errors/ErrorsCodes.json",
        "https://xynolog.org/protocol/FollowerFollowCases.json": "specs/src/follower/FollowerFollowCases.json",
        "https://xynolog.org/protocol/FollowerFollowing.json": "specs/src/follower/FollowerFollowing.json",
        "https://xynolog.org/protocol/GatewayConfig.json": "specs/src/gateway/GatewayConfig.json",
        "https://xynolog.org/protocol/GatewayMediaToken.json": "specs/src/gateway/GatewayMediaToken.json",
        "https://xynolog.org/protocol/GatewayMessages.json": "specs/src/gateway/GatewayMessages.json",
        "https://xynolog.org/protocol/GatewayResponseHeaders.json": "specs/src/gateway/GatewayResponseHeaders.json",
        "https://xynolog.org/protocol/GraphCodecCases.json": "specs/src/graph/GraphCodecCases.json",
        "https://xynolog.org/protocol/GraphConfig.json": "specs/src/graph/GraphConfig.json",
        "https://xynolog.org/protocol/GraphDatabaseCases.json": "specs/src/graph/GraphDatabaseCases.json",
        "https://xynolog.org/protocol/GraphSchema.json": "specs/src/graph/GraphSchema.json",
        "https://xynolog.org/protocol/GraphStoreCases.json": "specs/src/graph/GraphStoreCases.json",
        "https://xynolog.org/protocol/JanusGraphConfig.json": "specs/src/graph/JanusGraphConfig.json",
        "https://xynolog.org/protocol/MemoryGraphConfig.json": "specs/src/graph/MemoryGraphConfig.json",
        "https://xynolog.org/protocol/Neo4jGraphConfig.json": "specs/src/graph/Neo4jGraphConfig.json",
        "https://xynolog.org/protocol/Neo4jUri.json": "specs/src/graph/Neo4jUri.json",
        "https://xynolog.org/protocol/IdentifiersKinds.json": "specs/src/identifiers/IdentifiersKinds.json",
        "https://xynolog.org/protocol/IdentifiersLinkCases.json": "specs/src/identifiers/IdentifiersLinkCases.json",
        "https://xynolog.org/protocol/InferenceDriverCases.json": "specs/src/inference/InferenceDriverCases.json",
        "https://xynolog.org/protocol/InferenceProviderKeys.json": "specs/src/inference/InferenceProviderKeys.json",
        "https://xynolog.org/protocol/JobsBudgets.json": "specs/src/jobs/JobsBudgets.json",
        "https://xynolog.org/protocol/JobsFilterCases.json": "specs/src/jobs/JobsFilterCases.json",
        "https://xynolog.org/protocol/JobsIdCases.json": "specs/src/jobs/JobsIdCases.json",
        "https://xynolog.org/protocol/JobsRetryCases.json": "specs/src/jobs/JobsRetryCases.json",
        "https://xynolog.org/protocol/JobsStorage.json": "specs/src/jobs/JobsStorage.json",
        "https://xynolog.org/protocol/JobsTurnCases.json": "specs/src/jobs/JobsTurnCases.json",
        "https://xynolog.org/protocol/JsonBinaryCases.json": "specs/src/json/JsonBinaryCases.json",
        "https://xynolog.org/protocol/JsonNumberCases.json": "specs/src/json/JsonNumberCases.json",
        "https://xynolog.org/protocol/KbIdentityCases.json": "specs/src/kb-identity/KbIdentityCases.json",
        "https://xynolog.org/protocol/ProjectConfig.json": "specs/src/kb-identity/ProjectConfig.json",
        "https://xynolog.org/protocol/LibrarianAnswerFormats.json": "specs/src/librarian/LibrarianAnswerFormats.json",
        "https://xynolog.org/protocol/LibrarianConfig.json": "specs/src/librarian/LibrarianConfig.json",
        "https://xynolog.org/protocol/LibrarianDeriveViewsCases.json": "specs/src/librarian/LibrarianDeriveViewsCases.json",
        "https://xynolog.org/protocol/LibrarianEngineConfig.json": "specs/src/librarian/LibrarianEngineConfig.json",
        "https://xynolog.org/protocol/LibrarianFollowed.json": "specs/src/librarian/LibrarianFollowed.json",
        "https://xynolog.org/protocol/LibrarianHealth.json": "specs/src/librarian/LibrarianHealth.json",
        "https://xynolog.org/protocol/LibrarianKnowledgeGraphCases.json": "specs/src/librarian/LibrarianKnowledgeGraphCases.json",
        "https://xynolog.org/protocol/LibrarianMessages.json": "specs/src/librarian/LibrarianMessages.json",
        "https://xynolog.org/protocol/LibrarianModelAsked.json": "specs/src/librarian/LibrarianModelAsked.json",
        "https://xynolog.org/protocol/LibrarianPlaces.json": "specs/src/librarian/LibrarianPlaces.json",
        "https://xynolog.org/protocol/LibrarianPromptCases.json": "specs/src/librarian/LibrarianPromptCases.json",
        "https://xynolog.org/protocol/LibrarianReplyCases.json": "specs/src/librarian/LibrarianReplyCases.json",
        "https://xynolog.org/protocol/LibrarianScoreCases.json": "specs/src/librarian/LibrarianScoreCases.json",
        "https://xynolog.org/protocol/LibrarianSearchCases.json": "specs/src/librarian/LibrarianSearchCases.json",
        "https://xynolog.org/protocol/LibrarianStoreAsked.json": "specs/src/librarian/LibrarianStoreAsked.json",
        "https://xynolog.org/protocol/LibrarianWindowCases.json": "specs/src/librarian/LibrarianWindowCases.json",
        "https://xynolog.org/protocol/LibrarianPromptScore.json": "specs/src/librarian/elements/LibrarianPromptScore.json",
        "https://xynolog.org/protocol/LibrarianPromptSuggestion.json": "specs/src/librarian/elements/LibrarianPromptSuggestion.json",
        "https://xynolog.org/protocol/LocalesRegistry.json": "specs/src/locales/LocalesRegistry.json",
        "https://xynolog.org/protocol/LocalesTagCases.json": "specs/src/locales/LocalesTagCases.json",
        "https://xynolog.org/protocol/McpTools.json": "specs/src/mcp/McpTools.json",
        "https://xynolog.org/protocol/MediaTypesCases.json": "specs/src/media-types/MediaTypesCases.json",
        "https://xynolog.org/protocol/MediaTypesRegistry.json": "specs/src/media-types/MediaTypesRegistry.json",
        "https://xynolog.org/protocol/PrincipalsCases.json": "specs/src/principals/PrincipalsCases.json",
        "https://xynolog.org/protocol/PrincipalsKindCases.json": "specs/src/principals/PrincipalsKindCases.json",
        "https://xynolog.org/protocol/PrincipalsNamingCases.json": "specs/src/principals/PrincipalsNamingCases.json",
        "https://xynolog.org/protocol/PrincipalsRoles.json": "specs/src/principals/PrincipalsRoles.json",
        "https://xynolog.org/protocol/ResourcesReaderCases.json": "specs/src/resources/ResourcesReaderCases.json",
        "https://xynolog.org/protocol/RetryCases.json": "specs/src/retry/RetryCases.json",
        "https://xynolog.org/protocol/RetryRules.json": "specs/src/retry/RetryRules.json",
        "https://xynolog.org/protocol/SdkTelemetryTelemetry.json": "specs/src/sdk-telemetry/SdkTelemetryTelemetry.json",
        "https://xynolog.org/protocol/ServiceEnvironmentBootRefusals.json": "specs/src/service-environment/ServiceEnvironmentBootRefusals.json",
        "https://xynolog.org/protocol/ServiceEnvironmentVariables.json": "specs/src/service-environment/ServiceEnvironmentVariables.json",
        "https://xynolog.org/protocol/ServiceTelemetryLogLines.json": "specs/src/service-telemetry/ServiceTelemetryLogLines.json",
        "https://xynolog.org/protocol/ServiceTelemetryMessages.json": "specs/src/service-telemetry/ServiceTelemetryMessages.json",
        "https://xynolog.org/protocol/ServiceTelemetryTelemetry.json": "specs/src/service-telemetry/ServiceTelemetryTelemetry.json",
        "https://xynolog.org/protocol/ClientSecretForm.json": "specs/src/session/ClientSecretForm.json",
        "https://xynolog.org/protocol/OpenResource.json": "specs/src/session/OpenResource.json",
        "https://xynolog.org/protocol/SessionCacheCases.json": "specs/src/session/SessionCacheCases.json",
        "https://xynolog.org/protocol/SessionCases.json": "specs/src/session/SessionCases.json",
        "https://xynolog.org/protocol/SessionClientAssertionCases.json": "specs/src/session/SessionClientAssertionCases.json",
        "https://xynolog.org/protocol/SessionEndReason.json": "specs/src/session/SessionEndReason.json",
        "https://xynolog.org/protocol/SessionGatewayUrlCases.json": "specs/src/session/SessionGatewayUrlCases.json",
        "https://xynolog.org/protocol/SessionOauth.json": "specs/src/session/SessionOauth.json",
        "https://xynolog.org/protocol/SessionOpenResourceCases.json": "specs/src/session/SessionOpenResourceCases.json",
        "https://xynolog.org/protocol/SessionPersistedCases.json": "specs/src/session/SessionPersistedCases.json",
        "https://xynolog.org/protocol/SessionRegistryCases.json": "specs/src/session/SessionRegistryCases.json",
        "https://xynolog.org/protocol/SessionRegistryErrorsCases.json": "specs/src/session/SessionRegistryErrorsCases.json",
        "https://xynolog.org/protocol/SessionStored.json": "specs/src/session/SessionStored.json",
        "https://xynolog.org/protocol/StoredSession.json": "specs/src/session/StoredSession.json",
        "https://xynolog.org/protocol/SignIn.json": "specs/src/sign-in-store/SignIn.json",
        "https://xynolog.org/protocol/SignInStoreCases.json": "specs/src/sign-in-store/SignInStoreCases.json",
        "https://xynolog.org/protocol/SignInStoreNames.json": "specs/src/sign-in-store/SignInStoreNames.json",
        "https://xynolog.org/protocol/SignInStoreOwnerOnly.json": "specs/src/sign-in-store/SignInStoreOwnerOnly.json",
        "https://xynolog.org/protocol/System.json": "specs/src/sign-in-store/System.json",
        "https://xynolog.org/protocol/SmelterApplied.json": "specs/src/smelter/SmelterApplied.json",
        "https://xynolog.org/protocol/SmelterChunking.json": "specs/src/smelter/SmelterChunking.json",
        "https://xynolog.org/protocol/SmelterConfig.json": "specs/src/smelter/SmelterConfig.json",
        "https://xynolog.org/protocol/SmelterHealth.json": "specs/src/smelter/SmelterHealth.json",
        "https://xynolog.org/protocol/SmelterMessages.json": "specs/src/smelter/SmelterMessages.json",
        "https://xynolog.org/protocol/SmelterReconcileCases.json": "specs/src/smelter/SmelterReconcileCases.json",
        "https://xynolog.org/protocol/SmelterReconcileSummary.json": "specs/src/smelter/SmelterReconcileSummary.json",
        "https://xynolog.org/protocol/HostPort.json": "specs/src/stack/HostPort.json",
        "https://xynolog.org/protocol/Image.json": "specs/src/stack/Image.json",
        "https://xynolog.org/protocol/Inference.json": "specs/src/stack/Inference.json",
        "https://xynolog.org/protocol/Issuer.json": "specs/src/stack/Issuer.json",
        "https://xynolog.org/protocol/JobEngines.json": "specs/src/stack/JobEngines.json",
        "https://xynolog.org/protocol/KnowledgeIndex.json": "specs/src/stack/KnowledgeIndex.json",
        "https://xynolog.org/protocol/MemoryLimit.json": "specs/src/stack/MemoryLimit.json",
        "https://xynolog.org/protocol/Metadata.json": "specs/src/stack/Metadata.json",
        "https://xynolog.org/protocol/Provider.json": "specs/src/stack/Provider.json",
        "https://xynolog.org/protocol/Resources.json": "specs/src/stack/Resources.json",
        "https://xynolog.org/protocol/Runner.json": "specs/src/stack/Runner.json",
        "https://xynolog.org/protocol/SecretRef.json": "specs/src/stack/SecretRef.json",
        "https://xynolog.org/protocol/StackApiVersion.json": "specs/src/stack/StackApiVersion.json",
        "https://xynolog.org/protocol/StackCases.json": "specs/src/stack/StackCases.json",
        "https://xynolog.org/protocol/StackKnowledgeBase.json": "specs/src/stack/StackKnowledgeBase.json",
        "https://xynolog.org/protocol/VectorStore.json": "specs/src/stack/VectorStore.json",
        "https://xynolog.org/protocol/WorkerName.json": "specs/src/stack/WorkerName.json",
        "https://xynolog.org/protocol/WorkerPool.json": "specs/src/stack/WorkerPool.json",
        "https://xynolog.org/protocol/StewardFollowed.json": "specs/src/steward/StewardFollowed.json",
        "https://xynolog.org/protocol/StewardIdCases.json": "specs/src/steward/StewardIdCases.json",
        "https://xynolog.org/protocol/StewardLookCases.json": "specs/src/steward/StewardLookCases.json",
        "https://xynolog.org/protocol/StewardPauseCases.json": "specs/src/steward/StewardPauseCases.json",
        "https://xynolog.org/protocol/StewardRuleCases.json": "specs/src/steward/StewardRuleCases.json",
        "https://xynolog.org/protocol/StewardRulePart.json": "specs/src/steward/StewardRulePart.json",
        "https://xynolog.org/protocol/StewardRules.json": "specs/src/steward/StewardRules.json",
        "https://xynolog.org/protocol/StewardWords.json": "specs/src/steward/StewardWords.json",
        "https://xynolog.org/protocol/TextAnchoredTextCases.json": "specs/src/text/TextAnchoredTextCases.json",
        "https://xynolog.org/protocol/TextChunkCases.json": "specs/src/text/TextChunkCases.json",
        "https://xynolog.org/protocol/TextDecodeCases.json": "specs/src/text/TextDecodeCases.json",
        "https://xynolog.org/protocol/TextEncodingCases.json": "specs/src/text/TextEncodingCases.json",
        "https://xynolog.org/protocol/TextOffsetCases.json": "specs/src/text/TextOffsetCases.json",
        "https://xynolog.org/protocol/TextUnpackCases.json": "specs/src/text/TextUnpackCases.json",
        "https://xynolog.org/protocol/MemoryVectorsConfig.json": "specs/src/vectors/MemoryVectorsConfig.json",
        "https://xynolog.org/protocol/QdrantVectorsConfig.json": "specs/src/vectors/QdrantVectorsConfig.json",
        "https://xynolog.org/protocol/VectorsConfig.json": "specs/src/vectors/VectorsConfig.json",
        "https://xynolog.org/protocol/VectorsPayloadCases.json": "specs/src/vectors/VectorsPayloadCases.json",
        "https://xynolog.org/protocol/VectorsStoreCases.json": "specs/src/vectors/VectorsStoreCases.json",
        "https://xynolog.org/protocol/VectorsTokenCases.json": "specs/src/vectors/VectorsTokenCases.json",
        "https://xynolog.org/protocol/WeaverConfig.json": "specs/src/weaver/WeaverConfig.json",
        "https://xynolog.org/protocol/WeaverFoldCases.json": "specs/src/weaver/WeaverFoldCases.json",
        "https://xynolog.org/protocol/WeaverFolded.json": "specs/src/weaver/WeaverFolded.json",
        "https://xynolog.org/protocol/WeaverHealth.json": "specs/src/weaver/WeaverHealth.json",
        "https://xynolog.org/protocol/WeaverMessages.json": "specs/src/weaver/WeaverMessages.json",
        "https://xynolog.org/protocol/WorkerActiveJob.json": "specs/src/worker/WorkerActiveJob.json",
        "https://xynolog.org/protocol/WorkerAnswerFormats.json": "specs/src/worker/WorkerAnswerFormats.json",
        "https://xynolog.org/protocol/WorkerChunkPlanCases.json": "specs/src/worker/WorkerChunkPlanCases.json",
        "https://xynolog.org/protocol/WorkerCitationCases.json": "specs/src/worker/WorkerCitationCases.json",
        "https://xynolog.org/protocol/WorkerConfig.json": "specs/src/worker/WorkerConfig.json",
        "https://xynolog.org/protocol/WorkerEngineConfig.json": "specs/src/worker/WorkerEngineConfig.json",
        "https://xynolog.org/protocol/WorkerEngineHealth.json": "specs/src/worker/WorkerEngineHealth.json",
        "https://xynolog.org/protocol/WorkerExtractionCases.json": "specs/src/worker/WorkerExtractionCases.json",
        "https://xynolog.org/protocol/WorkerFailureClassCases.json": "specs/src/worker/WorkerFailureClassCases.json",
        "https://xynolog.org/protocol/WorkerGenerationChoices.json": "specs/src/worker/WorkerGenerationChoices.json",
        "https://xynolog.org/protocol/WorkerHealth.json": "specs/src/worker/WorkerHealth.json",
        "https://xynolog.org/protocol/WorkerKnowledgeBaseConfig.json": "specs/src/worker/WorkerKnowledgeBaseConfig.json",
        "https://xynolog.org/protocol/WorkerKnowledgeBaseHealth.json": "specs/src/worker/WorkerKnowledgeBaseHealth.json",
        "https://xynolog.org/protocol/WorkerMessages.json": "specs/src/worker/WorkerMessages.json",
        "https://xynolog.org/protocol/WorkerModelEngineConfig.json": "specs/src/worker/WorkerModelEngineConfig.json",
        "https://xynolog.org/protocol/WorkerParserCases.json": "specs/src/worker/WorkerParserCases.json",
        "https://xynolog.org/protocol/WorkerPromptCases.json": "specs/src/worker/WorkerPromptCases.json",
        "https://xynolog.org/protocol/WorkerReaderEngineConfig.json": "specs/src/worker/WorkerReaderEngineConfig.json",
    }
)
"""Each schema's file, by its `$id`."""

SCHEMA_IDS: Final[tuple[str, ...]] = tuple(_SCHEMAS)
"""Every schema's `$id`."""

_SDK_SUITE: Final[Mapping[str, str]] = MappingProxyType(
    {
        "attach-gate": "conformance/sdk/wire/attach-gate.json",
        "chunked-stream": "conformance/sdk/wire/chunked-stream.json",
        "content-add-anchored-text": "conformance/sdk/wire/content-add-anchored-text.json",
        "content-add-representation": "conformance/sdk/wire/content-add-representation.json",
        "content-read": "conformance/sdk/wire/content-read.json",
        "content-upload": "conformance/sdk/wire/content-upload.json",
        "content-upload-representations": "conformance/sdk/wire/content-upload-representations.json",
        "conversation-read": "conformance/sdk/wire/conversation-read.json",
        "dedup-window": "conformance/sdk/wire/dedup-window.json",
        "emit-answer-lost": "conformance/sdk/wire/emit-answer-lost.json",
        "emit-budget-renewed": "conformance/sdk/wire/emit-budget-renewed.json",
        "emit-budget-spent": "conformance/sdk/wire/emit-budget-spent.json",
        "emit-counted": "conformance/sdk/wire/emit-counted.json",
        "emit-credential-limit-renewed": "conformance/sdk/wire/emit-credential-limit-renewed.json",
        "emit-credential-refused-twice": "conformance/sdk/wire/emit-credential-refused-twice.json",
        "emit-credential-renewed": "conformance/sdk/wire/emit-credential-renewed.json",
        "emit-keyed": "conformance/sdk/wire/emit-keyed.json",
        "emit-rate-limited": "conformance/sdk/wire/emit-rate-limited.json",
        "emit-refused": "conformance/sdk/wire/emit-refused.json",
        "emit-trace-dropped": "conformance/sdk/wire/emit-trace-dropped.json",
        "emit-uncounted": "conformance/sdk/wire/emit-uncounted.json",
        "failure-codes": "conformance/sdk/wire/failure-codes.json",
        "frame-trace": "conformance/sdk/wire/frame-trace.json",
        "frame-trace-dropped": "conformance/sdk/wire/frame-trace-dropped.json",
        "gateway-operations": "conformance/sdk/wire/gateway-operations.json",
        "given-text-upload": "conformance/sdk/wire/given-text-upload.json",
        "job-cancel-outcomes": "conformance/sdk/wire/job-cancel-outcomes.json",
        "job-create": "conformance/sdk/wire/job-create.json",
        "media-url": "conformance/sdk/wire/media-url.json",
        "message-upload": "conformance/sdk/wire/message-upload.json",
        "message-upload-answer-lost": "conformance/sdk/wire/message-upload-answer-lost.json",
        "number-written": "conformance/sdk/wire/number-written.json",
        "outage": "conformance/sdk/wire/outage.json",
        "overlap-dedup": "conformance/sdk/wire/overlap-dedup.json",
        "passing-across-drop": "conformance/sdk/wire/passing-across-drop.json",
        "passing-across-handoff": "conformance/sdk/wire/passing-across-handoff.json",
        "pending-replies": "conformance/sdk/wire/pending-replies.json",
        "read-unanswered": "conformance/sdk/wire/read-unanswered.json",
        "refused-across-handoff": "conformance/sdk/wire/refused-across-handoff.json",
        "representation-answer-lost": "conformance/sdk/wire/representation-answer-lost.json",
        "representation-refused": "conformance/sdk/wire/representation-refused.json",
        "request-abandoned": "conformance/sdk/wire/request-abandoned.json",
        "request-abandoned-waiting": "conformance/sdk/wire/request-abandoned-waiting.json",
        "request-closed": "conformance/sdk/wire/request-closed.json",
        "request-credential-limit-refused-twice": "conformance/sdk/wire/request-credential-limit-refused-twice.json",
        "request-credential-renewed": "conformance/sdk/wire/request-credential-renewed.json",
        "request-reply": "conformance/sdk/wire/request-reply.json",
        "request-timeout": "conformance/sdk/wire/request-timeout.json",
        "request-unanswerable": "conformance/sdk/wire/request-unanswerable.json",
        "request-unsubscribed": "conformance/sdk/wire/request-unsubscribed.json",
        "resumption": "conformance/sdk/wire/resumption.json",
        "stream-credential-limit-renewed": "conformance/sdk/wire/stream-credential-limit-renewed.json",
        "stream-credential-renewed": "conformance/sdk/wire/stream-credential-renewed.json",
        "stream-rate-limited": "conformance/sdk/wire/stream-rate-limited.json",
        "subscribe-matrix": "conformance/sdk/wire/subscribe-matrix.json",
        "telemetry": "conformance/sdk/wire/telemetry.json",
        "unauthenticated": "conformance/sdk/wire/unauthenticated.json",
        "unreachable": "conformance/sdk/wire/unreachable.json",
        "upload-answer-lost": "conformance/sdk/wire/upload-answer-lost.json",
        "upload-cancelled": "conformance/sdk/wire/upload-cancelled.json",
        "upload-credential-renewed": "conformance/sdk/wire/upload-credential-renewed.json",
        "upload-held-resized": "conformance/sdk/wire/upload-held-resized.json",
        "upload-keyed": "conformance/sdk/wire/upload-keyed.json",
        "upload-progress": "conformance/sdk/wire/upload-progress.json",
        "upload-representations-progress": "conformance/sdk/wire/upload-representations-progress.json",
        "upload-unanswered": "conformance/sdk/wire/upload-unanswered.json",
        "upload-unsized-progress": "conformance/sdk/wire/upload-unsized-progress.json",
        "upload-unsized-unanswered": "conformance/sdk/wire/upload-unsized-unanswered.json",
        "anchored-text-read": "conformance/sdk/live/anchored-text-read.json",
        "body-updated-appends": "conformance/sdk/live/body-updated-appends.json",
        "closed-read": "conformance/sdk/live/closed-read.json",
        "closed-while-fetching": "conformance/sdk/live/closed-while-fetching.json",
        "coalescing": "conformance/sdk/live/coalescing.json",
        "concurrent-observations": "conformance/sdk/live/concurrent-observations.json",
        "disposal": "conformance/sdk/live/disposal.json",
        "failed-is-a-state": "conformance/sdk/live/failed-is-a-state.json",
        "first-observation": "conformance/sdk/live/first-observation.json",
        "first-open": "conformance/sdk/live/first-open.json",
        "fresh": "conformance/sdk/live/fresh.json",
        "generation-retried": "conformance/sdk/live/generation-retried.json",
        "invalidate-empty-key": "conformance/sdk/live/invalidate-empty-key.json",
        "invalidate-while-fetching": "conformance/sdk/live/invalidate-while-fetching.json",
        "invalidation": "conformance/sdk/live/invalidation.json",
        "job-across-drop": "conformance/sdk/live/job-across-drop.json",
        "job-announced": "conformance/sdk/live/job-announced.json",
        "job-asked-to-stop": "conformance/sdk/live/job-asked-to-stop.json",
        "job-cancelled": "conformance/sdk/live/job-cancelled.json",
        "job-cancelled-unheard": "conformance/sdk/live/job-cancelled-unheard.json",
        "job-created": "conformance/sdk/live/job-created.json",
        "job-failed": "conformance/sdk/live/job-failed.json",
        "job-failed-unheard": "conformance/sdk/live/job-failed-unheard.json",
        "job-given-back": "conformance/sdk/live/job-given-back.json",
        "job-let-go": "conformance/sdk/live/job-let-go.json",
        "job-refused-announcement": "conformance/sdk/live/job-refused-announcement.json",
        "keys-are-independent": "conformance/sdk/live/keys-are-independent.json",
        "missed-while-down": "conformance/sdk/live/missed-while-down.json",
        "patch-while-fetching": "conformance/sdk/live/patch-while-fetching.json",
        "reconnect": "conformance/sdk/live/reconnect.json",
        "recorded-before-the-scope": "conformance/sdk/live/recorded-before-the-scope.json",
        "recorded-while-away": "conformance/sdk/live/recorded-while-away.json",
        "recorded-while-down": "conformance/sdk/live/recorded-while-down.json",
        "refresh-failure-keeps-value": "conformance/sdk/live/refresh-failure-keeps-value.json",
        "rehydration": "conformance/sdk/live/rehydration.json",
        "removed": "conformance/sdk/live/removed.json",
        "retry-once": "conformance/sdk/live/retry-once.json",
        "scope-by-observation": "conformance/sdk/live/scope-by-observation.json",
        "second-observation": "conformance/sdk/live/second-observation.json",
        "vocabulary-added": "conformance/sdk/live/vocabulary-added.json",
        "write-while-fetching": "conformance/sdk/live/write-while-fetching.json",
    }
)
"""Each file of the `sdk` suite, by its case."""

SDK_CASES: Final[tuple[str, ...]] = tuple(_SDK_SUITE)
"""Every case of the `sdk` suite, by name."""

_WORKER_SUITE: Final[Mapping[str, str]] = MappingProxyType(
    {
        "announcement-while-held": "conformance/worker/cases/announcement-while-held.json",
        "checkpoint-read": "conformance/worker/cases/checkpoint-read.json",
        "claim-on-announcement": "conformance/worker/cases/claim-on-announcement.json",
        "claim-on-refused-announcement": "conformance/worker/cases/claim-on-refused-announcement.json",
        "claim-on-reopen": "conformance/worker/cases/claim-on-reopen.json",
        "claim-on-start": "conformance/worker/cases/claim-on-start.json",
        "claim-timeout": "conformance/worker/cases/claim-timeout.json",
        "commit-ack-lost": "conformance/worker/cases/commit-ack-lost.json",
        "commit-ack-unreadable": "conformance/worker/cases/commit-ack-unreadable.json",
        "commit-ack-unreadable-twice": "conformance/worker/cases/commit-ack-unreadable-twice.json",
        "commit-acknowledged": "conformance/worker/cases/commit-acknowledged.json",
        "commit-empty": "conformance/worker/cases/commit-empty.json",
        "commit-forbidden": "conformance/worker/cases/commit-forbidden.json",
        "commit-gateway-unavailable": "conformance/worker/cases/commit-gateway-unavailable.json",
        "commit-given-up": "conformance/worker/cases/commit-given-up.json",
        "commit-never-acknowledged": "conformance/worker/cases/commit-never-acknowledged.json",
        "commit-peer-unavailable": "conformance/worker/cases/commit-peer-unavailable.json",
        "commit-refused": "conformance/worker/cases/commit-refused.json",
        "commit-refused-at-last": "conformance/worker/cases/commit-refused-at-last.json",
        "commit-stop-asked": "conformance/worker/cases/commit-stop-asked.json",
        "commit-stopped": "conformance/worker/cases/commit-stopped.json",
        "commit-time-spent": "conformance/worker/cases/commit-time-spent.json",
        "end-not-found": "conformance/worker/cases/end-not-found.json",
        "end-owed": "conformance/worker/cases/end-owed.json",
        "end-refused": "conformance/worker/cases/end-refused.json",
        "end-said-again": "conformance/worker/cases/end-said-again.json",
        "fail": "conformance/worker/cases/fail.json",
        "handover": "conformance/worker/cases/handover.json",
        "held-before": "conformance/worker/cases/held-before.json",
        "job-trace": "conformance/worker/cases/job-trace.json",
        "job-trace-dropped": "conformance/worker/cases/job-trace-dropped.json",
        "job-trace-elsewhere": "conformance/worker/cases/job-trace-elsewhere.json",
        "job-trace-traceless": "conformance/worker/cases/job-trace-traceless.json",
        "job-trace-untraced": "conformance/worker/cases/job-trace-untraced.json",
        "lifecycle": "conformance/worker/cases/lifecycle.json",
        "limits": "conformance/worker/cases/limits.json",
        "malformed-params": "conformance/worker/cases/malformed-params.json",
        "malformed-reply": "conformance/worker/cases/malformed-reply.json",
        "no-longer-held": "conformance/worker/cases/no-longer-held.json",
        "none-pending": "conformance/worker/cases/none-pending.json",
        "not-registered": "conformance/worker/cases/not-registered.json",
        "one-claim-in-flight": "conformance/worker/cases/one-claim-in-flight.json",
        "refusal": "conformance/worker/cases/refusal.json",
        "registration-refused": "conformance/worker/cases/registration-refused.json",
        "resource-job": "conformance/worker/cases/resource-job.json",
        "stall": "conformance/worker/cases/stall.json",
        "stop-asked": "conformance/worker/cases/stop-asked.json",
        "stop-asked-before": "conformance/worker/cases/stop-asked-before.json",
        "stop-missed": "conformance/worker/cases/stop-missed.json",
        "stop-unanswered": "conformance/worker/cases/stop-unanswered.json",
        "stop-while-claiming": "conformance/worker/cases/stop-while-claiming.json",
        "stop-while-ending": "conformance/worker/cases/stop-while-ending.json",
        "stop-while-held": "conformance/worker/cases/stop-while-held.json",
        "stop-while-idle": "conformance/worker/cases/stop-while-idle.json",
        "text-job": "conformance/worker/cases/text-job.json",
        "vitals": "conformance/worker/cases/vitals.json",
    }
)
"""Each file of the `worker` suite, by its case."""

WORKER_CASES: Final[tuple[str, ...]] = tuple(_WORKER_SUITE)
"""Every case of the `worker` suite, by name."""


def annotations_builder_cases(root: Path) -> AnnotationsBuilderCasesTable:
    """`annotations/builder-cases.json`, read as `AnnotationsBuilderCasesTable`."""
    return read_model(root, "specs/src/annotations/builder-cases.json", AnnotationsBuilderCasesTable)


def annotations_id_cases(root: Path) -> AnnotationsIdCasesTable:
    """`annotations/id-cases.json`, read as `AnnotationsIdCasesTable`."""
    return read_model(root, "specs/src/annotations/id-cases.json", AnnotationsIdCasesTable)


def annotations_media_fragment_cases(root: Path) -> AnnotationsMediaFragmentCasesTable:
    """`annotations/media-fragment-cases.json`, read as `AnnotationsMediaFragmentCasesTable`."""
    return read_model(root, "specs/src/annotations/media-fragment-cases.json", AnnotationsMediaFragmentCasesTable)


def annotations_pdf_fragment_cases(root: Path) -> AnnotationsPdfFragmentCasesTable:
    """`annotations/pdf-fragment-cases.json`, read as `AnnotationsPdfFragmentCasesTable`."""
    return read_model(root, "specs/src/annotations/pdf-fragment-cases.json", AnnotationsPdfFragmentCasesTable)


def annotations_pdf_locate_cases(root: Path) -> AnnotationsPdfLocateCasesTable:
    """`annotations/pdf-locate-cases.json`, read as `AnnotationsPdfLocateCasesTable`."""
    return read_model(root, "specs/src/annotations/pdf-locate-cases.json", AnnotationsPdfLocateCasesTable)


def annotations_reader_cases(root: Path) -> AnnotationsReaderCasesTable:
    """`annotations/reader-cases.json`, read as `AnnotationsReaderCasesTable`."""
    return read_model(root, "specs/src/annotations/reader-cases.json", AnnotationsReaderCasesTable)


def annotations_reconcile_cases(root: Path) -> AnnotationsReconcileCasesTable:
    """`annotations/reconcile-cases.json`, read as `AnnotationsReconcileCasesTable`."""
    return read_model(root, "specs/src/annotations/reconcile-cases.json", AnnotationsReconcileCasesTable)


def annotations_region_cases(root: Path) -> AnnotationsRegionCasesTable:
    """`annotations/region-cases.json`, read as `AnnotationsRegionCasesTable`."""
    return read_model(root, "specs/src/annotations/region-cases.json", AnnotationsRegionCasesTable)


def annotations_svg_size_cases(root: Path) -> AnnotationsSvgSizeCasesTable:
    """`annotations/svg-size-cases.json`, read as `AnnotationsSvgSizeCasesTable`."""
    return read_model(root, "specs/src/annotations/svg-size-cases.json", AnnotationsSvgSizeCasesTable)


def annotations_text_under_cases(root: Path) -> AnnotationsTextUnderCasesTable:
    """`annotations/text-under-cases.json`, read as `AnnotationsTextUnderCasesTable`."""
    return read_model(root, "specs/src/annotations/text-under-cases.json", AnnotationsTextUnderCasesTable)


def archivist_accept_cases(root: Path) -> ArchivistAcceptCasesTable:
    """`archivist/accept-cases.json`, read as `ArchivistAcceptCasesTable`."""
    return read_model(root, "specs/src/archivist/accept-cases.json", ArchivistAcceptCasesTable)


def archivist_ask_cases(root: Path) -> ArchivistAskCasesTable:
    """`archivist/ask-cases.json`, read as `ArchivistAskCasesTable`."""
    return read_model(root, "specs/src/archivist/ask-cases.json", ArchivistAskCasesTable)


def archivist_conversation_file_cases(root: Path) -> ArchivistConversationFileCasesTable:
    """`archivist/conversation-file-cases.json`, read as `ArchivistConversationFileCasesTable`."""
    return read_model(root, "specs/src/archivist/conversation-file-cases.json", ArchivistConversationFileCasesTable)


def archivist_default_entity_types(root: Path) -> ArchivistDefaultEntityTypes:
    """`archivist/default-entity-types.json`, read as `ArchivistDefaultEntityTypes`."""
    return read_model(root, "specs/src/archivist/default-entity-types.json", ArchivistDefaultEntityTypes)


def archivist_derived(root: Path) -> ArchivistDerived:
    """`archivist/derived.json`, read as `ArchivistDerived`."""
    return read_model(root, "specs/src/archivist/derived.json", ArchivistDerived)


def archivist_event_rule_cases(root: Path) -> ArchivistEventRuleCasesTable:
    """`archivist/event-rule-cases.json`, read as `ArchivistEventRuleCasesTable`."""
    return read_model(root, "specs/src/archivist/event-rule-cases.json", ArchivistEventRuleCasesTable)


def archivist_example_cases(root: Path) -> ArchivistExampleCasesTable:
    """`archivist/example-cases.json`, read as `ArchivistExampleCasesTable`."""
    return read_model(root, "specs/src/archivist/example-cases.json", ArchivistExampleCasesTable)


def archivist_layout(root: Path) -> ArchivistLayout:
    """`archivist/layout.json`, read as `ArchivistLayout`."""
    return read_model(root, "specs/src/archivist/layout.json", ArchivistLayout)


def archivist_lean_ask_cases(root: Path) -> ArchivistLeanAskCasesTable:
    """`archivist/lean-ask-cases.json`, read as `ArchivistLeanAskCasesTable`."""
    return read_model(root, "specs/src/archivist/lean-ask-cases.json", ArchivistLeanAskCasesTable)


def archivist_lean_event_rule_cases(root: Path) -> ArchivistLeanEventRuleCasesTable:
    """`archivist/lean-event-rule-cases.json`, read as `ArchivistLeanEventRuleCasesTable`."""
    return read_model(root, "specs/src/archivist/lean-event-rule-cases.json", ArchivistLeanEventRuleCasesTable)


def archivist_messages(root: Path) -> ArchivistMessages:
    """`archivist/messages.json`, read as `ArchivistMessages`."""
    return read_model(root, "specs/src/archivist/messages.json", ArchivistMessages)


def archivist_shard_cases(root: Path) -> ArchivistShardCasesTable:
    """`archivist/shard-cases.json`, read as `ArchivistShardCasesTable`."""
    return read_model(root, "specs/src/archivist/shard-cases.json", ArchivistShardCasesTable)


def bus_answer_cases(root: Path) -> BusAnswerCasesTable:
    """`bus/answer-cases.json`, read as `BusAnswerCasesTable`."""
    return read_model(root, "specs/src/bus/answer-cases.json", BusAnswerCasesTable)


def bus_event_id_cases(root: Path) -> BusEventIdCasesTable:
    """`bus/event-id-cases.json`, read as `BusEventIdCasesTable`."""
    return read_model(root, "specs/src/bus/event-id-cases.json", BusEventIdCasesTable)


def bus_frame_cases(root: Path) -> BusFrameCasesTable:
    """`bus/frame-cases.json`, read as `BusFrameCasesTable`."""
    return read_model(root, "specs/src/bus/frame-cases.json", BusFrameCasesTable)


def bus_log_cases(root: Path) -> BusLogCasesTable:
    """`bus/log-cases.json`, read as `BusLogCasesTable`."""
    return read_model(root, "specs/src/bus/log-cases.json", BusLogCasesTable)


def bus_registry(root: Path) -> BusRegistryTable:
    """`bus/registry.json`, read as `BusRegistryTable`."""
    return read_model(root, "specs/src/bus/registry.json", BusRegistryTable)


def bus_reply_bounds(root: Path) -> BusReplyBounds:
    """`bus/reply-bounds.json`, read as `BusReplyBounds`."""
    return read_model(root, "specs/src/bus/reply-bounds.json", BusReplyBounds)


def client_clock_cases(root: Path) -> ClientClockCasesTable:
    """`client/clock-cases.json`, read as `ClientClockCasesTable`."""
    return read_model(root, "specs/src/client/clock-cases.json", ClientClockCasesTable)


def client_connection_states(root: Path) -> ClientConnectionStates:
    """`client/connection-states.json`, read as `ClientConnectionStates`."""
    return read_model(root, "specs/src/client/connection-states.json", ClientConnectionStates)


def client_option_defaults(root: Path) -> ClientOptionDefaults:
    """`client/option-defaults.json`, read as `ClientOptionDefaults`."""
    return read_model(root, "specs/src/client/option-defaults.json", ClientOptionDefaults)


def client_refresh(root: Path) -> ClientRefresh:
    """`client/refresh.json`, read as `ClientRefresh`."""
    return read_model(root, "specs/src/client/refresh.json", ClientRefresh)


def client_registry(root: Path) -> ClientRegistryTable:
    """`client/registry.json`, read as `ClientRegistryTable`."""
    return read_model(root, "specs/src/client/registry.json", ClientRegistryTable)


def client_shape_cases(root: Path) -> ClientShapeCasesTable:
    """`client/shape-cases.json`, read as `ClientShapeCasesTable`."""
    return read_model(root, "specs/src/client/shape-cases.json", ClientShapeCasesTable)


def client_state_units(root: Path) -> ClientStateUnitsTable:
    """`client/state-units.json`, read as `ClientStateUnitsTable`."""
    return read_model(root, "specs/src/client/state-units.json", ClientStateUnitsTable)


def client_surface(root: Path) -> ClientSurfaceTable:
    """`client/surface.json`, read as `ClientSurfaceTable`."""
    return read_model(root, "specs/src/client/surface.json", ClientSurfaceTable)


def client_testing(root: Path) -> ClientTesting:
    """`client/testing.json`, read as `ClientTesting`."""
    return read_model(root, "specs/src/client/testing.json", ClientTesting)


def client_timing(root: Path) -> ClientTimingTable:
    """`client/timing.json`, read as `ClientTimingTable`."""
    return read_model(root, "specs/src/client/timing.json", ClientTimingTable)


def control_cli(root: Path) -> ControlCli:
    """`control/cli.json`, read as `ControlCli`."""
    return read_model(root, "specs/src/control/cli.json", ControlCli)


def control_lean_sequence_cases(root: Path) -> ControlLeanSequenceCasesTable:
    """`control/lean-sequence-cases.json`, read as `ControlLeanSequenceCasesTable`."""
    return read_model(root, "specs/src/control/lean-sequence-cases.json", ControlLeanSequenceCasesTable)


def control_methods(root: Path) -> ControlMethodsTable:
    """`control/methods.json`, read as `ControlMethodsTable`."""
    return read_model(root, "specs/src/control/methods.json", ControlMethodsTable)


def control_request_cases(root: Path) -> ControlRequestCasesTable:
    """`control/request-cases.json`, read as `ControlRequestCasesTable`."""
    return read_model(root, "specs/src/control/request-cases.json", ControlRequestCasesTable)


def control_rpc_codes(root: Path) -> ControlRpcCodes:
    """`control/rpc-codes.json`, read as `ControlRpcCodes`."""
    return read_model(root, "specs/src/control/rpc-codes.json", ControlRpcCodes)


def control_sequence_cases(root: Path) -> ControlSequenceCasesTable:
    """`control/sequence-cases.json`, read as `ControlSequenceCasesTable`."""
    return read_model(root, "specs/src/control/sequence-cases.json", ControlSequenceCasesTable)


def control_service_groups(root: Path) -> ControlServiceGroups:
    """`control/service-groups.json`, read as `ControlServiceGroups`."""
    return read_model(root, "specs/src/control/service-groups.json", ControlServiceGroups)


def dispatcher_messages(root: Path) -> DispatcherMessages:
    """`dispatcher/messages.json`, read as `DispatcherMessages`."""
    return read_model(root, "specs/src/dispatcher/messages.json", DispatcherMessages)


def embedding_requests(root: Path) -> EmbeddingRequests:
    """`embedding/requests.json`, read as `EmbeddingRequests`."""
    return read_model(root, "specs/src/embedding/requests.json", EmbeddingRequests)


def errors_codes(root: Path) -> ErrorsCodes:
    """`errors/codes.json`, read as `ErrorsCodes`."""
    return read_model(root, "specs/src/errors/codes.json", ErrorsCodes)


def follower_follow_cases(root: Path) -> FollowerFollowCasesTable:
    """`follower/follow-cases.json`, read as `FollowerFollowCasesTable`."""
    return read_model(root, "specs/src/follower/follow-cases.json", FollowerFollowCasesTable)


def gateway_media_token(root: Path) -> GatewayMediaToken:
    """`gateway/media-token.json`, read as `GatewayMediaToken`."""
    return read_model(root, "specs/src/gateway/media-token.json", GatewayMediaToken)


def gateway_messages(root: Path) -> GatewayMessages:
    """`gateway/messages.json`, read as `GatewayMessages`."""
    return read_model(root, "specs/src/gateway/messages.json", GatewayMessages)


def gateway_response_headers(root: Path) -> GatewayResponseHeaders:
    """`gateway/response-headers.json`, read as `GatewayResponseHeaders`."""
    return read_model(root, "specs/src/gateway/response-headers.json", GatewayResponseHeaders)


def graph_codec_cases(root: Path) -> GraphCodecCasesTable:
    """`graph/codec-cases.json`, read as `GraphCodecCasesTable`."""
    return read_model(root, "specs/src/graph/codec-cases.json", GraphCodecCasesTable)


def graph_database_cases(root: Path) -> GraphDatabaseCasesTable:
    """`graph/database-cases.json`, read as `GraphDatabaseCasesTable`."""
    return read_model(root, "specs/src/graph/database-cases.json", GraphDatabaseCasesTable)


def graph_schema(root: Path) -> GraphSchema:
    """`graph/schema.json`, read as `GraphSchema`."""
    return read_model(root, "specs/src/graph/schema.json", GraphSchema)


def graph_store_cases(root: Path) -> GraphStoreCasesTable:
    """`graph/store-cases.json`, read as `GraphStoreCasesTable`."""
    return read_model(root, "specs/src/graph/store-cases.json", GraphStoreCasesTable)


def identifiers_kinds(root: Path) -> IdentifiersKinds:
    """`identifiers/kinds.json`, read as `IdentifiersKinds`."""
    return read_model(root, "specs/src/identifiers/kinds.json", IdentifiersKinds)


def identifiers_link_cases(root: Path) -> IdentifiersLinkCasesTable:
    """`identifiers/link-cases.json`, read as `IdentifiersLinkCasesTable`."""
    return read_model(root, "specs/src/identifiers/link-cases.json", IdentifiersLinkCasesTable)


def inference_driver_cases(root: Path) -> InferenceDriverCasesTable:
    """`inference/driver-cases.json`, read as `InferenceDriverCasesTable`."""
    return read_model(root, "specs/src/inference/driver-cases.json", InferenceDriverCasesTable)


def inference_provider_keys(root: Path) -> InferenceProviderKeys:
    """`inference/provider-keys.json`, read as `InferenceProviderKeys`."""
    return read_model(root, "specs/src/inference/provider-keys.json", InferenceProviderKeys)


def jobs_budgets(root: Path) -> JobsBudgets:
    """`jobs/budgets.json`, read as `JobsBudgets`."""
    return read_model(root, "specs/src/jobs/budgets.json", JobsBudgets)


def jobs_filter_cases(root: Path) -> JobsFilterCasesTable:
    """`jobs/filter-cases.json`, read as `JobsFilterCasesTable`."""
    return read_model(root, "specs/src/jobs/filter-cases.json", JobsFilterCasesTable)


def jobs_id_cases(root: Path) -> JobsIdCasesTable:
    """`jobs/id-cases.json`, read as `JobsIdCasesTable`."""
    return read_model(root, "specs/src/jobs/id-cases.json", JobsIdCasesTable)


def jobs_retry_cases(root: Path) -> JobsRetryCasesTable:
    """`jobs/retry-cases.json`, read as `JobsRetryCasesTable`."""
    return read_model(root, "specs/src/jobs/retry-cases.json", JobsRetryCasesTable)


def jobs_storage(root: Path) -> JobsStorage:
    """`jobs/storage.json`, read as `JobsStorage`."""
    return read_model(root, "specs/src/jobs/storage.json", JobsStorage)


def jobs_turn_cases(root: Path) -> JobsTurnCasesTable:
    """`jobs/turn-cases.json`, read as `JobsTurnCasesTable`."""
    return read_model(root, "specs/src/jobs/turn-cases.json", JobsTurnCasesTable)


def json_binary_cases(root: Path) -> JsonBinaryCasesTable:
    """`json/binary-cases.json`, read as `JsonBinaryCasesTable`."""
    return read_model(root, "specs/src/json/binary-cases.json", JsonBinaryCasesTable)


def json_number_cases(root: Path) -> JsonNumberCasesTable:
    """`json/number-cases.json`, read as `JsonNumberCasesTable`."""
    return read_model(root, "specs/src/json/number-cases.json", JsonNumberCasesTable)


def kb_identity_cases(root: Path) -> KbIdentityCasesTable:
    """`kb-identity/cases.json`, read as `KbIdentityCasesTable`."""
    return read_model(root, "specs/src/kb-identity/cases.json", KbIdentityCasesTable)


def librarian_answer_formats(root: Path) -> LibrarianAnswerFormats:
    """`librarian/answer-formats.json`, read as `LibrarianAnswerFormats`."""
    return read_model(root, "specs/src/librarian/answer-formats.json", LibrarianAnswerFormats)


def librarian_derive_views_cases(root: Path) -> LibrarianDeriveViewsCasesTable:
    """`librarian/derive-views-cases.json`, read as `LibrarianDeriveViewsCasesTable`."""
    return read_model(root, "specs/src/librarian/derive-views-cases.json", LibrarianDeriveViewsCasesTable)


def librarian_followed(root: Path) -> LibrarianFollowed:
    """`librarian/followed.json`, read as `LibrarianFollowed`."""
    return read_model(root, "specs/src/librarian/followed.json", LibrarianFollowed)


def librarian_knowledge_graph_cases(root: Path) -> LibrarianKnowledgeGraphCasesTable:
    """`librarian/knowledge-graph-cases.json`, read as `LibrarianKnowledgeGraphCasesTable`."""
    return read_model(root, "specs/src/librarian/knowledge-graph-cases.json", LibrarianKnowledgeGraphCasesTable)


def librarian_messages(root: Path) -> LibrarianMessages:
    """`librarian/messages.json`, read as `LibrarianMessages`."""
    return read_model(root, "specs/src/librarian/messages.json", LibrarianMessages)


def librarian_places(root: Path) -> LibrarianPlaces:
    """`librarian/places.json`, read as `LibrarianPlaces`."""
    return read_model(root, "specs/src/librarian/places.json", LibrarianPlaces)


def librarian_prompt_cases(root: Path) -> LibrarianPromptCasesTable:
    """`librarian/prompt-cases.json`, read as `LibrarianPromptCasesTable`."""
    return read_model(root, "specs/src/librarian/prompt-cases.json", LibrarianPromptCasesTable)


def librarian_reply_cases(root: Path) -> LibrarianReplyCasesTable:
    """`librarian/reply-cases.json`, read as `LibrarianReplyCasesTable`."""
    return read_model(root, "specs/src/librarian/reply-cases.json", LibrarianReplyCasesTable)


def librarian_score_cases(root: Path) -> LibrarianScoreCasesTable:
    """`librarian/score-cases.json`, read as `LibrarianScoreCasesTable`."""
    return read_model(root, "specs/src/librarian/score-cases.json", LibrarianScoreCasesTable)


def librarian_search_cases(root: Path) -> LibrarianSearchCasesTable:
    """`librarian/search-cases.json`, read as `LibrarianSearchCasesTable`."""
    return read_model(root, "specs/src/librarian/search-cases.json", LibrarianSearchCasesTable)


def librarian_window_cases(root: Path) -> LibrarianWindowCasesTable:
    """`librarian/window-cases.json`, read as `LibrarianWindowCasesTable`."""
    return read_model(root, "specs/src/librarian/window-cases.json", LibrarianWindowCasesTable)


def locales_registry(root: Path) -> LocalesRegistryTable:
    """`locales/registry.json`, read as `LocalesRegistryTable`."""
    return read_model(root, "specs/src/locales/registry.json", LocalesRegistryTable)


def locales_tag_cases(root: Path) -> LocalesTagCasesTable:
    """`locales/tag-cases.json`, read as `LocalesTagCasesTable`."""
    return read_model(root, "specs/src/locales/tag-cases.json", LocalesTagCasesTable)


def mcp_tools(root: Path) -> McpTools:
    """`mcp/tools.json`, read as `McpTools`."""
    return read_model(root, "specs/src/mcp/tools.json", McpTools)


def media_types_cases(root: Path) -> MediaTypesCasesTable:
    """`media-types/cases.json`, read as `MediaTypesCasesTable`."""
    return read_model(root, "specs/src/media-types/cases.json", MediaTypesCasesTable)


def media_types_registry(root: Path) -> MediaTypesRegistry:
    """`media-types/registry.json`, read as `MediaTypesRegistry`."""
    return read_model(root, "specs/src/media-types/registry.json", MediaTypesRegistry)


def principals_cases(root: Path) -> PrincipalsCasesTable:
    """`principals/cases.json`, read as `PrincipalsCasesTable`."""
    return read_model(root, "specs/src/principals/cases.json", PrincipalsCasesTable)


def principals_kind_cases(root: Path) -> PrincipalsKindCasesTable:
    """`principals/kind-cases.json`, read as `PrincipalsKindCasesTable`."""
    return read_model(root, "specs/src/principals/kind-cases.json", PrincipalsKindCasesTable)


def principals_naming_cases(root: Path) -> PrincipalsNamingCasesTable:
    """`principals/naming-cases.json`, read as `PrincipalsNamingCasesTable`."""
    return read_model(root, "specs/src/principals/naming-cases.json", PrincipalsNamingCasesTable)


def principals_roles(root: Path) -> PrincipalsRoles:
    """`principals/roles.json`, read as `PrincipalsRoles`."""
    return read_model(root, "specs/src/principals/roles.json", PrincipalsRoles)


def resources_reader_cases(root: Path) -> ResourcesReaderCasesTable:
    """`resources/reader-cases.json`, read as `ResourcesReaderCasesTable`."""
    return read_model(root, "specs/src/resources/reader-cases.json", ResourcesReaderCasesTable)


def retry_cases(root: Path) -> RetryCasesTable:
    """`retry/cases.json`, read as `RetryCasesTable`."""
    return read_model(root, "specs/src/retry/cases.json", RetryCasesTable)


def retry_rules(root: Path) -> RetryRules:
    """`retry/rules.json`, read as `RetryRules`."""
    return read_model(root, "specs/src/retry/rules.json", RetryRules)


def sdk_telemetry_telemetry(root: Path) -> SdkTelemetryTelemetry:
    """`sdk-telemetry/telemetry.json`, read as `SdkTelemetryTelemetry`."""
    return read_model(root, "specs/src/sdk-telemetry/telemetry.json", SdkTelemetryTelemetry)


def service_environment_boot_refusals(root: Path) -> ServiceEnvironmentBootRefusals:
    """`service-environment/boot-refusals.json`, read as `ServiceEnvironmentBootRefusals`."""
    return read_model(root, "specs/src/service-environment/boot-refusals.json", ServiceEnvironmentBootRefusals)


def service_environment_variables(root: Path) -> ServiceEnvironmentVariables:
    """`service-environment/variables.json`, read as `ServiceEnvironmentVariables`."""
    return read_model(root, "specs/src/service-environment/variables.json", ServiceEnvironmentVariables)


def service_telemetry_log_lines(root: Path) -> ServiceTelemetryLogLines:
    """`service-telemetry/log-lines.json`, read as `ServiceTelemetryLogLines`."""
    return read_model(root, "specs/src/service-telemetry/log-lines.json", ServiceTelemetryLogLines)


def service_telemetry_messages(root: Path) -> ServiceTelemetryMessages:
    """`service-telemetry/messages.json`, read as `ServiceTelemetryMessages`."""
    return read_model(root, "specs/src/service-telemetry/messages.json", ServiceTelemetryMessages)


def service_telemetry_telemetry(root: Path) -> ServiceTelemetryTelemetry:
    """`service-telemetry/telemetry.json`, read as `ServiceTelemetryTelemetry`."""
    return read_model(root, "specs/src/service-telemetry/telemetry.json", ServiceTelemetryTelemetry)


def session_cache_cases(root: Path) -> SessionCacheCasesTable:
    """`session/cache-cases.json`, read as `SessionCacheCasesTable`."""
    return read_model(root, "specs/src/session/cache-cases.json", SessionCacheCasesTable)


def session_cases(root: Path) -> SessionCasesTable:
    """`session/cases.json`, read as `SessionCasesTable`."""
    return read_model(root, "specs/src/session/cases.json", SessionCasesTable)


def session_client_assertion_cases(root: Path) -> SessionClientAssertionCasesTable:
    """`session/client-assertion-cases.json`, read as `SessionClientAssertionCasesTable`."""
    return read_model(root, "specs/src/session/client-assertion-cases.json", SessionClientAssertionCasesTable)


def session_gateway_url_cases(root: Path) -> SessionGatewayUrlCasesTable:
    """`session/gateway-url-cases.json`, read as `SessionGatewayUrlCasesTable`."""
    return read_model(root, "specs/src/session/gateway-url-cases.json", SessionGatewayUrlCasesTable)


def session_oauth(root: Path) -> SessionOauth:
    """`session/oauth.json`, read as `SessionOauth`."""
    return read_model(root, "specs/src/session/oauth.json", SessionOauth)


def session_open_resource_cases(root: Path) -> SessionOpenResourceCasesTable:
    """`session/open-resource-cases.json`, read as `SessionOpenResourceCasesTable`."""
    return read_model(root, "specs/src/session/open-resource-cases.json", SessionOpenResourceCasesTable)


def session_persisted_cases(root: Path) -> SessionPersistedCasesTable:
    """`session/persisted-cases.json`, read as `SessionPersistedCasesTable`."""
    return read_model(root, "specs/src/session/persisted-cases.json", SessionPersistedCasesTable)


def session_registry_cases(root: Path) -> SessionRegistryCasesTable:
    """`session/registry-cases.json`, read as `SessionRegistryCasesTable`."""
    return read_model(root, "specs/src/session/registry-cases.json", SessionRegistryCasesTable)


def session_registry_errors_cases(root: Path) -> SessionRegistryErrorsCasesTable:
    """`session/registry-errors-cases.json`, read as `SessionRegistryErrorsCasesTable`."""
    return read_model(root, "specs/src/session/registry-errors-cases.json", SessionRegistryErrorsCasesTable)


def session_stored(root: Path) -> SessionStoredTable:
    """`session/stored.json`, read as `SessionStoredTable`."""
    return read_model(root, "specs/src/session/stored.json", SessionStoredTable)


def sign_in_store_cases(root: Path) -> SignInStoreCasesTable:
    """`sign-in-store/cases.json`, read as `SignInStoreCasesTable`."""
    return read_model(root, "specs/src/sign-in-store/cases.json", SignInStoreCasesTable)


def sign_in_store_names(root: Path) -> SignInStoreNames:
    """`sign-in-store/names.json`, read as `SignInStoreNames`."""
    return read_model(root, "specs/src/sign-in-store/names.json", SignInStoreNames)


def sign_in_store_owner_only(root: Path) -> SignInStoreOwnerOnly:
    """`sign-in-store/owner-only.json`, read as `SignInStoreOwnerOnly`."""
    return read_model(root, "specs/src/sign-in-store/owner-only.json", SignInStoreOwnerOnly)


def smelter_applied(root: Path) -> SmelterApplied:
    """`smelter/applied.json`, read as `SmelterApplied`."""
    return read_model(root, "specs/src/smelter/applied.json", SmelterApplied)


def smelter_messages(root: Path) -> SmelterMessages:
    """`smelter/messages.json`, read as `SmelterMessages`."""
    return read_model(root, "specs/src/smelter/messages.json", SmelterMessages)


def smelter_reconcile_cases(root: Path) -> SmelterReconcileCasesTable:
    """`smelter/reconcile-cases.json`, read as `SmelterReconcileCasesTable`."""
    return read_model(root, "specs/src/smelter/reconcile-cases.json", SmelterReconcileCasesTable)


def stack_cases(root: Path) -> StackCasesTable:
    """`stack/cases.json`, read as `StackCasesTable`."""
    return read_model(root, "specs/src/stack/cases.json", StackCasesTable)


def steward_followed(root: Path) -> StewardFollowed:
    """`steward/followed.json`, read as `StewardFollowed`."""
    return read_model(root, "specs/src/steward/followed.json", StewardFollowed)


def steward_id_cases(root: Path) -> StewardIdCasesTable:
    """`steward/id-cases.json`, read as `StewardIdCasesTable`."""
    return read_model(root, "specs/src/steward/id-cases.json", StewardIdCasesTable)


def steward_look_cases(root: Path) -> StewardLookCasesTable:
    """`steward/look-cases.json`, read as `StewardLookCasesTable`."""
    return read_model(root, "specs/src/steward/look-cases.json", StewardLookCasesTable)


def steward_pause_cases(root: Path) -> StewardPauseCasesTable:
    """`steward/pause-cases.json`, read as `StewardPauseCasesTable`."""
    return read_model(root, "specs/src/steward/pause-cases.json", StewardPauseCasesTable)


def steward_rule_cases(root: Path) -> StewardRuleCasesTable:
    """`steward/rule-cases.json`, read as `StewardRuleCasesTable`."""
    return read_model(root, "specs/src/steward/rule-cases.json", StewardRuleCasesTable)


def steward_rules(root: Path) -> StewardRules:
    """`steward/rules.json`, read as `StewardRules`."""
    return read_model(root, "specs/src/steward/rules.json", StewardRules)


def steward_words(root: Path) -> StewardWords:
    """`steward/words.json`, read as `StewardWords`."""
    return read_model(root, "specs/src/steward/words.json", StewardWords)


def text_anchored_text_cases(root: Path) -> TextAnchoredTextCasesTable:
    """`text/anchored-text-cases.json`, read as `TextAnchoredTextCasesTable`."""
    return read_model(root, "specs/src/text/anchored-text-cases.json", TextAnchoredTextCasesTable)


def text_chunk_cases(root: Path) -> TextChunkCasesTable:
    """`text/chunk-cases.json`, read as `TextChunkCasesTable`."""
    return read_model(root, "specs/src/text/chunk-cases.json", TextChunkCasesTable)


def text_decode_cases(root: Path) -> TextDecodeCasesTable:
    """`text/decode-cases.json`, read as `TextDecodeCasesTable`."""
    return read_model(root, "specs/src/text/decode-cases.json", TextDecodeCasesTable)


def text_encoding_cases(root: Path) -> TextEncodingCasesTable:
    """`text/encoding-cases.json`, read as `TextEncodingCasesTable`."""
    return read_model(root, "specs/src/text/encoding-cases.json", TextEncodingCasesTable)


def text_offset_cases(root: Path) -> TextOffsetCasesTable:
    """`text/offset-cases.json`, read as `TextOffsetCasesTable`."""
    return read_model(root, "specs/src/text/offset-cases.json", TextOffsetCasesTable)


def text_unpack_cases(root: Path) -> TextUnpackCasesTable:
    """`text/unpack-cases.json`, read as `TextUnpackCasesTable`."""
    return read_model(root, "specs/src/text/unpack-cases.json", TextUnpackCasesTable)


def vectors_payload_cases(root: Path) -> VectorsPayloadCasesTable:
    """`vectors/payload-cases.json`, read as `VectorsPayloadCasesTable`."""
    return read_model(root, "specs/src/vectors/payload-cases.json", VectorsPayloadCasesTable)


def vectors_store_cases(root: Path) -> VectorsStoreCasesTable:
    """`vectors/store-cases.json`, read as `VectorsStoreCasesTable`."""
    return read_model(root, "specs/src/vectors/store-cases.json", VectorsStoreCasesTable)


def vectors_token_cases(root: Path) -> VectorsTokenCasesTable:
    """`vectors/token-cases.json`, read as `VectorsTokenCasesTable`."""
    return read_model(root, "specs/src/vectors/token-cases.json", VectorsTokenCasesTable)


def weaver_fold_cases(root: Path) -> WeaverFoldCasesTable:
    """`weaver/fold-cases.json`, read as `WeaverFoldCasesTable`."""
    return read_model(root, "specs/src/weaver/fold-cases.json", WeaverFoldCasesTable)


def weaver_folded(root: Path) -> WeaverFolded:
    """`weaver/folded.json`, read as `WeaverFolded`."""
    return read_model(root, "specs/src/weaver/folded.json", WeaverFolded)


def weaver_messages(root: Path) -> WeaverMessages:
    """`weaver/messages.json`, read as `WeaverMessages`."""
    return read_model(root, "specs/src/weaver/messages.json", WeaverMessages)


def worker_answer_formats(root: Path) -> WorkerAnswerFormats:
    """`worker/answer-formats.json`, read as `WorkerAnswerFormats`."""
    return read_model(root, "specs/src/worker/answer-formats.json", WorkerAnswerFormats)


def worker_chunk_plan_cases(root: Path) -> WorkerChunkPlanCasesTable:
    """`worker/chunk-plan-cases.json`, read as `WorkerChunkPlanCasesTable`."""
    return read_model(root, "specs/src/worker/chunk-plan-cases.json", WorkerChunkPlanCasesTable)


def worker_citation_cases(root: Path) -> WorkerCitationCasesTable:
    """`worker/citation-cases.json`, read as `WorkerCitationCasesTable`."""
    return read_model(root, "specs/src/worker/citation-cases.json", WorkerCitationCasesTable)


def worker_extraction_cases(root: Path) -> WorkerExtractionCasesTable:
    """`worker/extraction-cases.json`, read as `WorkerExtractionCasesTable`."""
    return read_model(root, "specs/src/worker/extraction-cases.json", WorkerExtractionCasesTable)


def worker_failure_class_cases(root: Path) -> WorkerFailureClassCasesTable:
    """`worker/failure-class-cases.json`, read as `WorkerFailureClassCasesTable`."""
    return read_model(root, "specs/src/worker/failure-class-cases.json", WorkerFailureClassCasesTable)


def worker_generation_choices(root: Path) -> WorkerGenerationChoices:
    """`worker/generation-choices.json`, read as `WorkerGenerationChoices`."""
    return read_model(root, "specs/src/worker/generation-choices.json", WorkerGenerationChoices)


def worker_messages(root: Path) -> WorkerMessages:
    """`worker/messages.json`, read as `WorkerMessages`."""
    return read_model(root, "specs/src/worker/messages.json", WorkerMessages)


def worker_parser_cases(root: Path) -> WorkerParserCasesTable:
    """`worker/parser-cases.json`, read as `WorkerParserCasesTable`."""
    return read_model(root, "specs/src/worker/parser-cases.json", WorkerParserCasesTable)


def worker_prompt_cases(root: Path) -> WorkerPromptCasesTable:
    """`worker/prompt-cases.json`, read as `WorkerPromptCasesTable`."""
    return read_model(root, "specs/src/worker/prompt-cases.json", WorkerPromptCasesTable)


def schema(root: Path, schema_id: str) -> JsonValue:
    """The schema whose `$id` is `schema_id`, as the JSON it is."""
    return read_json(root, _SCHEMAS[schema_id])


def openapi(root: Path) -> JsonValue:
    """`openapi.json`, bundled as one file, as the JSON it is."""
    return read_json(root, "specs/openapi.json")


def archivist_openapi(root: Path) -> JsonValue:
    """`archivist/openapi.json`, bundled as one file, as the JSON it is."""
    return read_json(root, "specs/archivist.openapi.json")


def sdk_suite(root: Path) -> Mapping[str, JsonValue]:
    """Each case of the conformance corpus's `sdk` suite, by its name, as the JSON it is."""
    return read_cases(root, _SDK_SUITE)


def worker_suite(root: Path) -> Mapping[str, JsonValue]:
    """Each case of the conformance corpus's `worker` suite, by its name, as the JSON it is."""
    return read_cases(root, _WORKER_SUITE)


TABLES: Final[Mapping[str, Callable[[Path], WireModel]]] = MappingProxyType(
    {
        "annotations_builder_cases": annotations_builder_cases,
        "annotations_id_cases": annotations_id_cases,
        "annotations_media_fragment_cases": annotations_media_fragment_cases,
        "annotations_pdf_fragment_cases": annotations_pdf_fragment_cases,
        "annotations_pdf_locate_cases": annotations_pdf_locate_cases,
        "annotations_reader_cases": annotations_reader_cases,
        "annotations_reconcile_cases": annotations_reconcile_cases,
        "annotations_region_cases": annotations_region_cases,
        "annotations_svg_size_cases": annotations_svg_size_cases,
        "annotations_text_under_cases": annotations_text_under_cases,
        "archivist_accept_cases": archivist_accept_cases,
        "archivist_ask_cases": archivist_ask_cases,
        "archivist_conversation_file_cases": archivist_conversation_file_cases,
        "archivist_default_entity_types": archivist_default_entity_types,
        "archivist_derived": archivist_derived,
        "archivist_event_rule_cases": archivist_event_rule_cases,
        "archivist_example_cases": archivist_example_cases,
        "archivist_layout": archivist_layout,
        "archivist_lean_ask_cases": archivist_lean_ask_cases,
        "archivist_lean_event_rule_cases": archivist_lean_event_rule_cases,
        "archivist_messages": archivist_messages,
        "archivist_shard_cases": archivist_shard_cases,
        "bus_answer_cases": bus_answer_cases,
        "bus_event_id_cases": bus_event_id_cases,
        "bus_frame_cases": bus_frame_cases,
        "bus_log_cases": bus_log_cases,
        "bus_registry": bus_registry,
        "bus_reply_bounds": bus_reply_bounds,
        "client_clock_cases": client_clock_cases,
        "client_connection_states": client_connection_states,
        "client_option_defaults": client_option_defaults,
        "client_refresh": client_refresh,
        "client_registry": client_registry,
        "client_shape_cases": client_shape_cases,
        "client_state_units": client_state_units,
        "client_surface": client_surface,
        "client_testing": client_testing,
        "client_timing": client_timing,
        "control_cli": control_cli,
        "control_lean_sequence_cases": control_lean_sequence_cases,
        "control_methods": control_methods,
        "control_request_cases": control_request_cases,
        "control_rpc_codes": control_rpc_codes,
        "control_sequence_cases": control_sequence_cases,
        "control_service_groups": control_service_groups,
        "dispatcher_messages": dispatcher_messages,
        "embedding_requests": embedding_requests,
        "errors_codes": errors_codes,
        "follower_follow_cases": follower_follow_cases,
        "gateway_media_token": gateway_media_token,
        "gateway_messages": gateway_messages,
        "gateway_response_headers": gateway_response_headers,
        "graph_codec_cases": graph_codec_cases,
        "graph_database_cases": graph_database_cases,
        "graph_schema": graph_schema,
        "graph_store_cases": graph_store_cases,
        "identifiers_kinds": identifiers_kinds,
        "identifiers_link_cases": identifiers_link_cases,
        "inference_driver_cases": inference_driver_cases,
        "inference_provider_keys": inference_provider_keys,
        "jobs_budgets": jobs_budgets,
        "jobs_filter_cases": jobs_filter_cases,
        "jobs_id_cases": jobs_id_cases,
        "jobs_retry_cases": jobs_retry_cases,
        "jobs_storage": jobs_storage,
        "jobs_turn_cases": jobs_turn_cases,
        "json_binary_cases": json_binary_cases,
        "json_number_cases": json_number_cases,
        "kb_identity_cases": kb_identity_cases,
        "librarian_answer_formats": librarian_answer_formats,
        "librarian_derive_views_cases": librarian_derive_views_cases,
        "librarian_followed": librarian_followed,
        "librarian_knowledge_graph_cases": librarian_knowledge_graph_cases,
        "librarian_messages": librarian_messages,
        "librarian_places": librarian_places,
        "librarian_prompt_cases": librarian_prompt_cases,
        "librarian_reply_cases": librarian_reply_cases,
        "librarian_score_cases": librarian_score_cases,
        "librarian_search_cases": librarian_search_cases,
        "librarian_window_cases": librarian_window_cases,
        "locales_registry": locales_registry,
        "locales_tag_cases": locales_tag_cases,
        "mcp_tools": mcp_tools,
        "media_types_cases": media_types_cases,
        "media_types_registry": media_types_registry,
        "principals_cases": principals_cases,
        "principals_kind_cases": principals_kind_cases,
        "principals_naming_cases": principals_naming_cases,
        "principals_roles": principals_roles,
        "resources_reader_cases": resources_reader_cases,
        "retry_cases": retry_cases,
        "retry_rules": retry_rules,
        "sdk_telemetry_telemetry": sdk_telemetry_telemetry,
        "service_environment_boot_refusals": service_environment_boot_refusals,
        "service_environment_variables": service_environment_variables,
        "service_telemetry_log_lines": service_telemetry_log_lines,
        "service_telemetry_messages": service_telemetry_messages,
        "service_telemetry_telemetry": service_telemetry_telemetry,
        "session_cache_cases": session_cache_cases,
        "session_cases": session_cases,
        "session_client_assertion_cases": session_client_assertion_cases,
        "session_gateway_url_cases": session_gateway_url_cases,
        "session_oauth": session_oauth,
        "session_open_resource_cases": session_open_resource_cases,
        "session_persisted_cases": session_persisted_cases,
        "session_registry_cases": session_registry_cases,
        "session_registry_errors_cases": session_registry_errors_cases,
        "session_stored": session_stored,
        "sign_in_store_cases": sign_in_store_cases,
        "sign_in_store_names": sign_in_store_names,
        "sign_in_store_owner_only": sign_in_store_owner_only,
        "smelter_applied": smelter_applied,
        "smelter_messages": smelter_messages,
        "smelter_reconcile_cases": smelter_reconcile_cases,
        "stack_cases": stack_cases,
        "steward_followed": steward_followed,
        "steward_id_cases": steward_id_cases,
        "steward_look_cases": steward_look_cases,
        "steward_pause_cases": steward_pause_cases,
        "steward_rule_cases": steward_rule_cases,
        "steward_rules": steward_rules,
        "steward_words": steward_words,
        "text_anchored_text_cases": text_anchored_text_cases,
        "text_chunk_cases": text_chunk_cases,
        "text_decode_cases": text_decode_cases,
        "text_encoding_cases": text_encoding_cases,
        "text_offset_cases": text_offset_cases,
        "text_unpack_cases": text_unpack_cases,
        "vectors_payload_cases": vectors_payload_cases,
        "vectors_store_cases": vectors_store_cases,
        "vectors_token_cases": vectors_token_cases,
        "weaver_fold_cases": weaver_fold_cases,
        "weaver_folded": weaver_folded,
        "weaver_messages": weaver_messages,
        "worker_answer_formats": worker_answer_formats,
        "worker_chunk_plan_cases": worker_chunk_plan_cases,
        "worker_citation_cases": worker_citation_cases,
        "worker_extraction_cases": worker_extraction_cases,
        "worker_failure_class_cases": worker_failure_class_cases,
        "worker_generation_choices": worker_generation_choices,
        "worker_messages": worker_messages,
        "worker_parser_cases": worker_parser_cases,
        "worker_prompt_cases": worker_prompt_cases,
    }
)
"""Every table's function, by the table's model's name."""
