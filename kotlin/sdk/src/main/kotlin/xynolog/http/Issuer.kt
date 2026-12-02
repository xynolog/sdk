package xynolog.http

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.doubleOrNull
import xynolog.Timings
import xynolog.TransportTiming
import xynolog.errors.SignInError
import xynolog.errors.SignInErrorCode
import xynolog.errors.TransportError
import xynolog.identity.encodeUriComponent
import xynolog.retry.REFRESH
import xynolog.retry.RetryFacts
import xynolog.retry.retryWithBackoff
import xynolog.session.isTokenExpired
import xynolog.signin.SCRIPT_CLIENT_ID
import xynolog.signin.SIGN_IN_SCOPE
import xynolog.signin.SignInKept
import xynolog.telemetry.futureOf
import xynolog.transport.Broadcast
import xynolog.types.AccessToken
import xynolog.types.DeviceCode
import xynolog.types.HttpEndpoint
import xynolog.types.IssuedTokens
import xynolog.types.KbTarget
import xynolog.types.LocalEndpoint
import xynolog.types.PendingAuthorizationIssuer
import xynolog.types.ProtectedResourceMetadata
import xynolog.types.StoredSession
import java.io.IOException
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.util.concurrent.CompletableFuture
import java.util.function.Consumer
import kotlin.coroutines.CoroutineContext
import kotlin.random.Random
import kotlin.time.Duration.Companion.seconds
import kotlin.time.TimeSource

/**
 * The SDK's own HTTP client, which a part given no client of its caller's
 * makes its requests with: the JDK's, keeping its default proxy selector and
 * trust store, as a transport's own does.
 */
internal val ownHttp: HttpClient by lazy { HttpClient.newBuilder().version(HttpClient.Version.HTTP_1_1).build() }

/** An issuer's answer: its status, and its body when that was a JSON object. */
internal class Answer(val status: Int, private val body: JsonObject?) {
    /** A member of the answer that is text, when it has one. */
    fun text(name: String): String? = (body?.get(name) as? JsonPrimitive)?.takeIf { it.isString }?.content

    /** A span of time the answer states in seconds, when it states one that can be waited. */
    fun seconds(name: String): Double? {
        val value = body?.get(name) as? JsonPrimitive ?: return null
        if (value.isString) return null
        return value.doubleOrNull?.takeIf { it >= 0 && it.isFinite() }
    }

    /** A span of time the answer states as a whole number of seconds, when it states one that can be waited. */
    fun wholeSeconds(name: String): Long? = seconds(name)?.takeIf { it % 1.0 == 0.0 }?.toLong()

    /** What the issuer said of a refusal: its error and description, or the status. */
    fun refusal(): String {
        val error = text("error") ?: return "HTTP $status"
        return text("error_description")?.let { "$error: $it" } ?: error
    }
}

/** A body, when it is a JSON object. */
internal fun objectIn(body: String): JsonObject? = try {
    Json.parseToJsonElement(body) as? JsonObject
} catch (_: SerializationException) {
    null
}

/** `pairs` as a form: each value as `encodeURIComponent` writes it. */
private fun form(pairs: List<Pair<String, String>>): String = pairs.joinToString("&") { (name, value) -> "$name=${encodeUriComponent(value)}" }

/** One form posted to an issuer. No answer at all, by `timing`'s request deadline or ever, is a failure with no status. */
internal suspend fun postForm(endpoint: String, pairs: List<Pair<String, String>>, timing: TransportTiming, http: HttpClient): Answer {
    val request = HttpRequest.newBuilder(URI.create(endpoint))
        .POST(HttpRequest.BodyPublishers.ofString(form(pairs)))
        .header("Content-Type", "application/x-www-form-urlencoded")
        .header("Accept", "application/json")
        .build()
    val response = try {
        withTimeoutOrNull(timing.httpRequestTimeoutMs) { http.exchange(request, HttpResponse.BodyHandlers.ofString()) }
    } catch (error: IOException) {
        throw SignInError(SignInErrorCode.Exchange, "The issuer did not answer: ${error.message ?: error::class.simpleName}")
    } ?: throw SignInError(SignInErrorCode.Exchange, "The issuer did not answer within ${timing.httpRequestTimeoutMs}ms")
    return Answer(response.statusCode(), objectIn(response.body()))
}

