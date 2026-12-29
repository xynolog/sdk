using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>JSON as a test writes it.</summary>
internal static class Js
{
    /// <summary>The JSON object <paramref name="shape"/> is written as.</summary>
    internal static JsonObject Of<T>(T shape) =>
        JsonSerializer.SerializeToNode(shape) as JsonObject ?? throw new InvalidOperationException("It is written as no JSON object.");

    /// <summary>A copy of <paramref name="whole"/> with each member of <paramref name="more"/> in place of its own.</summary>
    internal static JsonObject With<T>(this JsonObject whole, T more)
    {
        var copy = whole.DeepClone().AsObject();
        foreach (var (name, value) in Of(more)) copy[name] = value?.DeepClone();
        return copy;
    }

    /// <summary>A copy of <paramref name="whole"/> without its <paramref name="name"/>.</summary>
    internal static JsonObject Without(this JsonObject whole, string name)
    {
        var copy = whole.DeepClone().AsObject();
        copy.Remove(name);
        return copy;
    }

    /// <summary>What <paramref name="written"/> reads as.</summary>
    internal static T Read<T>(JsonNode? written) where T : class =>
        written.Deserialize<T>() ?? throw new InvalidOperationException("No " + typeof(T).Name + ".");

    internal static JsonElement Element<T>(T value) => JsonSerializer.SerializeToElement(value);

    /// <summary>Fails unless the two are written as one JSON value.</summary>
    internal static void Same<TExpected, TActual>(TExpected expected, TActual actual)
    {
        var (stated, written) = (Element(expected), Element(actual));
        Assert.True(JsonElement.DeepEquals(stated, written), "It is\n" + written.GetRawText() + "\nand not\n" + stated.GetRawText());
    }
}

/// <summary>Jobs as the queue has them.</summary>
internal static class Jobs
{
    internal const string AskedBy = "did:web:kb.example:users:u";
    internal const string Holder = "did:web:kb.example:agents:worker";

    internal static readonly JsonObject ToHighlight = Js.Of(new { motivation = "highlighting" });
    internal static readonly JsonObject ToTag = Js.Of(new { motivation = "tagging", schemaId = "legal-irac", categories = new[] { "Issue" } });
    internal static readonly JsonObject ToMake = Js.Of(new { yields = "resource", title = "A summary", storageUri = "file://summary.md" });

    /// <summary>That somebody asked for a stop, as a job's member.</summary>
    internal static readonly JsonObject StopAsked = Js.Of(new { cancelRequested = new { by = AskedBy, at = "2026-01-01T00:00:05.000Z" } });

    /// <summary>A job of <paramref name="type"/> that somebody holds, in its first attempt.</summary>
    internal static JsonObject Running(string id, JsonObject asked, string type = "mark", int revision = 2) => Js.Of(new
    {
        status = "running",
        metadata = Metadata(id, type, revision),
        @params = asked.With(new { resourceId = "res-1" }),
        attempt = 1,
        holder = Holder,
        startedAt = "2026-01-01T00:00:01.000Z",
        progress = new { },
        heardAt = "2026-01-01T00:00:01.000Z",
    });

    /// <summary>A mark job of <paramref name="motivation"/> that waits for somebody.</summary>
    internal static JsonObject Waiting(string motivation) => Js.Of(new
    {
        status = "pending",
        metadata = Metadata("job-announced", "mark", 1),
        @params = new { resourceId = "res-9", motivation },
    });

    /// <summary>A highlighting job of each of <paramref name="ids"/>, which somebody holds.</summary>
    internal static JsonObject[] Highlighting(params string[] ids) => [.. ids.Select(id => Running(id, ToHighlight))];

    /// <summary><paramref name="job"/> with <paramref name="more"/> of its metadata.</summary>
    internal static JsonObject WithMetadata<T>(this JsonObject job, T more) => job.With(new { metadata = MetadataIn(job).With(more) });

