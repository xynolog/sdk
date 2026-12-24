package xynolog;

import java.io.BufferedReader;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.InputStreamReader;
import java.net.InetAddress;
import java.net.ServerSocket;
import java.net.Socket;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.Flow;
import kotlinx.coroutines.flow.StateFlowKt;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import static java.nio.charset.StandardCharsets.UTF_8;
import static java.util.concurrent.TimeUnit.SECONDS;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertInstanceOf;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertTrue;
import xynolog.bus.Bus;
import xynolog.bus.Operations;
import xynolog.bus.Typed;
import xynolog.channels.Channels;
import xynolog.channels.ChannelsKt;
import xynolog.http.HttpContentTransport;
import xynolog.http.HttpTransport;
import xynolog.identifiers.ResourceId;
import xynolog.transport.Heard;
import xynolog.transport.Refused;
import xynolog.transport.Upload;
import xynolog.types.AddRepresentationResponse;
import xynolog.types.AddedRepresentationRole;
import xynolog.types.BeckonFocusEvent;
import xynolog.types.ByteSource;
import xynolog.types.ByteSources;
import xynolog.types.CreateResourceResponse;
import xynolog.types.EmptyObject;
import xynolog.types.FrameAddEntityTypeCommand;
import xynolog.types.FrameRefusal;
import xynolog.types.FrameRefusalReason;
import xynolog.types.PutBinaryRequest;
import xynolog.types.PutRepresentationRequest;
import xynolog.types.RepresentationRel;
import xynolog.types.ResourceRepresentation;
import xynolog.types.ResourceRepresentationStream;
import xynolog.types.StatusResponse;


/** The wire layer as a Java program calls it: a request through its future, a stream through its publisher, a request the program gives up, and content uploaded and read. */
final class WireTest {
    @Test
    void aRequestRoundTripsThroughItsFuture() throws Exception {
        try (Gateway gateway = new Gateway(); HttpTransport transport = new HttpTransport(gateway.origin(), StateFlowKt.MutableStateFlow("token"), ChannelsKt.getBRIDGED_CHANNELS(), new TransportTiming())) {
            gateway.answer = body -> "{\"channel\":\"frame:entity-type-add-ok\",\"payload\":{},\"correlationId\":\"" + Gateway.correlationOf(body) + "\"}";
            EmptyObject added = new Bus(transport, new ClientTiming()).requestFuture(Operations.FRAME_ADD_ENTITY_TYPE, FrameAddEntityTypeCommand.builder("Person").build(), 5_000).get(10, SECONDS);
            assertSame(EmptyObject.INSTANCE, added);
            assertTrue(gateway.next().contains("\"payload\":{\"tag\":\"Person\"}"));
        }
    }

    @Test
    void aStreamIsReadThroughItsPublisherAndARefusedFrameIsHeardInItsPlace() throws Exception {
        try (Gateway gateway = new Gateway(); HttpTransport transport = new HttpTransport(gateway.origin(), StateFlowKt.MutableStateFlow("token"), ChannelsKt.getBRIDGED_CHANNELS(), new TransportTiming())) {
            CompletableFuture<List<Heard<BeckonFocusEvent>>> both = new CompletableFuture<>();
            List<Heard<BeckonFocusEvent>> heard = new CopyOnWriteArrayList<>();
            try (Typed<BeckonFocusEvent> focus = new Bus(transport, new ClientTiming()).frames(Channels.BECKON_FOCUS)) {
                focus.asPublisher().subscribe(new Flow.Subscriber<>() {
                    @Override
                    public void onSubscribe(Flow.Subscription subscription) {
                        subscription.request(2);
                    }

                    @Override
                    public void onNext(Heard<BeckonFocusEvent> item) {
                        heard.add(item);
                        if (heard.size() == 2) {
                            both.complete(List.copyOf(heard));
                        }
                    }

                    @Override
                    public void onError(Throwable error) {
                        both.completeExceptionally(error);
                    }

                    @Override
                    public void onComplete() {}
                });
                gateway.send("{\"channel\":\"beckon:focus\",\"payload\":{\"annotationId\":\"ann-1\"}}");
                gateway.send("{\"channel\":\"beckon:focus\",\"payload\":{\"resourceId\":\"res-1\"}}");
                List<Heard<BeckonFocusEvent>> read = both.get(10, SECONDS);
                // Java tells a refusal from a frame by its status, or by its type.
                assertEquals(List.of("refused", "delivered"), read.stream().map(Heard::getStatus).toList());
                FrameRefusal refused = assertInstanceOf(Refused.class, read.get(0)).getRefusal();
                assertEquals("beckon:focus", refused.getChannel());
                assertEquals("payload.resourceId", refused.getMember());
                assertEquals(FrameRefusalReason.Lacks, refused.getReason());
                if (!(read.get(1) instanceof Heard.Delivered<BeckonFocusEvent> delivered)) {
                    throw new AssertionError("refused: " + read.get(1));
                }
                assertEquals(new ResourceId("res-1"), delivered.getFrame().getPayload().getResourceId());
            }
        }
    }

