package xynolog;

import static java.util.concurrent.TimeUnit.SECONDS;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertInstanceOf;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.Flow;
import java.util.stream.Stream;
import kotlin.time.TimeSource;
import kotlinx.coroutines.Dispatchers;
import kotlinx.serialization.json.Json;
import kotlinx.serialization.json.JsonElementKt;
import kotlinx.serialization.json.JsonObject;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import xynolog.bus.Typed;
import xynolog.errors.XynologError;
import xynolog.channels.Channels;
import xynolog.channels.ChannelsKt;
import xynolog.identifiers.AnnotationId;
import xynolog.identifiers.CallId;
import xynolog.identifiers.ConversationId;
import xynolog.identifiers.JobId;
import xynolog.identifiers.ResourceId;
import xynolog.identifiers.RunId;
import xynolog.identifiers.TurnId;
import xynolog.testing.ContentCall;
import xynolog.testing.FaultyTransport;
import xynolog.testing.GetBinary;
import xynolog.testing.GetBinaryStream;
import xynolog.testing.GetConversation;
import xynolog.testing.GetConversationRun;
import xynolog.testing.GetResourceGraph;
import xynolog.testing.InMemoryContent;
import xynolog.testing.PutAnchoredText;
import xynolog.testing.PutGivenText;
import xynolog.testing.PutMessage;
import xynolog.testing.PutRepresentation;
import xynolog.testing.RequestLogEntry;
import xynolog.testing.StubGateway;
import xynolog.testing.TestClient;
import xynolog.transport.Carried;
import xynolog.transport.Events;
import xynolog.transport.Frame;
import xynolog.transport.Heard;
import xynolog.transport.Upload;
import xynolog.types.AddRepresentationResponse;
import xynolog.types.AddedRepresentationRole;
import xynolog.types.AnnotationTarget;
import xynolog.types.BeckonSparkleEvent;
import xynolog.types.Binary;
import xynolog.types.BindInitiateCommand;
import xynolog.types.BrowseDirectoryRequestSort;
import xynolog.types.ByteSources;
import xynolog.types.CancelledJobConclusion;
import xynolog.types.CreateAnnotationRequest;
import xynolog.types.CreateResourceResponse;
import xynolog.types.Delivered;
import xynolog.types.ExtractionDeclined;
import xynolog.types.ExtractionDeclinedReason;
import xynolog.types.GatherResourceOptions;
import xynolog.types.GatheredContext;
import xynolog.types.GivenTextKind;
import xynolog.types.Instrument;
import xynolog.types.InstrumentSettingsValue;
import xynolog.types.JobAnnouncement;
import xynolog.types.JobConclusion;
import xynolog.types.JobFailCommand;
import xynolog.types.JobListRequest;
import xynolog.types.JobQueuedEvent;
import xynolog.types.JobReportProgressCommand;
import xynolog.types.MarkJobQueuedEvent;
import xynolog.types.MarkSubmitEvent;
import xynolog.types.MatchSearchRequest;
import xynolog.types.Motivation;
import xynolog.types.PutAnchoredTextRequest;
import xynolog.types.PutGivenTextRequest;
import xynolog.types.PutMessageRequest;
import xynolog.types.PutRepresentationRequest;
import xynolog.types.RepresentationRel;
import xynolog.types.ResourceErrorEvent;
import xynolog.types.ResourceRepresentation;
import xynolog.types.RunEnd;
import xynolog.types.TagSchema;
import xynolog.types.TextQuoteSelector;
import xynolog.types.ToolArgument;
import xynolog.types.ToolArguments;
import xynolog.types.ToolCall;
import xynolog.types.ToolCallOutcome;

/**
 * Every method of every namespace, called as a Java program calls it, over
 * the testing module's doubles: what each asks of the knowledge base, reads
 * of its content or its gateway, sends over the wire, or says on the
 * client's own bus. A request nobody scripted is refused, which is enough to
 * show what was asked.
 */
