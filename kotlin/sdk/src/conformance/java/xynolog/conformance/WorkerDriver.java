package xynolog.conformance;

import io.opentelemetry.api.GlobalOpenTelemetry;
import io.opentelemetry.api.trace.Span;
import io.opentelemetry.api.trace.SpanKind;
import io.opentelemetry.context.Scope;
import io.opentelemetry.sdk.OpenTelemetrySdk;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.Flow;
import java.util.function.Consumer;
import java.util.function.Function;
import kotlin.Unit;
import kotlinx.coroutines.flow.StateFlowKt;
import kotlinx.serialization.json.JsonArray;
import kotlinx.serialization.json.JsonElement;
import kotlinx.serialization.json.JsonNull;
import kotlinx.serialization.json.JsonObject;
import kotlinx.serialization.json.JsonPrimitive;
import xynolog.XynologClient;
import xynolog.errors.TransportError;
import xynolog.http.HttpContentTransport;
import xynolog.http.HttpTransport;
import xynolog.identifiers.ResourceId;
import xynolog.jobs.Claims;
import xynolog.jobs.HeldJob;
import xynolog.jobs.HeldMarkJob;
import xynolog.jobs.HeldYieldJob;
import xynolog.jobs.Worker;
import xynolog.jobs.WorkerChannelsKt;
import xynolog.telemetry.TelemetryKt;
import xynolog.transport.ResourceHold;
import xynolog.types.ClaimOptions;
import xynolog.types.ClaimRefusal;
import xynolog.types.ConformanceDriverLineClaimed;
import xynolog.types.ConformanceDriverLineErrorStream;
import xynolog.types.ConformanceDriverLineRefused;
import xynolog.types.ConformanceDriverLineSignalled;
import xynolog.types.ConformanceDriverLineStalled;
import xynolog.types.ConformanceDriverLineState;
import xynolog.types.ConformanceFailure;
import xynolog.types.ConformanceHeldJob;
import xynolog.types.ConformanceHeldJobDescription;
import xynolog.types.ConnectionState;
import xynolog.types.FailureClass;
import xynolog.types.HeldJobRecord;
import xynolog.types.HeldJobStall;
import xynolog.types.Instrument;
import xynolog.types.JobCheckpoint;
import xynolog.types.JobFailure;
import xynolog.types.JobReached;
import xynolog.types.JobReply;
import xynolog.types.TraceCarrier;
import xynolog.types.UnitCursor;

/**
 * The worker driver: a worker written on this SDK in Java, as
 * protocol/conformance/worker drives it (its README states the protocol). It
 * reaches the worker's surface only as a Java worker's author does: `job.claim`
 * on the client, the claims it returns, and the held jobs they hand out, each
 * call through its future.
 *
 * As a worker's code does, it runs each job it is handed in a span of its own,
 * `job:{jobType}` carrying the job's id as `job.id`: opened in the trace the job
 * states, where the job is handed to it, and ended once it has settled the job.
 * Everything it does for the job it does with that span current, so each
 * message the job sends continues the job's trace. An operation given
 * `continuing`, a W3C `traceparent`, is run instead as a worker's code serving
 * something else runs it: in a span of its own, `elsewhere`, whose parent is
 * that trace context, carrying no `job.id`, and ended once the operation is.
 *
 * The end of its input is not a stop: the driver then ends as a worker that is
 * killed does, closing its client and transport and saying nothing more. Only
 * `close` stops the worker, which lets go of a job it holds first.
 */
public final class WorkerDriver {
    private HttpTransport transport;
    private HttpContentTransport content;
    private XynologClient client;
    private ClaimOptions claimWaits;
    /** The worker, from the first `claim` on: a later client is given it too. */
    private Worker worker;
    private Claims claims;
    private HeldJob job;
    private Span span;
    private ConnectionState reported;
    private final List<ResourceHold> holds = new ArrayList<>();
    private final List<Flow.Subscription> telling = new ArrayList<>();

    // ── What it writes ──────────────────────────────────────────────

    // ── What it reads ───────────────────────────────────────────────

    private static String text(JsonObject args, String name) {
        JsonElement value = args.get(name);
        if (!(value instanceof JsonPrimitive primitive) || !primitive.isString()) throw new Misuse(name + " must be text");
        return primitive.getContent();
    }

