@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.registry

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.asContextElement
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.cancel
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.job
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.Semaphore
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.sync.withPermit
import kotlinx.coroutines.withContext
import kotlinx.serialization.KSerializer
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import xynolog.Timings
import xynolog.bus.EventBus
import xynolog.bus.faultOf
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.SessionError
import xynolog.errors.SessionErrorCode
import xynolog.errors.SessionSaid
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.UnknownKbError
import xynolog.errors.XynologError
import xynolog.http.waitFor
import xynolog.identifiers.KbDid
import xynolog.identifiers.ResourceId
import xynolog.identity.kbDid
import xynolog.resources.primaryMediaType
import xynolog.session.OpenedSession
import xynolog.session.SessionSignals
import xynolog.session.XynologSession
import xynolog.session.isTokenExpired
import xynolog.stamped
import xynolog.storage.SessionStorage
import xynolog.telemetry.futureOf
import xynolog.transport.Broadcast
import xynolog.transport.Events
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.Expected
import xynolog.types.HttpEndpoint
import xynolog.types.KbDescription
import xynolog.types.KbEndpoint
import xynolog.types.KbIdentityConflict
import xynolog.types.KbRead
import xynolog.types.KbReadVerdict
import xynolog.types.KbReadVerdictConflict
import xynolog.types.KbReadVerdictNoVerdict
import xynolog.types.KbReadVerdictRecorded
import xynolog.types.KbSessionStatus
import xynolog.types.KnowledgeBase
import xynolog.types.LocalEndpoint
import xynolog.types.NewKnowledgeBase
import xynolog.types.OpenResource
import xynolog.types.SignInOutcome
import xynolog.types.SignedIn
import xynolog.types.StoredSession
import xynolog.types.TabCheck
import xynolog.types.TabCheckGone
import xynolog.types.TabCheckReady
import xynolog.types.TabCheckUnknown
import xynolog.types.jsonOf
import xynolog.types.wireJson
import xynolog.types.wireText
import java.time.Instant
import java.util.UUID
import java.util.concurrent.CompletableFuture
import kotlin.coroutines.CoroutineContext
import kotlin.random.Random
import kotlin.time.TimeSource

private val OPEN_BY_KB = MapSerializer(String.serializer(), ListSerializer(OpenResource.serializer()))

private val VIEWED_BY_KB = MapSerializer(String.serializer(), ResourceId.serializer())

private val NO_VERDICT = KbReadVerdictNoVerdict()

/** What is stored under one of the registry's keys, read; null for nothing stored, or what does not read as that. */
private fun <T> storedAs(serializer: KSerializer<Map<String, T>>, stored: String?): Map<String, T>? = stored?.let {
    try {
        wireJson.decodeFromJsonElement(serializer, jsonOf(it))
    } catch (_: IllegalArgumentException) {
        null
    }
}

/** What is stored of each knowledge base's open resources, each entry held to `OpenResource` by the table; null for nothing stored, or what does not read as that. */
private fun openByKbOf(stored: String?): Map<String, List<OpenResource>>? {
    val kept = try {
        stored?.let(::jsonOf)
    } catch (_: IllegalArgumentException) {
        null
    } as? JsonObject ?: return null
    val read = kept.values.all { entries -> entries is JsonArray && entries.all { faultOf(OpenResource.serializer().descriptor, it) == null } }
    if (!read) return null
    return try {
        wireJson.decodeFromJsonElement(OPEN_BY_KB, kept)
    } catch (_: IllegalArgumentException) {
        null
    }
}

/** Whether two endpoints are one place: for a gateway, its origin (the protocol, the host in lowercase and the port); for a loaded knowledge base, its id. */
internal fun samePlace(one: KbEndpoint, other: KbEndpoint): Boolean = when (one) {
    is HttpEndpoint -> other is HttpEndpoint && one.protocol == other.protocol && one.host.lowercase() == other.host.lowercase() && one.port == other.port
    is LocalEndpoint -> other is LocalEndpoint && one.kbId == other.kbId
}

/** What a knowledge base said of itself now, beyond its name. */
private fun readNow(description: KbDescription): KbRead = KbRead(stamped(Instant.now()), description.gitBranch)

/** A factory's refusal as the failure a registry says: the factory's own when it is a session's. */
private fun constructFailed(refused: XynologError, kbId: String): SessionError =
    refused as? SessionError ?: SessionError(SessionErrorCode.ConstructFailed, refused.message, kbId)