final class NamespacesTest {
    private static final ResourceId RESOURCE = new ResourceId("res-1");
    private static final AnnotationId ANNOTATION = new AnnotationId("ann-1");
    private static final JobId JOB = new JobId("job-1");
    private static final ConversationId CONVERSATION = new ConversationId("c-1");
    private static final TurnId TURN = new TurnId("t-1");
    private static final RunId RUN = new RunId("run-1");
    private static final String CONTEXT = "{\"focus\":{\"kind\":\"resource\",\"resource\":{\"@context\":\"https://schema.org\",\"@id\":\"res-1\",\"name\":\"A resource\","
            + "\"representations\":[]}},\"graph\":{\"nodes\":[],\"edges\":[]},\"metadata\":{}}";

    /** What a program did something with, and that as a request carries it. */
    private static final List<Instrument> INSTRUMENT = List.of(
            Instrument.builder("gemma3:27b").provider("ollama").settings(Map.of("temperature", new InstrumentSettingsValue.Number(0.2))).build(),
            Instrument.builder("notes-app").version("3.1").build());
    private static final String CARRIED = "[{\"name\":\"gemma3:27b\",\"provider\":\"ollama\",\"settings\":{\"temperature\":0.2}},{\"name\":\"notes-app\",\"version\":\"3.1\"}]";

    /** A full client's channels, and what is queued, which `job.queued()` reads. */
    private static final List<String> CHANNELS = Stream.concat(ChannelsKt.getBRIDGED_CHANNELS().stream(), Stream.of(Channels.JOB_QUEUED.getName())).toList();

    private final FaultyTransport transport = new FaultyTransport(CHANNELS);
    private final InMemoryContent content = new InMemoryContent();
    private final StubGateway gateway = new StubGateway();
    private final XynologClient client = new TestClient(new ClientTiming(), Dispatchers.getDefault(), TimeSource.Monotonic.INSTANCE, transport, content, gateway).getClient();

    @AfterEach
    void close() {
        client.close();
        transport.close();
    }

    private static JsonObject json(String text) {
        return JsonElementKt.getJsonObject(Json.Default.parseToJsonElement(text));
    }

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

    /** Wait for `call` to settle: with a value, or refused with a failure the SDK names. */
    private static void settle(CompletableFuture<?> call) throws Exception {
        try {
            call.get(10, SECONDS);
        } catch (ExecutionException refused) {
            assertInstanceOf(XynologError.class, refused.getCause());
        }
    }

    /** The channel `call` asked on, once it has settled either way. */
    private String asked(CompletableFuture<?> call) throws Exception {
        settle(call);
        List<RequestLogEntry> log = transport.getRequestLog();
        assertFalse(log.isEmpty(), "nothing was asked");
        return log.get(log.size() - 1).getChannel();
    }

    /** The channel `call`, given `INSTRUMENT`, asked on with it, once it has settled either way. */
    private String askedWithIt(CompletableFuture<?> call) throws Exception {
        String channel = asked(call);
        List<RequestLogEntry> log = transport.getRequestLog();
        assertEquals(CARRIED, String.valueOf(log.get(log.size() - 1).getPayload().get("instrument")));
        return channel;
    }

    /** What `call` read of the content, once it has settled either way. */
    private ContentCall read(CompletableFuture<?> call) throws Exception {
        settle(call);
        List<ContentCall> calls = content.getCalls();
        return calls.get(calls.size() - 1);
    }

    /** The gateway's operation `call` called, once it has settled either way. */
    private String called(CompletableFuture<?> call) throws Exception {
        settle(call);
        List<String> calls = gateway.getCalls();
        return calls.get(calls.size() - 1);
    }

    /** The frame `signal` says on the client's own bus. */
    private Frame said(String channel, Runnable signal) throws Exception {
        try (Events<Carried> frames = client.getBus().framesAmong(List.of(channel))) {
            CompletableFuture<Carried> said = first(frames.asPublisher());
            signal.run();
            return assertInstanceOf(Frame.class, said.get(10, SECONDS));
        }
    }

