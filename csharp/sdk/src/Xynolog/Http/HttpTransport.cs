using Xynolog.Protocol;
using Xynolog.Errors;
using System.Diagnostics;
using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using System.Net.Http.Headers;
using System.Runtime.CompilerServices;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using System.Threading.Channels;
using Xynolog.Identifiers;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog.Http;

public sealed partial class HttpTransport : IDisposable
{
    private readonly object gate = new();
    private readonly HttpClient? client;
    private readonly HttpMessageInvoker? owned;
    private readonly TransportTiming timing;
    private readonly TimeProvider clock;
    private readonly Random random;
    private readonly Func<string?, CancellationToken, Task<string?>>? refresher;
    private readonly string[] channels;
    private readonly string clientId = Guid.NewGuid().ToString();
    private readonly CancellationTokenSource lifetime = new();
    private readonly Channel<Change> changed = Channel.CreateUnbounded<Change>();
    private readonly Broadcast<ConnectionState> states = new(replayLatest: true);
    private readonly Broadcast<TransportError> failures = new(keptForFirst: XynologError.KeptForFirstReader);
    private readonly List<FrameView> listeners = [];
    private readonly List<EventBus> buses = [];
    private readonly Dictionary<string, Pending> pending = [];
    private readonly Dictionary<string, int> holds = [];
    private readonly Dictionary<string, string> watermarks = [];
    private readonly Queue<string> remembered = [];
    private readonly HashSet<string> seen = [];
    private readonly SemaphoreSlim sendOrder = new(1, 1);
    // The schema each operation's failure channel is read as, by its channel. The required-shape table is read here, as
    // the transport is made and as the protocol's other tables are, so a table that cannot be read, or that does not
    // state a failure's schema, fails the transport's making and not its first failure.
    private readonly Dictionary<string, string> failureSchemas = BusOperations.Replies
        .DistinctBy(operation => operation.Failure, StringComparer.Ordinal)
        .ToDictionary(operation => operation.Failure, operation => Required.Stated(operation.FailureSchema), StringComparer.Ordinal);
    private Task<string?>? renewing;
    private string? renewingToken;
    private TaskCompletionSource attached = NewCompletion();
    private string? token;
    private string? refusedToken;
    private bool closed;
    private long receivedSequence;
    private ConnectionState state;
    private long outages;

    /// <summary>Starts opening the bus stream to the gateway at <paramref name="baseUrl"/>, subscribed to
    /// <paramref name="channels"/>, sending <paramref name="token"/> and renewing a refused one with
    /// <paramref name="refresher"/>. Every request it makes and its stream keep <paramref name="timing"/>.</summary>
    public HttpTransport(string baseUrl, string? token, IEnumerable<string> channels, TransportTiming timing,
        Func<string?, CancellationToken, Task<string?>>? refresher = null, HttpClient? httpClient = null,
        TimeProvider? timeProvider = null, Random? random = null)
    {
        BaseUrl = baseUrl.TrimEnd('/');
        this.token = token;
        this.channels = channels.Distinct(StringComparer.Ordinal).ToArray();
        ArgumentNullException.ThrowIfNull(timing);
        this.timing = timing;
        clock = timeProvider ?? TimeProvider.System;
        this.random = random ?? Random.Shared;
        this.refresher = refresher;
        client = httpClient;
        if (httpClient is null)
        {
            // HttpMessageInvoker has no global timeout: each request owns its deadline.
            owned = new HttpMessageInvoker(new SocketsHttpHandler { UseProxy = false });
        }
        Transition(ConnectionState.Connecting);
        _ = RunAsync();
    }

    internal TimeProvider Clock => clock;
    internal CancellationToken Closed => lifetime.Token;

    /// <summary>The gateway's address, without a trailing slash.</summary>
    public string BaseUrl { get; }
    /// <summary>Where the bus stream's connection stands now.</summary>
    public ConnectionState State { get { lock (gate) { return state; } } }
    /// <summary>Each state the connection enters, starting with the one it is in.</summary>
    public IAsyncEnumerable<ConnectionState> States(CancellationToken cancellation = default) => states.Observe(cancellation);
    /// <summary>The transport's failures. Of those it meets before anyone reads them, the latest
    /// errorsKeptForFirstReaderCount (protocol/specs/src/client/timing.json) are kept for the first reader.</summary>
    public IAsyncEnumerable<TransportError> Errors(CancellationToken cancellation = default) => failures.Observe(cancellation);

    /// <summary>Hands <paramref name="to"/> each failure as the transport meets it, a reader of <see cref="Errors"/> as any
    /// other is, until the relay is disposed or the transport closes.</summary>
    internal IDisposable RelayFailures(Action<TransportError> to) => failures.Relay(to);

    /// <summary>Replaces the credential the transport sends; a stream that is not open, or one whose credential is
    /// taken away, is opened again.</summary>
    public void SetToken(string? value)
    {
        lock (gate)
        {
            if (token == value || closed) return;
            token = value;
            refusedToken = null;
            if (value is null || state != ConnectionState.Open) changed.Writer.TryWrite(Change.Debounced);
        }
    }

    /// <summary>Whether the stream was opened for <paramref name="channel"/>.</summary>
    public bool IsSubscribed(string channel) => channels.Contains(channel, StringComparer.Ordinal);

