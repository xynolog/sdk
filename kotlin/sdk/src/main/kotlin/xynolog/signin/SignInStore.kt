@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.signin

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import xynolog.bus.readOf
import xynolog.errors.SignInError
import xynolog.errors.SignInErrorCode
import xynolog.session.textClaim
import xynolog.session.tokenExpiry
import xynolog.types.AccessToken
import xynolog.types.SignIn
import xynolog.types.StoredSession
import xynolog.types.numbered
import xynolog.types.wireJson
import java.nio.file.FileSystems
import java.nio.file.Files
import java.nio.file.NoSuchFileException
import java.nio.file.Path
import java.nio.file.StandardCopyOption
import java.nio.file.StandardOpenOption
import java.nio.file.attribute.PosixFilePermissions
import java.time.Instant
import java.time.format.DateTimeFormatter
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.locks.ReentrantLock
import kotlin.concurrent.withLock

/**
 * `value` as the document is laid out, as every SDK writes it: two spaces to a
 * level beyond `indent`, each member and each item on a line of its own, a
 * member as `"name": value`, an object's members in the order of their names
 * by UTF-16 code unit at every depth (RFC 8785's order, which is a [String]'s
 * own), `{}` and `[]` when empty, a string as the wire writes one, and a number
 * as the wire's writer writes it ([numbered]).
 */
private fun laidOut(value: JsonElement, indent: String): String {
    val inner = "$indent  "
    return when (value) {
        is JsonObject -> if (value.isEmpty()) "{}" else value.keys.sorted().joinToString(",\n", "{\n", "\n$indent}") { "$inner${JsonPrimitive(it)}: ${laidOut(value.getValue(it), inner)}" }
        is JsonArray -> if (value.isEmpty()) "[]" else value.joinToString(",\n", "[\n", "\n$indent]") { "$inner${laidOut(it, inner)}" }
        is JsonPrimitive -> numbered(value).toString()
    }
}

/** Whether this system's files have POSIX permissions, so a credential's file is made readable by its owner alone. */
private val posix = "posix" in FileSystems.getDefault().supportedFileAttributeViews()

/**
 * One change at a time from this process, by the lock file's path: the file
 * lock is between processes, and two holds of one process on one file do not
 * exclude each other on every system.
 */
private val turns = ConcurrentHashMap<Path, ReentrantLock>()

/** A time as RFC 3339 in UTC, to the second. */
private fun rfc3339(seconds: Double): String = DateTimeFormatter.ISO_INSTANT.format(Instant.ofEpochSecond(seconds.toLong()))

private fun now(): Double = System.currentTimeMillis() / 1000.0

/**
 * The sign-in store in the file at `path`: `FILE_NAME` in `stateDir` for the
 * launcher's (protocol/specs/src/sign-in-store/README.md). Every change is a read, a
 * change and a write under the lock every writer takes, and the write is made
 * beside the file and renamed over it, so no reader sees half a document and
 * no credential is left in a stray file. Under the lock, the file's directory
 * is kept to its owner, as the launcher keeps its state home: the mode, and on
 * Windows the access list, which what is made in it inherits, that
 * protocol/specs/src/sign-in-store/owner-only.json states.
 */
public class SignInStore(path: Path) {
    private val path: Path = path.toAbsolutePath().normalize()
    private val lock: Path = this.path.resolveSibling(LOCK_NAME)

    /** Where the sign-in of the stack `key` is kept. */
    public fun entry(key: String): SignInKept = Entry(this, key)

    /**
     * The document as it is now. A file that is not there holds nothing. A
     * file that is no document is no store, and its read throws a
     * [SerializationException]: one that is not JSON, one that holds no JSON
     * object, and one that holds, anywhere, a number no double holds (`1e400`).
     */
    public fun read(): JsonObject {
        val text = try {
            Files.readString(path)
        } catch (_: NoSuchFileException) {
            return JsonObject(emptyMap())
        }
        val document = Json.parseToJsonElement(text) as? JsonObject ?: throw SerializationException("$path holds no JSON object")
        // The number writer refuses a number no double holds.
        try {
            numbered(document)
        } catch (refused: SerializationException) {
            throw SerializationException("$path holds a number no double holds", refused)
        }
        return document
    }

    /** Change the document as one step: read it, change it, and write it when `change` says it changed. */
    public fun change(change: (MutableMap<String, JsonElement>) -> Boolean) {
        Files.createDirectories(path.parent)
        turns.computeIfAbsent(lock) { ReentrantLock() }.withLock {
            if (Files.notExists(lock)) made(lock)
            StoreLock.hold(lock).use {
                // Under the lock: setting the list hands it down to the file, and another writer renaming over the file at
                // that moment would be refused.
                ownerOnly(path.parent)
                val document = read().toMutableMap()
                if (change(document)) write(JsonObject(document))
            }
        }
    }

