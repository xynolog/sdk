using System.Runtime.CompilerServices;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Serialization;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>
/// The stream's reader, held to protocol/specs/src/bus/frame-cases.json: the table every SDK's stream reader runs. Each
/// case's line is carried on the stand-in gateway's stream, followed by a line that names no channel and a frame of
/// <c>beckon:focus</c> read cleanly. What the transport delivers, what a typed read of the case's channel is given, what
/// the failure report is told before that line, and what becomes of a request awaiting the case's reply are each held
/// to the case; the frame's coming shows the stream went on.
/// </summary>
public sealed partial class TransportTests
{
    /// <summary>The correlation id a request's case names the request awaiting its reply by.</summary>
    private const string AwaitedReply = "c-1";

    /// <summary>A line that names no channel: what the failure report is told after each case's line.</summary>
    private const string NamesNoChannel = "{";

    /// <summary>The frame each case's line is followed by, read cleanly.</summary>
    private const string FrameAfter = """{"channel":"beckon:focus","payload":{"resourceId":"after"}}""";

    public static TheoryData<string> FrameCases()
    {
        using var table = ReadSpec("bus/frame-cases.json");
        var cases = new TheoryData<string>();
        foreach (var row in table.RootElement.GetProperty("cases").EnumerateArray()) cases.Add(Text(row, "why"));
        return cases;
    }

    [Fact]
    public void TheFrameTableHasAFrameOfEachKind()
    {
        using var table = ReadSpec("bus/frame-cases.json");
        var cases = table.RootElement.GetProperty("cases").EnumerateArray().ToArray();
        var refused = cases.Where(row => row.TryGetProperty("refused", out _)).ToArray();
        Assert.NotEqual(cases.Length, refused.Length);
        Assert.Equal(["lacks", "malformed"], refused.Select(row => Text(row, "reason")).Distinct().Order(StringComparer.Ordinal));
        Assert.Equal(["failure-report", "readers"], refused.Select(row => Text(row, "told")).Distinct().Order(StringComparer.Ordinal));
        Assert.Equal(["as it came", "none"], refused.Select(row => Text(row, "payload")).Distinct().Order(StringComparer.Ordinal));
        Assert.Equal(["fails", "waits"], refused.Where(row => row.TryGetProperty("request", out _))
            .Select(row => Text(row, "request")).Distinct().Order(StringComparer.Ordinal));
    }