/** One open resource's verdict. Asking for it freshly also puts what it answered in the client's cache, where a viewer reads it. */
private suspend fun checked(session: XynologSession, resourceId: ResourceId): TabCheck = try {
    val descriptor = session.client.browse.resource(resourceId).fresh()
    TabCheckReady(name = descriptor.name, mediaType = primaryMediaType(descriptor))
} catch (refusal: BusRequestError) {
    if (refusal.reason == BusRequestErrorCode.NotFound) TabCheckGone() else TabCheckUnknown()
} catch (_: XynologError) {
    // Anything else is a symptom, not a verdict.
    TabCheckUnknown()
}

/** A live session, what a host is shown of it, and the reading of its errors (`reading`), which goes on until they end: closing it ends the session and what it was opened over, its client first, then the signals. */
private class Live(val opened: OpenedSession, val signals: SessionSignals, val reading: Job) {
    fun close() {
        opened.close()
        signals.close()
    }

    /** Close it, then wait until its client writes nothing more of what it keeps: what comes before deleting what forgetting a saved sign-in deletes. */
    suspend fun end() {
        close()
        opened.stopKeeping()
    }
}

/**
 * What an application holds beside its knowledge bases: a registry of them.
 * The list it has registered, which one is active, the active one's session,
 * and what a person has open in each. It builds sessions through the
 * `SessionFactory` it is given, and so knows nothing of how a knowledge base
 * is reached. Made, it begins: it brings up the active knowledge base's
 * session, and follows what another context writes of what it keeps, save
 * which knowledge base is active, which is each registry's own. It holds the
 * knowledge bases the storage holds, and when the active one is removed
 * elsewhere it activates the first left, or none. When the active one's
 * sign-in is deleted elsewhere its session ends and it stays active with
 * none; when one is stored elsewhere while it holds no session, it brings one
 * up.
 *
 * One session is live at a time, the active knowledge base's. Making another
 * active closes it first: its readers see no session, then the new one.
 * Activations take turns, and one that was overtaken while it waited does
 * nothing. `sessionActivating` is true while one is under way. It activates
 * only a knowledge base it holds an entry of: any other id is refused with an
 * `UnknownKbError`, and nothing it holds or keeps changes, since only a
 * sign-in adds an entry. It signs out of, or removes, a knowledge base it
 * holds an entry of or one a sign-in is stored for, as another context's
 * removal or a write cut short can leave one; any other id is refused the
 * same way.
 *
 * Look up by address, verify by did. A sign-in lands on the entry, among those
 * at the address, whose did is the one the knowledge base reported, or on a
 * new entry. What a person believed is reported back, never acted on, so an
 * entry's did never changes.
 *
 * What is open is per knowledge base, and shown only while it has a live
 * session. When a session comes up the knowledge base is asked who it is and
 * each open resource is checked against it: a resource it says does not exist
 * is closed; a different knowledge base answering voids what was open and
 * where the person was, and raises the conflict on the session's signals; no
 * answer changes nothing. Every change to what is open is made against what
 * the storage holds, as one step, so two contexts that each open a resource
 * both keep theirs.
 *
 * The registry is the one reader of each session's errors, from the first
 * thing the session said until they end: each of the session's own it says on
 * its own errors; a request refused for lack of permission is said through
 * the session's signals; every other failure of the session's transport is
 * left alone, since a token the gateway refuses is renewed by the transport
 * that sent it. A factory reads none of them. Closing the registry
 * closes its session and ends everything it holds; once what it ran in the
 * background has stopped, it throws the first failure of any of it.
 */
public class XynologBrowser(config: XynologBrowserConfig) : AutoCloseable {
    /** Where the registry keeps what it keeps: what a sign-in that is under way is remembered in, too. */
    public val storage: SessionStorage = config.storage

    private val factory = config.sessionFactory

    /** Where the registry's work runs, as no child of whoever asked for it. */
    internal val context: CoroutineContext = config.context.minusKey(Job)

    /** The time the registry's work keeps, which a sign-in it completes keeps. */
    internal val clock: TimeSource = config.clock

    /** What the jitter of a sign-in it completes is drawn from. */
    internal val random: Random = config.random

    /** Whether this thread is running the registry's own work: closing from there cannot wait for that work to stop. */
    private val inside = ThreadLocal.withInitial { false }
    private val scope = CoroutineScope(config.context + SupervisorJob(config.context[Job]) + inside.asContextElement(true))

    /** `work` as a future, for Java: a task of the registry's. */
    internal fun <T> future(work: suspend () -> T): CompletableFuture<T> = scope.futureOf(work)
    private val lock = Any()

    /** One activation at a time: an activation that waits its turn waits here. */
    private val turn = Mutex()

    @Volatile
    private var closing = false

