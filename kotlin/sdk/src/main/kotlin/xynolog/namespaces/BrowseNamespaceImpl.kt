@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.runningFold
import xynolog.OptionDefaults
import xynolog.bus.Operations
import xynolog.cache.Cache
import xynolog.cache.Cached
import xynolog.cache.Keyed
import xynolog.cache.Source
import xynolog.cache.shown
import xynolog.channels.Channels
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.UserId
import xynolog.registry.WHOLE_KEY
import xynolog.resources.anchoredTextChecksum
import xynolog.resources.checksumOf
import xynolog.resources.decodeRepresentation
import xynolog.resources.unpackAnchoredText
import xynolog.transport.ContentTransport
import xynolog.transport.ResourceHold
import xynolog.types.Agent
import xynolog.types.AnchorRect
import xynolog.types.AnchoredTextAnswer
import xynolog.types.Annotation
import xynolog.types.AttributedEvent
import xynolog.types.BrowseAnnotationHistoryRequest
import xynolog.types.BrowseClickEvent
import xynolog.types.BrowseConversationsRequest
import xynolog.types.BrowseDirectoryRequest
import xynolog.types.BrowseDirectoryRequestSort
import xynolog.types.BrowseDirectoryResultResponse
import xynolog.types.BrowseEventsRequest
import xynolog.types.BrowseKbRequest
import xynolog.types.BrowseProfilesRequest
import xynolog.types.BrowseResourceOpenEvent
import xynolog.types.BrowseResourceRequest
import xynolog.types.BrowseResourceViewedEvent
import xynolog.types.BrowseResourcesRequest
import xynolog.types.CacheState
import xynolog.types.Conversation
import xynolog.types.ConversationRunDetail
import xynolog.types.EngineEntry
import xynolog.types.EngineLimits
import xynolog.types.EngineWithLimits
import xynolog.types.EnginesWithLimits
import xynolog.types.ExtractedText
import xynolog.types.ExtractionDeclined
import xynolog.types.GetAnnotationHistoryResponse
import xynolog.types.GetResourceResponse
import xynolog.types.KbDescription
import xynolog.types.ListConversationsResponse
import xynolog.types.ListResourcesResponse
import xynolog.types.ResourceDescriptor
import xynolog.types.ResourceRepresentation
import xynolog.types.ResourceRepresentationStream
import xynolog.types.TagSchema
import java.util.concurrent.CompletableFuture

/** The engines with each reported engine's limits on its entries. */
private fun joined(engines: List<EngineEntry>, reported: List<EngineLimits>): EnginesWithLimits {
    val byEngine = reported.reversed().associate { it.engine to it.limits }
    return EnginesWithLimits(engines.map { entry -> EngineWithLimits(engine = entry.engine, limits = byEngine[entry.engine]) })
}

/**
 * The engines with each key holder's limits joined on. The engines are asked
 * for first; a holder that has not answered delays only its own engines'
 * limits, and one that answered nothing reports none.
 */
private class Engines(private val live: Live) : Source<EnginesWithLimits> {
    override suspend fun fresh(): EnginesWithLimits = coroutineScope {
        val engines = async(start = CoroutineStart.UNDISPATCHED) { live.engines.fetch(WHOLE_KEY) }
        val reports = LIMITS_HOLDERS.map { async(start = CoroutineStart.UNDISPATCHED) { live.limits.fetch(it) } }
        joined(engines.await(), reports.awaitAll().flatten())
    }

    override fun watch(): Flow<CacheState<EnginesWithLimits>> {
        val engines = live.engines.observe(WHOLE_KEY)
        // A holder's report is pending, then what it reported: it never fails (`Live`).
        val reports = LIMITS_HOLDERS.map { holder ->
            live.limits.observe(holder).runningFold(emptyList<EngineLimits>()) { reported, state -> (state as? CacheState.Ready)?.value ?: reported }
        }
        val reported = if (reports.isEmpty()) flowOf(emptyList()) else combine(reports) { it.toList().flatten() }
        // A report that changes nothing a collector is shown is not a state.
        return combine(engines, reported) { entries, limits -> entries.shown { joined(it, limits) } }.distinctUntilChanged()
    }