    /** Whether a frame on `channel` has gone over the wire, waiting up to ten seconds for it. */
    private boolean sent(String channel) throws InterruptedException {
        long until = System.currentTimeMillis() + 10_000;
        while (System.currentTimeMillis() < until) {
            if (transport.getEmitted().stream().anyMatch(frame -> frame.getChannel().equals(channel))) return true;
            Thread.sleep(10);
        }
        return false;
    }

    private GatheredContext gathered() throws Exception {
        transport.queueReply("gather:requested", List.of(json(CONTEXT)));
        return client.getGather().annotation(RESOURCE, ANNOTATION, null).awaitFuture().get(10, SECONDS).getResponse();
    }

    private static TextQuoteSelector quote() {
        return TextQuoteSelector.builder("hello").build();
    }

    @Test
    void frameAddsEntityTypesAndATagSchema() throws Exception {
        assertEquals("frame:add-entity-type", askedWithIt(client.getFrame().addEntityTypeFuture("Person", INSTRUMENT)));
        assertEquals("frame:add-entity-type", askedWithIt(client.getFrame().addEntityTypesFuture(List.of("Person", "Place"), INSTRUMENT)));
        assertEquals("frame:add-tag-schema", askedWithIt(client.getFrame().addTagSchemaFuture(TagSchema.builder("s1", "A schema", "Its tags", "law", List.of()).build(), INSTRUMENT)));
    }

    @Test
    void browseAsksForEachLiveQuery() throws Exception {
        assertEquals("browse:resource-requested", asked(client.getBrowse().resource(RESOURCE).freshFuture()));
        assertEquals("browse:resources-requested", asked(client.getBrowse().resources(null).freshFuture()));
        assertEquals("browse:annotation-requested", asked(client.getBrowse().annotation(RESOURCE, ANNOTATION).freshFuture()));
        // The engines are asked for beside each holder's limits, in no order.
        asked(client.getBrowse().engines().freshFuture());
        assertTrue(transport.getRequestLog().stream().anyMatch(entry -> entry.getChannel().equals("browse:engines-requested")));
        assertEquals("browse:events-requested", asked(client.getBrowse().events(RESOURCE).freshFuture()));
        assertEquals("browse:conversations-requested", asked(client.getBrowse().conversations(null).freshFuture()));
    }

    @Test
    void browseAsksOnceForWhatIsReadOnce() throws Exception {
        assertEquals("browse:events-requested", asked(client.getBrowse().resourceEventsFuture(RESOURCE)));
        assertEquals("browse:annotation-history-requested", asked(client.getBrowse().annotationHistoryFuture(RESOURCE, ANNOTATION)));
        assertEquals("browse:directory-requested", asked(client.getBrowse().filesFuture("/", BrowseDirectoryRequestSort.Name)));
        assertEquals("browse:kb-requested", asked(client.getBrowse().kbFuture()));
    }

    @Test
    void browseReadsAResourceThroughTheContent() throws Exception {
        assertEquals(RESOURCE, assertInstanceOf(GetResourceGraph.class, read(client.getBrowse().resourceGraphFuture(RESOURCE))).getResourceId());
        assertEquals(RESOURCE, assertInstanceOf(GetBinary.class, read(client.getBrowse().resourceRepresentationFuture(RESOURCE, null))).getResourceId());
        assertEquals("9f86d081", assertInstanceOf(GetBinary.class, read(client.getBrowse().resourceRepresentationFuture(RESOURCE, "9f86d081"))).getChecksum());
        assertEquals(RESOURCE, assertInstanceOf(GetBinaryStream.class, read(client.getBrowse().resourceRepresentationStreamFuture(RESOURCE, null))).getResourceId());
        assertEquals("9f86d081", assertInstanceOf(GetBinaryStream.class, read(client.getBrowse().resourceRepresentationStreamFuture(RESOURCE, "9f86d081"))).getChecksum());
    }