    private val kbsHeld = Variable<List<KnowledgeBase>>(emptyList())
    private val activeKbIdHeld = Variable<String?>(null)
    private val activeSessionHeld = Variable<XynologSession?>(null)
    private val activeSignalsHeld = Variable<SessionSignals?>(null)
    private val activatingHeld = Variable(false)
    private val openResourcesHeld = Variable<List<OpenResource>>(emptyList())
    private val lastViewedHeld = Variable<ResourceId?>(null)
    private val identityTokenHeld = Variable<String?>(null)
    private val failures = Broadcast<SessionError>(keptForFirst = Timings.ERRORS_KEPT_FOR_FIRST_READER_COUNT)
    private var openByKb: Map<String, List<OpenResource>> = openByKbOf(storage.get(OPEN_RESOURCES_BY_KB_KEY)).orEmpty()
    private var viewedByKb: Map<String, ResourceId> = storedAs(VIEWED_BY_KB, storage.get(LAST_VIEWED_RESOURCE_BY_KB_KEY)).orEmpty()
    private var activations = 0
    private var live: Live? = null

    /** The first failure of what the registry ran in the background: closing throws it. */
    private var taskFailure: Throwable? = null

    /** The registered knowledge bases. */
    public val kbs: Watched<List<KnowledgeBase>> = kbsHeld.reading()

    /** The id of the active knowledge base; null for none. It names the one meant: its session may still be on its way, or there may be none. */
    public val activeKbId: Watched<String?> = activeKbIdHeld.reading()

    /** The active knowledge base's session; null when it has none. */
    public val activeSession: Watched<XynologSession?> = activeSessionHeld.reading()

    /** What a host shows about the active session: there exactly when the session is. */
    public val activeSignals: Watched<SessionSignals?> = activeSignalsHeld.reading()

    /** Whether a session is being brought up. */
    public val sessionActivating: Watched<Boolean> = activatingHeld.reading()

    /** What is open in the active knowledge base, in order. Empty while it has no live session. */
    public val openResources: Watched<List<OpenResource>> = openResourcesHeld.reading()

    /** The resource last viewed in the active knowledge base; null while it has no live session, and never another knowledge base's. */
    public val lastViewedResource: Watched<ResourceId?> = lastViewedHeld.reading()

    /** The token of an identity the host's environment supplies; null for none. */
    public val identityToken: Watched<String?> = identityTokenHeld.reading()

    /** The application's own bus: what its parts say to each other whether or not a knowledge base is active, apart from a client's own bus. */
    public val bus: EventBus = EventBus()

    private val listening: AutoCloseable?

    init {
        // What was read is what is kept: an entry that did not read as a knowledge base is gone from the storage too.
        val read = loadKnowledgeBases(storage)
        val stated = storage.get(ACTIVE_KEY)
        val active = if (read.any { it.id == stated }) stated else read.firstOrNull()?.id
        putKbs(read)
        putActiveId(active)
        listening = storage.subscribe { key, _ -> writtenElsewhere(key) }
        if (active != null) activateInBackground(active)
    }

    /** Each session that could not be built, and each error a session says of its own, from now on, until the registry is closed. Of what is said before anyone listens, the latest `errorsKeptForFirstReaderCount` are kept for the first listener, in the order said. */
    public fun errors(): Events<SessionError> = failures.listen()

    /** Set the identity token; null for none. */
    public fun setIdentityToken(token: String?): Unit = identityTokenHeld.set(token)

    // The knowledge bases.

    /** Register a knowledge base that a sign-in reached, keep its tokens, and make it the active one. Returns once its session is up, or known not to be. */
    public suspend fun addKb(kb: NewKnowledgeBase, session: StoredSession): KnowledgeBase {
        val added = KnowledgeBase(UUID.randomUUID().toString(), kb.label, kb.endpoint, kb.did, kb.lastRead)
        storeSession(storage, added.id, session)
        synchronized(lock) { putKbs(kbsHeld.value + added) }
        setActive(added.id)
        return added
    }

    /** `addKb`, for Java. */
    public fun addKbFuture(kb: NewKnowledgeBase, session: StoredSession): CompletableFuture<KnowledgeBase> = scope.futureOf { addKb(kb, session) }

    /**
     * Forget a knowledge base: its entry, its tokens, what was open in it and
     * where the person was. The issuer is told its tokens are forgotten, so
     * its refresh token is good for nothing, as a sign-out tells it, in the
     * background: the removal waits on no issuer, and one that refuses or
     * does not answer changes nothing. If it is active, its session is closed. Then, as
     * forgetting a saved sign-in does, what a client kept there for the person
     * the sign-in named is deleted: after the session closed, so nothing it
     * wrote as it closed is left. If it was active, the first of the others
     * becomes active. A sign-in stored for an id it holds no entry of is
     * forgotten and revoked too, so no credential stays stored for want of an entry.
     * Throws `UnknownKbError` for an id it holds no entry of and no sign-in is
     * stored for, and changes nothing: the id names nothing to forget.
     */
    public suspend fun removeKb(kbId: String) {
        forgettable(kbId)
        val wasActive = activeKbIdHeld.value == kbId
        val rest = replaceSignIn(storage, kbId, null) { stored ->
            // As a sign-out does: forgetting waits on no issuer.
            if (stored != null) scope.launch { factory.revoke(stored) }
            forgetOpenOf(kbId)
            if (wasActive) takeSession()?.end()
            synchronized(lock) { kbsHeld.value.filter { it.id != kbId }.also(::putKbs) }
        }
        if (wasActive) setActive(rest.firstOrNull()?.id)
    }

