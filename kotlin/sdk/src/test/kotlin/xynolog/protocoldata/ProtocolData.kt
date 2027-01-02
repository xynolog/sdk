// Generated from the catalog of Protocol's printed tree; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import java.nio.file.Path

/** Protocol's printed tree, read: each table as its type, each schema by its `$id`, each OpenAPI document and each suite of the conformance corpus as its JSON, each from the tree laid at the root it is given; and the lists of every table and every schema's `$id`. */
@Generated
public object ProtocolData {
    /** specs/src/annotations/builder-cases.json of the tree laid at `root`, read as `AnnotationsBuilderCasesTable`. */
    @JvmStatic
    public fun annotationsBuilderCases(root: Path): AnnotationsBuilderCasesTable = readTable(root, "specs/src/annotations/builder-cases.json", AnnotationsBuilderCasesTable.serializer())

    /** specs/src/annotations/id-cases.json of the tree laid at `root`, read as `AnnotationsIdCasesTable`. */
    @JvmStatic
    public fun annotationsIdCases(root: Path): AnnotationsIdCasesTable = readTable(root, "specs/src/annotations/id-cases.json", AnnotationsIdCasesTable.serializer())

    /** specs/src/annotations/media-fragment-cases.json of the tree laid at `root`, read as `AnnotationsMediaFragmentCasesTable`. */
    @JvmStatic
    public fun annotationsMediaFragmentCases(root: Path): AnnotationsMediaFragmentCasesTable = readTable(root, "specs/src/annotations/media-fragment-cases.json", AnnotationsMediaFragmentCasesTable.serializer())

    /** specs/src/annotations/pdf-fragment-cases.json of the tree laid at `root`, read as `AnnotationsPdfFragmentCasesTable`. */
    @JvmStatic
    public fun annotationsPdfFragmentCases(root: Path): AnnotationsPdfFragmentCasesTable = readTable(root, "specs/src/annotations/pdf-fragment-cases.json", AnnotationsPdfFragmentCasesTable.serializer())

    /** specs/src/annotations/pdf-locate-cases.json of the tree laid at `root`, read as `AnnotationsPdfLocateCasesTable`. */
    @JvmStatic
    public fun annotationsPdfLocateCases(root: Path): AnnotationsPdfLocateCasesTable = readTable(root, "specs/src/annotations/pdf-locate-cases.json", AnnotationsPdfLocateCasesTable.serializer())

    /** specs/src/annotations/reader-cases.json of the tree laid at `root`, read as `AnnotationsReaderCasesTable`. */
    @JvmStatic
    public fun annotationsReaderCases(root: Path): AnnotationsReaderCasesTable = readTable(root, "specs/src/annotations/reader-cases.json", AnnotationsReaderCasesTable.serializer())

    /** specs/src/annotations/reconcile-cases.json of the tree laid at `root`, read as `AnnotationsReconcileCasesTable`. */
    @JvmStatic
    public fun annotationsReconcileCases(root: Path): AnnotationsReconcileCasesTable = readTable(root, "specs/src/annotations/reconcile-cases.json", AnnotationsReconcileCasesTable.serializer())

    /** specs/src/annotations/region-cases.json of the tree laid at `root`, read as `AnnotationsRegionCasesTable`. */
    @JvmStatic
    public fun annotationsRegionCases(root: Path): AnnotationsRegionCasesTable = readTable(root, "specs/src/annotations/region-cases.json", AnnotationsRegionCasesTable.serializer())

    /** specs/src/annotations/svg-size-cases.json of the tree laid at `root`, read as `AnnotationsSvgSizeCasesTable`. */
    @JvmStatic
    public fun annotationsSvgSizeCases(root: Path): AnnotationsSvgSizeCasesTable = readTable(root, "specs/src/annotations/svg-size-cases.json", AnnotationsSvgSizeCasesTable.serializer())

    /** specs/src/annotations/text-under-cases.json of the tree laid at `root`, read as `AnnotationsTextUnderCasesTable`. */
    @JvmStatic
    public fun annotationsTextUnderCases(root: Path): AnnotationsTextUnderCasesTable = readTable(root, "specs/src/annotations/text-under-cases.json", AnnotationsTextUnderCasesTable.serializer())

    /** specs/src/archivist/accept-cases.json of the tree laid at `root`, read as `ArchivistAcceptCasesTable`. */
    @JvmStatic
    public fun archivistAcceptCases(root: Path): ArchivistAcceptCasesTable = readTable(root, "specs/src/archivist/accept-cases.json", ArchivistAcceptCasesTable.serializer())

    /** specs/src/archivist/ask-cases.json of the tree laid at `root`, read as `ArchivistAskCasesTable`. */
    @JvmStatic
    public fun archivistAskCases(root: Path): ArchivistAskCasesTable = readTable(root, "specs/src/archivist/ask-cases.json", ArchivistAskCasesTable.serializer())

    /** specs/src/archivist/conversation-file-cases.json of the tree laid at `root`, read as `ArchivistConversationFileCasesTable`. */
    @JvmStatic
    public fun archivistConversationFileCases(root: Path): ArchivistConversationFileCasesTable = readTable(root, "specs/src/archivist/conversation-file-cases.json", ArchivistConversationFileCasesTable.serializer())

    /** specs/src/archivist/default-entity-types.json of the tree laid at `root`, read as `ArchivistDefaultEntityTypes`. */
    @JvmStatic
    public fun archivistDefaultEntityTypes(root: Path): xynolog.types.ArchivistDefaultEntityTypes = readTable(root, "specs/src/archivist/default-entity-types.json", xynolog.types.ArchivistDefaultEntityTypes.serializer())

    /** specs/src/archivist/derived.json of the tree laid at `root`, read as `ArchivistDerived`. */
    @JvmStatic
    public fun archivistDerived(root: Path): xynolog.types.ArchivistDerived = readTable(root, "specs/src/archivist/derived.json", xynolog.types.ArchivistDerived.serializer())

    /** specs/src/archivist/event-rule-cases.json of the tree laid at `root`, read as `ArchivistEventRuleCasesTable`. */
    @JvmStatic
    public fun archivistEventRuleCases(root: Path): ArchivistEventRuleCasesTable = readTable(root, "specs/src/archivist/event-rule-cases.json", ArchivistEventRuleCasesTable.serializer())

    /** specs/src/archivist/example-cases.json of the tree laid at `root`, read as `ArchivistExampleCasesTable`. */
    @JvmStatic
    public fun archivistExampleCases(root: Path): ArchivistExampleCasesTable = readTable(root, "specs/src/archivist/example-cases.json", ArchivistExampleCasesTable.serializer())

    /** specs/src/archivist/layout.json of the tree laid at `root`, read as `ArchivistLayout`. */
    @JvmStatic
    public fun archivistLayout(root: Path): xynolog.types.ArchivistLayout = readTable(root, "specs/src/archivist/layout.json", xynolog.types.ArchivistLayout.serializer())

    /** specs/src/archivist/lean-ask-cases.json of the tree laid at `root`, read as `ArchivistLeanAskCasesTable`. */
    @JvmStatic
    public fun archivistLeanAskCases(root: Path): ArchivistLeanAskCasesTable = readTable(root, "specs/src/archivist/lean-ask-cases.json", ArchivistLeanAskCasesTable.serializer())

    /** specs/src/archivist/lean-event-rule-cases.json of the tree laid at `root`, read as `ArchivistLeanEventRuleCasesTable`. */
    @JvmStatic
    public fun archivistLeanEventRuleCases(root: Path): ArchivistLeanEventRuleCasesTable = readTable(root, "specs/src/archivist/lean-event-rule-cases.json", ArchivistLeanEventRuleCasesTable.serializer())

    /** specs/src/archivist/messages.json of the tree laid at `root`, read as `ArchivistMessages`. */
    @JvmStatic
    public fun archivistMessages(root: Path): xynolog.types.ArchivistMessages = readTable(root, "specs/src/archivist/messages.json", xynolog.types.ArchivistMessages.serializer())

    /** specs/src/archivist/shard-cases.json of the tree laid at `root`, read as `ArchivistShardCasesTable`. */
    @JvmStatic
    public fun archivistShardCases(root: Path): ArchivistShardCasesTable = readTable(root, "specs/src/archivist/shard-cases.json", ArchivistShardCasesTable.serializer())

    /** specs/src/bus/answer-cases.json of the tree laid at `root`, read as `BusAnswerCasesTable`. */
    @JvmStatic
    public fun busAnswerCases(root: Path): BusAnswerCasesTable = readTable(root, "specs/src/bus/answer-cases.json", BusAnswerCasesTable.serializer())

    /** specs/src/bus/event-id-cases.json of the tree laid at `root`, read as `BusEventIdCasesTable`. */
    @JvmStatic
    public fun busEventIdCases(root: Path): BusEventIdCasesTable = readTable(root, "specs/src/bus/event-id-cases.json", BusEventIdCasesTable.serializer())

    /** specs/src/bus/frame-cases.json of the tree laid at `root`, read as `BusFrameCasesTable`. */
    @JvmStatic
    public fun busFrameCases(root: Path): BusFrameCasesTable = readTable(root, "specs/src/bus/frame-cases.json", BusFrameCasesTable.serializer())

    /** specs/src/bus/log-cases.json of the tree laid at `root`, read as `BusLogCasesTable`. */
    @JvmStatic
    public fun busLogCases(root: Path): BusLogCasesTable = readTable(root, "specs/src/bus/log-cases.json", BusLogCasesTable.serializer())

    /** specs/src/bus/registry.json of the tree laid at `root`, read as `BusRegistryTable`. */
    @JvmStatic
    public fun busRegistry(root: Path): BusRegistryTable = readTable(root, "specs/src/bus/registry.json", BusRegistryTable.serializer())

    /** specs/src/bus/reply-bounds.json of the tree laid at `root`, read as `BusReplyBounds`. */
    @JvmStatic
    public fun busReplyBounds(root: Path): xynolog.types.BusReplyBounds = readTable(root, "specs/src/bus/reply-bounds.json", xynolog.types.BusReplyBounds.serializer())

    /** specs/src/client/clock-cases.json of the tree laid at `root`, read as `ClientClockCasesTable`. */
    @JvmStatic
    public fun clientClockCases(root: Path): ClientClockCasesTable = readTable(root, "specs/src/client/clock-cases.json", ClientClockCasesTable.serializer())

    /** specs/src/client/connection-states.json of the tree laid at `root`, read as `ClientConnectionStates`. */
    @JvmStatic
    public fun clientConnectionStates(root: Path): xynolog.types.ClientConnectionStates = readTable(root, "specs/src/client/connection-states.json", xynolog.types.ClientConnectionStates.serializer())

    /** specs/src/client/option-defaults.json of the tree laid at `root`, read as `ClientOptionDefaults`. */
    @JvmStatic
    public fun clientOptionDefaults(root: Path): xynolog.types.ClientOptionDefaults = readTable(root, "specs/src/client/option-defaults.json", xynolog.types.ClientOptionDefaults.serializer())

    /** specs/src/client/refresh.json of the tree laid at `root`, read as `ClientRefresh`. */
    @JvmStatic
    public fun clientRefresh(root: Path): xynolog.types.ClientRefresh = readTable(root, "specs/src/client/refresh.json", xynolog.types.ClientRefresh.serializer())

    /** specs/src/client/registry.json of the tree laid at `root`, read as `ClientRegistryTable`. */
    @JvmStatic
    public fun clientRegistry(root: Path): ClientRegistryTable = readTable(root, "specs/src/client/registry.json", ClientRegistryTable.serializer())

    /** specs/src/client/shape-cases.json of the tree laid at `root`, read as `ClientShapeCasesTable`. */
    @JvmStatic
    public fun clientShapeCases(root: Path): ClientShapeCasesTable = readTable(root, "specs/src/client/shape-cases.json", ClientShapeCasesTable.serializer())

    /** specs/src/client/state-units.json of the tree laid at `root`, read as `ClientStateUnitsTable`. */
    @JvmStatic
    public fun clientStateUnits(root: Path): ClientStateUnitsTable = readTable(root, "specs/src/client/state-units.json", ClientStateUnitsTable.serializer())

    /** specs/src/client/surface.json of the tree laid at `root`, read as `ClientSurfaceTable`. */
    @JvmStatic
    public fun clientSurface(root: Path): ClientSurfaceTable = readTable(root, "specs/src/client/surface.json", ClientSurfaceTable.serializer())

    /** specs/src/client/testing.json of the tree laid at `root`, read as `ClientTesting`. */
    @JvmStatic
    public fun clientTesting(root: Path): xynolog.types.ClientTesting = readTable(root, "specs/src/client/testing.json", xynolog.types.ClientTesting.serializer())

    /** specs/src/client/timing.json of the tree laid at `root`, read as `ClientTimingTable`. */
    @JvmStatic
    public fun clientTiming(root: Path): ClientTimingTable = readTable(root, "specs/src/client/timing.json", ClientTimingTable.serializer())

    /** specs/src/control/cli.json of the tree laid at `root`, read as `ControlCli`. */
    @JvmStatic
    public fun controlCli(root: Path): xynolog.types.ControlCli = readTable(root, "specs/src/control/cli.json", xynolog.types.ControlCli.serializer())

    /** specs/src/control/lean-sequence-cases.json of the tree laid at `root`, read as `ControlLeanSequenceCasesTable`. */
    @JvmStatic
    public fun controlLeanSequenceCases(root: Path): ControlLeanSequenceCasesTable = readTable(root, "specs/src/control/lean-sequence-cases.json", ControlLeanSequenceCasesTable.serializer())

    /** specs/src/control/methods.json of the tree laid at `root`, read as `ControlMethodsTable`. */
    @JvmStatic
    public fun controlMethods(root: Path): ControlMethodsTable = readTable(root, "specs/src/control/methods.json", ControlMethodsTable.serializer())

    /** specs/src/control/request-cases.json of the tree laid at `root`, read as `ControlRequestCasesTable`. */
    @JvmStatic
    public fun controlRequestCases(root: Path): ControlRequestCasesTable = readTable(root, "specs/src/control/request-cases.json", ControlRequestCasesTable.serializer())

    /** specs/src/control/rpc-codes.json of the tree laid at `root`, read as `ControlRpcCodes`. */
    @JvmStatic
    public fun controlRpcCodes(root: Path): xynolog.types.ControlRpcCodes = readTable(root, "specs/src/control/rpc-codes.json", xynolog.types.ControlRpcCodes.serializer())

    /** specs/src/control/sequence-cases.json of the tree laid at `root`, read as `ControlSequenceCasesTable`. */
    @JvmStatic
    public fun controlSequenceCases(root: Path): ControlSequenceCasesTable = readTable(root, "specs/src/control/sequence-cases.json", ControlSequenceCasesTable.serializer())

    /** specs/src/control/service-groups.json of the tree laid at `root`, read as `ControlServiceGroups`. */
    @JvmStatic
    public fun controlServiceGroups(root: Path): xynolog.types.ControlServiceGroups = readTable(root, "specs/src/control/service-groups.json", xynolog.types.ControlServiceGroups.serializer())

    /** specs/src/dispatcher/messages.json of the tree laid at `root`, read as `DispatcherMessages`. */
    @JvmStatic
    public fun dispatcherMessages(root: Path): xynolog.types.DispatcherMessages = readTable(root, "specs/src/dispatcher/messages.json", xynolog.types.DispatcherMessages.serializer())

    /** specs/src/embedding/requests.json of the tree laid at `root`, read as `EmbeddingRequests`. */
    @JvmStatic
    public fun embeddingRequests(root: Path): xynolog.types.EmbeddingRequests = readTable(root, "specs/src/embedding/requests.json", xynolog.types.EmbeddingRequests.serializer())

    /** specs/src/errors/codes.json of the tree laid at `root`, read as `ErrorsCodes`. */
    @JvmStatic
    public fun errorsCodes(root: Path): xynolog.types.ErrorsCodes = readTable(root, "specs/src/errors/codes.json", xynolog.types.ErrorsCodes.serializer())

    /** specs/src/follower/follow-cases.json of the tree laid at `root`, read as `FollowerFollowCasesTable`. */
    @JvmStatic
    public fun followerFollowCases(root: Path): FollowerFollowCasesTable = readTable(root, "specs/src/follower/follow-cases.json", FollowerFollowCasesTable.serializer())

    /** specs/src/gateway/media-token.json of the tree laid at `root`, read as `GatewayMediaToken`. */
    @JvmStatic
    public fun gatewayMediaToken(root: Path): xynolog.types.GatewayMediaToken = readTable(root, "specs/src/gateway/media-token.json", xynolog.types.GatewayMediaToken.serializer())

    /** specs/src/gateway/messages.json of the tree laid at `root`, read as `GatewayMessages`. */
    @JvmStatic
    public fun gatewayMessages(root: Path): xynolog.types.GatewayMessages = readTable(root, "specs/src/gateway/messages.json", xynolog.types.GatewayMessages.serializer())

    /** specs/src/gateway/response-headers.json of the tree laid at `root`, read as `GatewayResponseHeaders`. */
    @JvmStatic
    public fun gatewayResponseHeaders(root: Path): xynolog.types.GatewayResponseHeaders = readTable(root, "specs/src/gateway/response-headers.json", xynolog.types.GatewayResponseHeaders.serializer())

    /** specs/src/graph/codec-cases.json of the tree laid at `root`, read as `GraphCodecCasesTable`. */
    @JvmStatic
    public fun graphCodecCases(root: Path): GraphCodecCasesTable = readTable(root, "specs/src/graph/codec-cases.json", GraphCodecCasesTable.serializer())

    /** specs/src/graph/database-cases.json of the tree laid at `root`, read as `GraphDatabaseCasesTable`. */
    @JvmStatic
    public fun graphDatabaseCases(root: Path): GraphDatabaseCasesTable = readTable(root, "specs/src/graph/database-cases.json", GraphDatabaseCasesTable.serializer())

    /** specs/src/graph/schema.json of the tree laid at `root`, read as `GraphSchema`. */
    @JvmStatic
    public fun graphSchema(root: Path): xynolog.types.GraphSchema = readTable(root, "specs/src/graph/schema.json", xynolog.types.GraphSchema.serializer())

    /** specs/src/graph/store-cases.json of the tree laid at `root`, read as `GraphStoreCasesTable`. */
    @JvmStatic
    public fun graphStoreCases(root: Path): GraphStoreCasesTable = readTable(root, "specs/src/graph/store-cases.json", GraphStoreCasesTable.serializer())

    /** specs/src/identifiers/kinds.json of the tree laid at `root`, read as `IdentifiersKinds`. */
    @JvmStatic
    public fun identifiersKinds(root: Path): xynolog.types.IdentifiersKinds = readTable(root, "specs/src/identifiers/kinds.json", xynolog.types.IdentifiersKinds.serializer())

    /** specs/src/identifiers/link-cases.json of the tree laid at `root`, read as `IdentifiersLinkCasesTable`. */
    @JvmStatic
    public fun identifiersLinkCases(root: Path): IdentifiersLinkCasesTable = readTable(root, "specs/src/identifiers/link-cases.json", IdentifiersLinkCasesTable.serializer())

    /** specs/src/inference/driver-cases.json of the tree laid at `root`, read as `InferenceDriverCasesTable`. */
    @JvmStatic
    public fun inferenceDriverCases(root: Path): InferenceDriverCasesTable = readTable(root, "specs/src/inference/driver-cases.json", InferenceDriverCasesTable.serializer())

    /** specs/src/inference/provider-keys.json of the tree laid at `root`, read as `InferenceProviderKeys`. */
    @JvmStatic
    public fun inferenceProviderKeys(root: Path): xynolog.types.InferenceProviderKeys = readTable(root, "specs/src/inference/provider-keys.json", xynolog.types.InferenceProviderKeys.serializer())

    /** specs/src/jobs/budgets.json of the tree laid at `root`, read as `JobsBudgets`. */
    @JvmStatic
    public fun jobsBudgets(root: Path): xynolog.types.JobsBudgets = readTable(root, "specs/src/jobs/budgets.json", xynolog.types.JobsBudgets.serializer())

    /** specs/src/jobs/filter-cases.json of the tree laid at `root`, read as `JobsFilterCasesTable`. */
    @JvmStatic
    public fun jobsFilterCases(root: Path): JobsFilterCasesTable = readTable(root, "specs/src/jobs/filter-cases.json", JobsFilterCasesTable.serializer())

    /** specs/src/jobs/id-cases.json of the tree laid at `root`, read as `JobsIdCasesTable`. */
    @JvmStatic
    public fun jobsIdCases(root: Path): JobsIdCasesTable = readTable(root, "specs/src/jobs/id-cases.json", JobsIdCasesTable.serializer())

    /** specs/src/jobs/retry-cases.json of the tree laid at `root`, read as `JobsRetryCasesTable`. */
    @JvmStatic
    public fun jobsRetryCases(root: Path): JobsRetryCasesTable = readTable(root, "specs/src/jobs/retry-cases.json", JobsRetryCasesTable.serializer())

    /** specs/src/jobs/storage.json of the tree laid at `root`, read as `JobsStorage`. */
    @JvmStatic
    public fun jobsStorage(root: Path): xynolog.types.JobsStorage = readTable(root, "specs/src/jobs/storage.json", xynolog.types.JobsStorage.serializer())

    /** specs/src/jobs/turn-cases.json of the tree laid at `root`, read as `JobsTurnCasesTable`. */
    @JvmStatic
    public fun jobsTurnCases(root: Path): JobsTurnCasesTable = readTable(root, "specs/src/jobs/turn-cases.json", JobsTurnCasesTable.serializer())

    /** specs/src/json/binary-cases.json of the tree laid at `root`, read as `JsonBinaryCasesTable`. */
    @JvmStatic
    public fun jsonBinaryCases(root: Path): JsonBinaryCasesTable = readTable(root, "specs/src/json/binary-cases.json", JsonBinaryCasesTable.serializer())

    /** specs/src/json/number-cases.json of the tree laid at `root`, read as `JsonNumberCasesTable`. */
    @JvmStatic
    public fun jsonNumberCases(root: Path): JsonNumberCasesTable = readTable(root, "specs/src/json/number-cases.json", JsonNumberCasesTable.serializer())

    /** specs/src/kb-identity/cases.json of the tree laid at `root`, read as `KbIdentityCasesTable`. */
    @JvmStatic
    public fun kbIdentityCases(root: Path): KbIdentityCasesTable = readTable(root, "specs/src/kb-identity/cases.json", KbIdentityCasesTable.serializer())

