using System.Net;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.Serialization;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>A held job commits for itself (WORKER-CONTRACT § Committing annotations: A1, A4, A5; and L9), and shows that it is
/// worked on (V1, V2).</summary>
public sealed partial class WorkerTests
{
    private const int EachMs = 60;
    private const int AgainMs = 25;

    private static readonly ResourceId Elsewhere = ResourceId.Parse("res-new");

    /// <summary>Claims whose commits are quick, and the one job they hold.</summary>
    private static async Task<(Claims Claims, HeldMarkJob Job)> CommittingAsync(QueueWorld world, int againMs = AgainMs)
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = world.Client.Job.Claim(new Worker(AnyJob), new ClaimOptions { MarkCommitTimeoutMs = EachMs, MarkCommitAgainMs = againMs });
        return (claims, await world.JobAsync(claims));
    }

    private static Task CommitOneAsync(HeldMarkJob job, CancellationToken cancellation = default) =>
        job.CommitAsync(job.ResourceId, Batch("ann-1"), cancellation: cancellation);

    [Fact]
    public void AWorkerThatCommitsNamesTheRepliesOfACommitInItsStream() =>
        Assert.Equal(BusRegistry.ReplyChannelsFor(Commit), WorkerRules.JobCommitChannels);

    [Fact]
    public Task ACommitCitesTheJobAndIsOverWhenTheRecordAcknowledgesItAndNotBefore() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        var began = world.NowMs;
        // A job commits on more than one resource: here, on one that is not its own.
        await world.CameAsync(job.CommitAsync(Elsewhere, Batch("ann-1", "ann-2")));
        Assert.Equal(50, world.NowMs - began);
        var sent = Assert.Single(world.Requested(Commit));
        Assert.NotNull(sent.Frame.CorrelationId);
        Js.Same(new { resourceId = "res-new", annotations = new[] { AnAnnotation("ann-1"), AnAnnotation("ann-2") }, jobId = "job-1", attempt = 1 }, sent.Payload);
        await world.FinishAsync(job);
    }, new FaultAction.Deliver(), new FaultAction.Delay(TimeSpan.FromMilliseconds(50)));

    [Fact]
    public Task ABatchOfNoAnnotationsIsNoCommit() => QueueWorld.PlayAsync(async world =>
    {
        var (_, job) = await CommittingAsync(world);
        await world.CameAsync(job.CommitAsync(job.ResourceId, []));
        Assert.Empty(world.Sent(Commit));
    });

    // WORKER-CONTRACT A5: the batch sent again is the one the commit was called with, whatever its caller does with its lists.
    [Fact]
    public Task ACommitNobodyAnswersIsSentAgainAtOnceAsARequestOfItsOwn() => QueueWorld.PlayAsync(async world =>
    {
        var (_, job) = await CommittingAsync(world);
        var annotations = Batch("ann-1", "ann-2").ToList();
        var instrument = Used("a").ToList();
        var began = world.NowMs;
        var committing = job.CommitAsync(Elsewhere, annotations, instrument);
        await world.SettleAsync();
        annotations.Clear();
        instrument.Clear();
        await world.CameAsync(committing);
        Assert.Equal(EachMs, world.NowMs - began);
        var sent = world.Requested(Commit);
        Assert.Equal(2, sent.Count);
        Js.Same(sent[0].Payload, sent[1].Payload);
        Js.Same(new[] { AnAnnotation("ann-1"), AnAnnotation("ann-2") }, sent[1].Payload["annotations"]);
        Assert.NotEqual(sent[0].Frame.CorrelationId, sent[1].Frame.CorrelationId);
    }, new FaultAction.Deliver(), new FaultAction.DropReply());

    [Fact]
    public Task ACommitNobodyEverAnswersFailsAsItsSecondSendingDid() => QueueWorld.PlayAsync(async world =>
    {
        var (_, job) = await CommittingAsync(world);
        var began = world.NowMs;
        Assert.Equal(BusRequestErrorCode.Timeout, (await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(CommitOneAsync(job)))).Code);
        Assert.Equal((2 * EachMs, 2), (world.NowMs - began, world.Sent(Commit).Count));
    }, new FaultAction.Deliver(), new FaultAction.DropReply(), new FaultAction.DropReply());

    // An answer that cannot be read is no yes, and no refusal either.
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    public Task ACommitAnsweredWithWhatCannotBeReadIsSentAgainOnce(int unread) => QueueWorld.PlayAsync(async world =>
    {
        world.Gateway.QueueReplies(Commit, [.. Enumerable.Repeat<JsonElement?>(Js.Element(new { }), unread)]);
        var (_, job) = await CommittingAsync(world);
        var began = world.NowMs;
        if (unread == 1) await world.CameAsync(CommitOneAsync(job));
        else Assert.Equal(TransportErrorCode.Error, (await Assert.ThrowsAsync<TransportError>(() => world.CameAsync(CommitOneAsync(job)))).Code);
        Assert.Equal((AgainMs, 2), (world.NowMs - began, world.Sent(Commit).Count));
    });

    /// <summary>The codes a failure may state: each the wire lists, one from a later peer, and none.</summary>
    public static TheoryData<string?> StatedCodes =>
        [.. Enum.GetValues<CommandErrorCode>().Select(WireEnumConverter<CommandErrorCode>.Wire), "not-a-code-yet", null];

    [Theory]
    [MemberData(nameof(StatedCodes))]
    public Task ACommitAnsweredWithAFailureIsSentAgainExactlyWhenTheFollowRuleNamesItsCode(string? stated) => QueueWorld.PlayAsync(async world =>
    {
        CommandErrorCode? listed = null;
        foreach (var code in Enum.GetValues<CommandErrorCode>())
            if (WireEnumConverter<CommandErrorCode>.Wire(code) == stated) listed = code;
        var expected = FailureCodes.Of(listed);

        var refusal = Js.Of(new { message = "refused" });
        if (stated is not null) refusal["code"] = stated;
        world.Refuse(Commit, refusal);
        var (_, job) = await CommittingAsync(world);
        if (ProtocolFacts.RetryFollow(RequestFailureCode.OfBusRequest(expected)))
        {
            await world.CameAsync(CommitOneAsync(job));
            Assert.Equal(2, world.Sent(Commit).Count);
            return;
        }
        var refused = await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(CommitOneAsync(job)));
        Assert.Equal((expected, "refused"), (refused.Code, refused.Message));
        await world.PassAsync(3 * EachMs);
        Assert.Single(world.Sent(Commit));
    });

    // One status for each code a refused emit fails with.
    [Theory]
    [InlineData(HttpStatusCode.BadRequest)]
    [InlineData(HttpStatusCode.Unauthorized)]
    [InlineData(HttpStatusCode.Forbidden)]
    [InlineData(HttpStatusCode.NotFound)]
    [InlineData(HttpStatusCode.Conflict)]
    [InlineData(HttpStatusCode.UnprocessableEntity)]
    [InlineData(HttpStatusCode.TooManyRequests)]
    [InlineData(HttpStatusCode.InternalServerError)]
    public Task ACommitTheGatewayDoesNotTakeIsSentAgainExactlyWhenTheFollowRuleNamesItsCode(HttpStatusCode status) => QueueWorld.PlayAsync(async world =>
    {
        var expected = TransportErrorCode.Of((int)status);
        world.GatewayRefuses(Commit, status);
        var (_, job) = await CommittingAsync(world);
        var isSentAgain = ProtocolFacts.RetryFollow(RequestFailureCode.OfTransport(expected));
        if (isSentAgain) await world.CameAsync(CommitOneAsync(job));
        else Assert.Equal(expected, (await Assert.ThrowsAsync<TransportError>(() => world.CameAsync(CommitOneAsync(job)))).Code);
        Assert.Equal(isSentAgain ? 2 : 1, world.Sent(Commit).Count);
    });

    // A commit has 120 ms. Sent again after 25, it is sent at 0, 25, 50, 75 and 100, and is over at once then; after 120, its
    // second sending would begin at the end of its time.
    [Theory]
    [InlineData(AgainMs, 5)]
    [InlineData(2 * EachMs, 1)]
    public Task ACommitIsOverAtOnceWhenItsNextSendingWouldBeginAfterItsTime(int againMs, int sendings) => QueueWorld.PlayAsync(async world =>
    {
        world.Refuse(Commit, [.. Enumerable.Repeat(QueueWorld.NobodyAnswers(Commit), 10)]);
        var (_, job) = await CommittingAsync(world, againMs);
        var began = world.NowMs;
        Assert.Equal(BusRequestErrorCode.PeerUnavailable, (await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(CommitOneAsync(job)))).Code);
        Assert.Equal(((sendings - 1) * againMs, sendings), (world.NowMs - began, world.Sent(Commit).Count));
    });

    // A wait can end late, as on a machine that slept.
    [Fact]
    public Task ACommitWhoseWaitEndsAfterItsTimeIsNotSentAgain() => QueueWorld.PlayAsync(async world =>
    {
        world.Refuse(Commit, QueueWorld.NobodyAnswers(Commit));
        var (_, job) = await CommittingAsync(world);
        var committing = CommitOneAsync(job);
        await world.SleepAsync(2 * EachMs);
        Assert.Equal(BusRequestErrorCode.PeerUnavailable, (await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(committing))).Code);
        Assert.Single(world.Sent(Commit));
    });

    // The fourth is sent at 75 of its 120 ms, and is given what is left.
    [Fact]
    public Task ASendingWaitsNoLongerThanItsCommitsTime() => QueueWorld.PlayAsync(async world =>
    {
        world.Refuse(Commit, [.. Enumerable.Repeat(QueueWorld.NobodyAnswers(Commit), 3)]);
        var (_, job) = await CommittingAsync(world);
        var began = world.NowMs;
        Assert.Equal(BusRequestErrorCode.Timeout, (await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(CommitOneAsync(job)))).Code);
        Assert.Equal((2 * EachMs, 4), (world.NowMs - began, world.Sent(Commit).Count));
    }, new FaultAction.Deliver(), new FaultAction.Deliver(), new FaultAction.Deliver(), new FaultAction.Deliver(), new FaultAction.DropReply());

    // WORKER-CONTRACT L9: what ends a commit that waits, for its answer or between two sendings, does not wait with it, and
    // nothing more is sent.
    [Theory]
    [InlineData("completed", false)]
    [InlineData("completed", true)]
    [InlineData("failed", false)]
    [InlineData("failed", true)]
    [InlineData("released", false)]
    [InlineData("released", true)]
    [InlineData("stopped", false)]
    [InlineData("stopped", true)]
    [InlineData("abandoned", false)]
    [InlineData("abandoned", true)]
    public Task ACommitThatWaitsIsEndedByTheEndOfItsAttemptByAStopOrByItsCaller(string by, bool betweenSendings) => QueueWorld.PlayAsync(async world =>
    {
        if (betweenSendings) world.Refuse(Commit, QueueWorld.NobodyAnswers(Commit));
        var (claims, job) = await CommittingAsync(world);
        using var caller = new CancellationTokenSource();
        var began = world.NowMs;
        var committing = CommitOneAsync(job, caller.Token);
        await world.PassAsync(10);
        switch (by)
        {
            case "completed": await world.FinishAsync(job); break;
            case "failed": await world.TakenAsync(job.FailAsync("the work failed")); break;
            case "released": await world.TakenAsync(job.ReleaseAsync()); break;
            case "stopped": await world.CameAsync(claims.StopAsync()); break;
            case "abandoned": caller.Cancel(); break;
            default: throw new InvalidOperationException("Nothing ends a commit as " + by + ".");
        }

        if (by == "abandoned") await Assert.ThrowsAnyAsync<OperationCanceledException>(() => world.CameAsync(committing));
        else Assert.Equal(BusRequestErrorCode.Closed, (await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(committing))).Code);
        Assert.Equal(10, world.NowMs - began);
        await world.PassAsync(3 * EachMs);
        Assert.Single(world.Sent(Commit));
        Assert.Equal(by switch { "abandoned" => [], "stopped" => ["released"], _ => [by] }, world.Ends.Select(end => Jobs.Text(end, "outcome")));
    }, new FaultAction.Deliver(), betweenSendings ? new FaultAction.Deliver() : new FaultAction.DropReply());

    // WORKER-CONTRACT L9, X1: the work is told of a stop, and the commit goes on.
    [Fact]
    public Task AStopAskedOfAJobEndsNoCommit() => QueueWorld.PlayAsync(async world =>
    {
        var (_, job) = await CommittingAsync(world);
        var committing = CommitOneAsync(job);
        await world.SettleAsync();
        world.Announce(JobOne(3).With(Jobs.StopAsked));
        await world.SettleAsync();
        Assert.True(job.Cancelled.IsCancellationRequested);
        await world.CameAsync(committing);
        Assert.Equal(2, world.Sent(Commit).Count);
    }, new FaultAction.Deliver(), new FaultAction.DropReply());

    // A worker that never commits names nothing more in its stream.
    [Fact]
    public Task ACommitOverAStreamThatNamesNoReplyToItIsNotSent() => QueueWorld.PlayAsync(WorkerRules.JobClaimChannels, [], async world =>
    {
        var (_, job) = await CommittingAsync(world);
        Assert.Equal(BusRequestErrorCode.Unsubscribed, (await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(CommitOneAsync(job)))).Code);
        Assert.Empty(world.Sent(Commit));
        await world.FinishAsync(job);
    });

    // What a worker can say of itself, and a job that shows no activity.

    [Fact]
    public Task VitalsSayWhatTheWorkerHeardHoldsAndHasDone() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = ClaimsOf(world, AnyJob);
        Assert.Equal(new WorkerVitals { LastQueuedEventAt = null, LastClaimAt = null, LastFinishedAt = null, LastActivityAt = null, ActiveJob = null, JobsCompleted = 0 }, claims.Vitals());
        var job = await world.JobAsync(claims);
        const string claimed = "2026-01-01T00:01:00.500Z";
        Assert.Equal(new WorkerVitals
        {
            LastQueuedEventAt = null,
            LastClaimAt = claimed,
            LastFinishedAt = null,
            LastActivityAt = claimed,
            ActiveJob = new WorkerActiveJob { JobId = job.JobId, Type = JobType.Mark, Since = claimed },
            JobsCompleted = 0,
        }, claims.Vitals());

        // Every announcement of a job that waits is stamped, and no other is.
        await world.PassAsync(1_000);
        world.Announce(JobOne(3));
        await world.SettleAsync();
        Assert.Null(claims.Vitals().LastQueuedEventAt);
        world.Announce(Jobs.Waiting("tagging"));
        await world.SettleAsync();
        Assert.Equal("2026-01-01T00:01:01.500Z", claims.Vitals().LastQueuedEventAt);

        await world.PassAsync(1_000);
        await world.CameAsync(job.ProgressAsync(new JobProgress { Percentage = 5 }));
        Assert.Equal("2026-01-01T00:01:02.500Z", claims.Vitals().LastActivityAt);
        await world.PassAsync(1_000);
        await world.FinishAsync(job);
        const string finished = "2026-01-01T00:01:03.500Z";
        Assert.Equal(new WorkerVitals
        {
            LastQueuedEventAt = "2026-01-01T00:01:01.500Z",
            LastClaimAt = claimed,
            LastFinishedAt = finished,
            LastActivityAt = finished,
            ActiveJob = null,
            JobsCompleted = 1,
        }, claims.Vitals());

        // A failure stamps the finish and counts no completion.
        world.Offer(Jobs.Highlighting("job-2"));
        world.Announce(Jobs.Waiting("highlighting"));
        var second = await world.JobAsync(claims);
        await world.PassAsync(1_000);
        await world.TakenAsync(second.FailAsync("kaboom"));
        Assert.Equal((1L, "2026-01-01T00:01:04.500Z"), (claims.Vitals().JobsCompleted, claims.Vitals().LastFinishedAt));
    });

    /// <summary>Claims that look for a stall every tenth of a second, and find one after four.</summary>
    private static Claims QuickClaims(QueueWorld world) =>
        world.Client.Job.Claim(new Worker(AnyJob), new ClaimOptions { HeldJobStallMs = 400, HeldJobStallCheckMs = 100 });

    /// <summary>Holds <paramref name="job"/> past the stall's threshold and the next look after it, then completes it.</summary>
    private static async Task HoldSilentAsync(QueueWorld world, HeldMarkJob job)
    {
        await world.PassAsync(600);
        await world.FinishAsync(job);
    }

    // WORKER-CONTRACT V2: a job that reports, or keeps committing, shows that it is worked on.
    [Fact]
    public Task AHeldJobThatShowsNoActivityIsStalledAndOneThatReportsOrCommitsIsNot() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2", "job-3", "job-4"));
        var claims = QuickClaims(world);
        foreach (var act in new Func<HeldMarkJob, int, Task>[]
        {
            (job, step) => job.ProgressAsync(new JobProgress { Percentage = step }),
            (job, step) => job.CheckpointAsync(new JobCheckpoint { CompletedUnits = ["unit " + step] }),
            (job, step) => job.CommitAsync(job.ResourceId, Batch("ann-" + step)),
        })
        {
            var job = await world.JobAsync(claims);
            for (var step = 0; step < 10; step++)
            {
                await world.PassAsync(100);
                await world.CameAsync(act(job, step));
            }
            await world.FinishAsync(job);
        }
        await using var stalls = claims.Stalled().GetAsyncEnumerator();
        var silent = await world.JobAsync(claims);
        var held = claims.Vitals().LastClaimAt;
        await HoldSilentAsync(world, silent);

        Assert.Equal(new HeldJobStall
        {
            JobId = JobId.Parse("job-4"),
            JobType = JobType.Mark,
            HeldSince = held ?? "never",
            LastActivityAt = held ?? "never",
            SilentForMs = 500,
            ThresholdMs = 400,
        }, await world.NextAsync(stalls));
        var further = Spawning.AsTask(stalls.MoveNextAsync());
        await world.CameAsync(claims.StopAsync());
        Assert.False(await world.CameAsync(further), "a job stalls once, and a worker without one never does");
    });

    [Fact]
    public Task AJobWhoseEndWaitsForItsAnswerAndAnIdleWorkerAreNeverStalled() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = QuickClaims(world);
        await using var stalls = claims.Stalled().GetAsyncEnumerator();
        var stalled = Spawning.AsTask(stalls.MoveNextAsync());
        await world.FinishAsync(await world.JobAsync(claims));
        _ = claims.NextAsync();
        await world.PassAsync(5_000);
        await world.CameAsync(claims.StopAsync());
        Assert.False(await world.CameAsync(stalled));
    }, new FaultAction.Deliver(), new FaultAction.DropReply());

    // Of the stalls found before anyone reads them, the latest errorsKeptForFirstReaderCount
    // (protocol/specs/src/client/timing.json) are kept, the oldest dropped beyond that: the first reader hears those, in
    // the order found, and a later one hears what follows. A held job stalls once, so each stall is another job's.
    [Fact]
    public Task TheFirstReaderOfStallsNobodyReadHearsTheLatestInOrder() => QueueWorld.PlayAsync(async world =>
    {
        const int beyond = 3;
        var before = Timings.ErrorsKeptForFirstReaderCount + beyond;
        var ids = Enumerable.Range(0, before + 1).Select(at => $"job-{at}").ToArray();
        world.Offer(Jobs.Highlighting(ids));
        var claims = QuickClaims(world);
        for (var unread = 0; unread < before; unread++) await HoldSilentAsync(world, await world.JobAsync(claims));

        await using var first = claims.Stalled().GetAsyncEnumerator();
        await using var later = claims.Stalled().GetAsyncEnumerator();
        var heard = new List<string> { (await world.NextAsync(first)).JobId.Value };
        var next = Spawning.AsTask(later.MoveNextAsync());
        await HoldSilentAsync(world, await world.JobAsync(claims));
        Assert.True(await world.CameAsync(next));
        Assert.Equal(ids[^1], later.Current.JobId.Value);
        while (heard[^1] != ids[^1]) heard.Add((await world.NextAsync(first)).JobId.Value);
        Assert.Equal(ids.Skip(beyond), heard);
    });

    [Fact]
    public Task AFirstReaderOfStallsWhoComesAfterTheClaimingHasEndedHearsNothing() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = QuickClaims(world);
        // Kept for a first reader, until the claiming ends.
        await HoldSilentAsync(world, await world.JobAsync(claims));
        await world.CameAsync(claims.StopAsync());
        Assert.Empty(await world.AllAsync(claims.Stalled()));
    });
}
