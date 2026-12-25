using System.Net;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

// Conversations: what is recorded of the runs over one, its messages and the texts a model is given as they are sent, and
// what is read of it.
public sealed partial class TransportTests
{
    private static readonly ConversationId Talk = ConversationId.Parse("c_1-a");
    private static readonly TurnId Turn = TurnId.Parse("t_2-b");
    private static readonly RunId Run = RunId.Parse("run_1-c");

    /// <summary>What a gateway answers a read of the conversation c-1 with.</summary>
    internal const string ConversationAnswer = """
        {"conversationId":"c-1","title":"Where the river begins","turns":[
         {"turnId":"t-1","message":{"resourceId":"res-1","contentChecksum":"9f86d081"},"by":{"@type":"Person","@id":"did:web:kb.example:users:ada"},"added":"2026-01-01T00:00:00Z"}],"runs":[]}
        """;

    /// <summary>What a gateway answers a read of the run run-1 over the conversation c-1 with.</summary>
    internal const string ConversationRunAnswer = """
        {"conversationId":"c-1","steps":[],"run":{"runId":"run-1","answersTurnId":"t-1","shownFromTurnId":"t-1","given":[],"state":"open",
         "by":{"@type":"Person","@id":"did:web:kb.example:users:ada"},"started":"2026-01-01T00:00:01Z"}}
        """;

    [Theory]
    [InlineData("startRun")]
    [InlineData("callTools")]
    [InlineData("returnTool")]
    [InlineData("endRun")]
    public async Task ConversationCommandsFollowTheirSurfaceCases(string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var row = SurfaceStated("conversation", method);
        var recorded = method switch
        {
            "startRun" => BusOperations.ConversationStartRun.Result,
            "callTools" => BusOperations.ConversationCallTools.Result,
            "returnTool" => BusOperations.ConversationReturnTool.Result,
            "endRun" => BusOperations.ConversationEndRun.Result,
            _ => throw new InvalidOperationException("Unknown Conversation command: " + method),
        };
        server.Answer = sent => Reply(server, sent, recorded.Name, new EmptyBusPayload());

        foreach (var example in row.Cases)
        {
            var args = example.Args;
            var conversation = args.GetProperty("conversationId").Deserialize<ConversationId>();
            var run = args.GetProperty("runId").Deserialize<RunId>();
            var instrument = SurfaceInstrument(args);
            await (method switch
            {
                "startRun" => client.Conversation.StartRunAsync(conversation, run, args.GetProperty("answersTurnId").Deserialize<TurnId>(),
                    args.GetProperty("shownFromTurnId").Deserialize<TurnId>(), Required<ResourceId[]>(args.GetProperty("givenResourceIds")),
                    args.GetProperty("callsShownFromTurnId").Deserialize<TurnId>(), instrument, deadline.Token),
                "callTools" => client.Conversation.CallToolsAsync(conversation, run, Required<ToolCall[]>(args.GetProperty("calls")), Text(args, "said"),
                    instrument, deadline.Token),
                "returnTool" => client.Conversation.ReturnToolAsync(conversation, run, args.GetProperty("callId").Deserialize<CallId>(),
                    args.GetProperty("outcome").Deserialize<ToolCallOutcome>(), Text(args, "told"), instrument, deadline.Token),
                "endRun" => client.Conversation.EndRunAsync(conversation, run, args.GetProperty("outcome").Deserialize<RunEnd>(), Text(args, "reason"),
                    instrument, deadline.Token),
                _ => throw new InvalidOperationException("Unknown Conversation command: " + method),
            });
            if (method == "callTools")
            {
                Assert.True(server.Emits.Reader.TryPeek(out var called));
                // Held to its text, for two numbers are equal however each is written.
                Assert.Equal("""{"query":"the river","limit":5,"exact":false,"types":["Place"],"within":{"shelf":null}}""",
                    Assert.Single(called.Body.GetProperty("payload").GetProperty("calls").EnumerateArray()).GetProperty("arguments").GetRawText());
            }
            await ExpectRequestAsync(server, row, example, deadline.Token);
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }
    }

