using System.Diagnostics;
using System.Net;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Serialization;
using Xynolog.Services;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>What sets the bus log's variable and takes standard error for its lines runs alone, so that no other test's
/// lines land among the ones it reads.</summary>
[CollectionDefinition(nameof(BusLogWritten), DisableParallelization = true)]
public sealed class BusLogWritten;

[Collection(nameof(BusLogWritten))]
public sealed class BusLogTests
{
    private static readonly ServiceTelemetryLogLinesBus Table = ServiceTables.ServiceTelemetryLogLines.Bus;

    [Fact]
    public void EverySharedPayloadWithholdsExactlyTheDeclaredMembers()
    {
        foreach (var test in ProtocolData.BusLogCases(ProtocolTree.Root).Cases)
        {
            var payload = Node(test.Payload);
            var before = payload.DeepClone();
            var shown = BusLog.Shown(payload);
            Assert.True(JsonNode.DeepEquals(Node(test.Shown), shown), test.Why);
            Assert.True(JsonNode.DeepEquals(before, payload));
        }
    }

    // An object of the table, each member's value the JSON it was read as.
    private static JsonObject Node(IReadOnlyDictionary<string, JsonElement> members) =>
        new(members.Select(member => KeyValuePair.Create(member.Key, JsonNode.Parse(member.Value.GetRawText()))));

    [Theory]
    [InlineData("null", "null")]
    [InlineData("42", "42")]
    [InlineData("\"token\"", "\"token\"")]
    [InlineData("[{\"password\":null},\"token\"]", "[{\"password\":\"[withheld]\"},\"token\"]")]
    public void OtherJsonValuesFollowTheSameRule(string payload, string shown) =>
        Assert.True(JsonNode.DeepEquals(JsonNode.Parse(shown), BusLog.Shown(JsonNode.Parse(payload))));

    [Fact]
    public void ALineIsTheTablesHeadThenEachPartInTheTablesOrderThenThePayload()
    {
        var scope = ResourceId.Parse("res-1");
        const string correlationId = "a89a670a-5d2c-4b8e-9f0e-0123456789ab";
        using var trace = new Activity("bus-log").SetIdFormat(ActivityIdFormat.W3C).Start();
        var values = new Dictionary<BusPart, string>
        {
            [BusPart.Scope] = scope.Value,
            [BusPart.CorrelationId] = correlationId,
            [BusPart.TraceId] = trace.TraceId.ToHexString(),
        };
        var payload = JsonSerializer.SerializeToElement(new { resourceId = "res-1", token = "a-clone-token" });

        var expected = Head(ServiceTelemetryLogLinesBusOpsItem.EMIT, "mark:create-request");
        foreach (var row in Table.Parts)
        {
            var (part, value) = values.Single(entry => row.Text.Contains(Placeholder(entry.Key), StringComparison.Ordinal));
            expected += row.Text.Replace(Placeholder(part), row.Characters is long characters ? value[..(int)characters] : value, StringComparison.Ordinal);
        }
        expected += """ {"resourceId":"res-1","token":"[withheld]"}""";

        Assert.Equal(expected, BusLog.Text(ServiceTelemetryLogLinesBusOpsItem.EMIT, "mark:create-request", scope, correlationId, payload, trace.Context));
    }

    [Fact]
    public void APartWithNoValueIsLeftOut()
    {
        var payload = JsonSerializer.SerializeToElement(new { annotationId = "ann-1" });
        Assert.Equal(Head(ServiceTelemetryLogLinesBusOpsItem.RECV, "beckon:hover") + """ {"annotationId":"ann-1"}""",
            BusLog.Text(ServiceTelemetryLogLinesBusOpsItem.RECV, "beckon:hover", null, "", payload, default));
    }

    [Fact]
    public void ALingeringLineIsTheHeadAndTheTablesNote() =>
        Assert.Equal(Head(ServiceTelemetryLogLinesBusOpsItem.LINGER, "mark:added") + " " + Table.LingerNote, BusLog.LingerText("mark:added"));

