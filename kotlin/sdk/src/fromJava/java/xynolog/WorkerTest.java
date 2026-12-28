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
import xynolog.jobs.Worker;
import xynolog.jobs.WorkerChannelsKt;
import xynolog.transport.Events;
import xynolog.types.ClaimRefusal;
import xynolog.types.FailureClass;
import xynolog.types.GenerationJobParams;
import xynolog.types.HeldJobStall;
import xynolog.types.InferenceLimits;
import xynolog.types.Instrument;
import xynolog.types.JobAttempt;
import xynolog.types.JobCheckpoint;
import xynolog.types.JobComplete;
import xynolog.types.JobFailed;
import xynolog.types.JobFailure;
import xynolog.types.JobFilter;
import xynolog.types.JobPending;
import xynolog.types.JobProgress;
import xynolog.types.JobReached;
import xynolog.types.JobReply;
import xynolog.types.JobType;
import xynolog.types.JobYield;
import xynolog.types.Motivation;
import xynolog.types.YieldJobDone;
import xynolog.types.YieldJobFilter;
import xynolog.types.YieldJobFilterParams;

/**
 * A worker as a Java program writes one: claims taken over a gateway's wire,
 * each held job driven through its futures, ended once, and the claiming
 * stopped. And whether a job matches a filter, asked from Java.
 */
final class WorkerTest {
    /** The answer to a claim that hands job-1 over, with what a resource is made from beside it. */
    private static final String CLAIMED = "{\"job\":" + Jobs.yielding("running", 2) + ",\"context\":{\"focus\":{\"kind\":\"resource\",\"resource\":"
            + "{\"@context\":\"https://schema.org\",\"@id\":\"res-1\",\"name\":\"A resource\",\"representations\":[]}},\"graph\":{\"nodes\":[],\"edges\":[]},\"metadata\":{}}}";

    /** Every job that yields a resource. */
    private static final List<JobFilter> GENERATIONS = List.of(YieldJobFilter.builder(YieldJobFilterParams.builder(JobYield.Resource).build()).build());

    /** The frame that answers the emit `body` on `channel` with `response`. */
    private static String reply(String channel, String body, String response) {
        return "{\"channel\":\"" + channel + "\",\"payload\":{\"response\":" + response + "},\"correlationId\":\"" + Gateway.correlationOf(body) + "\"}";
    }

    /** The frame that refuses the emit `body` on `channel`, with `failure`. */
    private static String refusal(String channel, String body, String failure) {
        return "{\"channel\":\"" + channel + "\",\"payload\":" + failure + ",\"correlationId\":\"" + Gateway.correlationOf(body) + "\"}";
    }

    private static boolean isOn(String channel, String body) {
        return body.contains("\"channel\":\"" + channel + "\"");
    }

    /**
     * A worker's client over a gateway that hands out one job and then has none
     * pending, takes each end as it is said, and acknowledges each commit.
     */
    private static final class Opened implements AutoCloseable {
        final Gateway gateway = new Gateway();
        final HttpTransport transport;
        final HttpContentTransport content;
        final XynologClient client;
        final AtomicInteger claimed = new AtomicInteger();
        final Worker worker = new Worker(GENERATIONS);

        Opened() throws Exception {
            List<String> channels = new ArrayList<>(WorkerChannelsKt.getJOB_CLAIM_CHANNELS());
            channels.addAll(WorkerChannelsKt.getJOB_COMMIT_CHANNELS());
            transport = new HttpTransport(gateway.origin(), StateFlowKt.<String>MutableStateFlow("token"), channels, new TransportTiming());
            content = new HttpContentTransport(transport);
            client = new XynologClient(transport, content, transport, new ClientTiming());
            gateway.answer = this::answered;
        }

        private String answered(String body) {
            if (isOn("job:register-workers", body)) return reply("job:register-workers-ok", body, "{\"held\":[]}");
            if (isOn("mark:commit", body)) return reply("mark:commit-ok", body, "{\"persisted\":1,\"annotationIds\":[\"ann-1\"]}");
            if (isOn("job:settle", body)) {
                String stands = body.contains("\"outcome\":\"completed\"") ? Jobs.yielding("complete", 3)
                        : body.contains("\"outcome\":\"failed\"") ? Jobs.yielding("failed", 3)
                        : Jobs.yielding("pending", 3);
                return reply("job:settle-ok", body, "{\"accepted\":true,\"job\":" + stands + "}");
            }
            if (!isOn("job:claim", body)) return null;
            return claimed.getAndIncrement() == 0
                    ? reply("job:claimed", body, CLAIMED)
                    : refusal("job:claim-failed", body, "{\"message\":\"No pending job matches\",\"code\":\"none-pending\"}");
        }