/** The refresh grant. An issuer that does not rotate refresh tokens returns none, and the one spent stays current. */
internal suspend fun refreshAtIssuer(tokenEndpoint: String, clientId: String, refreshToken: String, timing: TransportTiming, http: HttpClient): IssuedTokens {
    val answer = postForm(tokenEndpoint, listOf("grant_type" to "refresh_token", "refresh_token" to refreshToken, "client_id" to clientId), timing, http)
    val access = answer.text("access_token")
    if (answer.status != 200 || access == null) {
        throw SignInError(SignInErrorCode.Exchange, "The issuer refused the token request (${answer.refusal()})", answer.status)
    }
    return IssuedTokens(access, answer.text("refresh_token") ?: refreshToken)
}

/**
 * Renew a kept sign-in at its issuer, and keep what it rotated: the new access
 * token, or null when no sign-in is kept, which is an absence and not a
 * failure. `holding` is the token its holder has: the one the gateway refused,
 * or the one due. A kept token that is not it, and has not expired, was
 * renewed some other way meanwhile, and is given as it is, so no refresh token
 * another program already replaced is spent.
 *
 * What is kept is written against what is kept then
 * (protocol/specs/src/sign-in-store/README.md, Renewing it): a renewal another program
 * made while the grant was in flight stands, and its access token is the one
 * given; a sign-in signed out meanwhile is not written back, and its new token
 * is given to nobody. A renewal that fails throws `SignInError` in the issuer's
 * own words, and, when the retry budget ran out, says how many attempts it took.
 * The issuer is asked with `http`, each request within `timing`'s request
 * deadline, and each retry's jitter is drawn from `random`.
 */
public suspend fun renewKept(kept: SignInKept, holding: String?, timing: TransportTiming, http: HttpClient = ownHttp, random: Random = Random.Default): String? {
    val held = kept.held() ?: return null
    if (held.access.value != holding && !isTokenExpired(held.access.value, System.currentTimeMillis() / 1000.0)) return held.access.value
    var attempts = 0
    val tokens = try {
        retryWithBackoff(Timings.REFRESH_RETRY, { REFRESH.retryable(RetryFacts(status = (it as? SignInError)?.status, method = "POST", keyed = false)) }, random) {
            attempts += 1
            refreshAtIssuer(held.tokenEndpoint, held.clientId, held.refresh, timing, http)
        }
    } catch (error: SignInError) {
        // One attempt: the issuer answered, and its answer was final.
        if (attempts <= 1) throw error
        throw SignInError(SignInErrorCode.Exchange, "The session could not be renewed after $attempts attempts: ${error.message}", error.status)
    }
    return kept.renewed(held, tokens.access, tokens.refresh)
}

/** `renewKept`, for Java, on `context`. */
@JvmOverloads
public fun renewKeptFuture(
    kept: SignInKept,
    holding: String?,
    timing: TransportTiming,
    http: HttpClient = ownHttp,
    context: CoroutineContext = Dispatchers.Default,
    random: Random = Random.Default,
): CompletableFuture<String?> = CoroutineScope(context).futureOf { renewKept(kept, holding, timing, http, random) }

/** RFC 8628 §3.5's grant type, which the token endpoint is asked under while a person approves the code. */
private const val DEVICE_GRANT = "urn:ietf:params:oauth:grant-type:device_code"

/** An issuer that issued no refresh token: a session it began could not outlive its first access token. */
internal fun noRefreshToken(): SignInError =
    SignInError(SignInErrorCode.Exchange, "The issuer returned no refresh token: the session could not outlive its first access token")

private fun noIssuer() = SignInError(SignInErrorCode.NoIssuer, "The knowledge base trusts no external issuer")

private fun expired() = SignInError(SignInErrorCode.Expired, "The code expired before it was approved")

