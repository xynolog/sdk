package xynolog.testing

import kotlinx.coroutines.Dispatchers
import xynolog.ClientTiming
import xynolog.XynologClient
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.storage.CachePersistence
import kotlin.coroutines.CoroutineContext
import kotlin.time.TimeSource

/**
 * A real `XynologClient` over doubles: its namespaces, its caches and its
 * deadlines are the client's own, and only what it speaks through is a
 * double. A test scripts the doubles (`transport`, `content`, `gateway`) and
 * observes through the client. A double a test does not give is one that
 * nothing is scripted to answer and that holds nothing. Whoever made the
 * client closes it, and whoever made the transport closes that. The client
 * keeps `timing`, as a real client's caller resolves it. Its work runs on
 * `context`, and its waits keep `clock`; a transport it makes
 * itself names a full client's channels (`BRIDGED_CHANNELS`) and delivers on
 * `context` too.
 */
public class TestClient @JvmOverloads constructor(
    timing: ClientTiming,
    context: CoroutineContext = Dispatchers.Default,
    clock: TimeSource = TimeSource.Monotonic,
    public val transport: FaultyTransport = FaultyTransport(BRIDGED_CHANNELS, context = context),
    public val content: InMemoryContent = InMemoryContent(),
    public val gateway: StubGateway = StubGateway(),
    persistence: CachePersistence? = null,
) {

    /** The client, over the doubles. */
    public val client: XynologClient = XynologClient(transport, content, gateway, timing, persistence, context, clock)
}
