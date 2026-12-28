using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.State;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>Following a job (protocol/contract/JOBS.md § Following a job), through the methods that ask for one, and the units
/// that show it.</summary>
public sealed class DelegationTests
{
    private const string Create = "job:create";
    private const string Status = "job:status-requested";

    private static readonly ResourceId Resource = ResourceId.Parse("res-1");
    private static readonly MarkJobParams Highlighting = Js.Read<MarkJobParams>(Jobs.ToHighlight);
    private static readonly JsonObject NoSuchJob = Js.Of(new { code = "not-found", message = "no such job: its record was deleted" });

    /// <summary>Plays <paramref name="test"/> in a world of its own, whose queue answers the first asking for a job with job-1,
    /// and the asks for its status with each of <paramref name="statuses"/>.</summary>
    private static Task PlayAsync(Func<QueueWorld, Task> test, params JsonObject[] statuses) => PlayAsync([], new ClientTiming(), test, statuses);

    private static Task PlayAsync(FaultAction[] schedule, ClientTiming timing, Func<QueueWorld, Task> test, params JsonObject[] statuses) =>
        QueueWorld.PlayAsync(BusRegistry.BridgedChannels, schedule, async world =>
        {
            world.Gateway.QueueReplies(Create, Js.Element(JobOne("pending", 1)));
            world.Gateway.QueueReplies(Status, [.. statuses.Select(status => (JsonElement?)Js.Element(status))]);
            await test(world);
        }, timing);

    private static JsonObject JobOne(string status, int revision) => Jobs.At("job-1", status, revision);

    private static Delegation ToHighlight(QueueWorld world) => world.Client.Mark.Delegate(Resource, Highlighting);

    /// <summary>Follows <paramref name="delegation"/> to its end, on the world's clock.</summary>
    private static async Task<Func<Task<FollowedTo>>> FollowedAsync(QueueWorld world, Delegation delegation)
    {
        async Task<FollowedTo> FollowAsync()
        {
            var given = new List<Job>();
            try
            {
                await foreach (var job in delegation) given.Add(job);
                return new(given, null);
            }
            catch (XynologError failure)
            {
                return new(given, failure);
            }
        }
        var following = FollowAsync();
        await world.SettleAsync();
        return () => world.CameAsync(following);
    }

    /// <summary>Everything a follower gave, once it has ended: the job at each change, and the failure in the place of its
    /// completion.</summary>
    private sealed record FollowedTo(IReadOnlyList<Job> Given, XynologError? Failure)
    {
        /// <summary>Holds that these copies were given, each by its state and its revision, and then this failure, by its
        /// code.</summary>
        internal FollowedTo Was(params string[] stated)
        {
            var copies = Given.Select(job => Js.Of(job)).Select(job => Jobs.Text(job, "status") + " " + Jobs.MetadataIn(job)["revision"]);
            Assert.Equal(stated, Failure is null ? copies : copies.Append(Coded.Of(Failure)));
            return this;
        }
    }

    [Fact]
    public Task AFollowerGivesTheJobAtEachChangeAndEndsWithIt() => PlayAsync(async world =>
    {
        var ended = await FollowedAsync(world, ToHighlight(world));
        var reached = JobOne("running", 3).With(new { progress = new { percentage = 40 } });
        world.Announce(JobOne("running", 2));
        world.Announce(reached);
        world.Announce(JobOne("complete", 4).With(new { result = new { found = 3 }, made = new { annotations = 2 } }));
        // Once it has ended, nothing more is given.
        world.Announce(JobOne("running", 5));

        var followed = (await ended()).Was("pending 1", "running 2", "running 3", "complete 4");
        Js.Same(reached, followed.Given[2]);
    });

    [Fact]
    public Task AwaitedADelegationGivesTheJobOnceItIsComplete() => PlayAsync(async world =>
    {
        async Task<JobComplete> AwaitAsync() => await ToHighlight(world);
        var ended = AwaitAsync();
        await world.SettleAsync();
        var complete = JobOne("complete", 3).With(new { result = new { found = 3 }, made = new { annotations = 2 } });
        world.Announce(JobOne("running", 2));
        world.Announce(complete);
        Js.Same(complete, await world.CameAsync(ended));
    });

