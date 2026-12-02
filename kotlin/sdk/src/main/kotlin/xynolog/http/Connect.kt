package xynolog.http

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.flow.MutableStateFlow
import okhttp3.OkHttpClient
import xynolog.ClientTiming
import xynolog.TransportTiming
import xynolog.XynologClient
import xynolog.bus.Operations
import xynolog.bus.replyChannelsFor
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.IdentityUnverifiableError
import xynolog.errors.IdentityUnverifiableReason
import xynolog.errors.XynologError
import xynolog.identity.kbDid
import xynolog.telemetry.futureOf
import xynolog.types.ConnectionIdentity
import xynolog.types.HttpEndpoint
import xynolog.types.KbDescription
import java.util.concurrent.CompletableFuture
import kotlin.coroutines.CoroutineContext
import kotlin.random.Random
import kotlin.time.TimeSource

/**
 * Ask the knowledge base at `target` what it is, with a token just issued. It
 * describes itself only to a caller that is signed in, so this is asked after
 * the sign-in, and never assumed from the address a person typed or the row
 * they clicked. The knowledge base is asked with `http`, by a client that runs
 * on the caller's context, keeps `clientTiming` over a transport that keeps
 * `transportTiming`, measures its deadline by `clock`, and draws its emit
 * retry's jitter from `random`. Throws `IdentityUnverifiableError`:
 * `unreachable` when the knowledge base was not reached, `not-reported` when
 * it answered that it cannot say what it is.
 */
public suspend fun describeConnection(
    target: HttpEndpoint,
    access: String,
    clientTiming: ClientTiming,
    transportTiming: TransportTiming,
    http: OkHttpClient = ownHttp,
    clock: TimeSource = TimeSource.Monotonic,
    random: Random = Random.Default,
): ConnectionIdentity {
    val baseUrl = try {
        gatewayUrl(target)
    } catch (invalid: IllegalArgumentException) {
        throw IdentityUnverifiableError(IdentityUnverifiableReason.Unreachable, invalid.message ?: "Invalid KB hostname")
    }
    // A client of this one operation: it hears its replies and nothing else.
    val context = currentCoroutineContext().minusKey(Job)
    val transport = HttpTransport(baseUrl, MutableStateFlow(access), replyChannelsFor(Operations.BROWSE_KB_REQUESTED), transportTiming, http = http, context = context, clock = clock, random = random)
    val description = try {
        XynologClient(transport, HttpContentTransport(transport), transport, clientTiming, context = context, clock = clock).use { asking -> asking.browse.kb() }
    } catch (refusal: BusRequestError) {
        // A refusal is the knowledge base answering that it cannot say what it is.
        val why = if (refusal.reason == BusRequestErrorCode.Rejected) IdentityUnverifiableReason.NotReported else IdentityUnverifiableReason.Unreachable
        throw IdentityUnverifiableError(why, refusal.message)
    } catch (unanswered: XynologError) {
        // Anything else is not having reached it.
        throw IdentityUnverifiableError(IdentityUnverifiableReason.Unreachable, unanswered.message)
    } finally {
        transport.close()
    }
    val did = try {
        kbDid(description.domain)
    } catch (invalid: IllegalArgumentException) {
        // A domain no did can hold says nothing of who this is.
        throw IdentityUnverifiableError(IdentityUnverifiableReason.NotReported, invalid.message ?: "no did can hold ${description.domain}")
    }
    return ConnectionIdentity(did, description)
}

/** `describeConnection`, for Java, on `context`. */
@JvmOverloads
public fun describeConnectionFuture(
    target: HttpEndpoint,
    access: String,
    clientTiming: ClientTiming,
    transportTiming: TransportTiming,
    http: OkHttpClient = ownHttp,
    context: CoroutineContext = Dispatchers.Default,
    clock: TimeSource = TimeSource.Monotonic,
    random: Random = Random.Default,
): CompletableFuture<ConnectionIdentity> = CoroutineScope(context).futureOf { describeConnection(target, access, clientTiming, transportTiming, http, clock, random) }