    private static List<String> texts(JsonObject args, String name) {
        JsonElement value = args.get(name);
        if (!(value instanceof JsonArray listed)) throw new Misuse(name + " must be a list of text");
        List<String> read = new ArrayList<>();
        for (JsonElement each : listed) {
            if (!(each instanceof JsonPrimitive primitive) || !primitive.isString()) throw new Misuse(name + " must be a list of text");
            read.add(primitive.getContent());
        }
        return read;
    }

    private static JsonObject object(JsonObject args, String name) {
        if (!(args.get(name) instanceof JsonObject stated)) throw new Misuse(name + " must be an object");
        return stated;
    }

    private static Map<String, UnitCursor> cursors(JsonObject args) {
        return args.containsKey("unitCursors") ? Stated.cursors(args.get("unitCursors")) : null;
    }

    private static List<String> units(JsonObject args) {
        return args.containsKey("completedUnits") ? texts(args, "completedUnits") : null;
    }

    private static List<Instrument> instrument(JsonObject args) {
        return args.containsKey("instrument") ? Stated.instrument(args.get("instrument")) : null;
    }

    // ── Telling the suite what the worker is told ───────────────────

    /** Read every item `publisher` gives, as it gives it; the reading is ended when the driver is done. */
    private synchronized <T> void reading(Flow.Publisher<T> publisher, Consumer<T> each) {
        publisher.subscribe(new Flow.Subscriber<>() {
            @Override
            public void onSubscribe(Flow.Subscription subscription) {
                synchronized (WorkerDriver.this) {
                    telling.add(subscription);
                }
                subscription.request(Long.MAX_VALUE);
            }

            @Override
            public void onNext(T item) {
                each.accept(item);
            }

            @Override
            public void onError(Throwable error) {}

            @Override
            public void onComplete() {}
        });
    }

    private synchronized void report(ConnectionState state) {
        if (state == reported) return;
        reported = state;
        Say.line(ConformanceDriverLineState.builder(state.getValue()).build());
    }

    // ── The held job and its span ───────────────────────────────────

    private synchronized HeldJob held() {
        if (job == null || span == null) throw new Misuse("the worker has held no job");
        return job;
    }

    /** `handed` as a claimed line reports it: its record, and its description as its verb's. */
    private static ConformanceHeldJob heldJobOf(HeldJob handed) {
        ConformanceHeldJobDescription description;
        if (handed instanceof HeldMarkJob mark) description = mark.getDescription();
        else if (handed instanceof HeldYieldJob yielding) description = yielding.getDescription();
        else throw new IllegalStateException("a held job of no verb: " + handed.getClass());
        HeldJobRecord record = handed.getRecord();
        return ConformanceHeldJob.builder(record.getJobId(), record.getJobType(), record.getResourceId(),
                record.getParams(), record.getAttempt(), record.getCompletedUnits(), record.getUnitCursors(), record.getRetryCount(),
                record.getMaxRetries(), description).build();
    }

    /** Hold `handed`, and open the span it is run in: in the trace the job states. */
    private synchronized void hold(HeldJob handed) {
        span = TelemetryKt.continuing(handed.getTrace(), () -> GlobalOpenTelemetry.getTracer("xynolog-conformance-driver")
                .spanBuilder("job:" + handed.getJobType().getValue())
                .setSpanKind(SpanKind.CONSUMER)
                .setAttribute("job.id", handed.getJobId().getValue())
                .startSpan());
        job = handed;
    }

    /**
     * Something done for the held job, called with its span current, or, given
     * `continuing`, with a span `elsewhere` current: the job's future.
     */
    private <T> CompletableFuture<T> working(JsonObject args, Function<HeldJob, CompletableFuture<T>> call) {
        HeldJob held = held();
        if (args.containsKey("continuing")) {
            Span elsewhere = elsewhere(text(args, "continuing"));
            CompletableFuture<T> done;
            try {
                done = calledIn(elsewhere, held, call);
            } catch (RuntimeException failed) {
                elsewhere.end();
                throw failed;
            }
            return done.whenComplete((_, _) -> elsewhere.end());
        }
        Span current;
        synchronized (this) {
            current = span;
        }
        return calledIn(current, held, call);
    }