    [Theory]
    [MemberData(nameof(FrameCases))]
    public async Task TheStreamReaderHoldsEachFrameToBusFrame(string why)
    {
        using var table = ReadSpec("bus/frame-cases.json");
        var stated = table.RootElement.GetProperty("cases").EnumerateArray().Single(row => Text(row, "why") == why);
        using var server = new Handler();
        using var http = new HttpClient(server);
        var replies = BusOperations.BrowseResourceRequested;
        var gathered = BusOperations.GatherRequested;
        using var transport = new HttpTransport("http://unit.test", "token",
            NamedChannels(table), new TransportTiming(), httpClient: http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);

        if (!stated.TryGetProperty("refused", out _))
        {
            Assert.Equal(["frame", "why"], stated.EnumerateObject().Select(member => member.Name).Where(name => name != "read").Order(StringComparer.Ordinal));
            var frame = stated.GetProperty("frame");
            var deliveredOn = Text(frame, "channel");
            var wire = new Bus(transport, new ClientTiming());
            await using var delivered = new Reading<Carried>(transport.Frames(deliveredOn, deadline.Token));
            // A failure's channel is read by type: what its reader reads is the case's `read`, or the frame's payload.
            await using var byType = deliveredOn == replies.Failure.Name ? new Reading<JsonElement>(PayloadsRead(wire.Frames(replies.Failure, cancellation: deadline.Token)))
                : deliveredOn == gathered.Failure.Name ? new Reading<JsonElement>(PayloadsRead(wire.Frames(gathered.Failure, cancellation: deadline.Token)))
                : null;
            await using var failures = new Reading<TransportError>(transport.Errors(deadline.Token));
            Carry(server, "e-1", JsonSerializer.Serialize(frame));
            Carry(server, "e-2", NamesNoChannel);
            var received = Assert.IsType<ReceivedBusFrame>(await delivered.NextAsync());
            Assert.True(JsonElement.DeepEquals(frame, Written(received.Frame)), "it is delivered as " + JsonSerializer.Serialize(Written(received.Frame)));
            if (byType is null)
            {
                Assert.False(stated.TryGetProperty("read", out _), "it states what is read of " + deliveredOn + ", which this runner reads by no type");
            }
            else
            {
                var readByType = await byType.NextAsync();
                Assert.True(JsonElement.DeepEquals(stated.TryGetProperty("read", out var stating) ? stating : frame.GetProperty("payload"), readByType),
                    "its typed reader reads " + readByType.GetRawText());
            }
            AssertToldNoFrame(Xynolog.Serialization.Required.Undecoded, await failures.NextAsync());
            return;
        }

        var line = stated.TryGetProperty("data", out var data) ? data.GetString() : null;
        // A line stated as `data` names its channel and correlation id as a frame does, unless it is no JSON object.
        var framed = line is null ? JsonNode.Parse(stated.GetProperty("frame").GetRawText()) : MembersOf(line);
        Assert.Equal(new[] { "member", "payload", "reason", "refused", "told", "why", line is null ? "frame" : "data" }.Order(StringComparer.Ordinal),
            stated.EnumerateObject().Select(member => member.Name).Where(name => name is not ("correlationId" or "request")).Order(StringComparer.Ordinal));
        var fault = Xynolog.Serialization.Required.At(Text(stated, "member"), stated.GetProperty("reason").Deserialize<FrameRefusalReason>());
        var named = framed?["channel"] is JsonValue channelHeld && channelHeld.TryGetValue<string>(out var channelNamed) ? channelNamed : null;
        // A reply's channels are read by type as beckon:focus is: every other case told to its readers is on beckon:focus.
        var channel = named == replies.Result.Name || named == replies.Failure.Name ? named : BusChannels.BeckonFocus.Name;
        var replied = channel != BusChannels.BeckonFocus.Name;
        var correlation = stated.TryGetProperty("correlationId", out var carriedId) ? carriedId.GetString() : null;
        // The payload the case's refusal carries, as its `payload` states it.
        var payload = Text(stated, "payload") switch
        {
            "as it came" => line is null && stated.GetProperty("frame").TryGetProperty("payload", out var framePayload)
                ? JsonNode.Parse(framePayload.GetRawText())
                : throw new InvalidOperationException("Its refusal carries its frame's payload as it came, and the case states no frame's payload."),
            "none" => null,
            var other => throw new InvalidOperationException("a payload the table does not give: " + other),
        };

        // A request's case awaits the reply its runner's request names: this one's requests choose their own ids, so its
        // line carries the request's id in place of the table's.
        using var asking = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token);
        Task<JsonElement?>? request = null;
        if (stated.TryGetProperty("request", out _))
        {
            request = transport.RequestAsync(replies.Request.Name, JsonSerializer.SerializeToElement(new { resourceId = "res-1" }), new ClientTiming().BusRequestTimeoutMs, asking.Token);
            var (sent, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            var asked = Text(sent, "correlationId");
            if (framed?["correlationId"] is JsonValue held && held.TryGetValue<string>(out var id) && id == AwaitedReply)
                framed["correlationId"] = asked;
            // A line stated as `data` may be no JSON object, and its request's id is carried all the same.
            line = line?.Replace("\"correlationId\":\"" + AwaitedReply + "\"", "\"correlationId\":\"" + asked + "\"", StringComparison.Ordinal);
            if (correlation == AwaitedReply) correlation = asked;
        }

        var bus = new Bus(transport, new ClientTiming());
        await using var carried = new Reading<Carried>(transport.Frames(channel, deadline.Token));
        await using var typed = new Reading<Heard<BeckonFocusEvent>>(bus.Frames(BusChannels.BeckonFocus, cancellation: deadline.Token));
        await using var typedReply = channel == replies.Result.Name ? new Reading<FrameRefusal>(RefusalsRead(bus.Frames(replies.Result, cancellation: deadline.Token)))
            : channel == replies.Failure.Name ? new Reading<FrameRefusal>(RefusalsRead(bus.Frames(replies.Failure, cancellation: deadline.Token)))
            : null;
        await using var told = new Reading<TransportError>(transport.Errors(deadline.Token));
        Carry(server, "e-1", line ?? framed?.ToJsonString() ?? throw new InvalidOperationException("A case carries a frame or a line."));
        Carry(server, "e-2", NamesNoChannel);
        Carry(server, "e-3", FrameAfter);

        var read = await typed.BeforeAsync(heard => heard is Heard<BeckonFocusEvent>.Delivered { Frame.Payload.ResourceId.Value: "after" });
        // A reply's channel carries nothing but the case's line, and the frame after it is on another.
        List<Carried> came = replied ? [await carried.NextAsync()] : await carried.BeforeAsync(IsTheFrameAfter);
        switch (Text(stated, "told"))
        {
            case "readers":
                var frame = framed ?? throw new InvalidOperationException("A case told to its readers names them.");
                var refusal = typedReply is null
                    ? Assert.IsType<Heard<BeckonFocusEvent>.Refused>(Assert.Single(read)).Refusal
                    : await typedReply.NextAsync();
                Assert.Equal((channel, fault.Member, fault.Reason), (refusal.Channel, refusal.Member, refusal.Reason));
                Assert.True(JsonNode.DeepEquals(payload, refusal.Payload is { } given ? JsonNode.Parse(given.GetRawText()) : null),
                    "it is refused with the payload " + refusal.Payload?.GetRawText());
                Assert.Equal(frame["scope"]?.GetValue<string>(), refusal.Scope?.Value);
                Assert.Equal(correlation, refusal.CorrelationId);
                // A frame BusFrame allows whose payload is not its channel's is its typed reader's to refuse: the transport
                // delivers it. A line stated as `data` is the stream's to refuse, as is a frame BusFrame does not allow.
                if (line is null && Xynolog.Serialization.Required.FaultOf("BusFrame", stated.GetProperty("frame"), out _) is null)
                {
                    var delivered = Assert.IsType<ReceivedBusFrame>(Assert.Single(came)).Frame.Payload;
                    Assert.True(JsonNode.DeepEquals(frame["payload"], JsonNode.Parse(delivered.GetRawText())));
                }
                else
                {
                    Assert.Equal(refusal, Assert.IsType<RefusedBusFrame>(Assert.Single(came)).Refusal);
                }
                AssertToldNoFrame(Xynolog.Serialization.Required.Undecoded, await told.NextAsync());
                break;
            case "failure-report":
                Assert.Null(payload);
                Assert.Empty(came);
                Assert.Empty(read);
                AssertToldNoFrame(fault, await told.NextAsync());
                AssertToldNoFrame(Xynolog.Serialization.Required.Undecoded, await told.NextAsync());
                break;
            case var whom:
                throw new InvalidOperationException("told to whom the table does not give: " + whom);
        }

        if (request is null) return;
        switch (Text(stated, "request"))
        {
            case "fails":
                var failure = await Assert.ThrowsAsync<TransportError>(() => request.WaitAsync(deadline.Token));
                Assert.Equal(TransportErrorCode.Error, failure.Code);
                Assert.Equal("a frame on " + channel + " is not that channel's: " + fault.Said(), failure.Message);
                break;
            case "waits":
                Assert.NotSame(request, await Task.WhenAny(request, Task.Delay(TimeSpan.FromMilliseconds(100), deadline.Token)));
                asking.Cancel();
                await Assert.ThrowsAnyAsync<OperationCanceledException>(() => request);
                break;
            case var outcome:
                throw new InvalidOperationException("a request the table does not give: " + outcome);
        }
    }