    [Fact]
    public Task ADelegationIsAwaitedOrReadAndOnce() => PlayAsync(async world =>
    {
        var delegation = ToHighlight(world);
        await world.SettleAsync();
        Assert.Empty(world.Order);
        var ended = delegation.CompleteAsync();
        await world.SettleAsync();
        world.Announce(JobOne("complete", 2));
        await world.CameAsync(ended);
        await Assert.ThrowsAsync<InvalidOperationException>(() => delegation.CompleteAsync());
        Assert.Throws<InvalidOperationException>(() => delegation.GetAsyncEnumerator());
        Assert.Equal([Create], world.Order);
    });

    [Fact]
    public Task WhatIsAnnouncedBeforeTheReplyThatNamesTheJobIsGivenAfterIt() => PlayAsync([new FaultAction.Delay(TimeSpan.FromSeconds(1))], new ClientTiming(), async world =>
    {
        var ended = await FollowedAsync(world, ToHighlight(world));
        world.Announce(Jobs.At("job-2", "complete", 9));
        world.Announce(JobOne("running", 2));
        world.Announce(JobOne("complete", 3));
        (await ended()).Was("pending 1", "running 2", "complete 3");
    });

    [Fact]
    public Task ACopyNoLaterThanTheLastAndOneOfAnotherJobAreNotGiven() => PlayAsync(async world =>
    {
        var ended = await FollowedAsync(world, ToHighlight(world));
        world.Announce(JobOne("running", 3));
        world.Announce(JobOne("running", 2));
        world.Announce(JobOne("cancelled", 3));
        world.Announce(Jobs.At("job-2", "failed", 9));
        world.Announce(JobOne("complete", 4));
        (await ended()).Was("pending 1", "running 3", "complete 4");
    });

    [Fact]
    public Task AJobThatFailedIsGivenAndThenItsFollowerFailsWithItsError() => PlayAsync(async world =>
    {
        var ended = await FollowedAsync(world, ToHighlight(world));
        world.Announce(JobOne("failed", 3).With(new { error = "the worker gave up", failureClass = "transient" }));
        var failure = Assert.IsType<Xynolog.Errors.JobError>((await ended()).Was("pending 1", "failed 3", JobErrorCode.Failed).Failure);
        Assert.Equal(("the worker gave up", "job-1", FailureClass.Transient), (failure.Message, failure.JobId.Value, failure.FailureClass));
    });

    [Fact]
    public Task AJobThatWasCancelledIsGivenAndThenItsFollowerFails() => PlayAsync(async world =>
    {
        var ended = await FollowedAsync(world, ToHighlight(world));
        world.Announce(JobOne("cancelled", 2));
        (await ended()).Was("pending 1", "cancelled 2", JobErrorCode.Cancelled);
    });

    [Fact]
    public Task AnAttemptThatFailedAndIsTriedAgainIsNoEnd() => PlayAsync(async world =>
    {
        var ended = await FollowedAsync(world, ToHighlight(world));
        world.Announce(JobOne("running", 2));
        world.Announce(JobOne("pending", 3).With(new
        {
            lastAttempt = new { attempt = 1, holder = Jobs.Holder, endedAt = "2026-01-01T00:00:20.000Z", error = "busy", failureClass = "transient" },
        }));
        world.Announce(JobOne("running", 4));
        world.Announce(JobOne("complete", 5));
        (await ended()).Was("pending 1", "running 2", "pending 3", "running 4", "complete 5");
    });