    /// <summary>The highlighting job <paramref name="id"/> as the queue has it in the state of <paramref name="status"/>, at
    /// <paramref name="revision"/>.</summary>
    internal static JsonObject At(string id, string status, int revision)
    {
        var job = Running(id, ToHighlight, revision: revision);
        return status switch
        {
            "pending" => Waits(job),
            "running" => job,
            "complete" => Over(job, status),
            "failed" => Over(job, status).With(new { error = "the model refused" }),
            "cancelled" => Waits(job).With(new { status, completedAt = EndedAt }).With(StopAsked),
            _ => throw new InvalidOperationException("No job is " + status + "."),
        };
    }

    /// <summary><paramref name="job"/>, which somebody held, as the queue has it once its attempt has <paramref name="end"/>.</summary>
    internal static JsonObject Ended(JsonObject job, JsonObject end)
    {
        var over = job.WithMetadata(new { revision = MetadataIn(job)["revision"].Deserialize<long>() + 1 });
        return Text(end, "outcome") switch
        {
            "completed" => Over(over, "complete"),
            "failed" => Over(over, "failed").With(new { error = end["error"] }),
            "released" => Waits(over).With(new { lastAttempt = new { attempt = job["attempt"], holder = job["holder"], endedAt = EndedAt } }),
            var other => throw new InvalidOperationException("No attempt ends " + other + "."),
        };
    }

    internal static string Id(JsonObject job) => Text(MetadataIn(job), "id");

    internal static JsonObject MetadataIn(JsonObject job) => job["metadata"]?.AsObject() ?? throw new InvalidOperationException("The job has no metadata.");

    internal static string Text(JsonObject whole, string name) =>
        whole[name]?.GetValue<string>() ?? throw new InvalidOperationException("It has no " + name + ".");

    private const string EndedAt = "2026-01-01T00:01:00.000Z";

    private static JsonObject Metadata(string id, string type, int revision) =>
        Js.Of(new { id, type, userId = AskedBy, created = "2026-01-01T00:00:00.000Z", revision, retryCount = 0, maxRetries = 1 });

    private static JsonObject Over(JsonObject job, string status) => job.Without("heardAt").Without("worker").With(new { status, completedAt = EndedAt });

    private static JsonObject Waits(JsonObject job)
    {
        foreach (var ofAnAttempt in new[] { "attempt", "holder", "startedAt", "progress", "heardAt", "worker", "cancelRequested" }) job = job.Without(ofAnAttempt);
        return job.With(new { status = "pending" });
    }
}

/// <summary>
/// The dispatcher and the record a test stands in for. What a claim is offered is held by the worker that claimed it until its
/// end is said, and each list of a client's workers is answered with what is held. The record acknowledges every commit a test
/// gives it no failure to answer with. Whether an answer arrives is the wire's: a reply the schedule drops is one nobody got.
/// </summary>
internal sealed class JobQueue
{
    private readonly Dictionary<string, JsonObject> over = [];
    private readonly Dictionary<string, Queue<JsonObject>> refusals = [];

    /// <summary>What the next claims are answered with.</summary>
    internal Queue<JsonObject> Offered { get; } = new();

    /// <summary>The jobs somebody holds.</summary>
    internal List<JsonObject> Running { get; } = [];

    /// <summary>Has the next requests of <paramref name="operation"/> answered with <paramref name="failures"/>, one each.</summary>
    internal void Refuse(string operation, IEnumerable<JsonObject> failures)
    {
        if (!refusals.TryGetValue(operation, out var scripted)) refusals.Add(operation, scripted = new());
        foreach (var failure in failures) scripted.Enqueue(failure);
    }

    internal JsonElement? Refusal(string operation, JsonElement asked)
    {
        if (refusals.TryGetValue(operation, out var scripted) && scripted.TryDequeue(out var refusal)) return Js.Element(refusal);
        return operation == BusOperations.JobClaim.Request.Name && Offered.Count == 0
            ? Js.Element(new { message = "No pending job matches", code = "none-pending" }) : null;
    }

