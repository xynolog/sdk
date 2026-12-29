using System.Diagnostics;
using System.Diagnostics.CodeAnalysis;
using System.Runtime.CompilerServices;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog;

/// <summary>A bus channel whose frames carry payloads of <typeparamref name="T"/>; <see cref="BusChannels"/> holds
/// every one.</summary>
public sealed class BusChannel<T> where T : class
{
    internal BusChannel(string name, bool scoped) { Name = name; IsScoped = scoped; }
    /// <summary>The channel's name on the wire.</summary>
    public string Name { get; }
    /// <summary>Whether the channel's frames are delivered within one resource's scope, so that reading it names a
    /// resource.</summary>
    public bool IsScoped { get; }
}

/// <summary>A request on the bus with the channels its reply comes back on: a result, or a failure.</summary>
public sealed class BusOperation<TRequest, TResult, TFailure>
    where TRequest : class where TResult : class where TFailure : class
{
    internal BusOperation(BusChannel<TRequest> request, BusChannel<TResult> result, BusChannel<TFailure> failure)
    {
        Request = request;
        Result = result;
        Failure = failure;
    }

    /// <summary>The channel the request is emitted on.</summary>
    public BusChannel<TRequest> Request { get; }
    /// <summary>The channel a successful reply comes back on.</summary>
    public BusChannel<TResult> Result { get; }
    /// <summary>The channel a failed reply comes back on.</summary>
    public BusChannel<TFailure> Failure { get; }
}

/// <summary>What a transport delivers on a channel, one after another: a frame (<see cref="ReceivedBusFrame"/>), or, in
/// the place of a frame BusFrame does not allow that names its channel's readers, the frame's refusal
/// (<see cref="RefusedBusFrame"/>).</summary>
public closed record Carried
{
    /// <summary>The channel it was delivered on.</summary>
    public abstract string Channel { get; }

    /// <summary>What pairs it with the request awaiting it, when it carries one BusFrame allows.</summary>
    public abstract string? CorrelationId { get; }
}

/// <summary>A frame a transport delivered, or one emitted on the client's own bus, with the trace its reader's work
/// continues.</summary>
/// <param name="Frame">The frame as it came.</param>
/// <param name="Trace">The trace work done for the frame continues: for a frame a transport delivered, the one it
/// carried, or, for one that carried none, that of the <c>bus.recv</c> span it was received in when the installed tracer
/// recorded it; none otherwise. A frame emitted on the client's own bus carries none.</param>
public sealed record ReceivedBusFrame(BusFrame Frame, ActivityContext Trace) : Carried
{
    /// <inheritdoc/>
    public override string Channel => Frame.Channel;
    /// <inheritdoc/>
    public override string? CorrelationId => Frame.CorrelationId;
    internal string? EventId { get; init; }
    internal long Sequence { get; init; }

    /// <summary>The user the gateway stamped on the frame's payload as its sender, if it stamped one.</summary>
    public UserId? UserId =>
        Frame.Payload.TryGetProperty(BusChannels.UserField, out var value) && value.ValueKind == JsonValueKind.String &&
        Identifiers.UserId.TryParse(value.GetString(), out var user) ? user : null;

    /// <summary>The W3C trace context <see cref="Trace"/> is, as Delivered carries it; null when the frame was
    /// delivered in none.</summary>
    public TraceCarrier? Carrier => Trace == default
        ? null
        : new TraceCarrier
        {
            Traceparent = $"00-{Trace.TraceId}-{Trace.SpanId}-{(byte)Trace.TraceFlags:x2}",
            Tracestate = Trace.TraceState,
        };
}

/// <summary>A frame a transport refused, in its place, because BusFrame does not allow it. A request awaiting the
/// reply its correlation id names fails with the refusal at once.</summary>
/// <param name="Refusal">The refusal as Protocol states it.</param>
public sealed record RefusedBusFrame(FrameRefusal Refusal) : Carried
{
    /// <inheritdoc/>
    public override string Channel => Refusal.Channel;
    /// <inheritdoc/>
    public override string? CorrelationId => Refusal.CorrelationId;
}