    /** specs/src/librarian/answer-formats.json of the tree laid at `root`, read as `LibrarianAnswerFormats`. */
    @JvmStatic
    public fun librarianAnswerFormats(root: Path): xynolog.types.LibrarianAnswerFormats = readTable(root, "specs/src/librarian/answer-formats.json", xynolog.types.LibrarianAnswerFormats.serializer())

    /** specs/src/librarian/derive-views-cases.json of the tree laid at `root`, read as `LibrarianDeriveViewsCasesTable`. */
    @JvmStatic
    public fun librarianDeriveViewsCases(root: Path): LibrarianDeriveViewsCasesTable = readTable(root, "specs/src/librarian/derive-views-cases.json", LibrarianDeriveViewsCasesTable.serializer())

    /** specs/src/librarian/followed.json of the tree laid at `root`, read as `LibrarianFollowed`. */
    @JvmStatic
    public fun librarianFollowed(root: Path): xynolog.types.LibrarianFollowed = readTable(root, "specs/src/librarian/followed.json", xynolog.types.LibrarianFollowed.serializer())

    /** specs/src/librarian/knowledge-graph-cases.json of the tree laid at `root`, read as `LibrarianKnowledgeGraphCasesTable`. */
    @JvmStatic
    public fun librarianKnowledgeGraphCases(root: Path): LibrarianKnowledgeGraphCasesTable = readTable(root, "specs/src/librarian/knowledge-graph-cases.json", LibrarianKnowledgeGraphCasesTable.serializer())

    /** specs/src/librarian/messages.json of the tree laid at `root`, read as `LibrarianMessages`. */
    @JvmStatic
    public fun librarianMessages(root: Path): xynolog.types.LibrarianMessages = readTable(root, "specs/src/librarian/messages.json", xynolog.types.LibrarianMessages.serializer())

    /** specs/src/librarian/places.json of the tree laid at `root`, read as `LibrarianPlaces`. */
    @JvmStatic
    public fun librarianPlaces(root: Path): xynolog.types.LibrarianPlaces = readTable(root, "specs/src/librarian/places.json", xynolog.types.LibrarianPlaces.serializer())

    /** specs/src/librarian/prompt-cases.json of the tree laid at `root`, read as `LibrarianPromptCasesTable`. */
    @JvmStatic
    public fun librarianPromptCases(root: Path): LibrarianPromptCasesTable = readTable(root, "specs/src/librarian/prompt-cases.json", LibrarianPromptCasesTable.serializer())

    /** specs/src/librarian/reply-cases.json of the tree laid at `root`, read as `LibrarianReplyCasesTable`. */
    @JvmStatic
    public fun librarianReplyCases(root: Path): LibrarianReplyCasesTable = readTable(root, "specs/src/librarian/reply-cases.json", LibrarianReplyCasesTable.serializer())

    /** specs/src/librarian/score-cases.json of the tree laid at `root`, read as `LibrarianScoreCasesTable`. */
    @JvmStatic
    public fun librarianScoreCases(root: Path): LibrarianScoreCasesTable = readTable(root, "specs/src/librarian/score-cases.json", LibrarianScoreCasesTable.serializer())

    /** specs/src/librarian/search-cases.json of the tree laid at `root`, read as `LibrarianSearchCasesTable`. */
    @JvmStatic
    public fun librarianSearchCases(root: Path): LibrarianSearchCasesTable = readTable(root, "specs/src/librarian/search-cases.json", LibrarianSearchCasesTable.serializer())

    /** specs/src/librarian/window-cases.json of the tree laid at `root`, read as `LibrarianWindowCasesTable`. */
    @JvmStatic
    public fun librarianWindowCases(root: Path): LibrarianWindowCasesTable = readTable(root, "specs/src/librarian/window-cases.json", LibrarianWindowCasesTable.serializer())

    /** specs/src/locales/registry.json of the tree laid at `root`, read as `LocalesRegistry`. */
    @JvmStatic
    public fun localesRegistry(root: Path): xynolog.types.LocalesRegistry = readTable(root, "specs/src/locales/registry.json", xynolog.types.LocalesRegistry.serializer())

    /** specs/src/locales/tag-cases.json of the tree laid at `root`, read as `LocalesTagCasesTable`. */
    @JvmStatic
    public fun localesTagCases(root: Path): LocalesTagCasesTable = readTable(root, "specs/src/locales/tag-cases.json", LocalesTagCasesTable.serializer())

    /** specs/src/mcp/tools.json of the tree laid at `root`, read as `McpTools`. */
    @JvmStatic
    public fun mcpTools(root: Path): xynolog.types.McpTools = readTable(root, "specs/src/mcp/tools.json", xynolog.types.McpTools.serializer())

    /** specs/src/media-types/cases.json of the tree laid at `root`, read as `MediaTypesCasesTable`. */
    @JvmStatic
    public fun mediaTypesCases(root: Path): MediaTypesCasesTable = readTable(root, "specs/src/media-types/cases.json", MediaTypesCasesTable.serializer())

    /** specs/src/media-types/registry.json of the tree laid at `root`, read as `MediaTypesRegistry`. */
    @JvmStatic
    public fun mediaTypesRegistry(root: Path): xynolog.types.MediaTypesRegistry = readTable(root, "specs/src/media-types/registry.json", xynolog.types.MediaTypesRegistry.serializer())

    /** specs/src/principals/cases.json of the tree laid at `root`, read as `PrincipalsCasesTable`. */
    @JvmStatic
    public fun principalsCases(root: Path): PrincipalsCasesTable = readTable(root, "specs/src/principals/cases.json", PrincipalsCasesTable.serializer())

    /** specs/src/principals/kind-cases.json of the tree laid at `root`, read as `PrincipalsKindCasesTable`. */
    @JvmStatic
    public fun principalsKindCases(root: Path): PrincipalsKindCasesTable = readTable(root, "specs/src/principals/kind-cases.json", PrincipalsKindCasesTable.serializer())

    /** specs/src/principals/naming-cases.json of the tree laid at `root`, read as `PrincipalsNamingCasesTable`. */
    @JvmStatic
    public fun principalsNamingCases(root: Path): PrincipalsNamingCasesTable = readTable(root, "specs/src/principals/naming-cases.json", PrincipalsNamingCasesTable.serializer())

    /** specs/src/principals/roles.json of the tree laid at `root`, read as `PrincipalsRoles`. */
    @JvmStatic
    public fun principalsRoles(root: Path): xynolog.types.PrincipalsRoles = readTable(root, "specs/src/principals/roles.json", xynolog.types.PrincipalsRoles.serializer())

    /** specs/src/resources/reader-cases.json of the tree laid at `root`, read as `ResourcesReaderCasesTable`. */
    @JvmStatic
    public fun resourcesReaderCases(root: Path): ResourcesReaderCasesTable = readTable(root, "specs/src/resources/reader-cases.json", ResourcesReaderCasesTable.serializer())

    /** specs/src/retry/cases.json of the tree laid at `root`, read as `RetryCasesTable`. */
    @JvmStatic
    public fun retryCases(root: Path): RetryCasesTable = readTable(root, "specs/src/retry/cases.json", RetryCasesTable.serializer())

    /** specs/src/retry/rules.json of the tree laid at `root`, read as `RetryRules`. */
    @JvmStatic
    public fun retryRules(root: Path): xynolog.types.RetryRules = readTable(root, "specs/src/retry/rules.json", xynolog.types.RetryRules.serializer())

    /** specs/src/sdk-telemetry/telemetry.json of the tree laid at `root`, read as `SdkTelemetryTelemetry`. */
    @JvmStatic
    public fun sdkTelemetryTelemetry(root: Path): xynolog.types.SdkTelemetryTelemetry = readTable(root, "specs/src/sdk-telemetry/telemetry.json", xynolog.types.SdkTelemetryTelemetry.serializer())

    /** specs/src/service-environment/boot-refusals.json of the tree laid at `root`, read as `ServiceEnvironmentBootRefusals`. */
    @JvmStatic
    public fun serviceEnvironmentBootRefusals(root: Path): xynolog.types.ServiceEnvironmentBootRefusals = readTable(root, "specs/src/service-environment/boot-refusals.json", xynolog.types.ServiceEnvironmentBootRefusals.serializer())

    /** specs/src/service-environment/variables.json of the tree laid at `root`, read as `ServiceEnvironmentVariables`. */
    @JvmStatic
    public fun serviceEnvironmentVariables(root: Path): xynolog.types.ServiceEnvironmentVariables = readTable(root, "specs/src/service-environment/variables.json", xynolog.types.ServiceEnvironmentVariables.serializer())

    /** specs/src/service-telemetry/log-lines.json of the tree laid at `root`, read as `ServiceTelemetryLogLines`. */
    @JvmStatic
    public fun serviceTelemetryLogLines(root: Path): xynolog.types.ServiceTelemetryLogLines = readTable(root, "specs/src/service-telemetry/log-lines.json", xynolog.types.ServiceTelemetryLogLines.serializer())

    /** specs/src/service-telemetry/messages.json of the tree laid at `root`, read as `ServiceTelemetryMessages`. */
    @JvmStatic
    public fun serviceTelemetryMessages(root: Path): xynolog.types.ServiceTelemetryMessages = readTable(root, "specs/src/service-telemetry/messages.json", xynolog.types.ServiceTelemetryMessages.serializer())

    /** specs/src/service-telemetry/telemetry.json of the tree laid at `root`, read as `ServiceTelemetryTelemetry`. */
    @JvmStatic
    public fun serviceTelemetryTelemetry(root: Path): xynolog.types.ServiceTelemetryTelemetry = readTable(root, "specs/src/service-telemetry/telemetry.json", xynolog.types.ServiceTelemetryTelemetry.serializer())

    /** specs/src/session/cache-cases.json of the tree laid at `root`, read as `SessionCacheCasesTable`. */
    @JvmStatic
    public fun sessionCacheCases(root: Path): SessionCacheCasesTable = readTable(root, "specs/src/session/cache-cases.json", SessionCacheCasesTable.serializer())

    /** specs/src/session/cases.json of the tree laid at `root`, read as `SessionCasesTable`. */
    @JvmStatic
    public fun sessionCases(root: Path): SessionCasesTable = readTable(root, "specs/src/session/cases.json", SessionCasesTable.serializer())

    /** specs/src/session/client-assertion-cases.json of the tree laid at `root`, read as `SessionClientAssertionCasesTable`. */
    @JvmStatic
    public fun sessionClientAssertionCases(root: Path): SessionClientAssertionCasesTable = readTable(root, "specs/src/session/client-assertion-cases.json", SessionClientAssertionCasesTable.serializer())

    /** specs/src/session/gateway-url-cases.json of the tree laid at `root`, read as `SessionGatewayUrlCasesTable`. */
    @JvmStatic
    public fun sessionGatewayUrlCases(root: Path): SessionGatewayUrlCasesTable = readTable(root, "specs/src/session/gateway-url-cases.json", SessionGatewayUrlCasesTable.serializer())

    /** specs/src/session/oauth.json of the tree laid at `root`, read as `SessionOauth`. */
    @JvmStatic
    public fun sessionOauth(root: Path): xynolog.types.SessionOauth = readTable(root, "specs/src/session/oauth.json", xynolog.types.SessionOauth.serializer())

    /** specs/src/session/open-resource-cases.json of the tree laid at `root`, read as `SessionOpenResourceCasesTable`. */
    @JvmStatic
    public fun sessionOpenResourceCases(root: Path): SessionOpenResourceCasesTable = readTable(root, "specs/src/session/open-resource-cases.json", SessionOpenResourceCasesTable.serializer())

    /** specs/src/session/persisted-cases.json of the tree laid at `root`, read as `SessionPersistedCasesTable`. */
    @JvmStatic
    public fun sessionPersistedCases(root: Path): SessionPersistedCasesTable = readTable(root, "specs/src/session/persisted-cases.json", SessionPersistedCasesTable.serializer())

    /** specs/src/session/registry-cases.json of the tree laid at `root`, read as `SessionRegistryCasesTable`. */
    @JvmStatic
    public fun sessionRegistryCases(root: Path): SessionRegistryCasesTable = readTable(root, "specs/src/session/registry-cases.json", SessionRegistryCasesTable.serializer())

    /** specs/src/session/registry-errors-cases.json of the tree laid at `root`, read as `SessionRegistryErrorsCasesTable`. */
    @JvmStatic
    public fun sessionRegistryErrorsCases(root: Path): SessionRegistryErrorsCasesTable = readTable(root, "specs/src/session/registry-errors-cases.json", SessionRegistryErrorsCasesTable.serializer())

    /** specs/src/session/stored.json of the tree laid at `root`, read as `SessionStoredTable`. */
    @JvmStatic
    public fun sessionStored(root: Path): SessionStoredTable = readTable(root, "specs/src/session/stored.json", SessionStoredTable.serializer())

    /** specs/src/sign-in-store/cases.json of the tree laid at `root`, read as `SignInStoreCasesTable`. */
    @JvmStatic
    public fun signInStoreCases(root: Path): SignInStoreCasesTable = readTable(root, "specs/src/sign-in-store/cases.json", SignInStoreCasesTable.serializer())

    /** specs/src/sign-in-store/names.json of the tree laid at `root`, read as `SignInStoreNames`. */
    @JvmStatic
    public fun signInStoreNames(root: Path): xynolog.types.SignInStoreNames = readTable(root, "specs/src/sign-in-store/names.json", xynolog.types.SignInStoreNames.serializer())

    /** specs/src/sign-in-store/owner-only.json of the tree laid at `root`, read as `SignInStoreOwnerOnly`. */
    @JvmStatic
    public fun signInStoreOwnerOnly(root: Path): xynolog.types.SignInStoreOwnerOnly = readTable(root, "specs/src/sign-in-store/owner-only.json", xynolog.types.SignInStoreOwnerOnly.serializer())

    /** specs/src/smelter/applied.json of the tree laid at `root`, read as `SmelterApplied`. */
    @JvmStatic
    public fun smelterApplied(root: Path): xynolog.types.SmelterApplied = readTable(root, "specs/src/smelter/applied.json", xynolog.types.SmelterApplied.serializer())

    /** specs/src/smelter/messages.json of the tree laid at `root`, read as `SmelterMessages`. */
    @JvmStatic
    public fun smelterMessages(root: Path): xynolog.types.SmelterMessages = readTable(root, "specs/src/smelter/messages.json", xynolog.types.SmelterMessages.serializer())

    /** specs/src/smelter/reconcile-cases.json of the tree laid at `root`, read as `SmelterReconcileCasesTable`. */
    @JvmStatic
    public fun smelterReconcileCases(root: Path): SmelterReconcileCasesTable = readTable(root, "specs/src/smelter/reconcile-cases.json", SmelterReconcileCasesTable.serializer())

    /** specs/src/stack/cases.json of the tree laid at `root`, read as `StackCasesTable`. */
    @JvmStatic
    public fun stackCases(root: Path): StackCasesTable = readTable(root, "specs/src/stack/cases.json", StackCasesTable.serializer())

    /** specs/src/steward/followed.json of the tree laid at `root`, read as `StewardFollowed`. */
    @JvmStatic
    public fun stewardFollowed(root: Path): xynolog.types.StewardFollowed = readTable(root, "specs/src/steward/followed.json", xynolog.types.StewardFollowed.serializer())

    /** specs/src/steward/id-cases.json of the tree laid at `root`, read as `StewardIdCasesTable`. */
    @JvmStatic
    public fun stewardIdCases(root: Path): StewardIdCasesTable = readTable(root, "specs/src/steward/id-cases.json", StewardIdCasesTable.serializer())

    /** specs/src/steward/look-cases.json of the tree laid at `root`, read as `StewardLookCasesTable`. */
    @JvmStatic
    public fun stewardLookCases(root: Path): StewardLookCasesTable = readTable(root, "specs/src/steward/look-cases.json", StewardLookCasesTable.serializer())

    /** specs/src/steward/pause-cases.json of the tree laid at `root`, read as `StewardPauseCasesTable`. */
    @JvmStatic
    public fun stewardPauseCases(root: Path): StewardPauseCasesTable = readTable(root, "specs/src/steward/pause-cases.json", StewardPauseCasesTable.serializer())

    /** specs/src/steward/rule-cases.json of the tree laid at `root`, read as `StewardRuleCasesTable`. */
    @JvmStatic
    public fun stewardRuleCases(root: Path): StewardRuleCasesTable = readTable(root, "specs/src/steward/rule-cases.json", StewardRuleCasesTable.serializer())

    /** specs/src/steward/rules.json of the tree laid at `root`, read as `StewardRules`. */
    @JvmStatic
    public fun stewardRules(root: Path): xynolog.types.StewardRules = readTable(root, "specs/src/steward/rules.json", xynolog.types.StewardRules.serializer())

    /** specs/src/steward/words.json of the tree laid at `root`, read as `StewardWords`. */
    @JvmStatic
    public fun stewardWords(root: Path): xynolog.types.StewardWords = readTable(root, "specs/src/steward/words.json", xynolog.types.StewardWords.serializer())

    /** specs/src/text/anchored-text-cases.json of the tree laid at `root`, read as `TextAnchoredTextCasesTable`. */
    @JvmStatic
    public fun textAnchoredTextCases(root: Path): TextAnchoredTextCasesTable = readTable(root, "specs/src/text/anchored-text-cases.json", TextAnchoredTextCasesTable.serializer())

    /** specs/src/text/chunk-cases.json of the tree laid at `root`, read as `TextChunkCasesTable`. */
    @JvmStatic
    public fun textChunkCases(root: Path): TextChunkCasesTable = readTable(root, "specs/src/text/chunk-cases.json", TextChunkCasesTable.serializer())

    /** specs/src/text/decode-cases.json of the tree laid at `root`, read as `TextDecodeCasesTable`. */
    @JvmStatic
    public fun textDecodeCases(root: Path): TextDecodeCasesTable = readTable(root, "specs/src/text/decode-cases.json", TextDecodeCasesTable.serializer())

    /** specs/src/text/encoding-cases.json of the tree laid at `root`, read as `TextEncodingCasesTable`. */
    @JvmStatic
    public fun textEncodingCases(root: Path): TextEncodingCasesTable = readTable(root, "specs/src/text/encoding-cases.json", TextEncodingCasesTable.serializer())

    /** specs/src/text/offset-cases.json of the tree laid at `root`, read as `TextOffsetCasesTable`. */
    @JvmStatic
    public fun textOffsetCases(root: Path): TextOffsetCasesTable = readTable(root, "specs/src/text/offset-cases.json", TextOffsetCasesTable.serializer())

    /** specs/src/text/unpack-cases.json of the tree laid at `root`, read as `TextUnpackCasesTable`. */
    @JvmStatic
    public fun textUnpackCases(root: Path): TextUnpackCasesTable = readTable(root, "specs/src/text/unpack-cases.json", TextUnpackCasesTable.serializer())

    /** specs/src/vectors/payload-cases.json of the tree laid at `root`, read as `VectorsPayloadCasesTable`. */
    @JvmStatic
    public fun vectorsPayloadCases(root: Path): VectorsPayloadCasesTable = readTable(root, "specs/src/vectors/payload-cases.json", VectorsPayloadCasesTable.serializer())

    /** specs/src/vectors/store-cases.json of the tree laid at `root`, read as `VectorsStoreCasesTable`. */
    @JvmStatic
    public fun vectorsStoreCases(root: Path): VectorsStoreCasesTable = readTable(root, "specs/src/vectors/store-cases.json", VectorsStoreCasesTable.serializer())

    /** specs/src/vectors/token-cases.json of the tree laid at `root`, read as `VectorsTokenCasesTable`. */
    @JvmStatic
    public fun vectorsTokenCases(root: Path): VectorsTokenCasesTable = readTable(root, "specs/src/vectors/token-cases.json", VectorsTokenCasesTable.serializer())

    /** specs/src/weaver/fold-cases.json of the tree laid at `root`, read as `WeaverFoldCasesTable`. */
    @JvmStatic
    public fun weaverFoldCases(root: Path): WeaverFoldCasesTable = readTable(root, "specs/src/weaver/fold-cases.json", WeaverFoldCasesTable.serializer())

    /** specs/src/weaver/folded.json of the tree laid at `root`, read as `WeaverFolded`. */
    @JvmStatic
    public fun weaverFolded(root: Path): xynolog.types.WeaverFolded = readTable(root, "specs/src/weaver/folded.json", xynolog.types.WeaverFolded.serializer())

    /** specs/src/weaver/messages.json of the tree laid at `root`, read as `WeaverMessages`. */
    @JvmStatic
    public fun weaverMessages(root: Path): xynolog.types.WeaverMessages = readTable(root, "specs/src/weaver/messages.json", xynolog.types.WeaverMessages.serializer())

    /** specs/src/worker/answer-formats.json of the tree laid at `root`, read as `WorkerAnswerFormats`. */
    @JvmStatic
    public fun workerAnswerFormats(root: Path): xynolog.types.WorkerAnswerFormats = readTable(root, "specs/src/worker/answer-formats.json", xynolog.types.WorkerAnswerFormats.serializer())

    /** specs/src/worker/chunk-plan-cases.json of the tree laid at `root`, read as `WorkerChunkPlanCasesTable`. */
    @JvmStatic
    public fun workerChunkPlanCases(root: Path): WorkerChunkPlanCasesTable = readTable(root, "specs/src/worker/chunk-plan-cases.json", WorkerChunkPlanCasesTable.serializer())

    /** specs/src/worker/citation-cases.json of the tree laid at `root`, read as `WorkerCitationCasesTable`. */
    @JvmStatic
    public fun workerCitationCases(root: Path): WorkerCitationCasesTable = readTable(root, "specs/src/worker/citation-cases.json", WorkerCitationCasesTable.serializer())

    /** specs/src/worker/extraction-cases.json of the tree laid at `root`, read as `WorkerExtractionCasesTable`. */
    @JvmStatic
    public fun workerExtractionCases(root: Path): WorkerExtractionCasesTable = readTable(root, "specs/src/worker/extraction-cases.json", WorkerExtractionCasesTable.serializer())

    /** specs/src/worker/failure-class-cases.json of the tree laid at `root`, read as `WorkerFailureClassCasesTable`. */
    @JvmStatic
    public fun workerFailureClassCases(root: Path): WorkerFailureClassCasesTable = readTable(root, "specs/src/worker/failure-class-cases.json", WorkerFailureClassCasesTable.serializer())

