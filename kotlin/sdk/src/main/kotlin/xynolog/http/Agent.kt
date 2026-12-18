@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.http

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withTimeoutOrNull
import okhttp3.OkHttpClient
import okhttp3.Request
import xynolog.Timings
import xynolog.TransportTiming
import xynolog.bus.UNDECODED
import xynolog.bus.faultIn
import xynolog.bus.said
import xynolog.errors.SignInError
import xynolog.errors.SignInErrorCode
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.XynologError
import xynolog.identifiers.UserId
import xynolog.retry.REFRESH
import xynolog.retry.RetryFacts
import xynolog.retry.retryAfterMs
import xynolog.retry.retryWithBackoff
import xynolog.session.refreshDelay
import xynolog.session.renewWhenDue
import xynolog.session.renewalDelay
import xynolog.telemetry.futureOf
import xynolog.types.ClientSecretFormGrantType
import xynolog.types.UserResponse
import xynolog.types.jsonOf
import xynolog.types.wireJson
import java.io.IOException
import java.security.KeyFactory
import java.security.interfaces.RSAPrivateCrtKey
import java.security.spec.InvalidKeySpecException
import java.security.spec.PKCS8EncodedKeySpec
import java.util.Base64
import java.util.concurrent.CompletableFuture
import kotlin.coroutines.CoroutineContext
import kotlin.random.Random
import kotlin.time.Duration.Companion.seconds
import kotlin.time.TimeMark
import kotlin.time.TimeSource

/** A service account at an issuer, by how it proves itself. */
public sealed interface Credential {
    /** The issuer the account is registered at. */
    public val issuer: String

    /** The account's client at that issuer. */
    public val clientId: String
}

/** A service account at an issuer, which proves itself with its client secret. What it says of itself never says the secret. */
public class SecretCredential(
    override val issuer: String,
    override val clientId: String,
    public val clientSecret: String,
) : Credential {
    override fun toString(): String = "SecretCredential(issuer=$issuer, clientId=$clientId)"
}

/**
 * A service account at an issuer, which proves itself with a key: each grant
 * carries an assertion signed with `privateKey`, which the issuer checks with
 * the public half registered on the client. The key never leaves the process,
 * and what the credential says of itself never says it.
 */
public class KeyCredential(
    override val issuer: String,
    override val clientId: String,
    /** The account's RSA key, which carries its public half: the assertion names the key by that half's thumbprint. */
    public val privateKey: RSAPrivateCrtKey,
) : Credential {
    override fun toString(): String = "KeyCredential(issuer=$issuer, clientId=$clientId)"

    public companion object {
        private val PEM = Regex("""-----BEGIN PRIVATE KEY-----([A-Za-z0-9+/=\s]*)-----END PRIVATE KEY-----""")

        /**
         * The account whose key is `pem`: an RSA key in PKCS#8 PEM
         * (`-----BEGIN PRIVATE KEY-----`), as the launcher hands a worker its
         * key in `XYNOLOG_OIDC_CLIENT_KEY`. Anything else throws
         * `IllegalArgumentException`, saying what it is not and nothing of
         * what it holds.
         */
        @JvmStatic
        public fun fromPem(issuer: String, clientId: String, pem: String): KeyCredential {
            val body = PEM.matchEntire(pem.trim())?.groupValues?.get(1)
                ?: throw IllegalArgumentException("the key for $clientId is not a PKCS#8 PEM, one `-----BEGIN PRIVATE KEY-----` block")
            val der = try {
                Base64.getDecoder().decode(body.filterNot(Char::isWhitespace))
            } catch (_: IllegalArgumentException) {
                throw IllegalArgumentException("the key for $clientId is not a PKCS#8 PEM: its body is not base64")
            }
            val key = try {
                KeyFactory.getInstance("RSA").generatePrivate(PKCS8EncodedKeySpec(der))
            } catch (_: InvalidKeySpecException) {
                throw IllegalArgumentException("the key for $clientId is not an RSA private key")
            }
            require(key is RSAPrivateCrtKey) { "the key for $clientId is an RSA private key without its public half" }
            return KeyCredential(issuer, clientId, key)
        }
    }
}