    @Test
    void browseReadsAConversationAndARunOverItThroughTheContent() throws Exception {
        assertEquals(CONVERSATION, assertInstanceOf(GetConversation.class, read(client.getBrowse().conversation(CONVERSATION).freshFuture())).getConversationId());
        GetConversationRun run = assertInstanceOf(GetConversationRun.class, read(client.getBrowse().conversationRun(CONVERSATION, RUN).freshFuture()));
        assertEquals(CONVERSATION, run.getConversationId());
        assertEquals(RUN, run.getRunId());
    }

    @Test
    void browseSignalsThisViewerAndReportsWhatItViews() throws Exception {
        assertEquals("browse:click", said("browse:click", () -> client.getBrowse().click(ANNOTATION, null)).getChannel());
        assertEquals("browse:resource-open", said("browse:resource-open", () -> client.getBrowse().openResource(RESOURCE)).getChannel());
        client.getBrowse().resourceViewed(RESOURCE);
        assertTrue(sent("browse:resource-viewed"));
    }

    @Test
    void markAsksForEachChangeOfAnAnnotationOrAResource() throws Exception {
        CreateAnnotationRequest request = CreateAnnotationRequest.builder(Motivation.Highlighting, AnnotationTarget.builder(RESOURCE).build()).build();
        assertEquals("mark:create-request", askedWithIt(client.getMark().annotationFuture(request, INSTRUMENT)));
        assertEquals("mark:delete", askedWithIt(client.getMark().deleteFuture(RESOURCE, ANNOTATION, INSTRUMENT)));
        assertEquals("mark:archive", askedWithIt(client.getMark().archiveFuture(RESOURCE, INSTRUMENT)));
        assertEquals("mark:unarchive", askedWithIt(client.getMark().unarchiveFuture(RESOURCE, INSTRUMENT)));
        assertEquals("mark:update-entity-types", askedWithIt(client.getMark().updateEntityTypesFuture(RESOURCE, List.of("Person"), List.of(), INSTRUMENT)));
    }

    @Test
    void markNamesAConversation() throws Exception {
        assertEquals("mark:name-conversation", askedWithIt(client.getMark().nameConversationFuture(CONVERSATION, "Where the river begins", INSTRUMENT)));
    }

    @Test
    void markSignalsThisViewer() throws Exception {
        assertEquals("mark:requested", said("mark:requested", () -> client.getMark().request(RESOURCE, quote(), Motivation.Highlighting)).getChannel());
        assertEquals("mark:submit", said("mark:submit", () -> client.getMark().submit(MarkSubmitEvent.builder(RESOURCE, Motivation.Highlighting, quote()).build())).getChannel());
        assertEquals("mark:delete-error", said("mark:delete-error", () -> client.getMark().reportDeleteError(ResourceErrorEvent.builder(RESOURCE, "it failed").build())).getChannel());
    }

    @Test
    void bindAsksForABodyAndSignalsThisViewer() throws Exception {
        assertEquals("bind:update-body", askedWithIt(client.getBind().bodyFuture(RESOURCE, ANNOTATION, List.of(), INSTRUMENT)));
        assertEquals("bind:initiate", said("bind:initiate", () -> client.getBind().initiate(BindInitiateCommand.builder(ANNOTATION, RESOURCE, "A title", List.of()).build())).getChannel());
        assertEquals("bind:body-error", said("bind:body-error", () -> client.getBind().reportBodyError(ResourceErrorEvent.builder(RESOURCE, "it failed").build())).getChannel());
    }

    @Test
    void gatherAsksForAResourcesContextAndWhatRefersToIt() throws Exception {
        assertEquals("gather:resource-requested", asked(client.getGather().resourceFuture(RESOURCE, GatherResourceOptions.builder().depth(1L).maxResources(1L).includeContent(false).includeSummary(false).build())));
        assertEquals("gather:referenced-by-requested", asked(client.getGather().referencedBy(RESOURCE, null).freshFuture()));
    }