    override fun invalidate(): Unit = live.invalidateEngines()

    override fun hold(): ResourceHold? = null
}

/** Reads: one-shot reads, and this viewer's own signals. */
public class BrowseNamespaceImpl internal constructor(private val links: Links, private val content: ContentTransport, private val live: Live) : BrowseNamespace {
    /** A query of one resource: collecting it holds the resource's scope. */
    private fun <K : Any, V : Any, T : Any> of(resourceId: ResourceId, cache: Cache<K, V>, key: K, view: (V) -> T): Cached<T> =
        live.query(Keyed(cache, key, view, links.transport to resourceId))

    /** A resource's description: a live query. */
    @JvmExposeBoxed
    override fun resource(resourceId: ResourceId): Cached<ResourceDescriptor> = of(resourceId, live.resource, resourceId) { it }

    /**
     * A page of the resources the filters admit, `offset` of them passed over
     * before the page begins, and the service's own page when they state
     * none: a live query. It is kept true by what every client hears and by
     * the events of the resources this client holds the scope of, and by
     * nothing else. Finding resources by text is `match.resources`.
     */
    override fun resources(filters: BrowseResourcesRequest?): Cached<ListResourcesResponse> =
        live.query(Keyed(live.resources, filters ?: BrowseResourcesRequest(), { it }))

    /** A resource's annotations: a live query. */
    @JvmExposeBoxed
    override fun annotations(resourceId: ResourceId): Cached<List<Annotation>> = of(resourceId, live.annotations, resourceId, ::listed)

    /** One annotation of a resource: a live query. */
    @JvmExposeBoxed
    override fun annotation(resourceId: ResourceId, annotationId: AnnotationId): Cached<Annotation> {
        live.annotationOf[annotationId] = resourceId
        return of(resourceId, live.annotation, annotationId) { it }
    }

    /**
     * A page of the conversations the filters admit, the one last added to
     * first: the page they state, and the service's own when they state none.
     * A live query.
     */
    override fun conversations(filters: BrowseConversationsRequest?): Cached<ListConversationsResponse> =
        live.query(Keyed(live.conversations, filters ?: BrowseConversationsRequest(), { it }))

    /** A conversation: its turns, each naming the one it comes after, and the runs of models over it. A live query, read as content is, and not over the bus. */
    @JvmExposeBoxed
    override fun conversation(conversationId: ConversationId): Cached<Conversation> = live.query(Keyed(live.conversation, conversationId, { it }))

    /**
     * One run over a conversation: what the model was given and shown, each
     * tool it called, what came of the call, and how the run ended. A live
     * query, read as content is, and not over the bus.
     */
    @JvmExposeBoxed
    override fun conversationRun(conversationId: ConversationId, runId: RunId): Cached<ConversationRunDetail> =
        live.query(Keyed(live.conversationRun, conversationId to runId, { it }))

    /** The knowledge base's entity types: a live query. */
    override fun entityTypes(): Cached<List<String>> = live.query(Keyed(live.entityTypes, WHOLE_KEY, { it }))

    /** The knowledge base's tag schemas: a live query. */
    override fun tagSchemas(): Cached<List<TagSchema>> = live.query(Keyed(live.tagSchemas, WHOLE_KEY, { it }))

    /** The knowledge base's engines, with each engine's limits as the services holding its provider's credentials report them: a live query. */
    override fun engines(): Cached<EnginesWithLimits> = live.query(Engines(live))

    /** A resource's events, each with who it is attributed to: a live query. */
    @JvmExposeBoxed
    override fun events(resourceId: ResourceId): Cached<List<AttributedEvent>> = of(resourceId, live.events, resourceId) { it }

    /** A resource's description as linked data: itself, its annotations and the references to it. */
    override suspend fun resourceGraph(resourceId: ResourceId): GetResourceResponse = content.getResourceGraph(resourceId)

