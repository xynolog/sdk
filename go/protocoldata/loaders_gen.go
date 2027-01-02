// Code generated from the catalog of Protocol's printed tree — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/loaders/go.ml)

package protocoldata

import (
	"encoding/json"

	"github.com/xynolog/sdk/go/api"
)

// Table is a table of Protocol's: its type's name, and its loader, which
// reads it as that type.
type Table struct {
	Name string
	Load func(string) any
}

// Tables is every table of Protocol's, in its model's order.
var Tables = []Table{
	{Name: "AnnotationsBuilderCases", Load: untyped(LoadAnnotationsBuilderCases)},
	{Name: "AnnotationsIdCases", Load: untyped(LoadAnnotationsIdCases)},
	{Name: "AnnotationsMediaFragmentCases", Load: untyped(LoadAnnotationsMediaFragmentCases)},
	{Name: "AnnotationsPdfFragmentCases", Load: untyped(LoadAnnotationsPdfFragmentCases)},
	{Name: "AnnotationsPdfLocateCases", Load: untyped(LoadAnnotationsPdfLocateCases)},
	{Name: "AnnotationsReaderCases", Load: untyped(LoadAnnotationsReaderCases)},
	{Name: "AnnotationsReconcileCases", Load: untyped(LoadAnnotationsReconcileCases)},
	{Name: "AnnotationsRegionCases", Load: untyped(LoadAnnotationsRegionCases)},
	{Name: "AnnotationsSvgSizeCases", Load: untyped(LoadAnnotationsSvgSizeCases)},
	{Name: "AnnotationsTextUnderCases", Load: untyped(LoadAnnotationsTextUnderCases)},
	{Name: "ArchivistAcceptCases", Load: untyped(LoadArchivistAcceptCases)},
	{Name: "ArchivistAskCases", Load: untyped(LoadArchivistAskCases)},
	{Name: "ArchivistConversationFileCases", Load: untyped(LoadArchivistConversationFileCases)},
	{Name: "ArchivistDefaultEntityTypes", Load: untyped(LoadArchivistDefaultEntityTypes)},
	{Name: "ArchivistDerived", Load: untyped(LoadArchivistDerived)},
	{Name: "ArchivistEventRuleCases", Load: untyped(LoadArchivistEventRuleCases)},
	{Name: "ArchivistExampleCases", Load: untyped(LoadArchivistExampleCases)},
	{Name: "ArchivistLayout", Load: untyped(LoadArchivistLayout)},
	{Name: "ArchivistLeanAskCases", Load: untyped(LoadArchivistLeanAskCases)},
	{Name: "ArchivistLeanEventRuleCases", Load: untyped(LoadArchivistLeanEventRuleCases)},
	{Name: "ArchivistMessages", Load: untyped(LoadArchivistMessages)},
	{Name: "ArchivistShardCases", Load: untyped(LoadArchivistShardCases)},
	{Name: "BusAnswerCases", Load: untyped(LoadBusAnswerCases)},
	{Name: "BusEventIdCases", Load: untyped(LoadBusEventIdCases)},
	{Name: "BusFrameCases", Load: untyped(LoadBusFrameCases)},
	{Name: "BusLogCases", Load: untyped(LoadBusLogCases)},
	{Name: "BusRegistry", Load: untyped(LoadBusRegistry)},
	{Name: "BusReplyBounds", Load: untyped(LoadBusReplyBounds)},
	{Name: "ClientClockCases", Load: untyped(LoadClientClockCases)},
	{Name: "ClientConnectionStates", Load: untyped(LoadClientConnectionStates)},
	{Name: "ClientOptionDefaults", Load: untyped(LoadClientOptionDefaults)},
	{Name: "ClientRefresh", Load: untyped(LoadClientRefresh)},
	{Name: "ClientRegistry", Load: untyped(LoadClientRegistry)},
	{Name: "ClientShapeCases", Load: untyped(LoadClientShapeCases)},
	{Name: "ClientStateUnits", Load: untyped(LoadClientStateUnits)},
	{Name: "ClientSurface", Load: untyped(LoadClientSurface)},
	{Name: "ClientTesting", Load: untyped(LoadClientTesting)},
	{Name: "ClientTiming", Load: untyped(LoadClientTiming)},
	{Name: "ControlCli", Load: untyped(LoadControlCli)},
	{Name: "ControlLeanSequenceCases", Load: untyped(LoadControlLeanSequenceCases)},
	{Name: "ControlMethods", Load: untyped(LoadControlMethods)},
	{Name: "ControlRequestCases", Load: untyped(LoadControlRequestCases)},
	{Name: "ControlRpcCodes", Load: untyped(LoadControlRpcCodes)},
	{Name: "ControlSequenceCases", Load: untyped(LoadControlSequenceCases)},
	{Name: "ControlServiceGroups", Load: untyped(LoadControlServiceGroups)},
	{Name: "DispatcherMessages", Load: untyped(LoadDispatcherMessages)},
	{Name: "EmbeddingRequests", Load: untyped(LoadEmbeddingRequests)},
	{Name: "ErrorsCodes", Load: untyped(LoadErrorsCodes)},
	{Name: "FollowerFollowCases", Load: untyped(LoadFollowerFollowCases)},
	{Name: "GatewayMediaToken", Load: untyped(LoadGatewayMediaToken)},
	{Name: "GatewayMessages", Load: untyped(LoadGatewayMessages)},
	{Name: "GatewayResponseHeaders", Load: untyped(LoadGatewayResponseHeaders)},
	{Name: "GraphCodecCases", Load: untyped(LoadGraphCodecCases)},
	{Name: "GraphDatabaseCases", Load: untyped(LoadGraphDatabaseCases)},
	{Name: "GraphSchema", Load: untyped(LoadGraphSchema)},
	{Name: "GraphStoreCases", Load: untyped(LoadGraphStoreCases)},
	{Name: "IdentifiersKinds", Load: untyped(LoadIdentifiersKinds)},
	{Name: "IdentifiersLinkCases", Load: untyped(LoadIdentifiersLinkCases)},
	{Name: "InferenceDriverCases", Load: untyped(LoadInferenceDriverCases)},
	{Name: "InferenceProviderKeys", Load: untyped(LoadInferenceProviderKeys)},
	{Name: "JobsBudgets", Load: untyped(LoadJobsBudgets)},
	{Name: "JobsFilterCases", Load: untyped(LoadJobsFilterCases)},
	{Name: "JobsIdCases", Load: untyped(LoadJobsIdCases)},
	{Name: "JobsRetryCases", Load: untyped(LoadJobsRetryCases)},
	{Name: "JobsStorage", Load: untyped(LoadJobsStorage)},
	{Name: "JobsTurnCases", Load: untyped(LoadJobsTurnCases)},
	{Name: "JsonBinaryCases", Load: untyped(LoadJsonBinaryCases)},
	{Name: "JsonNumberCases", Load: untyped(LoadJsonNumberCases)},
	{Name: "KbIdentityCases", Load: untyped(LoadKbIdentityCases)},
	{Name: "LibrarianAnswerFormats", Load: untyped(LoadLibrarianAnswerFormats)},
	{Name: "LibrarianDeriveViewsCases", Load: untyped(LoadLibrarianDeriveViewsCases)},
	{Name: "LibrarianFollowed", Load: untyped(LoadLibrarianFollowed)},
	{Name: "LibrarianKnowledgeGraphCases", Load: untyped(LoadLibrarianKnowledgeGraphCases)},
	{Name: "LibrarianMessages", Load: untyped(LoadLibrarianMessages)},
	{Name: "LibrarianPlaces", Load: untyped(LoadLibrarianPlaces)},
	{Name: "LibrarianPromptCases", Load: untyped(LoadLibrarianPromptCases)},
	{Name: "LibrarianReplyCases", Load: untyped(LoadLibrarianReplyCases)},
	{Name: "LibrarianScoreCases", Load: untyped(LoadLibrarianScoreCases)},
	{Name: "LibrarianSearchCases", Load: untyped(LoadLibrarianSearchCases)},
	{Name: "LibrarianWindowCases", Load: untyped(LoadLibrarianWindowCases)},
	{Name: "LocalesRegistry", Load: untyped(LoadLocalesRegistry)},
	{Name: "LocalesTagCases", Load: untyped(LoadLocalesTagCases)},
	{Name: "McpTools", Load: untyped(LoadMcpTools)},
	{Name: "MediaTypesCases", Load: untyped(LoadMediaTypesCases)},
	{Name: "MediaTypesRegistry", Load: untyped(LoadMediaTypesRegistry)},
	{Name: "PrincipalsCases", Load: untyped(LoadPrincipalsCases)},
	{Name: "PrincipalsKindCases", Load: untyped(LoadPrincipalsKindCases)},
	{Name: "PrincipalsNamingCases", Load: untyped(LoadPrincipalsNamingCases)},
	{Name: "PrincipalsRoles", Load: untyped(LoadPrincipalsRoles)},
	{Name: "ResourcesReaderCases", Load: untyped(LoadResourcesReaderCases)},
	{Name: "RetryCases", Load: untyped(LoadRetryCases)},
	{Name: "RetryRules", Load: untyped(LoadRetryRules)},
	{Name: "SdkTelemetryTelemetry", Load: untyped(LoadSdkTelemetryTelemetry)},
	{Name: "ServiceEnvironmentBootRefusals", Load: untyped(LoadServiceEnvironmentBootRefusals)},
	{Name: "ServiceEnvironmentVariables", Load: untyped(LoadServiceEnvironmentVariables)},
	{Name: "ServiceTelemetryLogLines", Load: untyped(LoadServiceTelemetryLogLines)},
	{Name: "ServiceTelemetryMessages", Load: untyped(LoadServiceTelemetryMessages)},
	{Name: "ServiceTelemetryTelemetry", Load: untyped(LoadServiceTelemetryTelemetry)},
	{Name: "SessionCacheCases", Load: untyped(LoadSessionCacheCases)},
	{Name: "SessionCases", Load: untyped(LoadSessionCases)},
	{Name: "SessionClientAssertionCases", Load: untyped(LoadSessionClientAssertionCases)},
	{Name: "SessionGatewayUrlCases", Load: untyped(LoadSessionGatewayUrlCases)},
	{Name: "SessionOauth", Load: untyped(LoadSessionOauth)},
	{Name: "SessionOpenResourceCases", Load: untyped(LoadSessionOpenResourceCases)},
	{Name: "SessionPersistedCases", Load: untyped(LoadSessionPersistedCases)},
	{Name: "SessionRegistryCases", Load: untyped(LoadSessionRegistryCases)},
	{Name: "SessionRegistryErrorsCases", Load: untyped(LoadSessionRegistryErrorsCases)},
	{Name: "SessionStored", Load: untyped(LoadSessionStored)},
	{Name: "SignInStoreCases", Load: untyped(LoadSignInStoreCases)},
	{Name: "SignInStoreNames", Load: untyped(LoadSignInStoreNames)},
	{Name: "SignInStoreOwnerOnly", Load: untyped(LoadSignInStoreOwnerOnly)},
	{Name: "SmelterApplied", Load: untyped(LoadSmelterApplied)},
	{Name: "SmelterMessages", Load: untyped(LoadSmelterMessages)},
	{Name: "SmelterReconcileCases", Load: untyped(LoadSmelterReconcileCases)},
	{Name: "StackCases", Load: untyped(LoadStackCases)},
	{Name: "StewardFollowed", Load: untyped(LoadStewardFollowed)},
	{Name: "StewardIdCases", Load: untyped(LoadStewardIdCases)},
	{Name: "StewardLookCases", Load: untyped(LoadStewardLookCases)},
	{Name: "StewardPauseCases", Load: untyped(LoadStewardPauseCases)},
	{Name: "StewardRuleCases", Load: untyped(LoadStewardRuleCases)},
	{Name: "StewardRules", Load: untyped(LoadStewardRules)},
	{Name: "StewardWords", Load: untyped(LoadStewardWords)},
	{Name: "TextAnchoredTextCases", Load: untyped(LoadTextAnchoredTextCases)},
	{Name: "TextChunkCases", Load: untyped(LoadTextChunkCases)},
	{Name: "TextDecodeCases", Load: untyped(LoadTextDecodeCases)},
	{Name: "TextEncodingCases", Load: untyped(LoadTextEncodingCases)},
	{Name: "TextOffsetCases", Load: untyped(LoadTextOffsetCases)},
	{Name: "TextUnpackCases", Load: untyped(LoadTextUnpackCases)},
	{Name: "VectorsPayloadCases", Load: untyped(LoadVectorsPayloadCases)},
	{Name: "VectorsStoreCases", Load: untyped(LoadVectorsStoreCases)},
	{Name: "VectorsTokenCases", Load: untyped(LoadVectorsTokenCases)},
	{Name: "WeaverFoldCases", Load: untyped(LoadWeaverFoldCases)},
	{Name: "WeaverFolded", Load: untyped(LoadWeaverFolded)},
	{Name: "WeaverMessages", Load: untyped(LoadWeaverMessages)},
	{Name: "WorkerAnswerFormats", Load: untyped(LoadWorkerAnswerFormats)},
	{Name: "WorkerChunkPlanCases", Load: untyped(LoadWorkerChunkPlanCases)},
	{Name: "WorkerCitationCases", Load: untyped(LoadWorkerCitationCases)},
	{Name: "WorkerExtractionCases", Load: untyped(LoadWorkerExtractionCases)},
	{Name: "WorkerFailureClassCases", Load: untyped(LoadWorkerFailureClassCases)},
	{Name: "WorkerGenerationChoices", Load: untyped(LoadWorkerGenerationChoices)},
	{Name: "WorkerMessages", Load: untyped(LoadWorkerMessages)},
	{Name: "WorkerParserCases", Load: untyped(LoadWorkerParserCases)},
	{Name: "WorkerPromptCases", Load: untyped(LoadWorkerPromptCases)},
}

// LoadAnnotationsBuilderCases is specs/src/annotations/builder-cases.json of
// the tree laid at root.
func LoadAnnotationsBuilderCases(root string) AnnotationsBuilderCases {
	return load[AnnotationsBuilderCases](root, "specs/src/annotations/builder-cases.json")
}

// LoadAnnotationsIdCases is specs/src/annotations/id-cases.json of the tree
// laid at root.
func LoadAnnotationsIdCases(root string) AnnotationsIdCases {
	return load[AnnotationsIdCases](root, "specs/src/annotations/id-cases.json")
}

// LoadAnnotationsMediaFragmentCases is
// specs/src/annotations/media-fragment-cases.json of the tree laid at root.
func LoadAnnotationsMediaFragmentCases(root string) AnnotationsMediaFragmentCases {
	return load[AnnotationsMediaFragmentCases](root, "specs/src/annotations/media-fragment-cases.json")
}

// LoadAnnotationsPdfFragmentCases is
// specs/src/annotations/pdf-fragment-cases.json of the tree laid at root.
func LoadAnnotationsPdfFragmentCases(root string) AnnotationsPdfFragmentCases {
	return load[AnnotationsPdfFragmentCases](root, "specs/src/annotations/pdf-fragment-cases.json")
}

// LoadAnnotationsPdfLocateCases is
// specs/src/annotations/pdf-locate-cases.json of the tree laid at root.
func LoadAnnotationsPdfLocateCases(root string) AnnotationsPdfLocateCases {
	return load[AnnotationsPdfLocateCases](root, "specs/src/annotations/pdf-locate-cases.json")
}

// LoadAnnotationsReaderCases is specs/src/annotations/reader-cases.json of
// the tree laid at root.
func LoadAnnotationsReaderCases(root string) AnnotationsReaderCases {
	return load[AnnotationsReaderCases](root, "specs/src/annotations/reader-cases.json")
}

// LoadAnnotationsReconcileCases is specs/src/annotations/reconcile-cases.json
// of the tree laid at root.
func LoadAnnotationsReconcileCases(root string) AnnotationsReconcileCases {
	return load[AnnotationsReconcileCases](root, "specs/src/annotations/reconcile-cases.json")
}

// LoadAnnotationsRegionCases is specs/src/annotations/region-cases.json of
// the tree laid at root.
func LoadAnnotationsRegionCases(root string) AnnotationsRegionCases {
	return load[AnnotationsRegionCases](root, "specs/src/annotations/region-cases.json")
}

// LoadAnnotationsSvgSizeCases is specs/src/annotations/svg-size-cases.json of
// the tree laid at root.
func LoadAnnotationsSvgSizeCases(root string) AnnotationsSvgSizeCases {
	return load[AnnotationsSvgSizeCases](root, "specs/src/annotations/svg-size-cases.json")
}

// LoadAnnotationsTextUnderCases is
// specs/src/annotations/text-under-cases.json of the tree laid at root.
func LoadAnnotationsTextUnderCases(root string) AnnotationsTextUnderCases {
	return load[AnnotationsTextUnderCases](root, "specs/src/annotations/text-under-cases.json")
}

// LoadArchivistAcceptCases is specs/src/archivist/accept-cases.json of the
// tree laid at root.
func LoadArchivistAcceptCases(root string) ArchivistAcceptCases {
	return load[ArchivistAcceptCases](root, "specs/src/archivist/accept-cases.json")
}

// LoadArchivistAskCases is specs/src/archivist/ask-cases.json of the tree
// laid at root.
func LoadArchivistAskCases(root string) ArchivistAskCases {
	return load[ArchivistAskCases](root, "specs/src/archivist/ask-cases.json")
}

// LoadArchivistConversationFileCases is
// specs/src/archivist/conversation-file-cases.json of the tree laid at root.
func LoadArchivistConversationFileCases(root string) ArchivistConversationFileCases {
	return load[ArchivistConversationFileCases](root, "specs/src/archivist/conversation-file-cases.json")
}

// LoadArchivistDefaultEntityTypes is
// specs/src/archivist/default-entity-types.json of the tree laid at root.
func LoadArchivistDefaultEntityTypes(root string) api.ArchivistDefaultEntityTypes {
	return load[api.ArchivistDefaultEntityTypes](root, "specs/src/archivist/default-entity-types.json")
}

// LoadArchivistDerived is specs/src/archivist/derived.json of the tree laid
// at root.
func LoadArchivistDerived(root string) api.ArchivistDerived {
	return load[api.ArchivistDerived](root, "specs/src/archivist/derived.json")
}

// LoadArchivistEventRuleCases is specs/src/archivist/event-rule-cases.json of
// the tree laid at root.
func LoadArchivistEventRuleCases(root string) ArchivistEventRuleCases {
	return load[ArchivistEventRuleCases](root, "specs/src/archivist/event-rule-cases.json")
}

// LoadArchivistExampleCases is specs/src/archivist/example-cases.json of the
// tree laid at root.
func LoadArchivistExampleCases(root string) ArchivistExampleCases {
	return load[ArchivistExampleCases](root, "specs/src/archivist/example-cases.json")
}

// LoadArchivistLayout is specs/src/archivist/layout.json of the tree laid at
// root.
func LoadArchivistLayout(root string) api.ArchivistLayout {
	return load[api.ArchivistLayout](root, "specs/src/archivist/layout.json")
}

// LoadArchivistLeanAskCases is specs/src/archivist/lean-ask-cases.json of the
// tree laid at root.
func LoadArchivistLeanAskCases(root string) ArchivistLeanAskCases {
	return load[ArchivistLeanAskCases](root, "specs/src/archivist/lean-ask-cases.json")
}

// LoadArchivistLeanEventRuleCases is
// specs/src/archivist/lean-event-rule-cases.json of the tree laid at root.
func LoadArchivistLeanEventRuleCases(root string) ArchivistLeanEventRuleCases {
	return load[ArchivistLeanEventRuleCases](root, "specs/src/archivist/lean-event-rule-cases.json")
}

// LoadArchivistMessages is specs/src/archivist/messages.json of the tree laid
// at root.
func LoadArchivistMessages(root string) api.ArchivistMessages {
	return load[api.ArchivistMessages](root, "specs/src/archivist/messages.json")
}

// LoadArchivistShardCases is specs/src/archivist/shard-cases.json of the tree
// laid at root.
func LoadArchivistShardCases(root string) ArchivistShardCases {
	return load[ArchivistShardCases](root, "specs/src/archivist/shard-cases.json")
}

// LoadBusAnswerCases is specs/src/bus/answer-cases.json of the tree laid at
// root.
func LoadBusAnswerCases(root string) BusAnswerCases {
	return load[BusAnswerCases](root, "specs/src/bus/answer-cases.json")
}

// LoadBusEventIdCases is specs/src/bus/event-id-cases.json of the tree laid
// at root.
func LoadBusEventIdCases(root string) BusEventIdCases {
	return load[BusEventIdCases](root, "specs/src/bus/event-id-cases.json")
}

// LoadBusFrameCases is specs/src/bus/frame-cases.json of the tree laid at
// root.
func LoadBusFrameCases(root string) BusFrameCases {
	return load[BusFrameCases](root, "specs/src/bus/frame-cases.json")
}

// LoadBusLogCases is specs/src/bus/log-cases.json of the tree laid at root.
func LoadBusLogCases(root string) BusLogCases {
	return load[BusLogCases](root, "specs/src/bus/log-cases.json")
}

// LoadBusRegistry is specs/src/bus/registry.json of the tree laid at root.
func LoadBusRegistry(root string) BusRegistry {
	return load[BusRegistry](root, "specs/src/bus/registry.json")
}

// LoadBusReplyBounds is specs/src/bus/reply-bounds.json of the tree laid at
// root.
func LoadBusReplyBounds(root string) api.BusReplyBounds {
	return load[api.BusReplyBounds](root, "specs/src/bus/reply-bounds.json")
}

// LoadClientClockCases is specs/src/client/clock-cases.json of the tree laid
// at root.
func LoadClientClockCases(root string) ClientClockCases {
	return load[ClientClockCases](root, "specs/src/client/clock-cases.json")
}

// LoadClientConnectionStates is specs/src/client/connection-states.json of
// the tree laid at root.
func LoadClientConnectionStates(root string) api.ClientConnectionStates {
	return load[api.ClientConnectionStates](root, "specs/src/client/connection-states.json")
}

// LoadClientOptionDefaults is specs/src/client/option-defaults.json of the
// tree laid at root.
func LoadClientOptionDefaults(root string) api.ClientOptionDefaults {
	return load[api.ClientOptionDefaults](root, "specs/src/client/option-defaults.json")
}

// LoadClientRefresh is specs/src/client/refresh.json of the tree laid at
// root.
func LoadClientRefresh(root string) api.ClientRefresh {
	return load[api.ClientRefresh](root, "specs/src/client/refresh.json")
}

// LoadClientRegistry is specs/src/client/registry.json of the tree laid at
// root.
func LoadClientRegistry(root string) ClientRegistry {
	return load[ClientRegistry](root, "specs/src/client/registry.json")
}

// LoadClientShapeCases is specs/src/client/shape-cases.json of the tree laid
// at root.
func LoadClientShapeCases(root string) ClientShapeCases {
	return load[ClientShapeCases](root, "specs/src/client/shape-cases.json")
}

// LoadClientStateUnits is specs/src/client/state-units.json of the tree laid
// at root.
func LoadClientStateUnits(root string) ClientStateUnits {
	return load[ClientStateUnits](root, "specs/src/client/state-units.json")
}

// LoadClientSurface is specs/src/client/surface.json of the tree laid at
// root.
func LoadClientSurface(root string) ClientSurface {
	return load[ClientSurface](root, "specs/src/client/surface.json")
}

// LoadClientTesting is specs/src/client/testing.json of the tree laid at
// root.
func LoadClientTesting(root string) api.ClientTesting {
	return load[api.ClientTesting](root, "specs/src/client/testing.json")
}

// LoadClientTiming is specs/src/client/timing.json of the tree laid at root.
func LoadClientTiming(root string) ClientTiming {
	return load[ClientTiming](root, "specs/src/client/timing.json")
}

// LoadControlCli is specs/src/control/cli.json of the tree laid at root.
func LoadControlCli(root string) api.ControlCli {
	return load[api.ControlCli](root, "specs/src/control/cli.json")
}

// LoadControlLeanSequenceCases is specs/src/control/lean-sequence-cases.json
// of the tree laid at root.
func LoadControlLeanSequenceCases(root string) ControlLeanSequenceCases {
	return load[ControlLeanSequenceCases](root, "specs/src/control/lean-sequence-cases.json")
}

// LoadControlMethods is specs/src/control/methods.json of the tree laid at
// root.
func LoadControlMethods(root string) ControlMethods {
	return load[ControlMethods](root, "specs/src/control/methods.json")
}

// LoadControlRequestCases is specs/src/control/request-cases.json of the tree
// laid at root.
func LoadControlRequestCases(root string) ControlRequestCases {
	return load[ControlRequestCases](root, "specs/src/control/request-cases.json")
}

// LoadControlRpcCodes is specs/src/control/rpc-codes.json of the tree laid at
// root.
func LoadControlRpcCodes(root string) api.ControlRpcCodes {
	return load[api.ControlRpcCodes](root, "specs/src/control/rpc-codes.json")
}

// LoadControlSequenceCases is specs/src/control/sequence-cases.json of the
// tree laid at root.
func LoadControlSequenceCases(root string) ControlSequenceCases {
	return load[ControlSequenceCases](root, "specs/src/control/sequence-cases.json")
}

// LoadControlServiceGroups is specs/src/control/service-groups.json of the
// tree laid at root.
func LoadControlServiceGroups(root string) api.ControlServiceGroups {
	return load[api.ControlServiceGroups](root, "specs/src/control/service-groups.json")
}

// LoadDispatcherMessages is specs/src/dispatcher/messages.json of the tree
// laid at root.
func LoadDispatcherMessages(root string) api.DispatcherMessages {
	return load[api.DispatcherMessages](root, "specs/src/dispatcher/messages.json")
}

// LoadEmbeddingRequests is specs/src/embedding/requests.json of the tree laid
// at root.
func LoadEmbeddingRequests(root string) api.EmbeddingRequests {
	return load[api.EmbeddingRequests](root, "specs/src/embedding/requests.json")
}

// LoadErrorsCodes is specs/src/errors/codes.json of the tree laid at root.
func LoadErrorsCodes(root string) api.ErrorsCodes {
	return load[api.ErrorsCodes](root, "specs/src/errors/codes.json")
}

// LoadFollowerFollowCases is specs/src/follower/follow-cases.json of the tree
// laid at root.
func LoadFollowerFollowCases(root string) FollowerFollowCases {
	return load[FollowerFollowCases](root, "specs/src/follower/follow-cases.json")
}

// LoadGatewayMediaToken is specs/src/gateway/media-token.json of the tree
// laid at root.
func LoadGatewayMediaToken(root string) api.GatewayMediaToken {
	return load[api.GatewayMediaToken](root, "specs/src/gateway/media-token.json")
}

// LoadGatewayMessages is specs/src/gateway/messages.json of the tree laid at
// root.
func LoadGatewayMessages(root string) api.GatewayMessages {
	return load[api.GatewayMessages](root, "specs/src/gateway/messages.json")
}

// LoadGatewayResponseHeaders is specs/src/gateway/response-headers.json of
// the tree laid at root.
func LoadGatewayResponseHeaders(root string) api.GatewayResponseHeaders {
	return load[api.GatewayResponseHeaders](root, "specs/src/gateway/response-headers.json")
}

// LoadGraphCodecCases is specs/src/graph/codec-cases.json of the tree laid at
// root.
func LoadGraphCodecCases(root string) GraphCodecCases {
	return load[GraphCodecCases](root, "specs/src/graph/codec-cases.json")
}