/// <summary>What a typed read gives for each frame: the frame, its payload decoded (<see cref="Delivered"/>), or, in its
/// place, the refusal of a frame BusFrame does not allow or whose payload is not its channel's
/// (<see cref="Refused"/>).</summary>
public closed record Heard<T> where T : class
{
    /// <summary>A frame, its payload decoded: with its envelope, who emitted it and the trace its reader's work
    /// continues.</summary>
    /// <param name="Frame">The frame, as Protocol's Delivered states it.</param>
    public sealed record Delivered(Types.Delivered<T> Frame) : Heard<T>;
    /// <summary>The refusal of a frame, in its place.</summary>
    /// <param name="Refusal">Why the frame was refused.</param>
    public sealed record Refused(FrameRefusal Refusal) : Heard<T>;
}

/// <summary>Typed access to the bus: emits payloads on channels, reads their frames, and makes requests that await a
/// reply.</summary>
public sealed class Bus
{
    private readonly HttpTransport transport;
    private readonly int requestTimeoutMs;

    /// <summary>Reads and writes the bus through a transport. A request given no deadline has
    /// <paramref name="timing"/>'s busRequestTimeoutMs.</summary>
    public Bus(HttpTransport transport, ClientTiming timing)
    {
        ArgumentNullException.ThrowIfNull(timing);
        this.transport = transport;
        requestTimeoutMs = timing.BusRequestTimeoutMs;
    }

    /// <summary>Emits a payload on a channel; the result is how many subscribers the gateway delivered it to, or null when
    /// its acceptance did not say.</summary>
    public Task<long?> EmitAsync<T>(BusChannel<T> channel, T payload, ResourceId? scope = null,
        string? correlationId = null, CancellationToken cancellation = default) where T : class =>
        transport.EmitAsync(channel.Name, JsonSerializer.SerializeToElement(payload), scope, correlationId, cancellation);

    /// <summary>Each frame delivered on a channel from now on, its payload decoded or its refusal in its place; a scoped
    /// channel is read within one resource, which is required for it and refused for any other.</summary>
    public IAsyncEnumerable<Heard<T>> Frames<T>(BusChannel<T> channel, ResourceId? resource = null,
        CancellationToken cancellation = default) where T : class
    {
        if (channel.IsScoped != resource.HasValue)
            throw new ArgumentException("A resource is required exactly for a scoped channel.", nameof(resource));
        return DecodeFrames(channel, transport.ReceivedFrames([channel.Name], resource, cancellation), resource, cancellation);
    }

    /// <summary>Emits a request and waits for its reply, giving the decoded result; a failure reply, or none within
    /// <paramref name="timeoutMs"/> (the busRequestTimeoutMs of the timing the bus was made with when null), throws.</summary>
    public async Task<TResult> RequestAsync<TRequest, TResult, TFailure>(
        BusOperation<TRequest, TResult, TFailure> operation, TRequest payload, int? timeoutMs = null,
        CancellationToken cancellation = default)
        where TRequest : class where TResult : class where TFailure : class
    {
        var response = await transport.RequestFrameAsync(operation.Request.Name, JsonSerializer.SerializeToElement(payload),
            timeoutMs ?? requestTimeoutMs, cancellation).ConfigureAwait(Spawning.Captures);
        return Decoded<TResult>(response.Frame.Channel, response.Frame.Payload);
    }