    /** `removeKb`, for Java. */
    public fun removeKbFuture(kbId: String): CompletableFuture<Unit> = scope.futureOf { removeKb(kbId) }

    /** Write what a knowledge base last said of itself onto its entry: a label, and a last read, each unless it is null. Its endpoint is not changed in place, and its did is never changed. */
    @JvmOverloads
    public fun updateKb(kbId: String, label: String? = null, lastRead: KbRead? = null): Unit = synchronized(lock) {
        putKbs(kbsHeld.value.map { if (it.id != kbId) it else it.copy(label = label ?: it.label, lastRead = lastRead ?: it.lastRead) })
    }

    /** What the credential stored for a knowledge base says, read without asking anyone. */
    public fun kbSessionStatus(kbId: String): KbSessionStatus {
        val stored = storedSession(storage, kbId) ?: return KbSessionStatus.SignedOut
        return if (isTokenExpired(stored.access.value, System.currentTimeMillis() / 1000.0)) KbSessionStatus.Expired else KbSessionStatus.Authenticated
    }

    /**
     * Make a knowledge base the active one, or none. Returns once its session
     * is up, or once it is known there will be none. Throws `UnknownKbError`
     * for an id the registry holds no entry of, and changes nothing: only a
     * sign-in adds an entry.
     */
    public suspend fun setActiveKb(kbId: String?) {
        if (kbId != null) held(kbId)
        setActive(kbId)
    }

    /** `setActiveKb`, for Java. */
    public fun setActiveKbFuture(kbId: String?): CompletableFuture<Unit> = scope.futureOf { setActiveKb(kbId) }

    /**
     * Keep new tokens for a registered knowledge base and bring its session up
     * on them. A session it already had is closed and replaced. The new
     * sign-in names nobody until its gateway names them, so, as forgetting a
     * saved sign-in does, what a client kept there for the person the replaced
     * one named is deleted: after the session it already had closed, so
     * nothing it wrote as it closed is left. Throws `UnknownKbError` for an id
     * the registry holds no entry of, and keeps nothing.
     */
    public suspend fun signIn(kbId: String, session: StoredSession) {
        if (closing) return
        held(kbId)
        // A session it already has is on the old tokens: it is closed, and the one built next reads the new ones.
        replaceSignIn(storage, kbId, session) { if (activeKbIdHeld.value == kbId) takeSession()?.end() }
        setActive(kbId)
    }

    /** `signIn`, for Java. */
    public fun signInFuture(kbId: String, session: StoredSession): CompletableFuture<Unit> = scope.futureOf { signIn(kbId, session) }

    /**
     * The registry's half of a sign-in: land it on the entry, among those at
     * its address, whose did the knowledge base reported, or on a new entry,
     * and make it active. Throws `IllegalArgumentException` for a description
     * whose domain no did can hold, and nothing is registered.
     */
    public suspend fun signedIn(signedIn: SignedIn): SignInOutcome {
        val did = kbDid(signedIn.description.domain)
        val label = signedIn.description.name
        val lastRead = readNow(signedIn.description)
        val kbs = kbsHeld.value
        val atAddress = kbs.filter { samePlace(it.endpoint, signedIn.endpoint) }
        // An address with several entries singles out no belief of its own.
        val believed = when {
            signedIn.kbId != null -> kbs.firstOrNull { it.id == signedIn.kbId }
            atAddress.size == 1 -> atAddress.single()
            else -> null
        }
        val expected = when {
            signedIn.expectedDid != null -> Expected(signedIn.expectedDid, signedIn.expectedName)
            believed != null -> Expected(believed.did, believed.label)
            else -> null
        }
        val answered = atAddress.firstOrNull { it.did == did }
        if (answered != null) {
            updateKb(answered.id, label, lastRead)
            val landed = kbsHeld.value.first { it.id == answered.id }
            signIn(answered.id, signedIn.session)
            return SignInOutcome(landed, expected)
        }
        val added = addKb(NewKnowledgeBase(label, signedIn.endpoint, did, lastRead), signedIn.session)
        return SignInOutcome(added, expected)
    }

