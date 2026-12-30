package xynolog;

import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.Flow;
import kotlinx.coroutines.flow.StateFlowKt;
import org.junit.jupiter.api.Test;
import static java.nio.charset.StandardCharsets.UTF_8;
import static java.util.concurrent.TimeUnit.SECONDS;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertInstanceOf;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import xynolog.annotations.AnnotationsKt;
import xynolog.bus.Typed;
import xynolog.cache.Cached;
import xynolog.channels.Channels;
import xynolog.channels.ChannelsKt;
import xynolog.errors.BusRequestError;
import xynolog.errors.SpanRefusal;
import xynolog.errors.SpanRefusedError;
import xynolog.http.HttpContentTransport;
import xynolog.http.HttpTransport;
import xynolog.identifiers.AnnotationId;
import xynolog.identifiers.JobId;
import xynolog.identifiers.ResourceId;
import xynolog.identifiers.UserId;
import xynolog.mediatypes.MediaTypes;
import xynolog.transport.Heard;
import xynolog.transport.Upload;
import xynolog.types.Annotation;
import xynolog.types.BeckonHoverEvent;
import xynolog.types.ByteSources;
import xynolog.types.CacheState;
import xynolog.types.CreateFromTokenOptions;
import xynolog.types.CreateResourceResponse;
import xynolog.types.Delivered;
import xynolog.types.GatherAnnotationComplete;
import xynolog.types.HighlightingJobParams;
import xynolog.types.Job;
import xynolog.types.JobAnnouncement;
import xynolog.types.JobComplete;
import xynolog.types.JobPending;
import xynolog.types.JobRunning;
import xynolog.types.Motivation;
import xynolog.types.PutBinaryRequest;
import xynolog.types.QuotedText;
import xynolog.types.ReconciledSpan;
import xynolog.types.ReconciledSpanUniqueMatch;
import xynolog.types.TagSchema;
import xynolog.types.TextSpan;


/**
 * The client as a Java program calls it: each shape of what its namespaces
 * return consumed from Java, through a client over a gateway's wire, its
 * content and its own operations; and the annotations module's builders.
 */
final class ClientTest {
    private static final String CONTEXT = "{\"focus\":{\"kind\":\"resource\",\"resource\":{\"@context\":\"https://schema.org\",\"@id\":\"res-1\",\"name\":\"A resource\","
            + "\"representations\":[]}},\"graph\":{\"nodes\":[],\"edges\":[]},\"metadata\":{}}";

    /** A client over a gateway, and what it is over, closed together. */
    private static final class Opened implements AutoCloseable {
        final Gateway gateway = new Gateway();
        // The stream opens once there is a token to open it with.
        final HttpTransport transport = new HttpTransport(gateway.origin(), StateFlowKt.<String>MutableStateFlow("token"), ChannelsKt.getBRIDGED_CHANNELS(), new TransportTiming());
        final HttpContentTransport content = new HttpContentTransport(transport);
        final XynologClient client = new XynologClient(transport, content, transport, new ClientTiming());

        Opened() throws Exception {}

        @Override
        public void close() {
            client.close();
            content.close();
            transport.close();
            gateway.close();
        }
    }

    /** A reply on `channel` to the request an emit's body is. */
    private static String reply(String channel, String payload, String body) {
        return "{\"channel\":\"" + channel + "\",\"payload\":" + payload + ",\"correlationId\":\"" + Gateway.correlationOf(body) + "\"}";
    }

    /** Every item a publisher gives, until it ends. */
    private static <T> CompletableFuture<List<T>> everything(Flow.Publisher<T> publisher) {
        CompletableFuture<List<T>> ended = new CompletableFuture<>();
        List<T> items = new CopyOnWriteArrayList<>();
        publisher.subscribe(new Flow.Subscriber<>() {
            @Override
            public void onSubscribe(Flow.Subscription subscription) {
                subscription.request(Long.MAX_VALUE);
            }

            @Override
            public void onNext(T item) {
                items.add(item);
            }

            @Override
            public void onError(Throwable error) {
                ended.completeExceptionally(error);
            }

            @Override
            public void onComplete() {
                ended.complete(items);
            }
        });
        return ended;
    }

    /** The first item a publisher gives. */
    private static <T> CompletableFuture<T> first(Flow.Publisher<T> publisher) {
        CompletableFuture<T> first = new CompletableFuture<>();
        publisher.subscribe(new Flow.Subscriber<>() {
            @Override
            public void onSubscribe(Flow.Subscription subscription) {
                subscription.request(1);
            }

            @Override
            public void onNext(T item) {
                first.complete(item);
            }

            @Override
            public void onError(Throwable error) {
                first.completeExceptionally(error);
            }

            @Override
            public void onComplete() {}
        });
        return first;
    }

    /** What a typed read heard, as the frame it is: a refusal fails the test. */
    private static <P> Delivered<P> delivered(Heard<P> heard) {
        if (heard instanceof Heard.Delivered<P> read) {
            return read.getFrame();
        }
        throw new AssertionError("refused: " + heard);
    }

