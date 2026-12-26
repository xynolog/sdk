using Xynolog.Protocol;
using Xynolog.Errors;
using System.Diagnostics;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Text.Json;
using System.Threading.Channels;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    [Theory]
    [InlineData("bind", "initiate")]
    [InlineData("bind", "reportBodyError")]
    [InlineData("beckon", "hover")]
    [InlineData("beckon", "sparkle")]
    public async Task LocalSignalsFollowTheirSurfaceCases(string space, string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        var row = SurfaceStated(space, method);
        var expected = SurfaceLocal(row);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));

        async Task VerifyAsync<T>(BusChannel<T> channel, Action signal, ClientSurfaceCasesItem example) where T : class
        {
            using var listening = client.Bus.Listen([channel.Name]);
            signal();
            var frame = Assert.IsType<ReceivedBusFrame>(await listening.Reader.ReadAsync(deadline.Token)).Frame;
            Assert.Equal(expected, frame.Channel);
            Assert.True(JsonElement.DeepEquals(example.Sends, frame.Payload));
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }

        foreach (var example in row.Cases)
        {
            var args = example.Args;
            switch (method)
            {
                case "initiate":
                    var binding = args.GetProperty("input").Deserialize<BindInitiateCommand>() ?? throw new InvalidOperationException("No binding");
                    await VerifyAsync(BusChannels.BindInitiate, () => client.Bind.Initiate(binding), example);
                    break;
                case "reportBodyError":
                    var error = args.GetProperty("input").Deserialize<ResourceErrorEvent>() ?? throw new InvalidOperationException("No error");
                    await VerifyAsync(BusChannels.BindBodyError, () => client.Bind.ReportBodyError(error), example);
                    break;
                case "hover":
                    await VerifyAsync(BusChannels.BeckonHover, () => client.Beckon.Hover(args.GetProperty("annotationId").Deserialize<AnnotationId?>()), example);
                    break;
                case "sparkle":
                    await VerifyAsync(BusChannels.BeckonSparkle, () => client.Beckon.Sparkle(args.GetProperty("annotationId").Deserialize<AnnotationId>()), example);
                    break;
                default: throw new InvalidOperationException("Unknown local method: " + method);
            }
        }
    }

    [Theory]
    [InlineData("attention", 0)]
    [InlineData("click", null)]
    [InlineData("openResource", 2)]
    [InlineData("sparkleAll", 1)]
    public async Task BeckonWireSignalsFollowTheirSurfaceCases(string method, int? count)
    {
        using var server = new Handler { EmitReply = JsonSerializer.Serialize(new BusEmitAccepted { Subscribers = count }) };
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        var row = SurfaceStated("beckon", method);
        var expected = SurfaceEmit(row);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        foreach (var example in row.Cases)
        {
            var args = example.Args;
            var result = method switch
            {
                "attention" => await client.Beckon.AttentionAsync(args.GetProperty("resourceId").Deserialize<ResourceId>(),
                    args.TryGetProperty("annotationId", out var id) ? id.Deserialize<AnnotationId?>() : null, deadline.Token),
                "click" => await client.Beckon.ClickAsync(args.GetProperty("annotationId").Deserialize<AnnotationId>(), deadline.Token),
                "openResource" => await client.Beckon.OpenResourceAsync(args.GetProperty("resourceId").Deserialize<ResourceId>(), deadline.Token),
                "sparkleAll" => await client.Beckon.SparkleAllAsync(args.GetProperty("annotationId").Deserialize<AnnotationId>(), deadline.Token),
                _ => throw new InvalidOperationException("Unknown wire method: " + method),
            };
            var sent = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(expected, sent.Body.GetProperty("channel").GetString());
            Assert.True(JsonElement.DeepEquals(example.Sends, sent.Body.GetProperty("payload")));
            Assert.Equal(count, result);
        }
    }

    [Fact]
    public async Task BindingBodyAwaitsTheSharedOperationReply()
    {
        var row = SurfaceStated("bind", "body");
        var expected = SurfaceRequest(row);
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        foreach (var example in row.Cases)
        {
            var args = example.Args;
            var pending = client.Bind.BodyAsync(args.GetProperty("resourceId").Deserialize<ResourceId>(),
                args.GetProperty("annotationId").Deserialize<AnnotationId>(),
                args.GetProperty("operations").Deserialize<BindBodyOperation[]>() ?? throw new InvalidOperationException("No operations"),
                SurfaceInstrument(args), deadline.Token);
            var sent = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.False(pending.IsCompleted);
            Assert.Equal(expected, sent.Body.GetProperty("channel").GetString());
            Assert.True(JsonElement.DeepEquals(example.Sends, sent.Body.GetProperty("payload")));
            var frame = JsonSerializer.Serialize(new
            {
                channel = BusOperations.BindUpdateBody.Result.Name,
                correlationId = sent.Body.GetProperty("correlationId").GetString(),
                payload = new { },
            });
            server.Stream.Push("event: bus-event\ndata: " + frame + "\n\n");
            await pending.WaitAsync(deadline.Token);
        }
    }

    [Fact]
    public async Task LocalBusBridgesWireFramesAndKeepsLocalSignalsOffTheWire()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        await OpenAsync(client.Transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await using var local = client.Bus.Frames(BusChannels.BeckonSparkle, cancellation: deadline.Token).GetAsyncEnumerator();
        await using var wire = client.Wire.Frames(BusChannels.BeckonSparkle, cancellation: deadline.Token).GetAsyncEnumerator();
        var localFirst = local.MoveNextAsync().AsTask();
        var wireFirst = wire.MoveNextAsync().AsTask();
        client.Beckon.Sparkle(AnnotationId.Parse("ann-local"));
        Assert.True(await localFirst);
        Assert.Equal("ann-local", Assert.IsType<Heard<BeckonSparkleEvent>.Delivered>(local.Current).Frame.Payload.AnnotationId.Value);
        Assert.False(wireFirst.IsCompleted);
        Assert.False(server.Emits.Reader.TryPeek(out _));

        var localNext = local.MoveNextAsync().AsTask();
        server.Stream.Push("event: bus-event\ndata: " + """
            {"channel":"beckon:sparkle","payload":{"annotationId":"ann-wire","_userId":"did:web:example.org:users:ada"}}
            """ + "\n\n");
        Assert.True(await wireFirst);
        Assert.True(await localNext);
        var fromWire = Assert.IsType<Heard<BeckonSparkleEvent>.Delivered>(wire.Current).Frame;
        var fromLocal = Assert.IsType<Heard<BeckonSparkleEvent>.Delivered>(local.Current).Frame;
        Assert.True(JsonElement.DeepEquals(JsonSerializer.SerializeToElement(fromWire.Payload),
            JsonSerializer.SerializeToElement(fromLocal.Payload)));
        Assert.Equal("did:web:example.org:users:ada", fromLocal.UserId?.Value);
        client.Dispose();
        Assert.False(await local.MoveNextAsync());
    }

    // A frame emitted on the client's own bus carries no trace, whatever activity it is emitted in, as in the other SDKs;
    // a frame from the wire, which the bus bridges, keeps the trace its transport delivered it in.
    [Fact]
    public async Task ALocalSignalCarriesNoTraceAndABridgedFrameKeepsItsTransportsTrace()
    {
        const string traceparent = "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01";
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        await OpenAsync(client.Transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        using var carried = client.Bus.Listen([BusChannels.BeckonSparkle.Name]);
        await using var typed = new Reading<Heard<BeckonSparkleEvent>>(client.Bus.Frames(BusChannels.BeckonSparkle, cancellation: deadline.Token));

        using (var emitter = new Activity("local-signal").SetIdFormat(ActivityIdFormat.W3C).Start())
        {
            Assert.Same(emitter, Activity.Current);
            Assert.NotEqual(default, emitter.Context);
            client.Beckon.Sparkle(AnnotationId.Parse("ann-local"));
        }
        var local = Assert.IsType<ReceivedBusFrame>(await carried.Reader.ReadAsync(deadline.Token));
        Assert.Equal(default, local.Trace);
        var localTyped = Assert.IsType<Heard<BeckonSparkleEvent>.Delivered>(await typed.NextAsync()).Frame;
        Assert.Equal("ann-local", localTyped.Payload.AnnotationId.Value);
        Assert.Null(localTyped.Trace);

        server.Stream.Push("event: bus-event\ndata: " + $$$$"""
            {"channel":"beckon:sparkle","payload":{"annotationId":"ann-wire","_trace":{"traceparent":"{{{{traceparent}}}}"}}}
            """ + "\n\n");
        var bridged = Assert.IsType<ReceivedBusFrame>(await carried.Reader.ReadAsync(deadline.Token));
        Assert.Equal(("4bf92f3577b34da6a3ce929d0e0e4736", "00f067aa0ba902b7", ActivityTraceFlags.Recorded),
            (bridged.Trace.TraceId.ToHexString(), bridged.Trace.SpanId.ToHexString(), bridged.Trace.TraceFlags));
        var bridgedTyped = Assert.IsType<Heard<BeckonSparkleEvent>.Delivered>(await typed.NextAsync()).Frame;
        Assert.Equal("ann-wire", bridgedTyped.Payload.AnnotationId.Value);
        Assert.Equal(traceparent, bridgedTyped.Trace?.Traceparent);
    }

    [Fact]
    public async Task TypedFramesKeepAttributionAndRefuseMalformedPayloadsInPlace()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        await OpenAsync(client.Transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await using var frames = client.Wire.Frames(BusChannels.BeckonFocus, cancellation: deadline.Token).GetAsyncEnumerator();
        var first = frames.MoveNextAsync().AsTask();
        server.Stream.Push("event: bus-event\ndata: {\"channel\":\"beckon:focus\",\"payload\":{}}\n\n");
        server.Stream.Push("event: bus-event\ndata: " + """
            {"channel":"beckon:focus","payload":{"resourceId":"r1","_userId":"did:web:example.org:users:ada","_trace":{"traceparent":"00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"}}}
            """ + "\n\n");

        Assert.True(await first);
        var refused = Assert.IsType<Heard<BeckonFocusEvent>.Refused>(frames.Current).Refusal;
        Assert.Equal(("beckon:focus", "payload.resourceId", FrameRefusalReason.Lacks), (refused.Channel, refused.Member, refused.Reason));
        Assert.True(await frames.MoveNextAsync());
        var delivered = Assert.IsType<Heard<BeckonFocusEvent>.Delivered>(frames.Current).Frame;
        Assert.Equal("r1", delivered.Payload.ResourceId.Value);
        Assert.Equal("did:web:example.org:users:ada", delivered.UserId?.Value);
        Assert.StartsWith("00-4bf92f3577b34da6a3ce929d0e0e4736-", delivered.Trace?.Traceparent);
    }

    [Fact]
    public async Task AFrameWhoseTraceTheTableRefusesArrivesWithNoTraceAndWithoutIt()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        await OpenAsync(client.Transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await using var frames = client.Wire.Frames(BusChannels.BeckonFocus, cancellation: deadline.Token).GetAsyncEnumerator();
        var first = frames.MoveNextAsync().AsTask();
        server.Stream.Push("event: bus-event\ndata: " + """
            {"channel":"beckon:focus","payload":{"resourceId":"r1","_trace":{"traceparent":"00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01","tracestate":""}}}
            """ + "\n\n");

        Assert.True(await first);
        var delivered = Assert.IsType<Heard<BeckonFocusEvent>.Delivered>(frames.Current).Frame;
        Assert.Null(delivered.Trace);
    }

    private const string SentIds = "4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7";

    // A frame's trace is read as W3C Trace Context reads one: a version above 00 as 00 for its first four fields when what
    // follows its flags begins with '-'; a 00 of exactly four; each field lowercase hex of its length; version ff and an
    // all-zero trace-id or parent-id no trace; and a tracestate that does not parse discarded, never the trace with it.
    [Theory]
    [InlineData($"00-{SentIds}-01", "vendor=value", $"00-{SentIds}-01", "vendor=value")]
    [InlineData($"00-{SentIds}-01", "vendor", $"00-{SentIds}-01", null)]
    [InlineData($"00-{SentIds}-01", "Vendor=value", $"00-{SentIds}-01", null)]
    [InlineData($"00-{SentIds}-01", "vendor=value,other", $"00-{SentIds}-01", null)]
    [InlineData($"01-{SentIds}-01", null, $"00-{SentIds}-01", null)]
    [InlineData($"cc-{SentIds}-01-what-a-later-version-adds", "vendor=value", $"00-{SentIds}-01", "vendor=value")]
    [InlineData($"01-{SentIds}-01x", null, null, null)]
    [InlineData($"01-{SentIds}-01.later", null, null, null)]
    [InlineData($"ff-{SentIds}-01", null, null, null)]
    [InlineData($"00-{SentIds}-01-", null, null, null)]
    [InlineData($"00-{SentIds}-01-later", null, null, null)]
    [InlineData("00-00000000000000000000000000000000-00f067aa0ba902b7-01", null, null, null)]
    [InlineData("00-4bf92f3577b34da6a3ce929d0e0e4736-0000000000000000-01", null, null, null)]
    [InlineData("00-4BF92F3577B34DA6A3CE929D0E0E4736-00f067aa0ba902b7-01", null, null, null)]
    [InlineData("0g-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01", null, null, null)]
    [InlineData("00-4bf92f3577b34da6a3ce929d0e0e4736x00f067aa0ba902b7-01", null, null, null)]
    public async Task AFramesTraceIsReadAsW3CTraceContextReadsOne(
        string traceparent, string? tracestate, string? readTraceparent, string? readTracestate)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        await OpenAsync(client.Transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await using var frames = client.Wire.Frames(BusChannels.BeckonFocus, cancellation: deadline.Token).GetAsyncEnumerator();
        var first = frames.MoveNextAsync().AsTask();
        var sent = tracestate is null
            ? $$"""{"traceparent":"{{traceparent}}"}"""
            : $$"""{"traceparent":"{{traceparent}}","tracestate":"{{tracestate}}"}""";
        server.Stream.Push(
            "event: bus-event\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"resourceId\":\"r1\",\"_trace\":" + sent + "}}\n\n");

        Assert.True(await first);
        var delivered = Assert.IsType<Heard<BeckonFocusEvent>.Delivered>(frames.Current).Frame;
        Assert.Equal(readTraceparent, delivered.Trace?.Traceparent);
        Assert.Equal(readTracestate, delivered.Trace?.Tracestate);
    }

    // EVENT-BUS § Trace context on a relayed frame: a frame that carried no trace is received in a bus.recv span with no
    // parent, and is delivered in that span's trace, written as W3C and sampled, when the installed tracer records it. With
    // nothing listening, or a sampler that drops the span, it is delivered in none: the dropped span's ids are handed on
    // to nothing. The transport's frame, its typed read and the client's bus, which bridges it, each hold the same trace.
    [Theory]
    [InlineData(null)]
    [InlineData(ActivitySamplingResult.AllDataAndRecorded)]
    [InlineData(ActivitySamplingResult.AllData)]
    [InlineData(ActivitySamplingResult.PropagationData)]
    [InlineData(ActivitySamplingResult.None)]
    public async Task AFrameThatCarriedNoTraceIsDeliveredInItsRecvSpansTraceOnlyWhenTheTracerRecordsIt(ActivitySamplingResult? decision)
    {
        var frame = ProtocolData.BusFrameCases(ProtocolTree.Root).Cases
            .Select(row => row switch
            {
                BusFrameCasesCasesItem.Delivered delivered => delivered.Value.Frame,
                BusFrameCasesCasesItem.FrameRefused or BusFrameCasesCasesItem.LineRefused => null,
            })
            .OfType<BusFrameCasesBusFrame>()
            .First(stated => stated.Channel == BusChannels.BeckonFocus.Name);
        Assert.False(frame.Payload.TryGetProperty(ProtocolFacts.TraceField, out _), "the case's frame carries a trace");
        var received = TelemetrySpans.BusRecv.Replace(TelemetrySpans.Channel, BusChannels.BeckonFocus.Name, StringComparison.Ordinal);
        var begun = new List<Activity>();
        using var listener = decision is { } sampled
            ? new ActivityListener
            {
                ShouldListenTo = source => source.Name == "xynolog",
                Sample = (ref ActivityCreationOptions<ActivityContext> options) =>
                    options.Name == received && options.Parent == default ? sampled : ActivitySamplingResult.None,
                ActivityStarted = activity => { lock (begun) begun.Add(activity); },
            }
            : null;
        if (listener is not null) ActivitySource.AddActivityListener(listener);
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        await OpenAsync(client.Transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await using var carried = new Reading<Carried>(client.Transport.Frames(BusChannels.BeckonFocus.Name, deadline.Token));
        await using var typed = new Reading<Heard<BeckonFocusEvent>>(client.Wire.Frames(BusChannels.BeckonFocus, cancellation: deadline.Token));
        await using var bridged = new Reading<Heard<BeckonFocusEvent>>(client.Bus.Frames(BusChannels.BeckonFocus, cancellation: deadline.Token));
        Carry(server, "e-1", JsonSerializer.Serialize(frame));

        var trace = Assert.IsType<ReceivedBusFrame>(await carried.NextAsync()).Trace;
        var typedTrace = Assert.IsType<Heard<BeckonFocusEvent>.Delivered>(await typed.NextAsync()).Frame.Trace;
        var bridgedTrace = Assert.IsType<Heard<BeckonFocusEvent>.Delivered>(await bridged.NextAsync()).Frame.Trace;
        Assert.Equal(typedTrace, bridgedTrace);
        Activity[] spans;
        lock (begun) spans = [.. begun];
        if (decision == ActivitySamplingResult.AllDataAndRecorded)
        {
            var span = Assert.Single(spans, begunSpan => begunSpan.Context == trace);
            Assert.True(span.Recorded);
            Assert.Equal(default, span.ParentSpanId);
            Assert.Equal(span.Context, trace);
            Assert.Equal($"00-{span.TraceId}-{span.SpanId}-{(byte)span.ActivityTraceFlags:x2}", typedTrace?.Traceparent);
        }
        else
        {
            // The sampler that drops the span with an activity begins it all the same, unrecorded: its ids are not handed on.
            Assert.Equal(decision is ActivitySamplingResult.AllData or ActivitySamplingResult.PropagationData, spans.Length > 0);
            Assert.All(spans, span => Assert.False(span.Recorded));
            Assert.Equal(default, trace);
            Assert.Null(typedTrace);
        }
    }

    [Fact]
    public async Task TypedScopedFramesHoldAndReleaseTheResourceAndFilterOtherScopes()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"],
            new TransportTiming { LazyRemoveMs = 0, LingerMs = 0 }, httpClient: http);
        var bus = new Bus(transport, new ClientTiming());
        await OpenAsync(transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await server.Subscriptions.Reader.ReadAsync(deadline.Token);
        await using (var frames = bus.Frames(BusChannels.MarkBodyUpdated, ResourceId.Parse("r1"), deadline.Token).GetAsyncEnumerator())
        {
            var first = frames.MoveNextAsync().AsTask();
            var subscription = await server.Subscriptions.Reader.ReadAsync(deadline.Token);
            Assert.Equal("r1", Assert.Single(subscription.GetProperty("scoped").EnumerateArray()).GetProperty("scope").GetString());
            server.Stream.Push("event: bus-event\ndata: {\"channel\":\"mark:body-updated\",\"scope\":\"r2\",\"payload\":{}}\n\n");
            server.Stream.Push("event: bus-event\ndata: {\"channel\":\"mark:body-updated\",\"scope\":\"r1\",\"payload\":{}}\n\n");
            Assert.True(await first);
            // An empty payload is not mark:body-updated's: its refusal is told the reader of its own scope alone.
            Assert.Equal("r1", Assert.IsType<Heard<EnrichedResourceEvent>.Refused>(frames.Current).Refusal.Scope?.Value);
        }
        var released = await server.Subscriptions.Reader.ReadAsync(deadline.Token);
        Assert.Empty(released.GetProperty("scoped").EnumerateArray());
    }

    [Fact]
    public async Task TypedEmitUsesTheGeneratedChannelAndPayload()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        await OpenAsync(client.Transport);
        await client.Wire.EmitAsync(BusChannels.BeckonFocus, new BeckonFocusEvent { ResourceId = ResourceId.Parse("r1") },
            correlationId: "typed-emit");
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var sent = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal("token", sent.Token);
        Assert.Equal("beckon:focus", sent.Body.GetProperty("channel").GetString());
        Assert.Equal("typed-emit", sent.Body.GetProperty("correlationId").GetString());
        Assert.Equal("r1", sent.Body.GetProperty("payload").GetProperty("resourceId").GetString());
    }

    [Fact]
    public async Task TypedOperationsDecodeTheDeclaredReplyEnvelope()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        await OpenAsync(client.Transport);
        server.Answer = sent =>
        {
            var frame = JsonSerializer.Serialize(new
            {
                channel = BusOperations.YieldCloneTokenRequested.Result.Name,
                correlationId = sent.GetProperty("correlationId").GetString(),
                payload = JsonSerializer.Deserialize<JsonElement>("""
                    {"response":{"token":"clone","expiresAt":"2026-11-04T00:00:00Z","resource":{"@context":"https://schema.org","@id":"r1","name":"One","representations":[]}}}
                    """),
            });
            server.Stream.Push("event: bus-event\ndata: " + frame + "\n\n");
        };
        var result = await client.Wire.RequestAsync(BusOperations.YieldCloneTokenRequested,
            new YieldCloneTokenRequest { ResourceId = ResourceId.Parse("r1") });
        Assert.Equal("clone", result.Response.Token);
    }

    [Theory]
    [InlineData("addEntityType")]
    [InlineData("addEntityTypes")]
    [InlineData("addTagSchema")]
    public async Task ClientFrameMethodsFollowTheirSurfaceCases(string method)
    {
        var row = SurfaceStated("frame", method);
        var channel = SurfaceRequest(row);

        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "credential", http);
        await OpenAsync(client.Transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));

        async Task ObserveAndAnswerAsync(Task call, string expectedChannel, JsonElement expectedPayload)
        {
            var sent = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal("credential", sent.Token);
            Assert.Equal(expectedChannel, sent.Body.GetProperty("channel").GetString());
            Assert.True(JsonElement.DeepEquals(expectedPayload, sent.Body.GetProperty("payload")));
            Assert.False(call.IsCompleted);
            Assert.False(server.Emits.Reader.TryPeek(out _));
            var result = BusRegistry.Operation(expectedChannel).Result;
            var frame = JsonSerializer.Serialize(new
            {
                channel = result,
                correlationId = sent.Body.GetProperty("correlationId").GetString(),
                payload = new FrameAddOk { Response = new FrameAddOkResponse { Changed = true } },
            });
            server.Stream.Push("event: bus-event\ndata: " + frame + "\n\n");
        }

        foreach (var example in row.Cases)
        {
            var args = example.Args;
            var instrument = SurfaceInstrument(args);
            Task call = method switch
            {
                "addEntityType" => client.Frame.AddEntityTypeAsync(args.GetProperty("type").Deserialize<string>() ?? throw new InvalidOperationException("Missing type"), instrument),
                "addEntityTypes" => client.Frame.AddEntityTypesAsync(args.GetProperty("types").Deserialize<string[]>() ?? throw new InvalidOperationException("Missing types"), instrument),
                "addTagSchema" => client.Frame.AddTagSchemaAsync(args.GetProperty("schema").Deserialize<TagSchema>() ?? throw new InvalidOperationException("Missing schema"), instrument),
                _ => throw new InvalidOperationException("Unknown frame method: " + method),
            };
            await ObserveAndAnswerAsync(call, channel, example.Sends);
            foreach (var next in example.Then ?? [])
            {
                var followUp = next switch
                {
                    ClientSurfaceThenItem.Request request => request.Value,
                    ClientSurfaceThenItem.Content content => throw new InvalidOperationException("frame." + method + " follows up on the content route " + content.Value.Content),
                };
                await ObserveAndAnswerAsync(call, followUp.Request, followUp.Sends);
            }
            await call.WaitAsync(deadline.Token);
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }

        client.Dispose();
        Assert.Equal(ConnectionState.Closed, client.State);
        using var response = await http.GetAsync("http://unit.test/caller-owned");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Theory]
    [InlineData("auth", "me", "current-user", """{"did":"did:web:kb.example:users:ada","domain":"kb.example","email":null,"name":null,"image":null}""")]
    [InlineData("auth", "protectedResourceMetadata", "protected-resource-metadata", """{"resource":"https://kb.example","authorization_servers":["https://issuer.example"],"bearer_methods_supported":["header"]}""")]
    [InlineData("system", "healthCheck", "health", """{"status":"healthy","message":"up","version":"1","timestamp":"2026-11-03T00:00:00Z"}""")]
    [InlineData("system", "status", "status", """{"status":"ready","version":"1","features":{"semanticContent":"up","collaboration":"up"},"message":"ready"}""")]
    public async Task ClientGatewayMethodsFollowTheirSurfaceCases(string space, string method, string driver, string reply)
    {
        var row = SurfaceStated(space, method);
        var example = Assert.Single(row.Cases);
        var steps = ProtocolData.SdkSuite(ProtocolTree.Root).Single(found => found.Name == "gateway-operations").Json.GetProperty("steps").EnumerateArray().ToArray();
        var at = Array.FindIndex(steps, step => step.TryGetProperty("driver", out var name) && name.GetString() == driver);
        Assert.True(at >= 0);
        var wire = steps[at + 1];
        var requests = 0;
        using var server = new Handler
        {
            Other = async (request, cancellation) =>
            {
                requests++;
                Assert.Equal(wire.GetProperty("wire").GetString(), request.Method.Method + " " + request.RequestUri?.AbsolutePath);
                if (wire.TryGetProperty("token", out _)) Assert.Equal("credential", request.Headers.Authorization?.Parameter);
                if (method == "protectedResourceMetadata") Assert.Null(request.Headers.Authorization);
                // A request with no body is sent with empty content (HttpTransport.SendAsync); its case sends {}.
                var sent = request.Content is null ? "" : await request.Content.ReadAsStringAsync(cancellation);
                using var body = JsonDocument.Parse(sent.Length == 0 ? "{}" : sent);
                Assert.True(JsonElement.DeepEquals(example.Sends, body.RootElement));
                return new HttpResponseMessage((HttpStatusCode)wire.GetProperty("status").GetInt32()) { Content = new StringContent(reply) };
            },
        };
        using var http = new HttpClient(server);
        using var client = new XynologClient(new HttpTransport("http://unit.test", "credential", [], new TransportTiming(), httpClient: http), new ClientTiming());
        var actual = method switch
        {
            "me" => JsonSerializer.SerializeToElement(await client.Auth.MeAsync()),
            "protectedResourceMetadata" => JsonSerializer.SerializeToElement(await client.Auth.ProtectedResourceMetadataAsync()),
            "healthCheck" => JsonSerializer.SerializeToElement(await client.System.HealthCheckAsync()),
            "status" => JsonSerializer.SerializeToElement(await client.System.StatusAsync()),
            _ => throw new InvalidOperationException("Unknown gateway method: " + method),
        };
        using var expected = JsonDocument.Parse(reply);
        Assert.True(JsonElement.DeepEquals(expected.RootElement, actual));
        Assert.Equal(1, requests);
    }

    [Fact]
    public async Task TheClientsMediaUrlFollowsItsSurfaceCase()
    {
        var example = Assert.Single(SurfaceStated("auth", "mediaUrl").Cases);
        using var server = new Handler
        {
            Other = async (request, cancellation) =>
            {
                Assert.True(JsonElement.DeepEquals(example.Sends, await BodyAsync(request, cancellation)));
                return new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent("""{"token":"media","expiresInSeconds":90}""") };
            },
        };
        using var http = new HttpClient(server);
        using var client = new XynologClient(new HttpTransport("http://unit.test", "credential", [], new TransportTiming(), httpClient: http), new ClientTiming());
        var checksum = example.Args.GetProperty("checksum").GetString() ?? throw new InvalidOperationException("No checksum");
        var address = await client.Auth.MediaUrlAsync(example.Args.GetProperty("resourceId").Deserialize<ResourceId>(), checksum);
        Assert.Equal(new MediaUrl { Url = "http://unit.test/api/resources/res-1?checksum=" + checksum + "&token=media", ExpiresInSeconds = 90 }, address);
    }

    // No gateway's checksum or token holds what an address reads as its own, so no wire case of the conformance suite
    // stages one that does.
    [Fact]
    public async Task EachAddressIsOfATokenOfItsOwnAndOpensTheFileForWhoeverHasIt()
    {
        const string checksum = "9f+86/d0";
        var mints = new Queue<(string Token, long Seconds)>([("a&b=c+d", 90), ("e%f#g", 45)]);
        var asked = new List<string>();
        using var server = new Handler
        {
            Other = async (request, cancellation) =>
            {
                asked.Add(request.Method.Method + " " + request.RequestUri?.PathAndQuery + ", by " + (request.Headers.Authorization?.Parameter ?? "nobody"));
                if (request.Method == HttpMethod.Get) return new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent("the recording") };
                Assert.True(JsonElement.DeepEquals(JsonSerializer.SerializeToElement(new { resourceId = "r1", checksum }), await BodyAsync(request, cancellation)));
                var (token, seconds) = mints.Dequeue();
                return new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent(JsonSerializer.Serialize(new { token, expiresInSeconds = seconds })) };
            },
        };
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "credential", [], new TransportTiming(), httpClient: http);
        foreach (var (token, seconds) in new[] { ("a%26b%3Dc%2Bd", 90), ("e%25f%23g", 45) })
        {
            var address = await transport.GetMediaUrlAsync(ResourceId.Parse("r1"), checksum);
            var path = "/api/resources/r1?checksum=9f%2B86%2Fd0&token=" + token;
            Assert.Equal(new MediaUrl { Url = "http://unit.test" + path, ExpiresInSeconds = seconds }, address);
            Assert.Equal("the recording", await http.GetStringAsync(address.Url));
            Assert.Equal(["POST /api/tokens/media, by credential", "GET " + path + ", by nobody"], asked);
            asked.Clear();
        }
    }

    private static async Task<JsonElement> BodyAsync(HttpRequestMessage request, CancellationToken cancellation) =>
        JsonSerializer.Deserialize<JsonElement>(await (request.Content ?? throw new InvalidOperationException("No body")).ReadAsStringAsync(cancellation));

    /// <summary>The method <paramref name="method"/> of the namespace <paramref name="space"/>, as client/surface.json
    /// states it.</summary>
    private static ClientSurfaceMethodsItem SurfaceStated(string space, string method) =>
        ProtocolData.ClientSurface(ProtocolTree.Root).Namespaces.Single(row => row.Namespace == space).Methods.Single(row => row.Method == method);

    /// <summary>The instrument a case of the surface gives its method, among <paramref name="args"/>, where it gives
    /// one.</summary>
    private static Instrument[]? SurfaceInstrument(JsonElement args) =>
        args.TryGetProperty("instrument", out var stated) ? Required<Instrument[]>(stated) : null;

    /// <summary>The channel a method of the surface requests on.</summary>
    private static string SurfaceRequest(ClientSurfaceMethodsItem row) => row.Via switch
    {
        ClientSurfaceItemVia.Request request => request.Value.Request,
        ClientSurfaceItemVia.Emit or ClientSurfaceItemVia.Local or ClientSurfaceItemVia.Content or ClientSurfaceItemVia.Gateway or ClientSurfaceItemVia.Observes => throw new InvalidOperationException(row.Method + " is no request"),
    };

    /// <summary>The channel a method of the surface emits on.</summary>
    private static string SurfaceEmit(ClientSurfaceMethodsItem row) => row.Via switch
    {
        ClientSurfaceItemVia.Emit emit => emit.Value.Emit,
        ClientSurfaceItemVia.Request or ClientSurfaceItemVia.Local or ClientSurfaceItemVia.Content or ClientSurfaceItemVia.Gateway or ClientSurfaceItemVia.Observes => throw new InvalidOperationException(row.Method + " is no emit"),
    };

    /// <summary>The channel a method of the surface signals on locally.</summary>
    private static string SurfaceLocal(ClientSurfaceMethodsItem row) => row.Via switch
    {
        ClientSurfaceItemVia.Local local => local.Value.Local,
        ClientSurfaceItemVia.Request or ClientSurfaceItemVia.Emit or ClientSurfaceItemVia.Content or ClientSurfaceItemVia.Gateway or ClientSurfaceItemVia.Observes => throw new InvalidOperationException(row.Method + " is no local signal"),
    };

    /// <summary>The channel a method of the surface observes.</summary>
    private static string SurfaceObserves(ClientSurfaceMethodsItem row) => row.Via switch
    {
        ClientSurfaceItemVia.Observes observes => observes.Value.Observes,
        ClientSurfaceItemVia.Request or ClientSurfaceItemVia.Emit or ClientSurfaceItemVia.Local or ClientSurfaceItemVia.Content or ClientSurfaceItemVia.Gateway => throw new InvalidOperationException(row.Method + " is no observation"),
    };

    [Fact]
    public async Task AReplyCanArriveBeforeTheEmitReturns()
    {
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "secret", ["browse:resource-result", "browse:resource-failed"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        server.Answer = body => server.Stream.Push("event: bus-event\ndata: {\"channel\":\"browse:resource-result\",\"correlationId\":" + body.GetProperty("correlationId").GetRawText() + ",\"payload\":{\"response\":{\"value\":3}}}\n\n");
        var result = await transport.RequestAsync("browse:resource-requested", JsonSerializer.SerializeToElement(new { resourceId = "r1" }), new ClientTiming().BusRequestTimeoutMs);
        Assert.Equal(3, result?.GetProperty("value").GetInt32());
        var emit = await server.Emits.Reader.ReadAsync();
        Assert.Equal("secret", emit.Token);
        Assert.False(emit.Body.TryGetProperty("scope", out _));
    }

    // A failure is held to its channel's schema as a result is: one with no words, or with a code that is no text, is
    // not its channel's, and is refused naming its first fault, as is one that holds null for a code it may lack. One
    // whose code the wire does not list keeps its words.
    [Theory]
    [InlineData("{\"message\":\"still starting\",\"code\":\"peer-unavailable\"}", "bus.peer-unavailable", "still starting")]
    [InlineData("{\"message\":\"a code from a later peer\",\"code\":\"not-a-code-yet\"}", "bus.rejected", "a code from a later peer")]
    [InlineData("{\"message\":\"no class\",\"code\":null,\"details\":null}", "error", "a payload on browse:resource-failed is not that channel's: its `code` is malformed")]
    [InlineData("{\"code\":\"not-found\"}", "error", "a payload on browse:resource-failed is not that channel's: it has no `message`")]
    [InlineData("{\"message\":\"refused\",\"code\":7}", "error", "a payload on browse:resource-failed is not that channel's: its `code` is malformed")]
    public async Task AFailureIsReadByItsChannelsSchema(string failure, string code, string message)
    {
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "secret", ["browse:resource-result", "browse:resource-failed"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        server.Answer = body => server.Stream.Push("event: bus-event\ndata: {\"channel\":\"browse:resource-failed\",\"correlationId\":" + body.GetProperty("correlationId").GetRawText() + ",\"payload\":" + failure + "}\n\n");
        var error = await Assert.ThrowsAnyAsync<XynologError>(() => transport.RequestAsync("browse:resource-requested", JsonSerializer.SerializeToElement(new { resourceId = "r1" }), new ClientTiming().BusRequestTimeoutMs));
        Assert.IsType(code == "error" ? typeof(TransportError) : typeof(BusRequestError), error);
        Assert.Equal(code, Coded.Of(error));
        Assert.Equal(message, error.Message);
    }

    // sdk/wire/job-cancel-outcomes, played on a request as the wire driver makes one and on the job namespace's cancel: a
    // cancellation the dispatcher did not act on resolves with `cancelled: false`, and one its store failed, answered
    // with a message and no code, is rejected (errors/codes.json busRequest).
    [Fact]
    public async Task ACancellationsOutcomesAreItsReplies()
    {
        var steps = ProtocolData.SdkSuite(ProtocolTree.Root).Single(found => found.Name == "job-cancel-outcomes").Json.GetProperty("steps").EnumerateArray().ToArray();
        var replies = new Queue<JsonElement>(steps.Where(step => step.TryGetProperty("backend", out var directive) && directive.GetString() == "emit")
            .Select(step => step.GetProperty("with")));
        var settles = steps.Where(step => step.TryGetProperty("settles", out _)).ToArray();
        var requests = steps.Where(step => step.TryGetProperty("driver", out var op) && op.GetString() == "request").Select(step => step.GetProperty("with")).ToArray();
        Assert.Equal(requests.Length, settles.Length);
        Assert.Equal(requests.Length, replies.Count);
        using var server = new Handler();
        var answering = new System.Collections.Concurrent.ConcurrentQueue<JsonElement>();
        server.Answer = body =>
        {
            if (!answering.TryDequeue(out var reply)) throw new InvalidOperationException("An emit nobody answers");
            server.Stream.Push("event: bus-event\ndata: " + JsonSerializer.Serialize(new
            {
                channel = reply.GetProperty("channel").GetString(),
                correlationId = body.GetProperty("correlationId").GetString(),
                payload = reply.GetProperty("payload"),
            }) + "\n\n");
        };
        using var http = new HttpClient(server);
        using var client = new XynologClient(new HttpTransport("http://unit.test", "token", ["job:cancel-failed", "job:cancel-ok"], new TransportTiming(), httpClient: http), new ClientTiming());
        await OpenAsync(client.Transport);
        for (var at = 0; at < requests.Length; at++)
        {
            var reply = replies.Dequeue();
            var settled = settles[at];
            answering.Enqueue(reply);
            var asked = client.Transport.RequestAsync(requests[at].GetProperty("operation").GetString() ?? throw new InvalidOperationException("No operation"),
                requests[at].GetProperty("payload"), requests[at].GetProperty("timeoutMs").GetInt32());
            answering.Enqueue(reply);
            var typed = client.Job.CancelAsync(requests[at].GetProperty("payload").GetProperty("jobId").Deserialize<JobId>());
            if (settled.TryGetProperty("returns", out var returns))
            {
                Assert.True(JsonElement.DeepEquals(returns.GetProperty("response"), await asked ?? throw new InvalidOperationException("No response")));
                Assert.Equal(returns.GetProperty("response").GetProperty("cancelled").GetBoolean(), await typed);
            }
            else
            {
                var code = settled.GetProperty("fails").GetProperty("code").GetString();
                Assert.Equal(code, Coded.Of(await Assert.ThrowsAnyAsync<XynologError>(() => asked)));
                Assert.Equal(code, Coded.Of(await Assert.ThrowsAnyAsync<XynologError>(() => typed)));
            }
        }
    }

    [Fact]
    public async Task ThePublicClockOwnsRequestDeadlines()
    {
        var clock = new TestClock();
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["browse:resource-result", "browse:resource-failed"], new TransportTiming(), httpClient: client, timeProvider: clock);
        await OpenAsync(transport);
        var waiting = transport.RequestAsync("browse:resource-requested", JsonSerializer.SerializeToElement(new { resourceId = "r1" }), 1000);
        await server.Emits.Reader.ReadAsync();
        Assert.False(waiting.IsCompleted);
        await clock.WaitForAsync(TimeSpan.FromMilliseconds(1000));
        clock.Advance(TimeSpan.FromMilliseconds(1000));
        var error = await Assert.ThrowsAsync<BusRequestError>(() => waiting);
        Assert.Equal("bus.timeout", error.Code);
    }

    [Fact]
    public async Task DisposeEndsWaitersAndObserversAndLeavesTheCallersClientUsable()
    {
        using var server = new Handler();
        using var client = new HttpClient(server);
        var transport = new HttpTransport("http://unit.test", "token", ["browse:resource-result", "browse:resource-failed"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        await using var frames = transport.Frames("browse:resource-result").GetAsyncEnumerator();
        var next = frames.MoveNextAsync().AsTask();
        var waiting = transport.RequestAsync("browse:resource-requested", JsonSerializer.SerializeToElement(new { resourceId = "r1" }), new ClientTiming().BusRequestTimeoutMs);
        await server.Emits.Reader.ReadAsync();
        transport.Dispose();
        transport.Dispose();
        Assert.Equal("bus.closed", (await Assert.ThrowsAsync<BusRequestError>(() => waiting)).Code);
        Assert.False(await next);
        using var response = await client.GetAsync("http://unit.test/still-owned");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task ListenerCancellationDoesNotStopAnotherListenerOrDeliverDuplicates()
    {
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        using var cancellation = new CancellationTokenSource();
        await using var first = transport.Frames("beckon:focus", cancellation.Token).GetAsyncEnumerator();
        await using var second = transport.Frames("beckon:focus").GetAsyncEnumerator();
        var firstRead = first.MoveNextAsync().AsTask();
        var secondRead = second.MoveNextAsync().AsTask();
        cancellation.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => firstRead);
        server.Stream.Push("event: bus-event\nid: e-1\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"text\":\"héllo 🌱\"}}\n\n");
        Assert.True(await secondRead);
        Assert.Equal("héllo 🌱", Assert.IsType<ReceivedBusFrame>(second.Current).Frame.Payload.GetProperty("text").GetString());
        var following = second.MoveNextAsync().AsTask();
        server.Stream.Push("event: bus-event\nid: e-1\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"text\":\"duplicate\"}}\n\nevent: bus-event\nid: e-2\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"text\":\"next\"}}\n\n");
        Assert.True(await following);
        Assert.Equal("next", Assert.IsType<ReceivedBusFrame>(second.Current).Frame.Payload.GetProperty("text").GetString());
    }

    [Fact]
    public async Task SeveralChannelsShareOneOrderedView()
    {
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus", "beckon:sparkle"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        await using var events = transport.Frames(new[] { "beckon:focus", "beckon:sparkle" }).GetAsyncEnumerator();
        var first = events.MoveNextAsync().AsTask();
        server.Stream.Push("event: bus-event\ndata: {\"channel\":\"beckon:sparkle\",\"payload\":{\"n\":1}}\n\nevent: bus-event\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"n\":2}}\n\n");
        Assert.True(await first);
        Assert.Equal("beckon:sparkle", events.Current.Channel);
        Assert.True(await events.MoveNextAsync());
        Assert.Equal("beckon:focus", events.Current.Channel);
    }

    [Fact]
    public async Task AbandoningOneCallerDoesNotCancelTheirSharedRenewal()
    {
        using var server = new Handler { EmitStatus = token => token == "old" ? HttpStatusCode.Unauthorized : HttpStatusCode.Accepted };
        using var client = new HttpClient(server);
        var started = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var renewed = new TaskCompletionSource<string?>(TaskCreationOptions.RunContinuationsAsynchronously);
        var calls = 0;
        CancellationToken refreshToken = default;
        using var transport = new HttpTransport("http://unit.test", "old", ["beckon:focus"], new TransportTiming(), httpClient: client,
            refresher: async (_, cancellation) =>
            {
                Interlocked.Increment(ref calls);
                refreshToken = cancellation;
                started.TrySetResult();
                return await renewed.Task.WaitAsync(cancellation);
            });
        await OpenAsync(transport);
        using var abandoned = new CancellationTokenSource();
        var first = transport.EmitAsync("beckon:focus", JsonSerializer.SerializeToElement(new { }), cancellation: abandoned.Token);
        await started.Task;
        var second = transport.EmitAsync("beckon:focus", JsonSerializer.SerializeToElement(new { }));
        abandoned.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => first);
        Assert.False(refreshToken.IsCancellationRequested);
        renewed.SetResult("new");
        Assert.Null(await second);
        Assert.Equal(1, calls);
    }

    [Fact]
    public async Task AnEmitRenewsItsCredentialOnceAndKeepsTheTokenItWasGiven()
    {
        var replies = 0;
        var refusedElsewhere = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var secondAsked = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var third = new TaskCompletionSource<string?>(TaskCreationOptions.RunContinuationsAsynchronously);
        using var server = new Handler
        {
            EmitStatus = token => token switch
            {
                "first" => HttpStatusCode.Unauthorized,
                "third" => HttpStatusCode.Accepted,
                _ => HttpStatusCode.ServiceUnavailable,
            },
            BeforeEmitReply = (_, cancellation) => Interlocked.Increment(ref replies) == 2 ? refusedElsewhere.Task.WaitAsync(cancellation) : Task.CompletedTask,
            Other = (request, _) => Task.FromResult(request.Headers.Authorization?.Parameter == "second"
                ? new HttpResponseMessage(HttpStatusCode.Unauthorized) { Content = new StringContent("{\"error\":\"refused\"}") }
                : new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent("{\"token\":\"media\",\"expiresInSeconds\":90}") }),
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "first", ["beckon:focus"],
            new TransportTiming { EmitRetry = new RetryBudget { Attempts = 2, InitialDelayMs = 1, MaxDelayMs = 1 } },
            refresher: async (refused, cancellation) =>
            {
                if (refused == "first") return "second";
                secondAsked.TrySetResult();
                return await third.Task.WaitAsync(cancellation);
            },
            httpClient: client);
        await OpenAsync(transport);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var emitted = transport.EmitAsync("beckon:focus", JsonSerializer.SerializeToElement(new { }), cancellation: deadline.Token);
        Assert.Equal("first", (await server.Emits.Reader.ReadAsync(deadline.Token)).Token);
        Assert.Equal("second", (await server.Emits.Reader.ReadAsync(deadline.Token)).Token);

        // The gateway holds the emit's answer until a request has had the emit's renewed token refused and is renewing it.
        var media = transport.GetMediaUrlAsync(ResourceId.Parse("r1"), "9f86", deadline.Token);
        await secondAsked.Task.WaitAsync(deadline.Token);
        refusedElsewhere.SetResult();
        third.SetResult("third");
        await media;

        var error = await Assert.ThrowsAsync<TransportError>(() => emitted);
        Assert.Equal(503, error.Status);
        Assert.Equal("second", (await server.Emits.Reader.ReadAsync(deadline.Token)).Token);
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    public static IEnumerable<object[]> Refusals()
    {
        foreach (var row in ProtocolData.ErrorsCodes(ProtocolTree.Root).Transport.Codes)
        {
            (HttpStatus? exact, string code) = row switch
            {
                ErrorsCodesTransportCodesItem.Status stated => (stated.Value.Status, stated.Value.Code),
                ErrorsCodesTransportCodesItem.StatusFrom stated => (stated.Value.StatusFrom, stated.Value.Code),
                ErrorsCodesTransportCodesItem.NoStatus stated => (null, stated.Value.Code),
            };
            if (exact is not null) yield return [checked((int)exact.Value), code];
        }
    }

    [Theory]
    [MemberData(nameof(Refusals))]
    public async Task EveryHttpRefusalKeepsItsCodeAndStatus(int status, string code)
    {
        using var server = new Handler { Other = (_, _) => Task.FromResult(new HttpResponseMessage((HttpStatusCode)status) { Content = new StringContent("{\"error\":\"refused\"}") }) };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        await using var errors = transport.Errors().GetAsyncEnumerator();
        var next = errors.MoveNextAsync().AsTask();
        var error = await Assert.ThrowsAsync<TransportError>(() => transport.GetMediaUrlAsync(ResourceId.Parse("r1"), "9f86"));
        Assert.Equal(code, error.Code);
        Assert.Equal(status, error.Status);
        Assert.True(await next);
        Assert.Same(error, errors.Current);
    }

    [Theory]
    [InlineData(408, true)]
    [InlineData(501, false)]
    public async Task GatewayRequestsApplyTheSharedStatusAndRetryAfterRules(int status, bool retries)
    {
        var clock = new TestClock();
        var calls = 0;
        using var server = new Handler();
        server.Other = (_, _) =>
        {
            if (++calls > 1)
                return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
                {
                    Content = new StringContent("""{"did":"did:web:example.org:users:ada","domain":"example.org","email":null,"name":null,"image":null}"""),
                });

            var response = new HttpResponseMessage((HttpStatusCode)status) { Content = new StringContent("{}") };
            response.Headers.TryAddWithoutValidation("Retry-After", "2");
            return Task.FromResult(response);
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        var request = transport.GetCurrentUserAsync();
        if (retries)
        {
            var delay = TimeSpan.FromSeconds(2);
            await clock.WaitForAsync(delay);
            Assert.Equal(1, calls);
            clock.Advance(delay);
            var user = await request.WaitAsync(TimeSpan.FromSeconds(10));
            Assert.Equal("did:web:example.org:users:ada", user.Did.ToString());
            Assert.Equal(2, calls);
        }
        else
        {
            var error = await Assert.ThrowsAsync<TransportError>(() => request.WaitAsync(TimeSpan.FromSeconds(10)));
            Assert.Equal(status, error.Status);
            Assert.Equal(1, calls);
        }
    }

    [Fact]
    public async Task ARetryAfterLongerThanTheRequestDeadlineIsWaitedOut()
    {
        var clock = new TestClock();
        var calls = 0;
        using var server = new Handler();
        server.Other = (_, _) =>
        {
            if (++calls > 1)
                return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
                {
                    Content = new StringContent("""{"did":"did:web:example.org:users:ada","domain":"example.org","email":null,"name":null,"image":null}"""),
                });

            var response = new HttpResponseMessage(HttpStatusCode.ServiceUnavailable) { Content = new StringContent("{}") };
            response.Headers.TryAddWithoutValidation("Retry-After", "2");
            return Task.FromResult(response);
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming { HttpRequestTimeoutMs = 1000 }, httpClient: client, timeProvider: clock);
        var request = transport.GetCurrentUserAsync();
        await clock.WaitForAsync(TimeSpan.FromSeconds(2));
        clock.Advance(TimeSpan.FromSeconds(1));
        clock.Advance(TimeSpan.FromSeconds(1));
        var user = await request.WaitAsync(TimeSpan.FromSeconds(10));
        Assert.Equal("did:web:example.org:users:ada", user.Did.ToString());
        Assert.Equal(2, calls);
    }

    [Fact]
    public async Task ATransportClosedDuringARetryPauseFailsTheRequestAsClosed()
    {
        var clock = new TestClock();
        var calls = 0;
        using var server = new Handler();
        server.Other = (_, _) =>
        {
            calls++;
            var response = new HttpResponseMessage(HttpStatusCode.ServiceUnavailable) { Content = new StringContent("{}") };
            response.Headers.TryAddWithoutValidation("Retry-After", "2");
            return Task.FromResult(response);
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        var request = transport.GetCurrentUserAsync();
        await clock.WaitForAsync(TimeSpan.FromSeconds(2));
        transport.Dispose();
        var error = await Assert.ThrowsAsync<TransportError>(() => request.WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal(TransportErrorCode.Error, error.Code);
        Assert.Equal(1, calls);
    }

    [Fact]
    public async Task ContentUsesTheGivenClientAndKeepsBinaryBytesAndUploadFields()
    {
        var payload = new byte[] { 0, 1, 127, 128, 255 };
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            if (request.Method == HttpMethod.Post)
            {
                var sent = await ReadUploadAsync(request, cancellation);
                Assert.False(string.IsNullOrEmpty(sent.Key));
                Assert.Equal(payload, sent.File);
                Assert.Equal("A name", sent.Fields["name"]);
                Assert.Equal("[\"Person\"]", sent.Fields["entityTypes"]);
                return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
            }
            Assert.False(request.Headers.Contains("Idempotency-Key"));
            var content = new ByteArrayContent(payload);
            content.Headers.ContentType = new System.Net.Http.Headers.MediaTypeHeaderValue("image/png");
            return new HttpResponseMessage(HttpStatusCode.OK) { Content = content };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        using var content = new HttpContentTransport(transport);
        var uploaded = await content.PutBinaryAsync(new PutBinaryRequest { Name = "A name", Format = "image/png", StorageUri = "file:///upload", File = ByteSources.ByteSourceOf(payload), EntityTypes = ["Person"] });
        Assert.Equal("r-uploaded", uploaded.Value);
        var buffered = await content.GetBinaryAsync(uploaded);
        Assert.Equal("image/png", buffered.ContentType);
        Assert.Equal(payload, buffered.Data.Value);
        var streamed = await content.GetBinaryStreamAsync(uploaded);
        using var stream = streamed.Stream;
        using var destination = new MemoryStream();
        await stream.CopyToAsync(destination);
        Assert.Equal("image/png", streamed.ContentType);
        Assert.Equal(payload, destination.ToArray());
        content.Dispose();
        content.Dispose();
        Assert.False(stream.CanRead);
        Assert.Equal(ConnectionState.Open, transport.State);
    }

    [Fact]
    public async Task AnUploadAnsweredUnavailableIsSentOnceMoreWithItsKeyBytesAndFields()
    {
        var clock = new TestClock();
        var upload = SampleUpload();
        var attempts = new List<(string Key, byte[] File, Dictionary<string, string> Fields)>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            attempts.Add(await ReadUploadAsync(request, cancellation));
            return attempts.Count == 1
                ? new HttpResponseMessage(HttpStatusCode.ServiceUnavailable) { Content = new StringContent("{}") }
                : new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        using var content = new HttpContentTransport(transport);
        var uploading = content.PutBinaryAsync(upload);
        await clock.WaitForAsync(RequestRetryPause);
        Assert.Single(attempts);
        clock.Advance(RequestRetryPause);
        Assert.Equal("r-uploaded", (await uploading.WaitAsync(TimeSpan.FromSeconds(10))).Value);
        Assert.Equal(2, attempts.Count);
        Assert.Equal(attempts[0].Key, attempts[1].Key);
        Assert.All(attempts, attempt => Assert.Equal(SampleBytes, attempt.File));
        Assert.Equal(attempts[0].Fields, attempts[1].Fields);
    }

    [Fact]
    public async Task AnUploadThatGotNoAnswerIsSentOnceMoreWithItsKey()
    {
        var clock = new TestClock();
        var keys = new List<string>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            keys.Add((await ReadUploadAsync(request, cancellation)).Key);
            if (keys.Count == 1) throw new HttpRequestException("The connection closed before any response.");
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        using var content = new HttpContentTransport(transport);
        var uploading = content.PutBinaryAsync(SampleUpload());
        await clock.WaitForAsync(RequestRetryPause);
        Assert.Single(keys);
        clock.Advance(RequestRetryPause);
        Assert.Equal("r-uploaded", (await uploading.WaitAsync(TimeSpan.FromSeconds(10))).Value);
        Assert.Equal(2, keys.Count);
        Assert.Equal(keys[0], keys[1]);
    }

    [Theory]
    [InlineData(400)]
    [InlineData(422)]
    public async Task AnUploadRefusedAsItStandsIsNotSentAgain(int status)
    {
        var calls = 0;
        using var server = new Handler();
        server.Other = (_, _) =>
        {
            calls++;
            return Task.FromResult(new HttpResponseMessage((HttpStatusCode)status) { Content = new StringContent("{\"error\":\"refused\"}") });
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        var error = await Assert.ThrowsAsync<TransportError>(() => content.PutBinaryAsync(SampleUpload()).WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal(status, error.Status);
        Assert.Equal(1, calls);
    }

    [Fact]
    public async Task ACancelledUploadIsNotSentAgain()
    {
        var clock = new TestClock();
        var calls = 0;
        using var server = new Handler();
        server.Other = (_, _) =>
        {
            calls++;
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.ServiceUnavailable) { Content = new StringContent("{}") });
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        using var content = new HttpContentTransport(transport);
        using var cancellation = new CancellationTokenSource();
        var uploading = content.PutBinaryAsync(SampleUpload(), cancellation: cancellation.Token);
        await clock.WaitForAsync(RequestRetryPause);
        cancellation.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => uploading.WaitAsync(TimeSpan.FromSeconds(10)));
        clock.Advance(RequestRetryPause);
        Assert.Equal(1, calls);
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task AnUploadIsSentWholeOnceWithTheLengthItsSourceStates(bool sized)
    {
        var bytes = Encoding.UTF8.GetBytes("no length stated, every byte sent");
        var source = new CountedSource(bytes, sized);
        var sent = new List<(long? Length, byte[] File)>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            var length = request.Content?.Headers.ContentLength;
            sent.Add((length, (await ReadUploadAsync(request, cancellation)).File));
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        var uploaded = await content.PutBinaryAsync(Upload(source.Source), progress).WaitAsync(TimeSpan.FromSeconds(10));
        Assert.Equal("r-uploaded", uploaded.Value);
        var (length, file) = Assert.Single(sent);
        Assert.Equal(bytes, file);
        Assert.Equal(sized, length is not null);
        Assert.Equal(sized ? bytes.Length : null, Assert.IsType<UploadProgress.Started>(progress.Values[0]).Value.TotalBytes);
        var going = progress.Values.OfType<UploadProgress.Progress>().Select(update => update.Value).ToArray();
        Assert.All(going, update => Assert.Equal(sized ? bytes.Length : null, update.TotalBytes));
        Assert.Equal(bytes.Length, going[^1].BytesUploaded);
        Assert.IsType<UploadProgress.Finished>(progress.Values[^1]);
        Assert.Equal((1, 1), (source.Opened, source.Released));
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task AnUploadThatGotNoAnswerOpensItsSourceAgainAndSendsItWhole(bool sized)
    {
        var clock = new TestClock();
        var bytes = Encoding.UTF8.GetBytes("opened again, sent whole, recorded once");
        var source = new CountedSource(bytes, sized);
        var attempts = new List<(string Key, byte[] File, Dictionary<string, string> Fields)>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            attempts.Add(await ReadUploadAsync(request, cancellation));
            if (attempts.Count == 1) throw new HttpRequestException("The connection closed before any response.");
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        var uploading = content.PutBinaryAsync(Upload(source.Source), progress);
        await clock.WaitForAsync(RequestRetryPause);
        Assert.Single(attempts);
        clock.Advance(RequestRetryPause);
        Assert.Equal("r-uploaded", (await uploading.WaitAsync(TimeSpan.FromSeconds(10))).Value);
        Assert.Equal(2, attempts.Count);
        Assert.Equal(attempts[0].Key, attempts[1].Key);
        Assert.All(attempts, attempt => Assert.Equal(bytes, attempt.File));
        Assert.Equal(attempts[0].Fields, attempts[1].Fields);
        Assert.Equal((2, 2), (source.Opened, source.Released));
        AssertNeverLess(progress);
    }

    [Fact]
    public async Task AnUploadWhoseCredentialIsRefusedOpensItsSourceAgainForTheRenewedOne()
    {
        var bytes = Encoding.UTF8.GetBytes("sent again with a renewed credential");
        var source = new CountedSource(bytes, sized: false);
        var sent = new List<(string? Bearer, byte[] File)>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            var bearer = request.Headers.Authorization?.Parameter;
            sent.Add((bearer, (await ReadUploadAsync(request, cancellation)).File));
            return bearer == "old"
                ? new HttpResponseMessage(HttpStatusCode.Unauthorized) { Content = new StringContent("{}") }
                : new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "old", [], new TransportTiming(),
            refresher: (_, _) => Task.FromResult<string?>("renewed"), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        Assert.Equal("r-uploaded", (await content.PutBinaryAsync(Upload(source.Source), progress).WaitAsync(TimeSpan.FromSeconds(10))).Value);
        Assert.Equal(["old", "renewed"], sent.Select(sending => sending.Bearer));
        Assert.All(sent, sending => Assert.Equal(bytes, sending.File));
        Assert.Equal((2, 2), (source.Opened, source.Released));
        AssertNeverLess(progress);
    }

    [Fact]
    public async Task AnUploadRefusedReleasesTheSourceItOpened()
    {
        var source = new CountedSource(SampleBytes, sized: true);
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            await ReadUploadAsync(request, cancellation);
            return new HttpResponseMessage(HttpStatusCode.UnprocessableEntity) { Content = new StringContent("{\"error\":\"refused\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        await Assert.ThrowsAsync<TransportError>(() => content.PutBinaryAsync(Upload(source.Source)).WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal((1, 1), (source.Opened, source.Released));
    }

    [Fact]
    public async Task AnUploadCancelledAsItIsSentReleasesTheSourceItOpened()
    {
        var source = new CountedSource(SampleBytes, sized: false, stall: true);
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            await ReadUploadAsync(request, cancellation);
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        using var cancellation = new CancellationTokenSource();
        var uploading = content.PutBinaryAsync(Upload(source.Source), cancellation: cancellation.Token);
        await source.Stalled.WaitAsync(TimeSpan.FromSeconds(10));
        cancellation.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => uploading.WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal((1, 1), (source.Opened, source.Released));
    }

    [Fact]
    public async Task AnUploadCancelledWhileItsConnectionIsStalledReleasesItsOpening()
    {
        var source = new CountedSource(StalledFile, sized: true);
        using var gateway = new StallingGateway();
        using var transport = new HttpTransport(gateway.Url, null, [], new TransportTiming(), timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        using var cancellation = new CancellationTokenSource();
        var uploading = content.PutBinaryAsync(Upload(source.Source), cancellation: cancellation.Token);
        await gateway.Stalled.WaitAsync(TimeSpan.FromSeconds(10));
        // Stalled, the sending is unanswered and holds its opening.
        Assert.False(uploading.IsCompleted);
        Assert.Equal((1, 0), (source.Opened, source.Released));
        cancellation.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => uploading.WaitAsync(TimeSpan.FromSeconds(5)));
        var releasing = Stopwatch.StartNew();
        while (source.Released < source.Opened && releasing.Elapsed < TimeSpan.FromSeconds(5)) await Task.Delay(10);
        Assert.Equal((1, 1), (source.Opened, source.Released));
        Assert.True(gateway.Holding);
    }

    [Theory]
    [InlineData("open")]
    [InlineData("read")]
    [InlineData("more")]
    [InlineData("fewer")]
    public async Task ASourceThatFailsEndsTheUploadAsAnErrorAndIsNotSentAgain(string failure)
    {
        var refusal = new IOException("No such file.");
        var source = failure switch
        {
            "read" => new CountedSource(SampleBytes, sized: true, failing: true),
            "more" => new CountedSource(SampleBytes, sized: true, states: SampleBytes.Length - 1),
            "fewer" => new CountedSource(SampleBytes, sized: true, states: SampleBytes.Length + 1),
            _ => null,
        };
        var file = source?.Source ?? new ByteSource.Produced(() => throw refusal, SampleBytes.Length);
        var calls = 0;
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            calls++;
            await ReadUploadAsync(request, cancellation);
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        var clock = new TestClock();
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        await using var errors = transport.Errors().GetAsyncEnumerator();
        using var content = new HttpContentTransport(transport);
        var uploading = content.PutBinaryAsync(Upload(file));
        var error = await Assert.ThrowsAsync<TransportError>(() => uploading.WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal(TransportErrorCode.Error, error.Code);
        Assert.Contains("the upload's source", error.Message);
        switch (failure)
        {
            case "open": Assert.Same(refusal, error.InnerException); break;
            case "read": Assert.Equal("The disk went away.", Assert.IsType<IOException>(error.InnerException).Message); break;
            default: Assert.Null(error.InnerException); break;
        }
        // A source is opened before its sending is made: one that cannot be opened is not sent.
        Assert.Equal(failure == "open" ? 0 : 1, calls);
        if (source is not null) Assert.Equal((1, 1), (source.Opened, source.Released));
        Assert.True(await errors.MoveNextAsync().AsTask().WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Same(error, errors.Current);
    }

    [Fact]
    public async Task AReleaseFailingAfterTheGatewayAcceptedTheUploadIsReportedAndTheUploadResolves()
    {
        var source = new CountedSource(SampleBytes, sized: true, unreleasable: true);
        var calls = 0;
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            calls++;
            await ReadUploadAsync(request, cancellation);
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        await using var errors = transport.Errors().GetAsyncEnumerator();
        using var content = new HttpContentTransport(transport);
        Assert.Equal("r-uploaded", (await content.PutBinaryAsync(Upload(source.Source)).WaitAsync(TimeSpan.FromSeconds(10))).Value);
        Assert.Equal(1, calls);
        Assert.Equal((1, 1), (source.Opened, source.Released));
        Assert.True(await errors.MoveNextAsync().AsTask().WaitAsync(TimeSpan.FromSeconds(10)));
        var reported = errors.Current;
        Assert.Equal(TransportErrorCode.Error, reported.Code);
        Assert.Contains("could not be released", reported.Message);
        Assert.Equal("The handle would not close.", Assert.IsType<IOException>(reported.InnerException).Message);
    }

    [Fact]
    public async Task ARefusedUploadWhoseReleaseFailsEndsWithTheRefusal()
    {
        var source = new CountedSource(SampleBytes, sized: true, unreleasable: true);
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            await ReadUploadAsync(request, cancellation);
            return new HttpResponseMessage(HttpStatusCode.UnprocessableEntity) { Content = new StringContent("{\"error\":\"refused\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        await using var errors = transport.Errors().GetAsyncEnumerator();
        using var content = new HttpContentTransport(transport);
        var error = await Assert.ThrowsAsync<TransportError>(() => content.PutBinaryAsync(Upload(source.Source)).WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal(422, error.Status);
        Assert.True(await errors.MoveNextAsync().AsTask().WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.IsType<IOException>(errors.Current.InnerException);
        Assert.True(await errors.MoveNextAsync().AsTask().WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Same(error, errors.Current);
    }

    [Fact]
    public async Task AnUploadTheNetworkFailsTwiceIsUnavailableAndReleasesEachOpening()
    {
        var clock = new TestClock();
        var source = new CountedSource(SampleBytes, sized: true);
        var calls = 0;
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            calls++;
            await ReadUploadAsync(request, cancellation);
            throw new HttpRequestException("The connection closed before any response.");
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        using var content = new HttpContentTransport(transport);
        var uploading = content.PutBinaryAsync(Upload(source.Source));
        await clock.WaitForAsync(RequestRetryPause);
        clock.Advance(RequestRetryPause);
        var error = await Assert.ThrowsAsync<TransportError>(() => uploading.WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal(TransportErrorCode.Unavailable, error.Code);
        Assert.Equal(2, calls);
        Assert.Equal((2, 2), (source.Opened, source.Released));
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task AnEmptySourceReportsThatNoneOfItHasGone(bool sized)
    {
        var source = new CountedSource([], sized);
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            Assert.Empty((await ReadUploadAsync(request, cancellation)).File);
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        var uploaded = await content.PutBinaryAsync(Upload(source.Source), progress).WaitAsync(TimeSpan.FromSeconds(10));
        UploadProgress[] reported =
        [
            new UploadProgress.Started(new UploadProgressStarted { TotalBytes = sized ? 0 : null }),
            new UploadProgress.Progress(new UploadProgressProgress { BytesUploaded = 0, TotalBytes = sized ? 0 : null }),
            new UploadProgress.Finished(new UploadProgressFinished { ResourceId = uploaded }),
        ];
        Assert.Equal(reported, progress.Values);
        Assert.Equal((1, 1), (source.Opened, source.Released));
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task AHeldFileIsSentWithItsSizeAndReadAgainFromItsFirstByteWhenSentAgain(bool linked)
    {
        using var held = new TemporaryFile(LargerThanABuffer);
        var link = new FileInfo(held.File.FullName + ".link");
        if (linked) link.CreateAsSymbolicLink(held.File.FullName);
        var file = linked ? link : held.File;
        try
        {
            await SendHeldAgainAsync(file, held.File);
        }
        finally
        {
            if (linked) link.Delete();
        }
    }

    private static async Task SendHeldAgainAsync(FileInfo file, FileInfo target)
    {
        var clock = new TestClock();
        var attempts = new List<(long? Length, byte[] File)>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            attempts.Add((request.Content?.Headers.ContentLength, (await ReadUploadAsync(request, cancellation)).File));
            if (attempts.Count == 1) throw new HttpRequestException("The connection closed before any response.");
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        var uploading = content.PutBinaryAsync(Upload(new ByteSource.Held(file)), progress);
        await clock.WaitForAsync(RequestRetryPause);
        clock.Advance(RequestRetryPause);
        Assert.Equal("r-uploaded", (await uploading.WaitAsync(TimeSpan.FromSeconds(10))).Value);
        Assert.Equal(2, attempts.Count);
        Assert.All(attempts, attempt => Assert.Equal(LargerThanABuffer, attempt.File));
        Assert.All(attempts, attempt => Assert.NotNull(attempt.Length));
        Assert.Equal(LargerThanABuffer.Length, Assert.IsType<UploadProgress.Started>(progress.Values[0]).Value.TotalBytes);
        var going = progress.Values.OfType<UploadProgress.Progress>().Select(update => update.Value).ToArray();
        Assert.All(going, update => Assert.Equal(LargerThanABuffer.Length, update.TotalBytes));
        Assert.Equal(LargerThanABuffer.Length, going[^1].BytesUploaded);
        AssertNeverLess(progress);
        Assert.False(HeldOpen(target));
    }

    [Theory]
    [InlineData("missing")]
    [InlineData("directory")]
    [InlineData("character device")]
    public async Task AHeldFileThatCannotBeOpenedEndsTheUploadAsAnErrorAndIsNotSentAgain(string what)
    {
        var path = what == "character device" ? "/dev/null" : Path.Combine(Path.GetTempPath(), "xynolog-held-" + Guid.NewGuid().ToString("N"));
        if (what == "directory") Directory.CreateDirectory(path);
        try
        {
            var calls = 0;
            using var server = new Handler();
            server.Other = async (request, cancellation) =>
            {
                calls++;
                await ReadUploadAsync(request, cancellation);
                return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
            };
            using var client = new HttpClient(server);
            using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
            await using var errors = transport.Errors().GetAsyncEnumerator();
            using var content = new HttpContentTransport(transport);
            var progress = new Reported();
            var error = await Assert.ThrowsAsync<TransportError>(() => content.PutBinaryAsync(Upload(new ByteSource.Held(new FileInfo(path))), progress).WaitAsync(TimeSpan.FromSeconds(10)));
            Assert.Equal(TransportErrorCode.Error, error.Code);
            Assert.Contains("the upload's source could not be opened", error.Message);
            if (what == "missing") Assert.IsType<FileNotFoundException>(error.InnerException);
            else if (what == "directory") Assert.IsType<UnauthorizedAccessException>(error.InnerException);
            else Assert.Null(error.InnerException);
            Assert.Equal(0, calls);
            Assert.Null(Assert.IsType<UploadProgress.Started>(Assert.Single(progress.Values)).Value.TotalBytes);
            Assert.True(await errors.MoveNextAsync().AsTask().WaitAsync(TimeSpan.FromSeconds(10)));
            Assert.Same(error, errors.Current);
        }
        finally
        {
            if (what == "directory") Directory.Delete(path);
        }
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task AHeldFileWhoseSizeChangesAsItIsSentFailsAsAnotherLengthThanItStates(bool grows)
    {
        using var held = new TemporaryFile(LargerThanABuffer);
        var calls = 0;
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            calls++;
            await ReadUploadAsync(request, cancellation);
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        var changed = false;
        var progress = new Acting(update =>
        {
            if (update is not UploadProgress.Progress || changed) return;
            changed = true;
            using var writer = new FileStream(held.File.FullName, FileMode.Open, FileAccess.Write, FileShare.ReadWrite);
            writer.SetLength(grows ? LargerThanABuffer.Length + 1 : 1);
        });
        var error = await Assert.ThrowsAsync<TransportError>(() => content.PutBinaryAsync(Upload(new ByteSource.Held(held.File)), progress).WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.True(changed);
        Assert.Equal(TransportErrorCode.Error, error.Code);
        Assert.Contains($"the {LargerThanABuffer.Length} bytes it states", error.Message);
        Assert.Null(error.InnerException);
        Assert.Equal(1, calls);
        Assert.False(HeldOpen(held.File));
    }

    /// <summary>One upload has one length, the size its held file had when it began: a file that grew after a sending
    /// went unanswered fails the upload before it is sent again, and every report states the first size.</summary>
    [Fact]
    public async Task AHeldFileThatGrowsBeforeItIsSentAgainFailsTheUploadAndIsNotSentAgain()
    {
        using var held = new TemporaryFile(SampleBytes);
        var clock = new TestClock();
        var calls = 0;
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            calls++;
            await ReadUploadAsync(request, cancellation);
            using (var writer = new FileStream(held.File.FullName, FileMode.Append, FileAccess.Write, FileShare.ReadWrite)) writer.Write(SampleBytes);
            throw new HttpRequestException("The connection closed before any response.");
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        await using var errors = transport.Errors().GetAsyncEnumerator();
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        var uploading = content.PutBinaryAsync(Upload(new ByteSource.Held(held.File)), progress);
        await clock.WaitForAsync(RequestRetryPause);
        clock.Advance(RequestRetryPause);
        var error = await Assert.ThrowsAsync<TransportError>(() => uploading.WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal(TransportErrorCode.Error, error.Code);
        Assert.Contains($"the upload's source is {2 * SampleBytes.Length} bytes, not the {SampleBytes.Length} it states", error.Message);
        Assert.Null(error.InnerException);
        Assert.Equal(1, calls);
        Assert.True(await errors.MoveNextAsync().AsTask().WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Same(error, errors.Current);
        Assert.Equal(SampleBytes.Length, Assert.IsType<UploadProgress.Started>(progress.Values[0]).Value.TotalBytes);
        Assert.All(progress.Values.OfType<UploadProgress.Progress>(), update => Assert.Equal(SampleBytes.Length, update.Value.TotalBytes));
        Assert.False(HeldOpen(held.File));
    }

    [Theory]
    [InlineData("accepted")]
    [InlineData("refused")]
    [InlineData("cancelled")]
    public async Task WhatTheSdkOpenedOfAHeldFileIsClosedHoweverTheUploadEnds(string ending)
    {
        using var held = new TemporaryFile(LargerThanABuffer);
        var stalled = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            if (ending == "cancelled")
            {
                await (request.Content ?? throw new InvalidOperationException("No upload")).CopyToAsync(new Stalling(stalled), cancellation);
                throw new InvalidOperationException("The body was sent whole");
            }
            await ReadUploadAsync(request, cancellation);
            return ending == "accepted"
                ? new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") }
                : new HttpResponseMessage(HttpStatusCode.UnprocessableEntity) { Content = new StringContent("{\"error\":\"refused\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        using var cancellation = new CancellationTokenSource();
        var uploading = content.PutBinaryAsync(Upload(new ByteSource.Held(held.File)), cancellation: cancellation.Token);
        switch (ending)
        {
            case "accepted":
                Assert.Equal("r-uploaded", (await uploading.WaitAsync(TimeSpan.FromSeconds(10))).Value);
                break;
            case "refused":
                Assert.Equal(422, (await Assert.ThrowsAsync<TransportError>(() => uploading.WaitAsync(TimeSpan.FromSeconds(10)))).Status);
                break;
            default:
                await stalled.Task.WaitAsync(TimeSpan.FromSeconds(10));
                Assert.True(HeldOpen(held.File));
                cancellation.Cancel();
                await Assert.ThrowsAnyAsync<OperationCanceledException>(() => uploading.WaitAsync(TimeSpan.FromSeconds(10)));
                break;
        }
        Assert.False(HeldOpen(held.File));
    }

    /// <summary>What an upload sends of its request is written by hand, so each member of every request and of every form
    /// is held to here: one a schema gains fails this until it is stated and sent.</summary>
    [Fact]
    public async Task AFormSendsEveryMemberOfItsUploadUnderItsOwnName()
    {
        var added = new PutRepresentationRequest
        {
            File = ByteSources.ByteSourceOf(SampleBytes),
            Format = "application/vnd.apple.drawing",
            Rel = AddedRepresentationRole.Source,
            StorageUri = "file://a.drawing",
            Language = "es",
            Instrument = [new Instrument { Name = "Apple Pencil" }],
        };
        var every = new PutBinaryRequest
        {
            Name = "A name",
            File = ByteSources.ByteSourceOf(SampleBytes),
            Format = "text/plain",
            StorageUri = "file://a.txt",
            Language = "en",
            Representations = [added],
            EntityTypes = ["Person"],
            SourceAnnotationId = AnnotationId.Parse("a1"),
            SourceResourceId = ResourceId.Parse("r1"),
            GenerationPrompt = "Write it.",
            OriginatedFrom = new ResourceOrigin { Address = "https://example.org/a.txt", Learned = OriginLearned.Read },
            Instrument =
            [
                new Instrument
                {
                    Name = "gemma3:27b",
                    Provider = "ollama",
                    Settings = new Dictionary<string, InstrumentSettingsValue> { ["temperature"] = new InstrumentSettingsValue.Number(0.2) },
                },
                new Instrument { Name = "notes-app", Version = "3.1" },
            ],
            JobId = JobId.Parse("j1"),
            IsDraft = true,
            CloneToken = "t1",
            ArchiveOriginal = false,
        };
        // A text within the JSON has its quotes escaped as .NET writes them.
        const string described = """{"format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://a.drawing","language":"es","instrument":"[{\u0022name\u0022:\u0022Apple Pencil\u0022}]"}""";

        var form = MembersOf(typeof(ResourceUploadField));
        // The further files are the one member a form sends as two: their bytes, and what is stated of them.
        Assert.Equal(form.Order(), StatedOf(every).SelectMany(member => member == "representations"
            ? new[] { ResourceUploadField.Representation, ResourceUploadField.RepresentationFields } : [member]).Order());
        var sent = await SentAsync(content => content.PutBinaryAsync(every), "{\"resourceId\":\"r-uploaded\"}");
        Assert.Equal(form.Order(), sent.Select(part => part.Name).Order());
        var texts = sent.Where(part => part.FileName is null).ToArray();
        Assert.Equal(form.Except([ResourceUploadField.File, ResourceUploadField.Representation]), texts.Select(part => part.Name));
        Assert.Equal(
            ["A name", "[" + described + "]", "text/plain", "file://a.txt", "en", "[\"Person\"]", "a1", "r1", "Write it.", "{\"address\":\"https://example.org/a.txt\",\"learned\":\"read\"}",
                """[{"name":"gemma3:27b","provider":"ollama","settings":{"temperature":0.2}},{"name":"notes-app","version":"3.1"}]""", "j1", "true", "t1", "false"],
            texts.Select(part => part.Text));

        var addedForm = MembersOf(typeof(RepresentationUploadField));
        Assert.Equal(addedForm.Order(), StatedOf(added).Order());
        var fields = NamesOf(typeof(RepresentationFields));
        Assert.Equal(addedForm.Except([RepresentationUploadField.File]).Order(), fields.Order());
        using var stated = JsonDocument.Parse(described);
        Assert.Equal(fields.Order(), stated.RootElement.EnumerateObject().Select(member => member.Name).Order());
        var sentAdded = await SentAsync(content => content.PutRepresentationAsync(ResourceId.Parse("r1"), added), "{\"representation\":{\"mediaType\":\"image/png\"}}");
        Assert.Equal(addedForm, sentAdded.Select(part => part.Name));
        Assert.Equal(["application/vnd.apple.drawing", "source", "file://a.drawing", "es", """[{"name":"Apple Pencil"}]"""],
            sentAdded.Where(part => part.FileName is null).Select(part => part.Text));

        var message = Message(ByteSources.ByteSourceOf(SampleBytes));
        var messageForm = MembersOf(typeof(MessageUploadField));
        Assert.Equal(messageForm.Order(), StatedOf(message).Order());
        var sentMessage = await SentAsync(content => content.PutMessageAsync(Talk, Turn, message), "{\"resourceId\":\"r-message\"}");
        Assert.Equal(messageForm.Order(), sentMessage.Select(part => part.Name).Order());
        Assert.Equal(["In the hills", "text/markdown", "t-1", "run_1-c", """[{"name":"gemma3:27b"}]"""],
            sentMessage.Where(part => part.FileName is null).Select(part => part.Text));

        var given = Instructions(SampleBytes);
        var givenForm = MembersOf(typeof(GivenTextUploadField));
        Assert.Equal(givenForm.Order(), StatedOf(given).Order());
        var sentGiven = await SentAsync(content => content.PutGivenTextAsync(given), "{\"resourceId\":\"r-given\"}");
        Assert.Equal(givenForm.Order(), sentGiven.Select(part => part.Name).Order());
        Assert.Equal("instructions", Assert.Single(sentGiven, part => part.FileName is null).Text);

        static string[] MembersOf(Type form) => form.GetFields(System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.NonPublic)
            .Select(field => Assert.IsType<string>(field.GetRawConstantValue())).ToArray();

        static string[] NamesOf(Type type) => type.GetProperties().Select(property => JsonNamingPolicy.CamelCase.ConvertName(property.Name)).ToArray();

        static string[] StatedOf<T>(T request)
        {
            Assert.All(typeof(T).GetProperties(), property => Assert.True(property.GetValue(request) is not null, property.Name + " is not stated"));
            return NamesOf(typeof(T));
        }
    }

    /// <summary>An empty language is none, of a file sent with its resource and of one added to it later.</summary>
    [Fact]
    public async Task AnEmptyLanguageIsNoneOfAFileBesideTheDisplay()
    {
        var words = new PutRepresentationRequest
        {
            File = ByteSources.ByteSourceOf(SampleBytes),
            Format = "text/plain",
            Rel = AddedRepresentationRole.Source,
            StorageUri = "file://words.txt",
            Language = "",
        };

        var sent = await SentAsync(content => content.PutBinaryAsync(Upload(ByteSources.ByteSourceOf(SampleBytes)) with { Representations = [words] }), "{\"resourceId\":\"r-uploaded\"}");
        Assert.Equal("[{\"format\":\"text/plain\",\"rel\":\"source\",\"storageUri\":\"file://words.txt\"}]",
            Assert.Single(sent, part => part.Name == ResourceUploadField.RepresentationFields).Text);

        var added = await SentAsync(content => content.PutRepresentationAsync(ResourceId.Parse("r1"), words), "{\"representation\":{\"mediaType\":\"text/plain\"}}");
        Assert.DoesNotContain(added, part => part.Name == RepresentationUploadField.Language);
    }

    private static PutBinaryRequest Upload(ByteSource file) =>
        new() { Name = "A name", Format = "text/plain", StorageUri = "file:///upload", File = file };

    private static void AssertNeverLess(Reported progress)
    {
        var sent = progress.Values.OfType<UploadProgress.Progress>().Select(update => update.Value.BytesUploaded).ToArray();
        Assert.Equal(sent.Order(), sent);
    }

    /// <summary>What an upload reports, as it reports it.</summary>
    private sealed class Reported : IProgress<UploadProgress>
    {
        internal List<UploadProgress> Values { get; } = [];
        public void Report(UploadProgress value) => Values.Add(value);
    }

    /// <summary>Acts on what an upload reports, as it reports it.</summary>
    private sealed class Acting(Action<UploadProgress> act) : IProgress<UploadProgress>
    {
        public void Report(UploadProgress value) => act(value);
    }

    /// <summary>More bytes than one read of an upload's source takes, so a held file of them is read more than once.</summary>
    private static readonly byte[] LargerThanABuffer = Enumerable.Range(0, 150_000).Select(i => (byte)(i % 251)).ToArray();

    /// <summary>A file of <paramref name="bytes"/>, deleted when disposed.</summary>
    private sealed class TemporaryFile : IDisposable
    {
        internal FileInfo File { get; }

        internal TemporaryFile(byte[] bytes)
        {
            File = new FileInfo(Path.Combine(Path.GetTempPath(), "xynolog-held-" + Guid.NewGuid().ToString("N")));
            System.IO.File.WriteAllBytes(File.FullName, bytes);
        }

        public void Dispose() => File.Delete();
    }

    /// <summary>Whether something still has <paramref name="file"/> open: no one can then open it alone.</summary>
    private static bool HeldOpen(FileInfo file)
    {
        try
        {
            using var alone = new FileStream(file.FullName, FileMode.Open, FileAccess.ReadWrite, FileShare.None);
            return false;
        }
        catch (IOException)
        {
            return true;
        }
    }

    /// <summary>A body's destination that takes its first few bytes, then waits, once it is given more, until its writer
    /// gives up.</summary>
    private sealed class Stalling(TaskCompletionSource stalled) : Stream
    {
        private long written;
        public override bool CanRead => false;
        public override bool CanSeek => false;
        public override bool CanWrite => true;
        public override long Length => throw new NotSupportedException();
        public override long Position { get => throw new NotSupportedException(); set => throw new NotSupportedException(); }
        public override int Read(byte[] buffer, int offset, int count) => throw new NotSupportedException();
        public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();

        public override async ValueTask WriteAsync(ReadOnlyMemory<byte> buffer, CancellationToken cancellationToken = default)
        {
            written += buffer.Length;
            if (written <= 4096) return;
            stalled.TrySetResult();
            await Task.Delay(Timeout.InfiniteTimeSpan, cancellationToken);
        }

        public override Task WriteAsync(byte[] buffer, int offset, int count, CancellationToken cancellationToken) =>
            WriteAsync(buffer.AsMemory(offset, count), cancellationToken).AsTask();

        public override void Flush() { }
        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();
        public override void SetLength(long value) => throw new NotSupportedException();
    }

    /// <summary>More bytes than a connection's socket buffers take, so a gateway that stops reading stalls the sending.</summary>
    private static readonly byte[] StalledFile = new byte[32 * 1024 * 1024];

    /// <summary>A gateway on a socket of its own that reads one request's head and the first 64 KiB of its body, then
    /// reads nothing more and never answers, holding the connection until it is disposed. Its receive buffer is held to
    /// 64 KiB, so the host's buffers cannot take the whole of a stalled upload.</summary>
    private sealed class StallingGateway : IDisposable
    {
        private const int BodyRead = 64 * 1024;
        private readonly TcpListener listener = new(IPAddress.Loopback, 0);
        private readonly TaskCompletionSource stalled = new(TaskCreationOptions.RunContinuationsAsynchronously);
        private Socket? connection;
        private int disposed;

        internal StallingGateway()
        {
            listener.Server.ReceiveBufferSize = BodyRead;
            listener.Start();
            _ = ServeAsync();
        }

        internal string Url => $"http://127.0.0.1:{((IPEndPoint)listener.LocalEndpoint).Port}";
        internal Task Stalled => stalled.Task;
        internal bool Holding => Volatile.Read(ref disposed) == 0 && Volatile.Read(ref connection) is { Connected: true };

        private async Task ServeAsync()
        {
            var accepted = await listener.AcceptSocketAsync();
            Volatile.Write(ref connection, accepted);
            var received = new List<byte>();
            var buffer = new byte[BodyRead];
            var head = -1;
            while (head < 0 || received.Count - head < BodyRead)
            {
                var wanted = head < 0 ? buffer.Length : BodyRead - (received.Count - head);
                var read = await accepted.ReceiveAsync(buffer.AsMemory(0, wanted));
                if (read == 0) throw new InvalidOperationException("The upload ended before it stalled");
                received.AddRange(buffer.AsSpan(0, read));
                if (head < 0 && IndexOf(received, "\r\n\r\n"u8) is var end and >= 0) head = end + 4;
            }
            stalled.TrySetResult();
        }

        private static int IndexOf(List<byte> received, ReadOnlySpan<byte> sought) =>
            System.Runtime.InteropServices.CollectionsMarshal.AsSpan(received).IndexOf(sought);

        public void Dispose()
        {
            if (Interlocked.Exchange(ref disposed, 1) != 0) return;
            listener.Stop();
            Volatile.Read(ref connection)?.Dispose();
        }
    }

    /// <summary>A source of <paramref name="bytes"/> that counts each opening and each release of one. Each opening reads
    /// forward only, so an opening read again is no opening afresh; one of a source that stalls waits, after its bytes,
    /// until its reader gives up.</summary>
    private sealed class CountedSource(byte[] bytes, bool sized, bool stall = false, bool failing = false, long? states = null, bool unreleasable = false)
    {
        private readonly TaskCompletionSource stalled = new(TaskCreationOptions.RunContinuationsAsynchronously);
        private int opened;
        private int released;
        internal int Opened => Volatile.Read(ref opened);
        internal int Released => Volatile.Read(ref released);
        internal Task Stalled => stalled.Task;

        internal ByteSource.Produced Source => new(() =>
        {
            Interlocked.Increment(ref opened);
            return new ForwardOnly(bytes, stall ? stalled : null, failing, unreleasable, () => Interlocked.Increment(ref released));
        }, states ?? (sized ? bytes.LongLength : null));
    }

    private sealed class ForwardOnly(byte[] bytes, TaskCompletionSource? stalled, bool failing, bool unreleasable, Action released) : Stream
    {
        private int position;
        private int closed;
        public override bool CanRead => true;
        public override bool CanSeek => false;
        public override bool CanWrite => false;
        public override long Length => throw new NotSupportedException();
        public override long Position { get => throw new NotSupportedException(); set => throw new NotSupportedException(); }
        public override int Read(byte[] buffer, int offset, int count) => Read(buffer.AsSpan(offset, count));

        public override int Read(Span<byte> buffer)
        {
            var count = Math.Min(buffer.Length, bytes.Length - position);
            bytes.AsSpan(position, count).CopyTo(buffer);
            position += count;
            return count;
        }

        public override async ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default)
        {
            if (failing) throw new IOException("The disk went away.");
            if (position == bytes.Length && stalled is not null)
            {
                stalled.TrySetResult();
                await Task.Delay(Timeout.InfiniteTimeSpan, cancellationToken);
            }
            return Read(buffer.Span);
        }

        public override void Flush() { }
        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();
        public override void SetLength(long value) => throw new NotSupportedException();
        public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();

        protected override void Dispose(bool disposing)
        {
            if (disposing && Interlocked.Exchange(ref closed, 1) == 0) released();
            base.Dispose(disposing);
            if (disposing && unreleasable) throw new IOException("The handle would not close.");
        }
    }

    private static TimeSpan RequestRetryPause => TimeSpan.FromMilliseconds(Timings.RequestRetryPauseMs);

    private static readonly byte[] SampleBytes = [0, 1, 127, 128, 255];

    private static PutBinaryRequest SampleUpload() =>
        new() { Name = "A name", Format = "image/png", StorageUri = "file:///upload", File = ByteSources.ByteSourceOf(SampleBytes), EntityTypes = ["Person"] };

    private static async Task<(string Key, byte[] File, Dictionary<string, string> Fields)> ReadUploadAsync(HttpRequestMessage request, CancellationToken cancellation)
    {
        var parts = await ReadPartsAsync(request, cancellation);
        return (Assert.Single(request.Headers.GetValues("Idempotency-Key")), parts.Single(part => part.Name == "file").Bytes,
            parts.Where(part => part.FileName is null).ToDictionary(part => part.Name, part => part.Text));
    }

    /// <summary>A part of an upload's form, as it is sent: a file where it states a file's name.</summary>
    private sealed record SentPart(string Name, string? FileName, string? MediaType, byte[] Bytes)
    {
        internal string Text => Encoding.UTF8.GetString(Bytes);
    }

    private static async Task<List<SentPart>> ReadPartsAsync(HttpRequestMessage request, CancellationToken cancellation)
    {
        var parts = new List<SentPart>();
        foreach (var part in Assert.IsType<MultipartFormDataContent>(request.Content))
        {
            var disposition = part.Headers.ContentDisposition;
            parts.Add(new(disposition?.Name?.Trim('"') ?? throw new InvalidOperationException("Unnamed part"), disposition.FileName?.Trim('"'),
                part.Headers.ContentType?.MediaType, await part.ReadAsByteArrayAsync(cancellation)));
        }
        return parts;
    }

    /// <summary>The parts of the one form <paramref name="upload"/> sends, answered with <paramref name="answer"/>.</summary>
    private static Task<List<SentPart>> SentAsync(Func<HttpContentTransport, Task> upload, string answer) => SentAsync(upload, answer, ReadPartsAsync);

    /// <summary>What <paramref name="read"/> reads of the one request <paramref name="upload"/> sends, answered with
    /// <paramref name="answer"/>.</summary>
    private static async Task<T> SentAsync<T>(Func<HttpContentTransport, Task> upload, string answer, Func<HttpRequestMessage, CancellationToken, Task<T>> read)
    {
        var sent = new List<T>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            sent.Add(await read(request, cancellation));
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent(answer) };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        await upload(content).WaitAsync(TimeSpan.FromSeconds(10));
        return Assert.Single(sent);
    }

    [Fact]
    public async Task ResourceHoldsAreRefcountedAndRemovalWaitsOnThePublicClock()
    {
        var clock = new TestClock();
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming { LazyRemoveMs = 50, LingerMs = 0 }, httpClient: client, timeProvider: clock);
        await OpenAsync(transport);
        await server.Subscriptions.Reader.ReadAsync();
        var first = transport.SubscribeToResource(ResourceId.Parse("r1"));
        var second = transport.SubscribeToResource(ResourceId.Parse("r1"));
        await clock.WaitForAsync(TimeSpan.FromMilliseconds(100));
        clock.Advance(TimeSpan.FromMilliseconds(100));
        var added = await server.Subscriptions.Reader.ReadAsync();
        Assert.Equal("r1", added.GetProperty("scoped")[0].GetProperty("scope").GetString());
        first.Dispose();
        first.Dispose();
        second.Dispose();
        await clock.WaitForAsync(TimeSpan.FromMilliseconds(50));
        clock.Advance(TimeSpan.FromMilliseconds(50));
        var removed = await server.Subscriptions.Reader.ReadAsync();
        Assert.Equal(0, removed.GetProperty("scoped").GetArrayLength());
    }

    [Fact]
    public async Task ARefusedStreamWaitsForADifferentCredential()
    {
        using var server = new Handler { SubscribeStatus = token => token == "new" ? HttpStatusCode.OK : HttpStatusCode.Unauthorized };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "old", ["beckon:focus"], new TransportTiming(), httpClient: client);
        await using var errors = transport.Errors().GetAsyncEnumerator();
        Assert.True(await errors.MoveNextAsync());
        Assert.Equal("unauthorized", errors.Current.Code);
        Assert.Equal(ConnectionState.Unauthenticated, transport.State);
        transport.SetToken("new");
        await OpenAsync(transport);
        var first = await server.Subscriptions.Reader.ReadAsync();
        var second = await server.Subscriptions.Reader.ReadAsync();
        Assert.Equal(first.GetProperty("clientId").GetString(), second.GetProperty("clientId").GetString());
    }

    [Fact]
    public async Task StreamOpenDeadlineIsNotABodyDeadline()
    {
        var clock = new TestClock();
        using var server = new Handler { HoldSubscribe = true };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming { StreamOpenTimeoutMs = 100 }, httpClient: client, timeProvider: clock);
        await clock.WaitForAsync(TimeSpan.FromMilliseconds(100));
        clock.Advance(TimeSpan.FromMilliseconds(100));
        await using var states = transport.States().GetAsyncEnumerator();
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        while (await states.MoveNextAsync().AsTask().WaitAsync(deadline.Token))
        {
            if (states.Current == ConnectionState.Reconnecting) break;
        }
        transport.Dispose();
        await using var errors = transport.Errors().GetAsyncEnumerator();
        Assert.False(await errors.MoveNextAsync());
        await using var final = transport.States().GetAsyncEnumerator();
        Assert.True(await final.MoveNextAsync());
        Assert.Equal(ConnectionState.Closed, final.Current);
        Assert.False(await final.MoveNextAsync());
    }

    [Fact]
    public async Task AStreamEndingReopensWithoutReportingAFailure()
    {
        var clock = new TestClock();
        var random = new ZeroRandom();
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming { ReconnectMs = 50 }, httpClient: client,
            timeProvider: clock, random: random);
        await OpenAsync(transport);
        await server.Subscriptions.Reader.ReadAsync();
        server.Stream.Finish();
        var backoff = Retry.EqualJitter(TimeSpan.FromMilliseconds(50), random);
        await clock.WaitForAsync(backoff);
        clock.Advance(backoff);
        await server.Subscriptions.Reader.ReadAsync();
        await OpenAsync(transport);
        transport.Dispose();
        await using var errors = transport.Errors().GetAsyncEnumerator();
        Assert.False(await errors.MoveNextAsync());
    }

    [Fact]
    public async Task FrameReadersAndHandlersEndIndependently()
    {
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        await using var errors = transport.Errors().GetAsyncEnumerator();
        var failed = errors.MoveNextAsync().AsTask();
        using var callback = transport.On("beckon:focus", _ => throw new InvalidOperationException("handler failed"));
        await using var payloads = transport.Frames("beckon:focus").GetAsyncEnumerator();
        var delivered = payloads.MoveNextAsync().AsTask();
        server.Stream.Push("event: bus-event\ndata: {\"channel\":\"beckon:focus\",\"payload\":{\"n\":1}}\n\n");
        Assert.True(await delivered);
        Assert.Equal(1, Assert.IsType<ReceivedBusFrame>(payloads.Current).Frame.Payload.GetProperty("n").GetInt32());
        Assert.True(await failed);
        Assert.IsType<InvalidOperationException>(errors.Current.InnerException);
        callback.Dispose();
        var ended = payloads.MoveNextAsync().AsTask();
        transport.Dispose();
        Assert.False(await ended);
    }

    [Fact]
    public async Task GatewayAndContentAnswersAreReadThroughTheirSchemas()
    {
        using var server = new Handler();
        server.Other = (request, _) =>
        {
            var body = request.RequestUri?.AbsolutePath switch
            {
                "/api/health" => "{\"status\":\"healthy\",\"message\":\"ready\",\"version\":\"1\",\"timestamp\":\"2026-11-02T00:00:00.000Z\"}",
                "/api/status" => "{\"status\":\"ready\",\"message\":\"ready\",\"version\":\"1\",\"features\":{\"semanticContent\":\"ready\",\"collaboration\":\"ready\"}}",
                "/api/users/me" => "{\"did\":\"did:web:example.org:users:u\",\"email\":null,\"name\":null,\"image\":null,\"domain\":\"example.org\"}",
                "/.well-known/oauth-protected-resource" => "{\"resource\":\"http://unit.test\",\"authorization_servers\":[],\"bearer_methods_supported\":[]}",
                "/resources/r1/jsonld" => "{\"resource\":{\"@context\":\"https://schema.org/\",\"@id\":\"r1\",\"name\":\"one\",\"representations\":[]},\"annotations\":[]}",
                "/resources/r1/annotations" => "{\"annotations\":[],\"total\":0}",
                "/resources/r1/anchored-text" => "{\"kind\":\"no-map\"}",
                _ => throw new InvalidOperationException("Unexpected path"),
            };
            if (request.RequestUri?.AbsolutePath == "/.well-known/oauth-protected-resource") Assert.Null(request.Headers.Authorization);
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent(body) });
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        Assert.Equal("healthy", (await transport.HealthCheckAsync()).Status);
        Assert.Equal("ready", (await transport.GetStatusAsync()).Status);
        Assert.Equal("example.org", (await transport.GetCurrentUserAsync()).Domain);
        Assert.Equal("http://unit.test", (await transport.GetProtectedResourceMetadataAsync()).Resource);
        using var content = new HttpContentTransport(transport);
        Assert.Equal("one", (await content.GetResourceGraphAsync(ResourceId.Parse("r1"))).Resource.Name);
        Assert.Equal(0, (await content.GetAnnotationsAsync(ResourceId.Parse("r1"))).Total);
        Assert.NotNull(await content.GetAnchoredTextAsync(ResourceId.Parse("r1")));
    }

    [Theory]
    [InlineData("1", true)]
    [InlineData("1.7976931348623157e308", true)]
    [InlineData("1e400", false)]
    [InlineData("-1e400", false)]
    [InlineData("1e9223372036854775808", false)]
    [InlineData("\"a\u007Fb\"", true)]
    [InlineData("\"a\\u0001b\"", true)]
    [InlineData("\"a\u0001b\"", false)]
    public async Task AReplyThatIsNoJsonIsRefusedWhereverItHoldsWhatMakesItSo(string unread, bool read)
    {
        using var server = new Handler
        {
            Other = (_, _) => Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = new StringContent("{\"status\":\"healthy\",\"message\":\"ready\",\"version\":\"1\",\"timestamp\":\"2026-11-02T00:00:00.000Z\",\"unread\":" + unread + "}"),
            }),
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client);
        if (read) Assert.Equal("healthy", (await transport.HealthCheckAsync()).Status);
        else Assert.Equal(TransportErrorCode.Error, (await Assert.ThrowsAsync<TransportError>(() => transport.HealthCheckAsync())).Code);
    }

    [Fact]
    public async Task AnAnswerIsHeldToTheTableBeforeItIsRead()
    {
        var status = "{\"status\":\"ready\",\"message\":\"ready\",\"version\":\"1\",\"features\":{\"semanticContent\":\"ready\",\"collaboration\":\"ready\"}}";
        using var server = new Handler();
        server.Other = (_, _) => Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent(status) });
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: client);
        await OpenAsync(transport);
        Assert.Null((await transport.GetStatusAsync()).AuthenticatedAs);
        status = "{\"status\":\"ready\",\"message\":\"ready\",\"features\":{\"semanticContent\":\"ready\",\"collaboration\":\"ready\"}}";
        var refused = await Assert.ThrowsAsync<TransportError>(() => transport.GetStatusAsync());
        Assert.Contains("it has no `version`", refused.Message);
    }

    [Fact]
    public async Task ARefusedRequestIsSentAgainWithTheTokenItsRenewalGave()
    {
        var status = "{\"status\":\"ready\",\"message\":\"ready\",\"version\":\"1\",\"features\":{\"semanticContent\":\"ready\",\"collaboration\":\"ready\"}}";
        var sent = Channel.CreateUnbounded<string?>();
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "old", ["beckon:focus"], new TransportTiming(),
            refresher: (_, _) => Task.FromResult<string?>("renewed"), httpClient: client);
        // The session withdraws its token once the renewal has answered and before the refused request is sent again, as
        // one whose renewed token its gateway then refuses ends.
        server.Other = (request, _) =>
        {
            var bearer = request.Headers.Authorization?.Parameter;
            sent.Writer.TryWrite(bearer);
            return Task.FromResult(bearer == "old"
                ? new HttpResponseMessage(HttpStatusCode.Unauthorized) { Content = new WithdrawnAsLetGo(() => transport.SetToken(null)) }
                : new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent(status) });
        };
        await OpenAsync(transport);
        Assert.Equal("ready", (await transport.GetStatusAsync()).Status);
        Assert.Equal("old", await sent.Reader.ReadAsync());
        Assert.Equal("renewed", await sent.Reader.ReadAsync());
        Assert.False(sent.Reader.TryPeek(out _));
    }

    /// <summary>A refusal's body that, as the transport lets it go, calls <paramref name="withdraw"/>.</summary>
    private sealed class WithdrawnAsLetGo(Action withdraw) : StringContent("{}")
    {
        protected override void Dispose(bool disposing)
        {
            if (disposing) withdraw();
            base.Dispose(disposing);
        }
    }

    internal static async Task OpenAsync(HttpTransport transport)
    {
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await foreach (var state in transport.States(deadline.Token))
        {
            if (state == ConnectionState.Open) return;
        }
        throw new InvalidOperationException("Transport ended before opening");
    }

    internal sealed class Handler : HttpMessageHandler
    {
        internal ByteStream Stream { get; private set; } = new();
        internal Channel<JsonElement> Subscriptions { get; } = Channel.CreateUnbounded<JsonElement>();
        internal Func<string?, HttpStatusCode>? SubscribeStatus { get; init; }
        internal bool HoldSubscribe { get; init; }
        private int subscriptions;
        internal Channel<(JsonElement Body, string? Token)> Emits { get; } = Channel.CreateUnbounded<(JsonElement, string?)>();
        internal Channel<string> EmitKeys { get; } = Channel.CreateUnbounded<string>();
        internal Channel<string?> EmitTraces { get; } = Channel.CreateUnbounded<string?>();
        internal Action<JsonElement>? Answer { get; set; }
        internal Func<JsonElement, CancellationToken, Task>? BeforeEmitReply { get; init; }
        internal Func<string?, HttpStatusCode>? EmitStatus { get; init; }
        internal string EmitReply { get; init; } = "{}";
        internal Func<HttpRequestMessage, CancellationToken, Task<HttpResponseMessage>>? Other { get; set; }

        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            if (request.RequestUri?.AbsolutePath == "/bus/subscribe")
            {
                if (Interlocked.Increment(ref subscriptions) > 1) Stream = new();
                using var body = JsonDocument.Parse(await (request.Content ?? throw new InvalidOperationException("No subscription")).ReadAsStringAsync(cancellationToken));
                Subscriptions.Writer.TryWrite(body.RootElement.Clone());
                if (HoldSubscribe) await Task.Delay(Timeout.InfiniteTimeSpan, cancellationToken);
                var status = SubscribeStatus?.Invoke(request.Headers.Authorization?.Parameter) ?? HttpStatusCode.OK;
                return new HttpResponseMessage(status) { Content = status == HttpStatusCode.OK ? new StreamContent(Stream) : new StringContent("{}") };
            }
            if (request.RequestUri?.AbsolutePath == "/bus/emit")
            {
                var content = await (request.Content ?? throw new InvalidOperationException("No emit body")).ReadAsStringAsync(cancellationToken);
                using var parsed = JsonDocument.Parse(content);
                var body = parsed.RootElement.Clone();
                Emits.Writer.TryWrite((body, request.Headers.Authorization?.Parameter));
                EmitKeys.Writer.TryWrite(Assert.Single(request.Headers.GetValues("Idempotency-Key")));
                EmitTraces.Writer.TryWrite(request.Headers.TryGetValues("traceparent", out var traces) ? Assert.Single(traces) : null);
                Answer?.Invoke(body);
                if (BeforeEmitReply is { } wait) await wait(body, cancellationToken);
                return new HttpResponseMessage(EmitStatus?.Invoke(request.Headers.Authorization?.Parameter) ?? HttpStatusCode.Accepted) { Content = new StringContent(EmitReply) };
            }
            return Other is not null ? await Other(request, cancellationToken) : new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent("{}") };
        }
    }



    internal sealed class ByteStream : Stream
    {
        private readonly Channel<byte[]> chunks = Channel.CreateUnbounded<byte[]>();
        private byte[] current = [];
        private int offset;
        internal void Push(string text) => chunks.Writer.TryWrite(Encoding.UTF8.GetBytes(text));
        internal void Finish() => chunks.Writer.TryComplete();
        public override bool CanRead => true;
        public override bool CanSeek => false;
        public override bool CanWrite => false;
        public override long Length => throw new NotSupportedException();
        public override long Position { get => throw new NotSupportedException(); set => throw new NotSupportedException(); }
        public override async ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default)
        {
            if (offset == current.Length)
            {
                if (!await chunks.Reader.WaitToReadAsync(cancellationToken)) return 0;
                current = await chunks.Reader.ReadAsync(cancellationToken);
                offset = 0;
            }
            var count = Math.Min(buffer.Length, current.Length - offset);
            current.AsMemory(offset, count).CopyTo(buffer);
            offset += count;
            return count;
        }
        public override int Read(byte[] buffer, int offset, int count) => throw new NotSupportedException();
        public override void Flush() => throw new NotSupportedException();
        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();
        public override void SetLength(long value) => throw new NotSupportedException();
        public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();
    }
}