    internal JsonElement? Answer(string operation, JsonElement payload)
    {
        var asked = Js.Of(payload);
        var job = asked["jobId"]?.GetValue<string>() is { } named ? Running.Find(running => Jobs.Id(running) == named) : null;
        if (operation == BusOperations.JobRegisterWorkers.Request.Name)
            return Js.Element(new { held = Running.Select(held => new { jobId = Jobs.Id(held), worker = held["worker"], attempt = held["attempt"] }) });
        if (operation == BusOperations.JobClaim.Request.Name) return Js.Element(Claimed(Offered.Dequeue(), Jobs.Text(asked, "worker")));
        if (operation == BusOperations.JobStatusRequested.Request.Name)
            return Js.Element(job ?? throw new InvalidOperationException("Nobody holds " + asked.ToJsonString() + "."));
        if (operation == BusOperations.JobSettle.Request.Name)
        {
            // An end that was answered already is answered alike.
            if (job is not null)
            {
                over[Jobs.Id(job)] = Jobs.Ended(job, asked);
                Running.Remove(job);
            }
            return Js.Element(new { accepted = true, job = over[Jobs.Text(asked, "jobId")] });
        }
        if (operation == BusOperations.MarkCommit.Request.Name)
        {
            var annotations = asked["annotations"]?.AsArray() ?? throw new InvalidOperationException("The commit has no annotations.");
            return Js.Element(new { persisted = annotations.Count, annotationIds = annotations.Select(annotation => annotation?["id"]) });
        }
        throw new InvalidOperationException("Nothing is scripted to answer " + operation + ".");
    }

    private JsonObject Claimed(JsonObject reply, string worker)
    {
        // The stand-in keeps no job without an id.
        if (reply["job"] is not JsonObject job || job["metadata"]?["id"] is null) return reply;
        var held = job.With(new { worker });
        Running.RemoveAll(running => Jobs.Id(running) == Jobs.Id(held));
        Running.Add(held);
        return reply.With(new { job = held });
    }
}

/// <summary>A client over a wire whose far end is a <see cref="JobQueue"/>'s, on a clock only the test moves. Its stream is down
/// until the test opens it. An emit is tried once.</summary>
internal sealed class QueueWorld : IDisposable
{
    private const int ReconnectMs = 1_000;

    /// <summary>The channels a worker that commits names.</summary>
    internal static readonly IReadOnlyList<string> WorkersChannels = [.. WorkerRules.JobClaimChannels, .. WorkerRules.JobCommitChannels];

    /// <summary>What the first claim's answer is lost by, and every other request's comes in spite of.</summary>
    internal static readonly FaultAction[] FirstClaimUnanswered = [new FaultAction.DropReply()];

    private readonly CaseContext context;
    private readonly StateCaseClock clock;
    private readonly long began;
    private readonly HttpClient http;
    private readonly List<Emitted> emitted = [];
    private readonly Dictionary<string, HttpStatusCode> refusedBy = [];
    private bool isUp;
    private bool disposed;

    /// <summary>One frame the client sent, and the traceparent it was sent under.</summary>
    internal sealed record Emitted(BusEmitRequest Frame, string? Traceparent)
    {
        internal string Channel => Frame.Channel;
        internal JsonObject Payload => Js.Of(Frame.Payload);
        /// <summary>The id of the trace it was sent in; null for none.</summary>
        internal string? TraceId => Traceparent?.Split('-')[1];
    }

    /// <summary>A client whose stream names <paramref name="channels"/>, the first requests of which each meet one of
    /// <paramref name="schedule"/>. Every one after those is answered.</summary>
    internal QueueWorld(CaseContext context, StateCaseClock clock, IEnumerable<string> channels, IEnumerable<FaultAction> schedule, ClientTiming? timing = null)
    {
        this.context = context;
        this.clock = clock;
        began = clock.GetTimestamp();
        Gateway = new FaultyTransport(schedule.Concat(Enumerable.Repeat(new FaultAction.Deliver(), 2_000)), Queue.Answer, clock) { Refusal = Queue.Refusal };
        http = new HttpClient(new Tap(this));
        Client = new XynologClient(new HttpTransport("http://unit.test", "token", channels, new TransportTiming
        {
            ReconnectMs = ReconnectMs,
            EmitRetry = new RetryBudget { Attempts = 1, InitialDelayMs = 1, MaxDelayMs = 1 },
        }, httpClient: http, timeProvider: clock, random: new ZeroRandom()), timing ?? new ClientTiming());
    }