    /** `signedIn`, for Java. */
    public fun signedInFuture(signedIn: SignedIn): CompletableFuture<SignInOutcome> = scope.futureOf { signedIn(signedIn) }

    /**
     * Sign out of a knowledge base: its tokens are forgotten, and the issuer is
     * told so its refresh token is good for nothing. If it is active, its
     * session is closed. Then, as forgetting a saved sign-in does, what a
     * client kept there for the person the sign-in named, its queries and its
     * stream's places, is deleted: after the session closed, so nothing it
     * wrote as it closed is left. The entry stays. A sign-in stored for an id
     * it holds no entry of is forgotten and revoked too, so no credential
     * stays stored for want of an entry. Throws `UnknownKbError` for an id it
     * holds no entry of and no sign-in is stored for, and changes nothing: the
     * id names nothing to forget.
     */
    public suspend fun signOut(kbId: String) {
        if (closing) return
        forgettable(kbId)
        replaceSignIn(storage, kbId, null) { stored ->
            // The sign-out is the local act: an issuer that cannot be reached does not keep anyone in a session they asked to end.
            if (stored != null) scope.launch { factory.revoke(stored) }
            // Said again, so whoever shows each knowledge base's status reads it anew.
            synchronized(lock) { kbsHeld.raise(kbsHeld.value) }
            if (activeKbIdHeld.value == kbId) takeSession()?.end()
        }
    }

    /** `signOut`, for Java. */
    public fun signOutFuture(kbId: String): CompletableFuture<Unit> = scope.futureOf { signOut(kbId) }

    // What is open.

    /** Open a resource in the active knowledge base. One open already takes its name, and its media type and storage URI unless each is null. Nothing is opened while it has no live session. */
    @JvmOverloads
    @JvmExposeBoxed
    public fun addOpenResource(resourceId: ResourceId, name: String, mediaType: String? = null, storageUri: String? = null): Unit = changeOpen { tabs ->
        val at = tabs.indexOfFirst { it.id == resourceId }
        if (at >= 0) {
            tabs.toMutableList().also { it[at] = it[at].copy(name = name, mediaType = mediaType ?: it[at].mediaType, storageUri = storageUri ?: it[at].storageUri) }
        } else {
            // After the last place taken, not the count: a place freed by a removal is not handed out twice.
            tabs + OpenResource(resourceId, name, System.currentTimeMillis(), tabs.maxOfOrNull { it.order + 1 } ?: 0L, mediaType, storageUri)
        }
    }

    /** Close a resource in the active knowledge base. */
    @JvmExposeBoxed
    public fun removeOpenResource(resourceId: ResourceId): Unit = changeOpen { tabs -> tabs.filter { it.id != resourceId } }

    /** Give an open resource of the active knowledge base a name. */
    @JvmExposeBoxed
    public fun updateOpenResourceName(resourceId: ResourceId, name: String): Unit = changeOpen { tabs -> tabs.map { if (it.id == resourceId) it.copy(name = name) else it } }

    /** Move the open resource at one place in the shown list to another. A place that is not in the list moves nothing. */
    public fun reorderOpenResources(from: Int, to: Int): Unit = changeOpen { tabs ->
        if (from !in tabs.indices || to !in tabs.indices) {
            tabs
        } else {
            sortOpenResources(tabs).toMutableList().apply { add(to, removeAt(from)) }.mapIndexed { place, tab -> tab.copy(order = place.toLong()) }
        }
    }

    /** Record the resource a person is looking at, in the active knowledge base. Nothing is recorded while it has no live session. */
    @JvmExposeBoxed
    public fun setLastViewedResource(resourceId: ResourceId): Unit = synchronized(lock) {
        val kbId = liveKbId() ?: return
        changeViewed { it + (kbId to resourceId) }
    }

    /**
     * Ask the active knowledge base to describe itself again, and say what it
     * answered. Asking is not activating: an answer as the entry is recorded on
     * it, and a different knowledge base answering is reported. Nothing is
     * voided and nothing raised.
     */
    public suspend fun readActiveKb(): KbReadVerdict {
        val session = activeSessionHeld.value ?: return NO_VERDICT
        val kbId = activeKbIdHeld.value ?: return NO_VERDICT
        return readKb(session, kbId)
    }

    /** `readActiveKb`, for Java. */
    public fun readActiveKbFuture(): CompletableFuture<KbReadVerdict> = scope.futureOf { readActiveKb() }