/** The client-credentials grant's form for `credential` at `tokenEndpoint`: the secret itself, or an assertion signed for this grant alone. */
private fun proof(credential: Credential, tokenEndpoint: String): List<Pair<String, String>> = when (credential) {
    is SecretCredential -> clientSecretForm(credential.clientId, credential.clientSecret)
    is KeyCredential -> listOf(
        "grant_type" to ClientSecretFormGrantType.ClientCredentials.value,
        "client_assertion_type" to JWT_BEARER,
        "client_assertion" to clientAssertion(credential.privateKey, credential.clientId, tokenEndpoint, issuedAt = System.currentTimeMillis() / 1000, jti = freshJti()),
    )
}

/**
 * A service account's token, fetched on first use and renewed when it is due:
 * it is kept until it is due for renewal by the schedule every Xynolog client
 * keeps, half its lifetime before it expires and at most
 * `refreshBeforeExpMs`. A service reaches another as itself with this token.
 * Its issuer is asked with `http`, each request within `timing`'s request
 * deadline. A failure names the issuer and the client, and never the secret
 * or the key. How long a token is held is measured by `clock`, and a future
 * runs on `context`.
 */
public class ServiceToken @JvmOverloads constructor(
    private val credential: Credential,
    private val timing: TransportTiming,
    private val http: OkHttpClient = ownHttp,
    private val context: CoroutineContext = Dispatchers.Default,
    private val clock: TimeSource = TimeSource.Monotonic,
) {
    // One grant at a time: those who ask while one is under way are given what it brings.
    private val asking = Mutex()
    private var tokenEndpoint: String? = null

    /** The token, and when it stops being used, by `clock`. */
    private var held: Pair<String, TimeMark>? = null

    private suspend fun endpoint(): String {
        tokenEndpoint?.let { return it }
        val issuer = credential.issuer
        val url = "${if (issuer.endsWith('/')) issuer else "$issuer/"}.well-known/openid-configuration"
        val request = Request.Builder().url(url).build()
        val response = try {
            withTimeoutOrNull(timing.httpRequestTimeoutMs) { http.read(request) }
        } catch (error: IOException) {
            throw SignInError(SignInErrorCode.Discovery, "OIDC discovery for $issuer got no answer: ${error.message ?: error::class.simpleName}")
        } ?: throw SignInError(SignInErrorCode.Discovery, "OIDC discovery for $issuer got no answer within ${timing.httpRequestTimeoutMs}ms")
        val status = response.status
        if (status !in 200..299) throw SignInError(SignInErrorCode.Discovery, "OIDC discovery for $issuer failed: HTTP $status from $url", status)
        val found = Answer(status, objectIn(response.body.toString(Charsets.UTF_8))).text("token_endpoint")
            ?: throw SignInError(SignInErrorCode.Discovery, "OIDC discovery for $issuer returned no `token_endpoint`", status)
        tokenEndpoint = found
        return found
    }

    /** The `Authorization` header's value: the account's token, renewed when it is due. */
    public suspend fun authorization(): String = "Bearer ${token()}"

    /** The account's token: the one held until it is due, and a new grant after. */
    internal suspend fun token(): String = acquire(refused = null)

    /**
     * The account's token in place of `refused`: the one held while it is not
     * due and is not `refused`, and a new grant otherwise. So a token already
     * renewed, by whichever of the account's clients had it renewed, is
     * answered with the one held, and the issuer is not asked.
     */
    internal suspend fun renew(refused: String): String = acquire(refused)

    /**
     * The token held, unless it is due or is `refused`, and a new grant
     * otherwise. Its own `exp` and `iat` say how long it lives, or failing
     * those the grant's `expires_in`; a token that says neither is not kept.
     */
    private suspend fun acquire(refused: String?): String = asking.withLock {
        held?.let { (token, until) -> if (token != refused && !until.hasPassedNow()) return@withLock token }
        val issuer = credential.issuer
        val clientId = credential.clientId
        val endpoint = endpoint()
        val answer = try {
            postForm(endpoint, proof(credential, endpoint), timing, http)
        } catch (_: SignInError) {
            throw SignInError(SignInErrorCode.Exchange, "Client-credentials grant for $clientId at $issuer got no answer")
        }
        // The status, never the body: an error body can echo what it was sent.
        if (answer.status !in 200..299) throw SignInError(SignInErrorCode.Exchange, "Client-credentials grant for $clientId at $issuer failed (HTTP ${answer.status})", answer.status)
        val token = answer.text("access_token") ?: throw SignInError(SignInErrorCode.Exchange, "Token endpoint for $issuer returned no `access_token`", answer.status)
        val lifetime = answer.seconds("expires_in")
        // Used until it is due for renewal, and never past its expiry.
        val renewIn = refreshDelay(token, System.currentTimeMillis() / 1000.0) ?: lifetime?.let { renewalDelay(it, it) }
        held = renewIn?.let { token to clock.markNow() + (if (lifetime == null) it else minOf(it, lifetime)).seconds }
        token
    }

    /** `authorization`, for Java, on its context. */
    public fun authorizationFuture(): CompletableFuture<String> = CoroutineScope(context).futureOf { authorization() }
}

