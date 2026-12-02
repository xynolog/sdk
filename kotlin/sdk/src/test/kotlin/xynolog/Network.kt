package xynolog

import kotlinx.serialization.json.JsonObject
import java.io.IOException
import java.net.Authenticator
import java.net.CookieHandler
import java.net.ProxySelector
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpHeaders
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.nio.ByteBuffer
import java.time.Duration
import java.util.Optional
import java.util.concurrent.CompletableFuture
import java.util.concurrent.Executor
import java.util.concurrent.Flow
import javax.net.ssl.SSLContext
import javax.net.ssl.SSLParameters
import javax.net.ssl.SSLSession

/** What the network answers a request with: a status, headers and a body. A body `heldOpen` never ends, and tells it when its reader closes it. */
internal class Reply(val status: Int, val headers: Map<String, List<String>>, val body: String, val heldOpen: (() -> Unit)?)

internal fun json(status: Int, body: JsonObject) = Reply(status, mapOf("content-type" to listOf("application/json")), body.toString(), null)

private class Info(private val reply: Reply) : HttpResponse.ResponseInfo {
    override fun statusCode(): Int = reply.status

    override fun headers(): HttpHeaders = HttpHeaders.of(reply.headers) { _, _ -> true }

    override fun version(): HttpClient.Version = HttpClient.Version.HTTP_1_1
}

/** A body as its reader takes it: all of it at the first ask, then its end; held open, nothing, until the reader closes it. */
private class Body(private val reader: Flow.Subscriber<List<ByteBuffer>>, private val reply: Reply) : Flow.Subscription {
    private var given = false
    private var closed = false

    override fun request(n: Long) {
        if (given || reply.heldOpen != null) return
        given = true
        if (reply.body.isNotEmpty()) reader.onNext(listOf(ByteBuffer.wrap(reply.body.toByteArray())))
        reader.onComplete()
    }

    override fun cancel() {
        val told = reply.heldOpen ?: return
        if (closed) return
        closed = true
        told()
    }
}

private class Response<T>(private val request: HttpRequest, private val info: Info, private val body: T) : HttpResponse<T> {
    override fun statusCode(): Int = info.statusCode()

    override fun request(): HttpRequest = request

    override fun previousResponse(): Optional<HttpResponse<T>> = Optional.empty()

    override fun headers(): HttpHeaders = info.headers()

    override fun body(): T = body

    override fun sslSession(): Optional<SSLSession> = Optional.empty()

    override fun uri(): URI = request.uri()

    override fun version(): HttpClient.Version = info.version()
}

/**
 * A network in this process: each request is answered at once, as `answer`
 * says, or never, when it says nothing, or fails at once, when it throws an
 * `IOException`. It opens no socket and starts no thread, so it takes no time
 * the test's clock does not give.
 */
internal class Network(private val answer: (HttpRequest) -> Reply?) : HttpClient() {
    override fun <T> sendAsync(request: HttpRequest, handler: HttpResponse.BodyHandler<T>): CompletableFuture<HttpResponse<T>> {
        val reply = try {
            answer(request)
        } catch (unreachable: IOException) {
            return CompletableFuture.failedFuture(unreachable)
        }
        if (reply == null) return CompletableFuture()
        val info = Info(reply)
        val reader = handler.apply(info)
        val read = reader.body.toCompletableFuture()
        reader.onSubscribe(Body(reader, reply))
        return read.thenApply<HttpResponse<T>> { Response(request, info, it) }
    }

    override fun <T> sendAsync(
        request: HttpRequest,
        handler: HttpResponse.BodyHandler<T>,
        pushPromiseHandler: HttpResponse.PushPromiseHandler<T>?,
    ): CompletableFuture<HttpResponse<T>> = sendAsync(request, handler)

    override fun <T> send(request: HttpRequest, handler: HttpResponse.BodyHandler<T>): HttpResponse<T> =
        throw AssertionError("the SDK sends every request asynchronously: no thread of it waits on the network")

    override fun cookieHandler(): Optional<CookieHandler> = Optional.empty()

    override fun connectTimeout(): Optional<Duration> = Optional.empty()

    override fun followRedirects(): HttpClient.Redirect = HttpClient.Redirect.NEVER

    override fun proxy(): Optional<ProxySelector> = Optional.empty()

    override fun sslContext(): SSLContext = SSLContext.getDefault()

    override fun sslParameters(): SSLParameters = SSLParameters()

    override fun authenticator(): Optional<Authenticator> = Optional.empty()

    override fun version(): HttpClient.Version = HttpClient.Version.HTTP_1_1

    override fun executor(): Optional<Executor> = Optional.empty()
}
