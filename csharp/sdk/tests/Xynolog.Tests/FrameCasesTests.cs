using System.Runtime.CompilerServices;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Protocol;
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
        var cases = new TheoryData<string>();
        foreach (var row in ProtocolData.BusFrameCases(ProtocolTree.Root).Cases) cases.Add(FrameCasesWhy(row));
        return cases;
    }

    [Fact]
    public void TheFrameTableHasAFrameOfEachKind()
    {
        var cases = ProtocolData.BusFrameCases(ProtocolTree.Root).Cases;
        var refused = cases.Select(FrameCasesRefusalOf).OfType<FrameCasesRefusal>().ToArray();
        Assert.NotEqual(cases.Count, refused.Length);
        Assert.Equal([BusFrameCasesFrameRefusalReason.Lacks, BusFrameCasesFrameRefusalReason.Malformed], refused.Select(row => row.Reason).Distinct().Order());
        Assert.Equal([BusFrameCasesTold.Readers, BusFrameCasesTold.FailureReport], refused.Select(row => row.Told).Distinct().Order());
        Assert.Equal([BusFrameCasesPayload.AsItCame, BusFrameCasesPayload.None], refused.Select(row => row.Payload).Distinct().Order());
        Assert.Equal([BusFrameCasesRequest.Fails, BusFrameCasesRequest.Waits], refused.Select(row => row.Request).OfType<BusFrameCasesRequest>().Distinct().Order());
    }

    [Theory]
    [MemberData(nameof(FrameCases))]
    public async Task TheStreamReaderHoldsEachFrameToBusFrame(string why)
    {
        var table = ProtocolData.BusFrameCases(ProtocolTree.Root);
        var stated = table.Cases.Single(row => FrameCasesWhy(row) == why);
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token",
            NamedChannels(table), new TransportTiming(), httpClient: http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        await (stated switch
        {
            BusFrameCasesCasesItem.Delivered { Value: var delivered } => FrameCasesDeliveredAsync(server, transport, delivered, deadline.Token),
            BusFrameCasesCasesItem.FrameRefused or BusFrameCasesCasesItem.LineRefused =>
                FrameCasesRefusedAsync(server, transport, FrameCasesRefusalOf(stated) ?? throw new InvalidOperationException(why + " is refused, and states no refusal."), deadline.Token),
        });
    }

    /// <summary>A case's <c>why</c>, which names it.</summary>
    private static string FrameCasesWhy(BusFrameCasesCasesItem row) => row switch
    {
        BusFrameCasesCasesItem.Delivered { Value: var delivered } => delivered.Why,
        BusFrameCasesCasesItem.FrameRefused { Value: var refused } => refused.Why,
        BusFrameCasesCasesItem.LineRefused { Value: var refused } => refused.Why,
    };

    /// <summary>What a refused case states of its refusal, whether it states a frame or a line: none of a delivered one.
    /// A line's refusal carries no payload.</summary>
    private sealed record FrameCasesRefusal(JsonElement? Frame, string? Line, string Member, BusFrameCasesFrameRefusalReason Reason,
        BusFrameCasesTold Told, BusFrameCasesPayload Payload, string? CorrelationId, BusFrameCasesRequest? Request);

    private static FrameCasesRefusal? FrameCasesRefusalOf(BusFrameCasesCasesItem row) => row switch
    {
        BusFrameCasesCasesItem.Delivered => null,
        BusFrameCasesCasesItem.FrameRefused { Value: var refused } =>
            new(refused.Frame, null, refused.Member, refused.Reason, refused.Told, refused.Payload, refused.CorrelationId, refused.Request),
        BusFrameCasesCasesItem.LineRefused { Value: var refused } =>
            new(null, refused.Data, refused.Member, refused.Reason, refused.Told, BusFrameCasesPayload.None, refused.CorrelationId, refused.Request),
    };

    /// <summary>A delivered case: its frame is delivered as it came, and what a typed reader of its channel reads is the
    /// case's <c>read</c>, or the frame's payload.</summary>
    private static async Task FrameCasesDeliveredAsync(Handler server, HttpTransport transport, BusFrameCasesDelivered stated, CancellationToken cancellation)
    {
        var replies = BusOperations.BrowseResourceRequested;
        var gathered = BusOperations.GatherRequested;
        var frame = JsonSerializer.SerializeToElement(stated.Frame);
        var deliveredOn = stated.Frame.Channel;
        var wire = new Bus(transport, new ClientTiming());
        await using var delivered = new Reading<Carried>(transport.Frames(deliveredOn, cancellation));
        // A failure's channel is read by type: what its reader reads is the case's `read`, or the frame's payload.
        await using var byType = deliveredOn == replies.Failure.Name ? new Reading<JsonElement>(PayloadsRead(wire.Frames(replies.Failure, cancellation: cancellation)))
            : deliveredOn == gathered.Failure.Name ? new Reading<JsonElement>(PayloadsRead(wire.Frames(gathered.Failure, cancellation: cancellation)))
            : null;
        await using var failures = new Reading<TransportError>(transport.Errors(cancellation));
        Carry(server, "e-1", frame.GetRawText());
        Carry(server, "e-2", NamesNoChannel);
        var received = Assert.IsType<ReceivedBusFrame>(await delivered.NextAsync());
        Assert.True(JsonElement.DeepEquals(frame, Written(received.Frame)), "it is delivered as " + JsonSerializer.Serialize(Written(received.Frame)));
        if (byType is null)
        {
            Assert.True(stated.Read is null, "it states what is read of " + deliveredOn + ", which this runner reads by no type");
        }
        else
        {
            var readByType = await byType.NextAsync();
            Assert.True(JsonElement.DeepEquals(stated.Read ?? stated.Frame.Payload, readByType), "its typed reader reads " + readByType.GetRawText());
        }
        AssertToldNoFrame(Xynolog.Serialization.Required.Undecoded, await failures.NextAsync());
    }

    /// <summary>A refused case: its frame or line is refused for the fault it states, told to whom it states, with the
    /// payload it states, and a request awaiting its reply fails or waits as it states.</summary>
    private static async Task FrameCasesRefusedAsync(Handler server, HttpTransport transport, FrameCasesRefusal stated, CancellationToken cancellation)
    {
        var replies = BusOperations.BrowseResourceRequested;
        var line = stated.Line;
        // A line stated as `data` names its channel and correlation id as a frame does, unless it is no JSON object.
        var framed = stated.Frame is { } frameStated ? JsonNode.Parse(frameStated.GetRawText()) : MembersOf(line ?? throw new InvalidOperationException("A case carries a frame or a line."));
        var fault = Xynolog.Serialization.Required.At(stated.Member, FrameCasesReason(stated.Reason));
        var named = framed?["channel"] is JsonValue channelHeld && channelHeld.TryGetValue<string>(out var channelNamed) ? channelNamed : null;
        // A reply's channels are read by type as beckon:focus is: every other case told to its readers is on beckon:focus.
        var channel = named == replies.Result.Name || named == replies.Failure.Name ? named : BusChannels.BeckonFocus.Name;
        var replied = channel != BusChannels.BeckonFocus.Name;
        var correlation = stated.CorrelationId;
        // The payload the case's refusal carries, as its `payload` states it.
        var payload = stated.Payload switch
        {
            BusFrameCasesPayload.AsItCame => stated.Frame is { ValueKind: JsonValueKind.Object } frame && frame.TryGetProperty("payload", out var framePayload)
                ? JsonNode.Parse(framePayload.GetRawText())
                : throw new InvalidOperationException("Its refusal carries its frame's payload as it came, and the case states no frame's payload."),
            BusFrameCasesPayload.None => null,
        };

        // A request's case awaits the reply its runner's request names: this one's requests choose their own ids, so its
        // line carries the request's id in place of the table's.
        using var asking = CancellationTokenSource.CreateLinkedTokenSource(cancellation);
        Task<JsonElement?>? request = null;
        if (stated.Request is not null)
        {
            request = transport.RequestAsync(replies.Request.Name, JsonSerializer.SerializeToElement(new { resourceId = "res-1" }), new ClientTiming().BusRequestTimeoutMs, asking.Token);
            var (sent, _) = await server.Emits.Reader.ReadAsync(cancellation);
            var asked = Text(sent, "correlationId");
            if (framed?["correlationId"] is JsonValue held && held.TryGetValue<string>(out var id) && id == AwaitedReply)
                framed["correlationId"] = asked;
            // A line stated as `data` may be no JSON object, and its request's id is carried all the same.
            line = line?.Replace("\"correlationId\":\"" + AwaitedReply + "\"", "\"correlationId\":\"" + asked + "\"", StringComparison.Ordinal);
            if (correlation == AwaitedReply) correlation = asked;
        }

        var bus = new Bus(transport, new ClientTiming());
        await using var carried = new Reading<Carried>(transport.Frames(channel, cancellation));
        await using var typed = new Reading<Heard<BeckonFocusEvent>>(bus.Frames(BusChannels.BeckonFocus, cancellation: cancellation));
        await using var typedReply = channel == replies.Result.Name ? new Reading<FrameRefusal>(RefusalsRead(bus.Frames(replies.Result, cancellation: cancellation)))
            : channel == replies.Failure.Name ? new Reading<FrameRefusal>(RefusalsRead(bus.Frames(replies.Failure, cancellation: cancellation)))
            : null;
        await using var told = new Reading<TransportError>(transport.Errors(cancellation));
        Carry(server, "e-1", line ?? framed?.ToJsonString() ?? throw new InvalidOperationException("A case carries a frame or a line."));
        Carry(server, "e-2", NamesNoChannel);
        Carry(server, "e-3", FrameAfter);

        var read = await typed.BeforeAsync(heard => heard is Heard<BeckonFocusEvent>.Delivered { Frame.Payload.ResourceId.Value: "after" });
        // A reply's channel carries nothing but the case's line, and the frame after it is on another.
        List<Carried> came = replied ? [await carried.NextAsync()] : await carried.BeforeAsync(IsTheFrameAfter);
        switch (stated.Told)
        {
            case BusFrameCasesTold.Readers:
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
                if (stated.Frame is { } busFrame && Xynolog.Serialization.Required.FaultOf("BusFrame", busFrame, out _) is null)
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
            case BusFrameCasesTold.FailureReport:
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
        switch (stated.Request)
        {
            case BusFrameCasesRequest.Fails:
                var failure = await Assert.ThrowsAsync<TransportError>(() => request.WaitAsync(cancellation));
                Assert.Equal(TransportErrorCode.Error, failure.Code);
                Assert.Equal("a frame on " + channel + " is not that channel's: " + fault.Said(), failure.Message);
                break;
            case BusFrameCasesRequest.Waits:
                Assert.NotSame(request, await Task.WhenAny(request, Task.Delay(TimeSpan.FromMilliseconds(100), cancellation)));
                asking.Cancel();
                await Assert.ThrowsAnyAsync<OperationCanceledException>(() => request);
                break;
            case var outcome:
                throw new InvalidOperationException("a request the table does not give: " + outcome);
        }
    }

    /// <summary>The table's reason, a word of FrameRefusalReason, as the SDK's type of it.</summary>
    private static FrameRefusalReason FrameCasesReason(BusFrameCasesFrameRefusalReason reason) =>
        JsonSerializer.SerializeToElement(reason).Deserialize<FrameRefusalReason>();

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
    private static string[] NamedChannels(BusFrameCasesTable table) =>
        table.Cases.Select(row => row switch
        {
            BusFrameCasesCasesItem.Delivered { Value: var delivered } => delivered.Frame.Channel,
            BusFrameCasesCasesItem.FrameRefused { Value: var refused } => FrameCasesChannel(JsonNode.Parse(refused.Frame.GetRawText()) as JsonObject),
            BusFrameCasesCasesItem.LineRefused { Value: var refused } => FrameCasesChannel(MembersOf(refused.Data)),
        }).OfType<string>().Distinct().ToArray();

    /// <summary>The channel <paramref name="members"/> names, if it names one by a text.</summary>
    private static string? FrameCasesChannel(JsonObject? members) =>
        members?["channel"] is JsonValue held && held.TryGetValue<string>(out var channel) ? channel : null;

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