    /**
     * End the registry: its session is closed, its client first, and its
     * errors are read to their end, so what its client's closing flush meets
     * is said on the registry's errors before they end; then what it runs in
     * the background is ended, and everything it holds ends. It returns once
     * that work has stopped, and throws the first failure of any of it:
     * bringing up the session it began with, or one another context's writes
     * called for, and the checks a session's arrival starts. What closing
     * ended is no failure. Called from within that work, it does not wait for the work to stop,
     * which would never happen. Closing twice is closing once.
     */
    override fun close() {
        synchronized(lock) {
            if (closing) return
            closing = true
        }
        val taken = takeSession()
        listening?.close()
        taken?.close()
        if (!inside.get()) taken?.reading?.let(::waitFor)
        scope.cancel()
        if (!inside.get()) waitFor(scope.coroutineContext.job)
        failures.close()
        for (held in listOf(kbsHeld, activeKbIdHeld, activeSessionHeld, activeSignalsHeld, activatingHeld, openResourcesHeld, lastViewedHeld, identityTokenHeld)) held.end()
        bus.destroy()
        val failed = synchronized(lock) { taskFailure }
        if (failed != null) throw failed
    }

    // Within.

    /** Run `work` for as long as the registry lives: closing ends it, waits for it to stop, and throws what it failed with. */
    private fun spawn(work: suspend () -> Unit) {
        scope.launch {
            try {
                work()
            } catch (cancelled: CancellationException) {
                throw cancelled
            } catch (failure: Throwable) {
                synchronized(lock) { if (taskFailure == null) taskFailure = failure }
            }
        }
    }

    /** Refuse an id the registry holds no entry of: an id is all it is given, and an entry is an address and a session, which only a sign-in brings. */
    private fun held(kbId: String) {
        if (kbsHeld.value.none { it.id == kbId }) throw UnknownKbError(kbId)
    }

    /** Refuse an id the registry holds no entry of and no sign-in is stored for: forgetting it would forget nothing, so the call is its caller's mistake. */
    private fun forgettable(kbId: String) {
        if (kbsHeld.value.none { it.id == kbId } && storage.get(sessionKey(kbId)) == null) throw UnknownKbError(kbId)
    }

    private fun putKbs(kbs: List<KnowledgeBase>) {
        if (closing) return
        saveKnowledgeBases(storage, kbs)
        kbsHeld.raise(kbs)
    }

    private fun putActiveId(kbId: String?) {
        if (closing) return
        if (kbId == null) storage.delete(ACTIVE_KEY) else storage.set(ACTIVE_KEY, kbId)
        activeKbIdHeld.set(kbId)
    }

    // The active session.

    /** Take the live session out: its readers see none, and what is open is shown no more. Whoever takes it closes it. */
    private fun takeSession(): Live? = synchronized(lock) {
        val taken = live ?: return null
        live = null
        activeSessionHeld.set(null)
        activeSignalsHeld.set(null)
        project()
        taken
    }

    /** Put a session that is up as the live one: the signals first, since its arrival's checks say a conflict through them. A session is put once, so what is open is checked once per session. */
    private fun putSession(live: Live) {
        synchronized(lock) {
            this.live = live
            activeSignalsHeld.set(live.signals)
            activeSessionHeld.set(live.opened.session)
            project()
        }
        spawn { checkOpenResources(live.opened.session) }
    }

    private suspend fun setActive(kbId: String?) {
        if (closing) return
        val previous = activeKbIdHeld.value
        if (kbId == previous && activeSessionHeld.value != null) return
        // Said at once: what is meant now is `kbId`, and no session is live. An activation that waited reads this to learn it was overtaken.
        if (previous != kbId) synchronized(lock) { putActiveId(kbId) }
        val taken = takeSession()
        activating(+1)
        try {
            turn.withLock {
                taken?.close()
                if (!closing && activeKbIdHeld.value == kbId) {
                    // One left live by whoever had the turn before.
                    takeSession()?.close()
                    if (kbId != null) activate(kbId)
                }
            }
        } finally {
            activating(-1)
        }
    }

    /** `setActive`, run in the background: under way from now, not from when it runs, so nobody takes it for none being under way. */
    private fun activateInBackground(kbId: String?) {
        activating(+1)
        spawn {
            try {
                setActive(kbId)
            } finally {
                activating(-1)
            }
        }
    }

    private fun activating(change: Int): Unit = synchronized(lock) {
        activations += change
        activatingHeld.set(activations > 0)
    }

    private suspend fun activate(kbId: String) {
        val kb = kbsHeld.value.firstOrNull { it.id == kbId } ?: return
        // The signals exist before the session does: the session says it is over through them, and may be over before it is ready.
        val signals = SessionSignals()
        val opened = try {
            // Built on the registry's own context, whoever asked.
            withContext(context) { factory.session(SessionFactoryOptions(kb, storage, signals)) }
        } catch (refused: XynologError) {
            if (!closing) failed(constructFailed(refused, kb.id))
            signals.close()
            return
        }
        // Read from the moment it is handed back, before it is ready: the first reader, so what it said at its start is read too.
        val heard = opened.session.errors()
        val live = Live(opened, signals, scope.launch { route(heard, signals) })
        try {
            opened.session.ready()
        } catch (ended: Throwable) {
            live.close()
            throw ended
        }
        if (closing || activeKbIdHeld.value != kbId) {
            live.close()
            return
        }
        putSession(live)
    }