    /// <summary>What the stream delivers on <paramref name="channel"/>, until cancelled or the transport
    /// closes.</summary>
    public IAsyncEnumerable<Carried> Frames(string channel, CancellationToken cancellation = default) => Frames([channel], cancellation);

    /// <summary>What the stream delivers on any of <paramref name="channelNames"/>, until cancelled or the transport
    /// closes.</summary>
    public IAsyncEnumerable<Carried> Frames(IEnumerable<string> channelNames, CancellationToken cancellation = default) =>
        ReceivedFrames(channelNames, null, cancellation);

    internal IAsyncEnumerable<Carried> ReceivedFrames(IEnumerable<string> channelNames, ResourceId? resource, CancellationToken cancellation)
    {
        var selected = channelNames.ToHashSet(StringComparer.Ordinal);
        foreach (var channel in selected)
        {
            if (!IsSubscribed(channel) && !BusChannels.Scoped.Contains(channel, StringComparer.Ordinal))
                throw BusRegistry.Unsubscribed(channel);
        }
        return ObserveFrames(selected, resource, cancellation);
    }

    internal IDisposable AttachBus(EventBus bus)
    {
        lock (gate)
            if (!closed) buses.Add(bus);
        return new Hold(() => { lock (gate) buses.Remove(bus); });
    }

    private async IAsyncEnumerable<Carried> ObserveFrames(HashSet<string> selected, ResourceId? resource, [EnumeratorCancellation] CancellationToken cancellation)
    {
        var view = new FrameView(selected);
        var events = view.Stream.Observe(cancellation).GetAsyncEnumerator();
        await using var disposing = events.ConfigureAwait(Spawning.Captures);
        Task<bool> first;
        IDisposable? hold;
        lock (gate)
        {
            if (closed) yield break;
            hold = resource is ResourceId id ? SubscribeToResource(id) : null;
            first = Spawning.AsTask(events.MoveNextAsync());
            listeners.Add(view);
        }
        using var retained = hold;
        try
        {
            if (!await first.ConfigureAwait(Spawning.Captures)) yield break;
            do { yield return events.Current; } while (await events.MoveNextAsync().ConfigureAwait(Spawning.Captures));
        }
        finally
        {
            lock (gate) { listeners.Remove(view); view.Stream.Close(); }
        }
    }

    /// <summary>Hands <paramref name="handler"/> each frame delivered on <paramref name="channel"/> until the returned
    /// handle is disposed; an exception it throws is reported on <see cref="Errors"/>.</summary>
    public IDisposable On(string channel, Action<Carried> handler)
    {
        var cancellation = new CancellationTokenSource();
        var frames = Frames(channel, cancellation.Token);
        _ = ListenAsync();
        return new Hold(() => { cancellation.Cancel(); cancellation.Dispose(); });

        async Task ListenAsync()
        {
            try
            {
                await foreach (var carried in frames.ConfigureAwait(Spawning.Captures))
                {
                    try { handler(carried); }
                    catch (Exception error) { failures.Publish(new TransportError(TransportErrorCode.Error, error.Message, inner: error)); }
                }
            }
            catch (OperationCanceledException) when (cancellation.IsCancellationRequested) { }
        }
    }

    internal void RestoreWatermarks(IReadOnlyDictionary<ResourceId, string> saved)
    {
        lock (gate)
        {
            if (closed) return;
            foreach (var (scope, id) in saved) watermarks.TryAdd(scope.Value, id);
        }
    }

    /// <summary>Adds the resource's scoped channels to the stream until the returned handle is disposed, as long as any
    /// handle on that resource is held.</summary>
    public IDisposable SubscribeToResource(ResourceId resource)
    {
        var name = resource.Value;
        lock (gate)
        {
            ObjectDisposedException.ThrowIf(closed, this);
            var retained = holds.TryGetValue(name, out var count);
            holds[name] = count + 1;
            if (!retained) changed.Writer.TryWrite(Change.Debounced);
        }
        return new Hold(() =>
        {
            lock (gate)
            {
                if (!holds.TryGetValue(name, out var count)) return;
                if (count > 1) holds[name] = count - 1;
                else { holds[name] = 0; _ = ReleaseAfterAsync(name); }
            }
        });
    }