    @Test
    void aRequestCancelledFromJavaClosesItsConnection() throws Exception {
        try (ServerSocket server = new ServerSocket(0, 0, InetAddress.getLoopbackAddress());
                HttpTransport transport = new HttpTransport("http://127.0.0.1:" + server.getLocalPort(), StateFlowKt.<String>MutableStateFlow(null), ChannelsKt.getBRIDGED_CHANNELS(), new TransportTiming())) {
            CompletableFuture<StatusResponse> status = transport.getStatusFuture();
            try (Socket asked = server.accept();
                    BufferedReader request = new BufferedReader(new InputStreamReader(asked.getInputStream(), UTF_8))) {
                asked.setSoTimeout(10_000);
                for (String line = request.readLine(); line != null && !line.isEmpty(); line = request.readLine()) {
                    // The request's head, read whole before it is given up.
                }
                status.cancel(true);
                assertTrue(status.isCancelled());
                // Given up, the request's connection is closed: the server reads its end.
                assertEquals(-1, request.read());
            }
        }
    }

    @Test
    void eitherKindOfSourceIsBuiltFromJava(@TempDir Path directory) throws Exception {
        Path path = Files.write(directory.resolve("notes.txt"), "the bytes".getBytes(UTF_8));
        ByteSource.Held held = new ByteSource.Held(path);
        assertEquals(path, held.getPath());
        assertEquals(new ByteSource.Held(path), held);
        ByteSource.Produced sized = new ByteSource.Produced(() -> new ByteArrayInputStream("the bytes".getBytes(UTF_8)), 9L);
        assertEquals(Long.valueOf(9), sized.getLength());
        assertEquals("the bytes", new String(sized.getOpen().invoke().readAllBytes(), UTF_8));
        ByteSource.Produced unsized = new ByteSource.Produced(() -> new ByteArrayInputStream(new byte[0]), null);
        assertNull(unsized.getLength());
        ByteSource whole = ByteSources.byteSourceOf("the bytes".getBytes(UTF_8));
        assertInstanceOf(ByteSource.Produced.class, whole);
    }

    @Test
    void anUploadIsBuiltAndAwaitedFromJava() throws Exception {
        try (Gateway gateway = new Gateway();
                HttpTransport transport = new HttpTransport(gateway.origin(), StateFlowKt.<String>MutableStateFlow(null), ChannelsKt.getBRIDGED_CHANNELS(), new TransportTiming());
                HttpContentTransport content = new HttpContentTransport(transport)) {
            ByteSource file = ByteSources.byteSourceOf("the bytes".getBytes(UTF_8));
            PutRepresentationRequest thumbnail = PutRepresentationRequest.builder(ByteSources.byteSourceOf("small".getBytes(UTF_8)), "image/png", AddedRepresentationRole.Thumbnail, "file://notes.png").build();
            PutBinaryRequest request = PutBinaryRequest.builder("Notes", file, "text/plain", "file://notes.txt")
                    .representations(List.of(thumbnail))
                    .language("en")
                    .entityTypes(List.of("Concept"))
                    .sourceResourceId(new ResourceId("res-1"))
                    .build();
            assertEquals(request, PutBinaryRequest.builder("Notes", file, "text/plain", "file://notes.txt")
                    .representations(List.of(thumbnail)).language("en").entityTypes(List.of("Concept")).sourceResourceId(new ResourceId("res-1")).build());
            try (Upload<CreateResourceResponse> upload = content.putBinary(request)) {
                assertEquals(new ResourceId("res-2"), upload.awaitFuture().get(10, SECONDS).getResourceId());
            }
            String sent = new String(gateway.uploaded.get(10, SECONDS), UTF_8);
            assertTrue(sent.contains("the bytes") && sent.contains("Concept") && sent.contains("res-1") && sent.contains("small"), sent);
            try (Upload<AddRepresentationResponse> upload = content.putRepresentation(new ResourceId("res-1"), thumbnail)) {
                assertEquals(RepresentationRel.Thumbnail, upload.awaitFuture().get(10, SECONDS).getRepresentation().getRel());
            }
        }
    }

    @Test
    void aResourcesBytesAreReadWholeAndThroughAPublisherFromJava() throws Exception {
        try (Gateway gateway = new Gateway();
                HttpTransport transport = new HttpTransport(gateway.origin(), StateFlowKt.<String>MutableStateFlow(null), ChannelsKt.getBRIDGED_CHANNELS(), new TransportTiming());
                HttpContentTransport content = new HttpContentTransport(transport)) {
            ResourceRepresentation whole = content.getBinaryFuture(new ResourceId("res-1"), null).get(10, SECONDS);
            assertEquals("text/plain", whole.getContentType());
            assertEquals("the bytes", new String(whole.getData().getValue(), UTF_8));

            ResourceRepresentationStream stream = content.getBinaryStreamFuture(new ResourceId("res-1"), null).get(10, SECONDS);
            ByteArrayOutputStream read = new ByteArrayOutputStream();
            CompletableFuture<Void> ended = new CompletableFuture<>();
            stream.getStream().asPublisher().subscribe(new Flow.Subscriber<>() {
                @Override
                public void onSubscribe(Flow.Subscription subscription) {
                    subscription.request(Long.MAX_VALUE);
                }

                @Override
                public void onNext(byte[] piece) {
                    read.writeBytes(piece);
                }

                @Override
                public void onError(Throwable error) {
                    ended.completeExceptionally(error);
                }

                @Override
                public void onComplete() {
                    ended.complete(null);
                }
            });
            ended.get(10, SECONDS);
            assertEquals("the bytes", read.toString(UTF_8));
        }
    }
}