// LoadGraphDatabaseCases is specs/src/graph/database-cases.json of the tree
// laid at root.
func LoadGraphDatabaseCases(root string) GraphDatabaseCases {
	return load[GraphDatabaseCases](root, "specs/src/graph/database-cases.json")
}

// LoadGraphSchema is specs/src/graph/schema.json of the tree laid at root.
func LoadGraphSchema(root string) api.GraphSchema {
	return load[api.GraphSchema](root, "specs/src/graph/schema.json")
}

// LoadGraphStoreCases is specs/src/graph/store-cases.json of the tree laid at
// root.
func LoadGraphStoreCases(root string) GraphStoreCases {
	return load[GraphStoreCases](root, "specs/src/graph/store-cases.json")
}

// LoadIdentifiersKinds is specs/src/identifiers/kinds.json of the tree laid
// at root.
func LoadIdentifiersKinds(root string) api.IdentifiersKinds {
	return load[api.IdentifiersKinds](root, "specs/src/identifiers/kinds.json")
}

// LoadIdentifiersLinkCases is specs/src/identifiers/link-cases.json of the
// tree laid at root.
func LoadIdentifiersLinkCases(root string) IdentifiersLinkCases {
	return load[IdentifiersLinkCases](root, "specs/src/identifiers/link-cases.json")
}

// LoadInferenceDriverCases is specs/src/inference/driver-cases.json of the
// tree laid at root.
func LoadInferenceDriverCases(root string) InferenceDriverCases {
	return load[InferenceDriverCases](root, "specs/src/inference/driver-cases.json")
}

// LoadInferenceProviderKeys is specs/src/inference/provider-keys.json of the
// tree laid at root.
func LoadInferenceProviderKeys(root string) api.InferenceProviderKeys {
	return load[api.InferenceProviderKeys](root, "specs/src/inference/provider-keys.json")
}

// LoadJobsBudgets is specs/src/jobs/budgets.json of the tree laid at root.
func LoadJobsBudgets(root string) api.JobsBudgets {
	return load[api.JobsBudgets](root, "specs/src/jobs/budgets.json")
}

// LoadJobsFilterCases is specs/src/jobs/filter-cases.json of the tree laid at
// root.
func LoadJobsFilterCases(root string) JobsFilterCases {
	return load[JobsFilterCases](root, "specs/src/jobs/filter-cases.json")
}

// LoadJobsIdCases is specs/src/jobs/id-cases.json of the tree laid at root.
func LoadJobsIdCases(root string) JobsIdCases {
	return load[JobsIdCases](root, "specs/src/jobs/id-cases.json")
}

// LoadJobsRetryCases is specs/src/jobs/retry-cases.json of the tree laid at
// root.
func LoadJobsRetryCases(root string) JobsRetryCases {
	return load[JobsRetryCases](root, "specs/src/jobs/retry-cases.json")
}

// LoadJobsStorage is specs/src/jobs/storage.json of the tree laid at root.
func LoadJobsStorage(root string) api.JobsStorage {
	return load[api.JobsStorage](root, "specs/src/jobs/storage.json")
}

// LoadJobsTurnCases is specs/src/jobs/turn-cases.json of the tree laid at
// root.
func LoadJobsTurnCases(root string) JobsTurnCases {
	return load[JobsTurnCases](root, "specs/src/jobs/turn-cases.json")
}

// LoadJsonBinaryCases is specs/src/json/binary-cases.json of the tree laid at
// root.
func LoadJsonBinaryCases(root string) JsonBinaryCases {
	return load[JsonBinaryCases](root, "specs/src/json/binary-cases.json")
}

// LoadJsonNumberCases is specs/src/json/number-cases.json of the tree laid at
// root.
func LoadJsonNumberCases(root string) JsonNumberCases {
	return load[JsonNumberCases](root, "specs/src/json/number-cases.json")
}

// LoadKbIdentityCases is specs/src/kb-identity/cases.json of the tree laid at
// root.
func LoadKbIdentityCases(root string) KbIdentityCases {
	return load[KbIdentityCases](root, "specs/src/kb-identity/cases.json")
}

// LoadLibrarianAnswerFormats is specs/src/librarian/answer-formats.json of
// the tree laid at root.
func LoadLibrarianAnswerFormats(root string) api.LibrarianAnswerFormats {
	return load[api.LibrarianAnswerFormats](root, "specs/src/librarian/answer-formats.json")
}

// LoadLibrarianDeriveViewsCases is
// specs/src/librarian/derive-views-cases.json of the tree laid at root.
func LoadLibrarianDeriveViewsCases(root string) LibrarianDeriveViewsCases {
	return load[LibrarianDeriveViewsCases](root, "specs/src/librarian/derive-views-cases.json")
}

// LoadLibrarianFollowed is specs/src/librarian/followed.json of the tree laid
// at root.
func LoadLibrarianFollowed(root string) api.LibrarianFollowed {
	return load[api.LibrarianFollowed](root, "specs/src/librarian/followed.json")
}

// LoadLibrarianKnowledgeGraphCases is
// specs/src/librarian/knowledge-graph-cases.json of the tree laid at root.
func LoadLibrarianKnowledgeGraphCases(root string) LibrarianKnowledgeGraphCases {
	return load[LibrarianKnowledgeGraphCases](root, "specs/src/librarian/knowledge-graph-cases.json")
}

// LoadLibrarianMessages is specs/src/librarian/messages.json of the tree laid
// at root.
func LoadLibrarianMessages(root string) api.LibrarianMessages {
	return load[api.LibrarianMessages](root, "specs/src/librarian/messages.json")
}

// LoadLibrarianPlaces is specs/src/librarian/places.json of the tree laid at
// root.
func LoadLibrarianPlaces(root string) api.LibrarianPlaces {
	return load[api.LibrarianPlaces](root, "specs/src/librarian/places.json")
}

// LoadLibrarianPromptCases is specs/src/librarian/prompt-cases.json of the
// tree laid at root.
func LoadLibrarianPromptCases(root string) LibrarianPromptCases {
	return load[LibrarianPromptCases](root, "specs/src/librarian/prompt-cases.json")
}

// LoadLibrarianReplyCases is specs/src/librarian/reply-cases.json of the tree
// laid at root.
func LoadLibrarianReplyCases(root string) LibrarianReplyCases {
	return load[LibrarianReplyCases](root, "specs/src/librarian/reply-cases.json")
}

// LoadLibrarianScoreCases is specs/src/librarian/score-cases.json of the tree
// laid at root.
func LoadLibrarianScoreCases(root string) LibrarianScoreCases {
	return load[LibrarianScoreCases](root, "specs/src/librarian/score-cases.json")
}

// LoadLibrarianSearchCases is specs/src/librarian/search-cases.json of the
// tree laid at root.
func LoadLibrarianSearchCases(root string) LibrarianSearchCases {
	return load[LibrarianSearchCases](root, "specs/src/librarian/search-cases.json")
}

// LoadLibrarianWindowCases is specs/src/librarian/window-cases.json of the
// tree laid at root.
func LoadLibrarianWindowCases(root string) LibrarianWindowCases {
	return load[LibrarianWindowCases](root, "specs/src/librarian/window-cases.json")
}

// LoadLocalesRegistry is specs/src/locales/registry.json of the tree laid at
// root.
func LoadLocalesRegistry(root string) LocalesRegistry {
	return load[LocalesRegistry](root, "specs/src/locales/registry.json")
}

// LoadLocalesTagCases is specs/src/locales/tag-cases.json of the tree laid at
// root.
func LoadLocalesTagCases(root string) LocalesTagCases {
	return load[LocalesTagCases](root, "specs/src/locales/tag-cases.json")
}

// LoadMcpTools is specs/src/mcp/tools.json of the tree laid at root.
func LoadMcpTools(root string) api.McpTools {
	return load[api.McpTools](root, "specs/src/mcp/tools.json")
}

// LoadMediaTypesCases is specs/src/media-types/cases.json of the tree laid at
// root.
func LoadMediaTypesCases(root string) MediaTypesCases {
	return load[MediaTypesCases](root, "specs/src/media-types/cases.json")
}

// LoadMediaTypesRegistry is specs/src/media-types/registry.json of the tree
// laid at root.
func LoadMediaTypesRegistry(root string) api.MediaTypesRegistry {
	return load[api.MediaTypesRegistry](root, "specs/src/media-types/registry.json")
}

// LoadPrincipalsCases is specs/src/principals/cases.json of the tree laid at
// root.
func LoadPrincipalsCases(root string) PrincipalsCases {
	return load[PrincipalsCases](root, "specs/src/principals/cases.json")
}

// LoadPrincipalsKindCases is specs/src/principals/kind-cases.json of the tree
// laid at root.
func LoadPrincipalsKindCases(root string) PrincipalsKindCases {
	return load[PrincipalsKindCases](root, "specs/src/principals/kind-cases.json")
}

// LoadPrincipalsNamingCases is specs/src/principals/naming-cases.json of the
// tree laid at root.
func LoadPrincipalsNamingCases(root string) PrincipalsNamingCases {
	return load[PrincipalsNamingCases](root, "specs/src/principals/naming-cases.json")
}

// LoadPrincipalsRoles is specs/src/principals/roles.json of the tree laid at
// root.
func LoadPrincipalsRoles(root string) api.PrincipalsRoles {
	return load[api.PrincipalsRoles](root, "specs/src/principals/roles.json")
}

// LoadResourcesReaderCases is specs/src/resources/reader-cases.json of the
// tree laid at root.
func LoadResourcesReaderCases(root string) ResourcesReaderCases {
	return load[ResourcesReaderCases](root, "specs/src/resources/reader-cases.json")
}

// LoadRetryCases is specs/src/retry/cases.json of the tree laid at root.
func LoadRetryCases(root string) RetryCases {
	return load[RetryCases](root, "specs/src/retry/cases.json")
}

// LoadRetryRules is specs/src/retry/rules.json of the tree laid at root.
func LoadRetryRules(root string) api.RetryRules {
	return load[api.RetryRules](root, "specs/src/retry/rules.json")
}

// LoadSdkTelemetryTelemetry is specs/src/sdk-telemetry/telemetry.json of the
// tree laid at root.
func LoadSdkTelemetryTelemetry(root string) api.SdkTelemetryTelemetry {
	return load[api.SdkTelemetryTelemetry](root, "specs/src/sdk-telemetry/telemetry.json")
}

// LoadServiceEnvironmentBootRefusals is
// specs/src/service-environment/boot-refusals.json of the tree laid at root.
func LoadServiceEnvironmentBootRefusals(root string) api.ServiceEnvironmentBootRefusals {
	return load[api.ServiceEnvironmentBootRefusals](root, "specs/src/service-environment/boot-refusals.json")
}

// LoadServiceEnvironmentVariables is
// specs/src/service-environment/variables.json of the tree laid at root.
func LoadServiceEnvironmentVariables(root string) api.ServiceEnvironmentVariables {
	return load[api.ServiceEnvironmentVariables](root, "specs/src/service-environment/variables.json")
}

// LoadServiceTelemetryLogLines is specs/src/service-telemetry/log-lines.json
// of the tree laid at root.
func LoadServiceTelemetryLogLines(root string) api.ServiceTelemetryLogLines {
	return load[api.ServiceTelemetryLogLines](root, "specs/src/service-telemetry/log-lines.json")
}

// LoadServiceTelemetryMessages is specs/src/service-telemetry/messages.json
// of the tree laid at root.
func LoadServiceTelemetryMessages(root string) api.ServiceTelemetryMessages {
	return load[api.ServiceTelemetryMessages](root, "specs/src/service-telemetry/messages.json")
}

// LoadServiceTelemetryTelemetry is specs/src/service-telemetry/telemetry.json
// of the tree laid at root.
func LoadServiceTelemetryTelemetry(root string) api.ServiceTelemetryTelemetry {
	return load[api.ServiceTelemetryTelemetry](root, "specs/src/service-telemetry/telemetry.json")
}

// LoadSessionCacheCases is specs/src/session/cache-cases.json of the tree
// laid at root.
func LoadSessionCacheCases(root string) SessionCacheCases {
	return load[SessionCacheCases](root, "specs/src/session/cache-cases.json")
}

// LoadSessionCases is specs/src/session/cases.json of the tree laid at root.
func LoadSessionCases(root string) SessionCases {
	return load[SessionCases](root, "specs/src/session/cases.json")
}

// LoadSessionClientAssertionCases is
// specs/src/session/client-assertion-cases.json of the tree laid at root.
func LoadSessionClientAssertionCases(root string) SessionClientAssertionCases {
	return load[SessionClientAssertionCases](root, "specs/src/session/client-assertion-cases.json")
}

// LoadSessionGatewayUrlCases is specs/src/session/gateway-url-cases.json of
// the tree laid at root.
func LoadSessionGatewayUrlCases(root string) SessionGatewayUrlCases {
	return load[SessionGatewayUrlCases](root, "specs/src/session/gateway-url-cases.json")
}

// LoadSessionOauth is specs/src/session/oauth.json of the tree laid at root.
func LoadSessionOauth(root string) api.SessionOauth {
	return load[api.SessionOauth](root, "specs/src/session/oauth.json")
}

// LoadSessionOpenResourceCases is specs/src/session/open-resource-cases.json
// of the tree laid at root.
func LoadSessionOpenResourceCases(root string) SessionOpenResourceCases {
	return load[SessionOpenResourceCases](root, "specs/src/session/open-resource-cases.json")
}

// LoadSessionPersistedCases is specs/src/session/persisted-cases.json of the
// tree laid at root.
func LoadSessionPersistedCases(root string) SessionPersistedCases {
	return load[SessionPersistedCases](root, "specs/src/session/persisted-cases.json")
}

// LoadSessionRegistryCases is specs/src/session/registry-cases.json of the
// tree laid at root.
func LoadSessionRegistryCases(root string) SessionRegistryCases {
	return load[SessionRegistryCases](root, "specs/src/session/registry-cases.json")
}

// LoadSessionRegistryErrorsCases is
// specs/src/session/registry-errors-cases.json of the tree laid at root.
func LoadSessionRegistryErrorsCases(root string) SessionRegistryErrorsCases {
	return load[SessionRegistryErrorsCases](root, "specs/src/session/registry-errors-cases.json")
}

// LoadSessionStored is specs/src/session/stored.json of the tree laid at
// root.
func LoadSessionStored(root string) SessionStored {
	return load[SessionStored](root, "specs/src/session/stored.json")
}

// LoadSignInStoreCases is specs/src/sign-in-store/cases.json of the tree laid
// at root.
func LoadSignInStoreCases(root string) SignInStoreCases {
	return load[SignInStoreCases](root, "specs/src/sign-in-store/cases.json")
}

// LoadSignInStoreNames is specs/src/sign-in-store/names.json of the tree laid
// at root.
func LoadSignInStoreNames(root string) api.SignInStoreNames {
	return load[api.SignInStoreNames](root, "specs/src/sign-in-store/names.json")
}

// LoadSignInStoreOwnerOnly is specs/src/sign-in-store/owner-only.json of the
// tree laid at root.
func LoadSignInStoreOwnerOnly(root string) api.SignInStoreOwnerOnly {
	return load[api.SignInStoreOwnerOnly](root, "specs/src/sign-in-store/owner-only.json")
}

// LoadSmelterApplied is specs/src/smelter/applied.json of the tree laid at
// root.
func LoadSmelterApplied(root string) api.SmelterApplied {
	return load[api.SmelterApplied](root, "specs/src/smelter/applied.json")
}

// LoadSmelterMessages is specs/src/smelter/messages.json of the tree laid at
// root.
func LoadSmelterMessages(root string) api.SmelterMessages {
	return load[api.SmelterMessages](root, "specs/src/smelter/messages.json")
}

// LoadSmelterReconcileCases is specs/src/smelter/reconcile-cases.json of the
// tree laid at root.
func LoadSmelterReconcileCases(root string) SmelterReconcileCases {
	return load[SmelterReconcileCases](root, "specs/src/smelter/reconcile-cases.json")
}

// LoadStackCases is specs/src/stack/cases.json of the tree laid at root.
func LoadStackCases(root string) StackCases {
	return load[StackCases](root, "specs/src/stack/cases.json")
}

// LoadStewardFollowed is specs/src/steward/followed.json of the tree laid at
// root.
func LoadStewardFollowed(root string) api.StewardFollowed {
	return load[api.StewardFollowed](root, "specs/src/steward/followed.json")
}

// LoadStewardIdCases is specs/src/steward/id-cases.json of the tree laid at
// root.
func LoadStewardIdCases(root string) StewardIdCases {
	return load[StewardIdCases](root, "specs/src/steward/id-cases.json")
}

// LoadStewardLookCases is specs/src/steward/look-cases.json of the tree laid
// at root.
func LoadStewardLookCases(root string) StewardLookCases {
	return load[StewardLookCases](root, "specs/src/steward/look-cases.json")
}

// LoadStewardPauseCases is specs/src/steward/pause-cases.json of the tree
// laid at root.
func LoadStewardPauseCases(root string) StewardPauseCases {
	return load[StewardPauseCases](root, "specs/src/steward/pause-cases.json")
}

// LoadStewardRuleCases is specs/src/steward/rule-cases.json of the tree laid
// at root.
func LoadStewardRuleCases(root string) StewardRuleCases {
	return load[StewardRuleCases](root, "specs/src/steward/rule-cases.json")
}

// LoadStewardRules is specs/src/steward/rules.json of the tree laid at root.
func LoadStewardRules(root string) api.StewardRules {
	return load[api.StewardRules](root, "specs/src/steward/rules.json")
}

// LoadStewardWords is specs/src/steward/words.json of the tree laid at root.
func LoadStewardWords(root string) api.StewardWords {
	return load[api.StewardWords](root, "specs/src/steward/words.json")
}

// LoadTextAnchoredTextCases is specs/src/text/anchored-text-cases.json of the
// tree laid at root.
func LoadTextAnchoredTextCases(root string) TextAnchoredTextCases {
	return load[TextAnchoredTextCases](root, "specs/src/text/anchored-text-cases.json")
}

// LoadTextChunkCases is specs/src/text/chunk-cases.json of the tree laid at
// root.
func LoadTextChunkCases(root string) TextChunkCases {
	return load[TextChunkCases](root, "specs/src/text/chunk-cases.json")
}

// LoadTextDecodeCases is specs/src/text/decode-cases.json of the tree laid at
// root.
func LoadTextDecodeCases(root string) TextDecodeCases {
	return load[TextDecodeCases](root, "specs/src/text/decode-cases.json")
}

// LoadTextEncodingCases is specs/src/text/encoding-cases.json of the tree
// laid at root.
func LoadTextEncodingCases(root string) TextEncodingCases {
	return load[TextEncodingCases](root, "specs/src/text/encoding-cases.json")
}

// LoadTextOffsetCases is specs/src/text/offset-cases.json of the tree laid at
// root.
func LoadTextOffsetCases(root string) TextOffsetCases {
	return load[TextOffsetCases](root, "specs/src/text/offset-cases.json")
}

// LoadTextUnpackCases is specs/src/text/unpack-cases.json of the tree laid at
// root.
func LoadTextUnpackCases(root string) TextUnpackCases {
	return load[TextUnpackCases](root, "specs/src/text/unpack-cases.json")
}

// LoadVectorsPayloadCases is specs/src/vectors/payload-cases.json of the tree
// laid at root.
func LoadVectorsPayloadCases(root string) VectorsPayloadCases {
	return load[VectorsPayloadCases](root, "specs/src/vectors/payload-cases.json")
}

// LoadVectorsStoreCases is specs/src/vectors/store-cases.json of the tree
// laid at root.
func LoadVectorsStoreCases(root string) VectorsStoreCases {
	return load[VectorsStoreCases](root, "specs/src/vectors/store-cases.json")
}

// LoadVectorsTokenCases is specs/src/vectors/token-cases.json of the tree
// laid at root.
func LoadVectorsTokenCases(root string) VectorsTokenCases {
	return load[VectorsTokenCases](root, "specs/src/vectors/token-cases.json")
}

// LoadWeaverFoldCases is specs/src/weaver/fold-cases.json of the tree laid at
// root.
func LoadWeaverFoldCases(root string) WeaverFoldCases {
	return load[WeaverFoldCases](root, "specs/src/weaver/fold-cases.json")
}

// LoadWeaverFolded is specs/src/weaver/folded.json of the tree laid at root.
func LoadWeaverFolded(root string) api.WeaverFolded {
	return load[api.WeaverFolded](root, "specs/src/weaver/folded.json")
}

// LoadWeaverMessages is specs/src/weaver/messages.json of the tree laid at
// root.
func LoadWeaverMessages(root string) api.WeaverMessages {
	return load[api.WeaverMessages](root, "specs/src/weaver/messages.json")
}

// LoadWorkerAnswerFormats is specs/src/worker/answer-formats.json of the tree
// laid at root.
func LoadWorkerAnswerFormats(root string) api.WorkerAnswerFormats {
	return load[api.WorkerAnswerFormats](root, "specs/src/worker/answer-formats.json")
}

// LoadWorkerChunkPlanCases is specs/src/worker/chunk-plan-cases.json of the
// tree laid at root.
func LoadWorkerChunkPlanCases(root string) WorkerChunkPlanCases {
	return load[WorkerChunkPlanCases](root, "specs/src/worker/chunk-plan-cases.json")
}

// LoadWorkerCitationCases is specs/src/worker/citation-cases.json of the tree
// laid at root.
func LoadWorkerCitationCases(root string) WorkerCitationCases {
	return load[WorkerCitationCases](root, "specs/src/worker/citation-cases.json")
}

// LoadWorkerExtractionCases is specs/src/worker/extraction-cases.json of the
// tree laid at root.
func LoadWorkerExtractionCases(root string) WorkerExtractionCases {
	return load[WorkerExtractionCases](root, "specs/src/worker/extraction-cases.json")
}

// LoadWorkerFailureClassCases is specs/src/worker/failure-class-cases.json of
// the tree laid at root.
func LoadWorkerFailureClassCases(root string) WorkerFailureClassCases {
	return load[WorkerFailureClassCases](root, "specs/src/worker/failure-class-cases.json")
}

// LoadWorkerGenerationChoices is specs/src/worker/generation-choices.json of
// the tree laid at root.
func LoadWorkerGenerationChoices(root string) api.WorkerGenerationChoices {
	return load[api.WorkerGenerationChoices](root, "specs/src/worker/generation-choices.json")
}

// LoadWorkerMessages is specs/src/worker/messages.json of the tree laid at
// root.
func LoadWorkerMessages(root string) api.WorkerMessages {
	return load[api.WorkerMessages](root, "specs/src/worker/messages.json")
}

// LoadWorkerParserCases is specs/src/worker/parser-cases.json of the tree
// laid at root.
func LoadWorkerParserCases(root string) WorkerParserCases {
	return load[WorkerParserCases](root, "specs/src/worker/parser-cases.json")
}

// LoadWorkerPromptCases is specs/src/worker/prompt-cases.json of the tree
// laid at root.
func LoadWorkerPromptCases(root string) WorkerPromptCases {
	return load[WorkerPromptCases](root, "specs/src/worker/prompt-cases.json")
}