    /// <summary>What a typed reader reads of each frame's payload, written as the wire states it.</summary>
    private static async IAsyncEnumerable<JsonElement> PayloadsRead<T>(IAsyncEnumerable<Heard<T>> heard,
        [EnumeratorCancellation] CancellationToken cancellation = default) where T : class
    {
        await foreach (var one in heard.WithCancellation(cancellation))
            yield return JsonSerializer.SerializeToElement(Assert.IsType<Heard<T>.Delivered>(one).Frame.Payload);
    }

    /// <summary>The refusal a typed reader gives in place of each frame.</summary>
    private static async IAsyncEnumerable<FrameRefusal> RefusalsRead<T>(IAsyncEnumerable<Heard<T>> heard,
        [EnumeratorCancellation] CancellationToken cancellation = default) where T : class
    {
        await foreach (var one in heard.WithCancellation(cancellation))
            yield return Assert.IsType<Heard<T>.Refused>(one).Refusal;
    }

    /// <summary>The members of <paramref name="data"/>, a line a case states as it is written: none for one that is no
    /// JSON object.</summary>
    private static JsonObject? MembersOf(string data)
    {
        try { return JsonNode.Parse(data) as JsonObject; }
        catch (JsonException) { return null; }
    }

    /// <summary>Each channel the table's frames and lines name, once: the channels the transport subscribes to.</summary>
    private static string[] NamedChannels(JsonDocument table) =>
        table.RootElement.GetProperty("cases").EnumerateArray()
            .Select(row => row.TryGetProperty("frame", out var frame) ? JsonNode.Parse(frame.GetRawText()) as JsonObject : MembersOf(Text(row, "data")))
            .Select(members => members?["channel"] is JsonValue held && held.TryGetValue<string>(out var channel) ? channel : null)
            .OfType<string>().Distinct().ToArray();

