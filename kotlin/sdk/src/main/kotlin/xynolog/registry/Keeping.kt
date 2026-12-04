package xynolog.registry

import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.json.JsonArray
import xynolog.bus.faultIn
import xynolog.bus.readOf
import xynolog.signin.SignInKept
import xynolog.storage.SessionStorage
import xynolog.types.AccessToken
import xynolog.types.KnowledgeBase
import xynolog.types.StoredSession
import xynolog.types.jsonOf
import xynolog.types.wireJson
import xynolog.types.wireText

/** A stored value as a session; null when it is no session, as the table holds it. */
private fun sessionIn(stored: String): StoredSession? {
    if (faultIn(StoredSession.serializer().descriptor, stored) != null) return null
    return try {
        wireJson.decodeFromJsonElement(StoredSession.serializer(), jsonOf(stored))
    } catch (_: IllegalArgumentException) {
        null
    }
}

private fun writtenOf(session: StoredSession): String = wireText(StoredSession.serializer(), session)

/** The session stored for a knowledge base; null when none is, or what is stored lacks a member a session has. */
public fun storedSession(storage: SessionStorage, kbId: String): StoredSession? = storage.get(sessionKey(kbId))?.let(::sessionIn)

/**
 * Store a new sign-in as a knowledge base's session, in place of what was
 * stored. A new sign-in names nobody until its gateway names them, so the one
 * it replaces is forgotten: what a client kept there for the person that one
 * named is deleted, as forgetting a saved sign-in does, even when the new one
 * turns out to be theirs.
 */
public fun storeSession(storage: SessionStorage, kbId: String, session: StoredSession): Unit = replaceSignIn(storage, kbId, session) {}

/**
 * Forget a knowledge base's stored session: it is deleted, and, as forgetting
 * a saved sign-in does, so is what a client kept there for the person it
 * named.
 */
public fun clearStoredSession(storage: SessionStorage, kbId: String): Unit = replaceSignIn(storage, kbId, null) {}

/**
 * Put `signIn` in place of the sign-in stored for knowledge base `kbId`, or
 * nothing for null, as one step; `between` is done with the sign-in replaced
 * (null when nothing was stored), and then what was kept there for the person
 * it named is deleted. What `between` closes has closed before anything is
 * deleted. Gives what `between` gave. A renewal replaces no sign-in: it keeps
 * the person, and deletes nothing.
 */
internal inline fun <T> replaceSignIn(storage: SessionStorage, kbId: String, signIn: StoredSession?, between: (StoredSession?) -> T): T {
    val replaced = swapSignIn(storage, kbId, signIn)
    val done = between(replaced)
    replaced?.personKey?.let { forgetKept(storage, kbId, it) }
    return done
}

/** Put `signIn` in place of the sign-in stored for knowledge base `kbId`, or nothing for null, as one step. Gives the sign-in replaced; null when nothing was stored. */
internal fun swapSignIn(storage: SessionStorage, kbId: String, signIn: StoredSession?): StoredSession? {
    var replaced: StoredSession? = null
    storage.update(sessionKey(kbId)) { stored ->
        replaced = stored?.let(::sessionIn)
        signIn?.let(::writtenOf)
    }
    return replaced
}

/**
 * The registered knowledge bases. Each entry is read on its own, and one that
 * is not a knowledge base with a did is dropped: whoever it was is registered
 * again. What an entry holds beyond a knowledge base's members is not read.
 */
public fun loadKnowledgeBases(storage: SessionStorage): List<KnowledgeBase> {
    val stored = storage.get(KNOWLEDGE_BASES_KEY) ?: return emptyList()
    val entries = try {
        jsonOf(stored) as? JsonArray
    } catch (_: IllegalArgumentException) {
        null
    } ?: return emptyList()
    return entries.mapNotNull { entry ->
        val read = readOf(KnowledgeBase.serializer().descriptor, entry)
        if (read.fault != null) return@mapNotNull null
        try {
            wireJson.decodeFromJsonElement(KnowledgeBase.serializer(), read.value)
        } catch (_: IllegalArgumentException) {
            null
        }
    }
}

/** Store the registered knowledge bases, in place of what was stored. */
public fun saveKnowledgeBases(storage: SessionStorage, kbs: List<KnowledgeBase>): Unit =
    storage.set(KNOWLEDGE_BASES_KEY, wireText(ListSerializer(KnowledgeBase.serializer()), kbs))

/** A knowledge base's sign-in, kept where a registry keeps it. */
private class KeptIn(private val storage: SessionStorage, private val kbId: String) : SignInKept {
    override suspend fun held(): StoredSession? = storedSession(storage, kbId)

    override suspend fun keep(signIn: StoredSession): Unit = storeSession(storage, kbId, signIn)

    override suspend fun renewed(read: StoredSession, access: String, refresh: String): String? {
        var current: String? = null
        storage.update(sessionKey(kbId)) { stored ->
            val session = stored?.let(::sessionIn)
            when {
                session == null -> {
                    current = null
                    stored
                }
                // Renewed some other way meanwhile: that stands.
                session.access != read.access || session.refresh != read.refresh -> {
                    current = session.access.value
                    stored
                }
                else -> {
                    current = access
                    writtenOf(session.copy(access = AccessToken(access), refresh = refresh))
                }
            }
        }
        return current
    }

    override suspend fun forget(): Unit = clearStoredSession(storage, kbId)

    override suspend fun recordPersonKey(access: String, personKey: String): Boolean {
        var recorded = false
        storage.update(sessionKey(kbId)) { stored ->
            val session = stored?.let(::sessionIn)
            when {
                session == null || session.access.value != access -> {
                    recorded = false
                    stored
                }
                session.personKey == null -> {
                    recorded = true
                    writtenOf(session.copy(personKey = personKey))
                }
                else -> {
                    recorded = session.personKey == personKey
                    stored
                }
            }
        }
        return recorded
    }
}

/**
 * A knowledge base's sign-in as a session keeps it, in a registry's storage,
 * under `sessionKey(kbId)`. A renewal is written as one step against what is
 * stored then, so one made meanwhile by another session or context stands.
 * Forgetting it, as forgetting any saved sign-in, deletes what was kept in
 * `storage` of the knowledge base for the person it named, and so does
 * keeping a new sign-in in its place.
 */
public fun keptIn(storage: SessionStorage, kbId: String): SignInKept = KeptIn(storage, kbId)
