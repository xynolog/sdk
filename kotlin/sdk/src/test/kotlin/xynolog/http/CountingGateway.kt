package xynolog.http

import okhttp3.OkHttpClient
import okhttp3.Request
import java.io.BufferedInputStream
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.io.InputStream
import java.net.InetAddress
import java.net.ServerSocket
import java.net.Socket
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.atomic.AtomicInteger
import kotlin.concurrent.thread

/** An answer as a gateway writes it: its status line, `headers` (each ending its line), and `body`, its length stated, its connection kept open for the next request. */
private fun written(status: String, headers: String, body: String): String =
    "HTTP/1.1 $status\r\n${headers}Content-Type: application/json\r\nContent-Length: ${body.toByteArray().size}\r\n\r\n$body"

/** A 200 whose body is an empty JSON object. */
internal val ANSWERED = written("200 OK", "", "{}")

/** A 503 that says to come back at once. */
internal val BACK_AT_ONCE = written("503 Service Unavailable", "Retry-After: 0\r\n", """{"error":"The gateway is not up"}""")

/**
 * A gateway on a socket of its own, which counts each request where it
 * arrives. It reads every request whole, those of a connection kept open one
 * after another, and answers the `n`th it reads, counting from 0 over every
 * connection, with what `answer` gives, written as it is; when that gives
 * nothing, it closes the request's connection unanswered.
 */
internal class CountingGateway(private val answer: (Int) -> String?) : AutoCloseable {
    private val server = ServerSocket(0, 50, InetAddress.getLoopbackAddress())
    val origin: String = "http://127.0.0.1:${server.localPort}"
    private val held = CopyOnWriteArrayList<Socket>()
    private val read = AtomicInteger()

    /** The path of each request it read, in the order it read them. */
    val asked = CopyOnWriteArrayList<String>()

    /** How many requests of `path` it read. */
    fun asked(path: String): Int = asked.count { it == path }

    init {
        thread(isDaemon = true) {
            while (!server.isClosed) {
                val socket = try {
                    server.accept()
                } catch (_: IOException) {
                    break
                }
                held += socket
                thread(isDaemon = true) { serve(socket) }
            }
        }
    }

    private fun serve(socket: Socket) {
        try {
            socket.use {
                val input = BufferedInputStream(it.getInputStream())
                while (true) {
                    val head = head(input) ?: return
                    val length = head.drop(1)
                        .firstOrNull { line -> line.substringBefore(':').trim().equals("content-length", ignoreCase = true) }
                        ?.substringAfter(':')?.trim()?.toInt() ?: 0
                    input.readNBytes(length)
                    asked += head.first().split(' ')[1].substringBefore('?')
                    val said = answer(read.getAndIncrement()) ?: return
                    it.getOutputStream().apply {
                        write(said.toByteArray())
                        flush()
                    }
                }
            }
        } catch (_: IOException) {
            // Closed by the client, or with the gateway.
        }
    }

    /** A request's head, its lines up to the blank one; null when the connection ended before one began. */
    private fun head(input: InputStream): List<String>? {
        val lines = mutableListOf<String>()
        val line = ByteArrayOutputStream()
        while (true) {
            val byte = input.read()
            if (byte == -1) return null
            if (byte == '\n'.code) {
                val text = line.toString(Charsets.US_ASCII).trimEnd('\r')
                line.reset()
                if (text.isEmpty()) return lines
                lines += text
            } else {
                line.write(byte)
            }
        }
    }

    /** Warm `http`'s connections: one request, answered, whose connection `http` keeps for the next. */
    fun warm(http: OkHttpClient) {
        http.newCall(Request.Builder().url("$origin/warm").build()).execute().use { it.body.string() }
    }

    override fun close() {
        server.close()
        held.forEach { it.close() }
    }
}