    private static <T> CompletableFuture<T> calledIn(Span current, HeldJob held, Function<HeldJob, CompletableFuture<T>> call) {
        Scope inSpan = current.makeCurrent();
        try {
            return call.apply(held);
        } finally {
            inSpan.close();
        }
    }

    /** What the held job says of its work, settling the operation. */
    private CompletableFuture<JsonElement> saying(JsonObject args, Function<HeldJob, CompletableFuture<Unit>> call) {
        return working(args, call).thenApply(_ -> JsonNull.INSTANCE);
    }

    /** A span of its own, as a worker's code serving something else is in: a child of `traceparent`, and not of the job's span. */
    private static Span elsewhere(String traceparent) {
        return TelemetryKt.continuing(TraceCarrier.builder(traceparent).build(), () -> GlobalOpenTelemetry.getTracer("xynolog-conformance-driver")
                .spanBuilder("elsewhere")
                .startSpan());
    }

    /** The end of the held job's attempt, settling the operation with what the queue answered: the job's span ends once that is done, however it went. */
    private CompletableFuture<JsonElement> settling(JsonObject args, Function<HeldJob, CompletableFuture<JobReply>> call) {
        Span ending;
        synchronized (this) {
            ending = span;
        }
        return working(args, call).whenComplete((_, _) -> ending.end()).thenApply(Stated::written);
    }

    // ── The operations ──────────────────────────────────────────────

    private synchronized XynologClient opened() {
        if (client == null) throw new Misuse("no transport is open");
        return client;
    }

    private synchronized Claims claiming() {
        if (claims == null) throw new Misuse("the worker is not claiming");
        return claims;
    }

    /**
     * Open a client. One that was open is closed first, as the client of a
     * worker whose token is gone: its claims go with it, and the worker, with
     * the job it holds, does not.
     */
    private JsonElement open(JsonObject args) {
        XynologClient before;
        synchronized (this) {
            before = client;
        }
        if (before != null) dispose(before);
        WorkerTiming timing = Stated.workerTiming(args.containsKey("timing") ? object(args, "timing") : new JsonObject(Map.of()));
        boolean commits = false;
        if (args.containsKey("commits")) {
            if (!(args.get("commits") instanceof JsonPrimitive stated) || stated.isString() || !Set.of("true", "false").contains(stated.getContent())) {
                throw new Misuse("commits must be a boolean");
            }
            commits = Boolean.parseBoolean(stated.getContent());
        }
        // What a worker's stream names for its claims, and for its commits when it will make any, and no more.
        List<String> channels = new ArrayList<>(WorkerChannelsKt.getJOB_CLAIM_CHANNELS());
        if (commits) channels.addAll(WorkerChannelsKt.getJOB_COMMIT_CHANNELS());
        HttpTransport made = new HttpTransport(text(args, "baseUrl"), StateFlowKt.MutableStateFlow(text(args, "token")), channels, timing.getTransport());
        // Taken at once, so every failure from the first request on is heard.
        reading(made.failures().asPublisher(), (TransportError error) -> Say.line(ConformanceDriverLineErrorStream.builder(ProtocolKt.failure(error)).build()));
        reading(made.getState().asPublisher(), (Optional<ConnectionState> state) -> state.ifPresent(this::report));
        synchronized (this) {
            transport = made;
            content = new HttpContentTransport(made);
            client = new XynologClient(made, content, made, timing.getClient());
            claimWaits = timing.getClaimWaits();
            claims = null;
            reported = null;
        }
        return JsonNull.INSTANCE;
    }

    /** A worker that stops: what it still holds is let go of first. */
    private CompletableFuture<JsonElement> close() {
        XynologClient opened = opened();
        Claims stopping;
        synchronized (this) {
            stopping = claims;
        }
        CompletableFuture<?> stopped = stopping == null ? CompletableFuture.completedFuture(null) : stopping.stopFuture();
        // On a thread of its own: what the client's own coroutine ends cannot close the client.
        return stopped.thenApplyAsync(ignored -> {
            dispose(opened);
            return JsonNull.INSTANCE;
        });
    }

