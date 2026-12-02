package xynolog

import kotlinx.serialization.json.JsonObject
import okhttp3.Call
import okhttp3.Dispatcher
import okhttp3.EventListener
import okhttp3.Interceptor
import okhttp3.OkHttpClient
import okhttp3.Protocol
import okhttp3.Request
import okhttp3.Response
import okhttp3.ResponseBody.Companion.asResponseBody
import okhttp3.ResponseBody.Companion.toResponseBody
import okio.Buffer
import okio.Source
import okio.Timeout
import okio.buffer
import java.io.IOException
import java.util.concurrent.AbstractExecutorService
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Semaphore
import java.util.concurrent.TimeUnit

/** What the network answers a request with: a status, headers and a body. A body `heldOpen` never ends, and tells it when its reader closes it. */
internal class Reply(val status: Int, val headers: Map<String, List<String>>, val body: String, val heldOpen: (() -> Unit)?)

internal fun json(status: Int, body: JsonObject) = Reply(status, mapOf("content-type" to listOf("application/json")), body.toString(), null)

/** Once its call is cancelled: `then`, once, whichever of its waits learns it first. */
private class Cancelled(call: Call, private val then: () -> Unit) {
    private val latch = CountDownLatch(1)

    init {
        call.addEventListener(
            object : EventListener() {
                override fun canceled(call: Call) = end()
            },
        )
        if (call.isCanceled()) end()
    }

    @Synchronized
    fun end() {
        if (latch.count == 0L) return
        latch.countDown()
        then()
    }

    fun await(): Unit = latch.await()
}

/** A body that never ends: a read of it waits until its call is cancelled, or the body closed, and then fails as a broken stream does. */
private class HeldOpen(private val ended: Cancelled) : Source {
    override fun read(sink: Buffer, byteCount: Long): Long {
        ended.await()
        throw IOException("the stream was closed")
    }

    override fun timeout(): Timeout = Timeout.NONE

    override fun close() = ended.end()
}

/**
 * Where the network's calls run: each on a thread of its own, the thread
 * that sent it waiting until the call has been answered, or until the network
 * has left it unanswered. So a call sent on the test's thread is answered
 * before that thread goes on, and one that is never answered holds no thread
 * the test's clock waits on. What the call threw, an answer's failed
 * assertion among it, is thrown where it was sent.
 */
private class Settling : AbstractExecutorService() {
    /** Told, on a call's thread, that its call is left unanswered. */
    val unanswered = ThreadLocal<Semaphore>()

    override fun execute(command: Runnable) {
        val settled = Semaphore(0)
        var threw: Throwable? = null
        Thread {
            unanswered.set(settled)
            try {
                command.run()
            } catch (thrown: Throwable) {
                threw = thrown
            } finally {
                settled.release()
            }
        }.apply { isDaemon = true }.start()
        settled.acquire()
        threw?.let { throw it }
    }

    override fun shutdown() {}

    override fun shutdownNow(): MutableList<Runnable> = mutableListOf()

    override fun isShutdown(): Boolean = false

    override fun isTerminated(): Boolean = false

    override fun awaitTermination(timeout: Long, unit: TimeUnit): Boolean = true
}

/**
 * A network in this process: each request is answered at once, as `answer`
 * says, or never, when it says nothing, or fails at once, when it throws an
 * `IOException`. It opens no socket, and a request sent on the test's thread
 * is answered before that thread goes on, so it takes no time the test's
 * clock does not give.
 */
internal fun network(answer: (Request) -> Reply?): OkHttpClient {
    val settling = Settling()
    return OkHttpClient.Builder()
        .dispatcher(
            Dispatcher(settling).apply {
                maxRequests = Int.MAX_VALUE
                maxRequestsPerHost = Int.MAX_VALUE
            },
        )
        .addInterceptor(
            Interceptor { chain ->
                val reply = answer(chain.request())
                if (reply == null) {
                    val cancelled = Cancelled(chain.call()) {}
                    settling.unanswered.get().release()
                    cancelled.await()
                    throw IOException("the request was cancelled unanswered")
                }
                val held = reply.heldOpen
                val body = if (held == null) reply.body.toResponseBody() else HeldOpen(Cancelled(chain.call(), held)).buffer().asResponseBody()
                Response.Builder()
                    .request(chain.request())
                    .protocol(Protocol.HTTP_1_1)
                    .code(reply.status)
                    .message("")
                    .apply { reply.headers.forEach { (name, values) -> values.forEach { addHeader(name, it) } } }
                    .body(body)
                    .build()
            },
        )
        .build()
}
