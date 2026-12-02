package xynolog.http

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withTimeoutOrNull
import okhttp3.OkHttpClient
import okhttp3.Request
import xynolog.TransportTiming
import xynolog.discovery.DiscoveryTransport
import xynolog.discovery.parseDiscoveryDocument
import xynolog.discovery.readOf
import xynolog.telemetry.futureOf
import xynolog.types.DiscoveryAbsent
import xynolog.types.DiscoveryAbsentReason
import xynolog.types.DiscoveryManaged
import xynolog.types.DiscoveryRead
import xynolog.types.DiscoveryUnchanged
import java.io.IOException
import java.util.concurrent.CompletableFuture
import kotlin.coroutines.CoroutineContext

/** A transport that reads the discovery document at `url` with `http`, each read within `deadlineMs`, and a Java read on `context`. */
private class HttpDiscovery(
    private val url: String,
    private val deadlineMs: Long,
    private val http: OkHttpClient,
    private val context: CoroutineContext,
) : DiscoveryTransport {
    /** The tag of the last document that read as managed; null when that document had none, or none has. */
    @Volatile
    private var tag: String? = null

    override suspend fun read(): DiscoveryRead {
        val asked = Request.Builder().url(url)
        tag?.let { asked.header("If-None-Match", it) }
        val response = try {
            withTimeoutOrNull(deadlineMs) { http.read(asked.build()) }
        } catch (unanswered: IOException) {
            return DiscoveryAbsent(reason = DiscoveryAbsentReason.Unreadable, diagnostic = unanswered.message ?: unanswered::class.java.simpleName)
        } ?: return DiscoveryAbsent(reason = DiscoveryAbsentReason.Unreadable, diagnostic = "the document was not served within ${deadlineMs}ms")
        val status = response.status
        if (status == 304) return DiscoveryUnchanged()
        if (status !in 200..299) return DiscoveryAbsent(reason = DiscoveryAbsentReason.NotFound, diagnostic = "HTTP $status")
        val type = response.header("content-type") ?: ""
        if ("json" !in type.lowercase()) return DiscoveryAbsent(reason = DiscoveryAbsentReason.NotFound, diagnostic = "the content type is \"$type\", not JSON")
        val state = parseDiscoveryDocument(response.body.toString(Charsets.UTF_8))
        // Only a good document's tag is kept: one kept for a document that did not read would have this believe it for good.
        if (state is DiscoveryManaged) tag = response.header("etag")
        return readOf(state)
    }

    override fun readFuture(): CompletableFuture<DiscoveryRead> = CoroutineScope(context).futureOf { read() }
}

/**
 * The discovery reader's own HTTP client: the SDK's, following a redirect, but
 * never one from https to http, which is answered as it came.
 */
private val redirecting: OkHttpClient by lazy {
    ownHttp.newBuilder()
        .followRedirects(true)
        .addNetworkInterceptor { chain ->
            val asked = chain.request().url
            val answer = chain.proceed(chain.request())
            val to = answer.header("Location")?.let(asked::resolve)
            if (asked.isHttps && to != null && !to.isHttps) answer.newBuilder().removeHeader("Location").build() else answer
        }
        .build()
}

/**
 * A transport that reads the discovery document at `url` with `http`, each
 * read within `timing`'s request deadline. Its own client keeps the
 * JVM's default proxy selector and trust store, reads no environment
 * variable, and follows a redirect; a caller's client follows its own
 * redirect policy, and trusts what it trusts. A read waits on its caller's
 * context, and a Java read on `context`.
 */
@JvmOverloads
public fun httpDiscovery(url: String, timing: TransportTiming, http: OkHttpClient = redirecting, context: CoroutineContext = Dispatchers.Default): DiscoveryTransport =
    HttpDiscovery(url, timing.httpRequestTimeoutMs, http, context)
