package xynolog.http

import com.sun.net.httpserver.HttpExchange
import com.sun.net.httpserver.HttpServer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import xynolog.TransportTiming
import xynolog.identifiers.ResourceId
import xynolog.types.MediaUrl
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.URI
import java.util.concurrent.ConcurrentLinkedDeque
import java.util.concurrent.CopyOnWriteArrayList

/** One request as the gateway read it: what it asked, the credential it carried, and its body. */
private data class Arrived(val asked: String, val authorization: String?, val body: String)

/** A gateway that mints a media token with each of `answers`, in order, and answers every read with [PICTURE]. */
private class Minting(vararg answers: String) : AutoCloseable {
    private val script = ConcurrentLinkedDeque(answers.toList())
    private val server = HttpServer.create(InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0)
    val origin: String = "http://127.0.0.1:${server.address.port}"
    val arrived = CopyOnWriteArrayList<Arrived>()

    init {
        server.createContext("/") { exchange ->
            arrived += Arrived(
                "${exchange.requestMethod} ${exchange.requestURI}",
                exchange.requestHeaders.getFirst("Authorization"),
                String(exchange.requestBody.readAllBytes()),
            )
            if (exchange.requestMethod == "POST") answer(exchange, "application/json", script.removeFirst()) else answer(exchange, "image/png", PICTURE)
        }
        server.start()
    }

    private fun answer(exchange: HttpExchange, type: String, body: String) {
        val bytes = body.toByteArray()
        exchange.responseHeaders.add("Content-Type", type)
        exchange.sendResponseHeaders(200, bytes.size.toLong())
        exchange.responseBody.use { it.write(bytes) }
    }

    override fun close() = server.stop(0)
}

private const val PICTURE = "the picture"

/** An address that opens one file of a resource (protocol/contract/TRANSPORT-HTTP.md, An address that opens one file). */
class MediaUrlTest {
    @Test
    fun anAddressIsMadeOfTheTokenMintedForItsFileAndOpensItWithNoOtherCredential() = runBlocking {
        Minting("""{"token":"a&b=c+d","expiresInSeconds":90}""", """{"token":"the-next","expiresInSeconds":45}""").use { gateway ->
            val addresses = HttpTransport("${gateway.origin}/", MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                withTimeout(10_000) { List(2) { transport.getMediaUrl(ResourceId("res-1"), "sha256:9f86 d081") } }
            }
            val file = "/api/resources/res-1?checksum=sha256%3A9f86%20d081"
            assertEquals(
                listOf(
                    MediaUrl(url = "${gateway.origin}$file&token=a%26b%3Dc%2Bd", expiresInSeconds = 90),
                    MediaUrl(url = "${gateway.origin}$file&token=the-next", expiresInSeconds = 45),
                ),
                addresses,
            )
            val minting = Arrived("POST /api/tokens/media", "Bearer token", """{"resourceId":"res-1","checksum":"sha256:9f86 d081"}""")
            assertEquals(listOf(minting, minting), gateway.arrived)

            assertEquals(PICTURE, URI(addresses.first().url).toURL().readText())
            assertEquals(Arrived("GET $file&token=a%26b%3Dc%2Bd", null, ""), gateway.arrived.last())
        }
    }
}