    @Test
    void matchSearchesAndSignalsASearch() throws Exception {
        GatheredContext context = gathered();
        assertEquals("match:search-requested", asked(client.getMatch().search(RESOURCE, ANNOTATION, context, null).awaitFuture()));
        assertEquals("match:resources-requested", asked(client.getMatch().resources("paris", null).freshFuture()));
        Frame requested = said("match:search-requested", () -> client.getMatch().requestSearch(MatchSearchRequest.builder(RESOURCE, ANNOTATION, context).build(), "search-1"));
        assertEquals("search-1", requested.getCorrelationId());
    }

    @Test
    void systemAndAuthCallTheGatewaysOwnOperations() throws Exception {
        assertEquals("healthCheck", called(client.getSystem().healthCheckFuture()));
        assertEquals("getStatus", called(client.getSystem().statusFuture()));
        assertEquals("getCurrentUser", called(client.getAuth().meFuture()));
        assertEquals("getMediaUrl res-1 9f86d081", called(client.getAuth().mediaUrlFuture(RESOURCE, "9f86d081")));
        assertEquals("getProtectedResourceMetadata", called(client.getAuth().protectedResourceMetadataFuture()));
    }

    @Test
    void yieldAsksForACloneAndSignalsOne() throws Exception {
        assertEquals("yield:clone-token-requested", asked(client.getYield().cloneTokenFuture(RESOURCE)));
        assertEquals("yield:clone-resource-requested", asked(client.getYield().fromTokenFuture("tok-1")));
        assertEquals("yield:clone", said("yield:clone", () -> client.getYield().clone()).getChannel());
    }

    @Test
    void yieldAddsAFileToAResource() throws Exception {
        content.seed(RESOURCE, new ResourceRepresentation(new Binary("the picture".getBytes(java.nio.charset.StandardCharsets.UTF_8)), "image/png"));
        PutRepresentationRequest drawing = PutRepresentationRequest.builder(
                ByteSources.byteSourceOf("strokes".getBytes(java.nio.charset.StandardCharsets.UTF_8)), "application/vnd.apple.drawing", AddedRepresentationRole.Source, "file://sketch.drawing").build();
        try (Upload<AddRepresentationResponse> upload = client.getYield().representation(RESOURCE, drawing)) {
            PutRepresentation put = assertInstanceOf(PutRepresentation.class, read(upload.awaitFuture()));
            assertEquals(RESOURCE, put.getResourceId());
            assertEquals(drawing, put.getRequest());
            assertEquals(RepresentationRel.Source, upload.awaitFuture().get(10, SECONDS).getRepresentation().getRel());
        }
    }

    @Test
    void yieldAddsAnAnchoredTextThatBrowseReads() throws Exception {
        content.seed(RESOURCE, new ResourceRepresentation(new Binary("a PDF".getBytes(java.nio.charset.StandardCharsets.UTF_8)), "application/pdf"));
        String display = content.representations(RESOURCE).get(0).getChecksum();
        PutAnchoredTextRequest text = PutAnchoredTextRequest.builder(
                ByteSources.byteSourceOf("{\"declined\":\"encrypted\"}".getBytes(java.nio.charset.StandardCharsets.UTF_8)), display).language("en").jobId(JOB).build();
        try (Upload<AddRepresentationResponse> upload = client.getYield().anchoredText(RESOURCE, text)) {
            PutAnchoredText put = assertInstanceOf(PutAnchoredText.class, read(upload.awaitFuture()));
            assertEquals(RESOURCE, put.getResourceId());
            assertEquals(text, put.getRequest());
            assertEquals(RepresentationRel.AnchoredText, upload.awaitFuture().get(10, SECONDS).getRepresentation().getRel());
        }
        String added = content.representations(RESOURCE).get(1).getChecksum();
        transport.queueReply("browse:resource-requested", List.of(json("{\"resource\":{\"@context\":\"https://schema.org/\",\"@id\":\"res-1\",\"name\":\"A paper\","
                + "\"representations\":[{\"mediaType\":\"application/pdf\",\"rel\":\"display\",\"checksum\":\"" + display + "\"},"
                + "{\"mediaType\":\"application/vnd.xynolog.anchored-text+json\",\"rel\":\"anchored-text\",\"checksum\":\"" + added + "\",\"contentChecksum\":\"" + display + "\"}]},"
                + "\"lastSequence\":2}")));
        ExtractionDeclined declined = assertInstanceOf(ExtractionDeclined.class, client.getBrowse().resourceAnchoredTextFuture(RESOURCE).get(10, SECONDS));
        assertEquals(ExtractionDeclinedReason.Encrypted, declined.getDeclined());
    }