    // Whoever has a job may need days for it, and one that waits may wait as long for somebody to take it.
    [Fact]
    public Task AFollowerWaitsForAsLongAsItsJobDoesAndAsksForNothing() => PlayAsync(async world =>
    {
        var month = TimeSpan.FromDays(30).TotalMilliseconds;
        var ended = await FollowedAsync(world, ToHighlight(world));
        await world.PassAsync(month);
        world.Announce(JobOne("running", 2));
        await world.PassAsync(month);
        Assert.Equal([Create], world.Order);
        world.Announce(JobOne("complete", 3));
        (await ended()).Was("pending 1", "running 2", "complete 3");
    });

    [Fact]
    public Task ARefusedAnnouncementHasTheStatusAskedForOnceTheJobIsNamedAndOneAskAtATime()
    {
        var late = new FaultAction.Delay(TimeSpan.FromSeconds(1));
        return PlayAsync([late, late, late], new ClientTiming(), async world =>
        {
            var ended = await FollowedAsync(world, ToHighlight(world));
            world.AnnounceUnreadably();
            world.AnnounceUnreadably();
            await world.SettleAsync();
            Assert.Empty(world.Sent(Status));
            await world.PassAsync(1_000);
            Assert.Single(world.Sent(Status));

            // Whatever comes up while it asks is one more ask, once that is answered.
            world.AnnounceUnreadably();
            world.AnnounceUnreadably();
            await world.PassAsync(999);
            Assert.Single(world.Sent(Status));
            (await ended()).Was("pending 1", "running 2", "complete 3");
            Assert.Equal(2, world.Sent(Status).Count);
        }, JobOne("running", 2), JobOne("complete", 3));
    }

    [Fact]
    public Task AnAskThatFailsWithACodeTheFollowRuleNamesIsMadeAgainAfterTheClientsWait() =>
        PlayAsync([], new ClientTiming { JobAskAgainMs = 17_000 }, async world =>
        {
            world.Refuse(Status, QueueWorld.NobodyAnswers(Status));
            var ended = await FollowedAsync(world, ToHighlight(world));
            world.AnnounceUnreadably();
            await world.PassAsync(16_999);
            Assert.Single(world.Sent(Status));
            await world.PassAsync(1);
            Assert.Equal(2, world.Sent(Status).Count);
            (await ended()).Was("pending 1", "complete 3");
        }, JobOne("complete", 3));

    [Fact]
    public Task AnAskThatFailsWithAnyOtherCodeEndsTheFollowerWithItAndNotTheJob() => PlayAsync(async world =>
    {
        world.Refuse(Status, NoSuchJob);
        var ended = await FollowedAsync(world, ToHighlight(world));
        world.AnnounceUnreadably();
        (await ended()).Was("pending 1", BusRequestErrorCode.NotFound);
        await world.PassAsync(60_000);
        Assert.Equal([Create, Status], world.Order);
    });

    [Fact]
    public Task TheQueueLettingGoOfTheJobHasItsStatusAskedForWhichEndsTheFollower() => PlayAsync(async world =>
    {
        world.Refuse(Status, NoSuchJob);
        var ended = await FollowedAsync(world, ToHighlight(world));
        world.Relay(new { jobId = "job-2" });
        await world.SettleAsync();
        Assert.Empty(world.Sent(Status));
        world.Relay(new { jobId = "job-1" });
        (await ended()).Was("pending 1", BusRequestErrorCode.NotFound);
    });

    // What was published while the stream was down never comes. A stream's first opening follows no drop.
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public Task ADropHasTheStatusAskedForAndTheFirstOpeningDoesNot(bool isOpenAtFirst) => PlayAsync(async world =>
    {
        if (!isOpenAtFirst) await world.DropAsync();
        var ended = await FollowedAsync(world, ToHighlight(world));
        if (!isOpenAtFirst)
        {
            Assert.Empty(world.Order);
            await world.OpenAsync();
        }
        Assert.Equal([Create], world.Order);

        await world.ReopenAsync();
        Js.Same(new[] { new { jobId = "job-1" } }, world.Sent(Status));
        await world.ReopenAsync();
        (await ended()).Was("pending 1", "running 2", "complete 3");
    }, JobOne("running", 2), JobOne("complete", 3));