    private fun failed(error: SessionError) {
        failures.deliver(error)
    }

    /**
     * Read a session's errors, as their one reader, until they end: each of
     * the session's own is said on the registry's errors. A refusal for lack
     * of permission has no remedy, and is said through the session's signals.
     * Every other failure of its transport is left alone, a refusal for want
     * of a valid token among them: the transport that met it renews the token
     * it sent.
     */
    private suspend fun route(heard: Events<SessionSaid>, signals: SessionSignals) = heard.use {
        it.collect { error ->
            when (error) {
                is SessionError -> failed(error)
                is TransportError -> if (error.reason == TransportErrorCode.Forbidden) signals.notifyPermissionDenied(error.message)
            }
        }
    }

    // What is shown.

    /** The id of the active knowledge base when it has a live session; null otherwise. */
    private fun liveKbId(): String? = if (activeSessionHeld.value == null) null else activeKbIdHeld.value

    /** Show what is open, and where the person was, in the active knowledge base: only while it has a live session. Called under the lock. */
    private fun project() {
        val kbId = liveKbId()
        if (kbId == null) {
            openResourcesHeld.set(emptyList())
            lastViewedHeld.set(null)
            return
        }
        openResourcesHeld.set(sortOpenResources(openByKb[kbId].orEmpty()))
        lastViewedHeld.set(viewedByKb[kbId])
    }

    /** Change what is open in the active knowledge base, against what the storage holds, as one step. */
    private fun changeOpen(change: (List<OpenResource>) -> List<OpenResource>): Unit = synchronized(lock) {
        val kbId = liveKbId() ?: return
        changeOpenOf(kbId, change)
        project()
    }

    private fun changeOpenOf(kbId: String, change: (List<OpenResource>) -> List<OpenResource>) {
        var committed = openByKb
        storage.update(OPEN_RESOURCES_BY_KB_KEY) { stored ->
            val byKb = openByKbOf(stored).orEmpty().toMutableMap()
            byKb[kbId] = change(byKb[kbId].orEmpty())
            committed = byKb
            wireText(OPEN_BY_KB, byKb)
        }
        openByKb = committed
    }

    /** Change where the person was in each knowledge base, against what the storage holds, as one step. Called under the lock. */
    private fun changeViewed(change: (Map<String, ResourceId>) -> Map<String, ResourceId>) {
        var committed = viewedByKb
        storage.update(LAST_VIEWED_RESOURCE_BY_KB_KEY) { stored ->
            change(storedAs(VIEWED_BY_KB, stored).orEmpty()).also { committed = it }.let { wireText(VIEWED_BY_KB, it) }
        }
        viewedByKb = committed
        project()
    }

    /** Forget what was open in a knowledge base, and where the person was. */
    private fun forgetOpenOf(kbId: String): Unit = synchronized(lock) {
        var committed = openByKb
        storage.update(OPEN_RESOURCES_BY_KB_KEY) { stored ->
            (openByKbOf(stored).orEmpty() - kbId).also { committed = it }.let { wireText(OPEN_BY_KB, it) }
        }
        openByKb = committed
        changeViewed { it - kbId }
    }

    /**
     * Another context wrote one of the keys the registry keeps
     * (protocol/specs/src/session/registry-cases.json, WRITTEN ELSEWHERE). Read
     * on the registry's own threads, not the writer's, and from what the
     * storage holds then, not what was written: the other context writes each
     * key in an order of its own, and a change made here meanwhile is not put
     * back. Which knowledge base is active is the registry's own, so another
     * context's `activeKey` is not heard, nor the sign-ins of knowledge bases
     * not active here.
     */
    private fun writtenElsewhere(key: String) {
        val heard = key == KNOWLEDGE_BASES_KEY || key == OPEN_RESOURCES_BY_KB_KEY || key == LAST_VIEWED_RESOURCE_BY_KB_KEY || kbOfSessionKey(key) != null
        if (closing || !heard) return
        scope.launch {
            val ended = synchronized(lock) {
                if (closing) return@launch
                val active = activeKbIdHeld.value
                when {
                    key == KNOWLEDGE_BASES_KEY -> knowledgeBasesWrittenElsewhere()
                    active != null && key == sessionKey(active) -> return@synchronized activeSignInWrittenElsewhere(active)
                    // What does not read as what the key keeps, or a deletion, leaves what is held as it is.
                    key == OPEN_RESOURCES_BY_KB_KEY -> openByKbOf(storage.get(key))?.let { openByKb = it }
                    key == LAST_VIEWED_RESOURCE_BY_KB_KEY -> storedAs(VIEWED_BY_KB, storage.get(key))?.let { viewedByKb = it }
                }
                project()
                null
            }
            ended?.end()
        }
    }

