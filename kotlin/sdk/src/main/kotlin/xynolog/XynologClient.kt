package xynolog

import kotlinx.coroutines.Dispatchers
import xynolog.bus.Bus
import xynolog.bus.EventBus
import xynolog.namespaces.AuthNamespaceImpl
import xynolog.namespaces.BeckonNamespaceImpl
import xynolog.namespaces.BindNamespaceImpl
import xynolog.namespaces.BrowseNamespaceImpl
import xynolog.namespaces.ConversationNamespaceImpl
import xynolog.namespaces.FrameNamespaceImpl
import xynolog.namespaces.GatherNamespaceImpl
import xynolog.namespaces.JobNamespaceImpl
import xynolog.namespaces.Links
import xynolog.namespaces.Live
import xynolog.namespaces.MarkNamespaceImpl
import xynolog.namespaces.MatchNamespaceImpl
import xynolog.namespaces.Refresher
import xynolog.namespaces.SystemNamespaceImpl
import xynolog.namespaces.YieldNamespaceImpl
import xynolog.storage.CachePersistence
import xynolog.storage.CoupledBookmarks
import xynolog.transport.ContentTransport
import xynolog.transport.GatewayOperations
import xynolog.transport.Transport
import kotlin.coroutines.CoroutineContext
import kotlin.time.TimeSource

/**
 * A client of one knowledge base: its namespaces, each a verb of the protocol,
 * over `transport`. `content` carries the bytes and `gateway` answers for
 * itself; over HTTP the transport is all three. `transport` is kept for what
 * the namespaces do not cover: a frame on a channel by name, a hold on a
 * resource's scope. Closing it ends what it runs and its own bus; it never
 * closes its transport, which is whoever made it's to close.
 */