    /** `resourceGraph`, for Java. */
    @JvmExposeBoxed
    override fun resourceGraphFuture(resourceId: ResourceId): CompletableFuture<GetResourceResponse> = links.future { resourceGraph(resourceId) }

    /**
     * A resource's anchored text, of what it shows now: the text of a PDF, or
     * of another file whose text is not its bytes, with where each word is; the
     * decline that says why there is none; or that there is no such text here
     * (`no-map`) or none yet (`not-yet`). It never waits for one.
     *
     * The text is one of the resource's files. The resource is described, and
     * the file it names is read and unpacked. Where the file is gone or holds
     * other bytes, as when another was put in its place, that is done once
     * more, from the description on.
     */
    override suspend fun resourceAnchoredText(resourceId: ResourceId): AnchoredTextAnswer = try {
        describedText(resourceId)
    } catch (_: Replaced) {
        try {
            describedText(resourceId)
        } catch (again: Replaced) {
            throw again.failure
        }
    }

    /** The file read is not the one described: it is gone, or holds other bytes. */
    private class Replaced(val failure: TransportError) : Exception(failure)

    /** The anchored text that a resource's description names, read as the description says it is. */
    private suspend fun describedText(resourceId: ResourceId): AnchoredTextAnswer {
        val described = links.request(Operations.BROWSE_RESOURCE_REQUESTED, BrowseResourceRequest(resourceId = resourceId)).response.resource
        val answered: suspend () -> AnchoredTextAnswer = anchoredTextChecksum(described, { checksum -> { textOf(resourceId, checksum) } }, { absent -> { absent } })
        return answered()
    }

    /** The anchored text of `resourceId` that has `checksum`, read and unpacked. */
    private suspend fun textOf(resourceId: ResourceId, checksum: String): AnchoredTextAnswer {
        val file = try {
            content.getBinary(resourceId, checksum).data.value
        } catch (failed: TransportError) {
            throw if (failed.reason == TransportErrorCode.NotFound) Replaced(failed) else failed
        }
        if (checksumOf(file) != checksum) {
            throw Replaced(TransportError(TransportErrorCode.Error, "The file read as ${resourceId.value}'s anchored text is not the one of checksum $checksum"))
        }
        return when (val unpacked = unpackAnchoredText(file)) {
            is ExtractedText -> unpacked
            is ExtractionDeclined -> unpacked
        }
    }

    /** `resourceAnchoredText`, for Java. */
    @JvmExposeBoxed
    override fun resourceAnchoredTextFuture(resourceId: ResourceId): CompletableFuture<AnchoredTextAnswer> = links.future { resourceAnchoredText(resourceId) }

    /**
     * A resource's bytes as the text they are: in the charset their content
     * type states, UTF-8 when it states none, and in the encoding of a
     * byte-order mark where they begin with one. A resource whose text is not
     * its bytes is refused, as a charset that is not decoded is.
     */
    override suspend fun resourceContent(resourceId: ResourceId): String {
        val read = content.getBinary(resourceId)
        return decodeRepresentation(read.data.value, read.contentType)
    }

    /** `resourceContent`, for Java. */
    @JvmExposeBoxed
    override fun resourceContentFuture(resourceId: ResourceId): CompletableFuture<String> = links.future { resourceContent(resourceId) }

    /** A resource's bytes, unchanged, with their media type: its display's, or, given `checksum`, those of its representation that has it. */
    override suspend fun resourceRepresentation(resourceId: ResourceId, checksum: String?): ResourceRepresentation = content.getBinary(resourceId, checksum)

    /** `resourceRepresentation`, for Java. */
    @JvmExposeBoxed
    override fun resourceRepresentationFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentation> =
        links.future { resourceRepresentation(resourceId, checksum) }

    /** The same, as they arrive. */
    override suspend fun resourceRepresentationStream(resourceId: ResourceId, checksum: String?): ResourceRepresentationStream = content.getBinaryStream(resourceId, checksum)