    /**
     * Another context wrote the knowledge bases: hold what the storage holds,
     * writing nothing back. When the active one is gone from them, the first
     * left is activated, or none, as a removal here does; its sign-in and what
     * was open in it the other context forgot. Called under the lock.
     */
    private fun knowledgeBasesWrittenElsewhere() {
        val kbs = loadKnowledgeBases(storage)
        kbsHeld.raise(kbs)
        val active = activeKbIdHeld.value
        if (active != null && kbs.none { it.id == active }) activateInBackground(kbs.firstOrNull()?.id)
    }

    /**
     * Another context wrote the active knowledge base's sign-in. Deleted, its
     * session is taken out, for the caller to end, and the knowledge base stays
     * active with none, as a sign-out here leaves it; what was kept for its
     * person the other context forgot. Stored while no session of it is held or
     * being made, a session is brought up over it. Written anew under a
     * session, the session goes on: its client follows its own sign-in. Called
     * under the lock.
     */
    private fun activeSignInWrittenElsewhere(kbId: String): Live? {
        if (storage.get(sessionKey(kbId)) == null) return takeSession()
        if (live == null && activations == 0) activateInBackground(kbId)
        return null
    }

    // The checks a session's arrival starts.

    private fun isLive(session: XynologSession): Boolean = !closing && activeSessionHeld.value?.id == session.id

    private suspend fun checkOpenResources(session: XynologSession) {
        // The session's own knowledge base: by the time this runs, another may be the active one.
        val kbId = session.kb.id
        // Who it is, first: if a different knowledge base is answering, every answer about a resource would be an answer to a question asked of the wrong one.
        val verdict = readKb(session, kbId)
        if (verdict is KbReadVerdictConflict) {
            // The read was of this session's knowledge base: what it voids is the active one's, so only while this is still the active one.
            if (isLive(session)) voidForConflict(kbId, verdict.observedDid)
            return
        }
        // What the storage holds, not what is in memory: another context may have opened a resource before this session came up.
        val waiting = openByKbOf(storage.get(OPEN_RESOURCES_BY_KB_KEY))?.get(kbId).orEmpty().map { it.id }
        if (waiting.isEmpty()) return
        val lanes = Semaphore(Timings.CHECKS_AT_ONCE_COUNT.toInt())
        val checks = coroutineScope { waiting.map { id -> async { lanes.withPermit { id to checked(session, id) } } }.awaitAll() }.toMap()
        synchronized(lock) {
            if (isLive(session) && liveKbId() == kbId) {
                changeOpenOf(kbId) { applyTabChecks(it, checks) }
                project()
            }
        }
    }

    /**
     * Ask the knowledge base to describe itself, against the entry it is asked
     * as. If it is the one the entry says, its name and branch are recorded on
     * the entry; otherwise nothing is recorded. A did that differs says a
     * different knowledge base answered; one that matches says nothing about
     * what is in it, which is each resource's own check.
     */
    private suspend fun readKb(session: XynologSession, kbId: String): KbReadVerdict {
        val entry = kbsHeld.value.firstOrNull { it.id == kbId } ?: return NO_VERDICT
        val description = try {
            session.client.browse.kb()
        } catch (_: XynologError) {
            return NO_VERDICT
        }
        val observed = try {
            kbDid(description.domain)
        } catch (_: IllegalArgumentException) {
            // A domain no did can hold: a knowledge base that could not say who it is.
            return NO_VERDICT
        }
        if (observed != entry.did) return KbReadVerdictConflict(observedDid = observed, observedName = description.name)
        if (closing) return NO_VERDICT
        updateKb(kbId, description.name, readNow(description))
        return KbReadVerdictRecorded()
    }

    /** A different knowledge base answered for the active entry: what claims to be about its contents is voided, both at once, and the conflict is raised. Registering the one that answered is a person's act. */
    private fun voidForConflict(kbId: String, observedDid: KbDid) {
        val signals = synchronized(lock) {
            val entry = kbsHeld.value.firstOrNull { it.id == kbId } ?: return
            changeOpenOf(kbId) { emptyList() }
            changeViewed { it - kbId }
            activeSignalsHeld.value?.let { it to entry.did }
        } ?: return
        signals.first.notifyKbIdentityConflict(KbIdentityConflict(signals.second, observedDid))
    }
}
