package xynolog;

import static java.util.concurrent.TimeUnit.SECONDS;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertInstanceOf;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import io.opentelemetry.api.GlobalOpenTelemetry;
import io.opentelemetry.sdk.OpenTelemetrySdk;
import io.opentelemetry.sdk.common.CompletableResultCode;
import io.opentelemetry.sdk.trace.SdkTracerProvider;
import io.opentelemetry.sdk.trace.data.SpanData;
import io.opentelemetry.sdk.trace.export.SimpleSpanProcessor;
import io.opentelemetry.sdk.trace.export.SpanExporter;
import io.opentelemetry.sdk.trace.samplers.Sampler;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.Flow;
import java.util.concurrent.atomic.AtomicInteger;
import kotlinx.coroutines.flow.StateFlowKt;
import kotlinx.serialization.json.JsonElement;
import kotlinx.serialization.json.JsonElementKt;
import kotlinx.serialization.json.JsonObject;
import org.junit.jupiter.api.Test;
import xynolog.annotations.AnnotationsKt;
import xynolog.errors.BusRequestError;
import xynolog.errors.BusRequestErrorCode;
import xynolog.http.HttpContentTransport;
import xynolog.http.HttpTransport;
import xynolog.identifiers.JobId;
import xynolog.identifiers.ResourceId;
import xynolog.jobs.Claims;
import xynolog.jobs.HeldJob;
import xynolog.jobs.HeldYieldJob;
import xynolog.jobs.JobFilterKt;
import xynolog.jobs.RetriesKt;
import xynolog.jobs.WorkerChannelsKt;
import xynolog.transport.Events;
import xynolog.types.ClaimOptions;
import xynolog.types.ClaimRefusal;
import xynolog.types.FailureClass;
import xynolog.types.GenerationJobParams;
import xynolog.types.HeldJobStall;
import xynolog.types.Instrument;
import xynolog.types.JobCheckpoint;
import xynolog.types.JobFailure;
import xynolog.types.JobFilter;
import xynolog.types.JobProgress;
import xynolog.types.JobReached;
import xynolog.types.JobType;
import xynolog.types.JobYield;
import xynolog.types.Motivation;
import xynolog.types.YieldJobDone;
import xynolog.types.YieldJobFilter;
import xynolog.types.YieldJobFilterParams;

/**
 * A worker as a Java program writes one: claims taken over a gateway's wire,
 * each held job driven through its futures, settled once, and the claiming
 * stopped. And whether a job matches a filter, asked from Java.
 */
final class WorkerTest {
    private static final String RUNNING = "{\"status\":\"running\",\"metadata\":{\"id\":\"job-1\",\"type\":\"yield\",\"userId\":\"did:web:kb.example:users:u\","
            + "\"created\":\"2026-01-01T00:00:00.000Z\",\"revision\":2,\"retryCount\":0,\"maxRetries\":1},\"params\":{\"resourceId\":\"res-1\",\"yields\":\"resource\",\"title\":\"A summary\","
            + "\"storageUri\":\"file://summary.md\",\"context\":{\"focus\":{\"kind\":\"resource\",\"resource\":{\"@context\":\"https://schema.org\",\"@id\":\"res-1\","
            + "\"name\":\"A resource\",\"representations\":[]}},\"graph\":{\"nodes\":[],\"edges\":[]},\"metadata\":{}}},"
            + "\"startedAt\":\"2026-01-01T00:00:01.000Z\",\"progress\":{}}";

    /** Every job that yields a resource. */
    private static final List<JobFilter> GENERATIONS = List.of(YieldJobFilter.builder(YieldJobFilterParams.builder(JobYield.Resource).build()).build());

    /** A worker's client over a gateway that hands out one job and then has none pending, and acknowledges each commit. */
    private static final class Opened implements AutoCloseable {
        final Gateway gateway = new Gateway();
        final HttpTransport transport;
        final HttpContentTransport content;
        final XynologClient client;
        final AtomicInteger claimed = new AtomicInteger();

        Opened() throws Exception {
            List<String> channels = new ArrayList<>(WorkerChannelsKt.getJOB_CLAIM_CHANNELS());
            channels.addAll(WorkerChannelsKt.getJOB_COMMIT_CHANNELS());
            transport = new HttpTransport(gateway.origin(), StateFlowKt.<String>MutableStateFlow("token"), channels, new TransportTiming());
            content = new HttpContentTransport(transport);
            client = new XynologClient(transport, content, transport, new ClientTiming());
            gateway.answer = body -> {
                if (body.contains("\"channel\":\"mark:commit\"")) {
                    return "{\"channel\":\"mark:commit-ok\",\"payload\":{\"response\":{\"persisted\":1,\"annotationIds\":[\"ann-1\"]}},\"correlationId\":\"" + Gateway.correlationOf(body) + "\"}";
                }
                if (!body.contains("\"channel\":\"job:claim\"")) return null;
                String payload = claimed.getAndIncrement() == 0
                        ? "{\"response\":" + RUNNING + "}"
                        : "{\"message\":\"No pending job matches\",\"code\":\"none-pending\"}";
                String channel = payload.startsWith("{\"response\"") ? "job:claimed" : "job:claim-failed";
                return "{\"channel\":\"" + channel + "\",\"payload\":" + payload + ",\"correlationId\":\"" + Gateway.correlationOf(body) + "\"}";
            };
        }

