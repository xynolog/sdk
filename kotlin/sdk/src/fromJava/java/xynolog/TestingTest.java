package xynolog;

import static java.util.concurrent.TimeUnit.SECONDS;
import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import kotlin.time.TimeSource;
import kotlinx.coroutines.Dispatchers;
import kotlinx.serialization.json.JsonElement;
import kotlinx.serialization.json.JsonElementKt;
import kotlinx.serialization.json.JsonObject;
import org.junit.jupiter.api.Test;
import xynolog.bus.BusKt;
import xynolog.bus.Operations;
import xynolog.channels.ChannelsKt;
import xynolog.identifiers.ConversationId;
import xynolog.identifiers.ResourceId;
import xynolog.identifiers.RunId;
import xynolog.testing.DeliveryOp;
import xynolog.testing.DeliverySubject;
import xynolog.testing.DropReply;
import xynolog.testing.FaultAction;
import xynolog.testing.FaultyTransport;
import xynolog.testing.InMemoryContent;
import xynolog.testing.LivenessKt;
import xynolog.testing.LivenessScenario;
import xynolog.testing.LivenessSpec;
import xynolog.testing.ScriptedSessions;
import xynolog.testing.SharedStorage;
import xynolog.testing.StubGateway;
import xynolog.testing.TestClient;
import xynolog.testing.TestSession;
import xynolog.testing.TestSessionKt;
import xynolog.testing.TestSessionOptions;
import xynolog.transport.Carried;
import xynolog.transport.Frame;
import xynolog.transport.PendingReply;
import xynolog.transport.ResourceHold;
import xynolog.types.Binary;
import xynolog.types.MediaUrl;
import xynolog.types.ResourceRepresentation;

/**
 * The testing module as a Java program's tests use it: doubles scripted from
 * Java, a test session and scripted sessions through their futures, and both
 * liveness harnesses run against subjects written in Java.
 */
final class TestingTest {
    private static JsonObject object(String name, String value) {
        return new JsonObject(Map.<String, JsonElement>of(name, JsonElementKt.JsonPrimitive(value)));
    }

    @Test
    void aJavaTestScriptsTheTransportAndReadsWhatWasAsked() throws Exception {
        TestClient made = new TestClient(new ClientTiming());
        FaultyTransport transport = made.getTransport();
        transport.queueReply("browse:kb-requested", List.of(object("name", "A KB")));
        JsonObject answered = BusKt.requestFuture(made.getClient().getTransport(), Operations.BROWSE_KB_REQUESTED, new JsonObject(Map.of()), 5_000).get(10, SECONDS);
        assertEquals(object("name", "A KB"), answered.get("response"));
        assertEquals("browse:kb-requested", transport.getRequestLog().get(0).getChannel());
        made.getClient().close();
        transport.close();
    }

    @Test
    void aJavaTestHoldsATestSessionAndScriptedSessions() throws Exception {
        TestSession session = TestSessionKt.createTestSessionFuture(new TestSessionOptions(new TestClient(new ClientTiming()), new TransportTiming())).get(10, SECONDS);
        assertNull(session.getSession().getToken().getValue());
        session.setToken("a-token");
        assertEquals("a-token", session.getSession().getToken().getValue());
        session.getClient().close();
        session.getSession().close();
        session.getTransport().close();

        // Each knowledge base's gateway answers a request with what it was asked.
        ScriptedSessions sessions = new ScriptedSessions(new ClientTiming(), new TransportTiming(), (kbId, operation, payload) -> new JsonObject(Map.<String, JsonElement>of(
                "kb", JsonElementKt.JsonPrimitive(kbId), "operation", JsonElementKt.JsonPrimitive(operation), "asked", payload)));
        sessions.queueRenewals("renewed");
        assertTrue(sessions.transports("kb-a").isEmpty());
        assertEquals(0, sessions.getRenewed());
        SharedStorage storage = new SharedStorage();
        List<String> heard = new ArrayList<>();
        storage.context().subscribe((key, value) -> {
            heard.add(key + "=" + value);
            return kotlin.Unit.INSTANCE;
        });
        storage.set("k", "v");
        assertEquals(List.of("k=v"), heard);
    }

    @Test
    void aJavaCompositionIsHeldToTheLivenessAxioms() {
        List<List<FaultAction>> dropped = List.of(List.of(DropReply.INSTANCE));
        LivenessSpec silent = new LivenessSpec(transport -> new LivenessScenario(List.of(new CompletableFuture<Void>()), List.of(), transport), 20, 1, 0, dropped);
        AssertionError caught = assertThrows(AssertionError.class, () -> LivenessKt.assertLivenessAxioms(silent));
        assertTrue(caught.getMessage().startsWith("L1: output #0 said nothing"), caught.getMessage());

        class Connection implements DeliverySubject {
            final List<String> delivered = new ArrayList<>();

            @Override
            public void write(String eventId) {
                delivered.add(eventId);
            }

            @Override
            public void transition() {}

            @Override
            public List<String> delivered() {
                return delivered;
            }
        }
        LivenessKt.assertExactlyOnceDelivery(Connection::new, LivenessKt.deliveryOps(20, 12, new Random(3)));
        assertEquals(List.of(DeliveryOp.Write, DeliveryOp.Transition), List.of(DeliveryOp.values()));
    }

