package xynolog.http

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.asExecutor
import kotlinx.coroutines.suspendCancellableCoroutine
import okhttp3.Call
import okhttp3.Callback
import okhttp3.Dispatcher
import okhttp3.Headers
import okhttp3.Interceptor
import okhttp3.OkHttpClient
import okhttp3.Protocol
import okhttp3.Request
import okhttp3.Response
import okio.Buffer
import okio.BufferedSource
import java.io.IOException
import java.security.KeyStore
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import javax.net.ssl.SSLContext
import javax.net.ssl.TrustManagerFactory
import javax.net.ssl.X509TrustManager
import kotlin.coroutines.cancellation.CancellationException
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException

/**
 * The SDK's own HTTP client, which a part given no client of its caller's
 * makes its requests with: OkHttp's, keeping the JVM's default proxy selector
 * and its default SSL context, so the certificates it trusts and those it
 * presents are the ones the JVM's `javax.net.ssl` properties name. It speaks
 * HTTP/1.1, follows no redirect, and limits neither how many requests are
 * under way nor how many go to one host. Its threads keep no process alive.
 */
internal val ownHttp: OkHttpClient by lazy {
    val threads = Executors.newCachedThreadPool { work -> Thread(work, "xynolog http").apply { isDaemon = true } }
    val trusted = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm())
        .apply { init(null as KeyStore?) }
        .trustManagers.filterIsInstance<X509TrustManager>().single()
    OkHttpClient.Builder()
        .sslSocketFactory(SSLContext.getDefault().socketFactory, trusted)
        .dispatcher(
            Dispatcher(threads).apply {
                maxRequests = Int.MAX_VALUE
                maxRequestsPerHost = Int.MAX_VALUE
            },
        )
        .protocols(listOf(Protocol.HTTP_1_1))
        .followRedirects(false)
        .build()
}

/** Where a 503's `Retry-After` is carried past OkHttp's follow-ups, which would send the request again at once on one of zero. */
private const val HELD_RETRY_AFTER = "Xynolog-Held-Retry-After"

/** Nearest the network: a 503's `Retry-After`, moved where OkHttp's follow-ups do not read it. */
private val holdingRetryAfter = Interceptor { chain ->
    val response = chain.proceed(chain.request())
    val stated = response.headers(RESPONSE_HEADER_RETRY_AFTER)
    if (response.code != 503 || stated.isEmpty()) return@Interceptor response
    response.newBuilder().removeHeader(RESPONSE_HEADER_RETRY_AFTER).apply { stated.forEach { addHeader(HELD_RETRY_AFTER, it) } }.build()
}

/** Past OkHttp's follow-ups: a 503's `Retry-After`, put back where it was. */
private val restoringRetryAfter = Interceptor { chain ->
    val response = chain.proceed(chain.request())
    val held = response.headers(HELD_RETRY_AFTER)
    if (held.isEmpty()) return@Interceptor response
    response.newBuilder().removeHeader(HELD_RETRY_AFTER).apply { held.forEach { addHeader(RESPONSE_HEADER_RETRY_AFTER, it) } }.build()
}

/**
 * The client a request is sent with: `given`, sharing its connections and its
 * threads. Xynolog owns every attempt (protocol/contract/TRANSPORT-CONTRACT.md,
 * Failures), so OkHttp neither retries a connection that failed nor follows a
 * 503 that says to come back at once, whatever `given` says. What `given`
 * states of its own, its `Authenticator` answering a 401 and the redirects it
 * follows, it keeps, as a caller's client does in every SDK. It keeps no
 * deadline of its own: every deadline is the SDK's, kept on its caller's
 * context and clock.
 */