        /** The next emit on `channel`, those on others passed over. */
        String next(String channel) throws InterruptedException {
            while (true) {
                String body = gateway.next();
                if (body.contains("\"channel\":\"" + channel + "\"")) return body;
            }
        }

        @Override
        public void close() {
            client.close();
            content.close();
            transport.close();
            gateway.close();
        }
    }

    /** The first thing `publisher` gives. */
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

    /** Everything `publisher` gives, once it ends. */
    private static <T> CompletableFuture<List<T>> all(Flow.Publisher<T> publisher) {
        CompletableFuture<List<T>> all = new CompletableFuture<>();
        List<T> given = new ArrayList<>();
        publisher.subscribe(new Flow.Subscriber<>() {
            @Override
            public void onSubscribe(Flow.Subscription subscription) {
                subscription.request(Long.MAX_VALUE);
            }

            @Override
            public void onNext(T item) {
                given.add(item);
            }

            @Override
            public void onError(Throwable error) {
                all.completeExceptionally(error);
            }

            @Override
            public void onComplete() {
                all.complete(given);
            }
        });
        return all;
    }

    @Test
    void aJavaWorkerClaimsHoldsAndSettlesAJob() throws Exception {
        try (Opened opened = new Opened()) {
            Claims claims = opened.client.getJob().claim(ClaimOptions.builder(GENERATIONS).build());
            HeldJob job = claims.nextFuture().get(10, SECONDS);
            HeldYieldJob held = assertInstanceOf(HeldYieldJob.class, job);
            assertEquals(new JobId("job-1"), held.getJobId());
            assertEquals(new ResourceId("res-1"), held.getResourceId());
            assertEquals(1L, held.getAttempt());
            assertNotNull(claims.vitals().getActiveJob());

            held.startFuture(List.of(Instrument.builder("gemma3:27b").provider("ollama").build())).get(10, SECONDS);
            String started = opened.next("job:start");
            assertTrue(started.contains("\"jobId\":\"job-1\"") && started.contains("\"instrument\":[{\"name\":\"gemma3:27b\",\"provider\":\"ollama\"}]"), started);
            held.progressFuture(JobProgress.builder(40.0).build()).get(10, SECONDS);
            assertTrue(opened.next("job:report-progress").contains("\"percentage\":40"));
            held.failFuture("the model refused", JobFailure.builder().failureClass(FailureClass.Deterministic).build(), List.of(Instrument.builder("pdfium").build())).get(10, SECONDS);
            String failed = opened.next("job:fail");
            assertTrue(failed.contains("\"willRetry\":false") && failed.contains("\"instrument\":[{\"name\":\"pdfium\"}]"), failed);
            assertTrue(held.getSettled());
            assertFalse(held.getCancelled().getValue());

            // Settled, the worker claims again, and none is pending.
            opened.next("job:claim");
            assertEquals(0L, claims.vitals().getJobsCompleted());
            assertNotNull(claims.vitals().getLastFinishedAt());
            claims.stopFuture().get(10, SECONDS);
            assertNull(claims.nextFuture().get(10, SECONDS));
        }
    }

    @Test
    void aJobAJavaWorkerLetsGoOfUnsettledIsFailed() throws Exception {
        try (Opened opened = new Opened()) {
            Claims claims = opened.client.getJob().claim(ClaimOptions.builder(GENERATIONS).build());
            HeldJob job = claims.nextFuture().get(10, SECONDS);
            job.close();
            assertTrue(opened.next("job:fail").contains("The worker let go of the job without settling it"));
            assertTrue(job.getSettled());
            claims.stopFuture().get(10, SECONDS);
        }
    }