    @Test
    void aPromiseIsAFutureAndTheYieldNamespaceIsAQualifiedCall() throws Exception {
        try (Opened opened = new Opened()) {
            opened.gateway.answer = body -> reply("frame:entity-type-add-ok", "{\"response\":{\"changed\":true}}", body);
            assertTrue(opened.client.getFrame().addEntityTypeFuture("Person", null).get(10, SECONDS));
            assertTrue(opened.gateway.next().contains("\"payload\":{\"tag\":\"Person\"}"));
            // Java's contextual `yield` is a statement's, and a namespace reached through its getter is no statement.
            assertNotNull(opened.client.getYield());
        }
    }

    @Test
    void aDriveSaysHowManyItReachedAndASignalReachesTheClientsOwnBus() throws Exception {
        try (Opened opened = new Opened()) {
            Long reached = opened.client.getBeckon().attentionFuture(new ResourceId("res-1"), new AnnotationId("ann-1")).get(10, SECONDS);
            assertEquals(1L, reached);
            try (Typed<BeckonHoverEvent> hovers = opened.client.getBus().frames(Channels.BECKON_HOVER, null)) {
                CompletableFuture<Heard<BeckonHoverEvent>> hovered = first(hovers.asPublisher());
                opened.client.getBeckon().hover(new AnnotationId("ann-1"));
                assertEquals(new AnnotationId("ann-1"), delivered(hovered.get(10, SECONDS)).getPayload().getAnnotationId());
            }
        }
    }

    /** The frame that announces job-1 in the state `status` at `revision`. */
    private static String announcing(String status, int revision) {
        return "{\"channel\":\"job:announce\",\"payload\":" + Jobs.announcement(Jobs.marking(status, revision)) + "}";
    }

    @Test
    void anEventIsReadThroughItsPublisher() throws Exception {
        try (Opened opened = new Opened(); Typed<JobAnnouncement> announcements = opened.client.getJob().announce()) {
            CompletableFuture<Heard<JobAnnouncement>> announced = first(announcements.asPublisher());
            opened.gateway.send(announcing("running", 2));
            assertInstanceOf(JobRunning.class, delivered(announced.get(10, SECONDS)).getPayload().getJob());
        }
    }

    @Test
    void aRunningOperationIsAwaitedOrReadFromJava() throws Exception {
        try (Opened opened = new Opened()) {
            opened.gateway.answer = body -> reply("gather:complete", "{\"annotationId\":\"ann-1\",\"response\":" + CONTEXT + "}", body);
            GatherAnnotationComplete awaited = opened.client.getGather().annotation(new ResourceId("res-1"), new AnnotationId("ann-1"), null).awaitFuture().get(10, SECONDS);
            assertEquals(new AnnotationId("ann-1"), awaited.getAnnotationId());
            List<GatherAnnotationComplete> read = everything(opened.client.getGather().annotation(new ResourceId("res-1"), new AnnotationId("ann-1"), null).asPublisher()).get(10, SECONDS);
            assertEquals(List.of(awaited), read);
        }
    }

    @Test
    void aDelegationIsFollowedFromJava() throws Exception {
        try (Opened opened = new Opened()) {
            opened.gateway.answer = body -> body.contains("\"channel\":\"job:create\"") ? reply("job:created", "{\"response\":" + Jobs.marking("pending", 1) + "}", body) : null;
            CompletableFuture<List<Job>> stood = everything(opened.client.getMark().delegate(new ResourceId("res-1"), HighlightingJobParams.builder().build(), null).asPublisher());
            assertTrue(opened.gateway.next().contains("\"jobType\":\"mark\""));
            opened.gateway.send(announcing("complete", 2));
            List<Job> followed = stood.get(10, SECONDS);
            assertInstanceOf(JobPending.class, followed.get(0));
            assertInstanceOf(JobComplete.class, followed.get(1));
            assertEquals(2, followed.size());

            CompletableFuture<JobComplete> awaited =
                    opened.client.getMark().delegate(new ResourceId("res-1"), HighlightingJobParams.builder().build(), new UserId("did:web:kb.example:users:w")).awaitFuture();
            assertTrue(opened.gateway.next().contains("\"askedOf\":\"did:web:kb.example:users:w\""));
            opened.gateway.send(announcing("complete", 2));
            assertEquals(new JobId("job-1"), awaited.get(10, SECONDS).getMetadata().getId());
        }
    }

    @Test
    void anUploadAndAResourcesTextAreHadFromJava() throws Exception {
        try (Opened opened = new Opened()) {
            PutBinaryRequest request = PutBinaryRequest.builder("Notes", ByteSources.byteSourceOf("the bytes".getBytes(UTF_8)), "text/plain", "file://notes.txt").build();
            try (Upload<CreateResourceResponse> upload = opened.client.getYield().resource(request)) {
                assertEquals(new ResourceId("res-2"), upload.awaitFuture().get(10, SECONDS).getResourceId());
            }
            assertEquals("the bytes", opened.client.getBrowse().resourceContentFuture(new ResourceId("res-1")).get(10, SECONDS));
        }
    }