    @Test
    void yieldAddsTurnsToAConversationAndKeepsATextAModelIsGiven() throws Exception {
        PutMessageRequest question = PutMessageRequest.builder("Asked", ByteSources.byteSourceOf("Where does it begin?".getBytes(java.nio.charset.StandardCharsets.UTF_8)), "text/markdown")
                .priorTurnId(new TurnId("t-0")).build();
        try (Upload<CreateResourceResponse> upload = client.getYield().message(CONVERSATION, TURN, question)) {
            PutMessage put = assertInstanceOf(PutMessage.class, read(upload.awaitFuture()));
            assertEquals(CONVERSATION, put.getConversationId());
            assertEquals(TURN, put.getTurnId());
            assertEquals(question, put.getRequest());
            assertEquals(new ResourceId("test-content-1"), upload.awaitFuture().get(10, SECONDS).getResourceId());
        }
        PutGivenTextRequest instructions = PutGivenTextRequest.builder(
                GivenTextKind.Instructions, ByteSources.byteSourceOf("Answer in one sentence.".getBytes(java.nio.charset.StandardCharsets.UTF_8))).build();
        try (Upload<CreateResourceResponse> upload = client.getYield().givenText(instructions)) {
            assertEquals(instructions, assertInstanceOf(PutGivenText.class, read(upload.awaitFuture())).getRequest());
        }
        assertEquals("yield:add-turn", askedWithIt(client.getYield().turnFuture(CONVERSATION, TURN, RESOURCE, null, null, INSTRUMENT)));
    }

    @Test
    void conversationRecordsARunItsToolCallsAndItsEnd() throws Exception {
        CallId call = new CallId("call-1");
        ToolArguments arguments = new ToolArguments(Map.of("query", new ToolArgument(JsonElementKt.JsonPrimitive("the river"))));
        assertEquals("conversation:start-run", askedWithIt(client.getConversation().startRunFuture(CONVERSATION, RUN, TURN, TURN, List.of(RESOURCE), null, INSTRUMENT)));
        assertEquals("conversation:call-tools", askedWithIt(client.getConversation().callToolsFuture(
                CONVERSATION, RUN, List.of(ToolCall.builder(call, "match_search", arguments).build()), "I will look for the river.", INSTRUMENT)));
        assertEquals("conversation:return-tool", askedWithIt(client.getConversation().returnToolFuture(CONVERSATION, RUN, call, ToolCallOutcome.Returned, "Nothing.", INSTRUMENT)));
        assertEquals("conversation:end-run", askedWithIt(client.getConversation().endRunFuture(CONVERSATION, RUN, RunEnd.Stopped, null, INSTRUMENT)));
    }

    @Test
    void beckonDrivesTheOthersAndSparklesHere() throws Exception {
        client.getBeckon().attentionFuture(RESOURCE, null).get(10, SECONDS);
        assertTrue(sent("beckon:focus"));
        client.getBeckon().clickFuture(ANNOTATION).get(10, SECONDS);
        assertTrue(sent("browse:click"));
        client.getBeckon().openResourceFuture(RESOURCE).get(10, SECONDS);
        assertTrue(sent("browse:resource-open"));
        client.getBeckon().sparkleAllFuture(ANNOTATION).get(10, SECONDS);
        assertTrue(sent("beckon:sparkle"));
        assertEquals("beckon:sparkle", said("beckon:sparkle", () -> client.getBeckon().sparkle(ANNOTATION)).getChannel());
    }