    /** specs/src/worker/generation-choices.json of the tree laid at `root`, read as `WorkerGenerationChoices`. */
    @JvmStatic
    public fun workerGenerationChoices(root: Path): xynolog.types.WorkerGenerationChoices = readTable(root, "specs/src/worker/generation-choices.json", xynolog.types.WorkerGenerationChoices.serializer())

    /** specs/src/worker/messages.json of the tree laid at `root`, read as `WorkerMessages`. */
    @JvmStatic
    public fun workerMessages(root: Path): xynolog.types.WorkerMessages = readTable(root, "specs/src/worker/messages.json", xynolog.types.WorkerMessages.serializer())

    /** specs/src/worker/parser-cases.json of the tree laid at `root`, read as `WorkerParserCasesTable`. */
    @JvmStatic
    public fun workerParserCases(root: Path): WorkerParserCasesTable = readTable(root, "specs/src/worker/parser-cases.json", WorkerParserCasesTable.serializer())

    /** specs/src/worker/prompt-cases.json of the tree laid at `root`, read as `WorkerPromptCasesTable`. */
    @JvmStatic
    public fun workerPromptCases(root: Path): WorkerPromptCasesTable = readTable(root, "specs/src/worker/prompt-cases.json", WorkerPromptCasesTable.serializer())

    /** Every table of Protocol's, in its model's order: its loader's name, and how it reads. */
    @Generated
    @JvmField
    public val TABLES: List<Table<*>> =
        listOf(
            Table("annotationsBuilderCases", "specs/src/annotations/builder-cases.json", AnnotationsBuilderCasesTable.serializer()),
            Table("annotationsIdCases", "specs/src/annotations/id-cases.json", AnnotationsIdCasesTable.serializer()),
            Table("annotationsMediaFragmentCases", "specs/src/annotations/media-fragment-cases.json", AnnotationsMediaFragmentCasesTable.serializer()),
            Table("annotationsPdfFragmentCases", "specs/src/annotations/pdf-fragment-cases.json", AnnotationsPdfFragmentCasesTable.serializer()),
            Table("annotationsPdfLocateCases", "specs/src/annotations/pdf-locate-cases.json", AnnotationsPdfLocateCasesTable.serializer()),
            Table("annotationsReaderCases", "specs/src/annotations/reader-cases.json", AnnotationsReaderCasesTable.serializer()),
            Table("annotationsReconcileCases", "specs/src/annotations/reconcile-cases.json", AnnotationsReconcileCasesTable.serializer()),
            Table("annotationsRegionCases", "specs/src/annotations/region-cases.json", AnnotationsRegionCasesTable.serializer()),
            Table("annotationsSvgSizeCases", "specs/src/annotations/svg-size-cases.json", AnnotationsSvgSizeCasesTable.serializer()),
            Table("annotationsTextUnderCases", "specs/src/annotations/text-under-cases.json", AnnotationsTextUnderCasesTable.serializer()),
            Table("archivistAcceptCases", "specs/src/archivist/accept-cases.json", ArchivistAcceptCasesTable.serializer()),
            Table("archivistAskCases", "specs/src/archivist/ask-cases.json", ArchivistAskCasesTable.serializer()),
            Table("archivistConversationFileCases", "specs/src/archivist/conversation-file-cases.json", ArchivistConversationFileCasesTable.serializer()),
            Table("archivistDefaultEntityTypes", "specs/src/archivist/default-entity-types.json", xynolog.types.ArchivistDefaultEntityTypes.serializer()),
            Table("archivistDerived", "specs/src/archivist/derived.json", xynolog.types.ArchivistDerived.serializer()),
            Table("archivistEventRuleCases", "specs/src/archivist/event-rule-cases.json", ArchivistEventRuleCasesTable.serializer()),
            Table("archivistExampleCases", "specs/src/archivist/example-cases.json", ArchivistExampleCasesTable.serializer()),
            Table("archivistLayout", "specs/src/archivist/layout.json", xynolog.types.ArchivistLayout.serializer()),
            Table("archivistLeanAskCases", "specs/src/archivist/lean-ask-cases.json", ArchivistLeanAskCasesTable.serializer()),
            Table("archivistLeanEventRuleCases", "specs/src/archivist/lean-event-rule-cases.json", ArchivistLeanEventRuleCasesTable.serializer()),
            Table("archivistMessages", "specs/src/archivist/messages.json", xynolog.types.ArchivistMessages.serializer()),
            Table("archivistShardCases", "specs/src/archivist/shard-cases.json", ArchivistShardCasesTable.serializer()),
            Table("busAnswerCases", "specs/src/bus/answer-cases.json", BusAnswerCasesTable.serializer()),
            Table("busEventIdCases", "specs/src/bus/event-id-cases.json", BusEventIdCasesTable.serializer()),
            Table("busFrameCases", "specs/src/bus/frame-cases.json", BusFrameCasesTable.serializer()),
            Table("busLogCases", "specs/src/bus/log-cases.json", BusLogCasesTable.serializer()),
            Table("busRegistry", "specs/src/bus/registry.json", BusRegistryTable.serializer()),
            Table("busReplyBounds", "specs/src/bus/reply-bounds.json", xynolog.types.BusReplyBounds.serializer()),
            Table("clientClockCases", "specs/src/client/clock-cases.json", ClientClockCasesTable.serializer()),
            Table("clientConnectionStates", "specs/src/client/connection-states.json", xynolog.types.ClientConnectionStates.serializer()),
            Table("clientOptionDefaults", "specs/src/client/option-defaults.json", xynolog.types.ClientOptionDefaults.serializer()),
            Table("clientRefresh", "specs/src/client/refresh.json", xynolog.types.ClientRefresh.serializer()),
            Table("clientRegistry", "specs/src/client/registry.json", ClientRegistryTable.serializer()),
            Table("clientShapeCases", "specs/src/client/shape-cases.json", ClientShapeCasesTable.serializer()),
            Table("clientStateUnits", "specs/src/client/state-units.json", ClientStateUnitsTable.serializer()),
            Table("clientSurface", "specs/src/client/surface.json", ClientSurfaceTable.serializer()),
            Table("clientTesting", "specs/src/client/testing.json", xynolog.types.ClientTesting.serializer()),
            Table("clientTiming", "specs/src/client/timing.json", ClientTimingTable.serializer()),
            Table("controlCli", "specs/src/control/cli.json", xynolog.types.ControlCli.serializer()),
            Table("controlLeanSequenceCases", "specs/src/control/lean-sequence-cases.json", ControlLeanSequenceCasesTable.serializer()),
            Table("controlMethods", "specs/src/control/methods.json", ControlMethodsTable.serializer()),
            Table("controlRequestCases", "specs/src/control/request-cases.json", ControlRequestCasesTable.serializer()),
            Table("controlRpcCodes", "specs/src/control/rpc-codes.json", xynolog.types.ControlRpcCodes.serializer()),
            Table("controlSequenceCases", "specs/src/control/sequence-cases.json", ControlSequenceCasesTable.serializer()),
            Table("controlServiceGroups", "specs/src/control/service-groups.json", xynolog.types.ControlServiceGroups.serializer()),
            Table("dispatcherMessages", "specs/src/dispatcher/messages.json", xynolog.types.DispatcherMessages.serializer()),
            Table("embeddingRequests", "specs/src/embedding/requests.json", xynolog.types.EmbeddingRequests.serializer()),
            Table("errorsCodes", "specs/src/errors/codes.json", xynolog.types.ErrorsCodes.serializer()),
            Table("followerFollowCases", "specs/src/follower/follow-cases.json", FollowerFollowCasesTable.serializer()),
            Table("gatewayMediaToken", "specs/src/gateway/media-token.json", xynolog.types.GatewayMediaToken.serializer()),
            Table("gatewayMessages", "specs/src/gateway/messages.json", xynolog.types.GatewayMessages.serializer()),
            Table("gatewayResponseHeaders", "specs/src/gateway/response-headers.json", xynolog.types.GatewayResponseHeaders.serializer()),
            Table("graphCodecCases", "specs/src/graph/codec-cases.json", GraphCodecCasesTable.serializer()),
            Table("graphDatabaseCases", "specs/src/graph/database-cases.json", GraphDatabaseCasesTable.serializer()),
            Table("graphSchema", "specs/src/graph/schema.json", xynolog.types.GraphSchema.serializer()),
            Table("graphStoreCases", "specs/src/graph/store-cases.json", GraphStoreCasesTable.serializer()),
            Table("identifiersKinds", "specs/src/identifiers/kinds.json", xynolog.types.IdentifiersKinds.serializer()),
            Table("identifiersLinkCases", "specs/src/identifiers/link-cases.json", IdentifiersLinkCasesTable.serializer()),
            Table("inferenceDriverCases", "specs/src/inference/driver-cases.json", InferenceDriverCasesTable.serializer()),
            Table("inferenceProviderKeys", "specs/src/inference/provider-keys.json", xynolog.types.InferenceProviderKeys.serializer()),
            Table("jobsBudgets", "specs/src/jobs/budgets.json", xynolog.types.JobsBudgets.serializer()),
            Table("jobsFilterCases", "specs/src/jobs/filter-cases.json", JobsFilterCasesTable.serializer()),
            Table("jobsIdCases", "specs/src/jobs/id-cases.json", JobsIdCasesTable.serializer()),
            Table("jobsRetryCases", "specs/src/jobs/retry-cases.json", JobsRetryCasesTable.serializer()),
            Table("jobsStorage", "specs/src/jobs/storage.json", xynolog.types.JobsStorage.serializer()),
            Table("jobsTurnCases", "specs/src/jobs/turn-cases.json", JobsTurnCasesTable.serializer()),
            Table("jsonBinaryCases", "specs/src/json/binary-cases.json", JsonBinaryCasesTable.serializer()),
            Table("jsonNumberCases", "specs/src/json/number-cases.json", JsonNumberCasesTable.serializer()),
            Table("kbIdentityCases", "specs/src/kb-identity/cases.json", KbIdentityCasesTable.serializer()),
            Table("librarianAnswerFormats", "specs/src/librarian/answer-formats.json", xynolog.types.LibrarianAnswerFormats.serializer()),
            Table("librarianDeriveViewsCases", "specs/src/librarian/derive-views-cases.json", LibrarianDeriveViewsCasesTable.serializer()),
            Table("librarianFollowed", "specs/src/librarian/followed.json", xynolog.types.LibrarianFollowed.serializer()),
            Table("librarianKnowledgeGraphCases", "specs/src/librarian/knowledge-graph-cases.json", LibrarianKnowledgeGraphCasesTable.serializer()),
            Table("librarianMessages", "specs/src/librarian/messages.json", xynolog.types.LibrarianMessages.serializer()),
            Table("librarianPlaces", "specs/src/librarian/places.json", xynolog.types.LibrarianPlaces.serializer()),
            Table("librarianPromptCases", "specs/src/librarian/prompt-cases.json", LibrarianPromptCasesTable.serializer()),
            Table("librarianReplyCases", "specs/src/librarian/reply-cases.json", LibrarianReplyCasesTable.serializer()),
            Table("librarianScoreCases", "specs/src/librarian/score-cases.json", LibrarianScoreCasesTable.serializer()),
            Table("librarianSearchCases", "specs/src/librarian/search-cases.json", LibrarianSearchCasesTable.serializer()),
            Table("librarianWindowCases", "specs/src/librarian/window-cases.json", LibrarianWindowCasesTable.serializer()),
            Table("localesRegistry", "specs/src/locales/registry.json", xynolog.types.LocalesRegistry.serializer()),
            Table("localesTagCases", "specs/src/locales/tag-cases.json", LocalesTagCasesTable.serializer()),
            Table("mcpTools", "specs/src/mcp/tools.json", xynolog.types.McpTools.serializer()),
            Table("mediaTypesCases", "specs/src/media-types/cases.json", MediaTypesCasesTable.serializer()),
            Table("mediaTypesRegistry", "specs/src/media-types/registry.json", xynolog.types.MediaTypesRegistry.serializer()),
            Table("principalsCases", "specs/src/principals/cases.json", PrincipalsCasesTable.serializer()),
            Table("principalsKindCases", "specs/src/principals/kind-cases.json", PrincipalsKindCasesTable.serializer()),
            Table("principalsNamingCases", "specs/src/principals/naming-cases.json", PrincipalsNamingCasesTable.serializer()),
            Table("principalsRoles", "specs/src/principals/roles.json", xynolog.types.PrincipalsRoles.serializer()),
            Table("resourcesReaderCases", "specs/src/resources/reader-cases.json", ResourcesReaderCasesTable.serializer()),
            Table("retryCases", "specs/src/retry/cases.json", RetryCasesTable.serializer()),
            Table("retryRules", "specs/src/retry/rules.json", xynolog.types.RetryRules.serializer()),
            Table("sdkTelemetryTelemetry", "specs/src/sdk-telemetry/telemetry.json", xynolog.types.SdkTelemetryTelemetry.serializer()),
            Table("serviceEnvironmentBootRefusals", "specs/src/service-environment/boot-refusals.json", xynolog.types.ServiceEnvironmentBootRefusals.serializer()),
            Table("serviceEnvironmentVariables", "specs/src/service-environment/variables.json", xynolog.types.ServiceEnvironmentVariables.serializer()),
            Table("serviceTelemetryLogLines", "specs/src/service-telemetry/log-lines.json", xynolog.types.ServiceTelemetryLogLines.serializer()),
            Table("serviceTelemetryMessages", "specs/src/service-telemetry/messages.json", xynolog.types.ServiceTelemetryMessages.serializer()),
            Table("serviceTelemetryTelemetry", "specs/src/service-telemetry/telemetry.json", xynolog.types.ServiceTelemetryTelemetry.serializer()),
            Table("sessionCacheCases", "specs/src/session/cache-cases.json", SessionCacheCasesTable.serializer()),
            Table("sessionCases", "specs/src/session/cases.json", SessionCasesTable.serializer()),
            Table("sessionClientAssertionCases", "specs/src/session/client-assertion-cases.json", SessionClientAssertionCasesTable.serializer()),
            Table("sessionGatewayUrlCases", "specs/src/session/gateway-url-cases.json", SessionGatewayUrlCasesTable.serializer()),
            Table("sessionOauth", "specs/src/session/oauth.json", xynolog.types.SessionOauth.serializer()),
            Table("sessionOpenResourceCases", "specs/src/session/open-resource-cases.json", SessionOpenResourceCasesTable.serializer()),
            Table("sessionPersistedCases", "specs/src/session/persisted-cases.json", SessionPersistedCasesTable.serializer()),
            Table("sessionRegistryCases", "specs/src/session/registry-cases.json", SessionRegistryCasesTable.serializer()),
            Table("sessionRegistryErrorsCases", "specs/src/session/registry-errors-cases.json", SessionRegistryErrorsCasesTable.serializer()),
            Table("sessionStored", "specs/src/session/stored.json", SessionStoredTable.serializer()),
            Table("signInStoreCases", "specs/src/sign-in-store/cases.json", SignInStoreCasesTable.serializer()),
            Table("signInStoreNames", "specs/src/sign-in-store/names.json", xynolog.types.SignInStoreNames.serializer()),
            Table("signInStoreOwnerOnly", "specs/src/sign-in-store/owner-only.json", xynolog.types.SignInStoreOwnerOnly.serializer()),
            Table("smelterApplied", "specs/src/smelter/applied.json", xynolog.types.SmelterApplied.serializer()),
            Table("smelterMessages", "specs/src/smelter/messages.json", xynolog.types.SmelterMessages.serializer()),
            Table("smelterReconcileCases", "specs/src/smelter/reconcile-cases.json", SmelterReconcileCasesTable.serializer()),
            Table("stackCases", "specs/src/stack/cases.json", StackCasesTable.serializer()),
            Table("stewardFollowed", "specs/src/steward/followed.json", xynolog.types.StewardFollowed.serializer()),
            Table("stewardIdCases", "specs/src/steward/id-cases.json", StewardIdCasesTable.serializer()),
            Table("stewardLookCases", "specs/src/steward/look-cases.json", StewardLookCasesTable.serializer()),
            Table("stewardPauseCases", "specs/src/steward/pause-cases.json", StewardPauseCasesTable.serializer()),
            Table("stewardRuleCases", "specs/src/steward/rule-cases.json", StewardRuleCasesTable.serializer()),
            Table("stewardRules", "specs/src/steward/rules.json", xynolog.types.StewardRules.serializer()),
            Table("stewardWords", "specs/src/steward/words.json", xynolog.types.StewardWords.serializer()),
            Table("textAnchoredTextCases", "specs/src/text/anchored-text-cases.json", TextAnchoredTextCasesTable.serializer()),
            Table("textChunkCases", "specs/src/text/chunk-cases.json", TextChunkCasesTable.serializer()),
            Table("textDecodeCases", "specs/src/text/decode-cases.json", TextDecodeCasesTable.serializer()),
            Table("textEncodingCases", "specs/src/text/encoding-cases.json", TextEncodingCasesTable.serializer()),
            Table("textOffsetCases", "specs/src/text/offset-cases.json", TextOffsetCasesTable.serializer()),
            Table("textUnpackCases", "specs/src/text/unpack-cases.json", TextUnpackCasesTable.serializer()),
            Table("vectorsPayloadCases", "specs/src/vectors/payload-cases.json", VectorsPayloadCasesTable.serializer()),
            Table("vectorsStoreCases", "specs/src/vectors/store-cases.json", VectorsStoreCasesTable.serializer()),
            Table("vectorsTokenCases", "specs/src/vectors/token-cases.json", VectorsTokenCasesTable.serializer()),
            Table("weaverFoldCases", "specs/src/weaver/fold-cases.json", WeaverFoldCasesTable.serializer()),
            Table("weaverFolded", "specs/src/weaver/folded.json", xynolog.types.WeaverFolded.serializer()),
            Table("weaverMessages", "specs/src/weaver/messages.json", xynolog.types.WeaverMessages.serializer()),
            Table("workerAnswerFormats", "specs/src/worker/answer-formats.json", xynolog.types.WorkerAnswerFormats.serializer()),
            Table("workerChunkPlanCases", "specs/src/worker/chunk-plan-cases.json", WorkerChunkPlanCasesTable.serializer()),
            Table("workerCitationCases", "specs/src/worker/citation-cases.json", WorkerCitationCasesTable.serializer()),
            Table("workerExtractionCases", "specs/src/worker/extraction-cases.json", WorkerExtractionCasesTable.serializer()),
            Table("workerFailureClassCases", "specs/src/worker/failure-class-cases.json", WorkerFailureClassCasesTable.serializer()),
            Table("workerGenerationChoices", "specs/src/worker/generation-choices.json", xynolog.types.WorkerGenerationChoices.serializer()),
            Table("workerMessages", "specs/src/worker/messages.json", xynolog.types.WorkerMessages.serializer()),
            Table("workerParserCases", "specs/src/worker/parser-cases.json", WorkerParserCasesTable.serializer()),
            Table("workerPromptCases", "specs/src/worker/prompt-cases.json", WorkerPromptCasesTable.serializer()),
        )

    /** Every schema's `$id`, in its files' order. */
    @Generated
    @JvmField
    public val SCHEMA_IDS: List<String> =
        listOf(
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
        )