public class XynologClient @JvmOverloads constructor(
    public val transport: Transport,
    content: ContentTransport,
    gateway: GatewayOperations,
    public val timing: ClientTiming,
    /** Where the client keeps what its queries hold, so the next client of the same knowledge base shows it at once: nowhere, when none. */
    persistence: CachePersistence? = null,
    /** Where the client's work runs, under the job it has when it has one. */
    context: CoroutineContext = Dispatchers.Default,
    /** The time `context`'s waits keep. */
    clock: TimeSource = TimeSource.Monotonic,
) : AutoCloseable {

    /** The client's own bus: every frame the transport delivered, and every signal the client's parts gave each other. */
    public val bus: EventBus = EventBus()

    /** The bus over the transport, typed by channel: an emit, a channel's frames, a request. */
    public val wire: Bus

    internal val links: Links

    /** The caches the client's live queries answer from, and what keeps them true. */
    private val live: Live
    private val refresher: Refresher

    /**
     * Where the stream's places are kept beside what the client keeps, written
     * while it is settled and as it closes: nowhere, until places are coupled
     * to it (`CoupledBookmarks.coupleTo`). Its refresher remembers a recorded
     * event's place there once it has taken the event.
     */
    @Volatile
    internal var places: CoupledBookmarks? = null

    /**
     * What makes the caches' writes of what the client keeps, later than they
     * save: given by a session, whose writer makes each write in its turn and
     * keeps a write the storage refused until it is made. None for a client
     * whose caches write their storage themselves, and hear each refusal.
     */
    @Volatile
    internal var writes: KeptWrites? = null

    init {
        wire = Bus(transport, timing, context, clock)
        links = Links(transport, wire, bus, timing, context, clock)
        transport.bridgeInto(bus)
        live = Live(links, content, persistence)
        refresher = Refresher(links, live) { taken -> places?.save(taken.scope, taken.eventId) }
        refresher.start()
    }

    /**
     * Whether the stream's place may be kept beside what the client keeps: no
     * query it keeps is being fetched or is owed to storage, no event's
     * refetch is owed, and no write the storage refused is owed
     * (protocol/contract/CACHE-SEMANTICS.md, B17 and B19).
     */
    public val persistenceSettled: Boolean
        // What is owed a refetch is read before the caches: a refetch a closing window starts is owed until its fetch is in flight.
        get() = !refresher.owesARefetch && live.persistenceSettled && !owesARefusedWrite

    /** Whether a write the storage refused is owed still (`writes`). */
    internal val owesARefusedWrite: Boolean get() = writes?.owesARefusedWrite == true

    /** Keep what the client's queries hold in `persistence` from now on: what a client made keeping nothing is given once the person it is for is known. */
    internal fun attach(persistence: CachePersistence): Unit = live.attach(persistence)

    /** The vocabulary: what kinds of things exist. */
    public val frame: FrameNamespaceImpl = FrameNamespaceImpl(links)

    /** Reads, and this viewer's own signals. */
    public val browse: BrowseNamespaceImpl = BrowseNamespaceImpl(links, content, live)

    /** Annotations, a resource's own metadata, a conversation's name, and the annotating of a resource delegated as a job. */
    public val mark: MarkNamespaceImpl = MarkNamespaceImpl(links)

    /** Linking a reference to what it refers to. */
    public val bind: BindNamespaceImpl = BindNamespaceImpl(links)

    /** Assembling the context a model is given, and what refers to a resource. */
    public val gather: GatherNamespaceImpl = GatherNamespaceImpl(links, live)

    /** Searching: for what a reference could refer to, and for resources by text. */
    public val match: MatchNamespaceImpl = MatchNamespaceImpl(links, live)

    /** Creating resources, and a conversation's turns. `yield` is no keyword in Kotlin; Java calls it as a member, which its contextual `yield` does not touch. */
    public val yield: YieldNamespaceImpl = YieldNamespaceImpl(links, content)

    /** Attention: driving the other participants' viewers. */
    public val beckon: BeckonNamespaceImpl = BeckonNamespaceImpl(links)

    /** Jobs: what is announced of them, their status, the list of those the queue has, asking for one, taking and ending one, who takes them, and a worker's claiming of them. */
    public val job: JobNamespaceImpl = JobNamespaceImpl(links)

    /** Running a model over a conversation: what is recorded of the run. */
    public val conversation: ConversationNamespaceImpl = ConversationNamespaceImpl(links)

    /** The gateway's view of who is signed in. */
    public val auth: AuthNamespaceImpl = AuthNamespaceImpl(links, gateway)

    /** What the knowledge base says about itself. */
    public val system: SystemNamespaceImpl = SystemNamespaceImpl(links, gateway)

    /**
     * End the client: its live queries end, so every collector of one does,
     * each making the save it owes, and the writes the storage refused that are
     * owed still are made: its closing flush. Then its own bus ends, so every
     * reader of it does, and then the work it began. Closing twice is closing
     * once.
     */
    override fun close() {
        // Read once, before anything is closed, in one step with the places closing may write: closing drops a fetch in
        // flight and a refetch owed, so either holds them back; a save owed does not, since closing's flush is the save. The
        // refetch is read first, as `persistenceSettled` reads it.
        places?.freeze { !refresher.owesARefetch && live.keptFetchesSettled }
        refresher.dispose()
        live.dispose()
        writes?.writeRefused()
        bus.destroy()
        links.close()
    }

    /** Wait until the writes the closing flush began have been made or refused: none waits, for a client whose caches write their storage themselves. */
    internal suspend fun flushed() {
        writes?.landed()
    }
}

/**
 * A writer of what a client keeps that makes each of its caches' writes in
 * its turn, later than the cache saves: a session's, whose writes are made
 * only while its sign-in names the person they are for.
 */
internal interface KeptWrites {
    /** Whether a write the storage refused is owed still: until a write of its key is made, or the closing flush makes it. */
    val owesARefusedWrite: Boolean

    /** Make each write the storage refused that is owed still, in turn: the last of the client's closing flush. */
    fun writeRefused()

    /** Wait until every write begun so far has been made or refused. */
    suspend fun landed()
}
