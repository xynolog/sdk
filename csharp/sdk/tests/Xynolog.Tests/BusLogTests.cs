using System.Diagnostics;
using System.Net;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Errors;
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
        using var table = JsonDocument.Parse(File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "specs/bus/log-cases.json")));
        foreach (var test in table.RootElement.GetProperty("cases").EnumerateArray())
        {
            var payload = JsonNode.Parse(test.GetProperty("payload").GetRawText());
            var before = payload?.DeepClone();
            var shown = BusLog.Shown(payload);
            Assert.True(JsonNode.DeepEquals(JsonNode.Parse(test.GetProperty("shown").GetRawText()), shown), test.GetProperty("why").GetString());
            Assert.True(JsonNode.DeepEquals(before, payload));
        }
    }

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
    public async Task AFrameWhosePayloadTheLineRefusesIsDeliveredAndTheRefusalIsAFailure()
    {
        using var server = new TransportTests.Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        await TransportTests.OpenAsync(transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await server.Subscriptions.Reader.ReadAsync(deadline.Token);
        await using var frames = transport.Frames("beckon:focus", deadline.Token).GetAsyncEnumerator();
        await using var failures = transport.Errors(deadline.Token).GetAsyncEnumerator();
        var delivered = new List<JsonElement>();

        var written = await WrittenAsync(async () =>
        {
            var first = frames.MoveNextAsync().AsTask();
            var failed = failures.MoveNextAsync().AsTask();
            // A number past the greatest double, read as an infinity: what JSON has no text for.
            server.Stream.Push("id: e-1\nevent: bus-event\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"carried\":1e400}}\n\n");
            server.Stream.Push("id: e-2\nevent: bus-event\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"resourceId\":\"res-1\"}}\n\n");
            Assert.True(await first);
            delivered.Add(Assert.IsType<ReceivedBusFrame>(frames.Current).Frame.Payload);
            Assert.True(await frames.MoveNextAsync());
            delivered.Add(Assert.IsType<ReceivedBusFrame>(frames.Current).Frame.Payload);
            Assert.True(await failed);
        });

        Assert.Equal(ConnectionState.Open, transport.State);
        using var carried = JsonDocument.Parse("""{"carried":1e400}""");
        using var after = JsonDocument.Parse("""{"resourceId":"res-1"}""");
        Assert.Equal(2, delivered.Count);
        Assert.True(JsonElement.DeepEquals(carried.RootElement, delivered[0]), "it is delivered as " + delivered[0].GetRawText());
        Assert.True(JsonElement.DeepEquals(after.RootElement, delivered[1]), "it is delivered as " + delivered[1].GetRawText());
        Assert.Equal(
            (TransportErrorCode.Error, (int?)null, "the stream carried a payload on beckon:focus the bus log refuses: Infinity is no JSON number."),
            (failures.Current.Code, failures.Current.Status, failures.Current.Message));
        // No line, not even a part of one, is written of the frame the line refuses.
        Assert.Equal([Head(ServiceTelemetryLogLinesBusOpsItem.RECV, "beckon:focus") + """ {"resourceId":"res-1"}"""], written);
    }

    [Fact]
    public async Task ReadsOfContentAreWrittenAsGetsOnContent()
    {
        using var server = new TransportTests.Handler();
        server.Other = (request, _) => Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
        {
            Content = new StringContent(request.RequestUri?.AbsolutePath switch
            {
                "/resources/r1/jsonld" => "{\"resource\":{\"@context\":\"https://schema.org/\",\"@id\":\"r1\",\"name\":\"one\",\"representations\":[]},\"annotations\":[]}",
                "/resources/r1/annotations" => "{\"annotations\":[],\"total\":0}",
                var path => throw new InvalidOperationException("Unexpected path " + path),
            }),
        });
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        using var content = new HttpContentTransport(transport);
        var resource = ResourceId.Parse("r1");

        var written = await WrittenAsync(async () =>
        {
            await content.GetResourceGraphAsync(resource);
            await content.GetAnnotationsAsync(resource);
        });

        Assert.Equal(
            [
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"resourceId":"r1","graph":true}""",
                Head(ServiceTelemetryLogLinesBusOpsItem.GET, "content") + """ {"resourceId":"r1","annotations":true}""",
            ],
            written);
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