    /** Each schema's file, by its `$id`. */
    private val SCHEMA_FILES: Map<String, String> =
        mapOf(
            "https://xynolog.org/protocol/CaseTable.json" to "specs/src/CaseTable.json",
            "https://xynolog.org/protocol/HttpStatus.json" to "specs/src/HttpStatus.json",
            "https://xynolog.org/protocol/JsonSchema.json" to "specs/src/JsonSchema.json",
            "https://xynolog.org/protocol/LeanAxioms.json" to "specs/src/LeanAxioms.json",
            "https://xynolog.org/protocol/AnnotationsBuilderCases.json" to "specs/src/annotations/AnnotationsBuilderCases.json",
            "https://xynolog.org/protocol/AnnotationsIdCases.json" to "specs/src/annotations/AnnotationsIdCases.json",
            "https://xynolog.org/protocol/AnnotationsMediaFragmentCases.json" to "specs/src/annotations/AnnotationsMediaFragmentCases.json",
            "https://xynolog.org/protocol/AnnotationsPdfFragmentCases.json" to "specs/src/annotations/AnnotationsPdfFragmentCases.json",
            "https://xynolog.org/protocol/AnnotationsPdfLocateCases.json" to "specs/src/annotations/AnnotationsPdfLocateCases.json",
            "https://xynolog.org/protocol/AnnotationsReaderCases.json" to "specs/src/annotations/AnnotationsReaderCases.json",
            "https://xynolog.org/protocol/AnnotationsReconcileCases.json" to "specs/src/annotations/AnnotationsReconcileCases.json",
            "https://xynolog.org/protocol/AnnotationsRegionCases.json" to "specs/src/annotations/AnnotationsRegionCases.json",
            "https://xynolog.org/protocol/AnnotationsSvgSizeCases.json" to "specs/src/annotations/AnnotationsSvgSizeCases.json",
            "https://xynolog.org/protocol/AnnotationsTextUnderCases.json" to "specs/src/annotations/AnnotationsTextUnderCases.json",
            "https://xynolog.org/protocol/ArchivistAcceptCases.json" to "specs/src/archivist/ArchivistAcceptCases.json",
            "https://xynolog.org/protocol/ArchivistAskCases.json" to "specs/src/archivist/ArchivistAskCases.json",
            "https://xynolog.org/protocol/ArchivistConfig.json" to "specs/src/archivist/ArchivistConfig.json",
            "https://xynolog.org/protocol/ArchivistConversationFileCases.json" to "specs/src/archivist/ArchivistConversationFileCases.json",
            "https://xynolog.org/protocol/ArchivistDefaultEntityTypes.json" to "specs/src/archivist/ArchivistDefaultEntityTypes.json",
            "https://xynolog.org/protocol/ArchivistDerived.json" to "specs/src/archivist/ArchivistDerived.json",
            "https://xynolog.org/protocol/ArchivistEventRuleCases.json" to "specs/src/archivist/ArchivistEventRuleCases.json",
            "https://xynolog.org/protocol/ArchivistEventsResponse.json" to "specs/src/archivist/ArchivistEventsResponse.json",
            "https://xynolog.org/protocol/ArchivistExampleCases.json" to "specs/src/archivist/ArchivistExampleCases.json",
            "https://xynolog.org/protocol/ArchivistHealth.json" to "specs/src/archivist/ArchivistHealth.json",
            "https://xynolog.org/protocol/ArchivistLayout.json" to "specs/src/archivist/ArchivistLayout.json",
            "https://xynolog.org/protocol/ArchivistLeanAskCases.json" to "specs/src/archivist/ArchivistLeanAskCases.json",
            "https://xynolog.org/protocol/ArchivistLeanEventRuleCases.json" to "specs/src/archivist/ArchivistLeanEventRuleCases.json",
            "https://xynolog.org/protocol/ArchivistMessages.json" to "specs/src/archivist/ArchivistMessages.json",
            "https://xynolog.org/protocol/ArchivistShardCases.json" to "specs/src/archivist/ArchivistShardCases.json",
            "https://xynolog.org/protocol/ArchivistStream.json" to "specs/src/archivist/ArchivistStream.json",
            "https://xynolog.org/protocol/ArchivistStreamName.json" to "specs/src/archivist/ArchivistStreamName.json",
            "https://xynolog.org/protocol/ArchivistStreamsResponse.json" to "specs/src/archivist/ArchivistStreamsResponse.json",
            "https://xynolog.org/protocol/DerivedFile.json" to "specs/src/archivist/DerivedFile.json",
            "https://xynolog.org/protocol/KnowledgeBaseFile.json" to "specs/src/archivist/KnowledgeBaseFile.json",
            "https://xynolog.org/protocol/PathHole.json" to "specs/src/archivist/PathHole.json",
            "https://xynolog.org/protocol/BusAnswerCases.json" to "specs/src/bus/BusAnswerCases.json",
            "https://xynolog.org/protocol/BusEventIdCases.json" to "specs/src/bus/BusEventIdCases.json",
            "https://xynolog.org/protocol/BusFrameCases.json" to "specs/src/bus/BusFrameCases.json",
            "https://xynolog.org/protocol/BusLogCases.json" to "specs/src/bus/BusLogCases.json",
            "https://xynolog.org/protocol/BusRegistry.json" to "specs/src/bus/BusRegistry.json",
            "https://xynolog.org/protocol/BusReplyBounds.json" to "specs/src/bus/BusReplyBounds.json",
            "https://xynolog.org/protocol/ClientClockCases.json" to "specs/src/client/ClientClockCases.json",
            "https://xynolog.org/protocol/ClientConnectionStates.json" to "specs/src/client/ClientConnectionStates.json",
            "https://xynolog.org/protocol/ClientFaultWords.json" to "specs/src/client/ClientFaultWords.json",
            "https://xynolog.org/protocol/ClientOptionDefaults.json" to "specs/src/client/ClientOptionDefaults.json",
            "https://xynolog.org/protocol/ClientRefresh.json" to "specs/src/client/ClientRefresh.json",
            "https://xynolog.org/protocol/ClientRegistry.json" to "specs/src/client/ClientRegistry.json",
            "https://xynolog.org/protocol/ClientShapeCases.json" to "specs/src/client/ClientShapeCases.json",
            "https://xynolog.org/protocol/ClientStateUnits.json" to "specs/src/client/ClientStateUnits.json",
            "https://xynolog.org/protocol/ClientSurface.json" to "specs/src/client/ClientSurface.json",
            "https://xynolog.org/protocol/ClientTesting.json" to "specs/src/client/ClientTesting.json",
            "https://xynolog.org/protocol/ClientTiming.json" to "specs/src/client/ClientTiming.json",
            "https://xynolog.org/protocol/Expected.json" to "specs/src/client/Expected.json",
            "https://xynolog.org/protocol/KbReadKind.json" to "specs/src/client/KbReadKind.json",
            "https://xynolog.org/protocol/RetryBudget.json" to "specs/src/client/RetryBudget.json",
            "https://xynolog.org/protocol/TabVerdict.json" to "specs/src/client/TabVerdict.json",
            "https://xynolog.org/protocol/AccessToken.json" to "specs/src/client/types/AccessToken.json",
            "https://xynolog.org/protocol/AnchorMethod.json" to "specs/src/client/types/AnchorMethod.json",
            "https://xynolog.org/protocol/BeginAuthorizationOptions.json" to "specs/src/client/types/BeginAuthorizationOptions.json",
            "https://xynolog.org/protocol/ByteSource.json" to "specs/src/client/types/ByteSource.json",
            "https://xynolog.org/protocol/ByteStream.json" to "specs/src/client/types/ByteStream.json",
            "https://xynolog.org/protocol/CacheState.json" to "specs/src/client/types/CacheState.json",
            "https://xynolog.org/protocol/CacheStatus.json" to "specs/src/client/types/CacheStatus.json",
            "https://xynolog.org/protocol/ChannelName.json" to "specs/src/client/types/ChannelName.json",
            "https://xynolog.org/protocol/ClaimOptions.json" to "specs/src/client/types/ClaimOptions.json",
            "https://xynolog.org/protocol/ClaimRefusal.json" to "specs/src/client/types/ClaimRefusal.json",
            "https://xynolog.org/protocol/ConnectionState.json" to "specs/src/client/types/ConnectionState.json",
            "https://xynolog.org/protocol/CreateFromTokenOptions.json" to "specs/src/client/types/CreateFromTokenOptions.json",
            "https://xynolog.org/protocol/DelegationFailureCode.json" to "specs/src/client/types/DelegationFailureCode.json",
            "https://xynolog.org/protocol/Delivered.json" to "specs/src/client/types/Delivered.json",
            "https://xynolog.org/protocol/DeviceCode.json" to "specs/src/client/types/DeviceCode.json",
            "https://xynolog.org/protocol/EngineWithLimits.json" to "specs/src/client/types/EngineWithLimits.json",
            "https://xynolog.org/protocol/EnginesWithLimits.json" to "specs/src/client/types/EnginesWithLimits.json",
            "https://xynolog.org/protocol/Envelope.json" to "specs/src/client/types/Envelope.json",
            "https://xynolog.org/protocol/Fault.json" to "specs/src/client/types/Fault.json",
            "https://xynolog.org/protocol/FrameRefusal.json" to "specs/src/client/types/FrameRefusal.json",
            "https://xynolog.org/protocol/FrameRefusalReason.json" to "specs/src/client/types/FrameRefusalReason.json",
            "https://xynolog.org/protocol/GatherResourceOptions.json" to "specs/src/client/types/GatherResourceOptions.json",
            "https://xynolog.org/protocol/HeldJobRecord.json" to "specs/src/client/types/HeldJobRecord.json",
            "https://xynolog.org/protocol/HeldJobStall.json" to "specs/src/client/types/HeldJobStall.json",
            "https://xynolog.org/protocol/IssuedTokens.json" to "specs/src/client/types/IssuedTokens.json",
            "https://xynolog.org/protocol/JobCheckpoint.json" to "specs/src/client/types/JobCheckpoint.json",
            "https://xynolog.org/protocol/JobFailure.json" to "specs/src/client/types/JobFailure.json",
            "https://xynolog.org/protocol/JobReached.json" to "specs/src/client/types/JobReached.json",
            "https://xynolog.org/protocol/JobsState.json" to "specs/src/client/types/JobsState.json",
            "https://xynolog.org/protocol/KbIdentityConflict.json" to "specs/src/client/types/KbIdentityConflict.json",
            "https://xynolog.org/protocol/MarkAnnotationRequest.json" to "specs/src/client/types/MarkAnnotationRequest.json",
            "https://xynolog.org/protocol/MatchQuality.json" to "specs/src/client/types/MatchQuality.json",
            "https://xynolog.org/protocol/MatchSearchOptions.json" to "specs/src/client/types/MatchSearchOptions.json",
            "https://xynolog.org/protocol/MediaUrl.json" to "specs/src/client/types/MediaUrl.json",
            "https://xynolog.org/protocol/OperationName.json" to "specs/src/client/types/OperationName.json",
            "https://xynolog.org/protocol/PdfCoordinate.json" to "specs/src/client/types/PdfCoordinate.json",
            "https://xynolog.org/protocol/PendingAnnotation.json" to "specs/src/client/types/PendingAnnotation.json",
            "https://xynolog.org/protocol/PermissionDenied.json" to "specs/src/client/types/PermissionDenied.json",
            "https://xynolog.org/protocol/PutAnchoredTextRequest.json" to "specs/src/client/types/PutAnchoredTextRequest.json",
            "https://xynolog.org/protocol/PutBinaryRequest.json" to "specs/src/client/types/PutBinaryRequest.json",
            "https://xynolog.org/protocol/PutGivenTextRequest.json" to "specs/src/client/types/PutGivenTextRequest.json",
            "https://xynolog.org/protocol/PutMessageRequest.json" to "specs/src/client/types/PutMessageRequest.json",
            "https://xynolog.org/protocol/PutRepresentationRequest.json" to "specs/src/client/types/PutRepresentationRequest.json",
            "https://xynolog.org/protocol/QuotedText.json" to "specs/src/client/types/QuotedText.json",
            "https://xynolog.org/protocol/ReconciledSpan.json" to "specs/src/client/types/ReconciledSpan.json",
            "https://xynolog.org/protocol/ReferencedByFilters.json" to "specs/src/client/types/ReferencedByFilters.json",
            "https://xynolog.org/protocol/RequestFailureCode.json" to "specs/src/client/types/RequestFailureCode.json",
            "https://xynolog.org/protocol/ResourceRepresentation.json" to "specs/src/client/types/ResourceRepresentation.json",
            "https://xynolog.org/protocol/ResourceRepresentationStream.json" to "specs/src/client/types/ResourceRepresentationStream.json",
            "https://xynolog.org/protocol/ResourceSearchFilters.json" to "specs/src/client/types/ResourceSearchFilters.json",
            "https://xynolog.org/protocol/ScopedChannelName.json" to "specs/src/client/types/ScopedChannelName.json",
            "https://xynolog.org/protocol/SearchState.json" to "specs/src/client/types/SearchState.json",
            "https://xynolog.org/protocol/SessionEnded.json" to "specs/src/client/types/SessionEnded.json",
            "https://xynolog.org/protocol/TextSpan.json" to "specs/src/client/types/TextSpan.json",
            "https://xynolog.org/protocol/TraceCarrier.json" to "specs/src/client/types/TraceCarrier.json",
            "https://xynolog.org/protocol/UnscopedChannelName.json" to "specs/src/client/types/UnscopedChannelName.json",
            "https://xynolog.org/protocol/UploadProgress.json" to "specs/src/client/types/UploadProgress.json",
            "https://xynolog.org/protocol/WorkerVitals.json" to "specs/src/client/types/WorkerVitals.json",
            "https://xynolog.org/protocol/AddRepresentationResponse.json" to "specs/src/components/schemas/AddRepresentationResponse.json",
            "https://xynolog.org/protocol/AddedRepresentationRole.json" to "specs/src/components/schemas/AddedRepresentationRole.json",
            "https://xynolog.org/protocol/Agent.json" to "specs/src/components/schemas/Agent.json",
            "https://xynolog.org/protocol/AgentPerson.json" to "specs/src/components/schemas/AgentPerson.json",
            "https://xynolog.org/protocol/AgentSoftware.json" to "specs/src/components/schemas/AgentSoftware.json",
            "https://xynolog.org/protocol/AnchorRect.json" to "specs/src/components/schemas/AnchorRect.json",
            "https://xynolog.org/protocol/AnchoredText.json" to "specs/src/components/schemas/AnchoredText.json",
            "https://xynolog.org/protocol/AnchoredTextAbsent.json" to "specs/src/components/schemas/AnchoredTextAbsent.json",
            "https://xynolog.org/protocol/AnchoredTextAnswer.json" to "specs/src/components/schemas/AnchoredTextAnswer.json",
            "https://xynolog.org/protocol/AnchoredTextFields.json" to "specs/src/components/schemas/AnchoredTextFields.json",
            "https://xynolog.org/protocol/AnchoredTextJobDone.json" to "specs/src/components/schemas/AnchoredTextJobDone.json",
            "https://xynolog.org/protocol/AnchoredTextJobParams.json" to "specs/src/components/schemas/AnchoredTextJobParams.json",
            "https://xynolog.org/protocol/AnchoredTextMade.json" to "specs/src/components/schemas/AnchoredTextMade.json",
            "https://xynolog.org/protocol/AnchoredTextUpload.json" to "specs/src/components/schemas/AnchoredTextUpload.json",
            "https://xynolog.org/protocol/Annotation.json" to "specs/src/components/schemas/Annotation.json",
            "https://xynolog.org/protocol/AnnotationAddedPayload.json" to "specs/src/components/schemas/AnnotationAddedPayload.json",
            "https://xynolog.org/protocol/AnnotationBodies.json" to "specs/src/components/schemas/AnnotationBodies.json",
            "https://xynolog.org/protocol/AnnotationBody.json" to "specs/src/components/schemas/AnnotationBody.json",
            "https://xynolog.org/protocol/AnnotationBodyUpdatedPayload.json" to "specs/src/components/schemas/AnnotationBodyUpdatedPayload.json",
            "https://xynolog.org/protocol/AnnotationId.json" to "specs/src/components/schemas/AnnotationId.json",
            "https://xynolog.org/protocol/AnnotationReference.json" to "specs/src/components/schemas/AnnotationReference.json",
            "https://xynolog.org/protocol/AnnotationRemovedPayload.json" to "specs/src/components/schemas/AnnotationRemovedPayload.json",
            "https://xynolog.org/protocol/AnnotationSelector.json" to "specs/src/components/schemas/AnnotationSelector.json",
            "https://xynolog.org/protocol/AnnotationTarget.json" to "specs/src/components/schemas/AnnotationTarget.json",
            "https://xynolog.org/protocol/AnnotationsMade.json" to "specs/src/components/schemas/AnnotationsMade.json",
            "https://xynolog.org/protocol/ArchivistEngines.json" to "specs/src/components/schemas/ArchivistEngines.json",
            "https://xynolog.org/protocol/AssessingJobParams.json" to "specs/src/components/schemas/AssessingJobParams.json",
            "https://xynolog.org/protocol/AssignedJobAppend.json" to "specs/src/components/schemas/AssignedJobAppend.json",
            "https://xynolog.org/protocol/AttributedEvent.json" to "specs/src/components/schemas/AttributedEvent.json",
            "https://xynolog.org/protocol/BeckonFocusEvent.json" to "specs/src/components/schemas/BeckonFocusEvent.json",
            "https://xynolog.org/protocol/BeckonHoverEvent.json" to "specs/src/components/schemas/BeckonHoverEvent.json",
            "https://xynolog.org/protocol/BeckonSparkleEvent.json" to "specs/src/components/schemas/BeckonSparkleEvent.json",
            "https://xynolog.org/protocol/Binary.json" to "specs/src/components/schemas/Binary.json",
            "https://xynolog.org/protocol/BindBodyOperation.json" to "specs/src/components/schemas/BindBodyOperation.json",
            "https://xynolog.org/protocol/BindBodyUpdated.json" to "specs/src/components/schemas/BindBodyUpdated.json",
            "https://xynolog.org/protocol/BindInitiateCommand.json" to "specs/src/components/schemas/BindInitiateCommand.json",
            "https://xynolog.org/protocol/BindUpdateBodyCommand.json" to "specs/src/components/schemas/BindUpdateBodyCommand.json",
            "https://xynolog.org/protocol/BodyOperation.json" to "specs/src/components/schemas/BodyOperation.json",
            "https://xynolog.org/protocol/BodyOperationAdd.json" to "specs/src/components/schemas/BodyOperationAdd.json",
            "https://xynolog.org/protocol/BodyOperationRemove.json" to "specs/src/components/schemas/BodyOperationRemove.json",
            "https://xynolog.org/protocol/BodyOperationReplace.json" to "specs/src/components/schemas/BodyOperationReplace.json",
            "https://xynolog.org/protocol/BodyPurpose.json" to "specs/src/components/schemas/BodyPurpose.json",
            "https://xynolog.org/protocol/BrowseAnnotationHistoryRequest.json" to "specs/src/components/schemas/BrowseAnnotationHistoryRequest.json",
            "https://xynolog.org/protocol/BrowseAnnotationHistoryResult.json" to "specs/src/components/schemas/BrowseAnnotationHistoryResult.json",
            "https://xynolog.org/protocol/BrowseAnnotationRequest.json" to "specs/src/components/schemas/BrowseAnnotationRequest.json",
            "https://xynolog.org/protocol/BrowseAnnotationResult.json" to "specs/src/components/schemas/BrowseAnnotationResult.json",
            "https://xynolog.org/protocol/BrowseClickEvent.json" to "specs/src/components/schemas/BrowseClickEvent.json",
            "https://xynolog.org/protocol/BrowseConversationsRequest.json" to "specs/src/components/schemas/BrowseConversationsRequest.json",
            "https://xynolog.org/protocol/BrowseConversationsResult.json" to "specs/src/components/schemas/BrowseConversationsResult.json",
            "https://xynolog.org/protocol/BrowseDirectoryFailed.json" to "specs/src/components/schemas/BrowseDirectoryFailed.json",
            "https://xynolog.org/protocol/BrowseDirectoryRequest.json" to "specs/src/components/schemas/BrowseDirectoryRequest.json",
            "https://xynolog.org/protocol/BrowseDirectoryResult.json" to "specs/src/components/schemas/BrowseDirectoryResult.json",
            "https://xynolog.org/protocol/BrowseDirectoryResultResponse.json" to "specs/src/components/schemas/BrowseDirectoryResultResponse.json",
            "https://xynolog.org/protocol/BrowseEnginesRequest.json" to "specs/src/components/schemas/BrowseEnginesRequest.json",
            "https://xynolog.org/protocol/BrowseEnginesResult.json" to "specs/src/components/schemas/BrowseEnginesResult.json",
            "https://xynolog.org/protocol/BrowseEntityTypeClickedEvent.json" to "specs/src/components/schemas/BrowseEntityTypeClickedEvent.json",
            "https://xynolog.org/protocol/BrowseEntityTypesRequest.json" to "specs/src/components/schemas/BrowseEntityTypesRequest.json",
            "https://xynolog.org/protocol/BrowseEntityTypesResult.json" to "specs/src/components/schemas/BrowseEntityTypesResult.json",
            "https://xynolog.org/protocol/BrowseEventsRequest.json" to "specs/src/components/schemas/BrowseEventsRequest.json",
            "https://xynolog.org/protocol/BrowseEventsResult.json" to "specs/src/components/schemas/BrowseEventsResult.json",
            "https://xynolog.org/protocol/BrowseExternalNavigateEvent.json" to "specs/src/components/schemas/BrowseExternalNavigateEvent.json",
            "https://xynolog.org/protocol/BrowseKbRequest.json" to "specs/src/components/schemas/BrowseKbRequest.json",
            "https://xynolog.org/protocol/BrowseKbResult.json" to "specs/src/components/schemas/BrowseKbResult.json",
            "https://xynolog.org/protocol/BrowseLinkClickedEvent.json" to "specs/src/components/schemas/BrowseLinkClickedEvent.json",
            "https://xynolog.org/protocol/BrowsePanelOpenEvent.json" to "specs/src/components/schemas/BrowsePanelOpenEvent.json",
            "https://xynolog.org/protocol/BrowsePanelToggleEvent.json" to "specs/src/components/schemas/BrowsePanelToggleEvent.json",
            "https://xynolog.org/protocol/BrowseProfilesRequest.json" to "specs/src/components/schemas/BrowseProfilesRequest.json",
            "https://xynolog.org/protocol/BrowseProfilesResult.json" to "specs/src/components/schemas/BrowseProfilesResult.json",
            "https://xynolog.org/protocol/BrowseResourceCloseEvent.json" to "specs/src/components/schemas/BrowseResourceCloseEvent.json",
            "https://xynolog.org/protocol/BrowseResourceOpenEvent.json" to "specs/src/components/schemas/BrowseResourceOpenEvent.json",
            "https://xynolog.org/protocol/BrowseResourceReorderEvent.json" to "specs/src/components/schemas/BrowseResourceReorderEvent.json",
            "https://xynolog.org/protocol/BrowseResourceRequest.json" to "specs/src/components/schemas/BrowseResourceRequest.json",
            "https://xynolog.org/protocol/BrowseResourceResult.json" to "specs/src/components/schemas/BrowseResourceResult.json",
            "https://xynolog.org/protocol/BrowseResourceViewedEvent.json" to "specs/src/components/schemas/BrowseResourceViewedEvent.json",
            "https://xynolog.org/protocol/BrowseResourcesRequest.json" to "specs/src/components/schemas/BrowseResourcesRequest.json",
            "https://xynolog.org/protocol/BrowseResourcesResult.json" to "specs/src/components/schemas/BrowseResourcesResult.json",
            "https://xynolog.org/protocol/BrowseRouterPushEvent.json" to "specs/src/components/schemas/BrowseRouterPushEvent.json",
            "https://xynolog.org/protocol/BrowseTagSchemasRequest.json" to "specs/src/components/schemas/BrowseTagSchemasRequest.json",
            "https://xynolog.org/protocol/BrowseTagSchemasResult.json" to "specs/src/components/schemas/BrowseTagSchemasResult.json",
            "https://xynolog.org/protocol/BusEmitAccepted.json" to "specs/src/components/schemas/BusEmitAccepted.json",
            "https://xynolog.org/protocol/BusEmitRequest.json" to "specs/src/components/schemas/BusEmitRequest.json",
            "https://xynolog.org/protocol/BusEventMessage.json" to "specs/src/components/schemas/BusEventMessage.json",
            "https://xynolog.org/protocol/BusFrame.json" to "specs/src/components/schemas/BusFrame.json",
            "https://xynolog.org/protocol/BusPingMessage.json" to "specs/src/components/schemas/BusPingMessage.json",
            "https://xynolog.org/protocol/BusResumeGap.json" to "specs/src/components/schemas/BusResumeGap.json",
            "https://xynolog.org/protocol/BusStreamMessage.json" to "specs/src/components/schemas/BusStreamMessage.json",
            "https://xynolog.org/protocol/BusSubscribeRequest.json" to "specs/src/components/schemas/BusSubscribeRequest.json",
            "https://xynolog.org/protocol/CallId.json" to "specs/src/components/schemas/CallId.json",
            "https://xynolog.org/protocol/CancelAcceptedJobAppend.json" to "specs/src/components/schemas/CancelAcceptedJobAppend.json",
            "https://xynolog.org/protocol/CancelledJobAppend.json" to "specs/src/components/schemas/CancelledJobAppend.json",
            "https://xynolog.org/protocol/CloneResourceWithTokenResponse.json" to "specs/src/components/schemas/CloneResourceWithTokenResponse.json",
            "https://xynolog.org/protocol/CommandError.json" to "specs/src/components/schemas/CommandError.json",
            "https://xynolog.org/protocol/CommentingJobParams.json" to "specs/src/components/schemas/CommentingJobParams.json",
            "https://xynolog.org/protocol/CompletedJobAppend.json" to "specs/src/components/schemas/CompletedJobAppend.json",
            "https://xynolog.org/protocol/CompletedJobSettleCommand.json" to "specs/src/components/schemas/CompletedJobSettleCommand.json",
            "https://xynolog.org/protocol/ContentFormat.json" to "specs/src/components/schemas/ContentFormat.json",
            "https://xynolog.org/protocol/ContextualSummaryResponse.json" to "specs/src/components/schemas/ContextualSummaryResponse.json",
            "https://xynolog.org/protocol/Conversation.json" to "specs/src/components/schemas/Conversation.json",
            "https://xynolog.org/protocol/ConversationCallToolsCommand.json" to "specs/src/components/schemas/ConversationCallToolsCommand.json",
            "https://xynolog.org/protocol/ConversationEndRunCommand.json" to "specs/src/components/schemas/ConversationEndRunCommand.json",
            "https://xynolog.org/protocol/ConversationId.json" to "specs/src/components/schemas/ConversationId.json",
            "https://xynolog.org/protocol/ConversationNamedPayload.json" to "specs/src/components/schemas/ConversationNamedPayload.json",
            "https://xynolog.org/protocol/ConversationReference.json" to "specs/src/components/schemas/ConversationReference.json",
            "https://xynolog.org/protocol/ConversationReturnToolCommand.json" to "specs/src/components/schemas/ConversationReturnToolCommand.json",
            "https://xynolog.org/protocol/ConversationRun.json" to "specs/src/components/schemas/ConversationRun.json",
            "https://xynolog.org/protocol/ConversationRunDetail.json" to "specs/src/components/schemas/ConversationRunDetail.json",
            "https://xynolog.org/protocol/ConversationRunState.json" to "specs/src/components/schemas/ConversationRunState.json",
            "https://xynolog.org/protocol/ConversationStartRunCommand.json" to "specs/src/components/schemas/ConversationStartRunCommand.json",
            "https://xynolog.org/protocol/ConversationSummary.json" to "specs/src/components/schemas/ConversationSummary.json",
            "https://xynolog.org/protocol/ConversationTurn.json" to "specs/src/components/schemas/ConversationTurn.json",
            "https://xynolog.org/protocol/CreateAnnotationRequest.json" to "specs/src/components/schemas/CreateAnnotationRequest.json",
            "https://xynolog.org/protocol/CreateResourceResponse.json" to "specs/src/components/schemas/CreateResourceResponse.json",
            "https://xynolog.org/protocol/CursorsPath.json" to "specs/src/components/schemas/CursorsPath.json",
            "https://xynolog.org/protocol/DerivedTextMediaType.json" to "specs/src/components/schemas/DerivedTextMediaType.json",
            "https://xynolog.org/protocol/DirEntry.json" to "specs/src/components/schemas/DirEntry.json",
            "https://xynolog.org/protocol/DirectoryEntry.json" to "specs/src/components/schemas/DirectoryEntry.json",
            "https://xynolog.org/protocol/Engine.json" to "specs/src/components/schemas/Engine.json",
            "https://xynolog.org/protocol/EngineEntry.json" to "specs/src/components/schemas/EngineEntry.json",
            "https://xynolog.org/protocol/EngineLimits.json" to "specs/src/components/schemas/EngineLimits.json",
            "https://xynolog.org/protocol/EnrichedResourceEvent.json" to "specs/src/components/schemas/EnrichedResourceEvent.json",
            "https://xynolog.org/protocol/EntityTagChangedPayload.json" to "specs/src/components/schemas/EntityTagChangedPayload.json",
            "https://xynolog.org/protocol/EntityTypeAddedPayload.json" to "specs/src/components/schemas/EntityTypeAddedPayload.json",
            "https://xynolog.org/protocol/EntityTypesProjection.json" to "specs/src/components/schemas/EntityTypesProjection.json",
            "https://xynolog.org/protocol/EphemeralEventId.json" to "specs/src/components/schemas/EphemeralEventId.json",
            "https://xynolog.org/protocol/ErrorResponse.json" to "specs/src/components/schemas/ErrorResponse.json",
            "https://xynolog.org/protocol/EventMetadata.json" to "specs/src/components/schemas/EventMetadata.json",
            "https://xynolog.org/protocol/ExtractedText.json" to "specs/src/components/schemas/ExtractedText.json",
            "https://xynolog.org/protocol/ExtractionDeclined.json" to "specs/src/components/schemas/ExtractionDeclined.json",
            "https://xynolog.org/protocol/ExtractionDeclinedReason.json" to "specs/src/components/schemas/ExtractionDeclinedReason.json",
            "https://xynolog.org/protocol/ExtractionMethod.json" to "specs/src/components/schemas/ExtractionMethod.json",
            "https://xynolog.org/protocol/ExtractionOutcome.json" to "specs/src/components/schemas/ExtractionOutcome.json",
            "https://xynolog.org/protocol/FailedJobAppend.json" to "specs/src/components/schemas/FailedJobAppend.json",
            "https://xynolog.org/protocol/FailedJobSettleCommand.json" to "specs/src/components/schemas/FailedJobSettleCommand.json",
            "https://xynolog.org/protocol/FailureClass.json" to "specs/src/components/schemas/FailureClass.json",
            "https://xynolog.org/protocol/FileEntry.json" to "specs/src/components/schemas/FileEntry.json",
            "https://xynolog.org/protocol/FragmentSelector.json" to "specs/src/components/schemas/FragmentSelector.json",
            "https://xynolog.org/protocol/FrameAddEntityTypeCommand.json" to "specs/src/components/schemas/FrameAddEntityTypeCommand.json",
            "https://xynolog.org/protocol/FrameAddOk.json" to "specs/src/components/schemas/FrameAddOk.json",
            "https://xynolog.org/protocol/FrameAddOkResponse.json" to "specs/src/components/schemas/FrameAddOkResponse.json",
            "https://xynolog.org/protocol/FrameAddTagSchemaCommand.json" to "specs/src/components/schemas/FrameAddTagSchemaCommand.json",
            "https://xynolog.org/protocol/GatherAnnotationComplete.json" to "specs/src/components/schemas/GatherAnnotationComplete.json",
            "https://xynolog.org/protocol/GatherAnnotationOptions.json" to "specs/src/components/schemas/GatherAnnotationOptions.json",
            "https://xynolog.org/protocol/GatherAnnotationRequest.json" to "specs/src/components/schemas/GatherAnnotationRequest.json",
            "https://xynolog.org/protocol/GatherFailed.json" to "specs/src/components/schemas/GatherFailed.json",
            "https://xynolog.org/protocol/GatherReferencedByRequest.json" to "specs/src/components/schemas/GatherReferencedByRequest.json",
            "https://xynolog.org/protocol/GatherReferencedByResult.json" to "specs/src/components/schemas/GatherReferencedByResult.json",
            "https://xynolog.org/protocol/GatherResourceComplete.json" to "specs/src/components/schemas/GatherResourceComplete.json",
            "https://xynolog.org/protocol/GatherResourceFailed.json" to "specs/src/components/schemas/GatherResourceFailed.json",
            "https://xynolog.org/protocol/GatherResourceRequest.json" to "specs/src/components/schemas/GatherResourceRequest.json",
            "https://xynolog.org/protocol/GatherResourceRequestOptions.json" to "specs/src/components/schemas/GatherResourceRequestOptions.json",
            "https://xynolog.org/protocol/GatherSummaryRequest.json" to "specs/src/components/schemas/GatherSummaryRequest.json",
            "https://xynolog.org/protocol/GatheredContext.json" to "specs/src/components/schemas/GatheredContext.json",
            "https://xynolog.org/protocol/GenerationJobParams.json" to "specs/src/components/schemas/GenerationJobParams.json",
            "https://xynolog.org/protocol/GenerationJobRequest.json" to "specs/src/components/schemas/GenerationJobRequest.json",
            "https://xynolog.org/protocol/GetAnnotationHistoryResponse.json" to "specs/src/components/schemas/GetAnnotationHistoryResponse.json",
            "https://xynolog.org/protocol/GetAnnotationResponse.json" to "specs/src/components/schemas/GetAnnotationResponse.json",
            "https://xynolog.org/protocol/GetAnnotationsResponse.json" to "specs/src/components/schemas/GetAnnotationsResponse.json",
            "https://xynolog.org/protocol/GetEntityTypesResponse.json" to "specs/src/components/schemas/GetEntityTypesResponse.json",
            "https://xynolog.org/protocol/GetEventsResponse.json" to "specs/src/components/schemas/GetEventsResponse.json",
            "https://xynolog.org/protocol/GetReferencedByResponse.json" to "specs/src/components/schemas/GetReferencedByResponse.json",
            "https://xynolog.org/protocol/GetResourceByTokenResponse.json" to "specs/src/components/schemas/GetResourceByTokenResponse.json",
            "https://xynolog.org/protocol/GetResourceResponse.json" to "specs/src/components/schemas/GetResourceResponse.json",
            "https://xynolog.org/protocol/GetTagSchemasResponse.json" to "specs/src/components/schemas/GetTagSchemasResponse.json",
            "https://xynolog.org/protocol/GivenTextKind.json" to "specs/src/components/schemas/GivenTextKind.json",
            "https://xynolog.org/protocol/GivenTextUpload.json" to "specs/src/components/schemas/GivenTextUpload.json",
            "https://xynolog.org/protocol/GraphAnnotationNode.json" to "specs/src/components/schemas/GraphAnnotationNode.json",
            "https://xynolog.org/protocol/GraphCiter.json" to "specs/src/components/schemas/GraphCiter.json",
            "https://xynolog.org/protocol/GraphConnection.json" to "specs/src/components/schemas/GraphConnection.json",
            "https://xynolog.org/protocol/GraphResourceNode.json" to "specs/src/components/schemas/GraphResourceNode.json",
            "https://xynolog.org/protocol/HealthResponse.json" to "specs/src/components/schemas/HealthResponse.json",
            "https://xynolog.org/protocol/HighlightingJobParams.json" to "specs/src/components/schemas/HighlightingJobParams.json",
            "https://xynolog.org/protocol/HttpEndpoint.json" to "specs/src/components/schemas/HttpEndpoint.json",
            "https://xynolog.org/protocol/IncomingReference.json" to "specs/src/components/schemas/IncomingReference.json",
            "https://xynolog.org/protocol/InferenceLimits.json" to "specs/src/components/schemas/InferenceLimits.json",
            "https://xynolog.org/protocol/InferenceLimitsRequest.json" to "specs/src/components/schemas/InferenceLimitsRequest.json",
            "https://xynolog.org/protocol/InferenceLimitsResult.json" to "specs/src/components/schemas/InferenceLimitsResult.json",
            "https://xynolog.org/protocol/InferenceProvider.json" to "specs/src/components/schemas/InferenceProvider.json",
            "https://xynolog.org/protocol/Instrument.json" to "specs/src/components/schemas/Instrument.json",
            "https://xynolog.org/protocol/Job.json" to "specs/src/components/schemas/Job.json",
            "https://xynolog.org/protocol/JobAnnouncement.json" to "specs/src/components/schemas/JobAnnouncement.json",
            "https://xynolog.org/protocol/JobAppendCommand.json" to "specs/src/components/schemas/JobAppendCommand.json",
            "https://xynolog.org/protocol/JobAppendEvent.json" to "specs/src/components/schemas/JobAppendEvent.json",
            "https://xynolog.org/protocol/JobAppendOk.json" to "specs/src/components/schemas/JobAppendOk.json",
            "https://xynolog.org/protocol/JobAppendOkResponse.json" to "specs/src/components/schemas/JobAppendOkResponse.json",
            "https://xynolog.org/protocol/JobAskCommand.json" to "specs/src/components/schemas/JobAskCommand.json",
            "https://xynolog.org/protocol/JobAssignedPayload.json" to "specs/src/components/schemas/JobAssignedPayload.json",
            "https://xynolog.org/protocol/JobAttempt.json" to "specs/src/components/schemas/JobAttempt.json",
            "https://xynolog.org/protocol/JobCancelAcceptedPayload.json" to "specs/src/components/schemas/JobCancelAcceptedPayload.json",
            "https://xynolog.org/protocol/JobCancelRequest.json" to "specs/src/components/schemas/JobCancelRequest.json",
            "https://xynolog.org/protocol/JobCancelResult.json" to "specs/src/components/schemas/JobCancelResult.json",
            "https://xynolog.org/protocol/JobCancelled.json" to "specs/src/components/schemas/JobCancelled.json",
            "https://xynolog.org/protocol/JobCancelledPayload.json" to "specs/src/components/schemas/JobCancelledPayload.json",
            "https://xynolog.org/protocol/JobCheckpointCommand.json" to "specs/src/components/schemas/JobCheckpointCommand.json",
            "https://xynolog.org/protocol/JobClaimCommand.json" to "specs/src/components/schemas/JobClaimCommand.json",
            "https://xynolog.org/protocol/JobClaimReply.json" to "specs/src/components/schemas/JobClaimReply.json",
            "https://xynolog.org/protocol/JobClaimedResult.json" to "specs/src/components/schemas/JobClaimedResult.json",
            "https://xynolog.org/protocol/JobComplete.json" to "specs/src/components/schemas/JobComplete.json",
            "https://xynolog.org/protocol/JobCompletedPayload.json" to "specs/src/components/schemas/JobCompletedPayload.json",
            "https://xynolog.org/protocol/JobCreateCommand.json" to "specs/src/components/schemas/JobCreateCommand.json",
            "https://xynolog.org/protocol/JobCreatedResult.json" to "specs/src/components/schemas/JobCreatedResult.json",
            "https://xynolog.org/protocol/JobDeclined.json" to "specs/src/components/schemas/JobDeclined.json",
            "https://xynolog.org/protocol/JobDescription.json" to "specs/src/components/schemas/JobDescription.json",
            "https://xynolog.org/protocol/JobError.json" to "specs/src/components/schemas/JobError.json",
            "https://xynolog.org/protocol/JobFailed.json" to "specs/src/components/schemas/JobFailed.json",
            "https://xynolog.org/protocol/JobFailedPayload.json" to "specs/src/components/schemas/JobFailedPayload.json",
            "https://xynolog.org/protocol/JobFilter.json" to "specs/src/components/schemas/JobFilter.json",
            "https://xynolog.org/protocol/JobHeld.json" to "specs/src/components/schemas/JobHeld.json",
            "https://xynolog.org/protocol/JobId.json" to "specs/src/components/schemas/JobId.json",
            "https://xynolog.org/protocol/JobLastAttempt.json" to "specs/src/components/schemas/JobLastAttempt.json",
            "https://xynolog.org/protocol/JobListRequest.json" to "specs/src/components/schemas/JobListRequest.json",
            "https://xynolog.org/protocol/JobListResponse.json" to "specs/src/components/schemas/JobListResponse.json",
            "https://xynolog.org/protocol/JobListResult.json" to "specs/src/components/schemas/JobListResult.json",
            "https://xynolog.org/protocol/JobMade.json" to "specs/src/components/schemas/JobMade.json",
            "https://xynolog.org/protocol/JobMetadata.json" to "specs/src/components/schemas/JobMetadata.json",
            "https://xynolog.org/protocol/JobParams.json" to "specs/src/components/schemas/JobParams.json",
            "https://xynolog.org/protocol/JobPending.json" to "specs/src/components/schemas/JobPending.json",
            "https://xynolog.org/protocol/JobPosition.json" to "specs/src/components/schemas/JobPosition.json",
            "https://xynolog.org/protocol/JobProgress.json" to "specs/src/components/schemas/JobProgress.json",
            "https://xynolog.org/protocol/JobProgressAnalyzing.json" to "specs/src/components/schemas/JobProgressAnalyzing.json",
            "https://xynolog.org/protocol/JobProgressAnalyzingTags.json" to "specs/src/components/schemas/JobProgressAnalyzingTags.json",
            "https://xynolog.org/protocol/JobProgressCompleteCreated.json" to "specs/src/components/schemas/JobProgressCompleteCreated.json",
            "https://xynolog.org/protocol/JobProgressCompleteGenerated.json" to "specs/src/components/schemas/JobProgressCompleteGenerated.json",
            "https://xynolog.org/protocol/JobProgressCreatingAnnotations.json" to "specs/src/components/schemas/JobProgressCreatingAnnotations.json",
            "https://xynolog.org/protocol/JobProgressCreatingResource.json" to "specs/src/components/schemas/JobProgressCreatingResource.json",
            "https://xynolog.org/protocol/JobProgressCreatingTagAnnotations.json" to "specs/src/components/schemas/JobProgressCreatingTagAnnotations.json",
            "https://xynolog.org/protocol/JobProgressDetectingEntities.json" to "specs/src/components/schemas/JobProgressDetectingEntities.json",
            "https://xynolog.org/protocol/JobProgressGeneratingResource.json" to "specs/src/components/schemas/JobProgressGeneratingResource.json",
            "https://xynolog.org/protocol/JobProgressLoading.json" to "specs/src/components/schemas/JobProgressLoading.json",
            "https://xynolog.org/protocol/JobProgressMessage.json" to "specs/src/components/schemas/JobProgressMessage.json",
            "https://xynolog.org/protocol/JobRecord.json" to "specs/src/components/schemas/JobRecord.json",
            "https://xynolog.org/protocol/JobRegisterWorkersCommand.json" to "specs/src/components/schemas/JobRegisterWorkersCommand.json",
            "https://xynolog.org/protocol/JobRegisterWorkersResult.json" to "specs/src/components/schemas/JobRegisterWorkersResult.json",
            "https://xynolog.org/protocol/JobReleasedPayload.json" to "specs/src/components/schemas/JobReleasedPayload.json",
            "https://xynolog.org/protocol/JobReply.json" to "specs/src/components/schemas/JobReply.json",
            "https://xynolog.org/protocol/JobReportProgressCommand.json" to "specs/src/components/schemas/JobReportProgressCommand.json",
            "https://xynolog.org/protocol/JobResult.json" to "specs/src/components/schemas/JobResult.json",
            "https://xynolog.org/protocol/JobRule.json" to "specs/src/components/schemas/JobRule.json",
            "https://xynolog.org/protocol/JobRunning.json" to "specs/src/components/schemas/JobRunning.json",
            "https://xynolog.org/protocol/JobSettleCommand.json" to "specs/src/components/schemas/JobSettleCommand.json",
            "https://xynolog.org/protocol/JobSettleResult.json" to "specs/src/components/schemas/JobSettleResult.json",
            "https://xynolog.org/protocol/JobStatusRequest.json" to "specs/src/components/schemas/JobStatusRequest.json",
            "https://xynolog.org/protocol/JobStatusResult.json" to "specs/src/components/schemas/JobStatusResult.json",
            "https://xynolog.org/protocol/JobStopRequested.json" to "specs/src/components/schemas/JobStopRequested.json",
            "https://xynolog.org/protocol/JobStoredProgress.json" to "specs/src/components/schemas/JobStoredProgress.json",
            "https://xynolog.org/protocol/JobTakeCommand.json" to "specs/src/components/schemas/JobTakeCommand.json",
            "https://xynolog.org/protocol/JobTakeReply.json" to "specs/src/components/schemas/JobTakeReply.json",
            "https://xynolog.org/protocol/JobTakeResult.json" to "specs/src/components/schemas/JobTakeResult.json",
            "https://xynolog.org/protocol/JobType.json" to "specs/src/components/schemas/JobType.json",
            "https://xynolog.org/protocol/JobWorker.json" to "specs/src/components/schemas/JobWorker.json",
            "https://xynolog.org/protocol/JobWorkerId.json" to "specs/src/components/schemas/JobWorkerId.json",
            "https://xynolog.org/protocol/JobWorkersOfAccount.json" to "specs/src/components/schemas/JobWorkersOfAccount.json",
            "https://xynolog.org/protocol/JobWorkersRecord.json" to "specs/src/components/schemas/JobWorkersRecord.json",
            "https://xynolog.org/protocol/JobWorkersRequest.json" to "specs/src/components/schemas/JobWorkersRequest.json",
            "https://xynolog.org/protocol/JobWorkersResult.json" to "specs/src/components/schemas/JobWorkersResult.json",
            "https://xynolog.org/protocol/JobYield.json" to "specs/src/components/schemas/JobYield.json",
            "https://xynolog.org/protocol/KbDescription.json" to "specs/src/components/schemas/KbDescription.json",
            "https://xynolog.org/protocol/KbDid.json" to "specs/src/components/schemas/KbDid.json",
            "https://xynolog.org/protocol/KbEndpoint.json" to "specs/src/components/schemas/KbEndpoint.json",
            "https://xynolog.org/protocol/KbIdentity.json" to "specs/src/components/schemas/KbIdentity.json",
            "https://xynolog.org/protocol/KbRead.json" to "specs/src/components/schemas/KbRead.json",
            "https://xynolog.org/protocol/KbTarget.json" to "specs/src/components/schemas/KbTarget.json",
            "https://xynolog.org/protocol/KnowledgeBase.json" to "specs/src/components/schemas/KnowledgeBase.json",
            "https://xynolog.org/protocol/KnowledgeGraph.json" to "specs/src/components/schemas/KnowledgeGraph.json",
            "https://xynolog.org/protocol/KnowledgeGraphViews.json" to "specs/src/components/schemas/KnowledgeGraphViews.json",
            "https://xynolog.org/protocol/LimitRefusal.json" to "specs/src/components/schemas/LimitRefusal.json",
            "https://xynolog.org/protocol/LinkingJobParams.json" to "specs/src/components/schemas/LinkingJobParams.json",
            "https://xynolog.org/protocol/ListConversationsResponse.json" to "specs/src/components/schemas/ListConversationsResponse.json",
            "https://xynolog.org/protocol/ListResourcesResponse.json" to "specs/src/components/schemas/ListResourcesResponse.json",
            "https://xynolog.org/protocol/LocalEndpoint.json" to "specs/src/components/schemas/LocalEndpoint.json",
            "https://xynolog.org/protocol/LogFormat.json" to "specs/src/components/schemas/LogFormat.json",
            "https://xynolog.org/protocol/LogLevel.json" to "specs/src/components/schemas/LogLevel.json",
            "https://xynolog.org/protocol/MadeAs.json" to "specs/src/components/schemas/MadeAs.json",
            "https://xynolog.org/protocol/MarkArchiveCommand.json" to "specs/src/components/schemas/MarkArchiveCommand.json",
            "https://xynolog.org/protocol/MarkCommitCommand.json" to "specs/src/components/schemas/MarkCommitCommand.json",
            "https://xynolog.org/protocol/MarkCommitOk.json" to "specs/src/components/schemas/MarkCommitOk.json",
            "https://xynolog.org/protocol/MarkCreateOk.json" to "specs/src/components/schemas/MarkCreateOk.json",
            "https://xynolog.org/protocol/MarkCreateOkResponse.json" to "specs/src/components/schemas/MarkCreateOkResponse.json",
            "https://xynolog.org/protocol/MarkCreateRequest.json" to "specs/src/components/schemas/MarkCreateRequest.json",
            "https://xynolog.org/protocol/MarkDeleteCommand.json" to "specs/src/components/schemas/MarkDeleteCommand.json",
            "https://xynolog.org/protocol/MarkDeleteOk.json" to "specs/src/components/schemas/MarkDeleteOk.json",
            "https://xynolog.org/protocol/MarkJobDescription.json" to "specs/src/components/schemas/MarkJobDescription.json",
            "https://xynolog.org/protocol/MarkJobDone.json" to "specs/src/components/schemas/MarkJobDone.json",
            "https://xynolog.org/protocol/MarkJobFilter.json" to "specs/src/components/schemas/MarkJobFilter.json",
            "https://xynolog.org/protocol/MarkJobParams.json" to "specs/src/components/schemas/MarkJobParams.json",
            "https://xynolog.org/protocol/MarkJobResult.json" to "specs/src/components/schemas/MarkJobResult.json",
            "https://xynolog.org/protocol/MarkNameConversationCommand.json" to "specs/src/components/schemas/MarkNameConversationCommand.json",
            "https://xynolog.org/protocol/MarkRequestedEvent.json" to "specs/src/components/schemas/MarkRequestedEvent.json",
            "https://xynolog.org/protocol/MarkSubmitEvent.json" to "specs/src/components/schemas/MarkSubmitEvent.json",
            "https://xynolog.org/protocol/MarkUnarchiveCommand.json" to "specs/src/components/schemas/MarkUnarchiveCommand.json",
            "https://xynolog.org/protocol/MarkUpdateBodyCommand.json" to "specs/src/components/schemas/MarkUpdateBodyCommand.json",
            "https://xynolog.org/protocol/MarkUpdateEntityTypesCommand.json" to "specs/src/components/schemas/MarkUpdateEntityTypesCommand.json",
            "https://xynolog.org/protocol/MatchResourcesRequest.json" to "specs/src/components/schemas/MatchResourcesRequest.json",
            "https://xynolog.org/protocol/MatchResourcesResponse.json" to "specs/src/components/schemas/MatchResourcesResponse.json",
            "https://xynolog.org/protocol/MatchResourcesResult.json" to "specs/src/components/schemas/MatchResourcesResult.json",
            "https://xynolog.org/protocol/MatchSearchFailed.json" to "specs/src/components/schemas/MatchSearchFailed.json",
            "https://xynolog.org/protocol/MatchSearchRequest.json" to "specs/src/components/schemas/MatchSearchRequest.json",
            "https://xynolog.org/protocol/MatchSearchResult.json" to "specs/src/components/schemas/MatchSearchResult.json",
            "https://xynolog.org/protocol/MediaTokenRequest.json" to "specs/src/components/schemas/MediaTokenRequest.json",
            "https://xynolog.org/protocol/MediaTokenResponse.json" to "specs/src/components/schemas/MediaTokenResponse.json",
            "https://xynolog.org/protocol/MessageUpload.json" to "specs/src/components/schemas/MessageUpload.json",
            "https://xynolog.org/protocol/Motivation.json" to "specs/src/components/schemas/Motivation.json",
            "https://xynolog.org/protocol/NewKnowledgeBase.json" to "specs/src/components/schemas/NewKnowledgeBase.json",
            "https://xynolog.org/protocol/OcrConfidence.json" to "specs/src/components/schemas/OcrConfidence.json",
            "https://xynolog.org/protocol/OneOrMoreAgents.json" to "specs/src/components/schemas/OneOrMoreAgents.json",
            "https://xynolog.org/protocol/OneOrMoreStrings.json" to "specs/src/components/schemas/OneOrMoreStrings.json",
            "https://xynolog.org/protocol/OneOrMoreUris.json" to "specs/src/components/schemas/OneOrMoreUris.json",
            "https://xynolog.org/protocol/OriginLearned.json" to "specs/src/components/schemas/OriginLearned.json",
            "https://xynolog.org/protocol/PageAnchoredText.json" to "specs/src/components/schemas/PageAnchoredText.json",
            "https://xynolog.org/protocol/PageAnchoredTextDeclined.json" to "specs/src/components/schemas/PageAnchoredTextDeclined.json",
            "https://xynolog.org/protocol/PageAnchoredTextExtracted.json" to "specs/src/components/schemas/PageAnchoredTextExtracted.json",
            "https://xynolog.org/protocol/PdfClass.json" to "specs/src/components/schemas/PdfClass.json",
            "https://xynolog.org/protocol/PdfTextItem.json" to "specs/src/components/schemas/PdfTextItem.json",
            "https://xynolog.org/protocol/PersistedEventId.json" to "specs/src/components/schemas/PersistedEventId.json",
            "https://xynolog.org/protocol/PrincipalDid.json" to "specs/src/components/schemas/PrincipalDid.json",
            "https://xynolog.org/protocol/PrincipalProfileCommand.json" to "specs/src/components/schemas/PrincipalProfileCommand.json",
            "https://xynolog.org/protocol/PrincipalProfiledPayload.json" to "specs/src/components/schemas/PrincipalProfiledPayload.json",
            "https://xynolog.org/protocol/Profile.json" to "specs/src/components/schemas/Profile.json",
            "https://xynolog.org/protocol/ProfilesProjection.json" to "specs/src/components/schemas/ProfilesProjection.json",
            "https://xynolog.org/protocol/ProtectedResourceMetadata.json" to "specs/src/components/schemas/ProtectedResourceMetadata.json",
            "https://xynolog.org/protocol/ReleasedJobAppend.json" to "specs/src/components/schemas/ReleasedJobAppend.json",
            "https://xynolog.org/protocol/ReleasedJobSettleCommand.json" to "specs/src/components/schemas/ReleasedJobSettleCommand.json",
            "https://xynolog.org/protocol/ReplyEventId.json" to "specs/src/components/schemas/ReplyEventId.json",
            "https://xynolog.org/protocol/Representation.json" to "specs/src/components/schemas/Representation.json",
            "https://xynolog.org/protocol/RepresentationAddedPayload.json" to "specs/src/components/schemas/RepresentationAddedPayload.json",
            "https://xynolog.org/protocol/RepresentationFields.json" to "specs/src/components/schemas/RepresentationFields.json",
            "https://xynolog.org/protocol/RepresentationNotAcceptable.json" to "specs/src/components/schemas/RepresentationNotAcceptable.json",
            "https://xynolog.org/protocol/RepresentationNotFound.json" to "specs/src/components/schemas/RepresentationNotFound.json",
            "https://xynolog.org/protocol/RepresentationRemovedPayload.json" to "specs/src/components/schemas/RepresentationRemovedPayload.json",
            "https://xynolog.org/protocol/RepresentationUpload.json" to "specs/src/components/schemas/RepresentationUpload.json",
            "https://xynolog.org/protocol/ResourceAnnotations.json" to "specs/src/components/schemas/ResourceAnnotations.json",
            "https://xynolog.org/protocol/ResourceArchivedPayload.json" to "specs/src/components/schemas/ResourceArchivedPayload.json",
            "https://xynolog.org/protocol/ResourceAtChecksum.json" to "specs/src/components/schemas/ResourceAtChecksum.json",
            "https://xynolog.org/protocol/ResourceClonedPayload.json" to "specs/src/components/schemas/ResourceClonedPayload.json",
            "https://xynolog.org/protocol/ResourceCreatedPayload.json" to "specs/src/components/schemas/ResourceCreatedPayload.json",
            "https://xynolog.org/protocol/ResourceDescriptor.json" to "specs/src/components/schemas/ResourceDescriptor.json",
            "https://xynolog.org/protocol/ResourceErrorEvent.json" to "specs/src/components/schemas/ResourceErrorEvent.json",
            "https://xynolog.org/protocol/ResourceId.json" to "specs/src/components/schemas/ResourceId.json",
            "https://xynolog.org/protocol/ResourceMade.json" to "specs/src/components/schemas/ResourceMade.json",
            "https://xynolog.org/protocol/ResourceMovedPayload.json" to "specs/src/components/schemas/ResourceMovedPayload.json",
            "https://xynolog.org/protocol/ResourceOrigin.json" to "specs/src/components/schemas/ResourceOrigin.json",
            "https://xynolog.org/protocol/ResourceUnarchivedPayload.json" to "specs/src/components/schemas/ResourceUnarchivedPayload.json",
            "https://xynolog.org/protocol/ResourceUpdatedPayload.json" to "specs/src/components/schemas/ResourceUpdatedPayload.json",
            "https://xynolog.org/protocol/ResourceUpload.json" to "specs/src/components/schemas/ResourceUpload.json",
            "https://xynolog.org/protocol/ResourceView.json" to "specs/src/components/schemas/ResourceView.json",
            "https://xynolog.org/protocol/RunEnd.json" to "specs/src/components/schemas/RunEnd.json",
            "https://xynolog.org/protocol/RunEndedPayload.json" to "specs/src/components/schemas/RunEndedPayload.json",
            "https://xynolog.org/protocol/RunId.json" to "specs/src/components/schemas/RunId.json",
            "https://xynolog.org/protocol/RunStartedPayload.json" to "specs/src/components/schemas/RunStartedPayload.json",
            "https://xynolog.org/protocol/ScoredResource.json" to "specs/src/components/schemas/ScoredResource.json",
            "https://xynolog.org/protocol/Selector.json" to "specs/src/components/schemas/Selector.json",
            "https://xynolog.org/protocol/SemanticMatch.json" to "specs/src/components/schemas/SemanticMatch.json",
            "https://xynolog.org/protocol/ServiceAddress.json" to "specs/src/components/schemas/ServiceAddress.json",
            "https://xynolog.org/protocol/ServiceIdentity.json" to "specs/src/components/schemas/ServiceIdentity.json",
            "https://xynolog.org/protocol/SessionJoinedEvent.json" to "specs/src/components/schemas/SessionJoinedEvent.json",
            "https://xynolog.org/protocol/SessionLeftEvent.json" to "specs/src/components/schemas/SessionLeftEvent.json",
            "https://xynolog.org/protocol/SettingsHoverDelayChangedEvent.json" to "specs/src/components/schemas/SettingsHoverDelayChangedEvent.json",
            "https://xynolog.org/protocol/SettingsLocaleChangedEvent.json" to "specs/src/components/schemas/SettingsLocaleChangedEvent.json",
            "https://xynolog.org/protocol/SettingsThemeChangedEvent.json" to "specs/src/components/schemas/SettingsThemeChangedEvent.json",
            "https://xynolog.org/protocol/SmeltSettled.json" to "specs/src/components/schemas/SmeltSettled.json",
            "https://xynolog.org/protocol/SpecificResource.json" to "specs/src/components/schemas/SpecificResource.json",
            "https://xynolog.org/protocol/StatusResponse.json" to "specs/src/components/schemas/StatusResponse.json",
            "https://xynolog.org/protocol/StorageUriEntry.json" to "specs/src/components/schemas/StorageUriEntry.json",
            "https://xynolog.org/protocol/StoredEventResponse.json" to "specs/src/components/schemas/StoredEventResponse.json",
            "https://xynolog.org/protocol/SupportedMediaType.json" to "specs/src/components/schemas/SupportedMediaType.json",
            "https://xynolog.org/protocol/SvgSelector.json" to "specs/src/components/schemas/SvgSelector.json",
            "https://xynolog.org/protocol/TagCategory.json" to "specs/src/components/schemas/TagCategory.json",
            "https://xynolog.org/protocol/TagSchema.json" to "specs/src/components/schemas/TagSchema.json",
            "https://xynolog.org/protocol/TagSchemaAddedPayload.json" to "specs/src/components/schemas/TagSchemaAddedPayload.json",
            "https://xynolog.org/protocol/TagSchemasProjection.json" to "specs/src/components/schemas/TagSchemasProjection.json",
            "https://xynolog.org/protocol/TaggingJobParams.json" to "specs/src/components/schemas/TaggingJobParams.json",
            "https://xynolog.org/protocol/TextPositionSelector.json" to "specs/src/components/schemas/TextPositionSelector.json",
            "https://xynolog.org/protocol/TextQuoteSelector.json" to "specs/src/components/schemas/TextQuoteSelector.json",
            "https://xynolog.org/protocol/TextualBody.json" to "specs/src/components/schemas/TextualBody.json",
            "https://xynolog.org/protocol/ToolArgument.json" to "specs/src/components/schemas/ToolArgument.json",
            "https://xynolog.org/protocol/ToolArguments.json" to "specs/src/components/schemas/ToolArguments.json",
            "https://xynolog.org/protocol/ToolCall.json" to "specs/src/components/schemas/ToolCall.json",
            "https://xynolog.org/protocol/ToolCallMade.json" to "specs/src/components/schemas/ToolCallMade.json",
            "https://xynolog.org/protocol/ToolCallOutcome.json" to "specs/src/components/schemas/ToolCallOutcome.json",
            "https://xynolog.org/protocol/ToolCallResult.json" to "specs/src/components/schemas/ToolCallResult.json",
            "https://xynolog.org/protocol/ToolCallsMade.json" to "specs/src/components/schemas/ToolCallsMade.json",
            "https://xynolog.org/protocol/ToolReturnedPayload.json" to "specs/src/components/schemas/ToolReturnedPayload.json",
            "https://xynolog.org/protocol/ToolsCalledPayload.json" to "specs/src/components/schemas/ToolsCalledPayload.json",
            "https://xynolog.org/protocol/TurnAddedPayload.json" to "specs/src/components/schemas/TurnAddedPayload.json",
            "https://xynolog.org/protocol/TurnId.json" to "specs/src/components/schemas/TurnId.json",
            "https://xynolog.org/protocol/UnitCursor.json" to "specs/src/components/schemas/UnitCursor.json",
            "https://xynolog.org/protocol/UpdateAnnotationBodyRequest.json" to "specs/src/components/schemas/UpdateAnnotationBodyRequest.json",
            "https://xynolog.org/protocol/UserId.json" to "specs/src/components/schemas/UserId.json",
            "https://xynolog.org/protocol/UserResponse.json" to "specs/src/components/schemas/UserResponse.json",
            "https://xynolog.org/protocol/WeaveApplied.json" to "specs/src/components/schemas/WeaveApplied.json",
            "https://xynolog.org/protocol/WeaveRebuildCommand.json" to "specs/src/components/schemas/WeaveRebuildCommand.json",
            "https://xynolog.org/protocol/YieldAddTurnCommand.json" to "specs/src/components/schemas/YieldAddTurnCommand.json",
            "https://xynolog.org/protocol/YieldCloneCreateCommand.json" to "specs/src/components/schemas/YieldCloneCreateCommand.json",
            "https://xynolog.org/protocol/YieldCloneCreated.json" to "specs/src/components/schemas/YieldCloneCreated.json",
            "https://xynolog.org/protocol/YieldClonePersistCommand.json" to "specs/src/components/schemas/YieldClonePersistCommand.json",
            "https://xynolog.org/protocol/YieldClonePersistOk.json" to "specs/src/components/schemas/YieldClonePersistOk.json",
            "https://xynolog.org/protocol/YieldCloneResourceRequest.json" to "specs/src/components/schemas/YieldCloneResourceRequest.json",
            "https://xynolog.org/protocol/YieldCloneTokenRequest.json" to "specs/src/components/schemas/YieldCloneTokenRequest.json",
            "https://xynolog.org/protocol/YieldCreateCommand.json" to "specs/src/components/schemas/YieldCreateCommand.json",
            "https://xynolog.org/protocol/YieldCreateOk.json" to "specs/src/components/schemas/YieldCreateOk.json",
            "https://xynolog.org/protocol/YieldJobDescription.json" to "specs/src/components/schemas/YieldJobDescription.json",
            "https://xynolog.org/protocol/YieldJobDone.json" to "specs/src/components/schemas/YieldJobDone.json",
            "https://xynolog.org/protocol/YieldJobFilter.json" to "specs/src/components/schemas/YieldJobFilter.json",
            "https://xynolog.org/protocol/YieldJobParams.json" to "specs/src/components/schemas/YieldJobParams.json",
            "https://xynolog.org/protocol/YieldJobRequest.json" to "specs/src/components/schemas/YieldJobRequest.json",
            "https://xynolog.org/protocol/YieldJobResult.json" to "specs/src/components/schemas/YieldJobResult.json",
            "https://xynolog.org/protocol/YieldUpdateCommand.json" to "specs/src/components/schemas/YieldUpdateCommand.json",
            "https://xynolog.org/protocol/YieldUpdateOk.json" to "specs/src/components/schemas/YieldUpdateOk.json",
            "https://xynolog.org/protocol/YieldedResource.json" to "specs/src/components/schemas/YieldedResource.json",
            "https://xynolog.org/protocol/ConformanceBusFetch.json" to "specs/src/conformance/ConformanceBusFetch.json",
            "https://xynolog.org/protocol/ConformanceCase.json" to "specs/src/conformance/ConformanceCase.json",
            "https://xynolog.org/protocol/ConformanceDriverLine.json" to "specs/src/conformance/ConformanceDriverLine.json",
            "https://xynolog.org/protocol/ConformanceFailure.json" to "specs/src/conformance/ConformanceFailure.json",
            "https://xynolog.org/protocol/ConformanceHeldJob.json" to "specs/src/conformance/ConformanceHeldJob.json",
            "https://xynolog.org/protocol/ConformanceHttpFetch.json" to "specs/src/conformance/ConformanceHttpFetch.json",
            "https://xynolog.org/protocol/ConformanceImplementations.json" to "specs/src/conformance/ConformanceImplementations.json",
            "https://xynolog.org/protocol/ConformanceStep.json" to "specs/src/conformance/ConformanceStep.json",
            "https://xynolog.org/protocol/AboutParams.json" to "specs/src/control/AboutParams.json",
            "https://xynolog.org/protocol/AboutResult.json" to "specs/src/control/AboutResult.json",
            "https://xynolog.org/protocol/ApiVersion.json" to "specs/src/control/ApiVersion.json",
            "https://xynolog.org/protocol/AuthLoginParams.json" to "specs/src/control/AuthLoginParams.json",
            "https://xynolog.org/protocol/AuthLoginResult.json" to "specs/src/control/AuthLoginResult.json",
            "https://xynolog.org/protocol/AuthLogoutParams.json" to "specs/src/control/AuthLogoutParams.json",
            "https://xynolog.org/protocol/AuthLogoutResult.json" to "specs/src/control/AuthLogoutResult.json",
            "https://xynolog.org/protocol/Cancelled.json" to "specs/src/control/Cancelled.json",
            "https://xynolog.org/protocol/CodespaceRoot.json" to "specs/src/control/CodespaceRoot.json",
            "https://xynolog.org/protocol/ControlCli.json" to "specs/src/control/ControlCli.json",
            "https://xynolog.org/protocol/ControlLeanSequenceCases.json" to "specs/src/control/ControlLeanSequenceCases.json",
            "https://xynolog.org/protocol/ControlMethods.json" to "specs/src/control/ControlMethods.json",
            "https://xynolog.org/protocol/ControlRequestCases.json" to "specs/src/control/ControlRequestCases.json",
            "https://xynolog.org/protocol/ControlRpcCodes.json" to "specs/src/control/ControlRpcCodes.json",
            "https://xynolog.org/protocol/ControlSender.json" to "specs/src/control/ControlSender.json",
            "https://xynolog.org/protocol/ControlSequenceCases.json" to "specs/src/control/ControlSequenceCases.json",
            "https://xynolog.org/protocol/ControlServiceGroups.json" to "specs/src/control/ControlServiceGroups.json",
            "https://xynolog.org/protocol/DiscoveredKB.json" to "specs/src/control/DiscoveredKB.json",
            "https://xynolog.org/protocol/ErrorData.json" to "specs/src/control/ErrorData.json",
            "https://xynolog.org/protocol/FieldFault.json" to "specs/src/control/FieldFault.json",
            "https://xynolog.org/protocol/IdentityUser.json" to "specs/src/control/IdentityUser.json",
            "https://xynolog.org/protocol/IdentityUseraddParams.json" to "specs/src/control/IdentityUseraddParams.json",
            "https://xynolog.org/protocol/IdentityUseraddResult.json" to "specs/src/control/IdentityUseraddResult.json",
            "https://xynolog.org/protocol/IdentityUsersListParams.json" to "specs/src/control/IdentityUsersListParams.json",
            "https://xynolog.org/protocol/IdentityUsersListResult.json" to "specs/src/control/IdentityUsersListResult.json",
            "https://xynolog.org/protocol/IdentityWorker.json" to "specs/src/control/IdentityWorker.json",
            "https://xynolog.org/protocol/IdentityWorkersGrantParams.json" to "specs/src/control/IdentityWorkersGrantParams.json",
            "https://xynolog.org/protocol/IdentityWorkersGrantResult.json" to "specs/src/control/IdentityWorkersGrantResult.json",
            "https://xynolog.org/protocol/IdentityWorkersListParams.json" to "specs/src/control/IdentityWorkersListParams.json",
            "https://xynolog.org/protocol/IdentityWorkersListResult.json" to "specs/src/control/IdentityWorkersListResult.json",
            "https://xynolog.org/protocol/IdentityWorkersRevokeParams.json" to "specs/src/control/IdentityWorkersRevokeParams.json",
            "https://xynolog.org/protocol/KbPlacement.json" to "specs/src/control/KbPlacement.json",
            "https://xynolog.org/protocol/KnowledgeBaseStatus.json" to "specs/src/control/KnowledgeBaseStatus.json",
            "https://xynolog.org/protocol/LocalRoot.json" to "specs/src/control/LocalRoot.json",
            "https://xynolog.org/protocol/LocalTarget.json" to "specs/src/control/LocalTarget.json",
            "https://xynolog.org/protocol/LogRecord.json" to "specs/src/control/LogRecord.json",
            "https://xynolog.org/protocol/LogsFollowParams.json" to "specs/src/control/LogsFollowParams.json",
            "https://xynolog.org/protocol/LogsFollowResult.json" to "specs/src/control/LogsFollowResult.json",
            "https://xynolog.org/protocol/MachineWorker.json" to "specs/src/control/MachineWorker.json",
            "https://xynolog.org/protocol/OutputStream.json" to "specs/src/control/OutputStream.json",
            "https://xynolog.org/protocol/Progress.json" to "specs/src/control/Progress.json",
            "https://xynolog.org/protocol/RequestId.json" to "specs/src/control/RequestId.json",
            "https://xynolog.org/protocol/Root.json" to "specs/src/control/Root.json",
            "https://xynolog.org/protocol/RootsForgetParams.json" to "specs/src/control/RootsForgetParams.json",
            "https://xynolog.org/protocol/RootsForgetResult.json" to "specs/src/control/RootsForgetResult.json",
            "https://xynolog.org/protocol/RootsInitParams.json" to "specs/src/control/RootsInitParams.json",
            "https://xynolog.org/protocol/RootsInitResult.json" to "specs/src/control/RootsInitResult.json",
            "https://xynolog.org/protocol/RootsListParams.json" to "specs/src/control/RootsListParams.json",
            "https://xynolog.org/protocol/RootsListResult.json" to "specs/src/control/RootsListResult.json",
            "https://xynolog.org/protocol/RunInstance.json" to "specs/src/control/RunInstance.json",
            "https://xynolog.org/protocol/RunService.json" to "specs/src/control/RunService.json",
            "https://xynolog.org/protocol/Runtime.json" to "specs/src/control/Runtime.json",
            "https://xynolog.org/protocol/RuntimeStartParams.json" to "specs/src/control/RuntimeStartParams.json",
            "https://xynolog.org/protocol/RuntimeStartResult.json" to "specs/src/control/RuntimeStartResult.json",
            "https://xynolog.org/protocol/RuntimeState.json" to "specs/src/control/RuntimeState.json",
            "https://xynolog.org/protocol/RuntimeVerdict.json" to "specs/src/control/RuntimeVerdict.json",
            "https://xynolog.org/protocol/RuntimesStatusParams.json" to "specs/src/control/RuntimesStatusParams.json",
            "https://xynolog.org/protocol/RuntimesStatusResult.json" to "specs/src/control/RuntimesStatusResult.json",
            "https://xynolog.org/protocol/ServiceContainer.json" to "specs/src/control/ServiceContainer.json",
            "https://xynolog.org/protocol/ServiceGroup.json" to "specs/src/control/ServiceGroup.json",
            "https://xynolog.org/protocol/ServiceHostParams.json" to "specs/src/control/ServiceHostParams.json",
            "https://xynolog.org/protocol/ServiceHostResult.json" to "specs/src/control/ServiceHostResult.json",
            "https://xynolog.org/protocol/ServiceOutput.json" to "specs/src/control/ServiceOutput.json",
            "https://xynolog.org/protocol/ServiceRole.json" to "specs/src/control/ServiceRole.json",
            "https://xynolog.org/protocol/ServiceRunParams.json" to "specs/src/control/ServiceRunParams.json",
            "https://xynolog.org/protocol/ServiceRunResult.json" to "specs/src/control/ServiceRunResult.json",
            "https://xynolog.org/protocol/ServiceSignalParams.json" to "specs/src/control/ServiceSignalParams.json",
            "https://xynolog.org/protocol/ServiceSignalResult.json" to "specs/src/control/ServiceSignalResult.json",
            "https://xynolog.org/protocol/ServiceStarted.json" to "specs/src/control/ServiceStarted.json",
            "https://xynolog.org/protocol/ServiceStatus.json" to "specs/src/control/ServiceStatus.json",
            "https://xynolog.org/protocol/Session.json" to "specs/src/control/Session.json",
            "https://xynolog.org/protocol/Setting.json" to "specs/src/control/Setting.json",
            "https://xynolog.org/protocol/SettingLine.json" to "specs/src/control/SettingLine.json",
            "https://xynolog.org/protocol/SettingsGetParams.json" to "specs/src/control/SettingsGetParams.json",
            "https://xynolog.org/protocol/SettingsListParams.json" to "specs/src/control/SettingsListParams.json",
            "https://xynolog.org/protocol/SettingsListResult.json" to "specs/src/control/SettingsListResult.json",
            "https://xynolog.org/protocol/SettingsPathParams.json" to "specs/src/control/SettingsPathParams.json",
            "https://xynolog.org/protocol/SettingsPathResult.json" to "specs/src/control/SettingsPathResult.json",
            "https://xynolog.org/protocol/SettingsSetParams.json" to "specs/src/control/SettingsSetParams.json",
            "https://xynolog.org/protocol/SettingsUnsetParams.json" to "specs/src/control/SettingsUnsetParams.json",
            "https://xynolog.org/protocol/StackStartParams.json" to "specs/src/control/StackStartParams.json",
            "https://xynolog.org/protocol/StackStartResult.json" to "specs/src/control/StackStartResult.json",
            "https://xynolog.org/protocol/StackStopParams.json" to "specs/src/control/StackStopParams.json",
            "https://xynolog.org/protocol/StackStopResult.json" to "specs/src/control/StackStopResult.json",
            "https://xynolog.org/protocol/StatusSnapshotParams.json" to "specs/src/control/StatusSnapshotParams.json",
            "https://xynolog.org/protocol/StatusSnapshotResult.json" to "specs/src/control/StatusSnapshotResult.json",
            "https://xynolog.org/protocol/Target.json" to "specs/src/control/Target.json",
            "https://xynolog.org/protocol/UserAction.json" to "specs/src/control/UserAction.json",
            "https://xynolog.org/protocol/WorkerKnowledgeBase.json" to "specs/src/control/WorkerKnowledgeBase.json",
            "https://xynolog.org/protocol/WorkersAddParams.json" to "specs/src/control/WorkersAddParams.json",
            "https://xynolog.org/protocol/WorkersGiveParams.json" to "specs/src/control/WorkersGiveParams.json",
            "https://xynolog.org/protocol/WorkersListParams.json" to "specs/src/control/WorkersListParams.json",
            "https://xynolog.org/protocol/WorkersListResult.json" to "specs/src/control/WorkersListResult.json",
            "https://xynolog.org/protocol/WorkersRemoveParams.json" to "specs/src/control/WorkersRemoveParams.json",
            "https://xynolog.org/protocol/WorkersWithdrawParams.json" to "specs/src/control/WorkersWithdrawParams.json",
            "https://xynolog.org/protocol/WorkloadStatus.json" to "specs/src/control/WorkloadStatus.json",
            "https://xynolog.org/protocol/DispatcherConfig.json" to "specs/src/dispatcher/DispatcherConfig.json",
            "https://xynolog.org/protocol/DispatcherHealth.json" to "specs/src/dispatcher/DispatcherHealth.json",
            "https://xynolog.org/protocol/DispatcherMessages.json" to "specs/src/dispatcher/DispatcherMessages.json",
            "https://xynolog.org/protocol/EmbeddingConfig.json" to "specs/src/embedding/EmbeddingConfig.json",
            "https://xynolog.org/protocol/EmbeddingRequests.json" to "specs/src/embedding/EmbeddingRequests.json",
            "https://xynolog.org/protocol/OllamaEmbeddingConfig.json" to "specs/src/embedding/OllamaEmbeddingConfig.json",
            "https://xynolog.org/protocol/VoyageEmbeddingConfig.json" to "specs/src/embedding/VoyageEmbeddingConfig.json",
            "https://xynolog.org/protocol/ErrorsCodes.json" to "specs/src/errors/ErrorsCodes.json",
            "https://xynolog.org/protocol/FollowerFollowCases.json" to "specs/src/follower/FollowerFollowCases.json",
            "https://xynolog.org/protocol/FollowerFollowing.json" to "specs/src/follower/FollowerFollowing.json",
            "https://xynolog.org/protocol/GatewayConfig.json" to "specs/src/gateway/GatewayConfig.json",
            "https://xynolog.org/protocol/GatewayMediaToken.json" to "specs/src/gateway/GatewayMediaToken.json",
            "https://xynolog.org/protocol/GatewayMessages.json" to "specs/src/gateway/GatewayMessages.json",
            "https://xynolog.org/protocol/GatewayResponseHeaders.json" to "specs/src/gateway/GatewayResponseHeaders.json",
            "https://xynolog.org/protocol/GraphCodecCases.json" to "specs/src/graph/GraphCodecCases.json",
            "https://xynolog.org/protocol/GraphConfig.json" to "specs/src/graph/GraphConfig.json",
            "https://xynolog.org/protocol/GraphDatabaseCases.json" to "specs/src/graph/GraphDatabaseCases.json",
            "https://xynolog.org/protocol/GraphSchema.json" to "specs/src/graph/GraphSchema.json",
            "https://xynolog.org/protocol/GraphStoreCases.json" to "specs/src/graph/GraphStoreCases.json",
            "https://xynolog.org/protocol/JanusGraphConfig.json" to "specs/src/graph/JanusGraphConfig.json",
            "https://xynolog.org/protocol/MemoryGraphConfig.json" to "specs/src/graph/MemoryGraphConfig.json",
            "https://xynolog.org/protocol/Neo4jGraphConfig.json" to "specs/src/graph/Neo4jGraphConfig.json",
            "https://xynolog.org/protocol/Neo4jUri.json" to "specs/src/graph/Neo4jUri.json",
            "https://xynolog.org/protocol/IdentifiersKinds.json" to "specs/src/identifiers/IdentifiersKinds.json",
            "https://xynolog.org/protocol/IdentifiersLinkCases.json" to "specs/src/identifiers/IdentifiersLinkCases.json",
            "https://xynolog.org/protocol/InferenceDriverCases.json" to "specs/src/inference/InferenceDriverCases.json",
            "https://xynolog.org/protocol/InferenceProviderKeys.json" to "specs/src/inference/InferenceProviderKeys.json",
            "https://xynolog.org/protocol/JobsBudgets.json" to "specs/src/jobs/JobsBudgets.json",
            "https://xynolog.org/protocol/JobsFilterCases.json" to "specs/src/jobs/JobsFilterCases.json",
            "https://xynolog.org/protocol/JobsIdCases.json" to "specs/src/jobs/JobsIdCases.json",
            "https://xynolog.org/protocol/JobsRetryCases.json" to "specs/src/jobs/JobsRetryCases.json",
            "https://xynolog.org/protocol/JobsStorage.json" to "specs/src/jobs/JobsStorage.json",
            "https://xynolog.org/protocol/JobsTurnCases.json" to "specs/src/jobs/JobsTurnCases.json",
            "https://xynolog.org/protocol/JsonBinaryCases.json" to "specs/src/json/JsonBinaryCases.json",
            "https://xynolog.org/protocol/JsonNumberCases.json" to "specs/src/json/JsonNumberCases.json",
            "https://xynolog.org/protocol/KbIdentityCases.json" to "specs/src/kb-identity/KbIdentityCases.json",
            "https://xynolog.org/protocol/ProjectConfig.json" to "specs/src/kb-identity/ProjectConfig.json",
            "https://xynolog.org/protocol/LibrarianAnswerFormats.json" to "specs/src/librarian/LibrarianAnswerFormats.json",
            "https://xynolog.org/protocol/LibrarianConfig.json" to "specs/src/librarian/LibrarianConfig.json",
            "https://xynolog.org/protocol/LibrarianDeriveViewsCases.json" to "specs/src/librarian/LibrarianDeriveViewsCases.json",
            "https://xynolog.org/protocol/LibrarianEngineConfig.json" to "specs/src/librarian/LibrarianEngineConfig.json",
            "https://xynolog.org/protocol/LibrarianFollowed.json" to "specs/src/librarian/LibrarianFollowed.json",
            "https://xynolog.org/protocol/LibrarianHealth.json" to "specs/src/librarian/LibrarianHealth.json",
            "https://xynolog.org/protocol/LibrarianKnowledgeGraphCases.json" to "specs/src/librarian/LibrarianKnowledgeGraphCases.json",
            "https://xynolog.org/protocol/LibrarianMessages.json" to "specs/src/librarian/LibrarianMessages.json",
            "https://xynolog.org/protocol/LibrarianModelAsked.json" to "specs/src/librarian/LibrarianModelAsked.json",
            "https://xynolog.org/protocol/LibrarianPlaces.json" to "specs/src/librarian/LibrarianPlaces.json",
            "https://xynolog.org/protocol/LibrarianPromptCases.json" to "specs/src/librarian/LibrarianPromptCases.json",
            "https://xynolog.org/protocol/LibrarianReplyCases.json" to "specs/src/librarian/LibrarianReplyCases.json",
            "https://xynolog.org/protocol/LibrarianScoreCases.json" to "specs/src/librarian/LibrarianScoreCases.json",
            "https://xynolog.org/protocol/LibrarianSearchCases.json" to "specs/src/librarian/LibrarianSearchCases.json",
            "https://xynolog.org/protocol/LibrarianStoreAsked.json" to "specs/src/librarian/LibrarianStoreAsked.json",
            "https://xynolog.org/protocol/LibrarianWindowCases.json" to "specs/src/librarian/LibrarianWindowCases.json",
            "https://xynolog.org/protocol/LibrarianPromptScore.json" to "specs/src/librarian/elements/LibrarianPromptScore.json",
            "https://xynolog.org/protocol/LibrarianPromptSuggestion.json" to "specs/src/librarian/elements/LibrarianPromptSuggestion.json",
            "https://xynolog.org/protocol/LocalesRegistry.json" to "specs/src/locales/LocalesRegistry.json",
            "https://xynolog.org/protocol/LocalesTagCases.json" to "specs/src/locales/LocalesTagCases.json",
            "https://xynolog.org/protocol/McpTools.json" to "specs/src/mcp/McpTools.json",
            "https://xynolog.org/protocol/MediaTypesCases.json" to "specs/src/media-types/MediaTypesCases.json",
            "https://xynolog.org/protocol/MediaTypesRegistry.json" to "specs/src/media-types/MediaTypesRegistry.json",
            "https://xynolog.org/protocol/PrincipalsCases.json" to "specs/src/principals/PrincipalsCases.json",
            "https://xynolog.org/protocol/PrincipalsKindCases.json" to "specs/src/principals/PrincipalsKindCases.json",
            "https://xynolog.org/protocol/PrincipalsNamingCases.json" to "specs/src/principals/PrincipalsNamingCases.json",
            "https://xynolog.org/protocol/PrincipalsRoles.json" to "specs/src/principals/PrincipalsRoles.json",
            "https://xynolog.org/protocol/ResourcesReaderCases.json" to "specs/src/resources/ResourcesReaderCases.json",
            "https://xynolog.org/protocol/RetryCases.json" to "specs/src/retry/RetryCases.json",
            "https://xynolog.org/protocol/RetryRules.json" to "specs/src/retry/RetryRules.json",
            "https://xynolog.org/protocol/SdkTelemetryTelemetry.json" to "specs/src/sdk-telemetry/SdkTelemetryTelemetry.json",
            "https://xynolog.org/protocol/ServiceEnvironmentBootRefusals.json" to "specs/src/service-environment/ServiceEnvironmentBootRefusals.json",
            "https://xynolog.org/protocol/ServiceEnvironmentVariables.json" to "specs/src/service-environment/ServiceEnvironmentVariables.json",
            "https://xynolog.org/protocol/ServiceTelemetryLogLines.json" to "specs/src/service-telemetry/ServiceTelemetryLogLines.json",
            "https://xynolog.org/protocol/ServiceTelemetryMessages.json" to "specs/src/service-telemetry/ServiceTelemetryMessages.json",
            "https://xynolog.org/protocol/ServiceTelemetryTelemetry.json" to "specs/src/service-telemetry/ServiceTelemetryTelemetry.json",
            "https://xynolog.org/protocol/ClientSecretForm.json" to "specs/src/session/ClientSecretForm.json",
            "https://xynolog.org/protocol/OpenResource.json" to "specs/src/session/OpenResource.json",
            "https://xynolog.org/protocol/SessionCacheCases.json" to "specs/src/session/SessionCacheCases.json",
            "https://xynolog.org/protocol/SessionCases.json" to "specs/src/session/SessionCases.json",
            "https://xynolog.org/protocol/SessionClientAssertionCases.json" to "specs/src/session/SessionClientAssertionCases.json",
            "https://xynolog.org/protocol/SessionEndReason.json" to "specs/src/session/SessionEndReason.json",
            "https://xynolog.org/protocol/SessionGatewayUrlCases.json" to "specs/src/session/SessionGatewayUrlCases.json",
            "https://xynolog.org/protocol/SessionOauth.json" to "specs/src/session/SessionOauth.json",
            "https://xynolog.org/protocol/SessionOpenResourceCases.json" to "specs/src/session/SessionOpenResourceCases.json",
            "https://xynolog.org/protocol/SessionPersistedCases.json" to "specs/src/session/SessionPersistedCases.json",
            "https://xynolog.org/protocol/SessionRegistryCases.json" to "specs/src/session/SessionRegistryCases.json",
            "https://xynolog.org/protocol/SessionRegistryErrorsCases.json" to "specs/src/session/SessionRegistryErrorsCases.json",
            "https://xynolog.org/protocol/SessionStored.json" to "specs/src/session/SessionStored.json",
            "https://xynolog.org/protocol/StoredSession.json" to "specs/src/session/StoredSession.json",
            "https://xynolog.org/protocol/SignIn.json" to "specs/src/sign-in-store/SignIn.json",
            "https://xynolog.org/protocol/SignInStoreCases.json" to "specs/src/sign-in-store/SignInStoreCases.json",
            "https://xynolog.org/protocol/SignInStoreNames.json" to "specs/src/sign-in-store/SignInStoreNames.json",
            "https://xynolog.org/protocol/SignInStoreOwnerOnly.json" to "specs/src/sign-in-store/SignInStoreOwnerOnly.json",
            "https://xynolog.org/protocol/System.json" to "specs/src/sign-in-store/System.json",
            "https://xynolog.org/protocol/SmelterApplied.json" to "specs/src/smelter/SmelterApplied.json",
            "https://xynolog.org/protocol/SmelterChunking.json" to "specs/src/smelter/SmelterChunking.json",
            "https://xynolog.org/protocol/SmelterConfig.json" to "specs/src/smelter/SmelterConfig.json",
            "https://xynolog.org/protocol/SmelterHealth.json" to "specs/src/smelter/SmelterHealth.json",
            "https://xynolog.org/protocol/SmelterMessages.json" to "specs/src/smelter/SmelterMessages.json",
            "https://xynolog.org/protocol/SmelterReconcileCases.json" to "specs/src/smelter/SmelterReconcileCases.json",
            "https://xynolog.org/protocol/SmelterReconcileSummary.json" to "specs/src/smelter/SmelterReconcileSummary.json",
            "https://xynolog.org/protocol/HostPort.json" to "specs/src/stack/HostPort.json",
            "https://xynolog.org/protocol/Image.json" to "specs/src/stack/Image.json",
            "https://xynolog.org/protocol/Inference.json" to "specs/src/stack/Inference.json",
            "https://xynolog.org/protocol/Issuer.json" to "specs/src/stack/Issuer.json",
            "https://xynolog.org/protocol/JobEngines.json" to "specs/src/stack/JobEngines.json",
            "https://xynolog.org/protocol/KnowledgeIndex.json" to "specs/src/stack/KnowledgeIndex.json",
            "https://xynolog.org/protocol/MemoryLimit.json" to "specs/src/stack/MemoryLimit.json",
            "https://xynolog.org/protocol/Metadata.json" to "specs/src/stack/Metadata.json",
            "https://xynolog.org/protocol/Provider.json" to "specs/src/stack/Provider.json",
            "https://xynolog.org/protocol/Resources.json" to "specs/src/stack/Resources.json",
            "https://xynolog.org/protocol/Runner.json" to "specs/src/stack/Runner.json",
            "https://xynolog.org/protocol/SecretRef.json" to "specs/src/stack/SecretRef.json",
            "https://xynolog.org/protocol/StackApiVersion.json" to "specs/src/stack/StackApiVersion.json",
            "https://xynolog.org/protocol/StackCases.json" to "specs/src/stack/StackCases.json",
            "https://xynolog.org/protocol/StackKnowledgeBase.json" to "specs/src/stack/StackKnowledgeBase.json",
            "https://xynolog.org/protocol/VectorStore.json" to "specs/src/stack/VectorStore.json",
            "https://xynolog.org/protocol/WorkerName.json" to "specs/src/stack/WorkerName.json",
            "https://xynolog.org/protocol/WorkerPool.json" to "specs/src/stack/WorkerPool.json",
            "https://xynolog.org/protocol/StewardFollowed.json" to "specs/src/steward/StewardFollowed.json",
            "https://xynolog.org/protocol/StewardIdCases.json" to "specs/src/steward/StewardIdCases.json",
            "https://xynolog.org/protocol/StewardLookCases.json" to "specs/src/steward/StewardLookCases.json",
            "https://xynolog.org/protocol/StewardPauseCases.json" to "specs/src/steward/StewardPauseCases.json",
            "https://xynolog.org/protocol/StewardRuleCases.json" to "specs/src/steward/StewardRuleCases.json",
            "https://xynolog.org/protocol/StewardRulePart.json" to "specs/src/steward/StewardRulePart.json",
            "https://xynolog.org/protocol/StewardRules.json" to "specs/src/steward/StewardRules.json",
            "https://xynolog.org/protocol/StewardWords.json" to "specs/src/steward/StewardWords.json",
            "https://xynolog.org/protocol/TextAnchoredTextCases.json" to "specs/src/text/TextAnchoredTextCases.json",
            "https://xynolog.org/protocol/TextChunkCases.json" to "specs/src/text/TextChunkCases.json",
            "https://xynolog.org/protocol/TextDecodeCases.json" to "specs/src/text/TextDecodeCases.json",
            "https://xynolog.org/protocol/TextEncodingCases.json" to "specs/src/text/TextEncodingCases.json",
            "https://xynolog.org/protocol/TextOffsetCases.json" to "specs/src/text/TextOffsetCases.json",
            "https://xynolog.org/protocol/TextUnpackCases.json" to "specs/src/text/TextUnpackCases.json",
            "https://xynolog.org/protocol/MemoryVectorsConfig.json" to "specs/src/vectors/MemoryVectorsConfig.json",
            "https://xynolog.org/protocol/QdrantVectorsConfig.json" to "specs/src/vectors/QdrantVectorsConfig.json",
            "https://xynolog.org/protocol/VectorsConfig.json" to "specs/src/vectors/VectorsConfig.json",
            "https://xynolog.org/protocol/VectorsPayloadCases.json" to "specs/src/vectors/VectorsPayloadCases.json",
            "https://xynolog.org/protocol/VectorsStoreCases.json" to "specs/src/vectors/VectorsStoreCases.json",
            "https://xynolog.org/protocol/VectorsTokenCases.json" to "specs/src/vectors/VectorsTokenCases.json",
            "https://xynolog.org/protocol/WeaverConfig.json" to "specs/src/weaver/WeaverConfig.json",
            "https://xynolog.org/protocol/WeaverFoldCases.json" to "specs/src/weaver/WeaverFoldCases.json",
            "https://xynolog.org/protocol/WeaverFolded.json" to "specs/src/weaver/WeaverFolded.json",
            "https://xynolog.org/protocol/WeaverHealth.json" to "specs/src/weaver/WeaverHealth.json",
            "https://xynolog.org/protocol/WeaverMessages.json" to "specs/src/weaver/WeaverMessages.json",
            "https://xynolog.org/protocol/WorkerActiveJob.json" to "specs/src/worker/WorkerActiveJob.json",
            "https://xynolog.org/protocol/WorkerAnswerFormats.json" to "specs/src/worker/WorkerAnswerFormats.json",
            "https://xynolog.org/protocol/WorkerChunkPlanCases.json" to "specs/src/worker/WorkerChunkPlanCases.json",
            "https://xynolog.org/protocol/WorkerCitationCases.json" to "specs/src/worker/WorkerCitationCases.json",
            "https://xynolog.org/protocol/WorkerConfig.json" to "specs/src/worker/WorkerConfig.json",
            "https://xynolog.org/protocol/WorkerEngineConfig.json" to "specs/src/worker/WorkerEngineConfig.json",
            "https://xynolog.org/protocol/WorkerEngineHealth.json" to "specs/src/worker/WorkerEngineHealth.json",
            "https://xynolog.org/protocol/WorkerExtractionCases.json" to "specs/src/worker/WorkerExtractionCases.json",
            "https://xynolog.org/protocol/WorkerFailureClassCases.json" to "specs/src/worker/WorkerFailureClassCases.json",
            "https://xynolog.org/protocol/WorkerGenerationChoices.json" to "specs/src/worker/WorkerGenerationChoices.json",
            "https://xynolog.org/protocol/WorkerHealth.json" to "specs/src/worker/WorkerHealth.json",
            "https://xynolog.org/protocol/WorkerKnowledgeBaseConfig.json" to "specs/src/worker/WorkerKnowledgeBaseConfig.json",
            "https://xynolog.org/protocol/WorkerKnowledgeBaseHealth.json" to "specs/src/worker/WorkerKnowledgeBaseHealth.json",
            "https://xynolog.org/protocol/WorkerMessages.json" to "specs/src/worker/WorkerMessages.json",
            "https://xynolog.org/protocol/WorkerModelEngineConfig.json" to "specs/src/worker/WorkerModelEngineConfig.json",
            "https://xynolog.org/protocol/WorkerParserCases.json" to "specs/src/worker/WorkerParserCases.json",
            "https://xynolog.org/protocol/WorkerPromptCases.json" to "specs/src/worker/WorkerPromptCases.json",
            "https://xynolog.org/protocol/WorkerReaderEngineConfig.json" to "specs/src/worker/WorkerReaderEngineConfig.json",
        )