    // While the asking is unanswered the follower reads no state of its stream, so the drop is over before it looks.
    [Fact]
    public Task ADropThatIsOverBeforeItsFollowerLooksIsNoticed() => PlayAsync([new FaultAction.Delay(TimeSpan.FromSeconds(5))], new ClientTiming(), async world =>
    {
        var ended = await FollowedAsync(world, ToHighlight(world));
        await world.ReopenAsync();
        Assert.Equal([Create], world.Order);
        (await ended()).Was("pending 1", "complete 2");
        Assert.Equal([Create, Status], world.Order);
    }, JobOne("complete", 2));

    // A scope taken opens a stream in place of the first, which is read until it is closed.
    [Fact]
    public Task AFollowerWhoseStreamIsHandedToAnotherAndNeverDropsAsksNothing() => PlayAsync(async world =>
    {
        await FollowedAsync(world, ToHighlight(world));
        using var scope = world.Client.Transport.SubscribeToResource(Resource);
        await world.PassAsync(Timings.ReconnectDebounceMs + new TransportTiming().LingerMs);
        Assert.Equal(ConnectionState.Open, world.Client.State);
        Assert.Equal([Create], world.Order);
    });

    // The ask for the job's status is refused for now: the refusal is lost, or it arrives and the follower waits to ask again.
    [Theory]
    [InlineData(false, false)]
    [InlineData(false, true)]
    [InlineData(true, false)]
    [InlineData(true, true)]
    public Task AFollowerLetGoOfAsksNothingMoreAndLeavesNoReplyAwaited(bool byItsToken, bool refused) =>
        PlayAsync([new FaultAction.Deliver(), refused ? new FaultAction.Deliver() : new FaultAction.DropReply()], new ClientTiming(), async world =>
        {
            world.Refuse(Status, QueueWorld.NobodyAnswers(Status));
            using var hurried = new CancellationTokenSource();
            var reader = ToHighlight(world).GetAsyncEnumerator(hurried.Token);
            Js.Same(JobOne("pending", 1), await world.NextAsync(reader));
            await world.ReopenAsync();
            Assert.Single(world.Sent(Status));

            if (byItsToken)
            {
                var next = Spawning.AsTask(reader.MoveNextAsync());
                hurried.Cancel();
                await Assert.ThrowsAnyAsync<OperationCanceledException>(() => world.CameAsync(next));
            }
            await reader.DisposeAsync();

            await world.ReopenAsync();
            Assert.Empty(world.RepliesAwaited);
            await world.PassAsync(TimeSpan.FromHours(1).TotalMilliseconds);
            Assert.Equal([Create, Status], world.Order);
        });

    [Fact]
    public Task AJobWhoseCreationIsRefusedIsItsFollowersFailure() => PlayAsync(async world =>
    {
        world.Refuse(Create, Js.Of(new { message = "the queue refused it" }));
        (await (await FollowedAsync(world, ToHighlight(world)))()).Was(BusRequestErrorCode.Rejected);
    });

    // An answer that lacks what its schema requires is refused as it is read: its follower ends with the refusal, where it would
    // otherwise wait for a job it can never recognise.
    [Fact]
    public Task ACreationThatNamesNoJobIsItsFollowersFailure() => QueueWorld.PlayAsync(BusRegistry.BridgedChannels, [], async world =>
    {
        var unnamed = JobOne("pending", 1);
        world.Gateway.QueueReplies(Create, Js.Element(unnamed.With(new { metadata = Jobs.MetadataIn(unnamed).Without("id") })));
        (await (await FollowedAsync(world, ToHighlight(world)))()).Was(TransportErrorCode.Error);
    });