    @Test
    void theWireSendsAChannelsPayload() throws Exception {
        client.getWire().emitFuture(Channels.BECKON_SPARKLE, BeckonSparkleEvent.builder(ANNOTATION).build(), null, null).get(10, SECONDS);
        assertTrue(sent("beckon:sparkle"));
    }

    @Test
    void jobAsksOfAJob() throws Exception {
        assertEquals("job:status-requested", asked(client.getJob().statusFuture(JOB)));
        assertEquals("job:list-requested", asked(client.getJob().listFuture(JobListRequest.builder(50).resourceId(RESOURCE).build())));
        assertEquals("job:cancel-requested", asked(client.getJob().cancelFuture(JOB)));
    }

    @Test
    void jobReadsWhatIsQueuedReportedFailedConcludedAndAnnounced() throws Exception {
        try (Typed<JobQueuedEvent> queued = client.getJob().queued();
                Typed<JobReportProgressCommand> progress = client.getJob().progress();
                Typed<JobFailCommand> failed = client.getJob().fail();
                Typed<JobConclusion> concluded = client.getJob().conclude();
                Typed<JobAnnouncement> announced = client.getJob().announce()) {
            CompletableFuture<Heard<JobQueuedEvent>> queueing = first(queued.asPublisher());
            CompletableFuture<Heard<JobReportProgressCommand>> reported = first(progress.asPublisher());
            CompletableFuture<Heard<JobFailCommand>> failure = first(failed.asPublisher());
            CompletableFuture<Heard<JobConclusion>> conclusion = first(concluded.asPublisher());
            CompletableFuture<Heard<JobAnnouncement>> announcement = first(announced.asPublisher());
            transport.deliver(new Frame("job:queued", json("{\"jobId\":\"job-1\",\"jobType\":\"mark\",\"resourceId\":\"res-1\",\"userId\":\"did:web:kb.example:users:u\","
                    + "\"params\":{\"motivation\":\"highlighting\"}}"), null, (ResourceId) null, null));
            transport.deliver(new Frame("job:report-progress", json("{\"resourceId\":\"res-1\",\"jobId\":\"job-1\",\"jobType\":\"mark\",\"percentage\":50}"), null, (ResourceId) null, null));
            transport.deliver(new Frame("job:fail", json("{\"resourceId\":\"res-1\",\"jobId\":\"job-1\",\"jobType\":\"mark\",\"error\":\"it broke\"}"), null, (ResourceId) null, null));
            transport.deliver(new Frame("job:conclude", json("{\"resourceId\":\"res-1\",\"jobId\":\"job-1\",\"jobType\":\"mark\",\"outcome\":\"cancelled\","
                    + "\"requester\":\"did:web:kb.example:users:u\"}"), null, (ResourceId) null, null));
            transport.deliver(new Frame("job:announce", json("{\"jobId\":\"job-1\"}"), null, (ResourceId) null, null));
            assertEquals(JOB, assertInstanceOf(MarkJobQueuedEvent.class, delivered(queueing.get(10, SECONDS)).getPayload()).getJobId());
            assertEquals(50.0, delivered(reported.get(10, SECONDS)).getPayload().getPercentage());
            assertEquals("it broke", delivered(failure.get(10, SECONDS)).getPayload().getError());
            assertEquals(JOB, assertInstanceOf(CancelledJobConclusion.class, delivered(conclusion.get(10, SECONDS)).getPayload()).getJobId());
            assertEquals(JOB, delivered(announcement.get(10, SECONDS)).getPayload().getJobId());
        }
    }
}