    /** The schema whose `$id` is `id`, of the tree laid at `root`, as its JSON. Protocol states no schema of any other `$id` than `SCHEMA_IDS` names. */
    @JvmStatic
    public fun schema(root: Path, id: String): JsonElement = readJson(root, SCHEMA_FILES.getValue(id))

    /** The OpenAPI document specs/src/openapi.json, bundled as one file, specs/openapi.json, of the tree laid at `root`, as its JSON. */
    @JvmStatic
    public fun openapi(root: Path): JsonElement = readJson(root, "specs/openapi.json")

    /** The OpenAPI document specs/src/archivist/openapi.json, bundled as one file, specs/archivist.openapi.json, of the tree laid at `root`, as its JSON. */
    @JvmStatic
    public fun archivistOpenapi(root: Path): JsonElement = readJson(root, "specs/archivist.openapi.json")

    /** Every case of the corpus's sdk suite, of the tree laid at `root`: its layers' in their order, each layer's by name. */
    @JvmStatic
    public fun sdkSuite(root: Path): List<CorpusCase> =
        listOf(
            CorpusCase("attach-gate", readJson(root, "conformance/sdk/wire/attach-gate.json")),
            CorpusCase("chunked-stream", readJson(root, "conformance/sdk/wire/chunked-stream.json")),
            CorpusCase("content-add-anchored-text", readJson(root, "conformance/sdk/wire/content-add-anchored-text.json")),
            CorpusCase("content-add-representation", readJson(root, "conformance/sdk/wire/content-add-representation.json")),
            CorpusCase("content-read", readJson(root, "conformance/sdk/wire/content-read.json")),
            CorpusCase("content-upload", readJson(root, "conformance/sdk/wire/content-upload.json")),
            CorpusCase("content-upload-representations", readJson(root, "conformance/sdk/wire/content-upload-representations.json")),
            CorpusCase("conversation-read", readJson(root, "conformance/sdk/wire/conversation-read.json")),
            CorpusCase("dedup-window", readJson(root, "conformance/sdk/wire/dedup-window.json")),
            CorpusCase("emit-answer-lost", readJson(root, "conformance/sdk/wire/emit-answer-lost.json")),
            CorpusCase("emit-budget-renewed", readJson(root, "conformance/sdk/wire/emit-budget-renewed.json")),
            CorpusCase("emit-budget-spent", readJson(root, "conformance/sdk/wire/emit-budget-spent.json")),
            CorpusCase("emit-counted", readJson(root, "conformance/sdk/wire/emit-counted.json")),
            CorpusCase("emit-credential-limit-renewed", readJson(root, "conformance/sdk/wire/emit-credential-limit-renewed.json")),
            CorpusCase("emit-credential-refused-twice", readJson(root, "conformance/sdk/wire/emit-credential-refused-twice.json")),
            CorpusCase("emit-credential-renewed", readJson(root, "conformance/sdk/wire/emit-credential-renewed.json")),
            CorpusCase("emit-keyed", readJson(root, "conformance/sdk/wire/emit-keyed.json")),
            CorpusCase("emit-rate-limited", readJson(root, "conformance/sdk/wire/emit-rate-limited.json")),
            CorpusCase("emit-refused", readJson(root, "conformance/sdk/wire/emit-refused.json")),
            CorpusCase("emit-trace-dropped", readJson(root, "conformance/sdk/wire/emit-trace-dropped.json")),
            CorpusCase("emit-uncounted", readJson(root, "conformance/sdk/wire/emit-uncounted.json")),
            CorpusCase("failure-codes", readJson(root, "conformance/sdk/wire/failure-codes.json")),
            CorpusCase("frame-trace", readJson(root, "conformance/sdk/wire/frame-trace.json")),
            CorpusCase("frame-trace-dropped", readJson(root, "conformance/sdk/wire/frame-trace-dropped.json")),
            CorpusCase("gateway-operations", readJson(root, "conformance/sdk/wire/gateway-operations.json")),
            CorpusCase("given-text-upload", readJson(root, "conformance/sdk/wire/given-text-upload.json")),
            CorpusCase("job-cancel-outcomes", readJson(root, "conformance/sdk/wire/job-cancel-outcomes.json")),
            CorpusCase("job-create", readJson(root, "conformance/sdk/wire/job-create.json")),
            CorpusCase("media-url", readJson(root, "conformance/sdk/wire/media-url.json")),
            CorpusCase("message-upload", readJson(root, "conformance/sdk/wire/message-upload.json")),
            CorpusCase("message-upload-answer-lost", readJson(root, "conformance/sdk/wire/message-upload-answer-lost.json")),
            CorpusCase("number-written", readJson(root, "conformance/sdk/wire/number-written.json")),
            CorpusCase("outage", readJson(root, "conformance/sdk/wire/outage.json")),
            CorpusCase("overlap-dedup", readJson(root, "conformance/sdk/wire/overlap-dedup.json")),
            CorpusCase("passing-across-drop", readJson(root, "conformance/sdk/wire/passing-across-drop.json")),
            CorpusCase("passing-across-handoff", readJson(root, "conformance/sdk/wire/passing-across-handoff.json")),
            CorpusCase("pending-replies", readJson(root, "conformance/sdk/wire/pending-replies.json")),
            CorpusCase("read-unanswered", readJson(root, "conformance/sdk/wire/read-unanswered.json")),
            CorpusCase("refused-across-handoff", readJson(root, "conformance/sdk/wire/refused-across-handoff.json")),
            CorpusCase("representation-answer-lost", readJson(root, "conformance/sdk/wire/representation-answer-lost.json")),
            CorpusCase("representation-refused", readJson(root, "conformance/sdk/wire/representation-refused.json")),
            CorpusCase("request-abandoned", readJson(root, "conformance/sdk/wire/request-abandoned.json")),
            CorpusCase("request-abandoned-waiting", readJson(root, "conformance/sdk/wire/request-abandoned-waiting.json")),
            CorpusCase("request-closed", readJson(root, "conformance/sdk/wire/request-closed.json")),
            CorpusCase("request-credential-limit-refused-twice", readJson(root, "conformance/sdk/wire/request-credential-limit-refused-twice.json")),
            CorpusCase("request-credential-renewed", readJson(root, "conformance/sdk/wire/request-credential-renewed.json")),
            CorpusCase("request-reply", readJson(root, "conformance/sdk/wire/request-reply.json")),
            CorpusCase("request-timeout", readJson(root, "conformance/sdk/wire/request-timeout.json")),
            CorpusCase("request-unanswerable", readJson(root, "conformance/sdk/wire/request-unanswerable.json")),
            CorpusCase("request-unsubscribed", readJson(root, "conformance/sdk/wire/request-unsubscribed.json")),
            CorpusCase("resumption", readJson(root, "conformance/sdk/wire/resumption.json")),
            CorpusCase("stream-credential-limit-renewed", readJson(root, "conformance/sdk/wire/stream-credential-limit-renewed.json")),
            CorpusCase("stream-credential-renewed", readJson(root, "conformance/sdk/wire/stream-credential-renewed.json")),
            CorpusCase("stream-rate-limited", readJson(root, "conformance/sdk/wire/stream-rate-limited.json")),
            CorpusCase("subscribe-matrix", readJson(root, "conformance/sdk/wire/subscribe-matrix.json")),
            CorpusCase("telemetry", readJson(root, "conformance/sdk/wire/telemetry.json")),
            CorpusCase("unauthenticated", readJson(root, "conformance/sdk/wire/unauthenticated.json")),
            CorpusCase("unreachable", readJson(root, "conformance/sdk/wire/unreachable.json")),
            CorpusCase("upload-answer-lost", readJson(root, "conformance/sdk/wire/upload-answer-lost.json")),
            CorpusCase("upload-cancelled", readJson(root, "conformance/sdk/wire/upload-cancelled.json")),
            CorpusCase("upload-credential-renewed", readJson(root, "conformance/sdk/wire/upload-credential-renewed.json")),
            CorpusCase("upload-held-resized", readJson(root, "conformance/sdk/wire/upload-held-resized.json")),
            CorpusCase("upload-keyed", readJson(root, "conformance/sdk/wire/upload-keyed.json")),
            CorpusCase("upload-progress", readJson(root, "conformance/sdk/wire/upload-progress.json")),
            CorpusCase("upload-representations-progress", readJson(root, "conformance/sdk/wire/upload-representations-progress.json")),
            CorpusCase("upload-unanswered", readJson(root, "conformance/sdk/wire/upload-unanswered.json")),
            CorpusCase("upload-unsized-progress", readJson(root, "conformance/sdk/wire/upload-unsized-progress.json")),
            CorpusCase("upload-unsized-unanswered", readJson(root, "conformance/sdk/wire/upload-unsized-unanswered.json")),
            CorpusCase("anchored-text-read", readJson(root, "conformance/sdk/live/anchored-text-read.json")),
            CorpusCase("body-updated-appends", readJson(root, "conformance/sdk/live/body-updated-appends.json")),
            CorpusCase("closed-read", readJson(root, "conformance/sdk/live/closed-read.json")),
            CorpusCase("closed-while-fetching", readJson(root, "conformance/sdk/live/closed-while-fetching.json")),
            CorpusCase("coalescing", readJson(root, "conformance/sdk/live/coalescing.json")),
            CorpusCase("concurrent-observations", readJson(root, "conformance/sdk/live/concurrent-observations.json")),
            CorpusCase("disposal", readJson(root, "conformance/sdk/live/disposal.json")),
            CorpusCase("failed-is-a-state", readJson(root, "conformance/sdk/live/failed-is-a-state.json")),
            CorpusCase("first-observation", readJson(root, "conformance/sdk/live/first-observation.json")),
            CorpusCase("first-open", readJson(root, "conformance/sdk/live/first-open.json")),
            CorpusCase("fresh", readJson(root, "conformance/sdk/live/fresh.json")),
            CorpusCase("generation-retried", readJson(root, "conformance/sdk/live/generation-retried.json")),
            CorpusCase("invalidate-empty-key", readJson(root, "conformance/sdk/live/invalidate-empty-key.json")),
            CorpusCase("invalidate-while-fetching", readJson(root, "conformance/sdk/live/invalidate-while-fetching.json")),
            CorpusCase("invalidation", readJson(root, "conformance/sdk/live/invalidation.json")),
            CorpusCase("job-across-drop", readJson(root, "conformance/sdk/live/job-across-drop.json")),
            CorpusCase("job-announced", readJson(root, "conformance/sdk/live/job-announced.json")),
            CorpusCase("job-asked-to-stop", readJson(root, "conformance/sdk/live/job-asked-to-stop.json")),
            CorpusCase("job-cancelled", readJson(root, "conformance/sdk/live/job-cancelled.json")),
            CorpusCase("job-cancelled-unheard", readJson(root, "conformance/sdk/live/job-cancelled-unheard.json")),
            CorpusCase("job-created", readJson(root, "conformance/sdk/live/job-created.json")),
            CorpusCase("job-failed", readJson(root, "conformance/sdk/live/job-failed.json")),
            CorpusCase("job-failed-unheard", readJson(root, "conformance/sdk/live/job-failed-unheard.json")),
            CorpusCase("job-given-back", readJson(root, "conformance/sdk/live/job-given-back.json")),
            CorpusCase("job-let-go", readJson(root, "conformance/sdk/live/job-let-go.json")),
            CorpusCase("job-refused-announcement", readJson(root, "conformance/sdk/live/job-refused-announcement.json")),
            CorpusCase("keys-are-independent", readJson(root, "conformance/sdk/live/keys-are-independent.json")),
            CorpusCase("missed-while-down", readJson(root, "conformance/sdk/live/missed-while-down.json")),
            CorpusCase("patch-while-fetching", readJson(root, "conformance/sdk/live/patch-while-fetching.json")),
            CorpusCase("reconnect", readJson(root, "conformance/sdk/live/reconnect.json")),
            CorpusCase("recorded-before-the-scope", readJson(root, "conformance/sdk/live/recorded-before-the-scope.json")),
            CorpusCase("recorded-while-away", readJson(root, "conformance/sdk/live/recorded-while-away.json")),
            CorpusCase("recorded-while-down", readJson(root, "conformance/sdk/live/recorded-while-down.json")),
            CorpusCase("refresh-failure-keeps-value", readJson(root, "conformance/sdk/live/refresh-failure-keeps-value.json")),
            CorpusCase("rehydration", readJson(root, "conformance/sdk/live/rehydration.json")),
            CorpusCase("removed", readJson(root, "conformance/sdk/live/removed.json")),
            CorpusCase("retry-once", readJson(root, "conformance/sdk/live/retry-once.json")),
            CorpusCase("scope-by-observation", readJson(root, "conformance/sdk/live/scope-by-observation.json")),
            CorpusCase("second-observation", readJson(root, "conformance/sdk/live/second-observation.json")),
            CorpusCase("vocabulary-added", readJson(root, "conformance/sdk/live/vocabulary-added.json")),
            CorpusCase("write-while-fetching", readJson(root, "conformance/sdk/live/write-while-fetching.json")),
        )