// SchemaIDs is every schema's $id, in its files' order.
var SchemaIDs = []string{
	"https://xynolog.org/protocol/CaseTable.json",
	"https://xynolog.org/protocol/HttpStatus.json",
	"https://xynolog.org/protocol/JsonSchema.json",
	"https://xynolog.org/protocol/LeanAxioms.json",
	"https://xynolog.org/protocol/AnnotationsBuilderCases.json",
	"https://xynolog.org/protocol/AnnotationsIdCases.json",
	"https://xynolog.org/protocol/AnnotationsMediaFragmentCases.json",
	"https://xynolog.org/protocol/AnnotationsPdfFragmentCases.json",
	"https://xynolog.org/protocol/AnnotationsPdfLocateCases.json",
	"https://xynolog.org/protocol/AnnotationsReaderCases.json",
	"https://xynolog.org/protocol/AnnotationsReconcileCases.json",
	"https://xynolog.org/protocol/AnnotationsRegionCases.json",
	"https://xynolog.org/protocol/AnnotationsSvgSizeCases.json",
	"https://xynolog.org/protocol/AnnotationsTextUnderCases.json",
	"https://xynolog.org/protocol/ArchivistAcceptCases.json",
	"https://xynolog.org/protocol/ArchivistAskCases.json",
	"https://xynolog.org/protocol/ArchivistConfig.json",
	"https://xynolog.org/protocol/ArchivistConversationFileCases.json",
	"https://xynolog.org/protocol/ArchivistDefaultEntityTypes.json",
	"https://xynolog.org/protocol/ArchivistDerived.json",
	"https://xynolog.org/protocol/ArchivistEventRuleCases.json",
	"https://xynolog.org/protocol/ArchivistEventsResponse.json",
	"https://xynolog.org/protocol/ArchivistExampleCases.json",
	"https://xynolog.org/protocol/ArchivistHealth.json",
	"https://xynolog.org/protocol/ArchivistLayout.json",
	"https://xynolog.org/protocol/ArchivistLeanAskCases.json",
	"https://xynolog.org/protocol/ArchivistLeanEventRuleCases.json",
	"https://xynolog.org/protocol/ArchivistMessages.json",
	"https://xynolog.org/protocol/ArchivistShardCases.json",
	"https://xynolog.org/protocol/ArchivistStream.json",
	"https://xynolog.org/protocol/ArchivistStreamName.json",
	"https://xynolog.org/protocol/ArchivistStreamsResponse.json",
	"https://xynolog.org/protocol/DerivedFile.json",
	"https://xynolog.org/protocol/KnowledgeBaseFile.json",
	"https://xynolog.org/protocol/PathHole.json",
	"https://xynolog.org/protocol/BusAnswerCases.json",
	"https://xynolog.org/protocol/BusEventIdCases.json",
	"https://xynolog.org/protocol/BusFrameCases.json",
	"https://xynolog.org/protocol/BusLogCases.json",
	"https://xynolog.org/protocol/BusRegistry.json",
	"https://xynolog.org/protocol/BusReplyBounds.json",
	"https://xynolog.org/protocol/ClientClockCases.json",
	"https://xynolog.org/protocol/ClientConnectionStates.json",
	"https://xynolog.org/protocol/ClientFaultWords.json",
	"https://xynolog.org/protocol/ClientOptionDefaults.json",
	"https://xynolog.org/protocol/ClientRefresh.json",
	"https://xynolog.org/protocol/ClientRegistry.json",
	"https://xynolog.org/protocol/ClientShapeCases.json",
	"https://xynolog.org/protocol/ClientStateUnits.json",
	"https://xynolog.org/protocol/ClientSurface.json",
	"https://xynolog.org/protocol/ClientTesting.json",
	"https://xynolog.org/protocol/ClientTiming.json",
	"https://xynolog.org/protocol/Expected.json",
	"https://xynolog.org/protocol/KbReadKind.json",
	"https://xynolog.org/protocol/RetryBudget.json",
	"https://xynolog.org/protocol/TabVerdict.json",
	"https://xynolog.org/protocol/AccessToken.json",
	"https://xynolog.org/protocol/AnchorMethod.json",
	"https://xynolog.org/protocol/BeginAuthorizationOptions.json",
	"https://xynolog.org/protocol/ByteSource.json",
	"https://xynolog.org/protocol/ByteStream.json",
	"https://xynolog.org/protocol/CacheState.json",
	"https://xynolog.org/protocol/CacheStatus.json",
	"https://xynolog.org/protocol/ChannelName.json",
	"https://xynolog.org/protocol/ClaimOptions.json",
	"https://xynolog.org/protocol/ClaimRefusal.json",
	"https://xynolog.org/protocol/ConnectionState.json",
	"https://xynolog.org/protocol/CreateFromTokenOptions.json",
	"https://xynolog.org/protocol/DelegationFailureCode.json",
	"https://xynolog.org/protocol/Delivered.json",
	"https://xynolog.org/protocol/DeviceCode.json",
	"https://xynolog.org/protocol/EngineWithLimits.json",
	"https://xynolog.org/protocol/EnginesWithLimits.json",
	"https://xynolog.org/protocol/Envelope.json",
	"https://xynolog.org/protocol/Fault.json",
	"https://xynolog.org/protocol/FrameRefusal.json",
	"https://xynolog.org/protocol/FrameRefusalReason.json",
	"https://xynolog.org/protocol/GatherResourceOptions.json",
	"https://xynolog.org/protocol/HeldJobRecord.json",
	"https://xynolog.org/protocol/HeldJobStall.json",
	"https://xynolog.org/protocol/IssuedTokens.json",
	"https://xynolog.org/protocol/JobCheckpoint.json",
	"https://xynolog.org/protocol/JobFailure.json",
	"https://xynolog.org/protocol/JobReached.json",
	"https://xynolog.org/protocol/JobsState.json",
	"https://xynolog.org/protocol/KbIdentityConflict.json",
	"https://xynolog.org/protocol/MarkAnnotationRequest.json",
	"https://xynolog.org/protocol/MatchQuality.json",
	"https://xynolog.org/protocol/MatchSearchOptions.json",
	"https://xynolog.org/protocol/MediaUrl.json",
	"https://xynolog.org/protocol/OperationName.json",
	"https://xynolog.org/protocol/PdfCoordinate.json",
	"https://xynolog.org/protocol/PendingAnnotation.json",
	"https://xynolog.org/protocol/PermissionDenied.json",
	"https://xynolog.org/protocol/PutAnchoredTextRequest.json",
	"https://xynolog.org/protocol/PutBinaryRequest.json",
	"https://xynolog.org/protocol/PutGivenTextRequest.json",
	"https://xynolog.org/protocol/PutMessageRequest.json",
	"https://xynolog.org/protocol/PutRepresentationRequest.json",
	"https://xynolog.org/protocol/QuotedText.json",
	"https://xynolog.org/protocol/ReconciledSpan.json",
	"https://xynolog.org/protocol/ReferencedByFilters.json",
	"https://xynolog.org/protocol/RequestFailureCode.json",
	"https://xynolog.org/protocol/ResourceRepresentation.json",
	"https://xynolog.org/protocol/ResourceRepresentationStream.json",
	"https://xynolog.org/protocol/ResourceSearchFilters.json",
	"https://xynolog.org/protocol/ScopedChannelName.json",
	"https://xynolog.org/protocol/SearchState.json",
	"https://xynolog.org/protocol/SessionEnded.json",
	"https://xynolog.org/protocol/TextSpan.json",
	"https://xynolog.org/protocol/TraceCarrier.json",
	"https://xynolog.org/protocol/UnscopedChannelName.json",
	"https://xynolog.org/protocol/UploadProgress.json",
	"https://xynolog.org/protocol/WorkerVitals.json",
	"https://xynolog.org/protocol/AddRepresentationResponse.json",
	"https://xynolog.org/protocol/AddedRepresentationRole.json",
	"https://xynolog.org/protocol/Agent.json",
	"https://xynolog.org/protocol/AgentPerson.json",
	"https://xynolog.org/protocol/AgentSoftware.json",
	"https://xynolog.org/protocol/AnchorRect.json",
	"https://xynolog.org/protocol/AnchoredText.json",
	"https://xynolog.org/protocol/AnchoredTextAbsent.json",
	"https://xynolog.org/protocol/AnchoredTextAnswer.json",
	"https://xynolog.org/protocol/AnchoredTextFields.json",
	"https://xynolog.org/protocol/AnchoredTextJobDone.json",
	"https://xynolog.org/protocol/AnchoredTextJobParams.json",
	"https://xynolog.org/protocol/AnchoredTextMade.json",
	"https://xynolog.org/protocol/AnchoredTextUpload.json",
	"https://xynolog.org/protocol/Annotation.json",
	"https://xynolog.org/protocol/AnnotationAddedPayload.json",
	"https://xynolog.org/protocol/AnnotationBodies.json",
	"https://xynolog.org/protocol/AnnotationBody.json",
	"https://xynolog.org/protocol/AnnotationBodyUpdatedPayload.json",
	"https://xynolog.org/protocol/AnnotationId.json",
	"https://xynolog.org/protocol/AnnotationReference.json",
	"https://xynolog.org/protocol/AnnotationRemovedPayload.json",
	"https://xynolog.org/protocol/AnnotationSelector.json",
	"https://xynolog.org/protocol/AnnotationTarget.json",
	"https://xynolog.org/protocol/AnnotationsMade.json",
	"https://xynolog.org/protocol/ArchivistEngines.json",
	"https://xynolog.org/protocol/AssessingJobParams.json",
	"https://xynolog.org/protocol/AssignedJobAppend.json",
	"https://xynolog.org/protocol/AttributedEvent.json",
	"https://xynolog.org/protocol/BeckonFocusEvent.json",
	"https://xynolog.org/protocol/BeckonHoverEvent.json",
	"https://xynolog.org/protocol/BeckonSparkleEvent.json",
	"https://xynolog.org/protocol/Binary.json",
	"https://xynolog.org/protocol/BindBodyOperation.json",
	"https://xynolog.org/protocol/BindBodyUpdated.json",
	"https://xynolog.org/protocol/BindInitiateCommand.json",
	"https://xynolog.org/protocol/BindUpdateBodyCommand.json",
	"https://xynolog.org/protocol/BodyOperation.json",
	"https://xynolog.org/protocol/BodyOperationAdd.json",
	"https://xynolog.org/protocol/BodyOperationRemove.json",
	"https://xynolog.org/protocol/BodyOperationReplace.json",
	"https://xynolog.org/protocol/BodyPurpose.json",
	"https://xynolog.org/protocol/BrowseAnnotationHistoryRequest.json",
	"https://xynolog.org/protocol/BrowseAnnotationHistoryResult.json",
	"https://xynolog.org/protocol/BrowseAnnotationRequest.json",
	"https://xynolog.org/protocol/BrowseAnnotationResult.json",
	"https://xynolog.org/protocol/BrowseClickEvent.json",
	"https://xynolog.org/protocol/BrowseConversationsRequest.json",
	"https://xynolog.org/protocol/BrowseConversationsResult.json",
	"https://xynolog.org/protocol/BrowseDirectoryFailed.json",
	"https://xynolog.org/protocol/BrowseDirectoryRequest.json",
	"https://xynolog.org/protocol/BrowseDirectoryResult.json",
	"https://xynolog.org/protocol/BrowseDirectoryResultResponse.json",
	"https://xynolog.org/protocol/BrowseEnginesRequest.json",
	"https://xynolog.org/protocol/BrowseEnginesResult.json",
	"https://xynolog.org/protocol/BrowseEntityTypeClickedEvent.json",
	"https://xynolog.org/protocol/BrowseEntityTypesRequest.json",
	"https://xynolog.org/protocol/BrowseEntityTypesResult.json",
	"https://xynolog.org/protocol/BrowseEventsRequest.json",
	"https://xynolog.org/protocol/BrowseEventsResult.json",
	"https://xynolog.org/protocol/BrowseExternalNavigateEvent.json",
	"https://xynolog.org/protocol/BrowseKbRequest.json",
	"https://xynolog.org/protocol/BrowseKbResult.json",
	"https://xynolog.org/protocol/BrowseLinkClickedEvent.json",
	"https://xynolog.org/protocol/BrowsePanelOpenEvent.json",
	"https://xynolog.org/protocol/BrowsePanelToggleEvent.json",
	"https://xynolog.org/protocol/BrowseProfilesRequest.json",
	"https://xynolog.org/protocol/BrowseProfilesResult.json",
	"https://xynolog.org/protocol/BrowseResourceCloseEvent.json",
	"https://xynolog.org/protocol/BrowseResourceOpenEvent.json",
	"https://xynolog.org/protocol/BrowseResourceReorderEvent.json",
	"https://xynolog.org/protocol/BrowseResourceRequest.json",
	"https://xynolog.org/protocol/BrowseResourceResult.json",
	"https://xynolog.org/protocol/BrowseResourceViewedEvent.json",
	"https://xynolog.org/protocol/BrowseResourcesRequest.json",
	"https://xynolog.org/protocol/BrowseResourcesResult.json",
	"https://xynolog.org/protocol/BrowseRouterPushEvent.json",
	"https://xynolog.org/protocol/BrowseTagSchemasRequest.json",
	"https://xynolog.org/protocol/BrowseTagSchemasResult.json",
	"https://xynolog.org/protocol/BusEmitAccepted.json",
	"https://xynolog.org/protocol/BusEmitRequest.json",
	"https://xynolog.org/protocol/BusEventMessage.json",
	"https://xynolog.org/protocol/BusFrame.json",
	"https://xynolog.org/protocol/BusPingMessage.json",
	"https://xynolog.org/protocol/BusResumeGap.json",
	"https://xynolog.org/protocol/BusStreamMessage.json",
	"https://xynolog.org/protocol/BusSubscribeRequest.json",
	"https://xynolog.org/protocol/CallId.json",
	"https://xynolog.org/protocol/CancelAcceptedJobAppend.json",
	"https://xynolog.org/protocol/CancelledJobAppend.json",
	"https://xynolog.org/protocol/CloneResourceWithTokenResponse.json",
	"https://xynolog.org/protocol/CommandError.json",
	"https://xynolog.org/protocol/CommentingJobParams.json",
	"https://xynolog.org/protocol/CompletedJobAppend.json",
	"https://xynolog.org/protocol/CompletedJobSettleCommand.json",
	"https://xynolog.org/protocol/ContentFormat.json",
	"https://xynolog.org/protocol/ContextualSummaryResponse.json",
	"https://xynolog.org/protocol/Conversation.json",
	"https://xynolog.org/protocol/ConversationCallToolsCommand.json",
	"https://xynolog.org/protocol/ConversationEndRunCommand.json",
	"https://xynolog.org/protocol/ConversationId.json",
	"https://xynolog.org/protocol/ConversationNamedPayload.json",
	"https://xynolog.org/protocol/ConversationReference.json",
	"https://xynolog.org/protocol/ConversationReturnToolCommand.json",
	"https://xynolog.org/protocol/ConversationRun.json",
	"https://xynolog.org/protocol/ConversationRunDetail.json",
	"https://xynolog.org/protocol/ConversationRunState.json",
	"https://xynolog.org/protocol/ConversationStartRunCommand.json",
	"https://xynolog.org/protocol/ConversationSummary.json",
	"https://xynolog.org/protocol/ConversationTurn.json",
	"https://xynolog.org/protocol/CreateAnnotationRequest.json",
	"https://xynolog.org/protocol/CreateResourceResponse.json",
	"https://xynolog.org/protocol/CursorsPath.json",
	"https://xynolog.org/protocol/DerivedTextMediaType.json",
	"https://xynolog.org/protocol/DirEntry.json",
	"https://xynolog.org/protocol/DirectoryEntry.json",
	"https://xynolog.org/protocol/Engine.json",
	"https://xynolog.org/protocol/EngineEntry.json",
	"https://xynolog.org/protocol/EngineLimits.json",
	"https://xynolog.org/protocol/EnrichedResourceEvent.json",
	"https://xynolog.org/protocol/EntityTagChangedPayload.json",
	"https://xynolog.org/protocol/EntityTypeAddedPayload.json",
	"https://xynolog.org/protocol/EntityTypesProjection.json",
	"https://xynolog.org/protocol/EphemeralEventId.json",
	"https://xynolog.org/protocol/ErrorResponse.json",
	"https://xynolog.org/protocol/EventMetadata.json",
	"https://xynolog.org/protocol/ExtractedText.json",
	"https://xynolog.org/protocol/ExtractionDeclined.json",
	"https://xynolog.org/protocol/ExtractionDeclinedReason.json",
	"https://xynolog.org/protocol/ExtractionMethod.json",
	"https://xynolog.org/protocol/ExtractionOutcome.json",
	"https://xynolog.org/protocol/FailedJobAppend.json",
	"https://xynolog.org/protocol/FailedJobSettleCommand.json",
	"https://xynolog.org/protocol/FailureClass.json",
	"https://xynolog.org/protocol/FileEntry.json",
	"https://xynolog.org/protocol/FragmentSelector.json",
	"https://xynolog.org/protocol/FrameAddEntityTypeCommand.json",
	"https://xynolog.org/protocol/FrameAddOk.json",
	"https://xynolog.org/protocol/FrameAddOkResponse.json",
	"https://xynolog.org/protocol/FrameAddTagSchemaCommand.json",
	"https://xynolog.org/protocol/GatherAnnotationComplete.json",
	"https://xynolog.org/protocol/GatherAnnotationOptions.json",
	"https://xynolog.org/protocol/GatherAnnotationRequest.json",
	"https://xynolog.org/protocol/GatherFailed.json",
	"https://xynolog.org/protocol/GatherReferencedByRequest.json",
	"https://xynolog.org/protocol/GatherReferencedByResult.json",
	"https://xynolog.org/protocol/GatherResourceComplete.json",
	"https://xynolog.org/protocol/GatherResourceFailed.json",
	"https://xynolog.org/protocol/GatherResourceRequest.json",
	"https://xynolog.org/protocol/GatherResourceRequestOptions.json",
	"https://xynolog.org/protocol/GatherSummaryRequest.json",
	"https://xynolog.org/protocol/GatheredContext.json",
	"https://xynolog.org/protocol/GenerationJobParams.json",
	"https://xynolog.org/protocol/GenerationJobRequest.json",
	"https://xynolog.org/protocol/GetAnnotationHistoryResponse.json",
	"https://xynolog.org/protocol/GetAnnotationResponse.json",
	"https://xynolog.org/protocol/GetAnnotationsResponse.json",
	"https://xynolog.org/protocol/GetEntityTypesResponse.json",
	"https://xynolog.org/protocol/GetEventsResponse.json",
	"https://xynolog.org/protocol/GetReferencedByResponse.json",
	"https://xynolog.org/protocol/GetResourceByTokenResponse.json",
	"https://xynolog.org/protocol/GetResourceResponse.json",
	"https://xynolog.org/protocol/GetTagSchemasResponse.json",
	"https://xynolog.org/protocol/GivenTextKind.json",
	"https://xynolog.org/protocol/GivenTextUpload.json",
	"https://xynolog.org/protocol/GraphAnnotationNode.json",
	"https://xynolog.org/protocol/GraphCiter.json",
	"https://xynolog.org/protocol/GraphConnection.json",
	"https://xynolog.org/protocol/GraphResourceNode.json",
	"https://xynolog.org/protocol/HealthResponse.json",
	"https://xynolog.org/protocol/HighlightingJobParams.json",
	"https://xynolog.org/protocol/HttpEndpoint.json",
	"https://xynolog.org/protocol/IncomingReference.json",
	"https://xynolog.org/protocol/InferenceLimits.json",
	"https://xynolog.org/protocol/InferenceLimitsRequest.json",
	"https://xynolog.org/protocol/InferenceLimitsResult.json",
	"https://xynolog.org/protocol/InferenceProvider.json",
	"https://xynolog.org/protocol/Instrument.json",
	"https://xynolog.org/protocol/Job.json",
	"https://xynolog.org/protocol/JobAnnouncement.json",
	"https://xynolog.org/protocol/JobAppendCommand.json",
	"https://xynolog.org/protocol/JobAppendEvent.json",
	"https://xynolog.org/protocol/JobAppendOk.json",
	"https://xynolog.org/protocol/JobAppendOkResponse.json",
	"https://xynolog.org/protocol/JobAskCommand.json",
	"https://xynolog.org/protocol/JobAssignedPayload.json",
	"https://xynolog.org/protocol/JobAttempt.json",
	"https://xynolog.org/protocol/JobCancelAcceptedPayload.json",
	"https://xynolog.org/protocol/JobCancelRequest.json",
	"https://xynolog.org/protocol/JobCancelResult.json",
	"https://xynolog.org/protocol/JobCancelled.json",
	"https://xynolog.org/protocol/JobCancelledPayload.json",
	"https://xynolog.org/protocol/JobCheckpointCommand.json",
	"https://xynolog.org/protocol/JobClaimCommand.json",
	"https://xynolog.org/protocol/JobClaimReply.json",
	"https://xynolog.org/protocol/JobClaimedResult.json",
	"https://xynolog.org/protocol/JobComplete.json",
	"https://xynolog.org/protocol/JobCompletedPayload.json",
	"https://xynolog.org/protocol/JobCreateCommand.json",
	"https://xynolog.org/protocol/JobCreatedResult.json",
	"https://xynolog.org/protocol/JobDeclined.json",
	"https://xynolog.org/protocol/JobDescription.json",
	"https://xynolog.org/protocol/JobError.json",
	"https://xynolog.org/protocol/JobFailed.json",
	"https://xynolog.org/protocol/JobFailedPayload.json",
	"https://xynolog.org/protocol/JobFilter.json",
	"https://xynolog.org/protocol/JobHeld.json",
	"https://xynolog.org/protocol/JobId.json",
	"https://xynolog.org/protocol/JobLastAttempt.json",
	"https://xynolog.org/protocol/JobListRequest.json",
	"https://xynolog.org/protocol/JobListResponse.json",
	"https://xynolog.org/protocol/JobListResult.json",
	"https://xynolog.org/protocol/JobMade.json",
	"https://xynolog.org/protocol/JobMetadata.json",
	"https://xynolog.org/protocol/JobParams.json",
	"https://xynolog.org/protocol/JobPending.json",
	"https://xynolog.org/protocol/JobPosition.json",
	"https://xynolog.org/protocol/JobProgress.json",
	"https://xynolog.org/protocol/JobProgressAnalyzing.json",
	"https://xynolog.org/protocol/JobProgressAnalyzingTags.json",
	"https://xynolog.org/protocol/JobProgressCompleteCreated.json",
	"https://xynolog.org/protocol/JobProgressCompleteGenerated.json",
	"https://xynolog.org/protocol/JobProgressCreatingAnnotations.json",
	"https://xynolog.org/protocol/JobProgressCreatingResource.json",
	"https://xynolog.org/protocol/JobProgressCreatingTagAnnotations.json",
	"https://xynolog.org/protocol/JobProgressDetectingEntities.json",
	"https://xynolog.org/protocol/JobProgressGeneratingResource.json",
	"https://xynolog.org/protocol/JobProgressLoading.json",
	"https://xynolog.org/protocol/JobProgressMessage.json",
	"https://xynolog.org/protocol/JobRecord.json",
	"https://xynolog.org/protocol/JobRegisterWorkersCommand.json",
	"https://xynolog.org/protocol/JobRegisterWorkersResult.json",
	"https://xynolog.org/protocol/JobReleasedPayload.json",
	"https://xynolog.org/protocol/JobReply.json",
	"https://xynolog.org/protocol/JobReportProgressCommand.json",
	"https://xynolog.org/protocol/JobResult.json",
	"https://xynolog.org/protocol/JobRule.json",
	"https://xynolog.org/protocol/JobRunning.json",
	"https://xynolog.org/protocol/JobSettleCommand.json",
	"https://xynolog.org/protocol/JobSettleResult.json",
	"https://xynolog.org/protocol/JobStatusRequest.json",
	"https://xynolog.org/protocol/JobStatusResult.json",
	"https://xynolog.org/protocol/JobStopRequested.json",
	"https://xynolog.org/protocol/JobStoredProgress.json",
	"https://xynolog.org/protocol/JobTakeCommand.json",
	"https://xynolog.org/protocol/JobTakeReply.json",
	"https://xynolog.org/protocol/JobTakeResult.json",
	"https://xynolog.org/protocol/JobType.json",
	"https://xynolog.org/protocol/JobWorker.json",
	"https://xynolog.org/protocol/JobWorkerId.json",
	"https://xynolog.org/protocol/JobWorkersOfAccount.json",
	"https://xynolog.org/protocol/JobWorkersRecord.json",
	"https://xynolog.org/protocol/JobWorkersRequest.json",
	"https://xynolog.org/protocol/JobWorkersResult.json",
	"https://xynolog.org/protocol/JobYield.json",
	"https://xynolog.org/protocol/KbDescription.json",
	"https://xynolog.org/protocol/KbDid.json",
	"https://xynolog.org/protocol/KbEndpoint.json",
	"https://xynolog.org/protocol/KbIdentity.json",
	"https://xynolog.org/protocol/KbRead.json",
	"https://xynolog.org/protocol/KbTarget.json",
	"https://xynolog.org/protocol/KnowledgeBase.json",
	"https://xynolog.org/protocol/KnowledgeGraph.json",
	"https://xynolog.org/protocol/KnowledgeGraphViews.json",
	"https://xynolog.org/protocol/LimitRefusal.json",
	"https://xynolog.org/protocol/LinkingJobParams.json",
	"https://xynolog.org/protocol/ListConversationsResponse.json",
	"https://xynolog.org/protocol/ListResourcesResponse.json",
	"https://xynolog.org/protocol/LocalEndpoint.json",
	"https://xynolog.org/protocol/LogFormat.json",
	"https://xynolog.org/protocol/LogLevel.json",
	"https://xynolog.org/protocol/MadeAs.json",
	"https://xynolog.org/protocol/MarkArchiveCommand.json",
	"https://xynolog.org/protocol/MarkCommitCommand.json",
	"https://xynolog.org/protocol/MarkCommitOk.json",
	"https://xynolog.org/protocol/MarkCreateOk.json",
	"https://xynolog.org/protocol/MarkCreateOkResponse.json",
	"https://xynolog.org/protocol/MarkCreateRequest.json",
	"https://xynolog.org/protocol/MarkDeleteCommand.json",
	"https://xynolog.org/protocol/MarkDeleteOk.json",
	"https://xynolog.org/protocol/MarkJobDescription.json",
	"https://xynolog.org/protocol/MarkJobDone.json",
	"https://xynolog.org/protocol/MarkJobFilter.json",
	"https://xynolog.org/protocol/MarkJobParams.json",
	"https://xynolog.org/protocol/MarkJobResult.json",
	"https://xynolog.org/protocol/MarkNameConversationCommand.json",
	"https://xynolog.org/protocol/MarkRequestedEvent.json",
	"https://xynolog.org/protocol/MarkSubmitEvent.json",
	"https://xynolog.org/protocol/MarkUnarchiveCommand.json",
	"https://xynolog.org/protocol/MarkUpdateBodyCommand.json",
	"https://xynolog.org/protocol/MarkUpdateEntityTypesCommand.json",
	"https://xynolog.org/protocol/MatchResourcesRequest.json",
	"https://xynolog.org/protocol/MatchResourcesResponse.json",
	"https://xynolog.org/protocol/MatchResourcesResult.json",
	"https://xynolog.org/protocol/MatchSearchFailed.json",
	"https://xynolog.org/protocol/MatchSearchRequest.json",
	"https://xynolog.org/protocol/MatchSearchResult.json",
	"https://xynolog.org/protocol/MediaTokenRequest.json",
	"https://xynolog.org/protocol/MediaTokenResponse.json",
	"https://xynolog.org/protocol/MessageUpload.json",
	"https://xynolog.org/protocol/Motivation.json",
	"https://xynolog.org/protocol/NewKnowledgeBase.json",
	"https://xynolog.org/protocol/OcrConfidence.json",
	"https://xynolog.org/protocol/OneOrMoreAgents.json",
	"https://xynolog.org/protocol/OneOrMoreStrings.json",
	"https://xynolog.org/protocol/OneOrMoreUris.json",
	"https://xynolog.org/protocol/OriginLearned.json",
	"https://xynolog.org/protocol/PageAnchoredText.json",
	"https://xynolog.org/protocol/PageAnchoredTextDeclined.json",
	"https://xynolog.org/protocol/PageAnchoredTextExtracted.json",
	"https://xynolog.org/protocol/PdfClass.json",
	"https://xynolog.org/protocol/PdfTextItem.json",
	"https://xynolog.org/protocol/PersistedEventId.json",
	"https://xynolog.org/protocol/PrincipalDid.json",
	"https://xynolog.org/protocol/PrincipalProfileCommand.json",
	"https://xynolog.org/protocol/PrincipalProfiledPayload.json",
	"https://xynolog.org/protocol/Profile.json",
	"https://xynolog.org/protocol/ProfilesProjection.json",
	"https://xynolog.org/protocol/ProtectedResourceMetadata.json",
	"https://xynolog.org/protocol/ReleasedJobAppend.json",
	"https://xynolog.org/protocol/ReleasedJobSettleCommand.json",
	"https://xynolog.org/protocol/ReplyEventId.json",
	"https://xynolog.org/protocol/Representation.json",
	"https://xynolog.org/protocol/RepresentationAddedPayload.json",
	"https://xynolog.org/protocol/RepresentationFields.json",
	"https://xynolog.org/protocol/RepresentationNotAcceptable.json",
	"https://xynolog.org/protocol/RepresentationNotFound.json",
	"https://xynolog.org/protocol/RepresentationRemovedPayload.json",
	"https://xynolog.org/protocol/RepresentationUpload.json",
	"https://xynolog.org/protocol/ResourceAnnotations.json",
	"https://xynolog.org/protocol/ResourceArchivedPayload.json",
	"https://xynolog.org/protocol/ResourceAtChecksum.json",
	"https://xynolog.org/protocol/ResourceClonedPayload.json",
	"https://xynolog.org/protocol/ResourceCreatedPayload.json",
	"https://xynolog.org/protocol/ResourceDescriptor.json",
	"https://xynolog.org/protocol/ResourceErrorEvent.json",
	"https://xynolog.org/protocol/ResourceId.json",
	"https://xynolog.org/protocol/ResourceMade.json",
	"https://xynolog.org/protocol/ResourceMovedPayload.json",
	"https://xynolog.org/protocol/ResourceOrigin.json",
	"https://xynolog.org/protocol/ResourceUnarchivedPayload.json",
	"https://xynolog.org/protocol/ResourceUpdatedPayload.json",
	"https://xynolog.org/protocol/ResourceUpload.json",
	"https://xynolog.org/protocol/ResourceView.json",
	"https://xynolog.org/protocol/RunEnd.json",
	"https://xynolog.org/protocol/RunEndedPayload.json",
	"https://xynolog.org/protocol/RunId.json",
	"https://xynolog.org/protocol/RunStartedPayload.json",
	"https://xynolog.org/protocol/ScoredResource.json",
	"https://xynolog.org/protocol/Selector.json",
	"https://xynolog.org/protocol/SemanticMatch.json",
	"https://xynolog.org/protocol/ServiceAddress.json",
	"https://xynolog.org/protocol/ServiceIdentity.json",
	"https://xynolog.org/protocol/SessionJoinedEvent.json",
	"https://xynolog.org/protocol/SessionLeftEvent.json",
	"https://xynolog.org/protocol/SettingsHoverDelayChangedEvent.json",
	"https://xynolog.org/protocol/SettingsLocaleChangedEvent.json",
	"https://xynolog.org/protocol/SettingsThemeChangedEvent.json",
	"https://xynolog.org/protocol/SmeltSettled.json",
	"https://xynolog.org/protocol/SpecificResource.json",
	"https://xynolog.org/protocol/StatusResponse.json",
	"https://xynolog.org/protocol/StorageUriEntry.json",
	"https://xynolog.org/protocol/StoredEventResponse.json",
	"https://xynolog.org/protocol/SupportedMediaType.json",
	"https://xynolog.org/protocol/SvgSelector.json",
	"https://xynolog.org/protocol/TagCategory.json",
	"https://xynolog.org/protocol/TagSchema.json",
	"https://xynolog.org/protocol/TagSchemaAddedPayload.json",
	"https://xynolog.org/protocol/TagSchemasProjection.json",
	"https://xynolog.org/protocol/TaggingJobParams.json",
	"https://xynolog.org/protocol/TextPositionSelector.json",
	"https://xynolog.org/protocol/TextQuoteSelector.json",
	"https://xynolog.org/protocol/TextualBody.json",
	"https://xynolog.org/protocol/ToolArgument.json",
	"https://xynolog.org/protocol/ToolArguments.json",
	"https://xynolog.org/protocol/ToolCall.json",
	"https://xynolog.org/protocol/ToolCallMade.json",
	"https://xynolog.org/protocol/ToolCallOutcome.json",
	"https://xynolog.org/protocol/ToolCallResult.json",
	"https://xynolog.org/protocol/ToolCallsMade.json",
	"https://xynolog.org/protocol/ToolReturnedPayload.json",
	"https://xynolog.org/protocol/ToolsCalledPayload.json",
	"https://xynolog.org/protocol/TurnAddedPayload.json",
	"https://xynolog.org/protocol/TurnId.json",
	"https://xynolog.org/protocol/UnitCursor.json",
	"https://xynolog.org/protocol/UpdateAnnotationBodyRequest.json",
	"https://xynolog.org/protocol/UserId.json",
	"https://xynolog.org/protocol/UserResponse.json",
	"https://xynolog.org/protocol/WeaveApplied.json",
	"https://xynolog.org/protocol/WeaveRebuildCommand.json",
	"https://xynolog.org/protocol/YieldAddTurnCommand.json",
	"https://xynolog.org/protocol/YieldCloneCreateCommand.json",
	"https://xynolog.org/protocol/YieldCloneCreated.json",
	"https://xynolog.org/protocol/YieldClonePersistCommand.json",
	"https://xynolog.org/protocol/YieldClonePersistOk.json",
	"https://xynolog.org/protocol/YieldCloneResourceRequest.json",
	"https://xynolog.org/protocol/YieldCloneTokenRequest.json",
	"https://xynolog.org/protocol/YieldCreateCommand.json",
	"https://xynolog.org/protocol/YieldCreateOk.json",
	"https://xynolog.org/protocol/YieldJobDescription.json",
	"https://xynolog.org/protocol/YieldJobDone.json",
	"https://xynolog.org/protocol/YieldJobFilter.json",
	"https://xynolog.org/protocol/YieldJobParams.json",
	"https://xynolog.org/protocol/YieldJobRequest.json",
	"https://xynolog.org/protocol/YieldJobResult.json",
	"https://xynolog.org/protocol/YieldUpdateCommand.json",
	"https://xynolog.org/protocol/YieldUpdateOk.json",
	"https://xynolog.org/protocol/YieldedResource.json",
	"https://xynolog.org/protocol/ConformanceBusFetch.json",
	"https://xynolog.org/protocol/ConformanceCase.json",
	"https://xynolog.org/protocol/ConformanceDriverLine.json",
	"https://xynolog.org/protocol/ConformanceFailure.json",
	"https://xynolog.org/protocol/ConformanceHeldJob.json",
	"https://xynolog.org/protocol/ConformanceHttpFetch.json",
	"https://xynolog.org/protocol/ConformanceImplementations.json",
	"https://xynolog.org/protocol/ConformanceStep.json",
	"https://xynolog.org/protocol/AboutParams.json",
	"https://xynolog.org/protocol/AboutResult.json",
	"https://xynolog.org/protocol/ApiVersion.json",
	"https://xynolog.org/protocol/AuthLoginParams.json",
	"https://xynolog.org/protocol/AuthLoginResult.json",
	"https://xynolog.org/protocol/AuthLogoutParams.json",
	"https://xynolog.org/protocol/AuthLogoutResult.json",
	"https://xynolog.org/protocol/Cancelled.json",
	"https://xynolog.org/protocol/CodespaceRoot.json",
	"https://xynolog.org/protocol/ControlCli.json",
	"https://xynolog.org/protocol/ControlLeanSequenceCases.json",
	"https://xynolog.org/protocol/ControlMethods.json",
	"https://xynolog.org/protocol/ControlRequestCases.json",
	"https://xynolog.org/protocol/ControlRpcCodes.json",
	"https://xynolog.org/protocol/ControlSender.json",
	"https://xynolog.org/protocol/ControlSequenceCases.json",
	"https://xynolog.org/protocol/ControlServiceGroups.json",
	"https://xynolog.org/protocol/DiscoveredKB.json",
	"https://xynolog.org/protocol/ErrorData.json",
	"https://xynolog.org/protocol/FieldFault.json",
	"https://xynolog.org/protocol/IdentityUser.json",
	"https://xynolog.org/protocol/IdentityUseraddParams.json",
	"https://xynolog.org/protocol/IdentityUseraddResult.json",
	"https://xynolog.org/protocol/IdentityUsersListParams.json",
	"https://xynolog.org/protocol/IdentityUsersListResult.json",
	"https://xynolog.org/protocol/IdentityWorker.json",
	"https://xynolog.org/protocol/IdentityWorkersGrantParams.json",
	"https://xynolog.org/protocol/IdentityWorkersGrantResult.json",
	"https://xynolog.org/protocol/IdentityWorkersListParams.json",
	"https://xynolog.org/protocol/IdentityWorkersListResult.json",
	"https://xynolog.org/protocol/IdentityWorkersRevokeParams.json",
	"https://xynolog.org/protocol/KbPlacement.json",
	"https://xynolog.org/protocol/KnowledgeBaseStatus.json",
	"https://xynolog.org/protocol/LocalRoot.json",
	"https://xynolog.org/protocol/LocalTarget.json",
	"https://xynolog.org/protocol/LogRecord.json",
	"https://xynolog.org/protocol/LogsFollowParams.json",
	"https://xynolog.org/protocol/LogsFollowResult.json",
	"https://xynolog.org/protocol/MachineWorker.json",
	"https://xynolog.org/protocol/OutputStream.json",
	"https://xynolog.org/protocol/Progress.json",
	"https://xynolog.org/protocol/RequestId.json",
	"https://xynolog.org/protocol/Root.json",
	"https://xynolog.org/protocol/RootsForgetParams.json",
	"https://xynolog.org/protocol/RootsForgetResult.json",
	"https://xynolog.org/protocol/RootsInitParams.json",
	"https://xynolog.org/protocol/RootsInitResult.json",
	"https://xynolog.org/protocol/RootsListParams.json",
	"https://xynolog.org/protocol/RootsListResult.json",
	"https://xynolog.org/protocol/RunInstance.json",
	"https://xynolog.org/protocol/RunService.json",
	"https://xynolog.org/protocol/Runtime.json",
	"https://xynolog.org/protocol/RuntimeStartParams.json",
	"https://xynolog.org/protocol/RuntimeStartResult.json",
	"https://xynolog.org/protocol/RuntimeState.json",
	"https://xynolog.org/protocol/RuntimeVerdict.json",
	"https://xynolog.org/protocol/RuntimesStatusParams.json",
	"https://xynolog.org/protocol/RuntimesStatusResult.json",
	"https://xynolog.org/protocol/ServiceContainer.json",
	"https://xynolog.org/protocol/ServiceGroup.json",
	"https://xynolog.org/protocol/ServiceHostParams.json",
	"https://xynolog.org/protocol/ServiceHostResult.json",
	"https://xynolog.org/protocol/ServiceOutput.json",
	"https://xynolog.org/protocol/ServiceRole.json",
	"https://xynolog.org/protocol/ServiceRunParams.json",
	"https://xynolog.org/protocol/ServiceRunResult.json",
	"https://xynolog.org/protocol/ServiceSignalParams.json",
	"https://xynolog.org/protocol/ServiceSignalResult.json",
	"https://xynolog.org/protocol/ServiceStarted.json",
	"https://xynolog.org/protocol/ServiceStatus.json",
	"https://xynolog.org/protocol/Session.json",
	"https://xynolog.org/protocol/Setting.json",
	"https://xynolog.org/protocol/SettingLine.json",
	"https://xynolog.org/protocol/SettingsGetParams.json",
	"https://xynolog.org/protocol/SettingsListParams.json",
	"https://xynolog.org/protocol/SettingsListResult.json",
	"https://xynolog.org/protocol/SettingsPathParams.json",
	"https://xynolog.org/protocol/SettingsPathResult.json",
	"https://xynolog.org/protocol/SettingsSetParams.json",
	"https://xynolog.org/protocol/SettingsUnsetParams.json",
	"https://xynolog.org/protocol/StackStartParams.json",
	"https://xynolog.org/protocol/StackStartResult.json",
	"https://xynolog.org/protocol/StackStopParams.json",
	"https://xynolog.org/protocol/StackStopResult.json",
	"https://xynolog.org/protocol/StatusSnapshotParams.json",
	"https://xynolog.org/protocol/StatusSnapshotResult.json",
	"https://xynolog.org/protocol/Target.json",
	"https://xynolog.org/protocol/UserAction.json",
	"https://xynolog.org/protocol/WorkerKnowledgeBase.json",
	"https://xynolog.org/protocol/WorkersAddParams.json",
	"https://xynolog.org/protocol/WorkersGiveParams.json",
	"https://xynolog.org/protocol/WorkersListParams.json",
	"https://xynolog.org/protocol/WorkersListResult.json",
	"https://xynolog.org/protocol/WorkersRemoveParams.json",
	"https://xynolog.org/protocol/WorkersWithdrawParams.json",
	"https://xynolog.org/protocol/WorkloadStatus.json",
	"https://xynolog.org/protocol/DispatcherConfig.json",
	"https://xynolog.org/protocol/DispatcherHealth.json",
	"https://xynolog.org/protocol/DispatcherMessages.json",
	"https://xynolog.org/protocol/EmbeddingConfig.json",
	"https://xynolog.org/protocol/EmbeddingRequests.json",
	"https://xynolog.org/protocol/OllamaEmbeddingConfig.json",
	"https://xynolog.org/protocol/VoyageEmbeddingConfig.json",
	"https://xynolog.org/protocol/ErrorsCodes.json",
	"https://xynolog.org/protocol/FollowerFollowCases.json",
	"https://xynolog.org/protocol/FollowerFollowing.json",
	"https://xynolog.org/protocol/GatewayConfig.json",
	"https://xynolog.org/protocol/GatewayMediaToken.json",
	"https://xynolog.org/protocol/GatewayMessages.json",
	"https://xynolog.org/protocol/GatewayResponseHeaders.json",
	"https://xynolog.org/protocol/GraphCodecCases.json",
	"https://xynolog.org/protocol/GraphConfig.json",
	"https://xynolog.org/protocol/GraphDatabaseCases.json",
	"https://xynolog.org/protocol/GraphSchema.json",
	"https://xynolog.org/protocol/GraphStoreCases.json",
	"https://xynolog.org/protocol/JanusGraphConfig.json",
	"https://xynolog.org/protocol/MemoryGraphConfig.json",
	"https://xynolog.org/protocol/Neo4jGraphConfig.json",
	"https://xynolog.org/protocol/Neo4jUri.json",
	"https://xynolog.org/protocol/IdentifiersKinds.json",
	"https://xynolog.org/protocol/IdentifiersLinkCases.json",
	"https://xynolog.org/protocol/InferenceDriverCases.json",
	"https://xynolog.org/protocol/InferenceProviderKeys.json",
	"https://xynolog.org/protocol/JobsBudgets.json",
	"https://xynolog.org/protocol/JobsFilterCases.json",
	"https://xynolog.org/protocol/JobsIdCases.json",
	"https://xynolog.org/protocol/JobsRetryCases.json",
	"https://xynolog.org/protocol/JobsStorage.json",
	"https://xynolog.org/protocol/JobsTurnCases.json",
	"https://xynolog.org/protocol/JsonBinaryCases.json",
	"https://xynolog.org/protocol/JsonNumberCases.json",
	"https://xynolog.org/protocol/KbIdentityCases.json",
	"https://xynolog.org/protocol/ProjectConfig.json",
	"https://xynolog.org/protocol/LibrarianAnswerFormats.json",
	"https://xynolog.org/protocol/LibrarianConfig.json",
	"https://xynolog.org/protocol/LibrarianDeriveViewsCases.json",
	"https://xynolog.org/protocol/LibrarianEngineConfig.json",
	"https://xynolog.org/protocol/LibrarianFollowed.json",
	"https://xynolog.org/protocol/LibrarianHealth.json",
	"https://xynolog.org/protocol/LibrarianKnowledgeGraphCases.json",
	"https://xynolog.org/protocol/LibrarianMessages.json",
	"https://xynolog.org/protocol/LibrarianModelAsked.json",
	"https://xynolog.org/protocol/LibrarianPlaces.json",
	"https://xynolog.org/protocol/LibrarianPromptCases.json",
	"https://xynolog.org/protocol/LibrarianReplyCases.json",
	"https://xynolog.org/protocol/LibrarianScoreCases.json",
	"https://xynolog.org/protocol/LibrarianSearchCases.json",
	"https://xynolog.org/protocol/LibrarianStoreAsked.json",
	"https://xynolog.org/protocol/LibrarianWindowCases.json",
	"https://xynolog.org/protocol/LibrarianPromptScore.json",
	"https://xynolog.org/protocol/LibrarianPromptSuggestion.json",
	"https://xynolog.org/protocol/LocalesRegistry.json",
	"https://xynolog.org/protocol/LocalesTagCases.json",
	"https://xynolog.org/protocol/McpTools.json",
	"https://xynolog.org/protocol/MediaTypesCases.json",
	"https://xynolog.org/protocol/MediaTypesRegistry.json",
	"https://xynolog.org/protocol/PrincipalsCases.json",
	"https://xynolog.org/protocol/PrincipalsKindCases.json",
	"https://xynolog.org/protocol/PrincipalsNamingCases.json",
	"https://xynolog.org/protocol/PrincipalsRoles.json",
	"https://xynolog.org/protocol/ResourcesReaderCases.json",
	"https://xynolog.org/protocol/RetryCases.json",
	"https://xynolog.org/protocol/RetryRules.json",
	"https://xynolog.org/protocol/SdkTelemetryTelemetry.json",
	"https://xynolog.org/protocol/ServiceEnvironmentBootRefusals.json",
	"https://xynolog.org/protocol/ServiceEnvironmentVariables.json",
	"https://xynolog.org/protocol/ServiceTelemetryLogLines.json",
	"https://xynolog.org/protocol/ServiceTelemetryMessages.json",
	"https://xynolog.org/protocol/ServiceTelemetryTelemetry.json",
	"https://xynolog.org/protocol/ClientSecretForm.json",
	"https://xynolog.org/protocol/OpenResource.json",
	"https://xynolog.org/protocol/SessionCacheCases.json",
	"https://xynolog.org/protocol/SessionCases.json",
	"https://xynolog.org/protocol/SessionClientAssertionCases.json",
	"https://xynolog.org/protocol/SessionEndReason.json",
	"https://xynolog.org/protocol/SessionGatewayUrlCases.json",
	"https://xynolog.org/protocol/SessionOauth.json",
	"https://xynolog.org/protocol/SessionOpenResourceCases.json",
	"https://xynolog.org/protocol/SessionPersistedCases.json",
	"https://xynolog.org/protocol/SessionRegistryCases.json",
	"https://xynolog.org/protocol/SessionRegistryErrorsCases.json",
	"https://xynolog.org/protocol/SessionStored.json",
	"https://xynolog.org/protocol/StoredSession.json",
	"https://xynolog.org/protocol/SignIn.json",
	"https://xynolog.org/protocol/SignInStoreCases.json",
	"https://xynolog.org/protocol/SignInStoreNames.json",
	"https://xynolog.org/protocol/SignInStoreOwnerOnly.json",
	"https://xynolog.org/protocol/System.json",
	"https://xynolog.org/protocol/SmelterApplied.json",
	"https://xynolog.org/protocol/SmelterChunking.json",
	"https://xynolog.org/protocol/SmelterConfig.json",
	"https://xynolog.org/protocol/SmelterHealth.json",
	"https://xynolog.org/protocol/SmelterMessages.json",
	"https://xynolog.org/protocol/SmelterReconcileCases.json",
	"https://xynolog.org/protocol/SmelterReconcileSummary.json",
	"https://xynolog.org/protocol/HostPort.json",
	"https://xynolog.org/protocol/Image.json",
	"https://xynolog.org/protocol/Inference.json",
	"https://xynolog.org/protocol/Issuer.json",
	"https://xynolog.org/protocol/JobEngines.json",
	"https://xynolog.org/protocol/KnowledgeIndex.json",
	"https://xynolog.org/protocol/MemoryLimit.json",
	"https://xynolog.org/protocol/Metadata.json",
	"https://xynolog.org/protocol/Provider.json",
	"https://xynolog.org/protocol/Resources.json",
	"https://xynolog.org/protocol/Runner.json",
	"https://xynolog.org/protocol/SecretRef.json",
	"https://xynolog.org/protocol/StackApiVersion.json",
	"https://xynolog.org/protocol/StackCases.json",
	"https://xynolog.org/protocol/StackKnowledgeBase.json",
	"https://xynolog.org/protocol/VectorStore.json",
	"https://xynolog.org/protocol/WorkerName.json",
	"https://xynolog.org/protocol/WorkerPool.json",
	"https://xynolog.org/protocol/StewardFollowed.json",
	"https://xynolog.org/protocol/StewardIdCases.json",
	"https://xynolog.org/protocol/StewardLookCases.json",
	"https://xynolog.org/protocol/StewardPauseCases.json",
	"https://xynolog.org/protocol/StewardRuleCases.json",
	"https://xynolog.org/protocol/StewardRulePart.json",
	"https://xynolog.org/protocol/StewardRules.json",
	"https://xynolog.org/protocol/StewardWords.json",
	"https://xynolog.org/protocol/TextAnchoredTextCases.json",
	"https://xynolog.org/protocol/TextChunkCases.json",
	"https://xynolog.org/protocol/TextDecodeCases.json",
	"https://xynolog.org/protocol/TextEncodingCases.json",
	"https://xynolog.org/protocol/TextOffsetCases.json",
	"https://xynolog.org/protocol/TextUnpackCases.json",
	"https://xynolog.org/protocol/MemoryVectorsConfig.json",
	"https://xynolog.org/protocol/QdrantVectorsConfig.json",
	"https://xynolog.org/protocol/VectorsConfig.json",
	"https://xynolog.org/protocol/VectorsPayloadCases.json",
	"https://xynolog.org/protocol/VectorsStoreCases.json",
	"https://xynolog.org/protocol/VectorsTokenCases.json",
	"https://xynolog.org/protocol/WeaverConfig.json",
	"https://xynolog.org/protocol/WeaverFoldCases.json",
	"https://xynolog.org/protocol/WeaverFolded.json",
	"https://xynolog.org/protocol/WeaverHealth.json",
	"https://xynolog.org/protocol/WeaverMessages.json",
	"https://xynolog.org/protocol/WorkerActiveJob.json",
	"https://xynolog.org/protocol/WorkerAnswerFormats.json",
	"https://xynolog.org/protocol/WorkerChunkPlanCases.json",
	"https://xynolog.org/protocol/WorkerCitationCases.json",
	"https://xynolog.org/protocol/WorkerConfig.json",
	"https://xynolog.org/protocol/WorkerEngineConfig.json",
	"https://xynolog.org/protocol/WorkerEngineHealth.json",
	"https://xynolog.org/protocol/WorkerExtractionCases.json",
	"https://xynolog.org/protocol/WorkerFailureClassCases.json",
	"https://xynolog.org/protocol/WorkerGenerationChoices.json",
	"https://xynolog.org/protocol/WorkerHealth.json",
	"https://xynolog.org/protocol/WorkerKnowledgeBaseConfig.json",
	"https://xynolog.org/protocol/WorkerKnowledgeBaseHealth.json",
	"https://xynolog.org/protocol/WorkerMessages.json",
	"https://xynolog.org/protocol/WorkerModelEngineConfig.json",
	"https://xynolog.org/protocol/WorkerParserCases.json",
	"https://xynolog.org/protocol/WorkerPromptCases.json",
	"https://xynolog.org/protocol/WorkerReaderEngineConfig.json",
}