    /** A directory kept to its owner, with everything made in it from then on, as the launcher keeps its state home. */
    private fun ownerOnly(directory: Path) {
        if (posix) {
            Files.setPosixFilePermissions(directory, PosixFilePermissions.fromString(OWNER_ONLY_DIRECTORY_PERMISSIONS))
        } else if (thisSystem() == xynolog.types.System.Windows) {
            OwnerOnly.keep(directory)
        }
    }

    /** A file made readable and writable by its owner alone, where the system says who may. */
    private fun made(file: Path) {
        if (posix) {
            Files.newByteChannel(
                file,
                setOf(StandardOpenOption.CREATE, StandardOpenOption.WRITE),
                PosixFilePermissions.asFileAttribute(PosixFilePermissions.fromString(OWNER_ONLY_FILE_PERMISSIONS)),
            ).close()
        } else {
            Files.newByteChannel(file, StandardOpenOption.CREATE, StandardOpenOption.WRITE).close()
        }
    }

    private fun write(document: JsonObject) {
        val beside = path.resolveSibling("${path.fileName}.tmp")
        try {
            Files.deleteIfExists(beside)
            made(beside)
            Files.writeString(beside, laidOut(document, "") + "\n", StandardOpenOption.TRUNCATE_EXISTING)
            Files.move(beside, path, StandardCopyOption.ATOMIC_MOVE, StandardCopyOption.REPLACE_EXISTING)
        } catch (error: Throwable) {
            Files.deleteIfExists(beside)
            throw error
        }
    }
}

/** A member of the document as a sign-in. One with a fault as the table holds a sign-in to (an empty token, a member it lacks) is none. */
private fun signInOf(entry: JsonElement?): SignIn? {
    if (entry == null) return null
    val read = readOf(SignIn.serializer().descriptor, entry)
    if (read.fault != null) return null
    return try {
        wireJson.decodeFromJsonElement(SignIn.serializer(), read.value)
    } catch (_: IllegalArgumentException) {
        null
    }
}

/** One stack's sign-in, in the store's file. Its file is read and written off the caller's thread. */
private class Entry(private val store: SignInStore, private val key: String) : SignInKept {
    private fun heldNow(): StoredSession? {
        val entry = signInOf(store.read()[key])
        // A sign-in with no refresh token is none: a session that cannot be renewed does not outlive its first access token.
        val refresh = entry?.refreshToken?.takeIf { it.isNotEmpty() } ?: return null
        return StoredSession(AccessToken(entry.token), refresh, SCRIPT_CLIENT_ID, entry.tokenEndpoint, entry.revocationEndpoint, null)
    }

    /** The entry a renewal leaves: who signed in, at which issuer and where it is renewed stay as the sign-in learned them. */
    private fun written(before: SignIn, access: String, refresh: String): JsonElement = wireJson.encodeToJsonElement(
        SignIn.serializer(),
        SignIn(
            token = access,
            refreshToken = refresh,
            email = before.email,
            obtainedAt = rfc3339(now()),
            expiresAt = tokenExpiry(access)?.let(::rfc3339),
            issuer = before.issuer,
            tokenEndpoint = before.tokenEndpoint,
            revocationEndpoint = before.revocationEndpoint,
        ),
    )

    override suspend fun held(): StoredSession? = withContext(Dispatchers.IO) { heldNow() }

    override suspend fun keep(signIn: StoredSession) {
        require(signIn.clientId == SCRIPT_CLIENT_ID) {
            "the sign-in store keeps what the client $SCRIPT_CLIENT_ID was issued, and this was issued to ${signIn.clientId}"
        }
        // A gateway admits no token from an issuer it does not trust: a token that names no issuer is no sign-in.
        val issuer = textClaim(signIn.access.value, "iss")
            ?: throw SignInError(SignInErrorCode.Exchange, "The sign-in to $key was not kept: its access token names no issuer")
        val learned = SignIn(
            token = signIn.access.value,
            email = textClaim(signIn.access.value, "email"),
            obtainedAt = rfc3339(now()),
            issuer = issuer,
            tokenEndpoint = signIn.tokenEndpoint,
            revocationEndpoint = signIn.revocationEndpoint,
        )
        withContext(Dispatchers.IO) {
            store.change { document ->
                document[key] = written(learned, signIn.access.value, signIn.refresh)
                true
            }
        }
    }

    override suspend fun renewed(read: StoredSession, access: String, refresh: String): String? = withContext(Dispatchers.IO) {
        var given: String? = null
        store.change { document ->
            val before = signInOf(document[key]) ?: return@change false
            // Another program renewed, or signed in again, while this renewal's grant was in flight: its tokens stand.
            // The refresh token alone does not tell, since an issuer that rotates none leaves it as it was.
            if (before.token != read.access.value || before.refreshToken != read.refresh) {
                given = before.token
                return@change false
            }
            document[key] = written(before, access, refresh)
            given = access
            true
        }
        given
    }

    override suspend fun forget(): Unit = withContext(Dispatchers.IO) { store.change { document -> document.remove(key) != null } }

    /** The store's sign-in has no member for a person (protocol/specs/src/sign-in-store): none is recorded, and a session over it keeps nothing. */
    override suspend fun recordPersonKey(access: String, personKey: String): Boolean = false
}