/** Ask the knowledge base at `baseUrl` which issuer it trusts, and the issuer where its endpoints are, each with `http` and within `timing`'s request deadline. */
internal suspend fun discoverIssuer(baseUrl: String, timing: TransportTiming, http: HttpClient): PendingAuthorizationIssuer {
    // Its resource metadata is public: asked with no token.
    val asking = Exchange(baseUrl.trimEnd('/'), http, MutableStateFlow(null), null, Broadcast(), timing.httpRequestTimeoutMs, retriesStatuses = true) { false }
    val metadata = try {
        asking.answer(ProtectedResourceMetadata.serializer(), GET_PROTECTED_RESOURCE_METADATA.method, GET_PROTECTED_RESOURCE_METADATA.path, authenticated = false)
    } catch (error: TransportError) {
        if (error.status == 404) throw noIssuer()
        throw SignInError(SignInErrorCode.Discovery, "The knowledge base did not answer its resource metadata: ${error.message}", error.status)
    }
    val issuer = metadata.authorizationServers.firstOrNull() ?: throw noIssuer()
    val url = "${issuer.trimEnd('/')}/.well-known/openid-configuration"
    val request = HttpRequest.newBuilder(URI.create(url)).GET().header("Accept", "application/json").build()
    val response = try {
        withTimeoutOrNull(timing.httpRequestTimeoutMs) { http.exchange(request, HttpResponse.BodyHandlers.ofString()) }
    } catch (error: IOException) {
        throw SignInError(SignInErrorCode.Discovery, "Issuer $issuer: discovery was not answered: ${error.message ?: error::class.simpleName}")
    } ?: throw SignInError(SignInErrorCode.Discovery, "Issuer $issuer: discovery was not answered within ${timing.httpRequestTimeoutMs}ms")
    val status = response.statusCode()
    if (status !in 200..299) throw SignInError(SignInErrorCode.Discovery, "Issuer $issuer: discovery answered HTTP $status", status)
    val document = Answer(status, objectIn(response.body()))
    val authorization = document.text("authorization_endpoint")
    val token = document.text("token_endpoint")
    if (document.text("issuer") != issuer || authorization == null || token == null) {
        throw SignInError(SignInErrorCode.Discovery, "Issuer $issuer: its discovery document is not an OpenID configuration for it", status)
    }
    return PendingAuthorizationIssuer(issuer, authorization, token, document.text("device_authorization_endpoint"), document.text("revocation_endpoint"))
}

/** RFC 7009. The issuer answers 200 for a token it has already forgotten, so revoking twice is revoking once. */
internal suspend fun revokeAtIssuer(revocationEndpoint: String, clientId: String, refreshToken: String, timing: TransportTiming, http: HttpClient) {
    val answer = postForm(revocationEndpoint, listOf("token" to refreshToken, "token_type_hint" to "refresh_token", "client_id" to clientId), timing, http)
    if (answer.status != 200) throw SignInError(SignInErrorCode.Exchange, "The issuer refused the revocation (HTTP ${answer.status})", answer.status)
}

/**
 * Sign in as a person from a process with no browser (RFC 8628): the issuer
 * the knowledge base at `baseUrl` trusts mints a code, `onCode` shows the
 * person where to approve it, and the token endpoint is asked at the issuer's
 * interval until the tokens arrive, each request with `http` and within
 * `timing`'s request deadline. The code's expiry is measured by `clock`.
 * Cancelling it abandons the sign-in.
 */
internal suspend fun signInWithDeviceGrant(baseUrl: String, timing: TransportTiming, http: HttpClient, clock: TimeSource, onCode: (DeviceCode) -> Unit): Pair<PendingAuthorizationIssuer, IssuedTokens> {
    val issuer = discoverIssuer(baseUrl, timing, http)
    val device = issuer.device ?: throw SignInError(
        SignInErrorCode.Discovery,
        "Issuer ${issuer.issuer} offers no device authorization endpoint: the device grant needs one enabled for client $SCRIPT_CLIENT_ID",
    )
    val minted = postForm(device, listOf("client_id" to SCRIPT_CLIENT_ID, "scope" to SIGN_IN_SCOPE), timing, http)
    val deviceCode = minted.text("device_code")
    val userCode = minted.text("user_code")
    val verificationUri = minted.text("verification_uri")
    val expiresIn = minted.wholeSeconds("expires_in")
    if (minted.status != 200 || deviceCode == null || userCode == null || verificationUri == null || expiresIn == null) {
        throw SignInError(SignInErrorCode.Exchange, "The issuer refused the device authorization request (${minted.refusal()})", minted.status)
    }
    onCode(DeviceCode(userCode = userCode, verificationUri = verificationUri, verificationUriComplete = minted.text("verification_uri_complete"), expiresIn = expiresIn))
    var interval = maxOf(minted.seconds("interval") ?: Timings.DEVICE_POLL_MS / 1000.0, Timings.DEVICE_POLL_FLOOR_MS / 1000.0)
    val minting = clock.markNow()
    while (true) {
        delay((interval * 1000).toLong())
        if (minting.elapsedNow() > expiresIn.seconds) throw expired()
        val answer = postForm(issuer.token, listOf("grant_type" to DEVICE_GRANT, "device_code" to deviceCode, "client_id" to SCRIPT_CLIENT_ID), timing, http)
        val access = answer.text("access_token")
        if (answer.status == 200 && access != null) {
            val refresh = answer.text("refresh_token")
                ?: throw noRefreshToken()
            return issuer to IssuedTokens(access, refresh)
        }
        when (answer.text("error")) {
            "authorization_pending" -> Unit
            "slow_down" -> interval += Timings.DEVICE_SLOW_DOWN_MS / 1000.0
            "access_denied" -> throw SignInError(SignInErrorCode.Denied, "The sign-in was denied at the issuer", answer.status)
            "expired_token" -> throw expired()
            else -> throw SignInError(SignInErrorCode.Exchange, "The issuer refused the token request (${answer.refusal()})", answer.status)
        }
    }
}