    [Fact]
    public async Task AFrameARetiredConnectionDeliversIsWrittenAsReceivedThenAsLingering()
    {
        var clock = new TestClock();
        using var server = new TransportTests.Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client, timeProvider: clock);
        await TransportTests.OpenAsync(transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await server.Subscriptions.Reader.ReadAsync(deadline.Token);
        var retired = server.Stream;

        var written = await WrittenAsync(async () =>
        {
            // A scope taken opens a stream in place of the first: the handoff that retires it.
            using var hold = transport.SubscribeToResource(ResourceId.Parse("r1"));
            var debounce = TimeSpan.FromMilliseconds(Timings.ReconnectDebounceMs);
            await clock.WaitForAsync(debounce);
            clock.Advance(debounce);
            await server.Subscriptions.Reader.ReadAsync(deadline.Token);
            await using var frames = transport.Frames("beckon:focus", deadline.Token).GetAsyncEnumerator();
            // A frame the new stream delivers is read once the first is retired; the clock never reaches lingerMs.
            var replaced = frames.MoveNextAsync().AsTask();
            server.Stream.Push("event: bus-event\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"on\":\"new\"}}\n\n");
            Assert.True(await replaced);
            var lingered = frames.MoveNextAsync().AsTask();
            retired.Push("event: bus-event\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"on\":\"retired\"}}\n\n");
            Assert.True(await lingered);
        });

        Assert.Equal(
            [
                Head(ServiceTelemetryLogLinesBusOpsItem.RECV, "beckon:focus") + """ {"on":"new"}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.RECV, "beckon:focus") + """ {"on":"retired"}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.LINGER, "beckon:focus") + " " + Table.LingerNote,
            ],
            written);
    }

    [Fact]
    public async Task ReadsOfContentAreWrittenAsGetsOnContent()
    {
        using var server = new TransportTests.Handler();
        server.Other = (request, _) => Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
        {
            Content = new StringContent(request.RequestUri?.AbsolutePath switch
            {
                "/resources/r1" when request.Headers.Accept.ToString() == "application/vnd.xynolog.anchored-text+json" => """{"declined":"encrypted"}""",
                "/resources/r1" when request.Headers.Accept.ToString() == "*/*" => "the bytes",
                "/resources/r1" => "{\"resource\":{\"@context\":\"https://schema.org/\",\"@id\":\"r1\",\"name\":\"one\",\"representations\":[]},\"annotations\":[]}",
                "/resources/r1/annotations" => "{\"annotations\":[],\"total\":0}",
                "/conversations/c-1" => TransportTests.ConversationAnswer,
                "/conversations/c-1/runs/run-1" => TransportTests.ConversationRunAnswer,
                var path => throw new InvalidOperationException("Unexpected path " + path),
            }),
        });
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        using var content = new HttpContentTransport(transport);
        var resource = ResourceId.Parse("r1");

        var written = await WrittenAsync(async () =>
        {
            await content.GetBinaryAsync(resource);
            await content.GetBinaryAsync(resource, "9f86d081");
            (await content.GetBinaryStreamAsync(resource, "9f86d081")).Stream.Dispose();
            await content.GetAnchoredTextAsync(resource);
            await content.GetResourceGraphAsync(resource);
            await content.GetAnnotationsAsync(resource);
            await content.GetConversationAsync(ConversationId.Parse("c-1"));
            await content.GetConversationRunAsync(ConversationId.Parse("c-1"), RunId.Parse("run-1"));
        });

        Assert.Equal(
            [
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"resourceId":"r1"}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"resourceId":"r1","checksum":"9f86d081"}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"resourceId":"r1","checksum":"9f86d081","stream":true}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"resourceId":"r1","accept":"application/vnd.xynolog.anchored-text\u002Bjson"}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"resourceId":"r1","graph":true}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"resourceId":"r1","annotations":true}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"conversationId":"c-1"}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"conversationId":"c-1","runId":"run-1"}""",
            ],
            written);
    }

    /// <summary>Protocol names no span for a read of a conversation or of a run, so the SDK opens none.</summary>
    [Fact]
    public async Task AConversationIsReadInNoSpanOfTheSdks()
    {
        var spans = new List<string>();
        using var listener = new ActivityListener
        {
            ShouldListenTo = source => source.Name == "xynolog",
            Sample = (ref ActivityCreationOptions<ActivityContext> _) => ActivitySamplingResult.AllDataAndRecorded,
            ActivityStarted = activity => spans.Add(activity.OperationName),
        };
        ActivitySource.AddActivityListener(listener);
        using var server = new TransportTests.Handler();
        server.Other = (request, _) => Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
        {
            Content = new StringContent(request.RequestUri?.AbsolutePath == "/conversations/c-1" ? TransportTests.ConversationAnswer : TransportTests.ConversationRunAnswer),
        });
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client);
        using var content = new HttpContentTransport(transport);
        await content.GetConversationAsync(ConversationId.Parse("c-1"));
        await content.GetConversationRunAsync(ConversationId.Parse("c-1"), RunId.Parse("run-1"));
        Assert.Empty(spans);
    }

    [Fact]
    public async Task WhatIsSentIsWrittenOnceInTheTraceItIsSentWith()
    {
        var emitted = TelemetrySpans.BusEmit.Replace(TelemetrySpans.Channel, "beckon:hover", StringComparison.Ordinal);
        using var listener = new ActivityListener
        {
            ShouldListenTo = source => source.Name == "xynolog",
            Sample = (ref ActivityCreationOptions<ActivityContext> options) =>
                options.Name == TelemetrySpans.ContentPut || options.Name == emitted ? ActivitySamplingResult.AllDataAndRecorded : ActivitySamplingResult.None,
        };
        ActivitySource.AddActivityListener(listener);
        var uploadedWith = new List<string>();
        using var server = new TransportTests.Handler();
        server.Other = (request, _) =>
        {
            lock (uploadedWith) uploadedWith.AddRange(request.Headers.TryGetValues("traceparent", out var values) ? values : []);
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"res-2\"}") });
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        using var content = new HttpContentTransport(transport);

        var written = await WrittenAsync(async () =>
        {
            await transport.EmitAsync("beckon:hover", JsonSerializer.SerializeToElement(new { annotationId = "a-1" }));
            await content.PutBinaryAsync(new PutBinaryRequest
            {
                Name = "A name",
                Format = "text/plain",
                StorageUri = "file://uploads/a-name.txt",
                File = ByteSources.ByteSourceOf("sixteen bytes!!!"u8.ToArray()),
            });
        });
        Assert.True(server.EmitTraces.Reader.TryRead(out var emittedWith));

        // The payload of the one line of op on channel, written in the trace traceparent names.
        JsonNode? Shown(ServiceTelemetryLogLinesBusOpsItem op, string channel, string? traceparent)
        {
            Assert.NotNull(traceparent);
            // A traceparent's second field is the trace's id.
            var traceId = traceparent.Split('-')[1];
            var traced = Table.Parts.Single(row => row.Text.Contains(Placeholder(BusPart.TraceId), StringComparison.Ordinal));
            var tag = Head(op, channel)
                + traced.Text.Replace(Placeholder(BusPart.TraceId), traced.Characters is long characters ? traceId[..(int)characters] : traceId, StringComparison.Ordinal)
                + " ";
            var line = Assert.Single(written, line => line.StartsWith(Head(op, channel), StringComparison.Ordinal));
            Assert.StartsWith(tag, line, StringComparison.Ordinal);
            return JsonNode.Parse(line[tag.Length..]);
        }

        Assert.True(JsonNode.DeepEquals(JsonNode.Parse("""{"annotationId":"a-1"}"""), Shown(ServiceTelemetryLogLinesBusOpsItem.EMIT, "beckon:hover", emittedWith)));
        Assert.True(JsonNode.DeepEquals(
            JsonNode.Parse("""{"name":"A name","format":"text/plain","storageUri":"file://uploads/a-name.txt","sizeBytes":16}"""),
            Shown(ServiceTelemetryLogLinesBusOpsItem.PUT, "content", Assert.Single(uploadedWith))));
    }

    /// <summary>An upload's size is that of all its files, on its line and its span, and is stated on neither when one of
    /// them states no length.</summary>
    [Fact]
    public async Task AnUploadsSizeIsThatOfAllItsFiles()
    {
        var spans = new List<(object? Format, object? Size)>();
        using var listener = new ActivityListener
        {
            ShouldListenTo = source => source.Name == "xynolog",
            Sample = (ref ActivityCreationOptions<ActivityContext> options) =>
                options.Name == TelemetrySpans.ContentPut ? ActivitySamplingResult.AllDataAndRecorded : ActivitySamplingResult.None,
            ActivityStopped = activity => spans.Add((activity.GetTagItem(TelemetryKeys.ContentFormat), activity.GetTagItem(TelemetryKeys.ContentSizeBytes))),
        };
        ActivitySource.AddActivityListener(listener);
        using var server = new TransportTests.Handler();
        server.Other = (request, _) => Task.FromResult(new HttpResponseMessage(HttpStatusCode.Accepted)
        {
            Content = new StringContent(request.RequestUri?.AbsolutePath == "/resources/res-2/representations"
                ? "{\"representation\":{\"mediaType\":\"text/plain\",\"checksum\":\"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08\"}}"
                : "{\"resourceId\":\"res-2\"}"),
        });
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        using var content = new HttpContentTransport(transport);
        var picture = new PutBinaryRequest
        {
            Name = "A sketch",
            Format = "image/png",
            StorageUri = "file://uploads/sketch.png",
            File = ByteSources.ByteSourceOf("sixteen bytes!!!"u8.ToArray()),
        };
        var words = new PutRepresentationRequest
        {
            Format = "text/plain",
            Rel = AddedRepresentationRole.Other,
            StorageUri = "file://uploads/sketch.txt",
            File = ByteSources.ByteSourceOf("words"u8.ToArray()),
        };
        var unsized = words with { File = new ByteSource.Produced(() => new MemoryStream("words"u8.ToArray()), null) };
        var text = new PutAnchoredTextRequest { ContentChecksum = "9f86d081", Language = "es", File = words.File };
        var (conversation, turn) = (ConversationId.Parse("c-1"), TurnId.Parse("t-2"));
        var message = new PutMessageRequest { Name = "In the hills", Format = "text/markdown", File = words.File, PriorTurnId = TurnId.Parse("t-1"), RunId = RunId.Parse("run-1") };
        var given = new PutGivenTextRequest { MadeAs = GivenTextKind.ToolDefinitions, File = words.File };

        var written = await WrittenAsync(async () =>
        {
            await content.PutBinaryAsync(picture with { Representations = [words, words] });
            await content.PutBinaryAsync(picture with { Representations = [words, unsized] });
            await content.PutRepresentationAsync(ResourceId.Parse("res-2"), words);
            await content.PutRepresentationAsync(ResourceId.Parse("res-2"), unsized);
            await content.PutAnchoredTextAsync(ResourceId.Parse("res-2"), text);
            await content.PutAnchoredTextAsync(ResourceId.Parse("res-2"), text with { File = unsized.File });
            await content.PutMessageAsync(conversation, turn, message);
            await content.PutMessageAsync(conversation, turn, message with { File = unsized.File });
            await content.PutGivenTextAsync(given);
            await content.PutGivenTextAsync(given with { File = unsized.File });
        });

        string[] shown =
        [
            """{"name":"A sketch","format":"image/png","storageUri":"file://uploads/sketch.png","sizeBytes":26}""",
            """{"name":"A sketch","format":"image/png","storageUri":"file://uploads/sketch.png"}""",
            """{"resourceId":"res-2","format":"text/plain","rel":"other","storageUri":"file://uploads/sketch.txt","sizeBytes":5}""",
            """{"resourceId":"res-2","format":"text/plain","rel":"other","storageUri":"file://uploads/sketch.txt"}""",
            """{"resourceId":"res-2","format":"application/vnd.xynolog.anchored-text\u002Bjson","rel":"anchored-text","contentChecksum":"9f86d081","sizeBytes":5}""",
            """{"resourceId":"res-2","format":"application/vnd.xynolog.anchored-text\u002Bjson","rel":"anchored-text","contentChecksum":"9f86d081"}""",
            """{"conversationId":"c-1","turnId":"t-2","name":"In the hills","format":"text/markdown","sizeBytes":5}""",
            """{"conversationId":"c-1","turnId":"t-2","name":"In the hills","format":"text/markdown"}""",
            """{"madeAs":"tool-definitions","format":"application/json","sizeBytes":5}""",
            """{"madeAs":"tool-definitions","format":"application/json"}""",
        ];
        Assert.Equal(shown, written.Where(line => line.StartsWith(Head(ServiceTelemetryLogLinesBusOpsItem.PUT, "content"), StringComparison.Ordinal))
            .Select(line => line[line.IndexOf('{', StringComparison.Ordinal)..]));
        Assert.Equal(
            [
                ("image/png", 26L), ("image/png", null), ("text/plain", 5L), ("text/plain", null),
                ("application/vnd.xynolog.anchored-text+json", 5L), ("application/vnd.xynolog.anchored-text+json", null),
                ("text/markdown", 5L), ("text/markdown", null), ("application/json", 5L), ("application/json", null),
            ],
            spans);
    }

    private static string Head(ServiceTelemetryLogLinesBusOpsItem op, string channel) => Table.Line
        .Replace("{op}", WireEnumConverter<ServiceTelemetryLogLinesBusOpsItem>.Wire(op), StringComparison.Ordinal)
        .Replace("{channel}", channel, StringComparison.Ordinal);

    private static string Placeholder(BusPart part) => "{" + WireEnumConverter<BusPart>.Wire(part) + "}";

    /// <summary>The lines the bus log writes while <paramref name="act"/> runs, with its variable set.</summary>
    private static async Task<string[]> WrittenAsync(Func<Task> act)
    {
        var was = Environment.GetEnvironmentVariable(ServiceEnvironmentVariable.XynologBusLog);
        var error = Console.Error;
        using var written = new StringWriter();
        Environment.SetEnvironmentVariable(ServiceEnvironmentVariable.XynologBusLog, "1");
        Console.SetError(written);
        try { await act(); }
        finally
        {
            Console.SetError(error);
            Environment.SetEnvironmentVariable(ServiceEnvironmentVariable.XynologBusLog, was);
        }
        return written.ToString().Split('\n', StringSplitOptions.RemoveEmptyEntries);
    }
}