        /** The worker's claims. */
        Claims claims() {
            return client.getJob().claim(worker, null);
        }

        /** The next emit on `channel`, those on others passed over. */
        String next(String channel) throws InterruptedException {
            while (true) {
                String body = gateway.next();
                if (isOn(channel, body)) return body;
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
    void aJavaWorkerIsListedClaimsHoldsAJobAndSaysItsEnd() throws Exception {
        try (Opened opened = new Opened()) {
            Claims claims = opened.claims();
            HeldYieldJob held = assertInstanceOf(HeldYieldJob.class, claims.nextFuture().get(10, SECONDS));
            String id = opened.worker.getId().getValue();
            String listed = opened.next("job:register-workers");
            assertTrue(listed.contains("\"id\":\"" + id + "\"") && listed.contains("\"accepts\":[{\"jobType\":\"yield\",\"params\":{\"yields\":\"resource\"}}]"), listed);
            assertTrue(opened.next("job:claim").contains("\"worker\":\"" + id + "\""));
            assertEquals(new JobId("job-1"), held.getJobId());
            assertEquals(new ResourceId("res-1"), held.getResourceId());
            assertEquals(new JobAttempt(1), held.getAttempt());
            assertNotNull(claims.vitals().getActiveJob());

            held.progressFuture(JobProgress.builder(40.0).build()).get(10, SECONDS);
            assertTrue(opened.next("job:report-progress").contains("\"percentage\":40"));
            JobReply reply = held.failFuture("the model refused", JobFailure.builder().failureClass(FailureClass.Deterministic).build(), List.of(Instrument.builder("pdfium").build())).get(10, SECONDS);
            assertTrue(reply.getAccepted());
            assertInstanceOf(JobFailed.class, reply.getJob());
            String failed = opened.next("job:settle");
            assertTrue(failed.contains("\"outcome\":\"failed\"") && failed.contains("\"failureClass\":\"deterministic\"") && failed.contains("\"instrument\":[{\"name\":\"pdfium\"}]"), failed);
            assertTrue(held.getSettled());
            assertFalse(held.getCancelled().getValue());

            // Its end answered, the worker claims again, and none is pending.
            opened.next("job:claim");
            assertEquals(0L, claims.vitals().getJobsCompleted());
            assertNotNull(claims.vitals().getLastFinishedAt());
            claims.stopFuture().get(10, SECONDS);
            assertNull(claims.nextFuture().get(10, SECONDS));
        }
    }

    @Test
    void aJobAJavaWorkerClosesWithoutAnEndIsFailed() throws Exception {
        try (Opened opened = new Opened()) {
            Claims claims = opened.claims();
            HeldJob job = claims.nextFuture().get(10, SECONDS);
            job.close();
            assertTrue(opened.next("job:settle").contains("The worker let go of the job without settling it"));
            assertTrue(job.getSettled());
            claims.stopFuture().get(10, SECONDS);
        }
    }

    @Test
    void aJavaWorkerReadsWhatItWasHandedAndCompletesIt() throws Exception {
        try (Opened opened = new Opened()) {
            Claims claims = opened.claims();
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
            // The reply that handed the job over carried no trace: the job states a fresh one of its own, unsampled, as no tracer is installed.
            assertTrue(held.getTrace().getTraceparent().matches("00-[0-9a-f]{32}-[0-9a-f]{16}-00"), held.getTrace().getTraceparent());
            held.checkpointFuture(JobCheckpoint.builder(List.of("unit-1")).unitCursors(Map.of()).build()).get(10, SECONDS);
            assertTrue(opened.next("job:checkpoint").contains("unit-1"));
            // A batch of no annotations is no commit: nothing is sent.
            held.commitFuture(new ResourceId("res-1"), List.of(), null).get(10, SECONDS);
            held.commitFuture(new ResourceId("res-1"), List.of(AnnotationsKt.annotationOfResource(new ResourceId("res-1"), Motivation.Highlighting)), List.of(Instrument.builder("pdfium").build())).get(10, SECONDS);
            String committed = opened.next("mark:commit");
            assertTrue(committed.contains("\"annotations\":[{") && committed.contains("\"attempt\":1") && committed.contains("\"instrument\":[{\"name\":\"pdfium\"}]"), committed);
            JobReply reply = held.completeFuture(YieldJobDone.builder(false, 0, 0).build(), List.of(Instrument.builder("gemma3:27b").build())).get(10, SECONDS);
            assertInstanceOf(JobComplete.class, reply.getJob());
            String completed = opened.next("job:settle");
            assertTrue(completed.contains("\"result\":{\"truncated\":false") && completed.contains("\"instrument\":[{\"name\":\"gemma3:27b\"}]"), completed);
            assertTrue(held.getSettled());
            assertEquals(1L, claims.vitals().getJobsCompleted());
            claims.stopFuture().get(10, SECONDS);
            // The job never stalled, and the stalls end with the claims.
            assertEquals(List.of(), all(stalls.asPublisher()).get(10, SECONDS));
        }
    }

    @Test
    void anEndDoesNotWaitForAJavaWorkersCommitWhichFailsAsClosed() throws Exception {
        try (Opened opened = new Opened()) {
            var answered = opened.gateway.answer;
            // The record answers no commit.
            opened.gateway.answer = body -> isOn("mark:commit", body) ? null : answered.apply(body);
            Claims claims = opened.claims();
            HeldJob held = claims.nextFuture().get(10, SECONDS);
            CompletableFuture<?> commit = held.commitFuture(new ResourceId("res-1"), List.of(AnnotationsKt.annotationOfResource(new ResourceId("res-1"), Motivation.Highlighting)), null);
            opened.next("mark:commit");
            assertFalse(commit.isDone());
            held.failFuture("the model timed out", JobFailure.builder().build(), null).get(10, SECONDS);
            opened.next("job:settle");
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
        Claims claims = opened.claims();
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
    void aJavaWorkerGivesBackTheJobItHolds() throws Exception {
        try (Opened opened = new Opened()) {
            Claims claims = opened.claims();
            HeldJob held = claims.nextFuture().get(10, SECONDS);
            JobReply reply = held.releaseFuture(JobReached.builder().completedUnits(List.of("unit-1")).build(), null).get(10, SECONDS);
            assertInstanceOf(JobPending.class, reply.getJob());
            String released = opened.next("job:settle");
            assertTrue(released.contains("\"outcome\":\"released\"") && released.contains("\"completedUnits\":[\"unit-1\"]"), released);
            assertTrue(held.getSettled());
            claims.stopFuture().get(10, SECONDS);
        }
    }

    @Test
    void anEnginesLimitsAreSaidOnceAJavaWorkerKnowsThem() throws Exception {
        try (Opened opened = new Opened()) {
            Claims claims = opened.claims();
            claims.nextFuture().get(10, SECONDS);
            assertFalse(opened.next("job:register-workers").contains("\"limits\""));
            opened.worker.setLimits(InferenceLimits.builder(200_000, 8_000).build());
            assertTrue(opened.next("job:register-workers").contains("\"limits\":{\"contextTokens\":200000,\"maxOutputTokens\":8000}"));
            claims.stopFuture().get(10, SECONDS);
        }
    }

    @Test
    void aClaimTheDispatcherRefusesIsSaidToAJavaWorker() throws Exception {
        try (Opened opened = new Opened()) {
            var answered = opened.gateway.answer;
            opened.gateway.answer = body -> isOn("job:claim", body)
                    ? refusal("job:claim-failed", body, "{\"message\":\"The queue is not connected\",\"code\":\"peer-unavailable\"}")
                    : answered.apply(body);
            Claims claims = opened.claims();
            try (Events<ClaimRefusal> refused = claims.refused()) {
                // The worker claims once it is asked for a job.
                CompletableFuture<HeldJob> reading = claims.nextFuture();
                ClaimRefusal refusal = first(refused.asPublisher()).get(10, SECONDS);
                reading.cancel(true);
                assertEquals(BusRequestErrorCode.PeerUnavailable, refusal.getCode());
                assertEquals("The queue is not connected", refusal.getMessage());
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
    void whatACommitReadsIsAskedFromJava() {
        assertTrue(WorkerChannelsKt.getJOB_COMMIT_CHANNELS().contains("mark:commit-ok"));
    }
}