    @Test
    void aCloneIsMadeFromItsTokenFromJava() throws Exception {
        try (Opened opened = new Opened()) {
            String source = "{\"@context\":\"https://schema.org\",\"@id\":\"res-1\",\"name\":\"A resource\",\"representations\":[{\"mediaType\":\"text/markdown\",\"checksum\":\"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08\",\"rel\":\"display\"}]}";
            opened.gateway.answer = body -> reply("yield:clone-resource-result", "{\"response\":{\"sourceResource\":" + source + ",\"expiresAt\":\"2030-01-01T00:00:00.000Z\"}}", body);
            String place = "file://drafts/" + MediaTypes.storageFileName("Second", MediaTypes.cloneFormat("text/markdown"));
            assertEquals(new ResourceId("res-2"), opened.client.getYield().createFromTokenFuture(CreateFromTokenOptions.builder("tok-1", "A Copy", "hello", place).build()).get(10, SECONDS).getResourceId());
            String sent = new String(opened.gateway.uploaded.get(10, SECONDS), UTF_8);
            assertTrue(sent.contains("file://drafts/second.md") && sent.contains("text/markdown") && sent.contains("tok-1"), sent);
        }
    }

    @Test
    void aQuoteIsReconciledAndItsAnnotationBuiltFromJava() {
        String text = "Ada Lovelace wrote the first algorithm.";
        ReconciledSpan found = AnnotationsKt.reconcile(text, QuotedText.builder("Lovelace").build());
        assertInstanceOf(ReconciledSpanUniqueMatch.class, found);
        Annotation built = AnnotationsKt.annotationOfSpan(text, AnnotationsKt.toTextSpan(found), new ResourceId("res-1"), Motivation.Highlighting);
        assertEquals("Lovelace", AnnotationsKt.annotationExactText(built));
        SpanRefusedError refused = assertThrows(SpanRefusedError.class,
                () -> AnnotationsKt.annotationOfSpan(text, TextSpan.builder(0, 99, "Ada").build(), new ResourceId("res-1"), Motivation.Highlighting));
        assertEquals(SpanRefusal.SpanOutOfRange, refused.getReason());
    }

    @Test
    void aLiveQueryIsReadThroughItsPublisherAndItsStatesAreValuesJavaTellsApart() throws Exception {
        try (Opened opened = new Opened()) {
            // A subscriber that falls behind is given the latest state, not each one it missed, so the types are answered once it has been given the state before them.
            CompletableFuture<Void> pending = new CompletableFuture<>();
            opened.gateway.answer = body -> {
                if (body.contains("\"channel\":\"browse:entity-types-requested\"")) {
                    pending.orTimeout(10, SECONDS).join();
                    return reply("browse:entity-types-result", "{\"response\":{\"entityTypes\":[\"Person\"]}}", body);
                }
                if (body.contains("\"channel\":\"browse:tag-schemas-requested\"")) return reply("browse:tag-schemas-failed", "{\"message\":\"no schemas here\"}", body);
                return null;
            };
            Cached<List<String>> types = opened.client.getBrowse().entityTypes();
            List<String> seen = new CopyOnWriteArrayList<>();
            CompletableFuture<List<String>> value = new CompletableFuture<>();
            types.asPublisher().subscribe(new Flow.Subscriber<>() {
                @Override
                public void onSubscribe(Flow.Subscription subscription) {
                    subscription.request(Long.MAX_VALUE);
                }

                @Override
                public void onNext(CacheState<List<String>> state) {
                    // The three states are values: Java tells them apart by their classes.
                    if (state instanceof CacheState.Pending) {
                        seen.add("pending");
                        pending.complete(null);
                    } else if (state instanceof CacheState.Ready<List<String>> ready) {
                        seen.add("ready");
                        value.complete(ready.getValue());
                    } else if (state instanceof CacheState.Failed failed) {
                        seen.add("failed");
                        value.completeExceptionally(failed.getError());
                    }
                }

                @Override
                public void onError(Throwable error) {
                    value.completeExceptionally(error);
                }

                @Override
                public void onComplete() {}
            });
            assertEquals(List.of("Person"), value.get(10, SECONDS));
            assertEquals(List.of("pending", "ready"), seen);
            assertEquals(List.of("Person"), types.freshFuture().get(10, SECONDS));

            // A failure is a state, given after the query's one retry has failed too.
            CompletableFuture<CacheState.Failed> failed = new CompletableFuture<>();
            opened.client.getBrowse().tagSchemas().asPublisher().subscribe(new Flow.Subscriber<>() {
                @Override
                public void onSubscribe(Flow.Subscription subscription) {
                    subscription.request(Long.MAX_VALUE);
                }

                @Override
                public void onNext(CacheState<List<TagSchema>> state) {
                    if (state instanceof CacheState.Failed failure) failed.complete(failure);
                }

                @Override
                public void onError(Throwable error) {
                    failed.completeExceptionally(error);
                }

                @Override
                public void onComplete() {}
            });
            assertEquals("bus.rejected", assertInstanceOf(BusRequestError.class, failed.get(10, SECONDS).getError()).getCode());
        }
    }
}