    /// <summary>A tool call's arguments are any JSON: each is a value where it is read, a null among them, and is written
    /// as it was read, where the writer leaves out what is null too.</summary>
    [Theory]
    [InlineData("""{"query":"the river","limit":5,"exact":false,"types":["Place"],"within":{"shelf":null}}""")]
    [InlineData("""{"shelf":null,"limit":0,"shares":[1,0.5,null,{}],"none":[]}""")]
    [InlineData("{}")]
    public void AToolCallsArgumentsAreHeldAsTheModelGaveThem(string arguments)
    {
        var made = Required<ToolCallMade>(JsonSerializer.Deserialize<JsonElement>(
            $$"""{"callId":"call-1","tool":"match_search","arguments":{{arguments}}}"""));
        Assert.All(made.Arguments.Value, argument => Assert.True(argument.Value is not null, argument.Key + " is no value"));
        var written = JsonSerializer.SerializeToElement(made, new JsonSerializerOptions { DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull });
        Assert.Equal(arguments, written.GetProperty("arguments").GetRawText());
    }

    /// <summary>A message's path names it, so it carries no key and is sent once more all the same, after a status that
    /// promises recovery or no answer, and with a renewed credential: the same fields and bytes to the same turn.</summary>
    [Theory]
    [InlineData(HttpStatusCode.ServiceUnavailable)]
    [InlineData(null)]
    public async Task AMessageIsSentAgainToItsTurnUnderNoKey(HttpStatusCode? answered)
    {
        var clock = new TestClock();
        var source = new CountedSource(SampleBytes, sized: true);
        var sent = new List<(HttpMethod Method, string? Path, string? Bearer, bool Keyed, List<SentPart> Parts)>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            sent.Add((request.Method, request.RequestUri?.PathAndQuery, request.Headers.Authorization?.Parameter,
                request.Headers.Contains("Idempotency-Key"), await ReadPartsAsync(request, cancellation)));
            return sent.Count switch
            {
                1 => new HttpResponseMessage(HttpStatusCode.Unauthorized) { Content = new StringContent("{}") },
                2 => new HttpResponseMessage(answered ?? throw new HttpRequestException("The connection closed before any response.")) { Content = new StringContent("{}") },
                _ => new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("""{"resourceId":"r-message"}""") },
            };
        };
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "old", [], new TransportTiming(),
            refresher: (_, _) => Task.FromResult<string?>("renewed"), httpClient: http, timeProvider: clock);
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        var uploading = content.PutMessageAsync(Talk, Turn, Message(source.Source), progress);
        await clock.WaitForAsync(RequestRetryPause);
        clock.Advance(RequestRetryPause);
        Assert.Equal("r-message", (await uploading.WaitAsync(TimeSpan.FromSeconds(10))).Value);

        Assert.Equal(["old", "renewed", "renewed"], sent.Select(sending => sending.Bearer));
        Assert.All(sent, sending =>
        {
            Assert.Equal((HttpMethod.Put, "/conversations/c_1-a/turns/t_2-b", false), (sending.Method, sending.Path, sending.Keyed));
            Assert.Equal([("name", "In the hills"), ("format", "text/markdown"), ("priorTurnId", "t-1"), ("runId", "run_1-c"), ("instrument", """[{"name":"gemma3:27b"}]""")],
                sending.Parts.Where(part => part.FileName is null).Select(part => (part.Name, part.Text)));
            var file = Assert.Single(sending.Parts, part => part.FileName is not null);
            Assert.Equal(("file", "In the hills", "text/markdown"), (file.Name, file.FileName, file.MediaType));
            Assert.Equal(SampleBytes, file.Bytes);
        });
        Assert.Equal((3, 3), (source.Opened, source.Released));
        AssertNeverLess(progress);
        Assert.Equal(new UploadProgress.Finished(new UploadProgressFinished { ResourceId = ResourceId.Parse("r-message") }), progress.Values[^1]);
    }

    /// <summary>A text a model is given is neither keyed nor put, so the client does not send it again when it cannot tell
    /// whether it arrived.</summary>
    [Theory]
    [InlineData(HttpStatusCode.ServiceUnavailable)]
    [InlineData(null)]
    public async Task AGivenTextThatMayHaveArrivedIsNotSentAgain(HttpStatusCode? answered)
    {
        var calls = 0;
        using var server = new Handler();
        server.Other = (request, _) =>
        {
            calls++;
            Assert.False(request.Headers.Contains("Idempotency-Key"));
            return Task.FromResult(new HttpResponseMessage(answered ?? throw new HttpRequestException("The connection closed before any response.")) { Content = new StringContent("{}") });
        };
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: http, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        var error = await Assert.ThrowsAsync<TransportError>(() => content.PutGivenTextAsync(Instructions(SampleBytes)).WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal(TransportErrorCode.Unavailable, error.Code);
        Assert.Equal((int?)answered, error.Status);
        Assert.Equal(1, calls);
    }

    /// <summary>A refused credential says that the text did not arrive, so it is sent again with a renewed one.</summary>
    [Fact]
    public async Task AGivenTextWhoseCredentialIsRefusedIsSentAgainWithTheRenewedOne()
    {
        var sent = new List<(HttpMethod Method, string? Path, string? Bearer, bool Keyed, List<SentPart> Parts)>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            sent.Add((request.Method, request.RequestUri?.PathAndQuery, request.Headers.Authorization?.Parameter,
                request.Headers.Contains("Idempotency-Key"), await ReadPartsAsync(request, cancellation)));
            return sent.Count == 1
                ? new HttpResponseMessage(HttpStatusCode.Unauthorized) { Content = new StringContent("{}") }
                : new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("""{"resourceId":"r-given"}""") };
        };
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "old", [], new TransportTiming(),
            refresher: (_, _) => Task.FromResult<string?>("renewed"), httpClient: http, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        Assert.Equal("r-given", (await content.PutGivenTextAsync(Instructions(SampleBytes)).WaitAsync(TimeSpan.FromSeconds(10))).Value);

        Assert.Equal(["old", "renewed"], sent.Select(sending => sending.Bearer));
        Assert.All(sent, sending =>
        {
            Assert.Equal((HttpMethod.Post, "/given-texts", false), (sending.Method, sending.Path, sending.Keyed));
            Assert.Equal(["madeAs", "file"], sending.Parts.Select(part => part.Name));
            Assert.Equal(SampleBytes, sending.Parts[1].Bytes);
        });
    }

    /// <summary>The upload of a given text names no file and states no format: its part is named by which text it is, and has
    /// the media type the knowledge base keeps that text as.</summary>
    [Theory]
    [InlineData(GivenTextKind.Instructions, "instructions", "text/plain")]
    [InlineData(GivenTextKind.ToolDefinitions, "tool-definitions", "application/json")]
    public async Task AGivenTextsPartIsNamedByWhichTextItIs(GivenTextKind madeAs, string word, string mediaType)
    {
        var sent = await SentAsync(content => content.PutGivenTextAsync(Instructions(SampleBytes) with { MadeAs = madeAs }), """{"resourceId":"r-given"}""");
        var text = Assert.Single(sent, part => part.FileName is null);
        Assert.Equal(("madeAs", word), (text.Name, text.Text));
        var file = Assert.Single(sent, part => part.FileName is not null);
        Assert.Equal(("file", word, mediaType), (file.Name, file.FileName, file.MediaType));
        Assert.Equal(SampleBytes, file.Bytes);
    }

    /// <summary>A conversation, or a run over one, that the knowledge base does not have fails its read as not found, with the
    /// status it was answered, and the error stream says so too.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task AConversationOrARunThatIsNotThereIsNotFound(bool run)
    {
        using var server = new Handler();
        var asked = new List<(HttpMethod, string?)>();
        server.Other = (request, _) =>
        {
            asked.Add((request.Method, request.RequestUri?.PathAndQuery));
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.NotFound) { Content = new StringContent("""{"error":"no such conversation"}""") });
        };
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: http, timeProvider: new TestClock());
        await using var errors = transport.Errors().GetAsyncEnumerator();
        using var content = new HttpContentTransport(transport);
        Task read = run ? content.GetConversationRunAsync(Talk, Run) : content.GetConversationAsync(Talk);
        var error = await Assert.ThrowsAsync<TransportError>(() => read.WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal((TransportErrorCode.NotFound, 404), (error.Code, error.Status));
        Assert.True(await errors.MoveNextAsync().AsTask().WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Same(error, errors.Current);
        Assert.Equal([(HttpMethod.Get, run ? "/conversations/c_1-a/runs/run_1-c" : "/conversations/c_1-a")], asked);
    }

    /// <summary>What refers to a resource says which it is by its <c>kind</c>, and is refused without one.</summary>
    [Fact]
    public void WhatRefersToAResourceIsReadByItsKind()
    {
        const string annotation = """{"kind":"annotation","id":"a1","target":{"source":"r2","selector":{"exact":"the river"}}}""";
        const string conversation = """{"kind":"conversation","conversationId":"c-1","title":"Where the river begins"}""";
        static IncomingReference Read(JsonNode? entry) => Assert.Single(Required<GetReferencedByResponse>(JsonSerializer.SerializeToElement(
            new JsonObject { ["referencedBy"] = new JsonArray(entry), ["total"] = 1, ["offset"] = 0, ["limit"] = 50 })).ReferencedBy);

        var referring = Assert.IsType<IncomingReference.AnnotationReference>(Read(JsonNode.Parse(annotation))).Value;
        Assert.Equal(("a1", "r2", "the river"), (referring.Id.Value, referring.Target.Source.Value, referring.Target.Selector.Exact));
        var talk = Assert.IsType<IncomingReference.ConversationReference>(Read(JsonNode.Parse(conversation))).Value;
        Assert.Equal(("c-1", "Where the river begins"), (talk.ConversationId.Value, talk.Title));
        foreach (var entry in new[] { annotation, conversation })
        {
            var unnamed = Assert.IsType<JsonObject>(JsonNode.Parse(entry));
            Assert.True(unnamed.Remove("kind"));
            Assert.Throws<JsonException>(() => Read(unnamed));
        }
    }

    /// <summary>A list of conversations is one query for all who ask the same of it, and asks what it was asked at first,
    /// whatever becomes of the list that named them.</summary>
    [Fact]
    public async Task AQueryOfConversationsIsKeptByWhatItAsks()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        server.Answer = sent => Reply(server, sent, BusOperations.BrowseConversationsRequested.Result.Name,
            new { response = new ListConversationsResponse { Conversations = [], Total = 0, Offset = 0, Limit = 50 } });
        List<ConversationId> named = [Talk];
        var query = client.Browse.Conversations(new BrowseConversationsRequest { ConversationIds = named });
        named.Clear();
        Assert.Same(query, client.Browse.Conversations(new BrowseConversationsRequest { ConversationIds = [Talk] }));
        Assert.NotSame(query, client.Browse.Conversations(new BrowseConversationsRequest { ConversationIds = named }));
        await query.FreshAsync(deadline.Token);
        var (asked, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal("""{"conversationIds":["c_1-a"]}""", asked.GetProperty("payload").GetRawText());
    }

    private static PutMessageRequest Message(ByteSource file) => new()
    {
        Name = "In the hills",
        File = file,
        Format = "text/markdown",
        PriorTurnId = TurnId.Parse("t-1"),
        RunId = Run,
        Instrument = [new Instrument { Name = "gemma3:27b" }],
    };

    private static PutGivenTextRequest Instructions(byte[] text) =>
        new() { MadeAs = GivenTextKind.Instructions, File = ByteSources.ByteSourceOf(text) };
}