    private JsonElement subscribeResource(JsonObject args) {
        HttpTransport opened;
        synchronized (this) {
            opened = transport;
        }
        if (opened == null) throw new Misuse("no transport is open");
        ResourceId resource;
        try {
            resource = new ResourceId(text(args, "resource"));
        } catch (IllegalArgumentException notAnId) {
            throw new Misuse("resource is not a resource's id: " + notAnId.getMessage());
        }
        ResourceHold hold = opened.subscribeToResource(resource);
        synchronized (this) {
            holds.add(hold);
        }
        return JsonNull.INSTANCE;
    }

    /** The worker a case states: what it takes, and the engine it does it with. */
    private static Worker workerOf(JsonObject args) {
        return new Worker(Stated.accepts(args.get("accepts")),
                args.containsKey("engine") ? Stated.engine(args.get("engine")) : null,
                args.containsKey("limits") ? Stated.limits(args.get("limits")) : null);
    }

    /** The worker's engine has these limits from now on. */
    private JsonElement limits(JsonObject args) {
        Worker made;
        synchronized (this) {
            made = worker;
        }
        if (made == null) throw new Misuse("no worker was made");
        made.setLimits(Stated.limits(object(args, "limits")));
        return JsonNull.INSTANCE;
    }

    /** Begin claiming, and say what the claims hand out and tell. */
    private JsonElement claim(JsonObject args) {
        synchronized (this) {
            if (claims != null) throw new Misuse("the worker is already claiming");
        }
        XynologClient opened = opened();
        ClaimOptions options;
        Worker given;
        synchronized (this) {
            options = claimWaits;
            if (args.containsKey("accepts")) worker = workerOf(args);
            if (worker == null) throw new Misuse("no worker was made");
            given = worker;
        }
        Claims made = opened.getJob().claim(given, options);
        synchronized (this) {
            claims = made;
        }
        reading(made.refused().asPublisher(), (ClaimRefusal refused) -> {
            ConformanceFailure failure = ConformanceFailure.builder(refused.getMessage())
                    .code(refused.getCode() == null ? null : refused.getCode().getCode())
                    .build();
            Say.line(ConformanceDriverLineRefused.builder(failure).build());
        });
        reading(made.stalled().asPublisher(), (HeldJobStall stall) -> Say.line(ConformanceDriverLineStalled.builder(stall.getJobId().getValue()).build()));
        Thread reader = new Thread(() -> handOut(made), "claims");
        reader.setDaemon(true);
        reader.start();
        return JsonNull.INSTANCE;
    }

    /** Each job the claims hand out, held and said, until they end. */
    private void handOut(Claims made) {
        while (true) {
            HeldJob handed;
            try {
                handed = made.nextFuture().join();
            } catch (RuntimeException ended) {
                return;
            }
            if (handed == null) return;
            hold(handed);
            reading(handed.getCancelled().asPublisher(), (Optional<Boolean> cancelled) -> {
                if (cancelled.orElse(false)) Say.line(ConformanceDriverLineSignalled.builder(handed.getJobId().getValue()).build());
            });
            Say.line(ConformanceDriverLineClaimed.builder(heldJobOf(handed)).build());
        }
    }

    private CompletableFuture<JsonElement> progress(JsonObject args) {
        Map<String, JsonElement> stated = new LinkedHashMap<>();
        for (String name : List.of("percentage", "message")) {
            if (args.containsKey(name)) stated.put(name, args.get(name));
        }
        var progress = Stated.progress(new JsonObject(stated));
        return saying(args, job -> job.progressFuture(progress));
    }

    private CompletableFuture<JsonElement> checkpoint(JsonObject args) {
        JobCheckpoint checkpoint = JobCheckpoint.builder(texts(args, "completedUnits")).unitCursors(cursors(args)).build();
        return saying(args, job -> job.checkpointFuture(checkpoint));
    }

    /** The held job commits for itself: it cites its own id. */
    private CompletableFuture<JsonElement> commit(JsonObject args) {
        ResourceId resource;
        try {
            resource = new ResourceId(text(args, "resourceId"));
        } catch (IllegalArgumentException notAnId) {
            throw new Misuse("resourceId is not a resource's id: " + notAnId.getMessage());
        }
        var annotations = Stated.annotations(args.get("annotations"));
        List<Instrument> instrument = instrument(args);
        return saying(args, job -> job.commitFuture(resource, annotations, instrument));
    }