private fun attemptingOnce(given: OkHttpClient): OkHttpClient = given.newBuilder()
    .retryOnConnectionFailure(false)
    .apply {
        interceptors().add(restoringRetryAfter)
        networkInterceptors().add(0, holdingRetryAfter)
    }
    .connectTimeout(0, TimeUnit.MILLISECONDS)
    .readTimeout(0, TimeUnit.MILLISECONDS)
    .writeTimeout(0, TimeUnit.MILLISECONDS)
    .callTimeout(0, TimeUnit.MILLISECONDS)
    .build()

/**
 * A request's answer, once its head has come. Its body is read whole on the
 * client's own thread as it arrives, unless it is a stream that was accepted,
 * which is read a piece at a time and closed by its reader. Whoever stops
 * waiting for any part of it cancels the exchange, and its connection is
 * closed.
 */
internal class Arriving(private val call: Call, private val response: Response, private val whole: CompletableDeferred<ByteArray>?) : AutoCloseable {
    val status: Int get() = response.code

    val headers: Headers get() = response.headers

    fun header(name: String): String? = response.header(name)

    /** Every byte of the body, which is read whole: not a stream that was accepted, which is read a piece at a time. */
    suspend fun bytes(): ByteArray {
        val read = checkNotNull(whole) { "an accepted stream is read a piece at a time" }
        return try {
            read.await()
        } catch (stopped: CancellationException) {
            call.cancel()
            throw stopped
        }
    }

    /** The body's next bytes, as many as have arrived, once one has; null at its end. */
    suspend fun piece(): ByteArray? = reading { source ->
        val read = Buffer()
        if (source.read(read, PIECE_READ_BYTES) == -1L) null else read.readByteArray()
    }

    /** `read` of the body, on a thread that may wait on the network. */
    private suspend fun <T> reading(read: (BufferedSource) -> T): T = suspendCancellableCoroutine { waiting ->
        waiting.invokeOnCancellation { call.cancel() }
        Dispatchers.IO.asExecutor().execute {
            try {
                waiting.resume(read(response.body.source()))
            } catch (failed: IOException) {
                waiting.resumeWithException(failed)
            } catch (failed: IllegalStateException) {
                // A body closed while it was read: no more of it will come.
                waiting.resumeWithException(IOException("the body was closed while it was read", failed))
            }
        }
    }

    /** Whether its reader closed it. */
    @Volatile
    var closed: Boolean = false
        private set

    override fun close() {
        closed = true
        response.close()
    }
}

/** How many bytes a piece of a stream is at most. */
private const val PIECE_READ_BYTES = 8192L

/**
 * Send `request` with `http`, and return its answer once its head has come.
 * With `streamed`, a body that answers it with a success is left to be read
 * a piece at a time; any other body is read whole.
 */
internal suspend fun OkHttpClient.arriving(request: Request, streamed: Boolean): Arriving {
    val call = attemptingOnce(this).newCall(request)
    return suspendCancellableCoroutine { waiting ->
        waiting.invokeOnCancellation { call.cancel() }
        call.enqueue(
            object : Callback {
                override fun onFailure(call: Call, e: IOException) = waiting.resumeWithException(e)

                override fun onResponse(call: Call, response: Response) {
                    if (streamed && response.isSuccessful) {
                        waiting.resume(Arriving(call, response, null)) { _, unread, _ -> unread.close() }
                        return
                    }
                    val whole = CompletableDeferred<ByteArray>()
                    waiting.resume(Arriving(call, response, whole))
                    response.use {
                        try {
                            whole.complete(it.body.bytes())
                        } catch (failed: IOException) {
                            whole.completeExceptionally(failed)
                        }
                    }
                }
            },
        )
    }
}

/** A request's answer, read whole. */
internal class Read(val status: Int, private val headers: Headers, val body: ByteArray) {
    fun header(name: String): String? = headers[name]
}

/** Send `request` with `http`, and read its answer whole. */
internal suspend fun OkHttpClient.read(request: Request): Read {
    val answer = arriving(request, streamed = false)
    return Read(answer.status, answer.headers, answer.bytes())
}