/**
 * Whether a renewal that failed this way is worth another attempt. A renewal
 * is a grant at the issuer, whose answer is the verdict (`REFRESH`): no
 * answer, or one saying "not now", is worth another; a refused grant is not,
 * because the same credential gets the same answer.
 */
private fun transient(error: XynologError): Boolean = REFRESH.retryable(RetryFacts(status = (error as? SignInError)?.status, method = "POST", keyed = false))

/**
 * The token of the agent whose account `service` names, at the gateway at
 * `gateway`. An agent is an account, as a person is: its token is the one its
 * issuer grants the account, and the gateway names it by that account. A
 * transport is given `token` as its token and this as its refresher.
 *
 * It is not a session. A person whose token cannot be renewed is signed out;
 * an agent whose renewal fails keeps the token it has and tries again, so a
 * process holding a token that still works does not stop over one bad round
 * trip. `signIn` signs it in, and it is kept signed in until `close`. The
 * gateway is asked who the agent is with `http`, within `timing`'s request
 * deadline; its issuer is asked as `service` asks it. Its renewals run on
 * `context`, under the job `context` has when it has one, by `service`'s
 * clock, and each retry's jitter is drawn from `random`.
 */
public class AgentToken @JvmOverloads constructor(
    gateway: String,
    private val service: ServiceToken,
    private val timing: TransportTiming,
    private val http: OkHttpClient = ownHttp,
    context: CoroutineContext = Dispatchers.Default,
    private val random: Random = Random.Default,
) : TokenRefresher,
    AutoCloseable {
    /** The gateway the agent signs in at. */
    public val gateway: String = gateway.trimEnd('/')
    private val current = MutableStateFlow<String?>(null)
    private val scope = CoroutineScope(context + SupervisorJob(context[Job]))
    private var keeping: Job? = null
    private var signedInAs: UserId? = null

    // The renewal under way, when there is one: read and written under the agent's monitor, with the check of the token held.
    private var underWay: Deferred<String>? = null

    // Completes once the agent is closed, under the agent's monitor, so a grant is the agent's token before the close or never.
    private val closed = Job()

    /** The agent's token: the current one, and each one after it. */
    public val token: StateFlow<String?> = current.asStateFlow()

    /**
     * The agent's DID, as the gateway names its account under the knowledge
     * base's own domain, carried as it came. The gateway is asked once, at
     * sign-in, so an agent that is not signed in has none, and asking for it
     * throws.
     */
    @get:JvmExposeBoxed
    public val did: UserId get() = signedInAs ?: throw IllegalStateException("the agent is not signed in: call signIn first")

    /**
     * Sign the agent in, and keep it signed in until `close`. Throws
     * `SignInError` when its account could not sign in, and `TransportError`
     * when the gateway did not say who the agent is.
     */
    public suspend fun signIn(): AgentToken {
        synchronized(this) { check(keeping == null && scope.coroutineContext[Job]?.isActive == true) { "an agent is signed in once" } }
        val token = service.token()
        signedInAs = named(token)
        current.value = token
        synchronized(this) { keeping = scope.launch { renewWhenDue(current) { due -> renewWithinBudget(due) } } }
        return this
    }

    /** `signIn`, for Java, on its context. */
    public fun signInFuture(): CompletableFuture<AgentToken> = scope.futureOf { signIn() }

    /**
     * The gateway refused `refused`: have `service` renew it. The new token, or null when the issuer gave none.
     * Refusals that arrive while a renewal is under way are answered by it. A token the agent no longer holds was
     * renewed already: the one it holds is given, and the issuer is not asked; nor is it asked for a token another
     * client of `service` has had renewed. Once the agent is closed, a refusal is given null, whatever token it
     * refused, and the issuer is not asked, and one waiting on the renewal the close ended is given null too.
     */
    override suspend fun refresh(refused: String?): String? = try {
        renewed(refused)
    } catch (_: XynologError) {
        null
    }

    /**
     * Renew `holding` while it is still the agent's token, and give the token the agent then holds. The check and the
     * joining or starting of a renewal are one step: a renewal asked for while one is under way is that one, and
     * whoever stops waiting does not stop it. A renewal names `holding` to `service`, which grants another only while
     * `holding` is the token it holds; an agent that holds none asks it for its token. Its grant is the agent's token
     * before it is no longer under way, so a check after it finds the token it renewed replaced. A closed agent gives
     * no token and renews nothing, and a grant that comes after the close is never its token.
     */
    private suspend fun renewed(holding: String?): String? {
        val renewal = synchronized(this) {
            if (closed.isCompleted) return null
            val held = current.value
            if (held != holding) return held
            underWay ?: scope.async {
                var granted: String? = null
                try {
                    (if (holding == null) service.token() else service.renew(holding)).also { granted = it }
                } finally {
                    synchronized(this@AgentToken) {
                        if (!closed.isCompleted) granted?.let { current.value = it }
                        underWay = null
                    }
                }
            }.also { underWay = it }
        }
        return renewal.answer(closed)
    }

    /**
     * The renewal of `due`, whose wait ran out: tried again inside the renewal budget when its failure is transient;
     * spent or refused, the token is left as it is. A token renewed some other way meanwhile is not renewed again.
     */
    private suspend fun renewWithinBudget(due: String) {
        try {
            retryWithBackoff(Timings.REFRESH_RETRY, ::transient, random) { renewed(due) }
        } catch (_: XynologError) {
            // The next renewal is due a floor later.
        }
    }

    /** The DID the gateway names the bearer of `token` by: [GET_CURRENT_USER]. */
    private suspend fun named(token: String): UserId {
        val url = "$gateway${GET_CURRENT_USER.path}"
        val request = Request.Builder().url(url)
            .method(GET_CURRENT_USER.method, null)
            .header("Authorization", "Bearer $token")
            .build()
        val response = try {
            withTimeoutOrNull(timing.httpRequestTimeoutMs) { http.read(request) }
        } catch (error: IOException) {
            throw TransportError.withoutResponse("$url got no answer: ${error.message ?: error::class.simpleName}")
        } ?: throw TransportError.withoutResponse("$url got no answer within ${timing.httpRequestTimeoutMs}ms")
        val status = response.status
        if (status !in 200..299) {
            throw refusal("the gateway refused the agent's token (HTTP $status)", status, response.body, retryAfterMs(response.header(RESPONSE_HEADER_RETRY_AFTER)))
        }
        val text = response.body.toString(Charsets.UTF_8)
        val fault = faultIn(UserResponse.serializer().descriptor, text) ?: try {
            return wireJson.decodeFromJsonElement(UserResponse.serializer(), jsonOf(text)).did
        } catch (_: IllegalArgumentException) {
            UNDECODED
        }
        // Its first fault, and none of what it holds.
        throw TransportError(TransportErrorCode.Error, "$url did not answer who the agent is: ${fault.said()}", status)
    }

    /**
     * Sign the agent out of this process: its renewals stop, the one under way among them, and each refusal waiting
     * on it is given null. Closing twice is closing once.
     */
    override fun close(): Unit = synchronized(this) {
        closed.complete()
        scope.cancel()
    }
}