    @Test
    void aJavaTestAnswersWhatNobodyQueuedAndDrawsItsFaults() throws Exception {
        FaultyTransport transport = new FaultyTransport(ChannelsKt.getBRIDGED_CHANNELS(), List.of(), (operation, payload) -> new JsonObject(Map.<String, JsonElement>of(
                "answered", JsonElementKt.JsonPrimitive(operation), "asked", payload)));
        TestClient made = new TestClient(new ClientTiming(), Dispatchers.getDefault(), TimeSource.Monotonic.INSTANCE, transport);
        JsonObject answered = BusKt.requestFuture(made.getClient().getTransport(), Operations.BROWSE_KB_REQUESTED, new JsonObject(Map.of()), 5_000).get(10, SECONDS);
        JsonObject response = JsonElementKt.getJsonObject(answered.get("response"));
        assertEquals(JsonElementKt.JsonPrimitive("browse:kb-requested"), response.get("answered"));
        assertTrue(response.containsKey("asked"));
        made.getClient().close();
        transport.close();

        assertTrue(LivenessKt.faultActions(new Random(1)) instanceof FaultAction);
        List<List<FaultAction>> schedules = LivenessKt.faultSchedules(3, new Random(1));
        assertEquals(3, schedules.size());
    }

    @Test
    void theDoublesTwinsAreCalledFromJava() throws Exception {
        ResourceId resource = new ResourceId("res-1");
        InMemoryContent content = new InMemoryContent();
        content.seed(resource, new ResourceRepresentation(new Binary("the bytes".getBytes(java.nio.charset.StandardCharsets.UTF_8)), "text/plain"));
        assertArrayEquals("the bytes".getBytes(java.nio.charset.StandardCharsets.UTF_8), content.getBinaryFuture(resource, null).get(10, SECONDS).getData().getValue());
        assertEquals("text/plain", content.getBinaryStreamFuture(resource, null).get(10, SECONDS).getContentType());
        // What nobody stored is not found, never read as nothing.
        assertThrows(ExecutionException.class, () -> content.getBinaryFuture(new ResourceId("res-2"), null).get(10, SECONDS));
        assertThrows(ExecutionException.class, () -> content.getResourceGraphFuture(resource).get(10, SECONDS));
        assertThrows(ExecutionException.class, () -> content.getAnnotationsFuture(resource).get(10, SECONDS));
        assertThrows(ExecutionException.class, () -> content.getAnchoredTextFuture(resource).get(10, SECONDS));
        ConversationId conversation = new ConversationId("c-1");
        assertThrows(ExecutionException.class, () -> content.getConversationFuture(conversation).get(10, SECONDS));
        assertThrows(ExecutionException.class, () -> content.getConversationRunFuture(conversation, new RunId("run-1")).get(10, SECONDS));
        assertEquals(8, content.getCalls().size());

        StubGateway gateway = new StubGateway();
        assertThrows(ExecutionException.class, () -> gateway.getMediaUrlFuture(resource, "9f86d081").get(10, SECONDS));
        MediaUrl address = MediaUrl.builder("http://kb.test/the-picture", 90).build();
        gateway.mediaUrl(address);
        assertEquals(address, gateway.getMediaUrlFuture(resource, "60303ae2").get(10, SECONDS));
        assertEquals(List.of("getMediaUrl res-1 9f86d081", "getMediaUrl res-1 60303ae2"), gateway.getCalls());

        FaultyTransport transport = new FaultyTransport(ChannelsKt.getBRIDGED_CHANNELS());
        transport.emitFuture("beckon:sparkle", object("annotationId", "ann-1"), resource, null).get(10, SECONDS);
        assertEquals(resource, transport.getEmitted().get(0).getScope());
        ResourceHold hold = transport.subscribeToResource(resource);
        assertEquals(1, transport.holds(resource));
        hold.close();
        assertEquals(0, transport.holds(resource));
        try (PendingReply pending = transport.trackReply("c-1", List.of("browse:kb-result"))) {
            CompletableFuture<Carried> reply = pending.frameFuture();
            transport.deliver(new Frame("browse:kb-result", object("response", "A KB"), "c-1", (ResourceId) null, null));
            assertEquals("c-1", reply.get(10, SECONDS).getCorrelationId());
        }
        transport.close();
    }
}
