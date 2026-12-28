using System.Diagnostics;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Protocol;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>Each job has a trace of its own (WORKER-CONTRACT T1); and the worker suite's jobs of each kind.</summary>
public sealed partial class WorkerTests
{
    /// <summary>The trace a claim's reply arrives in.</summary>
    private static readonly TraceCarrier ReplysTrace = new() { Traceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01", Tracestate = "vendor=value" };

    private static readonly string[] EveryMessage = ["job:report-progress", "job:checkpoint", Commit, Settle];

    /// <summary>A span of a trace of its own, whose ids are <paramref name="digit"/>'s, current until it is disposed.</summary>
    private static Activity InAnotherSpan(char digit) =>
        new Activity("elsewhere").SetParentId("00-" + new string(digit, 32) + "-" + new string(digit, 16) + "-01").Start();

    private static string TraceOf(IHeldJob job) => job.Trace.TraceId.ToHexString();

    private static string? TraceIn(TraceCarrier carrier) => carrier.Traceparent.Split('-')[1];

    private static IEnumerable<string?> MadeIn(QueueWorld world, string channel) => world.Requested(channel).Select(sent => sent.TraceId);

    /// <summary>Sends each of <see cref="EveryMessage"/> for <paramref name="job"/>.</summary>
    private static async Task SendEverythingAsync(QueueWorld world, HeldMarkJob job)
    {
        await world.CameAsync(job.ProgressAsync(new JobProgress { Percentage = 50 }));
        await world.CameAsync(job.CheckpointAsync(new JobCheckpoint { CompletedUnits = ["Person"] }));
        await world.CameAsync(job.CommitAsync(job.ResourceId, Batch("ann-1")));
        await world.TakenAsync(job.CompleteAsync(QueueWorld.Found(1)));
    }

    [Fact]
    public Task AClaimAndAListAreMadeInNoTraceWhateverSpanTheyFollow() => QueueWorld.PlayAsync(async world =>
    {
        var claims = ClaimsOf(world, Marking("tagging"));
        Task<IHeldJob?> coming;
        using (InAnotherSpan('6')) coming = claims.NextAsync();
        await world.SettleAsync();
        foreach (var id in new[] { "job-1", "job-2", "job-3" }) world.Offer(Jobs.Running(id, Jobs.ToTag));
        world.Announce(Jobs.Waiting("tagging"));
        foreach (var (digit, end) in new (char, Func<HeldMarkJob, Task<JobReply>>)[]
        {
            ('7', job => job.CompleteAsync(QueueWorld.Found(0))), ('8', job => job.FailAsync("kaboom")), ('9', job => job.ReleaseAsync()),
        })
        {
            var job = Assert.IsType<HeldMarkJob>(await world.CameAsync(coming));
            using (InAnotherSpan(digit))
            {
                await world.TakenAsync(end(job));
                coming = claims.NextAsync();
            }
        }
        await world.SettleAsync();
        // The first, the one the announcement woke, and one after each end.
        Assert.Equal([null, null, null, null, null], MadeIn(world, Claim));
        Assert.Equal([null], MadeIn(world, Register));
    });

    // The first claim's own answer is lost on the wire, and the test answers it by hand.
    [Fact]
    public Task AHeldJobStatesTheTraceItsReplyArrivedInAndOneOfItsOwnWhenItArrivedInNone() => QueueWorld.PlayAsync(async world =>
    {
        var claims = ClaimsOf(world, AnyJob);
        var coming = claims.NextAsync();
        await world.SettleAsync();
        world.AnswerFirstClaim(Jobs.Running("job-1", Jobs.ToHighlight), ReplysTrace);
        var first = Assert.IsType<HeldMarkJob>(await world.CameAsync(coming));
        Assert.True(ActivityContext.TryParse(ReplysTrace.Traceparent, ReplysTrace.Tracestate, isRemote: true, out var arrivedIn));
        Assert.Equal(arrivedIn, first.Trace);

        world.Offer(Jobs.Highlighting("job-2", "job-3"));
        var own = new List<string?> { TraceIn(ReplysTrace), new('7', 32) };
        using (InAnotherSpan('7')) await world.FinishAsync(first);
        for (var arrivedInNone = 0; arrivedInNone < 2; arrivedInNone++)
        {
            var job = await world.JobAsync(claims);
            Assert.NotEqual(default, job.Trace.TraceId);
            Assert.NotEqual(default, job.Trace.SpanId);
            // Unsampled where no tracer is installed.
            Assert.Equal((ActivityTraceFlags.None, null), (job.Trace.TraceFlags, job.Trace.TraceState));
            own.Add(TraceOf(job));
            await world.FinishAsync(job);
        }
        Assert.Equal(own.Count, own.Distinct().Count());
    }, QueueWorld.FirstClaimUnanswered);

    // The fresh trace of a job whose reply carried none is the one the reply's bus.recv span began, in no other, when the
    // tracing the process installed records that span (the sampled flag, 01; the tracer may set others, as .NET's does its
    // random trace id's 02). With nothing listening, or a sampler that drops the span, it is a trace of the job's own, written
    // unsampled, -00: the dropped span's ids are handed on to nothing.
    [Theory]
    [InlineData(null, false)]
    [InlineData(ActivitySamplingResult.AllDataAndRecorded, true)]
    [InlineData(ActivitySamplingResult.PropagationData, false)]
    public async Task AFreshJobTraceIsRecordedAsTheInstalledSamplerDecides(ActivitySamplingResult? decision, bool recorded)
    {
        var received = TelemetrySpans.BusRecv.Replace(TelemetrySpans.Channel, BusOperations.JobClaim.Result.Name, StringComparison.Ordinal);
        var begun = new List<ActivityContext>();
        using var listener = decision is { } sampled
            ? new ActivityListener
            {
                ShouldListenTo = source => source.Name == "xynolog",
                Sample = (ref ActivityCreationOptions<ActivityContext> options) =>
                    options.Name == received && options.Parent == default ? sampled : ActivitySamplingResult.None,
                ActivityStarted = activity => { lock (begun) begun.Add(activity.Context); },
            }
            : null;
        if (listener is not null) ActivitySource.AddActivityListener(listener);
        await QueueWorld.PlayAsync(async world =>
        {
            world.Offer(Jobs.Highlighting("job-1"));
            var job = await world.JobAsync(ClaimsOf(world, AnyJob));
            await world.FinishAsync(job);
            var traceparent = Assert.Single(world.Requested(Settle)).Traceparent?.Split('-') ?? throw new InvalidOperationException("The end was said in no trace.");

            Assert.Equal(TraceOf(job), traceparent[1]);
            Assert.NotEqual(default, job.Trace.TraceId);
            var flags = Convert.ToByte(traceparent[3], 16);
            Assert.Equal((byte)job.Trace.TraceFlags, flags);
            Assert.Equal(recorded, (flags & (byte)ActivityTraceFlags.Recorded) != 0);
            if (!recorded) Assert.Equal("00", traceparent[3]);
            lock (begun)
            {
                Assert.Equal(listener is not null, begun.Count > 0);
                if (recorded) Assert.Contains(job.Trace, begun);
                else Assert.DoesNotContain(begun, context => context.TraceId == job.Trace.TraceId);
            }
        });
    }

    // What a job sends from code in no trace, or in a span of another, is sent in the job's, each sending of a commit among it.
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public Task WhatAJobSendsIsSentInItsOwnTraceWhateverItsCodeIsIn(bool elsewhere) => QueueWorld.PlayAsync(async world =>
    {
        world.Refuse(Commit, QueueWorld.NobodyAnswers(Commit));
        var (_, job) = await CommittingAsync(world);
        using (elsewhere ? InAnotherSpan('9') : null) await SendEverythingAsync(world, job);
        Assert.Equal(["job:report-progress", "job:checkpoint", Commit, Commit, Settle], world.Requested(EveryMessage).Select(sent => sent.Channel));
        Assert.All(world.Requested(EveryMessage), sent => Assert.Equal(TraceOf(job), sent.TraceId));
    });

    [Fact]
    public Task AJobFailedOrReleasedFromCodeInAnotherTraceIsEndedInItsOwn() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2"));
        var claims = ClaimsOf(world, AnyJob);
        var failed = await world.JobAsync(claims);
        using (InAnotherSpan('8')) await world.TakenAsync(failed.FailAsync("kaboom"));
        var released = await world.JobAsync(claims);
        using (InAnotherSpan('9')) await world.TakenAsync(released.ReleaseAsync());
        Assert.Equal([TraceOf(failed), TraceOf(released)], MadeIn(world, Settle));
    });

    // What a job sends from inside the span its worker's code opened for it, in the job's trace, is sent in that span: the
    // worker's own spans for the job nest.
    [Fact]
    public Task WhatAJobSendsFromASpanOfItsOwnTraceIsSentInThatSpan() => QueueWorld.PlayAsync(async world =>
    {
        var (_, job) = await CommittingAsync(world);
        using var span = new Activity("job:mark").SetParentId(job.Trace.TraceId, job.Trace.SpanId, ActivityTraceFlags.Recorded).Start();
        await SendEverythingAsync(world, job);
        Assert.Equal(EveryMessage, world.Requested(EveryMessage).Select(sent => sent.Channel));
        Assert.All(world.Requested(EveryMessage), sent => Assert.Equal(span.Id, sent.Traceparent));
    });

    // What the worker itself says of a job is said in the job's trace, whether its reply arrived in one or not: that its params
    // cannot be read, that its code let go of it, and that it is given back, whatever trace the code that stops it is in.
    [Theory]
    [InlineData("its params cannot be read", false)]
    [InlineData("its params cannot be read", true)]
    [InlineData("its code lets go of it", false)]
    [InlineData("its code lets go of it", true)]
    [InlineData("its worker stops", false)]
    [InlineData("its worker stops", true)]
    public Task WhatIsSaidOfAJobByItsWorkerIsSaidInTheJobsTrace(string why, bool arrivesInOne) => QueueWorld.PlayAsync(async world =>
    {
        var isRead = why != "its params cannot be read";
        var claims = ClaimsOf(world, AnyJob);
        var coming = claims.NextAsync();
        await world.SettleAsync();
        world.AnswerFirstClaim(Jobs.Running("job-1", isRead ? Jobs.ToHighlight : Jobs.ToHighlight.With(new { density = "many" })), arrivesInOne ? ReplysTrace : null);
        var own = arrivesInOne ? TraceIn(ReplysTrace) : null;
        if (isRead)
        {
            var job = Assert.IsType<HeldMarkJob>(await world.CameAsync(coming));
            own ??= TraceOf(job);
            using (InAnotherSpan('5'))
            {
                if (why == "its worker stops") await world.CameAsync(claims.StopAsync());
                else job.Dispose();
            }
        }
        await world.SettleAsync();
        var made = Assert.Single(MadeIn(world, Settle));
        Assert.NotNull(made);
        if (own is not null) Assert.Equal(own, made);
        Assert.NotEqual(new string('5', 32), made);
    }, QueueWorld.FirstClaimUnanswered);

    [Fact]
    public Task TwoJobsWhoseParamsCannotBeReadAreTwoTraces() => QueueWorld.PlayAsync(async world =>
    {
        foreach (var id in new[] { "job-1", "job-2" }) world.Offer(Jobs.Running(id, Jobs.ToHighlight.With(new { density = "many" })));
        world.Offer(Jobs.Highlighting("job-3"));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        var traces = MadeIn(world, Settle).Append(TraceOf(job)).ToArray();
        Assert.All(traces, Assert.NotNull);
        Assert.Equal(3, traces.Distinct().Count());
        await world.FinishAsync(job);
    });

    [Fact]
    public Task HowAJobStandsIsAskedInTheJobsTrace() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        world.AnnounceUnreadably();
        await world.SettleAsync();
        Assert.Equal([TraceOf(job)], MadeIn(world, Status));
        await world.FinishAsync(job);
    });

    // The cases of the worker suite whose worker does a job of each kind to its end: a mark job, and a yield job of a resource
    // and of a text. Each is read here and run as its worker driver runs it, over a stand-in that keeps the answers: a held job
    // is described by its params as its verb's schema reads them, without the resource the dispatcher adds (WORKER-CONTRACT R3),
    // and says on the wire what the case states.
    [Theory]
    [InlineData("lifecycle", typeof(HighlightingJobParams))]
    [InlineData("resource-job", typeof(GenerationJobParams))]
    [InlineData("text-job", typeof(AnchoredTextJobParams))]
    public Task AJobOfEachKindIsDescribedAndDoneAsItsCaseStates(string name, Type described) => QueueWorld.PlayAsync(async world =>
    {
        var stated = JsonSerializer.SerializeToNode(ProtocolData.WorkerSuite(ProtocolTree.Root).Single(found => found.Name == name).Json)
            ?? throw new InvalidOperationException(name + " states nothing.");
        // What the suite binds before a case begins, and the worker's id.
        var names = new Dictionary<string, string> { ["r1"] = "res-1", ["client"] = Jobs.AskedBy, ["worker"] = "a-worker" };
        JsonNode? Bound(JsonNode? node) => node switch
        {
            JsonObject { Count: 1 } bound when bound["$var"] is JsonValue variable => names[variable.GetValue<string>()],
            JsonObject members => new JsonObject(members.Select(member => KeyValuePair.Create(member.Key, Bound(member.Value)))),
            JsonArray items => new JsonArray([.. items.Select(Bound)]),
            _ => node?.DeepClone(),
        };

        Claims? claims = null;
        IHeldJob? held = null;
        IHeldJob Job() => held ?? throw new InvalidOperationException(name + " hands no job over first.");
        var said = new List<(string, JsonObject)>();
        var isDescribed = false;
        foreach (var step in (stated["steps"] ?? throw new InvalidOperationException(name + " has no steps.")).AsArray().OfType<JsonObject>())
        {
            var with = step["with"] as JsonObject ?? [];
            if (step["backend"]?.GetValue<string>() == "emit" && Jobs.Text(with, "channel") == BusOperations.JobClaim.Result.Name)
            {
                world.Queue.Offered.Enqueue(Js.Of(Bound(with["payload"]?["response"])));
                held = await world.CameAsync((claims ?? throw new InvalidOperationException(name + " claims nothing first.")).NextAsync());
            }
            switch (step["driver"]?.GetValue<string>())
            {
                case "claim": claims = ClaimsOf(world, Js.Read<JobFilter[]>(Bound(with["accepts"]))); break;
                case "progress": await world.CameAsync(Job().ProgressAsync(Js.Read<JobProgress>(with))); break;
                case "checkpoint": await world.CameAsync(Job().CheckpointAsync(Js.Read<JobCheckpoint>(with))); break;
                case "fail": await world.TakenAsync(Job().FailAsync(Jobs.Text(with, "error"), Js.Read<JobFailure>(with.Without("error")))); break;
                case "complete":
                    var instrument = with["instrument"] is { } used ? Js.Read<Instrument[]>(used) : null;
                    await world.TakenAsync(Job() switch
                    {
                        HeldMarkJob marking => marking.CompleteAsync(Js.Read<MarkJobResult>(with["result"]), instrument),
                        HeldYieldJob yielding => yielding.CompleteAsync(Js.Read<YieldJobResult>(with["result"]), instrument),
                        var other => throw new InvalidOperationException("Held as neither verb's: " + other),
                    });
                    break;
            }
            if (step["claimed"] is { } claimed)
            {
                isDescribed = true;
                var written = Job() switch
                {
                    HeldMarkJob marking => Js.Of(marking.Description),
                    HeldYieldJob yielding => Js.Of(yielding.Description),
                    var other => throw new InvalidOperationException("Held as neither verb's: " + other),
                };
                Js.Same(Bound(claimed["description"]), written);
                Assert.Equal(described, Job() switch
                {
                    HeldMarkJob { Description: MarkJobParams.HighlightingJobParams(var asked) } => asked.GetType(),
                    HeldYieldJob { Description: YieldJobParams.GenerationJobParams(var asked) } => asked.GetType(),
                    HeldYieldJob { Description: YieldJobParams.AnchoredTextJobParams(var asked) } => asked.GetType(),
                    var other => other.GetType(),
                });
            }
            // What the job says is its payload: the body's other members are bound as the wire carries them, which no job decides.
            if (step["wire"] is not null && step["body"] is JsonObject body && body["channel"]?.GetValue<string>() is "job:report-progress" or "job:checkpoint" or Settle)
                said.Add((Jobs.Text(body, "channel"), Js.Of(Bound(body["payload"]))));
        }
        Assert.True(isDescribed);
        Assert.InRange(said.Count, 2, int.MaxValue);
        Js.Same(said.Select(one => new { channel = one.Item1, payload = one.Item2 }), world.Said.Select(one => new { channel = one.Channel, payload = one.Payload }));
    });
}