    /** `resourceRepresentationStream`, for Java. */
    @JvmExposeBoxed
    override fun resourceRepresentationStreamFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentationStream> =
        links.future { resourceRepresentationStream(resourceId, checksum) }

    /** A resource's events, each with who it is attributed to, asked for now. */
    override suspend fun resourceEvents(resourceId: ResourceId): List<AttributedEvent> =
        links.request(Operations.BROWSE_EVENTS_REQUESTED, BrowseEventsRequest(resourceId = resourceId)).response.events

    /** `resourceEvents`, for Java. */
    @JvmExposeBoxed
    override fun resourceEventsFuture(resourceId: ResourceId): CompletableFuture<List<AttributedEvent>> = links.future { resourceEvents(resourceId) }

    /** The events of one annotation. */
    override suspend fun annotationHistory(resourceId: ResourceId, annotationId: AnnotationId): GetAnnotationHistoryResponse =
        links.request(Operations.BROWSE_ANNOTATION_HISTORY_REQUESTED, BrowseAnnotationHistoryRequest(resourceId = resourceId, annotationId = annotationId)).response

    /** `annotationHistory`, for Java. */
    @JvmExposeBoxed
    override fun annotationHistoryFuture(resourceId: ResourceId, annotationId: AnnotationId): CompletableFuture<GetAnnotationHistoryResponse> =
        links.future { annotationHistory(resourceId, annotationId) }

    /** The entries of a directory of the knowledge base's tree: a path or an order left out is its default of `OptionDefaults`. */
    override suspend fun files(dirPath: String?, sort: BrowseDirectoryRequestSort?): BrowseDirectoryResultResponse =
        links.request(
            Operations.BROWSE_DIRECTORY_REQUESTED,
            BrowseDirectoryRequest(path = dirPath ?: OptionDefaults.BROWSE_FILES_DIR_PATH, sort = sort ?: OptionDefaults.BROWSE_FILES_SORT),
        ).response

    /** `files`, for Java. */
    override fun filesFuture(dirPath: String?, sort: BrowseDirectoryRequestSort?): CompletableFuture<BrowseDirectoryResultResponse> = links.future { files(dirPath, sort) }

    /** Everybody the knowledge base knows by name, or those of `dids`: whom a job can be asked of, and who somebody is that a job or an event names. */
    override suspend fun profiles(dids: List<UserId>?): List<Agent> = links.request(Operations.BROWSE_PROFILES_REQUESTED, BrowseProfilesRequest(dids = dids)).response.profiles

    /** `profiles`, for Java. */
    override fun profilesFuture(dids: List<UserId>?): CompletableFuture<List<Agent>> = links.future { profiles(dids) }

    /** What the knowledge base says of itself: its name and domain, and its working tree's branch. Asked every time: a branch changes with no event to say so. */
    override suspend fun kb(): KbDescription = links.request(Operations.BROWSE_KB_REQUESTED, BrowseKbRequest).response

    /** `kb`, for Java. */
    override fun kbFuture(): CompletableFuture<KbDescription> = links.future { kb() }

    /** Signal: open an annotation for this viewer, and where it is on this viewer's screen when that is known. */
    @JvmExposeBoxed
    override fun click(annotationId: AnnotationId, anchorRect: AnchorRect?): Unit =
        links.signal(Channels.BROWSE_CLICK, BrowseClickEvent(anchorRect = anchorRect, annotationId = annotationId))

    /** Signal: open a resource for this viewer. */
    @JvmExposeBoxed
    override fun openResource(resourceId: ResourceId): Unit = links.signal(Channels.BROWSE_RESOURCE_OPEN, BrowseResourceOpenEvent(resourceId = resourceId))

    /** Report that this viewer is looking at a resource. It goes over the wire, and nobody awaits it. */
    @JvmExposeBoxed
    override fun resourceViewed(resourceId: ResourceId): Unit = links.report(Channels.BROWSE_RESOURCE_VIEWED, BrowseResourceViewedEvent(resourceId = resourceId))
}