    internal static StateCaseClock NewClock() => new(new DateTimeOffset(2026, 1, 1, 0, 1, 0, TimeSpan.Zero));

    /// <summary>Plays <paramref name="test"/> in a world of its own whose stream is open: a worker's client, whose list is
    /// answered, and <paramref name="schedule"/> is what befalls the reply to each request after it.</summary>
    internal static Task PlayAsync(Func<QueueWorld, Task> test, params FaultAction[] schedule) =>
        PlayAsync(WorkersChannels, [new FaultAction.Deliver(), .. schedule], test);

    /// <summary>Plays <paramref name="test"/> in a world of its own whose stream is open and names
    /// <paramref name="channels"/>.</summary>
    internal static Task PlayAsync(IEnumerable<string> channels, IEnumerable<FaultAction> schedule, Func<QueueWorld, Task> test, ClientTiming? timing = null) =>
        CaseContext.PlayAsync(async context =>
        {
            using (var world = new QueueWorld(context, NewClock(), channels, schedule, timing))
            {
                await world.OpenAsync();
                await test(world);
            }
            await context.DrainAsync();
        });

    /// <summary>Plays <paramref name="test"/> in two worlds on one clock, each a worker's client whose stream is open.</summary>
    internal static Task PlayTwoAsync(Func<QueueWorld, QueueWorld, Task> test) => CaseContext.PlayAsync(async context =>
    {
        var clock = NewClock();
        using (var first = new QueueWorld(context, clock, WorkersChannels, []))
        using (var second = new QueueWorld(context, clock, WorkersChannels, []))
        {
            // One clock moves them both.
            second.isUp = true;
            await first.OpenAsync();
            Assert.Equal(ConnectionState.Open, second.Client.State);
            await test(first, second);
        }
        await context.DrainAsync();
    });

    internal XynologClient Client { get; }
    internal FaultyTransport Gateway { get; }
    internal JobQueue Queue { get; } = new();

    /// <summary>How long the world has lasted, in milliseconds.</summary>
    internal long NowMs => (clock.GetTimestamp() - began) / TimeSpan.TicksPerMillisecond;

    // What the queue does.

    /// <summary>Has the next claims answered with <paramref name="jobs"/>, one each.</summary>
    internal void Offer(params JsonObject[] jobs)
    {
        foreach (var job in jobs) Queue.Offered.Enqueue(Js.Of(new { job }));
    }

    /// <summary>Has the queue say that <paramref name="job"/>, which somebody holds, is all that runs.</summary>
    internal void Hold(JsonObject job)
    {
        Queue.Running.Clear();
        Queue.Running.Add(job);
    }

    internal void Refuse(string operation, params JsonObject[] failures) => Queue.Refuse(operation, failures);

    /// <summary>What the gateway says while nobody who answers <paramref name="operation"/> is connected.</summary>
    internal static JsonObject NobodyAnswers(string operation) => Js.Of(new { message = "nobody answers " + operation, code = "peer-unavailable" });

    /// <summary>Has the gateway answer the next emit on <paramref name="channel"/> with <paramref name="status"/>, relaying
    /// it to nobody.</summary>
    internal void GatewayRefuses(string channel, HttpStatusCode status) => refusedBy[channel] = status;

    /// <summary>Has the queue say to everyone how <paramref name="job"/> stands.</summary>
    internal void Announce(JsonObject job) => Relay(new { jobId = Jobs.Id(job), job });

    internal void Relay<T>(T announcement) => Deliver(BusChannels.JobAnnounce.Name, announcement);

    /// <summary>Delivers an announcement that is refused, whatever job it was of.</summary>
    internal void AnnounceUnreadably() => Deliver(BusChannels.JobAnnounce.Name, "job-8");