    /** A completion is its verb's, so the verb is read before the result is given. */
    private CompletableFuture<JsonElement> complete(JsonObject args) {
        JsonObject result = object(args, "result");
        List<Instrument> instrument = instrument(args);
        return settling(args, job -> job instanceof HeldMarkJob mark
                ? mark.completeFuture(Stated.markResult(result), instrument)
                : ((HeldYieldJob) job).completeFuture(Stated.yieldResult(result), instrument));
    }

    private CompletableFuture<JsonElement> fail(JsonObject args) {
        String error = text(args, "error");
        FailureClass failureClass = args.containsKey("failureClass") ? Stated.failureClass(args.get("failureClass")) : null;
        JobFailure failure = JobFailure.builder().completedUnits(units(args)).unitCursors(cursors(args)).failureClass(failureClass).build();
        List<Instrument> instrument = instrument(args);
        return settling(args, job -> job.failFuture(error, failure, instrument));
    }

    private CompletableFuture<JsonElement> release(JsonObject args) {
        JobReached reached = JobReached.builder().completedUnits(units(args)).unitCursors(cursors(args)).build();
        List<Instrument> instrument = instrument(args);
        return settling(args, job -> job.releaseFuture(reached, instrument));
    }

    private JsonElement vitals() {
        return Stated.written(claiming().vitals());
    }

    /** Close the client and the transport, telling the suite nothing more: what a stop does once the worker has stopped, and all a killed worker does. */
    private void dispose(XynologClient opened) {
        List<Flow.Subscription> told;
        List<ResourceHold> held;
        synchronized (this) {
            told = new ArrayList<>(telling);
            held = new ArrayList<>(holds);
            telling.clear();
            holds.clear();
        }
        for (Flow.Subscription subscription : told) subscription.cancel();
        for (ResourceHold hold : held) hold.close();
        opened.close();
        content.close();
        transport.close();
    }

    /** The suite is done with this worker, and it ends as a worker that is killed ends: the claims are not stopped. */
    private void finish() {
        XynologClient opened;
        synchronized (this) {
            opened = client;
        }
        if (opened != null) dispose(opened);
    }

    /** An operation done at once: its answer, settled. */
    private static JavaOperation now(Function<JsonObject, JsonElement> work) {
        return args -> CompletableFuture.completedFuture(work.apply(args));
    }

    /** An operation settled by what it began. */
    private static JavaOperation later(Function<JsonObject, CompletableFuture<JsonElement>> work) {
        return work::apply;
    }

    private Map<String, JavaOperation> operations() {
        Map<String, JavaOperation> operations = new LinkedHashMap<>();
        operations.put("open", now(this::open));
        operations.put("close", later(args -> close()));
        operations.put("subscribe-resource", now(this::subscribeResource));
        operations.put("claim", now(this::claim));
        operations.put("limits", now(this::limits));
        operations.put("progress", later(this::progress));
        operations.put("checkpoint", later(this::checkpoint));
        operations.put("commit", later(this::commit));
        operations.put("complete", later(this::complete));
        operations.put("fail", later(this::fail));
        operations.put("release", later(this::release));
        operations.put("vitals", now(args -> vitals()));
        // Answered after everything the worker reported before it.
        operations.put("sync", now(args -> JsonNull.INSTANCE));
        return operations;
    }

    public static void main(String[] args) {
        OpenTelemetrySdk exporting = ExportingKt.exporting();
        try {
            WorkerDriver driver = new WorkerDriver();
            Map<String, JavaOperation> operations = driver.operations();
            Set<String> inTurn = new java.util.HashSet<>(operations.keySet());
            // What settles when the record or the queue answers it: the suite asks other things of the worker until then.
            inTurn.removeAll(Set.of("close", "commit", "complete", "fail", "release"));
            ProtocolKt.serveJava(operations, inTurn, driver::finish);
        } finally {
            if (exporting != null) exporting.close();
        }
    }
}