    [Fact]
    public Task AClientThatClosesEndsTheJobsItWasFollowing() => PlayAsync(async world =>
    {
        world.Gateway.QueueReplies(Create, Js.Element(Jobs.At("job-2", "pending", 1)));
        var read = await FollowedAsync(world, ToHighlight(world));
        var awaited = ToHighlight(world).CompleteAsync();
        await world.SettleAsync();
        world.Client.Dispose();
        (await read()).Was("pending 1", BusRequestErrorCode.Closed);
        Assert.Equal(BusRequestErrorCode.Closed, (await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(awaited))).Code);
    });

    // The units that show the job asked for last.

    // An ask the queue cannot be given an answer to fails with an error that is none of a follower's.
    [Theory]
    [InlineData("mark")]
    [InlineData("yield")]
    public Task AUnitWhoseFollowerEndsOnAnErrorThatIsNoFollowersShowsNothingUnderWayAllTheSame(string which) => PlayAsync(async world =>
    {
        using var marking = new MarkStateUnit(world.Client, Resource);
        using var yielding = new YieldStateUnit(world.Client, "en");
        if (which == "mark") marking.RequestDelegate(Highlighting);
        else yielding.Generate(Js.Read<GenerationJobParams>(Jobs.ToMake.With(new { context = Gathered })));
        bool IsUnderWay() => which == "mark" ? marking.DelegatingMotivation.Value == Motivation.Highlighting : yielding.IsGenerating.Value;
        var (job, failure) = which == "mark" ? (marking.Job, marking.Failure) : (yielding.Job, yielding.Failure);
        await world.SettleAsync();
        Assert.True(IsUnderWay());
        Js.Same(JobOne("pending", 1), job.Value);

        world.AnnounceUnreadably();
        await world.SettleAsync();
        Assert.Equal([Create, Status], world.Order);
        Assert.False(IsUnderWay());
        Assert.Null(marking.DelegatingMotivation.Value);
        // The job stays as it was seen last, with no failure of a follower's to say why.
        Js.Same(JobOne("pending", 1), job.Value);
        Assert.Null(failure.Value);
    });

    private static readonly JsonObject Gathered = Js.Of(new
    {
        focus = new
        {
            kind = "resource",
            resource = new Dictionary<string, object> { ["@context"] = "https://schema.org", ["@id"] = "res-1", ["name"] = "A resource", ["representations"] = Array.Empty<string>() },
        },
        graph = new { nodes = Array.Empty<string>(), edges = Array.Empty<string>() },
        metadata = new { },
    });

    // What a job was asked to do, as JobDescription reads it from the job.

    [Theory]
    [InlineData("pending")]
    [InlineData("running")]
    [InlineData("complete")]
    [InlineData("failed")]
    [InlineData("cancelled")]
    public void WhatAJobWasAskedToDoIsReadFromItByItsTypeHoweverItStands(string status)
    {
        // The resource, and the annotation a resource is generated for, are what the dispatcher says beside what was asked.
        JobRequest AskedOf<T>(string type, T asked) => JobDescriptions.JobDescription(Js.Read<Job>(
            JobOne(status, 1).WithMetadata(new { type }).With(new { @params = Js.Of(new { resourceId = "res-1", annotationId = "ann-7" }).With(asked) })));

        var highlighting = Js.Of(new { motivation = "highlighting", density = 5 });
        Js.Same(highlighting, Assert.IsType<JobRequest.Mark>(AskedOf("mark", highlighting)).Asked);
        foreach (var made in new[] { Jobs.ToMake, Js.Of(new { yields = "anchored-text", mediaType = "application/pdf" }) })
            Js.Same(made, Assert.IsType<JobRequest.Yield>(AskedOf("yield", made)).Asked);

        // Params that are not its type's are refused by their first fault.
        foreach (var (type, asked, fault) in new[]
        {
            ("mark", highlighting.With(new { density = "many" }), "its `density` is malformed"),
            ("yield", Jobs.ToMake.Without("storageUri"), "it has no `storageUri`"),
        })
        {
            var refused = Assert.Throws<TransportError>(() => AskedOf(type, asked));
            Assert.Equal(TransportErrorCode.Error, refused.Code);
            Assert.Contains(fault, refused.Message);
        }
    }
}