// schemaFiles is each schema's file, by its $id.
var schemaFiles = map[string]string{
	"https://xynolog.org/protocol/CaseTable.json":                         "specs/src/CaseTable.json",
	"https://xynolog.org/protocol/HttpStatus.json":                        "specs/src/HttpStatus.json",
	"https://xynolog.org/protocol/JsonSchema.json":                        "specs/src/JsonSchema.json",
	"https://xynolog.org/protocol/LeanAxioms.json":                        "specs/src/LeanAxioms.json",
	"https://xynolog.org/protocol/AnnotationsBuilderCases.json":           "specs/src/annotations/AnnotationsBuilderCases.json",
	"https://xynolog.org/protocol/AnnotationsIdCases.json":                "specs/src/annotations/AnnotationsIdCases.json",
	"https://xynolog.org/protocol/AnnotationsMediaFragmentCases.json":     "specs/src/annotations/AnnotationsMediaFragmentCases.json",
	"https://xynolog.org/protocol/AnnotationsPdfFragmentCases.json":       "specs/src/annotations/AnnotationsPdfFragmentCases.json",
	"https://xynolog.org/protocol/AnnotationsPdfLocateCases.json":         "specs/src/annotations/AnnotationsPdfLocateCases.json",
	"https://xynolog.org/protocol/AnnotationsReaderCases.json":            "specs/src/annotations/AnnotationsReaderCases.json",
	"https://xynolog.org/protocol/AnnotationsReconcileCases.json":         "specs/src/annotations/AnnotationsReconcileCases.json",
	"https://xynolog.org/protocol/AnnotationsRegionCases.json":            "specs/src/annotations/AnnotationsRegionCases.json",
	"https://xynolog.org/protocol/AnnotationsSvgSizeCases.json":           "specs/src/annotations/AnnotationsSvgSizeCases.json",
	"https://xynolog.org/protocol/AnnotationsTextUnderCases.json":         "specs/src/annotations/AnnotationsTextUnderCases.json",
	"https://xynolog.org/protocol/ArchivistAcceptCases.json":              "specs/src/archivist/ArchivistAcceptCases.json",
	"https://xynolog.org/protocol/ArchivistAskCases.json":                 "specs/src/archivist/ArchivistAskCases.json",
	"https://xynolog.org/protocol/ArchivistConfig.json":                   "specs/src/archivist/ArchivistConfig.json",
	"https://xynolog.org/protocol/ArchivistConversationFileCases.json":    "specs/src/archivist/ArchivistConversationFileCases.json",
	"https://xynolog.org/protocol/ArchivistDefaultEntityTypes.json":       "specs/src/archivist/ArchivistDefaultEntityTypes.json",
	"https://xynolog.org/protocol/ArchivistDerived.json":                  "specs/src/archivist/ArchivistDerived.json",
	"https://xynolog.org/protocol/ArchivistEventRuleCases.json":           "specs/src/archivist/ArchivistEventRuleCases.json",
	"https://xynolog.org/protocol/ArchivistEventsResponse.json":           "specs/src/archivist/ArchivistEventsResponse.json",
	"https://xynolog.org/protocol/ArchivistExampleCases.json":             "specs/src/archivist/ArchivistExampleCases.json",
	"https://xynolog.org/protocol/ArchivistHealth.json":                   "specs/src/archivist/ArchivistHealth.json",
	"https://xynolog.org/protocol/ArchivistLayout.json":                   "specs/src/archivist/ArchivistLayout.json",
	"https://xynolog.org/protocol/ArchivistLeanAskCases.json":             "specs/src/archivist/ArchivistLeanAskCases.json",
	"https://xynolog.org/protocol/ArchivistLeanEventRuleCases.json":       "specs/src/archivist/ArchivistLeanEventRuleCases.json",
	"https://xynolog.org/protocol/ArchivistMessages.json":                 "specs/src/archivist/ArchivistMessages.json",
	"https://xynolog.org/protocol/ArchivistShardCases.json":               "specs/src/archivist/ArchivistShardCases.json",
	"https://xynolog.org/protocol/ArchivistStream.json":                   "specs/src/archivist/ArchivistStream.json",
	"https://xynolog.org/protocol/ArchivistStreamName.json":               "specs/src/archivist/ArchivistStreamName.json",
	"https://xynolog.org/protocol/ArchivistStreamsResponse.json":          "specs/src/archivist/ArchivistStreamsResponse.json",
	"https://xynolog.org/protocol/DerivedFile.json":                       "specs/src/archivist/DerivedFile.json",
	"https://xynolog.org/protocol/KnowledgeBaseFile.json":                 "specs/src/archivist/KnowledgeBaseFile.json",
	"https://xynolog.org/protocol/PathHole.json":                          "specs/src/archivist/PathHole.json",
	"https://xynolog.org/protocol/BusAnswerCases.json":                    "specs/src/bus/BusAnswerCases.json",
	"https://xynolog.org/protocol/BusEventIdCases.json":                   "specs/src/bus/BusEventIdCases.json",
	"https://xynolog.org/protocol/BusFrameCases.json":                     "specs/src/bus/BusFrameCases.json",
	"https://xynolog.org/protocol/BusLogCases.json":                       "specs/src/bus/BusLogCases.json",
	"https://xynolog.org/protocol/BusRegistry.json":                       "specs/src/bus/BusRegistry.json",
	"https://xynolog.org/protocol/BusReplyBounds.json":                    "specs/src/bus/BusReplyBounds.json",
	"https://xynolog.org/protocol/ClientClockCases.json":                  "specs/src/client/ClientClockCases.json",
	"https://xynolog.org/protocol/ClientConnectionStates.json":            "specs/src/client/ClientConnectionStates.json",
	"https://xynolog.org/protocol/ClientFaultWords.json":                  "specs/src/client/ClientFaultWords.json",
	"https://xynolog.org/protocol/ClientOptionDefaults.json":              "specs/src/client/ClientOptionDefaults.json",
	"https://xynolog.org/protocol/ClientRefresh.json":                     "specs/src/client/ClientRefresh.json",
	"https://xynolog.org/protocol/ClientRegistry.json":                    "specs/src/client/ClientRegistry.json",
	"https://xynolog.org/protocol/ClientShapeCases.json":                  "specs/src/client/ClientShapeCases.json",
	"https://xynolog.org/protocol/ClientStateUnits.json":                  "specs/src/client/ClientStateUnits.json",
	"https://xynolog.org/protocol/ClientSurface.json":                     "specs/src/client/ClientSurface.json",
	"https://xynolog.org/protocol/ClientTesting.json":                     "specs/src/client/ClientTesting.json",
	"https://xynolog.org/protocol/ClientTiming.json":                      "specs/src/client/ClientTiming.json",
	"https://xynolog.org/protocol/Expected.json":                          "specs/src/client/Expected.json",
	"https://xynolog.org/protocol/KbReadKind.json":                        "specs/src/client/KbReadKind.json",
	"https://xynolog.org/protocol/RetryBudget.json":                       "specs/src/client/RetryBudget.json",
	"https://xynolog.org/protocol/TabVerdict.json":                        "specs/src/client/TabVerdict.json",
	"https://xynolog.org/protocol/AccessToken.json":                       "specs/src/client/types/AccessToken.json",
	"https://xynolog.org/protocol/AnchorMethod.json":                      "specs/src/client/types/AnchorMethod.json",
	"https://xynolog.org/protocol/BeginAuthorizationOptions.json":         "specs/src/client/types/BeginAuthorizationOptions.json",
	"https://xynolog.org/protocol/ByteSource.json":                        "specs/src/client/types/ByteSource.json",
	"https://xynolog.org/protocol/ByteStream.json":                        "specs/src/client/types/ByteStream.json",
	"https://xynolog.org/protocol/CacheState.json":                        "specs/src/client/types/CacheState.json",
	"https://xynolog.org/protocol/CacheStatus.json":                       "specs/src/client/types/CacheStatus.json",
	"https://xynolog.org/protocol/ChannelName.json":                       "specs/src/client/types/ChannelName.json",
	"https://xynolog.org/protocol/ClaimOptions.json":                      "specs/src/client/types/ClaimOptions.json",
	"https://xynolog.org/protocol/ClaimRefusal.json":                      "specs/src/client/types/ClaimRefusal.json",
	"https://xynolog.org/protocol/ConnectionState.json":                   "specs/src/client/types/ConnectionState.json",
	"https://xynolog.org/protocol/CreateFromTokenOptions.json":            "specs/src/client/types/CreateFromTokenOptions.json",
	"https://xynolog.org/protocol/DelegationFailureCode.json":             "specs/src/client/types/DelegationFailureCode.json",
	"https://xynolog.org/protocol/Delivered.json":                         "specs/src/client/types/Delivered.json",
	"https://xynolog.org/protocol/DeviceCode.json":                        "specs/src/client/types/DeviceCode.json",
	"https://xynolog.org/protocol/EngineWithLimits.json":                  "specs/src/client/types/EngineWithLimits.json",
	"https://xynolog.org/protocol/EnginesWithLimits.json":                 "specs/src/client/types/EnginesWithLimits.json",
	"https://xynolog.org/protocol/Envelope.json":                          "specs/src/client/types/Envelope.json",
	"https://xynolog.org/protocol/Fault.json":                             "specs/src/client/types/Fault.json",
	"https://xynolog.org/protocol/FrameRefusal.json":                      "specs/src/client/types/FrameRefusal.json",
	"https://xynolog.org/protocol/FrameRefusalReason.json":                "specs/src/client/types/FrameRefusalReason.json",
	"https://xynolog.org/protocol/GatherResourceOptions.json":             "specs/src/client/types/GatherResourceOptions.json",
	"https://xynolog.org/protocol/HeldJobRecord.json":                     "specs/src/client/types/HeldJobRecord.json",
	"https://xynolog.org/protocol/HeldJobStall.json":                      "specs/src/client/types/HeldJobStall.json",
	"https://xynolog.org/protocol/IssuedTokens.json":                      "specs/src/client/types/IssuedTokens.json",
	"https://xynolog.org/protocol/JobCheckpoint.json":                     "specs/src/client/types/JobCheckpoint.json",
	"https://xynolog.org/protocol/JobFailure.json":                        "specs/src/client/types/JobFailure.json",
	"https://xynolog.org/protocol/JobReached.json":                        "specs/src/client/types/JobReached.json",
	"https://xynolog.org/protocol/JobsState.json":                         "specs/src/client/types/JobsState.json",
	"https://xynolog.org/protocol/KbIdentityConflict.json":                "specs/src/client/types/KbIdentityConflict.json",
	"https://xynolog.org/protocol/MarkAnnotationRequest.json":             "specs/src/client/types/MarkAnnotationRequest.json",
	"https://xynolog.org/protocol/MatchQuality.json":                      "specs/src/client/types/MatchQuality.json",
	"https://xynolog.org/protocol/MatchSearchOptions.json":                "specs/src/client/types/MatchSearchOptions.json",
	"https://xynolog.org/protocol/MediaUrl.json":                          "specs/src/client/types/MediaUrl.json",
	"https://xynolog.org/protocol/OperationName.json":                     "specs/src/client/types/OperationName.json",
	"https://xynolog.org/protocol/PdfCoordinate.json":                     "specs/src/client/types/PdfCoordinate.json",
	"https://xynolog.org/protocol/PendingAnnotation.json":                 "specs/src/client/types/PendingAnnotation.json",
	"https://xynolog.org/protocol/PermissionDenied.json":                  "specs/src/client/types/PermissionDenied.json",
	"https://xynolog.org/protocol/PutAnchoredTextRequest.json":            "specs/src/client/types/PutAnchoredTextRequest.json",
	"https://xynolog.org/protocol/PutBinaryRequest.json":                  "specs/src/client/types/PutBinaryRequest.json",
	"https://xynolog.org/protocol/PutGivenTextRequest.json":               "specs/src/client/types/PutGivenTextRequest.json",
	"https://xynolog.org/protocol/PutMessageRequest.json":                 "specs/src/client/types/PutMessageRequest.json",
	"https://xynolog.org/protocol/PutRepresentationRequest.json":          "specs/src/client/types/PutRepresentationRequest.json",
	"https://xynolog.org/protocol/QuotedText.json":                        "specs/src/client/types/QuotedText.json",
	"https://xynolog.org/protocol/ReconciledSpan.json":                    "specs/src/client/types/ReconciledSpan.json",
	"https://xynolog.org/protocol/ReferencedByFilters.json":               "specs/src/client/types/ReferencedByFilters.json",
	"https://xynolog.org/protocol/RequestFailureCode.json":                "specs/src/client/types/RequestFailureCode.json",
	"https://xynolog.org/protocol/ResourceRepresentation.json":            "specs/src/client/types/ResourceRepresentation.json",
	"https://xynolog.org/protocol/ResourceRepresentationStream.json":      "specs/src/client/types/ResourceRepresentationStream.json",
	"https://xynolog.org/protocol/ResourceSearchFilters.json":             "specs/src/client/types/ResourceSearchFilters.json",
	"https://xynolog.org/protocol/ScopedChannelName.json":                 "specs/src/client/types/ScopedChannelName.json",
	"https://xynolog.org/protocol/SearchState.json":                       "specs/src/client/types/SearchState.json",
	"https://xynolog.org/protocol/SessionEnded.json":                      "specs/src/client/types/SessionEnded.json",
	"https://xynolog.org/protocol/TextSpan.json":                          "specs/src/client/types/TextSpan.json",
	"https://xynolog.org/protocol/TraceCarrier.json":                      "specs/src/client/types/TraceCarrier.json",
	"https://xynolog.org/protocol/UnscopedChannelName.json":               "specs/src/client/types/UnscopedChannelName.json",
	"https://xynolog.org/protocol/UploadProgress.json":                    "specs/src/client/types/UploadProgress.json",
	"https://xynolog.org/protocol/WorkerVitals.json":                      "specs/src/client/types/WorkerVitals.json",
	"https://xynolog.org/protocol/AddRepresentationResponse.json":         "specs/src/components/schemas/AddRepresentationResponse.json",
	"https://xynolog.org/protocol/AddedRepresentationRole.json":           "specs/src/components/schemas/AddedRepresentationRole.json",
	"https://xynolog.org/protocol/Agent.json":                             "specs/src/components/schemas/Agent.json",
	"https://xynolog.org/protocol/AgentPerson.json":                       "specs/src/components/schemas/AgentPerson.json",
	"https://xynolog.org/protocol/AgentSoftware.json":                     "specs/src/components/schemas/AgentSoftware.json",
	"https://xynolog.org/protocol/AnchorRect.json":                        "specs/src/components/schemas/AnchorRect.json",
	"https://xynolog.org/protocol/AnchoredText.json":                      "specs/src/components/schemas/AnchoredText.json",
	"https://xynolog.org/protocol/AnchoredTextAbsent.json":                "specs/src/components/schemas/AnchoredTextAbsent.json",
	"https://xynolog.org/protocol/AnchoredTextAnswer.json":                "specs/src/components/schemas/AnchoredTextAnswer.json",
	"https://xynolog.org/protocol/AnchoredTextFields.json":                "specs/src/components/schemas/AnchoredTextFields.json",
	"https://xynolog.org/protocol/AnchoredTextJobDone.json":               "specs/src/components/schemas/AnchoredTextJobDone.json",
	"https://xynolog.org/protocol/AnchoredTextJobParams.json":             "specs/src/components/schemas/AnchoredTextJobParams.json",
	"https://xynolog.org/protocol/AnchoredTextMade.json":                  "specs/src/components/schemas/AnchoredTextMade.json",
	"https://xynolog.org/protocol/AnchoredTextUpload.json":                "specs/src/components/schemas/AnchoredTextUpload.json",
	"https://xynolog.org/protocol/Annotation.json":                        "specs/src/components/schemas/Annotation.json",
	"https://xynolog.org/protocol/AnnotationAddedPayload.json":            "specs/src/components/schemas/AnnotationAddedPayload.json",
	"https://xynolog.org/protocol/AnnotationBodies.json":                  "specs/src/components/schemas/AnnotationBodies.json",
	"https://xynolog.org/protocol/AnnotationBody.json":                    "specs/src/components/schemas/AnnotationBody.json",
	"https://xynolog.org/protocol/AnnotationBodyUpdatedPayload.json":      "specs/src/components/schemas/AnnotationBodyUpdatedPayload.json",
	"https://xynolog.org/protocol/AnnotationId.json":                      "specs/src/components/schemas/AnnotationId.json",
	"https://xynolog.org/protocol/AnnotationReference.json":               "specs/src/components/schemas/AnnotationReference.json",
	"https://xynolog.org/protocol/AnnotationRemovedPayload.json":          "specs/src/components/schemas/AnnotationRemovedPayload.json",
	"https://xynolog.org/protocol/AnnotationSelector.json":                "specs/src/components/schemas/AnnotationSelector.json",
	"https://xynolog.org/protocol/AnnotationTarget.json":                  "specs/src/components/schemas/AnnotationTarget.json",
	"https://xynolog.org/protocol/AnnotationsMade.json":                   "specs/src/components/schemas/AnnotationsMade.json",
	"https://xynolog.org/protocol/ArchivistEngines.json":                  "specs/src/components/schemas/ArchivistEngines.json",
	"https://xynolog.org/protocol/AssessingJobParams.json":                "specs/src/components/schemas/AssessingJobParams.json",
	"https://xynolog.org/protocol/AssignedJobAppend.json":                 "specs/src/components/schemas/AssignedJobAppend.json",
	"https://xynolog.org/protocol/AttributedEvent.json":                   "specs/src/components/schemas/AttributedEvent.json",
	"https://xynolog.org/protocol/BeckonFocusEvent.json":                  "specs/src/components/schemas/BeckonFocusEvent.json",
	"https://xynolog.org/protocol/BeckonHoverEvent.json":                  "specs/src/components/schemas/BeckonHoverEvent.json",
	"https://xynolog.org/protocol/BeckonSparkleEvent.json":                "specs/src/components/schemas/BeckonSparkleEvent.json",
	"https://xynolog.org/protocol/Binary.json":                            "specs/src/components/schemas/Binary.json",
	"https://xynolog.org/protocol/BindBodyOperation.json":                 "specs/src/components/schemas/BindBodyOperation.json",
	"https://xynolog.org/protocol/BindBodyUpdated.json":                   "specs/src/components/schemas/BindBodyUpdated.json",
	"https://xynolog.org/protocol/BindInitiateCommand.json":               "specs/src/components/schemas/BindInitiateCommand.json",
	"https://xynolog.org/protocol/BindUpdateBodyCommand.json":             "specs/src/components/schemas/BindUpdateBodyCommand.json",
	"https://xynolog.org/protocol/BodyOperation.json":                     "specs/src/components/schemas/BodyOperation.json",
	"https://xynolog.org/protocol/BodyOperationAdd.json":                  "specs/src/components/schemas/BodyOperationAdd.json",
	"https://xynolog.org/protocol/BodyOperationRemove.json":               "specs/src/components/schemas/BodyOperationRemove.json",
	"https://xynolog.org/protocol/BodyOperationReplace.json":              "specs/src/components/schemas/BodyOperationReplace.json",
	"https://xynolog.org/protocol/BodyPurpose.json":                       "specs/src/components/schemas/BodyPurpose.json",
	"https://xynolog.org/protocol/BrowseAnnotationHistoryRequest.json":    "specs/src/components/schemas/BrowseAnnotationHistoryRequest.json",
	"https://xynolog.org/protocol/BrowseAnnotationHistoryResult.json":     "specs/src/components/schemas/BrowseAnnotationHistoryResult.json",
	"https://xynolog.org/protocol/BrowseAnnotationRequest.json":           "specs/src/components/schemas/BrowseAnnotationRequest.json",
	"https://xynolog.org/protocol/BrowseAnnotationResult.json":            "specs/src/components/schemas/BrowseAnnotationResult.json",
	"https://xynolog.org/protocol/BrowseClickEvent.json":                  "specs/src/components/schemas/BrowseClickEvent.json",
	"https://xynolog.org/protocol/BrowseConversationsRequest.json":        "specs/src/components/schemas/BrowseConversationsRequest.json",
	"https://xynolog.org/protocol/BrowseConversationsResult.json":         "specs/src/components/schemas/BrowseConversationsResult.json",
	"https://xynolog.org/protocol/BrowseDirectoryFailed.json":             "specs/src/components/schemas/BrowseDirectoryFailed.json",
	"https://xynolog.org/protocol/BrowseDirectoryRequest.json":            "specs/src/components/schemas/BrowseDirectoryRequest.json",
	"https://xynolog.org/protocol/BrowseDirectoryResult.json":             "specs/src/components/schemas/BrowseDirectoryResult.json",
	"https://xynolog.org/protocol/BrowseDirectoryResultResponse.json":     "specs/src/components/schemas/BrowseDirectoryResultResponse.json",
	"https://xynolog.org/protocol/BrowseEnginesRequest.json":              "specs/src/components/schemas/BrowseEnginesRequest.json",
	"https://xynolog.org/protocol/BrowseEnginesResult.json":               "specs/src/components/schemas/BrowseEnginesResult.json",
	"https://xynolog.org/protocol/BrowseEntityTypeClickedEvent.json":      "specs/src/components/schemas/BrowseEntityTypeClickedEvent.json",
	"https://xynolog.org/protocol/BrowseEntityTypesRequest.json":          "specs/src/components/schemas/BrowseEntityTypesRequest.json",
	"https://xynolog.org/protocol/BrowseEntityTypesResult.json":           "specs/src/components/schemas/BrowseEntityTypesResult.json",
	"https://xynolog.org/protocol/BrowseEventsRequest.json":               "specs/src/components/schemas/BrowseEventsRequest.json",
	"https://xynolog.org/protocol/BrowseEventsResult.json":                "specs/src/components/schemas/BrowseEventsResult.json",
	"https://xynolog.org/protocol/BrowseExternalNavigateEvent.json":       "specs/src/components/schemas/BrowseExternalNavigateEvent.json",
	"https://xynolog.org/protocol/BrowseKbRequest.json":                   "specs/src/components/schemas/BrowseKbRequest.json",
	"https://xynolog.org/protocol/BrowseKbResult.json":                    "specs/src/components/schemas/BrowseKbResult.json",
	"https://xynolog.org/protocol/BrowseLinkClickedEvent.json":            "specs/src/components/schemas/BrowseLinkClickedEvent.json",
	"https://xynolog.org/protocol/BrowsePanelOpenEvent.json":              "specs/src/components/schemas/BrowsePanelOpenEvent.json",
	"https://xynolog.org/protocol/BrowsePanelToggleEvent.json":            "specs/src/components/schemas/BrowsePanelToggleEvent.json",
	"https://xynolog.org/protocol/BrowseProfilesRequest.json":             "specs/src/components/schemas/BrowseProfilesRequest.json",
	"https://xynolog.org/protocol/BrowseProfilesResult.json":              "specs/src/components/schemas/BrowseProfilesResult.json",
	"https://xynolog.org/protocol/BrowseResourceCloseEvent.json":          "specs/src/components/schemas/BrowseResourceCloseEvent.json",
	"https://xynolog.org/protocol/BrowseResourceOpenEvent.json":           "specs/src/components/schemas/BrowseResourceOpenEvent.json",
	"https://xynolog.org/protocol/BrowseResourceReorderEvent.json":        "specs/src/components/schemas/BrowseResourceReorderEvent.json",
	"https://xynolog.org/protocol/BrowseResourceRequest.json":             "specs/src/components/schemas/BrowseResourceRequest.json",
	"https://xynolog.org/protocol/BrowseResourceResult.json":              "specs/src/components/schemas/BrowseResourceResult.json",
	"https://xynolog.org/protocol/BrowseResourceViewedEvent.json":         "specs/src/components/schemas/BrowseResourceViewedEvent.json",
	"https://xynolog.org/protocol/BrowseResourcesRequest.json":            "specs/src/components/schemas/BrowseResourcesRequest.json",
	"https://xynolog.org/protocol/BrowseResourcesResult.json":             "specs/src/components/schemas/BrowseResourcesResult.json",
	"https://xynolog.org/protocol/BrowseRouterPushEvent.json":             "specs/src/components/schemas/BrowseRouterPushEvent.json",
	"https://xynolog.org/protocol/BrowseTagSchemasRequest.json":           "specs/src/components/schemas/BrowseTagSchemasRequest.json",
	"https://xynolog.org/protocol/BrowseTagSchemasResult.json":            "specs/src/components/schemas/BrowseTagSchemasResult.json",
	"https://xynolog.org/protocol/BusEmitAccepted.json":                   "specs/src/components/schemas/BusEmitAccepted.json",
	"https://xynolog.org/protocol/BusEmitRequest.json":                    "specs/src/components/schemas/BusEmitRequest.json",
	"https://xynolog.org/protocol/BusEventMessage.json":                   "specs/src/components/schemas/BusEventMessage.json",
	"https://xynolog.org/protocol/BusFrame.json":                          "specs/src/components/schemas/BusFrame.json",
	"https://xynolog.org/protocol/BusPingMessage.json":                    "specs/src/components/schemas/BusPingMessage.json",
	"https://xynolog.org/protocol/BusResumeGap.json":                      "specs/src/components/schemas/BusResumeGap.json",
	"https://xynolog.org/protocol/BusStreamMessage.json":                  "specs/src/components/schemas/BusStreamMessage.json",
	"https://xynolog.org/protocol/BusSubscribeRequest.json":               "specs/src/components/schemas/BusSubscribeRequest.json",
	"https://xynolog.org/protocol/CallId.json":                            "specs/src/components/schemas/CallId.json",
	"https://xynolog.org/protocol/CancelAcceptedJobAppend.json":           "specs/src/components/schemas/CancelAcceptedJobAppend.json",
	"https://xynolog.org/protocol/CancelledJobAppend.json":                "specs/src/components/schemas/CancelledJobAppend.json",
	"https://xynolog.org/protocol/CloneResourceWithTokenResponse.json":    "specs/src/components/schemas/CloneResourceWithTokenResponse.json",
	"https://xynolog.org/protocol/CommandError.json":                      "specs/src/components/schemas/CommandError.json",
	"https://xynolog.org/protocol/CommentingJobParams.json":               "specs/src/components/schemas/CommentingJobParams.json",
	"https://xynolog.org/protocol/CompletedJobAppend.json":                "specs/src/components/schemas/CompletedJobAppend.json",
	"https://xynolog.org/protocol/CompletedJobSettleCommand.json":         "specs/src/components/schemas/CompletedJobSettleCommand.json",
	"https://xynolog.org/protocol/ContentFormat.json":                     "specs/src/components/schemas/ContentFormat.json",
	"https://xynolog.org/protocol/ContextualSummaryResponse.json":         "specs/src/components/schemas/ContextualSummaryResponse.json",
	"https://xynolog.org/protocol/Conversation.json":                      "specs/src/components/schemas/Conversation.json",
	"https://xynolog.org/protocol/ConversationCallToolsCommand.json":      "specs/src/components/schemas/ConversationCallToolsCommand.json",
	"https://xynolog.org/protocol/ConversationEndRunCommand.json":         "specs/src/components/schemas/ConversationEndRunCommand.json",
	"https://xynolog.org/protocol/ConversationId.json":                    "specs/src/components/schemas/ConversationId.json",
	"https://xynolog.org/protocol/ConversationNamedPayload.json":          "specs/src/components/schemas/ConversationNamedPayload.json",
	"https://xynolog.org/protocol/ConversationReference.json":             "specs/src/components/schemas/ConversationReference.json",
	"https://xynolog.org/protocol/ConversationReturnToolCommand.json":     "specs/src/components/schemas/ConversationReturnToolCommand.json",
	"https://xynolog.org/protocol/ConversationRun.json":                   "specs/src/components/schemas/ConversationRun.json",
	"https://xynolog.org/protocol/ConversationRunDetail.json":             "specs/src/components/schemas/ConversationRunDetail.json",
	"https://xynolog.org/protocol/ConversationRunState.json":              "specs/src/components/schemas/ConversationRunState.json",
	"https://xynolog.org/protocol/ConversationStartRunCommand.json":       "specs/src/components/schemas/ConversationStartRunCommand.json",
	"https://xynolog.org/protocol/ConversationSummary.json":               "specs/src/components/schemas/ConversationSummary.json",
	"https://xynolog.org/protocol/ConversationTurn.json":                  "specs/src/components/schemas/ConversationTurn.json",
	"https://xynolog.org/protocol/CreateAnnotationRequest.json":           "specs/src/components/schemas/CreateAnnotationRequest.json",
	"https://xynolog.org/protocol/CreateResourceResponse.json":            "specs/src/components/schemas/CreateResourceResponse.json",
	"https://xynolog.org/protocol/CursorsPath.json":                       "specs/src/components/schemas/CursorsPath.json",
	"https://xynolog.org/protocol/DerivedTextMediaType.json":              "specs/src/components/schemas/DerivedTextMediaType.json",
	"https://xynolog.org/protocol/DirEntry.json":                          "specs/src/components/schemas/DirEntry.json",
	"https://xynolog.org/protocol/DirectoryEntry.json":                    "specs/src/components/schemas/DirectoryEntry.json",
	"https://xynolog.org/protocol/Engine.json":                            "specs/src/components/schemas/Engine.json",
	"https://xynolog.org/protocol/EngineEntry.json":                       "specs/src/components/schemas/EngineEntry.json",
	"https://xynolog.org/protocol/EngineLimits.json":                      "specs/src/components/schemas/EngineLimits.json",
	"https://xynolog.org/protocol/EnrichedResourceEvent.json":             "specs/src/components/schemas/EnrichedResourceEvent.json",
	"https://xynolog.org/protocol/EntityTagChangedPayload.json":           "specs/src/components/schemas/EntityTagChangedPayload.json",
	"https://xynolog.org/protocol/EntityTypeAddedPayload.json":            "specs/src/components/schemas/EntityTypeAddedPayload.json",
	"https://xynolog.org/protocol/EntityTypesProjection.json":             "specs/src/components/schemas/EntityTypesProjection.json",
	"https://xynolog.org/protocol/EphemeralEventId.json":                  "specs/src/components/schemas/EphemeralEventId.json",
	"https://xynolog.org/protocol/ErrorResponse.json":                     "specs/src/components/schemas/ErrorResponse.json",
	"https://xynolog.org/protocol/EventMetadata.json":                     "specs/src/components/schemas/EventMetadata.json",
	"https://xynolog.org/protocol/ExtractedText.json":                     "specs/src/components/schemas/ExtractedText.json",
	"https://xynolog.org/protocol/ExtractionDeclined.json":                "specs/src/components/schemas/ExtractionDeclined.json",
	"https://xynolog.org/protocol/ExtractionDeclinedReason.json":          "specs/src/components/schemas/ExtractionDeclinedReason.json",
	"https://xynolog.org/protocol/ExtractionMethod.json":                  "specs/src/components/schemas/ExtractionMethod.json",
	"https://xynolog.org/protocol/ExtractionOutcome.json":                 "specs/src/components/schemas/ExtractionOutcome.json",
	"https://xynolog.org/protocol/FailedJobAppend.json":                   "specs/src/components/schemas/FailedJobAppend.json",
	"https://xynolog.org/protocol/FailedJobSettleCommand.json":            "specs/src/components/schemas/FailedJobSettleCommand.json",
	"https://xynolog.org/protocol/FailureClass.json":                      "specs/src/components/schemas/FailureClass.json",
	"https://xynolog.org/protocol/FileEntry.json":                         "specs/src/components/schemas/FileEntry.json",
	"https://xynolog.org/protocol/FragmentSelector.json":                  "specs/src/components/schemas/FragmentSelector.json",
	"https://xynolog.org/protocol/FrameAddEntityTypeCommand.json":         "specs/src/components/schemas/FrameAddEntityTypeCommand.json",
	"https://xynolog.org/protocol/FrameAddOk.json":                        "specs/src/components/schemas/FrameAddOk.json",
	"https://xynolog.org/protocol/FrameAddOkResponse.json":                "specs/src/components/schemas/FrameAddOkResponse.json",
	"https://xynolog.org/protocol/FrameAddTagSchemaCommand.json":          "specs/src/components/schemas/FrameAddTagSchemaCommand.json",
	"https://xynolog.org/protocol/GatherAnnotationComplete.json":          "specs/src/components/schemas/GatherAnnotationComplete.json",
	"https://xynolog.org/protocol/GatherAnnotationOptions.json":           "specs/src/components/schemas/GatherAnnotationOptions.json",
	"https://xynolog.org/protocol/GatherAnnotationRequest.json":           "specs/src/components/schemas/GatherAnnotationRequest.json",
	"https://xynolog.org/protocol/GatherFailed.json":                      "specs/src/components/schemas/GatherFailed.json",
	"https://xynolog.org/protocol/GatherReferencedByRequest.json":         "specs/src/components/schemas/GatherReferencedByRequest.json",
	"https://xynolog.org/protocol/GatherReferencedByResult.json":          "specs/src/components/schemas/GatherReferencedByResult.json",
	"https://xynolog.org/protocol/GatherResourceComplete.json":            "specs/src/components/schemas/GatherResourceComplete.json",
	"https://xynolog.org/protocol/GatherResourceFailed.json":              "specs/src/components/schemas/GatherResourceFailed.json",
	"https://xynolog.org/protocol/GatherResourceRequest.json":             "specs/src/components/schemas/GatherResourceRequest.json",
	"https://xynolog.org/protocol/GatherResourceRequestOptions.json":      "specs/src/components/schemas/GatherResourceRequestOptions.json",
	"https://xynolog.org/protocol/GatherSummaryRequest.json":              "specs/src/components/schemas/GatherSummaryRequest.json",
	"https://xynolog.org/protocol/GatheredContext.json":                   "specs/src/components/schemas/GatheredContext.json",
	"https://xynolog.org/protocol/GenerationJobParams.json":               "specs/src/components/schemas/GenerationJobParams.json",
	"https://xynolog.org/protocol/GenerationJobRequest.json":              "specs/src/components/schemas/GenerationJobRequest.json",
	"https://xynolog.org/protocol/GetAnnotationHistoryResponse.json":      "specs/src/components/schemas/GetAnnotationHistoryResponse.json",
	"https://xynolog.org/protocol/GetAnnotationResponse.json":             "specs/src/components/schemas/GetAnnotationResponse.json",
	"https://xynolog.org/protocol/GetAnnotationsResponse.json":            "specs/src/components/schemas/GetAnnotationsResponse.json",
	"https://xynolog.org/protocol/GetEntityTypesResponse.json":            "specs/src/components/schemas/GetEntityTypesResponse.json",
	"https://xynolog.org/protocol/GetEventsResponse.json":                 "specs/src/components/schemas/GetEventsResponse.json",
	"https://xynolog.org/protocol/GetReferencedByResponse.json":           "specs/src/components/schemas/GetReferencedByResponse.json",
	"https://xynolog.org/protocol/GetResourceByTokenResponse.json":        "specs/src/components/schemas/GetResourceByTokenResponse.json",
	"https://xynolog.org/protocol/GetResourceResponse.json":               "specs/src/components/schemas/GetResourceResponse.json",
	"https://xynolog.org/protocol/GetTagSchemasResponse.json":             "specs/src/components/schemas/GetTagSchemasResponse.json",
	"https://xynolog.org/protocol/GivenTextKind.json":                     "specs/src/components/schemas/GivenTextKind.json",
	"https://xynolog.org/protocol/GivenTextUpload.json":                   "specs/src/components/schemas/GivenTextUpload.json",
	"https://xynolog.org/protocol/GraphAnnotationNode.json":               "specs/src/components/schemas/GraphAnnotationNode.json",
	"https://xynolog.org/protocol/GraphCiter.json":                        "specs/src/components/schemas/GraphCiter.json",
	"https://xynolog.org/protocol/GraphConnection.json":                   "specs/src/components/schemas/GraphConnection.json",
	"https://xynolog.org/protocol/GraphResourceNode.json":                 "specs/src/components/schemas/GraphResourceNode.json",
	"https://xynolog.org/protocol/HealthResponse.json":                    "specs/src/components/schemas/HealthResponse.json",
	"https://xynolog.org/protocol/HighlightingJobParams.json":             "specs/src/components/schemas/HighlightingJobParams.json",
	"https://xynolog.org/protocol/HttpEndpoint.json":                      "specs/src/components/schemas/HttpEndpoint.json",
	"https://xynolog.org/protocol/IncomingReference.json":                 "specs/src/components/schemas/IncomingReference.json",
	"https://xynolog.org/protocol/InferenceLimits.json":                   "specs/src/components/schemas/InferenceLimits.json",
	"https://xynolog.org/protocol/InferenceLimitsRequest.json":            "specs/src/components/schemas/InferenceLimitsRequest.json",
	"https://xynolog.org/protocol/InferenceLimitsResult.json":             "specs/src/components/schemas/InferenceLimitsResult.json",
	"https://xynolog.org/protocol/InferenceProvider.json":                 "specs/src/components/schemas/InferenceProvider.json",
	"https://xynolog.org/protocol/Instrument.json":                        "specs/src/components/schemas/Instrument.json",
	"https://xynolog.org/protocol/Job.json":                               "specs/src/components/schemas/Job.json",
	"https://xynolog.org/protocol/JobAnnouncement.json":                   "specs/src/components/schemas/JobAnnouncement.json",
	"https://xynolog.org/protocol/JobAppendCommand.json":                  "specs/src/components/schemas/JobAppendCommand.json",
	"https://xynolog.org/protocol/JobAppendEvent.json":                    "specs/src/components/schemas/JobAppendEvent.json",
	"https://xynolog.org/protocol/JobAppendOk.json":                       "specs/src/components/schemas/JobAppendOk.json",
	"https://xynolog.org/protocol/JobAppendOkResponse.json":               "specs/src/components/schemas/JobAppendOkResponse.json",
	"https://xynolog.org/protocol/JobAskCommand.json":                     "specs/src/components/schemas/JobAskCommand.json",
	"https://xynolog.org/protocol/JobAssignedPayload.json":                "specs/src/components/schemas/JobAssignedPayload.json",
	"https://xynolog.org/protocol/JobAttempt.json":                        "specs/src/components/schemas/JobAttempt.json",
	"https://xynolog.org/protocol/JobCancelAcceptedPayload.json":          "specs/src/components/schemas/JobCancelAcceptedPayload.json",
	"https://xynolog.org/protocol/JobCancelRequest.json":                  "specs/src/components/schemas/JobCancelRequest.json",
	"https://xynolog.org/protocol/JobCancelResult.json":                   "specs/src/components/schemas/JobCancelResult.json",
	"https://xynolog.org/protocol/JobCancelled.json":                      "specs/src/components/schemas/JobCancelled.json",
	"https://xynolog.org/protocol/JobCancelledPayload.json":               "specs/src/components/schemas/JobCancelledPayload.json",
	"https://xynolog.org/protocol/JobCheckpointCommand.json":              "specs/src/components/schemas/JobCheckpointCommand.json",
	"https://xynolog.org/protocol/JobClaimCommand.json":                   "specs/src/components/schemas/JobClaimCommand.json",
	"https://xynolog.org/protocol/JobClaimReply.json":                     "specs/src/components/schemas/JobClaimReply.json",
	"https://xynolog.org/protocol/JobClaimedResult.json":                  "specs/src/components/schemas/JobClaimedResult.json",
	"https://xynolog.org/protocol/JobComplete.json":                       "specs/src/components/schemas/JobComplete.json",
	"https://xynolog.org/protocol/JobCompletedPayload.json":               "specs/src/components/schemas/JobCompletedPayload.json",
	"https://xynolog.org/protocol/JobCreateCommand.json":                  "specs/src/components/schemas/JobCreateCommand.json",
	"https://xynolog.org/protocol/JobCreatedResult.json":                  "specs/src/components/schemas/JobCreatedResult.json",
	"https://xynolog.org/protocol/JobDeclined.json":                       "specs/src/components/schemas/JobDeclined.json",
	"https://xynolog.org/protocol/JobDescription.json":                    "specs/src/components/schemas/JobDescription.json",
	"https://xynolog.org/protocol/JobError.json":                          "specs/src/components/schemas/JobError.json",
	"https://xynolog.org/protocol/JobFailed.json":                         "specs/src/components/schemas/JobFailed.json",
	"https://xynolog.org/protocol/JobFailedPayload.json":                  "specs/src/components/schemas/JobFailedPayload.json",
	"https://xynolog.org/protocol/JobFilter.json":                         "specs/src/components/schemas/JobFilter.json",
	"https://xynolog.org/protocol/JobHeld.json":                           "specs/src/components/schemas/JobHeld.json",
	"https://xynolog.org/protocol/JobId.json":                             "specs/src/components/schemas/JobId.json",
	"https://xynolog.org/protocol/JobLastAttempt.json":                    "specs/src/components/schemas/JobLastAttempt.json",
	"https://xynolog.org/protocol/JobListRequest.json":                    "specs/src/components/schemas/JobListRequest.json",
	"https://xynolog.org/protocol/JobListResponse.json":                   "specs/src/components/schemas/JobListResponse.json",
	"https://xynolog.org/protocol/JobListResult.json":                     "specs/src/components/schemas/JobListResult.json",
	"https://xynolog.org/protocol/JobMade.json":                           "specs/src/components/schemas/JobMade.json",
	"https://xynolog.org/protocol/JobMetadata.json":                       "specs/src/components/schemas/JobMetadata.json",
	"https://xynolog.org/protocol/JobParams.json":                         "specs/src/components/schemas/JobParams.json",
	"https://xynolog.org/protocol/JobPending.json":                        "specs/src/components/schemas/JobPending.json",
	"https://xynolog.org/protocol/JobPosition.json":                       "specs/src/components/schemas/JobPosition.json",
	"https://xynolog.org/protocol/JobProgress.json":                       "specs/src/components/schemas/JobProgress.json",
	"https://xynolog.org/protocol/JobProgressAnalyzing.json":              "specs/src/components/schemas/JobProgressAnalyzing.json",
	"https://xynolog.org/protocol/JobProgressAnalyzingTags.json":          "specs/src/components/schemas/JobProgressAnalyzingTags.json",
	"https://xynolog.org/protocol/JobProgressCompleteCreated.json":        "specs/src/components/schemas/JobProgressCompleteCreated.json",
	"https://xynolog.org/protocol/JobProgressCompleteGenerated.json":      "specs/src/components/schemas/JobProgressCompleteGenerated.json",
	"https://xynolog.org/protocol/JobProgressCreatingAnnotations.json":    "specs/src/components/schemas/JobProgressCreatingAnnotations.json",
	"https://xynolog.org/protocol/JobProgressCreatingResource.json":       "specs/src/components/schemas/JobProgressCreatingResource.json",
	"https://xynolog.org/protocol/JobProgressCreatingTagAnnotations.json": "specs/src/components/schemas/JobProgressCreatingTagAnnotations.json",
	"https://xynolog.org/protocol/JobProgressDetectingEntities.json":      "specs/src/components/schemas/JobProgressDetectingEntities.json",
	"https://xynolog.org/protocol/JobProgressGeneratingResource.json":     "specs/src/components/schemas/JobProgressGeneratingResource.json",
	"https://xynolog.org/protocol/JobProgressLoading.json":                "specs/src/components/schemas/JobProgressLoading.json",
	"https://xynolog.org/protocol/JobProgressMessage.json":                "specs/src/components/schemas/JobProgressMessage.json",
	"https://xynolog.org/protocol/JobRecord.json":                         "specs/src/components/schemas/JobRecord.json",
	"https://xynolog.org/protocol/JobRegisterWorkersCommand.json":         "specs/src/components/schemas/JobRegisterWorkersCommand.json",
	"https://xynolog.org/protocol/JobRegisterWorkersResult.json":          "specs/src/components/schemas/JobRegisterWorkersResult.json",
	"https://xynolog.org/protocol/JobReleasedPayload.json":                "specs/src/components/schemas/JobReleasedPayload.json",
	"https://xynolog.org/protocol/JobReply.json":                          "specs/src/components/schemas/JobReply.json",
	"https://xynolog.org/protocol/JobReportProgressCommand.json":          "specs/src/components/schemas/JobReportProgressCommand.json",
	"https://xynolog.org/protocol/JobResult.json":                         "specs/src/components/schemas/JobResult.json",
	"https://xynolog.org/protocol/JobRule.json":                           "specs/src/components/schemas/JobRule.json",
	"https://xynolog.org/protocol/JobRunning.json":                        "specs/src/components/schemas/JobRunning.json",
	"https://xynolog.org/protocol/JobSettleCommand.json":                  "specs/src/components/schemas/JobSettleCommand.json",
	"https://xynolog.org/protocol/JobSettleResult.json":                   "specs/src/components/schemas/JobSettleResult.json",
	"https://xynolog.org/protocol/JobStatusRequest.json":                  "specs/src/components/schemas/JobStatusRequest.json",
	"https://xynolog.org/protocol/JobStatusResult.json":                   "specs/src/components/schemas/JobStatusResult.json",
	"https://xynolog.org/protocol/JobStopRequested.json":                  "specs/src/components/schemas/JobStopRequested.json",
	"https://xynolog.org/protocol/JobStoredProgress.json":                 "specs/src/components/schemas/JobStoredProgress.json",
	"https://xynolog.org/protocol/JobTakeCommand.json":                    "specs/src/components/schemas/JobTakeCommand.json",
	"https://xynolog.org/protocol/JobTakeReply.json":                      "specs/src/components/schemas/JobTakeReply.json",
	"https://xynolog.org/protocol/JobTakeResult.json":                     "specs/src/components/schemas/JobTakeResult.json",
	"https://xynolog.org/protocol/JobType.json":                           "specs/src/components/schemas/JobType.json",
	"https://xynolog.org/protocol/JobWorker.json":                         "specs/src/components/schemas/JobWorker.json",
	"https://xynolog.org/protocol/JobWorkerId.json":                       "specs/src/components/schemas/JobWorkerId.json",
	"https://xynolog.org/protocol/JobWorkersOfAccount.json":               "specs/src/components/schemas/JobWorkersOfAccount.json",
	"https://xynolog.org/protocol/JobWorkersRecord.json":                  "specs/src/components/schemas/JobWorkersRecord.json",
	"https://xynolog.org/protocol/JobWorkersRequest.json":                 "specs/src/components/schemas/JobWorkersRequest.json",
	"https://xynolog.org/protocol/JobWorkersResult.json":                  "specs/src/components/schemas/JobWorkersResult.json",
	"https://xynolog.org/protocol/JobYield.json":                          "specs/src/components/schemas/JobYield.json",
	"https://xynolog.org/protocol/KbDescription.json":                     "specs/src/components/schemas/KbDescription.json",
	"https://xynolog.org/protocol/KbDid.json":                             "specs/src/components/schemas/KbDid.json",
	"https://xynolog.org/protocol/KbEndpoint.json":                        "specs/src/components/schemas/KbEndpoint.json",
	"https://xynolog.org/protocol/KbIdentity.json":                        "specs/src/components/schemas/KbIdentity.json",
	"https://xynolog.org/protocol/KbRead.json":                            "specs/src/components/schemas/KbRead.json",
	"https://xynolog.org/protocol/KbTarget.json":                          "specs/src/components/schemas/KbTarget.json",
	"https://xynolog.org/protocol/KnowledgeBase.json":                     "specs/src/components/schemas/KnowledgeBase.json",
	"https://xynolog.org/protocol/KnowledgeGraph.json":                    "specs/src/components/schemas/KnowledgeGraph.json",
	"https://xynolog.org/protocol/KnowledgeGraphViews.json":               "specs/src/components/schemas/KnowledgeGraphViews.json",
	"https://xynolog.org/protocol/LimitRefusal.json":                      "specs/src/components/schemas/LimitRefusal.json",
	"https://xynolog.org/protocol/LinkingJobParams.json":                  "specs/src/components/schemas/LinkingJobParams.json",
	"https://xynolog.org/protocol/ListConversationsResponse.json":         "specs/src/components/schemas/ListConversationsResponse.json",
	"https://xynolog.org/protocol/ListResourcesResponse.json":             "specs/src/components/schemas/ListResourcesResponse.json",
	"https://xynolog.org/protocol/LocalEndpoint.json":                     "specs/src/components/schemas/LocalEndpoint.json",
	"https://xynolog.org/protocol/LogFormat.json":                         "specs/src/components/schemas/LogFormat.json",
	"https://xynolog.org/protocol/LogLevel.json":                          "specs/src/components/schemas/LogLevel.json",
	"https://xynolog.org/protocol/MadeAs.json":                            "specs/src/components/schemas/MadeAs.json",
	"https://xynolog.org/protocol/MarkArchiveCommand.json":                "specs/src/components/schemas/MarkArchiveCommand.json",
	"https://xynolog.org/protocol/MarkCommitCommand.json":                 "specs/src/components/schemas/MarkCommitCommand.json",
	"https://xynolog.org/protocol/MarkCommitOk.json":                      "specs/src/components/schemas/MarkCommitOk.json",
	"https://xynolog.org/protocol/MarkCreateOk.json":                      "specs/src/components/schemas/MarkCreateOk.json",
	"https://xynolog.org/protocol/MarkCreateOkResponse.json":              "specs/src/components/schemas/MarkCreateOkResponse.json",
	"https://xynolog.org/protocol/MarkCreateRequest.json":                 "specs/src/components/schemas/MarkCreateRequest.json",
	"https://xynolog.org/protocol/MarkDeleteCommand.json":                 "specs/src/components/schemas/MarkDeleteCommand.json",
	"https://xynolog.org/protocol/MarkDeleteOk.json":                      "specs/src/components/schemas/MarkDeleteOk.json",
	"https://xynolog.org/protocol/MarkJobDescription.json":                "specs/src/components/schemas/MarkJobDescription.json",
	"https://xynolog.org/protocol/MarkJobDone.json":                       "specs/src/components/schemas/MarkJobDone.json",
	"https://xynolog.org/protocol/MarkJobFilter.json":                     "specs/src/components/schemas/MarkJobFilter.json",
	"https://xynolog.org/protocol/MarkJobParams.json":                     "specs/src/components/schemas/MarkJobParams.json",
	"https://xynolog.org/protocol/MarkJobResult.json":                     "specs/src/components/schemas/MarkJobResult.json",
	"https://xynolog.org/protocol/MarkNameConversationCommand.json":       "specs/src/components/schemas/MarkNameConversationCommand.json",
	"https://xynolog.org/protocol/MarkRequestedEvent.json":                "specs/src/components/schemas/MarkRequestedEvent.json",
	"https://xynolog.org/protocol/MarkSubmitEvent.json":                   "specs/src/components/schemas/MarkSubmitEvent.json",
	"https://xynolog.org/protocol/MarkUnarchiveCommand.json":              "specs/src/components/schemas/MarkUnarchiveCommand.json",
	"https://xynolog.org/protocol/MarkUpdateBodyCommand.json":             "specs/src/components/schemas/MarkUpdateBodyCommand.json",
	"https://xynolog.org/protocol/MarkUpdateEntityTypesCommand.json":      "specs/src/components/schemas/MarkUpdateEntityTypesCommand.json",
	"https://xynolog.org/protocol/MatchResourcesRequest.json":             "specs/src/components/schemas/MatchResourcesRequest.json",
	"https://xynolog.org/protocol/MatchResourcesResponse.json":            "specs/src/components/schemas/MatchResourcesResponse.json",
	"https://xynolog.org/protocol/MatchResourcesResult.json":              "specs/src/components/schemas/MatchResourcesResult.json",
	"https://xynolog.org/protocol/MatchSearchFailed.json":                 "specs/src/components/schemas/MatchSearchFailed.json",
	"https://xynolog.org/protocol/MatchSearchRequest.json":                "specs/src/components/schemas/MatchSearchRequest.json",
	"https://xynolog.org/protocol/MatchSearchResult.json":                 "specs/src/components/schemas/MatchSearchResult.json",
	"https://xynolog.org/protocol/MediaTokenRequest.json":                 "specs/src/components/schemas/MediaTokenRequest.json",
	"https://xynolog.org/protocol/MediaTokenResponse.json":                "specs/src/components/schemas/MediaTokenResponse.json",
	"https://xynolog.org/protocol/MessageUpload.json":                     "specs/src/components/schemas/MessageUpload.json",
	"https://xynolog.org/protocol/Motivation.json":                        "specs/src/components/schemas/Motivation.json",
	"https://xynolog.org/protocol/NewKnowledgeBase.json":                  "specs/src/components/schemas/NewKnowledgeBase.json",
	"https://xynolog.org/protocol/OcrConfidence.json":                     "specs/src/components/schemas/OcrConfidence.json",
	"https://xynolog.org/protocol/OneOrMoreAgents.json":                   "specs/src/components/schemas/OneOrMoreAgents.json",
	"https://xynolog.org/protocol/OneOrMoreStrings.json":                  "specs/src/components/schemas/OneOrMoreStrings.json",
	"https://xynolog.org/protocol/OneOrMoreUris.json":                     "specs/src/components/schemas/OneOrMoreUris.json",
	"https://xynolog.org/protocol/OriginLearned.json":                     "specs/src/components/schemas/OriginLearned.json",
	"https://xynolog.org/protocol/PageAnchoredText.json":                  "specs/src/components/schemas/PageAnchoredText.json",
	"https://xynolog.org/protocol/PageAnchoredTextDeclined.json":          "specs/src/components/schemas/PageAnchoredTextDeclined.json",
	"https://xynolog.org/protocol/PageAnchoredTextExtracted.json":         "specs/src/components/schemas/PageAnchoredTextExtracted.json",
	"https://xynolog.org/protocol/PdfClass.json":                          "specs/src/components/schemas/PdfClass.json",
	"https://xynolog.org/protocol/PdfTextItem.json":                       "specs/src/components/schemas/PdfTextItem.json",
	"https://xynolog.org/protocol/PersistedEventId.json":                  "specs/src/components/schemas/PersistedEventId.json",
	"https://xynolog.org/protocol/PrincipalDid.json":                      "specs/src/components/schemas/PrincipalDid.json",
	"https://xynolog.org/protocol/PrincipalProfileCommand.json":           "specs/src/components/schemas/PrincipalProfileCommand.json",
	"https://xynolog.org/protocol/PrincipalProfiledPayload.json":          "specs/src/components/schemas/PrincipalProfiledPayload.json",
	"https://xynolog.org/protocol/Profile.json":                           "specs/src/components/schemas/Profile.json",
	"https://xynolog.org/protocol/ProfilesProjection.json":                "specs/src/components/schemas/ProfilesProjection.json",
	"https://xynolog.org/protocol/ProtectedResourceMetadata.json":         "specs/src/components/schemas/ProtectedResourceMetadata.json",
	"https://xynolog.org/protocol/ReleasedJobAppend.json":                 "specs/src/components/schemas/ReleasedJobAppend.json",
	"https://xynolog.org/protocol/ReleasedJobSettleCommand.json":          "specs/src/components/schemas/ReleasedJobSettleCommand.json",
	"https://xynolog.org/protocol/ReplyEventId.json":                      "specs/src/components/schemas/ReplyEventId.json",
	"https://xynolog.org/protocol/Representation.json":                    "specs/src/components/schemas/Representation.json",
	"https://xynolog.org/protocol/RepresentationAddedPayload.json":        "specs/src/components/schemas/RepresentationAddedPayload.json",
	"https://xynolog.org/protocol/RepresentationFields.json":              "specs/src/components/schemas/RepresentationFields.json",
	"https://xynolog.org/protocol/RepresentationNotAcceptable.json":       "specs/src/components/schemas/RepresentationNotAcceptable.json",
	"https://xynolog.org/protocol/RepresentationNotFound.json":            "specs/src/components/schemas/RepresentationNotFound.json",
	"https://xynolog.org/protocol/RepresentationRemovedPayload.json":      "specs/src/components/schemas/RepresentationRemovedPayload.json",
	"https://xynolog.org/protocol/RepresentationUpload.json":              "specs/src/components/schemas/RepresentationUpload.json",
	"https://xynolog.org/protocol/ResourceAnnotations.json":               "specs/src/components/schemas/ResourceAnnotations.json",
	"https://xynolog.org/protocol/ResourceArchivedPayload.json":           "specs/src/components/schemas/ResourceArchivedPayload.json",
	"https://xynolog.org/protocol/ResourceAtChecksum.json":                "specs/src/components/schemas/ResourceAtChecksum.json",
	"https://xynolog.org/protocol/ResourceClonedPayload.json":             "specs/src/components/schemas/ResourceClonedPayload.json",
	"https://xynolog.org/protocol/ResourceCreatedPayload.json":            "specs/src/components/schemas/ResourceCreatedPayload.json",
	"https://xynolog.org/protocol/ResourceDescriptor.json":                "specs/src/components/schemas/ResourceDescriptor.json",
	"https://xynolog.org/protocol/ResourceErrorEvent.json":                "specs/src/components/schemas/ResourceErrorEvent.json",
	"https://xynolog.org/protocol/ResourceId.json":                        "specs/src/components/schemas/ResourceId.json",
	"https://xynolog.org/protocol/ResourceMade.json":                      "specs/src/components/schemas/ResourceMade.json",
	"https://xynolog.org/protocol/ResourceMovedPayload.json":              "specs/src/components/schemas/ResourceMovedPayload.json",
	"https://xynolog.org/protocol/ResourceOrigin.json":                    "specs/src/components/schemas/ResourceOrigin.json",
	"https://xynolog.org/protocol/ResourceUnarchivedPayload.json":         "specs/src/components/schemas/ResourceUnarchivedPayload.json",
	"https://xynolog.org/protocol/ResourceUpdatedPayload.json":            "specs/src/components/schemas/ResourceUpdatedPayload.json",
	"https://xynolog.org/protocol/ResourceUpload.json":                    "specs/src/components/schemas/ResourceUpload.json",
	"https://xynolog.org/protocol/ResourceView.json":                      "specs/src/components/schemas/ResourceView.json",
	"https://xynolog.org/protocol/RunEnd.json":                            "specs/src/components/schemas/RunEnd.json",
	"https://xynolog.org/protocol/RunEndedPayload.json":                   "specs/src/components/schemas/RunEndedPayload.json",
	"https://xynolog.org/protocol/RunId.json":                             "specs/src/components/schemas/RunId.json",
	"https://xynolog.org/protocol/RunStartedPayload.json":                 "specs/src/components/schemas/RunStartedPayload.json",
	"https://xynolog.org/protocol/ScoredResource.json":                    "specs/src/components/schemas/ScoredResource.json",
	"https://xynolog.org/protocol/Selector.json":                          "specs/src/components/schemas/Selector.json",
	"https://xynolog.org/protocol/SemanticMatch.json":                     "specs/src/components/schemas/SemanticMatch.json",
	"https://xynolog.org/protocol/ServiceAddress.json":                    "specs/src/components/schemas/ServiceAddress.json",
	"https://xynolog.org/protocol/ServiceIdentity.json":                   "specs/src/components/schemas/ServiceIdentity.json",
	"https://xynolog.org/protocol/SessionJoinedEvent.json":                "specs/src/components/schemas/SessionJoinedEvent.json",
	"https://xynolog.org/protocol/SessionLeftEvent.json":                  "specs/src/components/schemas/SessionLeftEvent.json",
	"https://xynolog.org/protocol/SettingsHoverDelayChangedEvent.json":    "specs/src/components/schemas/SettingsHoverDelayChangedEvent.json",
	"https://xynolog.org/protocol/SettingsLocaleChangedEvent.json":        "specs/src/components/schemas/SettingsLocaleChangedEvent.json",
	"https://xynolog.org/protocol/SettingsThemeChangedEvent.json":         "specs/src/components/schemas/SettingsThemeChangedEvent.json",
	"https://xynolog.org/protocol/SmeltSettled.json":                      "specs/src/components/schemas/SmeltSettled.json",
	"https://xynolog.org/protocol/SpecificResource.json":                  "specs/src/components/schemas/SpecificResource.json",
	"https://xynolog.org/protocol/StatusResponse.json":                    "specs/src/components/schemas/StatusResponse.json",
	"https://xynolog.org/protocol/StorageUriEntry.json":                   "specs/src/components/schemas/StorageUriEntry.json",
	"https://xynolog.org/protocol/StoredEventResponse.json":               "specs/src/components/schemas/StoredEventResponse.json",
	"https://xynolog.org/protocol/SupportedMediaType.json":                "specs/src/components/schemas/SupportedMediaType.json",
	"https://xynolog.org/protocol/SvgSelector.json":                       "specs/src/components/schemas/SvgSelector.json",
	"https://xynolog.org/protocol/TagCategory.json":                       "specs/src/components/schemas/TagCategory.json",
	"https://xynolog.org/protocol/TagSchema.json":                         "specs/src/components/schemas/TagSchema.json",
	"https://xynolog.org/protocol/TagSchemaAddedPayload.json":             "specs/src/components/schemas/TagSchemaAddedPayload.json",
	"https://xynolog.org/protocol/TagSchemasProjection.json":              "specs/src/components/schemas/TagSchemasProjection.json",
	"https://xynolog.org/protocol/TaggingJobParams.json":                  "specs/src/components/schemas/TaggingJobParams.json",
	"https://xynolog.org/protocol/TextPositionSelector.json":              "specs/src/components/schemas/TextPositionSelector.json",
	"https://xynolog.org/protocol/TextQuoteSelector.json":                 "specs/src/components/schemas/TextQuoteSelector.json",
	"https://xynolog.org/protocol/TextualBody.json":                       "specs/src/components/schemas/TextualBody.json",
	"https://xynolog.org/protocol/ToolArgument.json":                      "specs/src/components/schemas/ToolArgument.json",
	"https://xynolog.org/protocol/ToolArguments.json":                     "specs/src/components/schemas/ToolArguments.json",
	"https://xynolog.org/protocol/ToolCall.json":                          "specs/src/components/schemas/ToolCall.json",
	"https://xynolog.org/protocol/ToolCallMade.json":                      "specs/src/components/schemas/ToolCallMade.json",
	"https://xynolog.org/protocol/ToolCallOutcome.json":                   "specs/src/components/schemas/ToolCallOutcome.json",
	"https://xynolog.org/protocol/ToolCallResult.json":                    "specs/src/components/schemas/ToolCallResult.json",
	"https://xynolog.org/protocol/ToolCallsMade.json":                     "specs/src/components/schemas/ToolCallsMade.json",
	"https://xynolog.org/protocol/ToolReturnedPayload.json":               "specs/src/components/schemas/ToolReturnedPayload.json",
	"https://xynolog.org/protocol/ToolsCalledPayload.json":                "specs/src/components/schemas/ToolsCalledPayload.json",
	"https://xynolog.org/protocol/TurnAddedPayload.json":                  "specs/src/components/schemas/TurnAddedPayload.json",
	"https://xynolog.org/protocol/TurnId.json":                            "specs/src/components/schemas/TurnId.json",
	"https://xynolog.org/protocol/UnitCursor.json":                        "specs/src/components/schemas/UnitCursor.json",
	"https://xynolog.org/protocol/UpdateAnnotationBodyRequest.json":       "specs/src/components/schemas/UpdateAnnotationBodyRequest.json",
	"https://xynolog.org/protocol/UserId.json":                            "specs/src/components/schemas/UserId.json",
	"https://xynolog.org/protocol/UserResponse.json":                      "specs/src/components/schemas/UserResponse.json",
	"https://xynolog.org/protocol/WeaveApplied.json":                      "specs/src/components/schemas/WeaveApplied.json",
	"https://xynolog.org/protocol/WeaveRebuildCommand.json":               "specs/src/components/schemas/WeaveRebuildCommand.json",
	"https://xynolog.org/protocol/YieldAddTurnCommand.json":               "specs/src/components/schemas/YieldAddTurnCommand.json",
	"https://xynolog.org/protocol/YieldCloneCreateCommand.json":           "specs/src/components/schemas/YieldCloneCreateCommand.json",
	"https://xynolog.org/protocol/YieldCloneCreated.json":                 "specs/src/components/schemas/YieldCloneCreated.json",
	"https://xynolog.org/protocol/YieldClonePersistCommand.json":          "specs/src/components/schemas/YieldClonePersistCommand.json",
	"https://xynolog.org/protocol/YieldClonePersistOk.json":               "specs/src/components/schemas/YieldClonePersistOk.json",
	"https://xynolog.org/protocol/YieldCloneResourceRequest.json":         "specs/src/components/schemas/YieldCloneResourceRequest.json",
	"https://xynolog.org/protocol/YieldCloneTokenRequest.json":            "specs/src/components/schemas/YieldCloneTokenRequest.json",
	"https://xynolog.org/protocol/YieldCreateCommand.json":                "specs/src/components/schemas/YieldCreateCommand.json",
	"https://xynolog.org/protocol/YieldCreateOk.json":                     "specs/src/components/schemas/YieldCreateOk.json",
	"https://xynolog.org/protocol/YieldJobDescription.json":               "specs/src/components/schemas/YieldJobDescription.json",
	"https://xynolog.org/protocol/YieldJobDone.json":                      "specs/src/components/schemas/YieldJobDone.json",
	"https://xynolog.org/protocol/YieldJobFilter.json":                    "specs/src/components/schemas/YieldJobFilter.json",
	"https://xynolog.org/protocol/YieldJobParams.json":                    "specs/src/components/schemas/YieldJobParams.json",
	"https://xynolog.org/protocol/YieldJobRequest.json":                   "specs/src/components/schemas/YieldJobRequest.json",
	"https://xynolog.org/protocol/YieldJobResult.json":                    "specs/src/components/schemas/YieldJobResult.json",
	"https://xynolog.org/protocol/YieldUpdateCommand.json":                "specs/src/components/schemas/YieldUpdateCommand.json",
	"https://xynolog.org/protocol/YieldUpdateOk.json":                     "specs/src/components/schemas/YieldUpdateOk.json",
	"https://xynolog.org/protocol/YieldedResource.json":                   "specs/src/components/schemas/YieldedResource.json",
	"https://xynolog.org/protocol/ConformanceBusFetch.json":               "specs/src/conformance/ConformanceBusFetch.json",
	"https://xynolog.org/protocol/ConformanceCase.json":                   "specs/src/conformance/ConformanceCase.json",
	"https://xynolog.org/protocol/ConformanceDriverLine.json":             "specs/src/conformance/ConformanceDriverLine.json",
	"https://xynolog.org/protocol/ConformanceFailure.json":                "specs/src/conformance/ConformanceFailure.json",
	"https://xynolog.org/protocol/ConformanceHeldJob.json":                "specs/src/conformance/ConformanceHeldJob.json",
	"https://xynolog.org/protocol/ConformanceHttpFetch.json":              "specs/src/conformance/ConformanceHttpFetch.json",
	"https://xynolog.org/protocol/ConformanceImplementations.json":        "specs/src/conformance/ConformanceImplementations.json",
	"https://xynolog.org/protocol/ConformanceStep.json":                   "specs/src/conformance/ConformanceStep.json",
	"https://xynolog.org/protocol/AboutParams.json":                       "specs/src/control/AboutParams.json",
	"https://xynolog.org/protocol/AboutResult.json":                       "specs/src/control/AboutResult.json",
	"https://xynolog.org/protocol/ApiVersion.json":                        "specs/src/control/ApiVersion.json",
	"https://xynolog.org/protocol/AuthLoginParams.json":                   "specs/src/control/AuthLoginParams.json",
	"https://xynolog.org/protocol/AuthLoginResult.json":                   "specs/src/control/AuthLoginResult.json",
	"https://xynolog.org/protocol/AuthLogoutParams.json":                  "specs/src/control/AuthLogoutParams.json",
	"https://xynolog.org/protocol/AuthLogoutResult.json":                  "specs/src/control/AuthLogoutResult.json",
	"https://xynolog.org/protocol/Cancelled.json":                         "specs/src/control/Cancelled.json",
	"https://xynolog.org/protocol/CodespaceRoot.json":                     "specs/src/control/CodespaceRoot.json",
	"https://xynolog.org/protocol/ControlCli.json":                        "specs/src/control/ControlCli.json",
	"https://xynolog.org/protocol/ControlLeanSequenceCases.json":          "specs/src/control/ControlLeanSequenceCases.json",
	"https://xynolog.org/protocol/ControlMethods.json":                    "specs/src/control/ControlMethods.json",
	"https://xynolog.org/protocol/ControlRequestCases.json":               "specs/src/control/ControlRequestCases.json",
	"https://xynolog.org/protocol/ControlRpcCodes.json":                   "specs/src/control/ControlRpcCodes.json",
	"https://xynolog.org/protocol/ControlSender.json":                     "specs/src/control/ControlSender.json",
	"https://xynolog.org/protocol/ControlSequenceCases.json":              "specs/src/control/ControlSequenceCases.json",
	"https://xynolog.org/protocol/ControlServiceGroups.json":              "specs/src/control/ControlServiceGroups.json",
	"https://xynolog.org/protocol/DiscoveredKB.json":                      "specs/src/control/DiscoveredKB.json",
	"https://xynolog.org/protocol/ErrorData.json":                         "specs/src/control/ErrorData.json",
	"https://xynolog.org/protocol/FieldFault.json":                        "specs/src/control/FieldFault.json",
	"https://xynolog.org/protocol/IdentityUser.json":                      "specs/src/control/IdentityUser.json",
	"https://xynolog.org/protocol/IdentityUseraddParams.json":             "specs/src/control/IdentityUseraddParams.json",
	"https://xynolog.org/protocol/IdentityUseraddResult.json":             "specs/src/control/IdentityUseraddResult.json",
	"https://xynolog.org/protocol/IdentityUsersListParams.json":           "specs/src/control/IdentityUsersListParams.json",
	"https://xynolog.org/protocol/IdentityUsersListResult.json":           "specs/src/control/IdentityUsersListResult.json",
	"https://xynolog.org/protocol/IdentityWorker.json":                    "specs/src/control/IdentityWorker.json",
	"https://xynolog.org/protocol/IdentityWorkersGrantParams.json":        "specs/src/control/IdentityWorkersGrantParams.json",
	"https://xynolog.org/protocol/IdentityWorkersGrantResult.json":        "specs/src/control/IdentityWorkersGrantResult.json",
	"https://xynolog.org/protocol/IdentityWorkersListParams.json":         "specs/src/control/IdentityWorkersListParams.json",
	"https://xynolog.org/protocol/IdentityWorkersListResult.json":         "specs/src/control/IdentityWorkersListResult.json",
	"https://xynolog.org/protocol/IdentityWorkersRevokeParams.json":       "specs/src/control/IdentityWorkersRevokeParams.json",
	"https://xynolog.org/protocol/KbPlacement.json":                       "specs/src/control/KbPlacement.json",
	"https://xynolog.org/protocol/KnowledgeBaseStatus.json":               "specs/src/control/KnowledgeBaseStatus.json",
	"https://xynolog.org/protocol/LocalRoot.json":                         "specs/src/control/LocalRoot.json",
	"https://xynolog.org/protocol/LocalTarget.json":                       "specs/src/control/LocalTarget.json",
	"https://xynolog.org/protocol/LogRecord.json":                         "specs/src/control/LogRecord.json",
	"https://xynolog.org/protocol/LogsFollowParams.json":                  "specs/src/control/LogsFollowParams.json",
	"https://xynolog.org/protocol/LogsFollowResult.json":                  "specs/src/control/LogsFollowResult.json",
	"https://xynolog.org/protocol/MachineWorker.json":                     "specs/src/control/MachineWorker.json",
	"https://xynolog.org/protocol/OutputStream.json":                      "specs/src/control/OutputStream.json",
	"https://xynolog.org/protocol/Progress.json":                          "specs/src/control/Progress.json",
	"https://xynolog.org/protocol/RequestId.json":                         "specs/src/control/RequestId.json",
	"https://xynolog.org/protocol/Root.json":                              "specs/src/control/Root.json",
	"https://xynolog.org/protocol/RootsForgetParams.json":                 "specs/src/control/RootsForgetParams.json",
	"https://xynolog.org/protocol/RootsForgetResult.json":                 "specs/src/control/RootsForgetResult.json",
	"https://xynolog.org/protocol/RootsInitParams.json":                   "specs/src/control/RootsInitParams.json",
	"https://xynolog.org/protocol/RootsInitResult.json":                   "specs/src/control/RootsInitResult.json",
	"https://xynolog.org/protocol/RootsListParams.json":                   "specs/src/control/RootsListParams.json",
	"https://xynolog.org/protocol/RootsListResult.json":                   "specs/src/control/RootsListResult.json",
	"https://xynolog.org/protocol/RunInstance.json":                       "specs/src/control/RunInstance.json",
	"https://xynolog.org/protocol/RunService.json":                        "specs/src/control/RunService.json",
	"https://xynolog.org/protocol/Runtime.json":                           "specs/src/control/Runtime.json",
	"https://xynolog.org/protocol/RuntimeStartParams.json":                "specs/src/control/RuntimeStartParams.json",
	"https://xynolog.org/protocol/RuntimeStartResult.json":                "specs/src/control/RuntimeStartResult.json",
	"https://xynolog.org/protocol/RuntimeState.json":                      "specs/src/control/RuntimeState.json",
	"https://xynolog.org/protocol/RuntimeVerdict.json":                    "specs/src/control/RuntimeVerdict.json",
	"https://xynolog.org/protocol/RuntimesStatusParams.json":              "specs/src/control/RuntimesStatusParams.json",
	"https://xynolog.org/protocol/RuntimesStatusResult.json":              "specs/src/control/RuntimesStatusResult.json",
	"https://xynolog.org/protocol/ServiceContainer.json":                  "specs/src/control/ServiceContainer.json",
	"https://xynolog.org/protocol/ServiceGroup.json":                      "specs/src/control/ServiceGroup.json",
	"https://xynolog.org/protocol/ServiceHostParams.json":                 "specs/src/control/ServiceHostParams.json",
	"https://xynolog.org/protocol/ServiceHostResult.json":                 "specs/src/control/ServiceHostResult.json",
	"https://xynolog.org/protocol/ServiceOutput.json":                     "specs/src/control/ServiceOutput.json",
	"https://xynolog.org/protocol/ServiceRole.json":                       "specs/src/control/ServiceRole.json",
	"https://xynolog.org/protocol/ServiceRunParams.json":                  "specs/src/control/ServiceRunParams.json",
	"https://xynolog.org/protocol/ServiceRunResult.json":                  "specs/src/control/ServiceRunResult.json",
	"https://xynolog.org/protocol/ServiceSignalParams.json":               "specs/src/control/ServiceSignalParams.json",
	"https://xynolog.org/protocol/ServiceSignalResult.json":               "specs/src/control/ServiceSignalResult.json",
	"https://xynolog.org/protocol/ServiceStarted.json":                    "specs/src/control/ServiceStarted.json",
	"https://xynolog.org/protocol/ServiceStatus.json":                     "specs/src/control/ServiceStatus.json",
	"https://xynolog.org/protocol/Session.json":                           "specs/src/control/Session.json",
	"https://xynolog.org/protocol/Setting.json":                           "specs/src/control/Setting.json",
	"https://xynolog.org/protocol/SettingLine.json":                       "specs/src/control/SettingLine.json",
	"https://xynolog.org/protocol/SettingsGetParams.json":                 "specs/src/control/SettingsGetParams.json",
	"https://xynolog.org/protocol/SettingsListParams.json":                "specs/src/control/SettingsListParams.json",
	"https://xynolog.org/protocol/SettingsListResult.json":                "specs/src/control/SettingsListResult.json",
	"https://xynolog.org/protocol/SettingsPathParams.json":                "specs/src/control/SettingsPathParams.json",
	"https://xynolog.org/protocol/SettingsPathResult.json":                "specs/src/control/SettingsPathResult.json",
	"https://xynolog.org/protocol/SettingsSetParams.json":                 "specs/src/control/SettingsSetParams.json",
	"https://xynolog.org/protocol/SettingsUnsetParams.json":               "specs/src/control/SettingsUnsetParams.json",
	"https://xynolog.org/protocol/StackStartParams.json":                  "specs/src/control/StackStartParams.json",
	"https://xynolog.org/protocol/StackStartResult.json":                  "specs/src/control/StackStartResult.json",
	"https://xynolog.org/protocol/StackStopParams.json":                   "specs/src/control/StackStopParams.json",
	"https://xynolog.org/protocol/StackStopResult.json":                   "specs/src/control/StackStopResult.json",
	"https://xynolog.org/protocol/StatusSnapshotParams.json":              "specs/src/control/StatusSnapshotParams.json",
	"https://xynolog.org/protocol/StatusSnapshotResult.json":              "specs/src/control/StatusSnapshotResult.json",
	"https://xynolog.org/protocol/Target.json":                            "specs/src/control/Target.json",
	"https://xynolog.org/protocol/UserAction.json":                        "specs/src/control/UserAction.json",
	"https://xynolog.org/protocol/WorkerKnowledgeBase.json":               "specs/src/control/WorkerKnowledgeBase.json",
	"https://xynolog.org/protocol/WorkersAddParams.json":                  "specs/src/control/WorkersAddParams.json",
	"https://xynolog.org/protocol/WorkersGiveParams.json":                 "specs/src/control/WorkersGiveParams.json",
	"https://xynolog.org/protocol/WorkersListParams.json":                 "specs/src/control/WorkersListParams.json",
	"https://xynolog.org/protocol/WorkersListResult.json":                 "specs/src/control/WorkersListResult.json",
	"https://xynolog.org/protocol/WorkersRemoveParams.json":               "specs/src/control/WorkersRemoveParams.json",
	"https://xynolog.org/protocol/WorkersWithdrawParams.json":             "specs/src/control/WorkersWithdrawParams.json",
	"https://xynolog.org/protocol/WorkloadStatus.json":                    "specs/src/control/WorkloadStatus.json",
	"https://xynolog.org/protocol/DispatcherConfig.json":                  "specs/src/dispatcher/DispatcherConfig.json",
	"https://xynolog.org/protocol/DispatcherHealth.json":                  "specs/src/dispatcher/DispatcherHealth.json",
	"https://xynolog.org/protocol/DispatcherMessages.json":                "specs/src/dispatcher/DispatcherMessages.json",
	"https://xynolog.org/protocol/EmbeddingConfig.json":                   "specs/src/embedding/EmbeddingConfig.json",
	"https://xynolog.org/protocol/EmbeddingRequests.json":                 "specs/src/embedding/EmbeddingRequests.json",
	"https://xynolog.org/protocol/OllamaEmbeddingConfig.json":             "specs/src/embedding/OllamaEmbeddingConfig.json",
	"https://xynolog.org/protocol/VoyageEmbeddingConfig.json":             "specs/src/embedding/VoyageEmbeddingConfig.json",
	"https://xynolog.org/protocol/ErrorsCodes.json":                       "specs/src/errors/ErrorsCodes.json",
	"https://xynolog.org/protocol/FollowerFollowCases.json":               "specs/src/follower/FollowerFollowCases.json",
	"https://xynolog.org/protocol/FollowerFollowing.json":                 "specs/src/follower/FollowerFollowing.json",
	"https://xynolog.org/protocol/GatewayConfig.json":                     "specs/src/gateway/GatewayConfig.json",
	"https://xynolog.org/protocol/GatewayMediaToken.json":                 "specs/src/gateway/GatewayMediaToken.json",
	"https://xynolog.org/protocol/GatewayMessages.json":                   "specs/src/gateway/GatewayMessages.json",
	"https://xynolog.org/protocol/GatewayResponseHeaders.json":            "specs/src/gateway/GatewayResponseHeaders.json",
	"https://xynolog.org/protocol/GraphCodecCases.json":                   "specs/src/graph/GraphCodecCases.json",
	"https://xynolog.org/protocol/GraphConfig.json":                       "specs/src/graph/GraphConfig.json",
	"https://xynolog.org/protocol/GraphDatabaseCases.json":                "specs/src/graph/GraphDatabaseCases.json",
	"https://xynolog.org/protocol/GraphSchema.json":                       "specs/src/graph/GraphSchema.json",
	"https://xynolog.org/protocol/GraphStoreCases.json":                   "specs/src/graph/GraphStoreCases.json",
	"https://xynolog.org/protocol/JanusGraphConfig.json":                  "specs/src/graph/JanusGraphConfig.json",
	"https://xynolog.org/protocol/MemoryGraphConfig.json":                 "specs/src/graph/MemoryGraphConfig.json",
	"https://xynolog.org/protocol/Neo4jGraphConfig.json":                  "specs/src/graph/Neo4jGraphConfig.json",
	"https://xynolog.org/protocol/Neo4jUri.json":                          "specs/src/graph/Neo4jUri.json",
	"https://xynolog.org/protocol/IdentifiersKinds.json":                  "specs/src/identifiers/IdentifiersKinds.json",
	"https://xynolog.org/protocol/IdentifiersLinkCases.json":              "specs/src/identifiers/IdentifiersLinkCases.json",
	"https://xynolog.org/protocol/InferenceDriverCases.json":              "specs/src/inference/InferenceDriverCases.json",
	"https://xynolog.org/protocol/InferenceProviderKeys.json":             "specs/src/inference/InferenceProviderKeys.json",
	"https://xynolog.org/protocol/JobsBudgets.json":                       "specs/src/jobs/JobsBudgets.json",
	"https://xynolog.org/protocol/JobsFilterCases.json":                   "specs/src/jobs/JobsFilterCases.json",
	"https://xynolog.org/protocol/JobsIdCases.json":                       "specs/src/jobs/JobsIdCases.json",
	"https://xynolog.org/protocol/JobsRetryCases.json":                    "specs/src/jobs/JobsRetryCases.json",
	"https://xynolog.org/protocol/JobsStorage.json":                       "specs/src/jobs/JobsStorage.json",
	"https://xynolog.org/protocol/JobsTurnCases.json":                     "specs/src/jobs/JobsTurnCases.json",
	"https://xynolog.org/protocol/JsonBinaryCases.json":                   "specs/src/json/JsonBinaryCases.json",
	"https://xynolog.org/protocol/JsonNumberCases.json":                   "specs/src/json/JsonNumberCases.json",
	"https://xynolog.org/protocol/KbIdentityCases.json":                   "specs/src/kb-identity/KbIdentityCases.json",
	"https://xynolog.org/protocol/ProjectConfig.json":                     "specs/src/kb-identity/ProjectConfig.json",
	"https://xynolog.org/protocol/LibrarianAnswerFormats.json":            "specs/src/librarian/LibrarianAnswerFormats.json",
	"https://xynolog.org/protocol/LibrarianConfig.json":                   "specs/src/librarian/LibrarianConfig.json",
	"https://xynolog.org/protocol/LibrarianDeriveViewsCases.json":         "specs/src/librarian/LibrarianDeriveViewsCases.json",
	"https://xynolog.org/protocol/LibrarianEngineConfig.json":             "specs/src/librarian/LibrarianEngineConfig.json",
	"https://xynolog.org/protocol/LibrarianFollowed.json":                 "specs/src/librarian/LibrarianFollowed.json",
	"https://xynolog.org/protocol/LibrarianHealth.json":                   "specs/src/librarian/LibrarianHealth.json",
	"https://xynolog.org/protocol/LibrarianKnowledgeGraphCases.json":      "specs/src/librarian/LibrarianKnowledgeGraphCases.json",
	"https://xynolog.org/protocol/LibrarianMessages.json":                 "specs/src/librarian/LibrarianMessages.json",
	"https://xynolog.org/protocol/LibrarianModelAsked.json":               "specs/src/librarian/LibrarianModelAsked.json",
	"https://xynolog.org/protocol/LibrarianPlaces.json":                   "specs/src/librarian/LibrarianPlaces.json",
	"https://xynolog.org/protocol/LibrarianPromptCases.json":              "specs/src/librarian/LibrarianPromptCases.json",
	"https://xynolog.org/protocol/LibrarianReplyCases.json":               "specs/src/librarian/LibrarianReplyCases.json",
	"https://xynolog.org/protocol/LibrarianScoreCases.json":               "specs/src/librarian/LibrarianScoreCases.json",
	"https://xynolog.org/protocol/LibrarianSearchCases.json":              "specs/src/librarian/LibrarianSearchCases.json",
	"https://xynolog.org/protocol/LibrarianStoreAsked.json":               "specs/src/librarian/LibrarianStoreAsked.json",
	"https://xynolog.org/protocol/LibrarianWindowCases.json":              "specs/src/librarian/LibrarianWindowCases.json",
	"https://xynolog.org/protocol/LibrarianPromptScore.json":              "specs/src/librarian/elements/LibrarianPromptScore.json",
	"https://xynolog.org/protocol/LibrarianPromptSuggestion.json":         "specs/src/librarian/elements/LibrarianPromptSuggestion.json",
	"https://xynolog.org/protocol/LocalesRegistry.json":                   "specs/src/locales/LocalesRegistry.json",
	"https://xynolog.org/protocol/LocalesTagCases.json":                   "specs/src/locales/LocalesTagCases.json",
	"https://xynolog.org/protocol/McpTools.json":                          "specs/src/mcp/McpTools.json",
	"https://xynolog.org/protocol/MediaTypesCases.json":                   "specs/src/media-types/MediaTypesCases.json",
	"https://xynolog.org/protocol/MediaTypesRegistry.json":                "specs/src/media-types/MediaTypesRegistry.json",
	"https://xynolog.org/protocol/PrincipalsCases.json":                   "specs/src/principals/PrincipalsCases.json",
	"https://xynolog.org/protocol/PrincipalsKindCases.json":               "specs/src/principals/PrincipalsKindCases.json",
	"https://xynolog.org/protocol/PrincipalsNamingCases.json":             "specs/src/principals/PrincipalsNamingCases.json",
	"https://xynolog.org/protocol/PrincipalsRoles.json":                   "specs/src/principals/PrincipalsRoles.json",
	"https://xynolog.org/protocol/ResourcesReaderCases.json":              "specs/src/resources/ResourcesReaderCases.json",
	"https://xynolog.org/protocol/RetryCases.json":                        "specs/src/retry/RetryCases.json",
	"https://xynolog.org/protocol/RetryRules.json":                        "specs/src/retry/RetryRules.json",
	"https://xynolog.org/protocol/SdkTelemetryTelemetry.json":             "specs/src/sdk-telemetry/SdkTelemetryTelemetry.json",
	"https://xynolog.org/protocol/ServiceEnvironmentBootRefusals.json":    "specs/src/service-environment/ServiceEnvironmentBootRefusals.json",
	"https://xynolog.org/protocol/ServiceEnvironmentVariables.json":       "specs/src/service-environment/ServiceEnvironmentVariables.json",
	"https://xynolog.org/protocol/ServiceTelemetryLogLines.json":          "specs/src/service-telemetry/ServiceTelemetryLogLines.json",
	"https://xynolog.org/protocol/ServiceTelemetryMessages.json":          "specs/src/service-telemetry/ServiceTelemetryMessages.json",
	"https://xynolog.org/protocol/ServiceTelemetryTelemetry.json":         "specs/src/service-telemetry/ServiceTelemetryTelemetry.json",
	"https://xynolog.org/protocol/ClientSecretForm.json":                  "specs/src/session/ClientSecretForm.json",
	"https://xynolog.org/protocol/OpenResource.json":                      "specs/src/session/OpenResource.json",
	"https://xynolog.org/protocol/SessionCacheCases.json":                 "specs/src/session/SessionCacheCases.json",
	"https://xynolog.org/protocol/SessionCases.json":                      "specs/src/session/SessionCases.json",
	"https://xynolog.org/protocol/SessionClientAssertionCases.json":       "specs/src/session/SessionClientAssertionCases.json",
	"https://xynolog.org/protocol/SessionEndReason.json":                  "specs/src/session/SessionEndReason.json",
	"https://xynolog.org/protocol/SessionGatewayUrlCases.json":            "specs/src/session/SessionGatewayUrlCases.json",
	"https://xynolog.org/protocol/SessionOauth.json":                      "specs/src/session/SessionOauth.json",
	"https://xynolog.org/protocol/SessionOpenResourceCases.json":          "specs/src/session/SessionOpenResourceCases.json",
	"https://xynolog.org/protocol/SessionPersistedCases.json":             "specs/src/session/SessionPersistedCases.json",
	"https://xynolog.org/protocol/SessionRegistryCases.json":              "specs/src/session/SessionRegistryCases.json",
	"https://xynolog.org/protocol/SessionRegistryErrorsCases.json":        "specs/src/session/SessionRegistryErrorsCases.json",
	"https://xynolog.org/protocol/SessionStored.json":                     "specs/src/session/SessionStored.json",
	"https://xynolog.org/protocol/StoredSession.json":                     "specs/src/session/StoredSession.json",
	"https://xynolog.org/protocol/SignIn.json":                            "specs/src/sign-in-store/SignIn.json",
	"https://xynolog.org/protocol/SignInStoreCases.json":                  "specs/src/sign-in-store/SignInStoreCases.json",
	"https://xynolog.org/protocol/SignInStoreNames.json":                  "specs/src/sign-in-store/SignInStoreNames.json",
	"https://xynolog.org/protocol/SignInStoreOwnerOnly.json":              "specs/src/sign-in-store/SignInStoreOwnerOnly.json",
	"https://xynolog.org/protocol/System.json":                            "specs/src/sign-in-store/System.json",
	"https://xynolog.org/protocol/SmelterApplied.json":                    "specs/src/smelter/SmelterApplied.json",
	"https://xynolog.org/protocol/SmelterChunking.json":                   "specs/src/smelter/SmelterChunking.json",
	"https://xynolog.org/protocol/SmelterConfig.json":                     "specs/src/smelter/SmelterConfig.json",
	"https://xynolog.org/protocol/SmelterHealth.json":                     "specs/src/smelter/SmelterHealth.json",
	"https://xynolog.org/protocol/SmelterMessages.json":                   "specs/src/smelter/SmelterMessages.json",
	"https://xynolog.org/protocol/SmelterReconcileCases.json":             "specs/src/smelter/SmelterReconcileCases.json",
	"https://xynolog.org/protocol/SmelterReconcileSummary.json":           "specs/src/smelter/SmelterReconcileSummary.json",
	"https://xynolog.org/protocol/HostPort.json":                          "specs/src/stack/HostPort.json",
	"https://xynolog.org/protocol/Image.json":                             "specs/src/stack/Image.json",
	"https://xynolog.org/protocol/Inference.json":                         "specs/src/stack/Inference.json",
	"https://xynolog.org/protocol/Issuer.json":                            "specs/src/stack/Issuer.json",
	"https://xynolog.org/protocol/JobEngines.json":                        "specs/src/stack/JobEngines.json",
	"https://xynolog.org/protocol/KnowledgeIndex.json":                    "specs/src/stack/KnowledgeIndex.json",
	"https://xynolog.org/protocol/MemoryLimit.json":                       "specs/src/stack/MemoryLimit.json",
	"https://xynolog.org/protocol/Metadata.json":                          "specs/src/stack/Metadata.json",
	"https://xynolog.org/protocol/Provider.json":                          "specs/src/stack/Provider.json",
	"https://xynolog.org/protocol/Resources.json":                         "specs/src/stack/Resources.json",
	"https://xynolog.org/protocol/Runner.json":                            "specs/src/stack/Runner.json",
	"https://xynolog.org/protocol/SecretRef.json":                         "specs/src/stack/SecretRef.json",
	"https://xynolog.org/protocol/StackApiVersion.json":                   "specs/src/stack/StackApiVersion.json",
	"https://xynolog.org/protocol/StackCases.json":                        "specs/src/stack/StackCases.json",
	"https://xynolog.org/protocol/StackKnowledgeBase.json":                "specs/src/stack/StackKnowledgeBase.json",
	"https://xynolog.org/protocol/VectorStore.json":                       "specs/src/stack/VectorStore.json",
	"https://xynolog.org/protocol/WorkerName.json":                        "specs/src/stack/WorkerName.json",
	"https://xynolog.org/protocol/WorkerPool.json":                        "specs/src/stack/WorkerPool.json",
	"https://xynolog.org/protocol/StewardFollowed.json":                   "specs/src/steward/StewardFollowed.json",
	"https://xynolog.org/protocol/StewardIdCases.json":                    "specs/src/steward/StewardIdCases.json",
	"https://xynolog.org/protocol/StewardLookCases.json":                  "specs/src/steward/StewardLookCases.json",
	"https://xynolog.org/protocol/StewardPauseCases.json":                 "specs/src/steward/StewardPauseCases.json",
	"https://xynolog.org/protocol/StewardRuleCases.json":                  "specs/src/steward/StewardRuleCases.json",
	"https://xynolog.org/protocol/StewardRulePart.json":                   "specs/src/steward/StewardRulePart.json",
	"https://xynolog.org/protocol/StewardRules.json":                      "specs/src/steward/StewardRules.json",
	"https://xynolog.org/protocol/StewardWords.json":                      "specs/src/steward/StewardWords.json",
	"https://xynolog.org/protocol/TextAnchoredTextCases.json":             "specs/src/text/TextAnchoredTextCases.json",
	"https://xynolog.org/protocol/TextChunkCases.json":                    "specs/src/text/TextChunkCases.json",
	"https://xynolog.org/protocol/TextDecodeCases.json":                   "specs/src/text/TextDecodeCases.json",
	"https://xynolog.org/protocol/TextEncodingCases.json":                 "specs/src/text/TextEncodingCases.json",
	"https://xynolog.org/protocol/TextOffsetCases.json":                   "specs/src/text/TextOffsetCases.json",
	"https://xynolog.org/protocol/TextUnpackCases.json":                   "specs/src/text/TextUnpackCases.json",
	"https://xynolog.org/protocol/MemoryVectorsConfig.json":               "specs/src/vectors/MemoryVectorsConfig.json",
	"https://xynolog.org/protocol/QdrantVectorsConfig.json":               "specs/src/vectors/QdrantVectorsConfig.json",
	"https://xynolog.org/protocol/VectorsConfig.json":                     "specs/src/vectors/VectorsConfig.json",
	"https://xynolog.org/protocol/VectorsPayloadCases.json":               "specs/src/vectors/VectorsPayloadCases.json",
	"https://xynolog.org/protocol/VectorsStoreCases.json":                 "specs/src/vectors/VectorsStoreCases.json",
	"https://xynolog.org/protocol/VectorsTokenCases.json":                 "specs/src/vectors/VectorsTokenCases.json",
	"https://xynolog.org/protocol/WeaverConfig.json":                      "specs/src/weaver/WeaverConfig.json",
	"https://xynolog.org/protocol/WeaverFoldCases.json":                   "specs/src/weaver/WeaverFoldCases.json",
	"https://xynolog.org/protocol/WeaverFolded.json":                      "specs/src/weaver/WeaverFolded.json",
	"https://xynolog.org/protocol/WeaverHealth.json":                      "specs/src/weaver/WeaverHealth.json",
	"https://xynolog.org/protocol/WeaverMessages.json":                    "specs/src/weaver/WeaverMessages.json",
	"https://xynolog.org/protocol/WorkerActiveJob.json":                   "specs/src/worker/WorkerActiveJob.json",
	"https://xynolog.org/protocol/WorkerAnswerFormats.json":               "specs/src/worker/WorkerAnswerFormats.json",
	"https://xynolog.org/protocol/WorkerChunkPlanCases.json":              "specs/src/worker/WorkerChunkPlanCases.json",
	"https://xynolog.org/protocol/WorkerCitationCases.json":               "specs/src/worker/WorkerCitationCases.json",
	"https://xynolog.org/protocol/WorkerConfig.json":                      "specs/src/worker/WorkerConfig.json",
	"https://xynolog.org/protocol/WorkerEngineConfig.json":                "specs/src/worker/WorkerEngineConfig.json",
	"https://xynolog.org/protocol/WorkerEngineHealth.json":                "specs/src/worker/WorkerEngineHealth.json",
	"https://xynolog.org/protocol/WorkerExtractionCases.json":             "specs/src/worker/WorkerExtractionCases.json",
	"https://xynolog.org/protocol/WorkerFailureClassCases.json":           "specs/src/worker/WorkerFailureClassCases.json",
	"https://xynolog.org/protocol/WorkerGenerationChoices.json":           "specs/src/worker/WorkerGenerationChoices.json",
	"https://xynolog.org/protocol/WorkerHealth.json":                      "specs/src/worker/WorkerHealth.json",
	"https://xynolog.org/protocol/WorkerKnowledgeBaseConfig.json":         "specs/src/worker/WorkerKnowledgeBaseConfig.json",
	"https://xynolog.org/protocol/WorkerKnowledgeBaseHealth.json":         "specs/src/worker/WorkerKnowledgeBaseHealth.json",
	"https://xynolog.org/protocol/WorkerMessages.json":                    "specs/src/worker/WorkerMessages.json",
	"https://xynolog.org/protocol/WorkerModelEngineConfig.json":           "specs/src/worker/WorkerModelEngineConfig.json",
	"https://xynolog.org/protocol/WorkerParserCases.json":                 "specs/src/worker/WorkerParserCases.json",
	"https://xynolog.org/protocol/WorkerPromptCases.json":                 "specs/src/worker/WorkerPromptCases.json",
	"https://xynolog.org/protocol/WorkerReaderEngineConfig.json":          "specs/src/worker/WorkerReaderEngineConfig.json",
}