    private static bool IsTheFrameAfter(Carried carried) =>
        carried is ReceivedBusFrame received && received.Frame.Payload.TryGetProperty("resourceId", out var resource)
        && resource.ValueKind == JsonValueKind.String && resource.GetString() == "after";

    /// <summary>A <c>bus-event</c> line carrying <paramref name="data"/>, as the gateway's stream carries one.</summary>
    private static void Carry(Handler server, string id, string data) =>
        server.Stream.Push("id: " + id + "\nevent: bus-event\ndata: " + data + "\n\n");

    /// <summary><paramref name="frame"/> as the wire states one.</summary>
    private static JsonElement Written(BusFrame frame)
    {
        var written = new JsonObject { ["channel"] = frame.Channel, ["payload"] = JsonNode.Parse(frame.Payload.GetRawText()) };
        if (frame.CorrelationId is { } correlation) written["correlationId"] = correlation;
        if (frame.Scope is { } scope) written["scope"] = scope.Value;
        return JsonSerializer.SerializeToElement(written);
    }

    /// <summary>That <paramref name="failure"/> is what the failure report is told of a line with
    /// <paramref name="fault"/>.</summary>
    private static void AssertToldNoFrame(Fault fault, TransportError failure)
    {
        Assert.Equal((TransportErrorCode.Error, (int?)null, "the stream carried what is not a frame: " + fault.Said()), (failure.Code, failure.Status, failure.Message));
    }

    /// <summary>A reading of <paramref name="source"/> begun at once, so it hears what is carried from now on.</summary>
    private sealed class Reading<T> : IAsyncDisposable
    {
        private readonly CancellationTokenSource stop = new();
        private readonly IAsyncEnumerator<T> items;
        private Task<bool>? next;

        internal Reading(IAsyncEnumerable<T> source)
        {
            items = source.GetAsyncEnumerator(stop.Token);
            next = items.MoveNextAsync().AsTask();
        }

        internal async Task<T> NextAsync()
        {
            var moving = next ?? items.MoveNextAsync().AsTask();
            next = null;
            Assert.True(await moving, "the reading ended");
            return items.Current;
        }

        /// <summary>What came, up to the first that <paramref name="last"/> holds of, and without it.</summary>
        internal async Task<List<T>> BeforeAsync(Func<T, bool> last)
        {
            var read = new List<T>();
            for (var item = await NextAsync(); !last(item); item = await NextAsync()) read.Add(item);
            return read;
        }

        public async ValueTask DisposeAsync()
        {
            // A reading begun and never read is let go before its enumerator is.
            stop.Cancel();
            if (next is { } pending) await ((Task)pending).ConfigureAwait(ConfigureAwaitOptions.SuppressThrowing);
            await items.DisposeAsync();
            stop.Dispose();
        }
    }
}