    /// <summary>Publishes <paramref name="payload"/> on <paramref name="channel"/>, retrying within the emit's budget,
    /// and returns how many subscribers the gateway says it reached, when it says.</summary>
    public async Task<long?> EmitAsync(string channel, JsonElement payload, ResourceId? scope = null, string? correlationId = null, CancellationToken cancellation = default)
    {
        using var activity = SdkTelemetry.Start(TelemetrySpans.BusEmit, SdkTelemetry.BusTags(channel, scope), channel);
        // Written in the trace the emit is sent with.
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.EMIT, channel, scope, correlationId, payload, Activity.Current?.Context ?? default);
        SdkTelemetry.Sent(channel, scope);
        try { return await SentAsync(channel, payload, scope, correlationId, cancellation).ConfigureAwait(Spawning.Captures); }
        catch (TransportError error) { failures.Publish(error); throw; }
    }

    private async Task<long?> SentAsync(string channel, JsonElement payload, ResourceId? scope, string? correlationId, CancellationToken cancellation)
    {
        lock (gate) { if (closed) throw new TransportError(TransportErrorCode.Error, "The transport is closed"); }
        using var waiting = CancellationTokenSource.CreateLinkedTokenSource(cancellation, lifetime.Token);
        var body = new BusEmitRequest { Channel = channel, Payload = payload, Scope = scope, CorrelationId = correlationId, ClientId = clientId };
        var key = Guid.NewGuid().ToString();
        var cap = timing.EmitRetry.InitialDelayMs;
        var renewed = false;
        var sent = Token();
        if (string.IsNullOrEmpty(sent)) throw new TransportError(TransportErrorCode.Unauthorized, "No usable credential", 401);
        for (var attempt = 1; ; attempt++)
        {
            cancellation.ThrowIfCancellationRequested();
            using var request = Request(GatewayRoute.EmitOnBus.Method, GatewayRoute.EmitOnBus.Path, sent);
            request.Headers.Add(GatewayRequestHeader.IdempotencyKey, key);
            request.Content = JsonContent.Create(body);
            using var deadline = new CancellationTokenSource(TimeSpan.FromMilliseconds(Timings.EmitTimeoutMs), clock);
            using var linked = CancellationTokenSource.CreateLinkedTokenSource(cancellation, lifetime.Token, deadline.Token);
            HttpResponseMessage response;
            try { response = await SendAsync(request, linked.Token).ConfigureAwait(Spawning.Captures); }
            catch (Exception error) when (error is HttpRequestException || error is OperationCanceledException && !cancellation.IsCancellationRequested)
            {
                if (lifetime.IsCancellationRequested) throw new TransportError(TransportErrorCode.Error, "The transport is closed");
                if (attempt >= timing.EmitRetry.Attempts) throw new TransportError(TransportErrorCode.Unavailable, "Emit was not answered", inner: error);
                await Task.Delay(Retry.EqualJitter(TimeSpan.FromMilliseconds(cap), random), clock, waiting.Token).ConfigureAwait(Spawning.Captures);
                cap = Math.Min(timing.EmitRetry.MaxDelayMs, checked(cap * 2));
                continue;
            }
            using (response)
            {
                if (response.IsSuccessStatusCode)
                {
                    try { return Required.TryRead<BusEmitAccepted>(await response.Content.ReadFromJsonAsync<JsonElement>(linked.Token).ConfigureAwait(Spawning.Captures), out var accepted, out _) ? accepted.Subscribers : null; }
                    catch (JsonException) { return null; }
                }
                var failure = await RefusalAsync(response, linked.Token).ConfigureAwait(Spawning.Captures);
                if (failure.Code == TransportErrorCode.Unauthorized && !renewed)
                {
                    renewed = true;
                    if (await RenewAsync(sent, cancellation).ConfigureAwait(Spawning.Captures) is { } renewal) { sent = renewal; attempt = 0; cap = timing.EmitRetry.InitialDelayMs; continue; }
                }
                if (!ProtocolFacts.RetryEmit((int)response.StatusCode) || failure.Code == TransportErrorCode.Unauthorized || attempt >= timing.EmitRetry.Attempts) throw failure;
                var wait = Retry.EqualJitter(TimeSpan.FromMilliseconds(cap), random);
                var stated = TimeSpan.FromMilliseconds(RetryAfter(response));
                await Task.Delay(stated > wait ? stated : wait, clock, waiting.Token).ConfigureAwait(Spawning.Captures);
                cap = Math.Min(timing.EmitRetry.MaxDelayMs, checked(cap * 2));
            }
        }
    }

    /// <summary>Sends a request for <paramref name="operation"/> on the bus and returns its reply's response, if it has
    /// one; a failure reply throws. It has <paramref name="timeoutMs"/> to be answered.</summary>
    public async Task<JsonElement?> RequestAsync(string operation, JsonElement payload, int timeoutMs, CancellationToken cancellation = default)
    {
        var frame = await RequestFrameAsync(operation, payload, timeoutMs, cancellation).ConfigureAwait(Spawning.Captures);
        return frame.Frame.Payload.TryGetProperty("response", out var value) ? value.Clone() : null;
    }

    internal async Task<ReceivedBusFrame> RequestFrameAsync(string operation, JsonElement payload, int timeoutMs, CancellationToken cancellation)
    {
        var replies = BusRegistry.Operation(operation);
        foreach (var channel in BusRegistry.ReplyChannelsFor(operation))
            if (!IsSubscribed(channel)) throw BusRegistry.Unsubscribed(channel);
        using var deadline = new CancellationTokenSource(TimeSpan.FromMilliseconds(timeoutMs), clock);
        using var linked = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token, lifetime.Token, cancellation);
        var correlation = Guid.NewGuid().ToString();
        var reply = new Pending(replies.Result, replies.Failure);
        lock (gate)
        {
            if (closed) throw BusError(BusRequestErrorCode.Closed, operation);
            pending.Add(correlation, reply);
        }
        var ownsTurn = false;
        try
        {
            await Spawning.WaitAsync(sendOrder, linked.Token).ConfigureAwait(Spawning.Captures);
            ownsTurn = true;
            Task open;
            lock (gate) { open = attached.Task; }
            await Spawning.WaitAsync(open, linked.Token).ConfigureAwait(Spawning.Captures);
            await EmitAsync(operation, payload, correlationId: correlation, cancellation: linked.Token).ConfigureAwait(Spawning.Captures);
            sendOrder.Release();
            ownsTurn = false;
            var frame = await Spawning.WaitAsync(reply.Completion.Task, linked.Token).ConfigureAwait(Spawning.Captures) switch
            {
                RefusedBusFrame refused => throw new TransportError(TransportErrorCode.Error, Bus.NotThatChannels(refused.Refusal)),
                ReceivedBusFrame received => received,
            };
            if (frame.Frame.Channel == replies.Failure) throw Answered(replies.Failure, frame.Frame.Payload);
            return frame;
        }
        catch (OperationCanceledException) when (!cancellation.IsCancellationRequested)
        {
            throw BusError(lifetime.IsCancellationRequested ? BusRequestErrorCode.Closed : BusRequestErrorCode.Timeout, operation);
        }
        finally
        {
            if (ownsTurn) sendOrder.Release();
            lock (gate) { pending.Remove(correlation); }
        }
    }

    /// <summary>What a request answered on <paramref name="channel"/>, its operation's failure channel, fails with. A
    /// failure is held to its channel's schema as a result is: one with a fault is refused, naming the fault. One the
    /// schema passes is a <see cref="BusRequestError"/> in its own words, under the code its own code becomes, as the
    /// table reads it: a code it does not recognize is read as none.</summary>
    private XynologError Answered(string channel, JsonElement failure)
    {
        if (Required.FaultOf(failureSchemas[channel], failure, out var read) is { } fault)
            return new TransportError(TransportErrorCode.Error, $"a payload on {channel} is not that channel's: {fault.Said()}");
        var answered = read.Deserialize<CommandError>()
            ?? throw new InvalidOperationException($"The schema of {channel} let a failure be null.");
        return new BusRequestError(FailureCodes.Of(answered.Code), answered.Message);
    }

    private async Task RunAsync()
    {
        Connection? previous = null;
        Task? read = null;
        var cap = TimeSpan.FromMilliseconds(timing.ReconnectMs);
        try
        {
            while (!lifetime.IsCancellationRequested)
            {
                string? sent;
                BusSubscribeRequest body;
                // What changed is taken with what the stream is opened with, under the gate each change is made and
                // signalled under: a change signalled before is in this stream, and one signalled after opens another.
                lock (gate)
                {
                    while (changed.Reader.TryRead(out _)) { }
                    sent = token;
                    body = new BusSubscribeRequest
                    {
                        ClientId = clientId,
                        Global = channels,
                        PendingReplies = pending.Keys.ToArray(),
                        Scoped = holds.Keys.Select(scope => new BusSubscribeRequestScopedItem
                        {
                            Scope = ResourceId.Parse(scope),
                            Channels = BusChannels.Scoped,
                            LastEventId = watermarks.TryGetValue(scope, out var id) ? id : null,
                        }).ToArray(),
                    };
                }
                if (string.IsNullOrEmpty(sent) || IsRefused(sent))
                {
                    Transition(ConnectionState.Unauthenticated);
                    await WaitChangeAsync(TimeSpan.FromMilliseconds(timing.ReconnectMs)).ConfigureAwait(Spawning.Captures);
                    continue;
                }
                if (channels.Length == 0 && body.Scoped.Count == 0)
                {
                    await WaitChangeAsync(TimeSpan.FromMilliseconds(timing.ReconnectMs)).ConfigureAwait(Spawning.Captures);
                    continue;
                }
                using var request = Request(GatewayRoute.SubscribeToBus.Method, GatewayRoute.SubscribeToBus.Path, sent);
                request.Headers.Accept.Add(new MediaTypeWithQualityHeaderValue(GatewayMedia.SubscribeToBusAnswers));
                request.Content = JsonContent.Create(body);
                HttpResponseMessage response;
                using (var deadline = new CancellationTokenSource(TimeSpan.FromMilliseconds(timing.StreamOpenTimeoutMs), clock))
                using (var linked = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token, lifetime.Token))
                {
                    try { response = await SendAsync(request, linked.Token).ConfigureAwait(Spawning.Captures); }
                    catch (Exception error) when (error is HttpRequestException || error is OperationCanceledException && !lifetime.IsCancellationRequested)
                    {
                        Transition(ConnectionState.Reconnecting);
                        await WaitChangeAsync(Backoff(ref cap)).ConfigureAwait(Spawning.Captures);
                        continue;
                    }
                }
                if (!response.IsSuccessStatusCode)
                {
                    using (response)
                    {
                        var error = await RefusalAsync(response, lifetime.Token).ConfigureAwait(Spawning.Captures);
                        failures.Publish(error);
                        if (error.Code == TransportErrorCode.Unauthorized)
                        {
                            if (await RenewAsync(sent, lifetime.Token).ConfigureAwait(Spawning.Captures) is null) Transition(ConnectionState.Unauthenticated);
                        }
                        else
                        {
                            Transition(ConnectionState.Reconnecting);
                            var wait = Backoff(ref cap);
                            var stated = TimeSpan.FromMilliseconds(RetryAfter(response));
                            await WaitChangeAsync(stated > wait ? stated : wait).ConfigureAwait(Spawning.Captures);
                        }
                    }
                    continue;
                }
                var current = new Connection(CancellationTokenSource.CreateLinkedTokenSource(lifetime.Token));
                // The one this stream replaces is retired before this one is read, so what it delivers once this one has is
                // read as what a retired connection delivered.
                if (previous is not null)
                {
                    lock (gate) { previous.Retired = true; }
                    _ = RetireAsync(previous.Reading);
                }
                var drain = DrainAsync(response, current);
                previous = current;
                read = drain;
                cap = TimeSpan.FromMilliseconds(timing.ReconnectMs);
                Transition(ConnectionState.Open);
                lock (gate) { attached.TrySetResult(); }
                using var changing = CancellationTokenSource.CreateLinkedTokenSource(lifetime.Token);
                var change = Spawning.AsTask(changed.Reader.ReadAsync(changing.Token));
                var done = await Spawning.WhenAny(drain, change).ConfigureAwait(Spawning.Captures);
                changing.Cancel();
                if (done == change)
                {
                    if (await change.ConfigureAwait(Spawning.Captures) == Change.Debounced)
                        await Task.Delay(TimeSpan.FromMilliseconds(Timings.ReconnectDebounceMs), clock, lifetime.Token).ConfigureAwait(Spawning.Captures);
                }
                else
                {
                    current.Reading.Dispose();
                    previous = null;
                    lock (gate) { attached = NewCompletion(); }
                    Transition(ConnectionState.Reconnecting);
                    await WaitChangeAsync(Backoff(ref cap)).ConfigureAwait(Spawning.Captures);
                }
            }
        }
        catch (OperationCanceledException) when (lifetime.IsCancellationRequested) { }
        finally
        {
            previous?.Reading.Cancel();
            previous?.Reading.Dispose();
            if (read is not null) await read.ConfigureAwait(Spawning.Captures);
        }
    }

    private async Task DrainAsync(HttpResponseMessage response, Connection connection)
    {
        var cancellation = connection.Reading.Token;
        using (response)
        {
            try
            {
                using var stream = await response.Content.ReadAsStreamAsync(cancellation).ConfigureAwait(Spawning.Captures);
                var parser = new SseParser();
                var buffer = new byte[8192];
                int count;
                while ((count = await stream.ReadAsync(buffer, cancellation).ConfigureAwait(Spawning.Captures)) != 0)
                {
                    foreach (var message in parser.Feed(buffer.AsSpan(0, count)))
                    {
                        if (message.Event != WireEnumConverter<BusEventMessageEvent>.Wire(BusEventMessageEvent.BusEvent) || message.Data.Length == 0) continue;
                        var line = LineOf(message.Data);
                        lock (gate)
                        {
                            if (closed) return;
                            if (message.Id is string id)
                            {
                                if (!seen.Add(id)) continue;
                                remembered.Enqueue(id);
                                while (remembered.Count > timing.SeenEventIdsCount) seen.Remove(remembered.Dequeue());
                            }
                            switch (line)
                            {
                                case Line.Framed(var frame):
                                    Receive(frame, message.Id, connection);
                                    break;
                                case Line.Refused(var refusal):
                                    Deliver(new RefusedBusFrame(refusal));
                                    break;
                                case Line.Unaddressed(var fault):
                                    // What names no reader is told to the failure report.
                                    failures.Publish(new TransportError(TransportErrorCode.Error, "the stream carried what is not a frame: " + fault.Said()));
                                    break;
                            }
                        }
                    }
                }
            }
            catch (Exception error) when (error is IOException || error is HttpRequestException || error is OperationCanceledException) { }
        }
    }

    /// <summary>Takes in <paramref name="frame"/>, carried under <paramref name="id"/> on <paramref name="connection"/>,
    /// and delivers it. Called holding the gate.</summary>
    private void Receive(BusFrame frame, string? id, Connection connection)
    {
        // A scope's position is the last persisted event delivered on it: an id LastEventIds does not hold in the scope,
        // an ephemeral one among them, leaves the position before it.
        if (id is not null && frame.Scope is ResourceId scope && Required.IsPlace(scope, id))
            watermarks[scope.Value] = id;
        ActivityContext parent = default;
        if (frame.Payload.TryGetProperty(ProtocolFacts.TraceField, out var trace))
        {
            if (Required.TryRead<TraceCarrier>(trace, out var carrier, out _)) parent = SentUnder(carrier);
            var payload = JsonNode.Parse(frame.Payload.GetRawText())?.AsObject() ?? throw new JsonException("Null frame payload");
            payload.Remove(ProtocolFacts.TraceField);
            frame = frame with { Payload = JsonSerializer.SerializeToElement(payload) };
        }
        // A frame that carried no trace is received in a span begun in no other: the root of a trace of its own, which it
        // is delivered in when the installed tracer records it. A trace nothing recorded has nothing to join.
        if (parent == default) Activity.Current = null;
        using var activity = SdkTelemetry.Start(TelemetrySpans.BusRecv, SdkTelemetry.BusTags(frame.Channel, frame.Scope), frame.Channel, parent);
        var deliveredIn = parent != default ? parent : activity is { Recorded: true } ? activity.Context : default;
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.RECV, frame.Channel, frame.Scope, frame.CorrelationId, frame.Payload, deliveredIn);
        // What closing a retired connection at once would have lost.
        if (connection.Retired) BusLog.Lingered(frame.Channel);
        Deliver(new ReceivedBusFrame(frame, deliveredIn) { EventId = id, Sequence = ++receivedSequence });
    }

    /// <summary>The trace <paramref name="carrier"/> states, read as W3C Trace Context reads one; the default when it
    /// states none. A version above 00 is read as 00 for its first four fields when what follows its flags begins with
    /// '-', and a 00 has exactly those four. <c>ActivityContext.TryParse</c> reads the four: each lowercase hex of its
    /// length, version ff and an all-zero trace-id or parent-id no trace. A tracestate that does not parse is discarded,
    /// and never affects the traceparent.</summary>
    internal static ActivityContext SentUnder(TraceCarrier carrier)
    {
        const int FourFields = 55;
        var traceparent = carrier.Traceparent;
        var fieldsRead = traceparent.Length >= FourFields
            && traceparent[2] == '-' && traceparent[35] == '-' && traceparent[52] == '-'
            && (traceparent.Length == FourFields
                || (!traceparent.StartsWith("00", StringComparison.Ordinal) && traceparent[FourFields] == '-'));
        if (!fieldsRead) return default;
        var tracestate = carrier.Tracestate is string stated && TraceStateParses(stated) ? stated : null;
        return ActivityContext.TryParse(traceparent[..FourFields], tracestate, isRemote: true, out var sent) ? sent : default;
    }

    /// <summary>Whether <paramref name="tracestate"/> parses as W3C's: its list-members split on ',', each trimmed of
    /// spaces and tabs, and every one that is not empty a key and a value as W3C states them.</summary>
    private static bool TraceStateParses(string tracestate) => tracestate.Split(',')
        .Select(member => member.Trim(' ', '\t'))
        .All(member => member.Length == 0 || TraceStateMember.IsMatch(member));

    /// <summary>A W3C tracestate list-member: a simple key, or a tenant's at a system's, then '=' and a value of
    /// printable ASCII but ',' and '=' that does not end in a space.</summary>
    private static readonly Regex TraceStateMember = new(
        @"^(?:[a-z][a-z0-9_*/-]{0,255}|[a-z0-9][a-z0-9_*/-]{0,240}@[a-z][a-z0-9_*/-]{0,13})=[\x20-\x2b\x2d-\x3c\x3e-\x7e]{0,255}[\x21-\x2b\x2d-\x3c\x3e-\x7e]\z",
        RegexOptions.NonBacktracking | RegexOptions.CultureInvariant);

    /// <summary>Gives <paramref name="carried"/> to the buses, to the readers of its channel, and to the request awaiting
    /// the reply it names on that channel. Called holding the gate.</summary>
    private void Deliver(Carried carried)
    {
        // Make the wire frame visible before a continuation can publish its derived signal.
        foreach (var bus in buses) bus.Receive(carried);
        foreach (var listener in listeners.Where(view => view.Channels.Contains(carried.Channel))) listener.Stream.Publish(carried);
        if (carried.CorrelationId is string correlation && pending.TryGetValue(correlation, out var reply) &&
            (carried.Channel == reply.Result || carried.Channel == reply.Failure)) reply.Completion.TrySetResult(carried);
    }

    /// <summary>What a <c>bus-event</c> line carried: a frame BusFrame allows; the refusal of one it does not allow, whose
    /// channel and scope name its readers; or the first fault of what names no reader.</summary>
    private closed record Line
    {
        internal sealed record Framed(BusFrame Frame) : Line;
        internal sealed record Refused(FrameRefusal Refusal) : Line;
        internal sealed record Unaddressed(Fault Fault) : Line;
    }

    /// <summary><paramref name="data"/>, held to BusFrame before it is read as a frame. A frame carries what BusFrame
    /// names, and nothing more; a refused one carries its correlation id when that can be read. A frame BusFrame allows
    /// whose payload holds a number no double holds is refused for that number, <c>malformed</c>. A refusal carries the
    /// payload as it came, but for one holding such a number, which none can be given as.</summary>
    private static Line LineOf(string data)
    {
        JsonElement value;
        try { value = JsonSerializer.Deserialize<JsonElement>(data); }
        catch (JsonException) { return new Line.Unaddressed(Required.Undecoded); }
        if (TryFrame(value, out var frame, out var fault))
            return PastDouble(value.GetProperty(BusFrameMember.Payload), BusFrameMember.Payload) is string way
                ? new Line.Refused(new FrameRefusal
                {
                    Channel = frame.Channel,
                    Member = way,
                    Reason = FrameRefusalReason.Malformed,
                    Scope = frame.Scope,
                    CorrelationId = frame.CorrelationId,
                })
                : new Line.Framed(frame);
        if (value.ValueKind != JsonValueKind.Object) return new Line.Unaddressed(fault);
        // Its channel and scope name its readers when a frame of them alone is one BusFrame allows.
        var named = new JsonObject { [BusFrameMember.Payload] = new JsonObject() };
        foreach (var member in (string[])[BusFrameMember.Channel, BusFrameMember.Scope])
            if (value.TryGetProperty(member, out var held)) named[member] = JsonNode.Parse(held.GetRawText());
        if (!TryFrame(JsonSerializer.SerializeToElement(named), out var readers, out _)) return new Line.Unaddressed(fault);
        // Its correlation id can be read when a frame of it and its readers alone is one BusFrame allows.
        string? correlationId = null;
        if (value.TryGetProperty(BusFrameMember.CorrelationId, out var correlation))
        {
            named[BusFrameMember.CorrelationId] = JsonNode.Parse(correlation.GetRawText());
            if (TryFrame(JsonSerializer.SerializeToElement(named), out var correlated, out _)) correlationId = correlated.CorrelationId;
        }
        JsonElement? payload = value.TryGetProperty(BusFrameMember.Payload, out var carried) && PastDouble(carried, BusFrameMember.Payload) is null
            ? carried
            : null;
        return new Line.Refused(new FrameRefusal
        {
            Channel = readers.Channel,
            Member = fault.Member,
            Reason = fault.Reason,
            Payload = payload,
            Scope = readers.Scope,
            CorrelationId = correlationId,
        });
    }

    /// <summary>The way from the frame to the first number <paramref name="value"/> holds, in the order the line holds
    /// them, whose text IEEE 754's rounding takes past the greatest finite double to an infinity, which no SDK can hold
    /// (I-JSON, RFC 7493 § 2.2): <paramref name="way"/> and the names of the members it is within, joined by dots, an
    /// array adding no step. Null when <paramref name="value"/> holds none.</summary>
    private static string? PastDouble(JsonElement value, string way) => value.ValueKind switch
    {
        JsonValueKind.Number => double.IsFinite(double.Parse(value.GetRawText(), NumberStyles.Float, CultureInfo.InvariantCulture)) ? null : way,
        JsonValueKind.Array => value.EnumerateArray().Select(item => PastDouble(item, way)).FirstOrDefault(found => found is not null),
        JsonValueKind.Object => value.EnumerateObject().Select(member => PastDouble(member.Value, way + "." + member.Name)).FirstOrDefault(found => found is not null),
        _ => null,
    };

    /// <summary><paramref name="value"/> read as a frame, when BusFrame allows it; or its first fault.</summary>
    private static bool TryFrame(JsonElement value, [NotNullWhen(true)] out BusFrame? frame, [NotNullWhen(false)] out Fault? fault)
    {
        frame = null;
        // A frame is delivered as it states itself: what is read of its payload is its channel's typed reader's.
        fault = Required.FaultOf("BusFrame", value, out _);
        if (fault is not null) return false;
        // The walk reads a null member BusFrame does not require as one the frame does not carry, and so is it read.
        var carried = value;
        if (value.EnumerateObject().Any(member => member.Value.ValueKind == JsonValueKind.Null))
        {
            var stated = new JsonObject();
            foreach (var member in value.EnumerateObject().Where(property => property.Value.ValueKind != JsonValueKind.Null))
                stated[member.Name] = JsonNode.Parse(member.Value.GetRawText());
            carried = JsonSerializer.SerializeToElement(stated);
        }
        try { frame = carried.Deserialize<BusFrame>() ?? throw new JsonException("A frame is null."); }
        catch (JsonException)
        {
            fault = Required.Undecoded;
            return false;
        }
        return true;
    }

    /// <summary>The token to send again with in place of <paramref name="refused"/>, or null when there is none.</summary>
    private async Task<string?> RenewAsync(string refused, CancellationToken cancellation)
    {
        Task<string?> refresh;
        lock (gate)
        {
            if (token != refused) return string.IsNullOrEmpty(token) ? null : token;
            refusedToken = refused;
            if (refresher is null) return null;
            if (renewing is null || renewingToken != refused)
            {
                renewingToken = refused;
                renewing = Spawning.Run(async () =>
                {
                    var renewed = await refresher(refused, lifetime.Token).ConfigureAwait(Spawning.Captures);
                    lock (gate)
                    {
                        if (token != refused) return string.IsNullOrEmpty(token) ? null : token;
                        if (string.IsNullOrEmpty(renewed) || renewed == refused) return null;
                        SetToken(renewed);
                        return renewed;
                    }
                }, lifetime.Token);
            }
            refresh = renewing;
        }
        return await Spawning.WaitAsync(refresh, cancellation).ConfigureAwait(Spawning.Captures);
    }

    private HttpRequestMessage Request(HttpMethod method, string path, string? credential)
    {
        var request = new HttpRequestMessage(method, BaseUrl + path);
        if (Activity.Current?.Id is string traceparent) request.Headers.TryAddWithoutValidation("traceparent", traceparent);
        if (Activity.Current?.TraceStateString is string tracestate) request.Headers.TryAddWithoutValidation("tracestate", tracestate);
        if (credential is not null) request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", credential);
        return request;
    }

    // SocketsHttpHandler sends a request with no content again by itself, up to
    // three times, when its connection closes before any answer. The SDK decides
    // every resend to the gateway (TRANSPORT-CONTRACT § Failures), so a request
    // with none goes with empty content, which the handler does not send again.
    private Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellation)
    {
        request.Content ??= new ByteArrayContent([]);
        return client is not null
            ? client.SendAsync(request, HttpCompletionOption.ResponseHeadersRead, cancellation)
            : (owned ?? throw new InvalidOperationException("No HTTP handler")).SendAsync(request, cancellation);
    }

    private async Task<TransportError> RefusalAsync(HttpResponseMessage response, CancellationToken cancellation)
    {
        string text;
        using var deadline = new CancellationTokenSource(TimeSpan.FromMilliseconds(timing.HttpRequestTimeoutMs), clock);
        using var linked = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token, cancellation);
        try { text = await response.Content.ReadAsStringAsync(linked.Token).ConfigureAwait(Spawning.Captures); }
        catch (Exception error) when (error is OperationCanceledException || error is IOException) { text = ""; }
        var status = (int)response.StatusCode;
        var code = TransportErrorCode.Of(status);
        try
        {
            using var body = JsonDocument.Parse(text);
            if (Required.TryRead<LimitRefusal>(body.RootElement, out var refusal, out _) && TransportErrorCode.OfLimitRefusal(status, refusal.Code) is { } limited) code = limited;
        }
        catch (JsonException) { }
        return new TransportError(code, $"HTTP {status}: {text}", status);
    }

    private static double RetryAfter(HttpResponseMessage response) =>
        response.Headers.TryGetValues(GatewayResponseHeader.RetryAfter, out var values)
            ? ProtocolFacts.RetryAfterMilliseconds(values.FirstOrDefault()) ?? 0
            : 0;

    private string? Token() { lock (gate) { return token; } }
    private bool IsRefused(string credential) { lock (gate) { return refusedToken == credential; } }
    private static TaskCompletionSource NewCompletion() => new(Spawning.CompletionOptions);
    private static BusRequestError BusError(string code, string message) => new(code, message);
    private void Transition(ConnectionState value)
    {
        lock (gate)
        {
            if (closed && value != ConnectionState.Closed) return;
            if (value == ConnectionState.Reconnecting && state == ConnectionState.Degraded) return;
            if (state == value && state != ConnectionState.Connecting) return;
            if (value == ConnectionState.Reconnecting) _ = DegradeAsync(++outages);
            state = value;
            states.Publish(value);
        }
    }

    /// <summary>A stream that stays down is degraded once it has been reconnecting for degradedThresholdMs.</summary>
    private async Task DegradeAsync(long outage)
    {
        try { await Task.Delay(TimeSpan.FromMilliseconds(Timings.DegradedThresholdMs), clock, lifetime.Token).ConfigureAwait(Spawning.Captures); }
        catch (OperationCanceledException) when (lifetime.IsCancellationRequested) { return; }
        lock (gate)
        {
            if (outage != outages || state != ConnectionState.Reconnecting) return;
            state = ConnectionState.Degraded;
            states.Publish(state);
        }
    }

    /// <summary>The wait before the stream is opened again after a failure, and the cap doubled toward maxReconnectMs for the next.</summary>
    private TimeSpan Backoff(ref TimeSpan cap)
    {
        var wait = Retry.EqualJitter(cap, random);
        var limit = TimeSpan.FromMilliseconds(Timings.MaxReconnectMs);
        cap = cap * 2 < limit ? cap * 2 : limit;
        return wait;
    }
    private async Task ReleaseAfterAsync(string scope)
    {
        try
        {
            await Task.Delay(TimeSpan.FromMilliseconds(timing.LazyRemoveMs), clock, lifetime.Token).ConfigureAwait(Spawning.Captures);
            lock (gate)
            {
                if (holds.TryGetValue(scope, out var count) && count == 0) { holds.Remove(scope); changed.Writer.TryWrite(Change.AtOnce); }
            }
        }
        catch (OperationCanceledException) when (lifetime.IsCancellationRequested) { }
    }
    private async Task RetireAsync(CancellationTokenSource source) { try { await Task.Delay(TimeSpan.FromMilliseconds(timing.LingerMs), clock, lifetime.Token).ConfigureAwait(Spawning.Captures); } catch (OperationCanceledException) { } source.Cancel(); source.Dispose(); }
    private async Task WaitChangeAsync(TimeSpan wait)
    {
        using var waiting = CancellationTokenSource.CreateLinkedTokenSource(lifetime.Token);
        var change = Spawning.AsTask(changed.Reader.ReadAsync(waiting.Token));
        await Spawning.WhenAny(change, Task.Delay(wait, clock, waiting.Token)).ConfigureAwait(Spawning.Captures);
        waiting.Cancel();
        lifetime.Token.ThrowIfCancellationRequested();
    }

    /// <summary>Closes the transport, ending every reader of its frames, states and errors.</summary>
    public void Dispose()
    {
        lock (gate)
        {
            if (closed) return;
            closed = true;
            lifetime.Cancel();
            Transition(ConnectionState.Closed);
            foreach (var listener in listeners) listener.Stream.Close();
            buses.Clear();
            failures.Close();
            states.Close();
        }
        owned?.Dispose();
    }

    /// <summary>What reopens the stream: a credential or a scope taken waits out reconnectDebounceMs, a scope let go has already waited lazyRemoveMs.</summary>
    private enum Change { Debounced, AtOnce }

    private sealed record FrameView(HashSet<string> Channels)
    {
        internal Broadcast<Carried> Stream { get; } = new();
    }

    /// <summary>An opened stream: what ends its reading, and whether a handoff retired it, which is read and set holding
    /// the gate.</summary>
    private sealed class Connection(CancellationTokenSource reading)
    {
        internal CancellationTokenSource Reading { get; } = reading;
        internal bool Retired { get; set; }
    }

    private sealed record Pending(string Result, string Failure)
    {
        internal TaskCompletionSource<Carried> Completion { get; } = new(Spawning.CompletionOptions);
    }
    private sealed class Hold(Action release) : IDisposable
    {
        private Action? release = release;
        public void Dispose() => Interlocked.Exchange(ref release, null)?.Invoke();
    }
}