    /// <summary>Answers one request of <paramref name="operation"/>, as a typed read of its request channel gave it
    /// (<see cref="Frames{T}"/>, or <see cref="Heard{T}"/> for a stream of several channels), under the request's
    /// correlation id, and none when it carried none (Protocol's bus/answer-cases.json).
    /// <para>A delivered request is handed to <paramref name="handle"/> in the trace it was delivered in. What the handler
    /// answers with is sent on the operation's result channel. A <see cref="CommandFailure"/> it throws sends its
    /// <see cref="CommandError"/> on the failure channel as it is; any other exception sends a CommandError whose message
    /// is the exception's, and nothing else of it, except an <see cref="OperationCanceledException"/> thrown once
    /// <paramref name="cancellation"/> is cancelled: that is the caller's own, and is thrown again with nothing sent. A
    /// failure states again, beside the error, each member the failure
    /// names as the request states it: <c>browse:directory-failed</c> the request's <c>path</c>.</para>
    /// <para>A refusal is never handed to <paramref name="handle"/>. It is answered on the failure channel with "a frame
    /// on <c>channel</c> is not that channel's: " and its first fault, beside each member the failure names as the
    /// refused payload states it, when the refusal carries a correlation id and its payload states each such member as
    /// the failure allows it. Otherwise nobody can be told, and it is not answered.</para>
    /// <para>Throws what the emit of the answer throws, a refusal's answer included.</para></summary>
    public async Task AnswerAsync<TRequest, TResult, TFailure>(BusOperation<TRequest, TResult, TFailure> operation,
        Heard<TRequest> asked, Func<Types.Delivered<TRequest>, Task<TResult>> handle, CancellationToken cancellation = default)
        where TRequest : class where TResult : class where TFailure : class
    {
        ArgumentNullException.ThrowIfNull(operation);
        ArgumentNullException.ThrowIfNull(asked);
        ArgumentNullException.ThrowIfNull(handle);
        switch (asked)
        {
            case Heard<TRequest>.Refused { Refusal: var refusal }:
                if (refusal.CorrelationId is null) return;
                if (FailureOf(operation, refusal.Payload, new CommandError { Message = NotThatChannels(refusal) }) is { } refused)
                    await EmitAsync(operation.Failure, refused, correlationId: refusal.CorrelationId, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
                return;
            case Heard<TRequest>.Delivered { Frame: var request }:
                using (HeldJob.InTrace(request.Trace is { } carrier ? HttpTransport.SentUnder(carrier) : default, "answer"))
                {
                    TResult answered;
                    try { answered = await handle(request).ConfigureAwait(Spawning.Captures); }
                    catch (CommandFailure failure)
                    {
                        await FailAsync(operation, request, failure.Error, cancellation).ConfigureAwait(Spawning.Captures);
                        return;
                    }
                    catch (Exception raised) when (raised is not OperationCanceledException || !cancellation.IsCancellationRequested)
                    {
                        await FailAsync(operation, request, new CommandError { Message = raised.Message }, cancellation).ConfigureAwait(Spawning.Captures);
                        return;
                    }
                    await EmitAsync(operation.Result, answered, correlationId: request.CorrelationId, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
                }
                return;
        }
    }

    /// <summary>Sends <paramref name="error"/> on the failure channel of <paramref name="operation"/>, beside what the
    /// failure names as <paramref name="request"/> states it, which a request delivered as its channel's always
    /// does.</summary>
    private Task FailAsync<TRequest, TResult, TFailure>(BusOperation<TRequest, TResult, TFailure> operation,
        Types.Delivered<TRequest> request, CommandError error, CancellationToken cancellation)
        where TRequest : class where TResult : class where TFailure : class
    {
        var failure = FailureOf(operation, JsonSerializer.SerializeToElement(request.Payload), error)
            ?? throw new InvalidOperationException(operation.Failure.Name + " names what " + operation.Request.Name + " does not state as it allows");
        return EmitAsync(operation.Failure, failure, correlationId: request.CorrelationId, cancellation: cancellation);
    }

    /// <summary><paramref name="error"/> as a failure of <paramref name="operation"/>, beside each member the failure
    /// names as <paramref name="request"/> states it; null when the request does not state one, or the failure does not
    /// allow it as it is stated.</summary>
    private static TFailure? FailureOf<TRequest, TResult, TFailure>(BusOperation<TRequest, TResult, TFailure> operation,
        JsonElement? request, CommandError error)
        where TRequest : class where TResult : class where TFailure : class
    {
        var failure = JsonSerializer.SerializeToNode(error) as JsonObject
            ?? throw new JsonException("A CommandError is written as no object.");
        foreach (var name in BusOperations.FailureFields(operation.Request.Name))
        {
            if (request is not { ValueKind: JsonValueKind.Object } stated || !stated.TryGetProperty(name, out var value)) return null;
            failure[name] = JsonSerializer.SerializeToNode(value);
        }
        return TryDecode<TFailure>(operation.Failure.Name, JsonSerializer.SerializeToElement(failure), out var decoded, out _) ? decoded : null;
    }

    /// <summary>What every SDK says of <paramref name="refusal"/>: its channel, and its first fault.</summary>
    internal static string NotThatChannels(FrameRefusal refusal) =>
        "a frame on " + refusal.Channel + " is not that channel's: " + Required.At(refusal.Member, refusal.Reason).Said();

    internal static async IAsyncEnumerable<Heard<T>> DecodeFrames<T>(BusChannel<T> channel, IAsyncEnumerable<Carried> frames,
        ResourceId? resource, [EnumeratorCancellation] CancellationToken cancellation) where T : class
    {
        await foreach (var carried in frames.WithCancellation(cancellation).ConfigureAwait(Spawning.Captures))
        {
            // A stream carries every scope it holds on the one channel, and another reader may hold another resource's.
            if (resource is not null && ScopeOf(carried) != resource) continue;
            yield return Heard(channel, carried);
        }
    }

    /// <summary>What a typed read of <paramref name="channel"/> gives for <paramref name="carried"/>, one thing its
    /// transport carried: a frame, its payload decoded, or the refusal of one whose payload is not its channel's; and a
    /// frame the transport refused, its refusal as it came. A program that reads several channels as one stream, in the
    /// order they were delivered, reads each frame as its channel's with it. Throws <see cref="TransportError"/>
    /// (<c>error</c>) for what was carried on another channel: a typed read of <paramref name="channel"/> is never
    /// given it.</summary>
    public static Heard<T> Heard<T>(BusChannel<T> channel, Carried carried) where T : class
    {
        ArgumentNullException.ThrowIfNull(channel);
        ArgumentNullException.ThrowIfNull(carried);
        if (carried.Channel != channel.Name)
            throw new TransportError(TransportErrorCode.Error, "a frame on " + carried.Channel + " read as one on " + channel.Name);
        return Read<T>(carried);
    }

    /// <summary>What a typed read gives for <paramref name="carried"/>, its payload read as <typeparamref name="T"/>
    /// whatever channel carried it.</summary>
    internal static Heard<T> Read<T>(Carried carried) where T : class => carried switch
    {
        RefusedBusFrame refused => new Heard<T>.Refused(refused.Refusal),
        ReceivedBusFrame received => TryDecode<T>(received.Channel, received.Frame.Payload, out var payload, out var fault)
            ? new Heard<T>.Delivered(new Types.Delivered<T>
            {
                Payload = payload,
                CorrelationId = received.CorrelationId,
                Scope = received.Frame.Scope,
                UserId = received.UserId,
                Trace = received.Carrier,
            })
            : new Heard<T>.Refused(new FrameRefusal
            {
                Channel = received.Channel,
                Member = InPayload(fault.Member),
                Reason = fault.Reason,
                Payload = received.Frame.Payload,
                Scope = received.Frame.Scope,
                CorrelationId = received.CorrelationId,
            }),
    };

    /// <summary>The resource whose scope <paramref name="carried"/> was delivered on.</summary>
    internal static ResourceId? ScopeOf(Carried carried) => carried switch
    {
        ReceivedBusFrame received => received.Frame.Scope,
        RefusedBusFrame refused => refused.Refusal.Scope,
    };

    /// <summary>A payload on <paramref name="channel"/>, as <typeparamref name="T"/>. Throws
    /// <see cref="TransportError"/> (<c>error</c>) for a payload that is not that channel's, saying its first fault in
    /// every SDK's words.</summary>
    internal static T Decoded<T>(string channel, JsonElement payload) where T : class =>
        TryDecode<T>(channel, payload, out var decoded, out var fault)
            ? decoded
            : throw new TransportError(TransportErrorCode.Error, "a payload on " + channel + " is not that channel's: " + fault.Said());

    /// <summary>A payload on <paramref name="channel"/> as <typeparamref name="T"/>, held to the table before it is
    /// decoded, and decoded as the table reads it; or its first fault. What the gateway stamps on a payload (a member whose
    /// name begins <c>_</c>) is the bus's, not the payload's: one the channel does not declare is left out before the
    /// payload is read.</summary>
    private static bool TryDecode<T>(string channel, JsonElement payload, [NotNullWhen(true)] out T? decoded,
        [NotNullWhen(false)] out Fault? fault) where T : class =>
        Required.TryRead(Unstamped(channel, payload), out decoded, out fault);

    /// <summary><paramref name="payload"/> without what the gateway stamped on it that <paramref name="channel"/> does
    /// not declare.</summary>
    internal static JsonElement Unstamped(string channel, JsonElement payload)
    {
        if (payload.ValueKind != JsonValueKind.Object) return payload;
        var stamps = BusChannels.ChannelFacts[channel].Stamps;
        JsonObject? copy = null;
        foreach (var property in payload.EnumerateObject())
        {
            if (!property.Name.StartsWith('_') || stamps.Contains(property.Name)) continue;
            copy ??= JsonNode.Parse(payload.GetRawText())?.AsObject() ?? throw new JsonException("A bus payload is null.");
            copy.Remove(property.Name);
        }
        return copy is null ? payload : JsonSerializer.SerializeToElement(copy);
    }

    /// <summary>The way from a frame to the member of its payload whose way from the payload is
    /// <paramref name="member"/>.</summary>
    private static string InPayload(string member) => member.Length == 0 ? "payload" : "payload." + member;
}