// LoadSchema is the schema whose $id is id, of the tree laid at root, as its
// JSON. Protocol states no schema of any other $id than SchemaIDs names.
func LoadSchema(root string, id string) json.RawMessage {
	return loadNamed[json.RawMessage](root, schemaFiles, id)
}

// LoadOpenapi is the OpenAPI document specs/src/openapi.json, bundled as one
// file, specs/openapi.json, of the tree laid at root, as its JSON.
func LoadOpenapi(root string) json.RawMessage {
	return load[json.RawMessage](root, "specs/openapi.json")
}

// LoadArchivistOpenapi is the OpenAPI document
// specs/src/archivist/openapi.json, bundled as one file,
// specs/archivist.openapi.json, of the tree laid at root, as its JSON.
func LoadArchivistOpenapi(root string) json.RawMessage {
	return load[json.RawMessage](root, "specs/archivist.openapi.json")
}

// CorpusCase is a case of a suite of the conformance corpus: its name, and
// its JSON.
type CorpusCase struct {
	Name string
	JSON json.RawMessage
}

// LoadSdkSuite is every case of the corpus's sdk suite, of the tree laid at
// root: its layers' in their order, each layer's by name.
func LoadSdkSuite(root string) []CorpusCase {
	return []CorpusCase{
		{Name: "attach-gate", JSON: load[json.RawMessage](root, "conformance/sdk/wire/attach-gate.json")},
		{Name: "chunked-stream", JSON: load[json.RawMessage](root, "conformance/sdk/wire/chunked-stream.json")},
		{Name: "content-add-anchored-text", JSON: load[json.RawMessage](root, "conformance/sdk/wire/content-add-anchored-text.json")},
		{Name: "content-add-representation", JSON: load[json.RawMessage](root, "conformance/sdk/wire/content-add-representation.json")},
		{Name: "content-read", JSON: load[json.RawMessage](root, "conformance/sdk/wire/content-read.json")},
		{Name: "content-upload", JSON: load[json.RawMessage](root, "conformance/sdk/wire/content-upload.json")},
		{Name: "content-upload-representations", JSON: load[json.RawMessage](root, "conformance/sdk/wire/content-upload-representations.json")},
		{Name: "conversation-read", JSON: load[json.RawMessage](root, "conformance/sdk/wire/conversation-read.json")},
		{Name: "dedup-window", JSON: load[json.RawMessage](root, "conformance/sdk/wire/dedup-window.json")},
		{Name: "emit-answer-lost", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-answer-lost.json")},
		{Name: "emit-budget-renewed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-budget-renewed.json")},
		{Name: "emit-budget-spent", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-budget-spent.json")},
		{Name: "emit-counted", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-counted.json")},
		{Name: "emit-credential-limit-renewed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-credential-limit-renewed.json")},
		{Name: "emit-credential-refused-twice", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-credential-refused-twice.json")},
		{Name: "emit-credential-renewed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-credential-renewed.json")},
		{Name: "emit-keyed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-keyed.json")},
		{Name: "emit-rate-limited", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-rate-limited.json")},
		{Name: "emit-refused", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-refused.json")},
		{Name: "emit-trace-dropped", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-trace-dropped.json")},
		{Name: "emit-uncounted", JSON: load[json.RawMessage](root, "conformance/sdk/wire/emit-uncounted.json")},
		{Name: "failure-codes", JSON: load[json.RawMessage](root, "conformance/sdk/wire/failure-codes.json")},
		{Name: "frame-trace", JSON: load[json.RawMessage](root, "conformance/sdk/wire/frame-trace.json")},
		{Name: "frame-trace-dropped", JSON: load[json.RawMessage](root, "conformance/sdk/wire/frame-trace-dropped.json")},
		{Name: "gateway-operations", JSON: load[json.RawMessage](root, "conformance/sdk/wire/gateway-operations.json")},
		{Name: "given-text-upload", JSON: load[json.RawMessage](root, "conformance/sdk/wire/given-text-upload.json")},
		{Name: "job-cancel-outcomes", JSON: load[json.RawMessage](root, "conformance/sdk/wire/job-cancel-outcomes.json")},
		{Name: "job-create", JSON: load[json.RawMessage](root, "conformance/sdk/wire/job-create.json")},
		{Name: "media-url", JSON: load[json.RawMessage](root, "conformance/sdk/wire/media-url.json")},
		{Name: "message-upload", JSON: load[json.RawMessage](root, "conformance/sdk/wire/message-upload.json")},
		{Name: "message-upload-answer-lost", JSON: load[json.RawMessage](root, "conformance/sdk/wire/message-upload-answer-lost.json")},
		{Name: "number-written", JSON: load[json.RawMessage](root, "conformance/sdk/wire/number-written.json")},
		{Name: "outage", JSON: load[json.RawMessage](root, "conformance/sdk/wire/outage.json")},
		{Name: "overlap-dedup", JSON: load[json.RawMessage](root, "conformance/sdk/wire/overlap-dedup.json")},
		{Name: "passing-across-drop", JSON: load[json.RawMessage](root, "conformance/sdk/wire/passing-across-drop.json")},
		{Name: "passing-across-handoff", JSON: load[json.RawMessage](root, "conformance/sdk/wire/passing-across-handoff.json")},
		{Name: "pending-replies", JSON: load[json.RawMessage](root, "conformance/sdk/wire/pending-replies.json")},
		{Name: "read-unanswered", JSON: load[json.RawMessage](root, "conformance/sdk/wire/read-unanswered.json")},
		{Name: "refused-across-handoff", JSON: load[json.RawMessage](root, "conformance/sdk/wire/refused-across-handoff.json")},
		{Name: "representation-answer-lost", JSON: load[json.RawMessage](root, "conformance/sdk/wire/representation-answer-lost.json")},
		{Name: "representation-refused", JSON: load[json.RawMessage](root, "conformance/sdk/wire/representation-refused.json")},
		{Name: "request-abandoned", JSON: load[json.RawMessage](root, "conformance/sdk/wire/request-abandoned.json")},
		{Name: "request-abandoned-waiting", JSON: load[json.RawMessage](root, "conformance/sdk/wire/request-abandoned-waiting.json")},
		{Name: "request-closed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/request-closed.json")},
		{Name: "request-credential-limit-refused-twice", JSON: load[json.RawMessage](root, "conformance/sdk/wire/request-credential-limit-refused-twice.json")},
		{Name: "request-credential-renewed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/request-credential-renewed.json")},
		{Name: "request-reply", JSON: load[json.RawMessage](root, "conformance/sdk/wire/request-reply.json")},
		{Name: "request-timeout", JSON: load[json.RawMessage](root, "conformance/sdk/wire/request-timeout.json")},
		{Name: "request-unanswerable", JSON: load[json.RawMessage](root, "conformance/sdk/wire/request-unanswerable.json")},
		{Name: "request-unsubscribed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/request-unsubscribed.json")},
		{Name: "resumption", JSON: load[json.RawMessage](root, "conformance/sdk/wire/resumption.json")},
		{Name: "stream-credential-limit-renewed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/stream-credential-limit-renewed.json")},
		{Name: "stream-credential-renewed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/stream-credential-renewed.json")},
		{Name: "stream-rate-limited", JSON: load[json.RawMessage](root, "conformance/sdk/wire/stream-rate-limited.json")},
		{Name: "subscribe-matrix", JSON: load[json.RawMessage](root, "conformance/sdk/wire/subscribe-matrix.json")},
		{Name: "telemetry", JSON: load[json.RawMessage](root, "conformance/sdk/wire/telemetry.json")},
		{Name: "unauthenticated", JSON: load[json.RawMessage](root, "conformance/sdk/wire/unauthenticated.json")},
		{Name: "unreachable", JSON: load[json.RawMessage](root, "conformance/sdk/wire/unreachable.json")},
		{Name: "upload-answer-lost", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-answer-lost.json")},
		{Name: "upload-cancelled", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-cancelled.json")},
		{Name: "upload-credential-renewed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-credential-renewed.json")},
		{Name: "upload-held-resized", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-held-resized.json")},
		{Name: "upload-keyed", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-keyed.json")},
		{Name: "upload-progress", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-progress.json")},
		{Name: "upload-representations-progress", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-representations-progress.json")},
		{Name: "upload-unanswered", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-unanswered.json")},
		{Name: "upload-unsized-progress", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-unsized-progress.json")},
		{Name: "upload-unsized-unanswered", JSON: load[json.RawMessage](root, "conformance/sdk/wire/upload-unsized-unanswered.json")},
		{Name: "anchored-text-read", JSON: load[json.RawMessage](root, "conformance/sdk/live/anchored-text-read.json")},
		{Name: "body-updated-appends", JSON: load[json.RawMessage](root, "conformance/sdk/live/body-updated-appends.json")},
		{Name: "closed-read", JSON: load[json.RawMessage](root, "conformance/sdk/live/closed-read.json")},
		{Name: "closed-while-fetching", JSON: load[json.RawMessage](root, "conformance/sdk/live/closed-while-fetching.json")},
		{Name: "coalescing", JSON: load[json.RawMessage](root, "conformance/sdk/live/coalescing.json")},
		{Name: "concurrent-observations", JSON: load[json.RawMessage](root, "conformance/sdk/live/concurrent-observations.json")},
		{Name: "disposal", JSON: load[json.RawMessage](root, "conformance/sdk/live/disposal.json")},
		{Name: "failed-is-a-state", JSON: load[json.RawMessage](root, "conformance/sdk/live/failed-is-a-state.json")},
		{Name: "first-observation", JSON: load[json.RawMessage](root, "conformance/sdk/live/first-observation.json")},
		{Name: "first-open", JSON: load[json.RawMessage](root, "conformance/sdk/live/first-open.json")},
		{Name: "fresh", JSON: load[json.RawMessage](root, "conformance/sdk/live/fresh.json")},
		{Name: "generation-retried", JSON: load[json.RawMessage](root, "conformance/sdk/live/generation-retried.json")},
		{Name: "invalidate-empty-key", JSON: load[json.RawMessage](root, "conformance/sdk/live/invalidate-empty-key.json")},
		{Name: "invalidate-while-fetching", JSON: load[json.RawMessage](root, "conformance/sdk/live/invalidate-while-fetching.json")},
		{Name: "invalidation", JSON: load[json.RawMessage](root, "conformance/sdk/live/invalidation.json")},
		{Name: "job-across-drop", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-across-drop.json")},
		{Name: "job-announced", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-announced.json")},
		{Name: "job-asked-to-stop", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-asked-to-stop.json")},
		{Name: "job-cancelled", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-cancelled.json")},
		{Name: "job-cancelled-unheard", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-cancelled-unheard.json")},
		{Name: "job-created", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-created.json")},
		{Name: "job-failed", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-failed.json")},
		{Name: "job-failed-unheard", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-failed-unheard.json")},
		{Name: "job-given-back", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-given-back.json")},
		{Name: "job-let-go", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-let-go.json")},
		{Name: "job-refused-announcement", JSON: load[json.RawMessage](root, "conformance/sdk/live/job-refused-announcement.json")},
		{Name: "keys-are-independent", JSON: load[json.RawMessage](root, "conformance/sdk/live/keys-are-independent.json")},
		{Name: "missed-while-down", JSON: load[json.RawMessage](root, "conformance/sdk/live/missed-while-down.json")},
		{Name: "patch-while-fetching", JSON: load[json.RawMessage](root, "conformance/sdk/live/patch-while-fetching.json")},
		{Name: "reconnect", JSON: load[json.RawMessage](root, "conformance/sdk/live/reconnect.json")},
		{Name: "recorded-before-the-scope", JSON: load[json.RawMessage](root, "conformance/sdk/live/recorded-before-the-scope.json")},
		{Name: "recorded-while-away", JSON: load[json.RawMessage](root, "conformance/sdk/live/recorded-while-away.json")},
		{Name: "recorded-while-down", JSON: load[json.RawMessage](root, "conformance/sdk/live/recorded-while-down.json")},
		{Name: "refresh-failure-keeps-value", JSON: load[json.RawMessage](root, "conformance/sdk/live/refresh-failure-keeps-value.json")},
		{Name: "rehydration", JSON: load[json.RawMessage](root, "conformance/sdk/live/rehydration.json")},
		{Name: "removed", JSON: load[json.RawMessage](root, "conformance/sdk/live/removed.json")},
		{Name: "retry-once", JSON: load[json.RawMessage](root, "conformance/sdk/live/retry-once.json")},
		{Name: "scope-by-observation", JSON: load[json.RawMessage](root, "conformance/sdk/live/scope-by-observation.json")},
		{Name: "second-observation", JSON: load[json.RawMessage](root, "conformance/sdk/live/second-observation.json")},
		{Name: "vocabulary-added", JSON: load[json.RawMessage](root, "conformance/sdk/live/vocabulary-added.json")},
		{Name: "write-while-fetching", JSON: load[json.RawMessage](root, "conformance/sdk/live/write-while-fetching.json")},
	}
}

// LoadWorkerSuite is every case of the corpus's worker suite, of the tree
// laid at root: its layers' in their order, each layer's by name.
func LoadWorkerSuite(root string) []CorpusCase {
	return []CorpusCase{
		{Name: "announcement-while-held", JSON: load[json.RawMessage](root, "conformance/worker/cases/announcement-while-held.json")},
		{Name: "checkpoint-read", JSON: load[json.RawMessage](root, "conformance/worker/cases/checkpoint-read.json")},
		{Name: "claim-on-announcement", JSON: load[json.RawMessage](root, "conformance/worker/cases/claim-on-announcement.json")},
		{Name: "claim-on-refused-announcement", JSON: load[json.RawMessage](root, "conformance/worker/cases/claim-on-refused-announcement.json")},
		{Name: "claim-on-reopen", JSON: load[json.RawMessage](root, "conformance/worker/cases/claim-on-reopen.json")},
		{Name: "claim-on-start", JSON: load[json.RawMessage](root, "conformance/worker/cases/claim-on-start.json")},
		{Name: "claim-timeout", JSON: load[json.RawMessage](root, "conformance/worker/cases/claim-timeout.json")},
		{Name: "commit-ack-lost", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-ack-lost.json")},
		{Name: "commit-ack-unreadable", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-ack-unreadable.json")},
		{Name: "commit-ack-unreadable-twice", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-ack-unreadable-twice.json")},
		{Name: "commit-acknowledged", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-acknowledged.json")},
		{Name: "commit-empty", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-empty.json")},
		{Name: "commit-forbidden", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-forbidden.json")},
		{Name: "commit-gateway-unavailable", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-gateway-unavailable.json")},
		{Name: "commit-given-up", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-given-up.json")},
		{Name: "commit-never-acknowledged", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-never-acknowledged.json")},
		{Name: "commit-peer-unavailable", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-peer-unavailable.json")},
		{Name: "commit-refused", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-refused.json")},
		{Name: "commit-refused-at-last", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-refused-at-last.json")},
		{Name: "commit-stop-asked", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-stop-asked.json")},
		{Name: "commit-stopped", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-stopped.json")},
		{Name: "commit-time-spent", JSON: load[json.RawMessage](root, "conformance/worker/cases/commit-time-spent.json")},
		{Name: "end-not-found", JSON: load[json.RawMessage](root, "conformance/worker/cases/end-not-found.json")},
		{Name: "end-owed", JSON: load[json.RawMessage](root, "conformance/worker/cases/end-owed.json")},
		{Name: "end-refused", JSON: load[json.RawMessage](root, "conformance/worker/cases/end-refused.json")},
		{Name: "end-said-again", JSON: load[json.RawMessage](root, "conformance/worker/cases/end-said-again.json")},
		{Name: "fail", JSON: load[json.RawMessage](root, "conformance/worker/cases/fail.json")},
		{Name: "handover", JSON: load[json.RawMessage](root, "conformance/worker/cases/handover.json")},
		{Name: "held-before", JSON: load[json.RawMessage](root, "conformance/worker/cases/held-before.json")},
		{Name: "job-trace", JSON: load[json.RawMessage](root, "conformance/worker/cases/job-trace.json")},
		{Name: "job-trace-dropped", JSON: load[json.RawMessage](root, "conformance/worker/cases/job-trace-dropped.json")},
		{Name: "job-trace-elsewhere", JSON: load[json.RawMessage](root, "conformance/worker/cases/job-trace-elsewhere.json")},
		{Name: "job-trace-traceless", JSON: load[json.RawMessage](root, "conformance/worker/cases/job-trace-traceless.json")},
		{Name: "job-trace-untraced", JSON: load[json.RawMessage](root, "conformance/worker/cases/job-trace-untraced.json")},
		{Name: "lifecycle", JSON: load[json.RawMessage](root, "conformance/worker/cases/lifecycle.json")},
		{Name: "limits", JSON: load[json.RawMessage](root, "conformance/worker/cases/limits.json")},
		{Name: "malformed-params", JSON: load[json.RawMessage](root, "conformance/worker/cases/malformed-params.json")},
		{Name: "malformed-reply", JSON: load[json.RawMessage](root, "conformance/worker/cases/malformed-reply.json")},
		{Name: "no-longer-held", JSON: load[json.RawMessage](root, "conformance/worker/cases/no-longer-held.json")},
		{Name: "none-pending", JSON: load[json.RawMessage](root, "conformance/worker/cases/none-pending.json")},
		{Name: "not-registered", JSON: load[json.RawMessage](root, "conformance/worker/cases/not-registered.json")},
		{Name: "one-claim-in-flight", JSON: load[json.RawMessage](root, "conformance/worker/cases/one-claim-in-flight.json")},
		{Name: "refusal", JSON: load[json.RawMessage](root, "conformance/worker/cases/refusal.json")},
		{Name: "registration-refused", JSON: load[json.RawMessage](root, "conformance/worker/cases/registration-refused.json")},
		{Name: "resource-job", JSON: load[json.RawMessage](root, "conformance/worker/cases/resource-job.json")},
		{Name: "stall", JSON: load[json.RawMessage](root, "conformance/worker/cases/stall.json")},
		{Name: "stop-asked", JSON: load[json.RawMessage](root, "conformance/worker/cases/stop-asked.json")},
		{Name: "stop-asked-before", JSON: load[json.RawMessage](root, "conformance/worker/cases/stop-asked-before.json")},
		{Name: "stop-missed", JSON: load[json.RawMessage](root, "conformance/worker/cases/stop-missed.json")},
		{Name: "stop-unanswered", JSON: load[json.RawMessage](root, "conformance/worker/cases/stop-unanswered.json")},
		{Name: "stop-while-claiming", JSON: load[json.RawMessage](root, "conformance/worker/cases/stop-while-claiming.json")},
		{Name: "stop-while-ending", JSON: load[json.RawMessage](root, "conformance/worker/cases/stop-while-ending.json")},
		{Name: "stop-while-held", JSON: load[json.RawMessage](root, "conformance/worker/cases/stop-while-held.json")},
		{Name: "stop-while-idle", JSON: load[json.RawMessage](root, "conformance/worker/cases/stop-while-idle.json")},
		{Name: "text-job", JSON: load[json.RawMessage](root, "conformance/worker/cases/text-job.json")},
		{Name: "vitals", JSON: load[json.RawMessage](root, "conformance/worker/cases/vitals.json")},
	}
}