    @Test
    void aJavaWorkerReadsWhatItWasHandedAndCompletesIt() throws Exception {
        try (Opened opened = new Opened()) {
            Claims claims = opened.client.getJob().claim(ClaimOptions.builder(GENERATIONS).build());
            Events<HeldJobStall> stalls = claims.stalled();
            HeldYieldJob held = assertInstanceOf(HeldYieldJob.class, claims.nextFuture().get(10, SECONDS));
            assertEquals(JobType.Yield, held.getJobType());
            assertNotNull(held.getParams());
            // Java reads the job's params as its verb's type, as the worker read them.
            assertEquals("A summary", assertInstanceOf(GenerationJobParams.class, held.getDescription()).getTitle());
            assertEquals(List.of(), held.getCompletedUnits());
            assertEquals(Map.of(), held.getUnitCursors());
            assertEquals(0L, held.getRetryCount());
            assertEquals(1L, held.getMaxRetries());
            assertNull(held.getAnnotationId());
            // The reply that handed the job over carried no trace: the job states a fresh one of its own, unsampled, as no tracer is installed.
            assertTrue(held.getTrace().getTraceparent().matches("00-[0-9a-f]{32}-[0-9a-f]{16}-00"), held.getTrace().getTraceparent());
            held.startFuture(null).get(10, SECONDS);
            assertFalse(opened.next("job:start").contains("instrument"));
            held.checkpointFuture(JobCheckpoint.builder(List.of("unit-1")).unitCursors(Map.of()).build()).get(10, SECONDS);
            assertTrue(opened.next("job:checkpoint").contains("unit-1"));
            // A batch of no annotations is no commit: nothing is sent.
            held.commitFuture(new ResourceId("res-1"), List.of(), null).get(10, SECONDS);
            held.commitFuture(new ResourceId("res-1"), List.of(AnnotationsKt.annotationOfResource(new ResourceId("res-1"), Motivation.Highlighting)), List.of(Instrument.builder("pdfium").build())).get(10, SECONDS);
            String committed = opened.next("mark:commit");
            assertTrue(committed.contains("\"annotations\":[{") && committed.contains("\"instrument\":[{\"name\":\"pdfium\"}]"), committed);
            held.completeFuture(YieldJobDone.builder(new ResourceId("res-2"), "A summary", false, 0, 0).build(), List.of(Instrument.builder("gemma3:27b").build())).get(10, SECONDS);
            String completed = opened.next("job:complete");
            assertTrue(completed.contains("res-2") && completed.contains("\"instrument\":[{\"name\":\"gemma3:27b\"}]"), completed);
            assertTrue(held.getSettled());
            claims.stopFuture().get(10, SECONDS);
            // The job never stalled, and the stalls end with the claims.
            assertEquals(List.of(), all(stalls.asPublisher()).get(10, SECONDS));
        }
    }

    @Test
    void aSettleDoesNotWaitForAJavaWorkersCommitWhichFailsAsClosed() throws Exception {
        try (Opened opened = new Opened()) {
            var answered = opened.gateway.answer;
            // The record answers no commit.
            opened.gateway.answer = body -> body.contains("\"channel\":\"mark:commit\"") ? null : answered.apply(body);
            Claims claims = opened.client.getJob().claim(ClaimOptions.builder(GENERATIONS).build());
            HeldJob held = claims.nextFuture().get(10, SECONDS);
            CompletableFuture<?> commit = held.commitFuture(new ResourceId("res-1"), List.of(AnnotationsKt.annotationOfResource(new ResourceId("res-1"), Motivation.Highlighting)), null);
            opened.next("mark:commit");
            assertFalse(commit.isDone());
            held.failFuture("the model timed out", JobFailure.builder().build(), null).get(10, SECONDS);
            opened.next("job:fail");
            Throwable failed = assertThrows(ExecutionException.class, () -> commit.get(10, SECONDS)).getCause();
            assertEquals(BusRequestErrorCode.Closed, assertInstanceOf(BusRequestError.class, failed).getReason());
            claims.stopFuture().get(10, SECONDS);
        }
    }

    /** Each span ended while the OpenTelemetry it was given to is installed. */
    private static final class Kept implements SpanExporter {
        final List<SpanData> spans = new CopyOnWriteArrayList<>();

        @Override
        public CompletableResultCode export(Collection<SpanData> ended) {
            spans.addAll(ended);
            return CompletableResultCode.ofSuccess();
        }

        @Override
        public CompletableResultCode flush() {
            return CompletableResultCode.ofSuccess();
        }

        @Override
        public CompletableResultCode shutdown() {
            return CompletableResultCode.ofSuccess();
        }
    }

    /** An OpenTelemetry with a tracer whose sampler is `sampler` and no propagator, installed as the process's: what it ends is kept. */
    private static Kept installed(Sampler sampler) {
        GlobalOpenTelemetry.resetForTest();
        Kept kept = new Kept();
        OpenTelemetrySdk.builder()
                .setTracerProvider(SdkTracerProvider.builder().setSampler(sampler).addSpanProcessor(SimpleSpanProcessor.create(kept)).build())
                .buildAndRegisterGlobal();
        return kept;
    }

    /** The job the claims hand over first, held and then let go of. */
    private static HeldJob claimedOnce(Opened opened) throws Exception {
        Claims claims = opened.client.getJob().claim(ClaimOptions.builder(GENERATIONS).build());
        HeldJob held = claims.nextFuture().get(10, SECONDS);
        claims.stopFuture().get(10, SECONDS);
        return held;
    }