    /** Every case of the corpus's worker suite, of the tree laid at `root`: its layers' in their order, each layer's by name. */
    @JvmStatic
    public fun workerSuite(root: Path): List<CorpusCase> =
        listOf(
            CorpusCase("announcement-while-held", readJson(root, "conformance/worker/cases/announcement-while-held.json")),
            CorpusCase("checkpoint-read", readJson(root, "conformance/worker/cases/checkpoint-read.json")),
            CorpusCase("claim-on-announcement", readJson(root, "conformance/worker/cases/claim-on-announcement.json")),
            CorpusCase("claim-on-refused-announcement", readJson(root, "conformance/worker/cases/claim-on-refused-announcement.json")),
            CorpusCase("claim-on-reopen", readJson(root, "conformance/worker/cases/claim-on-reopen.json")),
            CorpusCase("claim-on-start", readJson(root, "conformance/worker/cases/claim-on-start.json")),
            CorpusCase("claim-timeout", readJson(root, "conformance/worker/cases/claim-timeout.json")),
            CorpusCase("commit-ack-lost", readJson(root, "conformance/worker/cases/commit-ack-lost.json")),
            CorpusCase("commit-ack-unreadable", readJson(root, "conformance/worker/cases/commit-ack-unreadable.json")),
            CorpusCase("commit-ack-unreadable-twice", readJson(root, "conformance/worker/cases/commit-ack-unreadable-twice.json")),
            CorpusCase("commit-acknowledged", readJson(root, "conformance/worker/cases/commit-acknowledged.json")),
            CorpusCase("commit-empty", readJson(root, "conformance/worker/cases/commit-empty.json")),
            CorpusCase("commit-forbidden", readJson(root, "conformance/worker/cases/commit-forbidden.json")),
            CorpusCase("commit-gateway-unavailable", readJson(root, "conformance/worker/cases/commit-gateway-unavailable.json")),
            CorpusCase("commit-given-up", readJson(root, "conformance/worker/cases/commit-given-up.json")),
            CorpusCase("commit-never-acknowledged", readJson(root, "conformance/worker/cases/commit-never-acknowledged.json")),
            CorpusCase("commit-peer-unavailable", readJson(root, "conformance/worker/cases/commit-peer-unavailable.json")),
            CorpusCase("commit-refused", readJson(root, "conformance/worker/cases/commit-refused.json")),
            CorpusCase("commit-refused-at-last", readJson(root, "conformance/worker/cases/commit-refused-at-last.json")),
            CorpusCase("commit-stop-asked", readJson(root, "conformance/worker/cases/commit-stop-asked.json")),
            CorpusCase("commit-stopped", readJson(root, "conformance/worker/cases/commit-stopped.json")),
            CorpusCase("commit-time-spent", readJson(root, "conformance/worker/cases/commit-time-spent.json")),
            CorpusCase("end-not-found", readJson(root, "conformance/worker/cases/end-not-found.json")),
            CorpusCase("end-owed", readJson(root, "conformance/worker/cases/end-owed.json")),
            CorpusCase("end-refused", readJson(root, "conformance/worker/cases/end-refused.json")),
            CorpusCase("end-said-again", readJson(root, "conformance/worker/cases/end-said-again.json")),
            CorpusCase("fail", readJson(root, "conformance/worker/cases/fail.json")),
            CorpusCase("handover", readJson(root, "conformance/worker/cases/handover.json")),
            CorpusCase("held-before", readJson(root, "conformance/worker/cases/held-before.json")),
            CorpusCase("job-trace", readJson(root, "conformance/worker/cases/job-trace.json")),
            CorpusCase("job-trace-dropped", readJson(root, "conformance/worker/cases/job-trace-dropped.json")),
            CorpusCase("job-trace-elsewhere", readJson(root, "conformance/worker/cases/job-trace-elsewhere.json")),
            CorpusCase("job-trace-traceless", readJson(root, "conformance/worker/cases/job-trace-traceless.json")),
            CorpusCase("job-trace-untraced", readJson(root, "conformance/worker/cases/job-trace-untraced.json")),
            CorpusCase("lifecycle", readJson(root, "conformance/worker/cases/lifecycle.json")),
            CorpusCase("limits", readJson(root, "conformance/worker/cases/limits.json")),
            CorpusCase("malformed-params", readJson(root, "conformance/worker/cases/malformed-params.json")),
            CorpusCase("malformed-reply", readJson(root, "conformance/worker/cases/malformed-reply.json")),
            CorpusCase("no-longer-held", readJson(root, "conformance/worker/cases/no-longer-held.json")),
            CorpusCase("none-pending", readJson(root, "conformance/worker/cases/none-pending.json")),
            CorpusCase("not-registered", readJson(root, "conformance/worker/cases/not-registered.json")),
            CorpusCase("one-claim-in-flight", readJson(root, "conformance/worker/cases/one-claim-in-flight.json")),
            CorpusCase("refusal", readJson(root, "conformance/worker/cases/refusal.json")),
            CorpusCase("registration-refused", readJson(root, "conformance/worker/cases/registration-refused.json")),
            CorpusCase("resource-job", readJson(root, "conformance/worker/cases/resource-job.json")),
            CorpusCase("stall", readJson(root, "conformance/worker/cases/stall.json")),
            CorpusCase("stop-asked", readJson(root, "conformance/worker/cases/stop-asked.json")),
            CorpusCase("stop-asked-before", readJson(root, "conformance/worker/cases/stop-asked-before.json")),
            CorpusCase("stop-missed", readJson(root, "conformance/worker/cases/stop-missed.json")),
            CorpusCase("stop-unanswered", readJson(root, "conformance/worker/cases/stop-unanswered.json")),
            CorpusCase("stop-while-claiming", readJson(root, "conformance/worker/cases/stop-while-claiming.json")),
            CorpusCase("stop-while-ending", readJson(root, "conformance/worker/cases/stop-while-ending.json")),
            CorpusCase("stop-while-held", readJson(root, "conformance/worker/cases/stop-while-held.json")),
            CorpusCase("stop-while-idle", readJson(root, "conformance/worker/cases/stop-while-idle.json")),
            CorpusCase("text-job", readJson(root, "conformance/worker/cases/text-job.json")),
            CorpusCase("vitals", readJson(root, "conformance/worker/cases/vitals.json")),
        )
}