    /// <summary>Answers the first claim by hand with <paramref name="job"/>, in the trace <paramref name="arrivesIn"/>: the
    /// schedule dropped the queue's own answer.</summary>
    internal void AnswerFirstClaim(JsonObject job, TraceCarrier? arrivesIn = null)
    {
        var claim = Requested(BusOperations.JobClaim.Request.Name)[0];
        var held = job.With(new { worker = Jobs.Text(claim.Payload, "worker") });
        Hold(held);
        var payload = Js.Of(new { response = new { job = held } });
        if (arrivesIn is not null) payload[BusChannels.TraceField] = Js.Of(arrivesIn);
        Deliver(BusOperations.JobClaim.Result.Name, payload, claim.Frame.CorrelationId);
    }

    private void Deliver<T>(string channel, T payload, string? correlationId = null) =>
        Gateway.Deliver(new BusFrame { Channel = channel, Payload = Js.Element(payload), CorrelationId = correlationId });

    // What the client sent.

    /// <summary>Every frame sent on one of <paramref name="channels"/> so far, in order.</summary>
    internal IReadOnlyList<Emitted> Requested(params string[] channels) => [.. emitted.Where(sent => channels.Contains(sent.Channel))];

    /// <summary>The payload of every frame sent on <paramref name="channel"/> so far, in order.</summary>
    internal IReadOnlyList<JsonObject> Sent(string channel) => [.. Requested(channel).Select(sent => sent.Payload)];

    /// <summary>The channel of every frame sent so far.</summary>
    internal IReadOnlyList<string> Order => [.. emitted.Select(sent => sent.Channel)];

    /// <summary>The requests whose replies the client awaited as its stream opened last.</summary>
    internal IReadOnlyList<string> RepliesAwaited { get; private set; } = [];

    /// <summary>Everything said of a job, in order: what it reached, and its end.</summary>
    internal IReadOnlyList<(string Channel, JsonObject Payload)> Said
    {
        get
        {
            var said = Requested(BusChannels.JobReportProgress.Name, BusChannels.JobCheckpoint.Name, BusOperations.JobSettle.Request.Name);
            Assert.All(said, one => Assert.Null(one.Frame.Scope));
            return [.. said.Select(one => (one.Channel, one.Payload))];
        }
    }

    /// <summary>Each end said so far.</summary>
    internal IReadOnlyList<JsonObject> Ends => Sent(BusOperations.JobSettle.Request.Name);

    /// <summary>Holds that so many lists of workers and claims were sent.</summary>
    internal void Counts(int lists, int claims) => Assert.Equal((lists, claims),
        (Requested(BusOperations.JobRegisterWorkers.Request.Name).Count, Requested(BusOperations.JobClaim.Request.Name).Count));

    // The clock and the stream.

    internal async Task SettleAsync()
    {
        await context.DrainAsync();
        context.ThrowIfEscaped();
    }

    internal async Task PassAsync(double ms)
    {
        await SettleAsync();
        var target = clock.GetTimestamp() + TimeSpan.FromMilliseconds(ms).Ticks;
        while (clock.FireNext(target)) await SettleAsync();
        await SettleAsync();
    }

    /// <summary>Lets <paramref name="ms"/> pass in which nothing wakes, and then wakes what was due.</summary>
    internal async Task SleepAsync(double ms)
    {
        await SettleAsync();
        clock.Skip(clock.GetTimestamp() + TimeSpan.FromMilliseconds(ms).Ticks);
        await PassAsync(0);
    }

    /// <summary>What <paramref name="coming"/> gives, the clock passing until it does, within an hour.</summary>
    internal async Task<T> CameAsync<T>(Task<T> coming)
    {
        await UntilAsync(coming);
        return await coming;
    }

    internal async Task CameAsync(Task coming)
    {
        await UntilAsync(coming);
        await coming;
    }

    private async Task UntilAsync(Task coming)
    {
        await SettleAsync();
        var limit = clock.GetTimestamp() + TimeSpan.FromHours(1).Ticks;
        while (!coming.IsCompleted && clock.FireNext(limit)) await SettleAsync();
        Assert.True(coming.IsCompleted, "Nothing came within an hour.");
    }

    internal async Task OpenAsync()
    {
        isUp = true;
        // Equal jitter over ZeroRandom waits half of it.
        await PassAsync(ReconnectMs / 2);
        Assert.Equal(ConnectionState.Open, Client.State);
    }