    @Test
    void aJavaWorkersJobWhoseReplyCarriedNoTraceTakesTheTraceOfTheOneSpanOfNoParentThatMarkedItsArrival() throws Exception {
        Kept kept = installed(Sampler.alwaysOn());
        try (Opened opened = new Opened()) {
            HeldJob held = claimedOnce(opened);
            List<SpanData> arrivals = kept.spans.stream().filter(span -> span.getName().equals("bus.recv:job:claimed")).toList();
            assertEquals(1, arrivals.size());
            SpanData arrival = arrivals.get(0);
            assertFalse(arrival.getParentSpanContext().isValid());
            assertTrue(arrival.getSpanContext().isSampled());
            assertEquals("00-" + arrival.getTraceId() + "-" + arrival.getSpanId() + "-" + arrival.getSpanContext().getTraceFlags().asHex(), held.getTrace().getTraceparent());
        } finally {
            GlobalOpenTelemetry.resetForTest();
        }
    }

    @Test
    void aJavaWorkersJobWhoseArrivalTheSamplerDroppedStatesAFreshUnsampledTrace() throws Exception {
        Kept kept = installed(Sampler.alwaysOff());
        try (Opened opened = new Opened()) {
            HeldJob held = claimedOnce(opened);
            assertEquals(List.of(), kept.spans);
            assertTrue(held.getTrace().getTraceparent().matches("00-[0-9a-f]{32}-[0-9a-f]{16}-00"), held.getTrace().getTraceparent());
        } finally {
            GlobalOpenTelemetry.resetForTest();
        }
    }

    @Test
    void aJavaWorkerCancelsTheJobItHolds() throws Exception {
        try (Opened opened = new Opened()) {
            Claims claims = opened.client.getJob().claim(ClaimOptions.builder(GENERATIONS).build());
            HeldJob held = claims.nextFuture().get(10, SECONDS);
            held.startFuture(null).get(10, SECONDS);
            held.cancelFuture(JobReached.builder().completedUnits(List.of()).unitCursors(Map.of()).build()).get(10, SECONDS);
            assertTrue(opened.next("job:cancel").contains("\"jobId\":\"job-1\""));
            assertTrue(held.getSettled());
            claims.stopFuture().get(10, SECONDS);
        }
    }

    @Test
    void aClaimTheDispatcherRefusesIsSaidToAJavaWorker() throws Exception {
        try (Opened opened = new Opened()) {
            opened.gateway.answer = body -> body.contains("\"channel\":\"job:claim\"")
                    ? "{\"channel\":\"job:claim-failed\",\"payload\":{\"message\":\"This account may not claim\",\"code\":\"unauthorized\"},\"correlationId\":\""
                            + Gateway.correlationOf(body) + "\"}"
                    : null;
            Claims claims = opened.client.getJob().claim(ClaimOptions.builder(GENERATIONS).build());
            try (Events<ClaimRefusal> refused = claims.refused()) {
                // The worker claims once it is asked for a job.
                CompletableFuture<HeldJob> reading = claims.nextFuture();
                ClaimRefusal refusal = first(refused.asPublisher()).get(10, SECONDS);
                reading.cancel(true);
                assertEquals(BusRequestErrorCode.Unauthorized, refusal.getCode());
                assertEquals("This account may not claim", refusal.getMessage());
            }
            claims.stopFuture().get(10, SECONDS);
        }
    }

    @Test
    void whetherAJobMatchesAFilterIsAskedFromJava() {
        JsonObject filter = new JsonObject(Map.<String, JsonElement>of("jobType", JsonElementKt.JsonPrimitive("yield")));
        JsonObject yielding = new JsonObject(Map.<String, JsonElement>of("jobType", JsonElementKt.JsonPrimitive("yield"), "params", new JsonObject(Map.of())));
        JsonObject marking = new JsonObject(Map.<String, JsonElement>of("jobType", JsonElementKt.JsonPrimitive("mark")));
        assertTrue(JobFilterKt.jobMatchesFilter(filter, yielding));
        assertFalse(JobFilterKt.jobMatchesFilter(filter, marking));
    }

    @Test
    void whetherAFailedJobRunsAgainAndWhatACommitReadsAreAskedFromJava() {
        assertTrue(RetriesKt.willRetryAfter(0, 1, FailureClass.Transient));
        assertFalse(RetriesKt.willRetryAfter(1, 1, FailureClass.Transient));
        assertFalse(RetriesKt.willRetryAfter(0, 1, FailureClass.Deterministic));
        assertTrue(WorkerChannelsKt.getJOB_COMMIT_CHANNELS().contains("mark:commit-ok"));
    }
}