/**
 * Sign in as a person from a process with no browser, and keep the sign-in in
 * `kept`: the issuer the knowledge base `kb` trusts mints a code, `onCode`
 * shows the person where to approve it, and the tokens come back here; no
 * password passes through this process. The knowledge base and its issuer are
 * asked with `http`, each request within `timing`'s request deadline, and the
 * code's expiry is measured by `clock`. Throws
 * `SignInError` when the person is not signed in, and (`discovery`) for a
 * knowledge base that is not reached over HTTP or whose host is no host's
 * name.
 */
public suspend fun signInDevice(kb: KbTarget, kept: SignInKept, timing: TransportTiming, http: HttpClient = ownHttp, clock: TimeSource = TimeSource.Monotonic, onCode: (DeviceCode) -> Unit) {
    val endpoint = kb.endpoint as? HttpEndpoint
        ?: throw SignInError(SignInErrorCode.Discovery, "The device grant needs an HTTP endpoint; this knowledge base's is \"${(kb.endpoint as LocalEndpoint).kind.value}\"")
    val baseUrl = try {
        gatewayUrl(endpoint)
    } catch (invalid: IllegalArgumentException) {
        throw SignInError(SignInErrorCode.Discovery, invalid.message ?: "Invalid KB hostname")
    }
    val (issuer, tokens) = signInWithDeviceGrant(baseUrl, timing, http, clock, onCode)
    kept.keep(StoredSession(AccessToken(tokens.access), tokens.refresh, SCRIPT_CLIENT_ID, issuer.token, issuer.revocation, null))
}

/** `signInDevice`, for Java, on `context`. */
@JvmOverloads
public fun signInDeviceFuture(
    kb: KbTarget,
    kept: SignInKept,
    onCode: Consumer<DeviceCode>,
    timing: TransportTiming,
    http: HttpClient = ownHttp,
    context: CoroutineContext = Dispatchers.Default,
    clock: TimeSource = TimeSource.Monotonic,
): CompletableFuture<Unit> = CoroutineScope(context).futureOf { signInDevice(kb, kept, timing, http, clock, onCode::accept) }

/**
 * End the sign-in `kept` holds: it is revoked at its issuer, when the issuer
 * says where, and kept no more. It is forgotten whatever the issuer answers:
 * a person who signs out is signed out here, and an issuer that could not be
 * told forgets the token when it expires. The issuer is told with `http`,
 * within `timing`'s request deadline.
 */
public suspend fun signOut(kept: SignInKept, timing: TransportTiming, http: HttpClient = ownHttp) {
    val held = kept.held() ?: return
    try {
        held.revocationEndpoint?.let { endpoint ->
            try {
                revokeAtIssuer(endpoint, held.clientId, held.refresh, timing, http)
            } catch (_: SignInError) {
                // Best effort: one that could not be told forgets it when it expires.
            }
        }
    } finally {
        kept.forget()
    }
}

/** `signOut`, for Java, on `context`. */
@JvmOverloads
public fun signOutFuture(kept: SignInKept, timing: TransportTiming, http: HttpClient = ownHttp, context: CoroutineContext = Dispatchers.Default): CompletableFuture<Unit> =
    CoroutineScope(context).futureOf { signOut(kept, timing, http) }