    /// <summary>Drops the stream, which stays down until it is opened.</summary>
    internal async Task DropAsync()
    {
        isUp = false;
        Gateway.DropStream();
        await SettleAsync();
        Assert.Equal(ConnectionState.Reconnecting, Client.State);
    }

    internal async Task ReopenAsync()
    {
        await DropAsync();
        await OpenAsync();
    }

    // A worker's claims.

    /// <summary>The mark job <paramref name="claims"/> hand out next.</summary>
    internal async Task<HeldMarkJob> JobAsync(Claims claims) => Assert.IsType<HeldMarkJob>(await CameAsync(claims.NextAsync()));

    /// <summary>The value <paramref name="values"/> gives next.</summary>
    internal async Task<T> NextAsync<T>(IAsyncEnumerator<T> values)
    {
        Assert.True(await CameAsync(Spawning.AsTask(values.MoveNextAsync())), "They have ended.");
        return values.Current;
    }

    /// <summary>All that <paramref name="values"/> give until they end.</summary>
    internal async Task<IReadOnlyList<T>> AllAsync<T>(IAsyncEnumerable<T> values)
    {
        var all = new List<T>();
        await using var reader = values.GetAsyncEnumerator();
        while (await CameAsync(Spawning.AsTask(reader.MoveNextAsync()))) all.Add(reader.Current);
        return all;
    }

    internal static MarkJobResult Found(long found) => new MarkJobResult.MarkJobDone(new MarkJobDone { Found = found });

    /// <summary>Completes <paramref name="job"/>, which found nothing; its end is accepted.</summary>
    internal Task<Job> FinishAsync(HeldMarkJob job) => TakenAsync(job.CompleteAsync(Found(0)));

    /// <summary>The job as it is after an end that is answered, and accepted.</summary>
    internal async Task<Job> TakenAsync(Task<JobReply> ending)
    {
        var reply = await CameAsync(ending);
        Assert.True(reply.Accepted, "The end was not accepted.");
        return reply.Job;
    }

    public void Dispose()
    {
        if (disposed) return;
        disposed = true;
        Client.Dispose();
        http.Dispose();
        Gateway.Dispose();
    }

    /// <summary>Notes what is sent before the gateway has it, and answers in its place where the test says so.</summary>
    private sealed class Tap(QueueWorld world) : DelegatingHandler(world.Gateway)
    {
        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            var path = request.RequestUri?.AbsolutePath;
            if (path == GatewayRoute.SubscribeToBus.Path)
            {
                if (!world.isUp) return Refused(HttpStatusCode.ServiceUnavailable);
                world.RepliesAwaited = (await ReadAsync<BusSubscribeRequest>(request, cancellationToken)).PendingReplies
                    ?? throw new InvalidOperationException("The subscription does not say which replies are awaited.");
            }
            if (path == GatewayRoute.EmitOnBus.Path)
            {
                var frame = await ReadAsync<BusEmitRequest>(request, cancellationToken);
                world.emitted.Add(new(frame, request.Headers.TryGetValues("traceparent", out var traces) ? traces.Single() : null));
                if (world.refusedBy.Remove(frame.Channel, out var status)) return Refused(status);
                // An emit is taken at once, however late its reply comes on the stream.
                var relayed = base.SendAsync(request, CancellationToken.None);
                return relayed.IsCompleted ? await relayed
                    : new HttpResponseMessage(HttpStatusCode.Accepted) { Content = JsonContent.Create(new BusEmitAccepted { Subscribers = 1 }) };
            }
            return await base.SendAsync(request, cancellationToken);
        }

        private static async Task<T> ReadAsync<T>(HttpRequestMessage request, CancellationToken cancellation) where T : class =>
            JsonSerializer.Deserialize<T>(await (request.Content ?? throw new InvalidOperationException("No body")).ReadAsStringAsync(cancellation))
            ?? throw new InvalidOperationException("No " + typeof(T).Name + ".");

        private static HttpResponseMessage Refused(HttpStatusCode status) => new(status) { Content = new StringContent("{}") };
    }
}
