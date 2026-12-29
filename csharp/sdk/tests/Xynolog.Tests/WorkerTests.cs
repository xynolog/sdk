using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Errors;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>A worker's claims and the jobs it holds (WORKER-CONTRACT), against a queue the test stands in for.</summary>
public sealed partial class WorkerTests
{
    private const string Register = "job:register-workers";
    private const string Claim = "job:claim";
    private const string Settle = "job:settle";
    private const string Status = "job:status-requested";
    private const string Commit = "mark:commit";

    private static readonly int ClaimTimeoutMs = Timings.JobClaimTimeoutMs;
    private static readonly int AskAgainMs = new ClientTiming().JobAskAgainMs;

    /// <summary>The filters that take every job.</summary>
    private static readonly JobFilter[] AnyJob =
    [
        Marking("highlighting"), Marking("commenting"), Marking("assessing"), Marking("linking"), Marking("tagging"),
        Filter(new { jobType = "yield", @params = new { yields = "resource" } }),
        Filter(new { jobType = "yield", @params = new { yields = "anchored-text", mediaType = "application/pdf" } }),
    ];

    private static JobFilter Marking(string motivation) => Filter(new { jobType = "mark", @params = new { motivation } });

    private static JobFilter Filter<T>(T filter) => Js.Read<JobFilter>(Js.Of(filter));

    private static Claims ClaimsOf(QueueWorld world, params JobFilter[] accepts) => world.Client.Job.Claim(new Worker(accepts));

    /// <summary>That <paramref name="job"/> was given back, as its end is said.</summary>
    private static JsonObject GivenBack(string job) => Js.Of(new { jobId = job, attempt = 1, outcome = "released" });

    private static JsonObject FailedAs(string job, string error, FailureClass? failureClass = null)
    {
        var failed = Js.Of(new { jobId = job, attempt = 1, outcome = "failed", error });
        return failureClass is null ? failed : failed.With(new { failureClass });
    }

    /// <summary>job-1, which the worker holds, as the queue has it at <paramref name="revision"/>.</summary>
    private static JsonObject JobOne(int revision) => Jobs.Running("job-1", Jobs.ToHighlight, revision: revision);

    private static IReadOnlyList<Instrument> Used(string name) => [new Instrument { Name = name }];

    private static readonly JsonObject ResourceOne =
        Js.Of(new Dictionary<string, object> { ["@context"] = "https://schema.org", ["@id"] = "res-1", ["name"] = "A resource", ["representations"] = Array.Empty<string>() });

    private static JsonObject AnAnnotation(string id) => Js.Of(new Dictionary<string, object>
    {
        ["@context"] = "http://www.w3.org/ns/anno.jsonld",
        ["type"] = "Annotation",
        ["id"] = id,
        ["motivation"] = "highlighting",
        ["target"] = new { source = "res-1", selector = new { type = "TextQuoteSelector", exact = "the words of " + id } },
        ["created"] = "2026-01-01T00:00:00.000Z",
    });

    private static Annotation[] Batch(params string[] ids) => [.. ids.Select(id => Js.Read<Annotation>(AnAnnotation(id)))];

    /// <summary>A gathered context focused on <paramref name="focus"/>.</summary>
    private static JsonObject ContextOn<T>(T focus) =>
        Js.Of(new { focus, graph = new { nodes = Array.Empty<string>(), edges = Array.Empty<string>() }, metadata = new { } });

    private static JsonObject AboutTheResource() => ContextOn(new { kind = "resource", resource = ResourceOne });

    [Fact]
    public void JobFiltersAnswerTheSharedCases()
    {
        var cases = ProtocolData.JobsFilterCases(ProtocolTree.Root).Cases;
        // The rule matches a job as the JSON it is: the case's job, all texts, written as the table's type of it holds it.
        foreach (var row in cases) Assert.Equal(row.Matches, WorkerRules.JobMatchesFilter(row.Filter, Js.Element(row.Job)));
        Assert.Equal(2, cases.Select(row => row.Matches).Distinct().Count());
    }

    // A client says which workers it runs, and each claims when it is idle.

    [Fact]
    public Task AWorkerSaysNothingUntilItsClaimsAreRead() => QueueWorld.PlayAsync(async world =>
    {
        var claims = ClaimsOf(world, AnyJob);
        await world.SettleAsync();
        // Claiming that never began ends at once.
        await world.CameAsync(claims.StopAsync());
        Assert.Empty(world.Order);
        Assert.Null(await world.CameAsync(claims.NextAsync()));
    });

    [Fact]
    public void AWorkerTakesSomeJob() => Assert.Throws<ArgumentException>(() => new Worker([]));

    [Fact]
    public Task AClientListsAWorkerAsItIsAndTheWorkerClaimsByItsId() => QueueWorld.PlayAsync(async world =>
    {
        var cursor = new { next = 1200, size = 800, found = 4, emitted = 3, errors = 0 };
        world.Offer(Jobs.Running("job-1", Jobs.ToHighlight.With(new { density = 3 }))
            .WithMetadata(new { retryCount = 1, maxRetries = 3, completedUnits = new[] { "Person" }, unitCursors = new { Place = cursor } })
            .With(new { attempt = 4 }));
        var engine = new Engine { Provider = InferenceProvider.Anthropic, Model = "a-model" };
        var limits = new InferenceLimits { ContextTokens = 200_000, MaxOutputTokens = 8_000 };
        var worker = new Worker([Marking("highlighting")], engine, limits);

        var job = await world.JobAsync(world.Client.Job.Claim(worker));

        var listed = Assert.Single(world.Sent(Register));
        Assert.NotEmpty(Jobs.Text(listed, "client"));
        Js.Same(new
        {
            client = listed["client"],
            number = 1,
            workers = new[] { new { id = worker.Id.Value, accepts = new[] { new { jobType = "mark", @params = new { motivation = "highlighting" } } }, engine, limits } },
        }, listed);
        Js.Same(new { worker = worker.Id.Value }, Assert.Single(world.Sent(Claim)));
        Js.Same(new
        {
            jobId = "job-1",
            jobType = "mark",
            resourceId = "res-1",
            @params = new { resourceId = "res-1", motivation = "highlighting", density = 3 },
            attempt = 4,
            completedUnits = new[] { "Person" },
            unitCursors = new { Place = cursor },
            retryCount = 1,
            maxRetries = 3,
        }, job.Record);
        Assert.False(job.Cancelled.IsCancellationRequested);
        Assert.False(job.Settled);
        await world.FinishAsync(job);
    });

    // WORKER-CONTRACT G1, G2: a client has one list, of every worker it was given, and all of them wait for its answer.
    [Fact]
    public Task TheWorkersOfAClientAreOneListAndNoneClaimsBeforeItIsAnswered() => QueueWorld.PlayAsync(QueueWorld.WorkersChannels,
        [new FaultAction.DropReply(), new FaultAction.DropReply()], async world =>
    {
        Worker first = new(AnyJob), second = new([Marking("tagging")]);
        var claims = new[] { world.Client.Job.Claim(first), world.Client.Job.Claim(second) };
        foreach (var of in claims)
        {
            _ = of.NextAsync();
            await world.SettleAsync();
        }
        // The list that was said as the first was read is unanswered, and the second worker is on the one after it.
        world.Counts(1, 0);
        await world.PassAsync(2 * ClaimTimeoutMs - 1);
        world.Counts(2, 0);
        var listed = world.Sent(Register);
        Assert.Equal([1, 2], listed.Select(list => list["number"].Deserialize<int>()));
        Assert.Single(listed.Select(list => Jobs.Text(list, "client")).Distinct());
        Assert.Equal([first.Id.Value, second.Id.Value], WorkersIn(listed[1]).Select(worker => Jobs.Text(worker, "id")));

        // The third is answered, and each claims for itself.
        await world.PassAsync(ClaimTimeoutMs);
        Assert.Equal([first.Id.Value, second.Id.Value], world.Sent(Claim).Select(claim => Jobs.Text(claim, "worker")).Distinct());
        foreach (var of in claims)
        {
            await using var refused = of.Refused().GetAsyncEnumerator();
            for (var unanswered = 0; unanswered < 2; unanswered++)
                Assert.Equal(BusRequestErrorCode.Timeout, (await world.NextAsync(refused)).Code);
            var further = Spawning.AsTask(refused.MoveNextAsync());
            await world.CameAsync(of.StopAsync());
            Assert.False(await world.CameAsync(further));
        }
    });

    private static IEnumerable<JsonObject> WorkersIn(JsonObject list) =>
        (list["workers"] ?? throw new InvalidOperationException("The list has no workers.")).AsArray().Select(worker => worker?.AsObject() ?? throw new InvalidOperationException("No worker."));

    [Fact]
    public Task AnEnginesLimitsAreSaidInAListWhenTheyBecomeKnownAndWhenTheyChange() => QueueWorld.PlayAsync(async world =>
    {
        var worker = new Worker(AnyJob);
        _ = world.Client.Job.Claim(worker).NextAsync();
        await world.SettleAsync();
        foreach (var tokens in new[] { 200_000, 200_000, 100_000 })
        {
            worker.SetLimits(new InferenceLimits { ContextTokens = tokens, MaxOutputTokens = 8_000 });
            await world.SettleAsync();
        }
        Assert.Equal([null, 200_000, 100_000], world.Sent(Register).Select(list => WorkersIn(list).Single()["limits"]?["contextTokens"].Deserialize<int?>()));
        Assert.Equal(100_000, worker.Limits?.ContextTokens);
    });

    [Fact]
    public Task WhatAnEarlierRunOfTheProgramLeftIsEndedBeforeAnybodyClaims() => QueueWorld.PlayAsync(async world =>
    {
        world.Hold(Jobs.Running("job-1", Jobs.ToHighlight).With(new { worker = "6f1c1a52-6a2f-4a7e-9d1c-0d6c1f7c2b11" }));
        world.Offer(Jobs.Highlighting("job-2"));

        var job = await world.JobAsync(ClaimsOf(world, AnyJob));

        Assert.Equal([Register, Settle, Claim], world.Order);
        Js.Same(FailedAs("job-1", "The program that was doing this job ended without saying how it went.", FailureClass.Transient), Assert.Single(world.Ends));
        await world.FinishAsync(job);
    });

    [Fact]
    public Task AWorkerWaitsForTheStreamToOpenBeforeItSaysAnything() => QueueWorld.PlayAsync(async world =>
    {
        await world.DropAsync();
        world.Offer(Jobs.Highlighting("job-1"));
        var coming = ClaimsOf(world, AnyJob).NextAsync();
        await world.SettleAsync();
        Assert.Empty(world.Order);
        await world.OpenAsync();
        world.Counts(1, 1);
        Assert.NotNull(await world.CameAsync(coming));
    });

    [Fact]
    public Task AWorkerClaimsAgainAsSoonAsAnEndIsAnsweredHoweverItEnded() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2", "job-3"));
        var claims = ClaimsOf(world, AnyJob);

        Assert.IsType<Job.JobComplete>(await world.FinishAsync(await world.JobAsync(claims)));
        var second = await world.JobAsync(claims);
        world.Counts(1, 2);

        Assert.Equal("kaboom", Assert.IsType<Job.JobFailed>(await world.TakenAsync(second.FailAsync("kaboom"))).Value.Error.Value);
        var third = await world.JobAsync(claims);
        world.Counts(1, 3);

        // The job waits for somebody again.
        Assert.NotNull(Assert.IsType<Job.JobPending>(await world.TakenAsync(third.ReleaseAsync())).Value.LastAttempt);
        await world.SettleAsync();
        world.Counts(1, 4);
    });

    // An end that comes too late is answered all the same, and the worker goes on: it is no failure.
    [Fact]
    public Task AnEndTheQueueDidNotTakeIsAnAnswerAndCountsAsNoCompletion() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = ClaimsOf(world, AnyJob);
        var job = await world.JobAsync(claims);
        world.Gateway.QueueReplies(Settle, Js.Element(new { accepted = false, job = JobOne(5).With(new { attempt = 2 }) }));

        var reply = await world.CameAsync(job.CompleteAsync(QueueWorld.Found(0)));

        Assert.False(reply.Accepted);
        Assert.Equal(2, Assert.IsType<Job.JobRunning>(reply.Job).Value.Attempt.Value);
        await world.SettleAsync();
        Assert.Equal(0, claims.Vitals().JobsCompleted);
        world.Counts(1, 2);
    });

    [Fact]
    public Task AnAnnouncementOfAJobItTakesMakesAnIdleWorkerClaimAndNoOtherDoes() => QueueWorld.PlayAsync(async world =>
    {
        var worker = new Worker([Marking("tagging")]);
        var coming = world.Client.Job.Claim(worker).NextAsync();
        await world.SettleAsync();
        world.Counts(1, 1);

        // One it does not take, one that somebody holds, and one the queue let go of.
        var somebodys = Jobs.Running("job-5", Jobs.ToTag);
        world.Announce(Jobs.Waiting("highlighting"));
        world.Announce(somebodys);
        world.Announce(somebodys.With(new { worker = "somebody else's worker" }));
        world.Relay(new { jobId = "job-5" });
        await world.SettleAsync();
        world.Counts(1, 1);

        world.Announce(Jobs.Waiting("tagging"));
        await world.SettleAsync();
        world.Counts(1, 2);

        // It is said to hold a job it never heard of: the claim's answer was lost.
        world.Offer(Jobs.Running("job-1", Jobs.ToTag));
        world.Announce(Jobs.Running("job-1", Jobs.ToTag).With(new { worker = worker.Id.Value }));
        Assert.NotNull(await world.CameAsync(coming));
        world.Counts(1, 3);
    });

    [Fact]
    public Task AnAnnouncementWhileAJobIsHeldCausesNoClaimAndTheEndDoes() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        world.Announce(Jobs.Waiting("highlighting"));
        await world.SettleAsync();
        world.Counts(1, 1);
        await world.FinishAsync(job);
        await world.SettleAsync();
        world.Counts(1, 2);
    });

    // The first claim's answer takes a while; every later one is prompt. Two announcements land while it is in flight: one
    // bit, not a counter.
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public Task WhatWakesAWorkerDuringAClaimInFlightEarnsExactlyOneMore(bool refused) => QueueWorld.PlayAsync(async world =>
    {
        _ = ClaimsOf(world, AnyJob).NextAsync();
        await world.SettleAsync();
        foreach (var motivation in new[] { "highlighting", "commenting" })
        {
            if (refused) world.AnnounceUnreadably();
            else world.Announce(Jobs.Waiting(motivation));
        }
        await world.SettleAsync();
        world.Counts(1, 1);
        await world.PassAsync(60);
        world.Counts(1, 2);
        await world.PassAsync(60_000);
        world.Counts(1, 2);
    }, new FaultAction.Delay(TimeSpan.FromMilliseconds(50)));

    [Fact]
    public Task ARefusedAnnouncementIsStampedAsHeardAndWakesAnIdleWorker() => QueueWorld.PlayAsync(async world =>
    {
        var claims = ClaimsOf(world, Marking("tagging"));
        var coming = claims.NextAsync();
        await world.SettleAsync();
        Assert.Null(claims.Vitals().LastQueuedEventAt);

        // No filter can be compared with what cannot be read.
        world.Offer(Jobs.Running("job-1", Jobs.ToTag));
        world.AnnounceUnreadably();
        Assert.NotNull(await world.CameAsync(coming));
        world.Counts(1, 2);
        Assert.NotNull(claims.Vitals().LastQueuedEventAt);

        // It may have been of the job held, which is asked for.
        world.AnnounceUnreadably();
        await world.SettleAsync();
        world.Counts(1, 2);
        Js.Same(new[] { new { jobId = "job-1" } }, world.Sent(Status));
    });

    [Fact]
    public Task TheListIsSaidAgainWhenTheStreamOpensAgain() => QueueWorld.PlayAsync(async world =>
    {
        _ = ClaimsOf(world, AnyJob).NextAsync();
        await world.SettleAsync();
        await world.DropAsync();
        world.Counts(1, 1);
        await world.OpenAsync();
        world.Counts(2, 2);
    });

    [Fact]
    public Task ARefusalIsHandedOutWithItsCodeAndNothingPendingIsNotOne() => QueueWorld.PlayAsync(async world =>
    {
        world.Refuse(Claim, Js.Of(new { message = "the queue could not be read" }));
        var claims = ClaimsOf(world, AnyJob);
        var coming = claims.NextAsync();
        await using var refused = claims.Refused().GetAsyncEnumerator();
        // One that states no code is a rejection.
        Assert.Equal(new ClaimRefusal { Code = BusRequestErrorCode.Rejected, Message = "the queue could not be read" }, await world.NextAsync(refused));
        // It does not ask again by itself.
        await world.PassAsync(60_000);
        world.Counts(1, 1);

        // An empty queue is told to nobody.
        var further = Spawning.AsTask(refused.MoveNextAsync());
        world.Announce(Jobs.Waiting("highlighting"));
        await world.SettleAsync();
        world.Offer(Jobs.Highlighting("job-1"));
        world.Announce(Jobs.Waiting("highlighting"));
        await world.FinishAsync(Assert.IsType<HeldMarkJob>(await world.CameAsync(coming)));
        await world.SettleAsync();
        world.Counts(1, 4);
        Assert.False(further.IsCompleted);
        await world.CameAsync(claims.StopAsync());
        Assert.False(await world.CameAsync(further));
    });

    // WORKER-CONTRACT C7: a queue that does not know the worker is told of it again. One that does not know it straight after
    // that says why.
    [Fact]
    public Task AQueueThatDoesNotKnowTheWorkerIsToldAgainAndASecondTimeIsARefusal() => QueueWorld.PlayAsync(async world =>
    {
        var unknown = Js.Of(new { message = "no such worker", code = "not-registered" });
        world.Refuse(Claim, unknown);
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = ClaimsOf(world, AnyJob);
        var job = await world.JobAsync(claims);
        world.Counts(2, 2);

        world.Refuse(Claim, unknown, unknown);
        await world.FinishAsync(job);
        await using var refused = claims.Refused().GetAsyncEnumerator();
        Assert.Equal(BusRequestErrorCode.NotRegistered, (await world.NextAsync(refused)).Code);
        world.Counts(3, 4);
    });

    // WORKER-CONTRACT C9. A worker must not run what it cannot read, and must not stop claiming because of it.
    [Theory]
    [InlineData("all but a status")]
    [InlineData("an id")]
    [InlineData("a verb")]
    [InlineData("params")]
    [InlineData("an attempt")]
    public Task AReplyThatIsNoClaimedJobIsRefusedNeverHeldAndTheNextAnnouncementClaims(string lacking) => QueueWorld.PlayAsync(async world =>
    {
        var whole = Jobs.Running("job-1", Jobs.ToHighlight);
        world.Offer(lacking switch
        {
            "all but a status" => Js.Of(new { status = "running" }),
            "an id" => whole.With(new { metadata = Jobs.MetadataIn(whole).Without("id") }),
            "a verb" => whole.WithMetadata(new { type = "weave" }),
            "params" => whole.Without("params"),
            "an attempt" => whole.Without("attempt"),
            _ => throw new InvalidOperationException("No reply lacks " + lacking + "."),
        });
        var claims = ClaimsOf(world, AnyJob);
        var coming = claims.NextAsync();
        await using var refused = claims.Refused().GetAsyncEnumerator();
        // A failure of this worker's own is under no bus code.
        Assert.Null((await world.NextAsync(refused)).Code);
        Assert.False(coming.IsCompleted);
        world.Offer(whole);
        world.Announce(Jobs.Waiting("highlighting"));
        Assert.NotNull(await world.CameAsync(coming));
        world.Counts(1, 2);
    });

    // WORKER-CONTRACT C10. The table's wait is ten seconds; a caller that must not wait it out states its own.
    [Fact]
    public Task AClaimNobodyAnswersIsGivenUpAfterItsTimeoutReportedAndMadeAgain() => QueueWorld.PlayAsync(async world =>
    {
        var claims = world.Client.Job.Claim(new Worker(AnyJob), new ClaimOptions { JobClaimTimeoutMs = 20 });
        var began = world.NowMs;
        var coming = claims.NextAsync();
        await using var refused = claims.Refused().GetAsyncEnumerator();
        Assert.Equal(BusRequestErrorCode.Timeout, (await world.NextAsync(refused)).Code);
        Assert.Equal(20, world.NowMs - began);
        world.Offer(Jobs.Highlighting("job-1"));
        Assert.NotNull(await world.CameAsync(coming));
        Assert.Equal(20 + AskAgainMs, world.NowMs - began);
    }, QueueWorld.FirstClaimUnanswered);

    public static TheoryData<string> ClaimChannels => [.. WorkerRules.JobClaimChannels];

    [Theory]
    [MemberData(nameof(ClaimChannels))]
    public Task AStreamThatDoesNotNameWhatClaimingReadsCannotCarryAWorkersClaims(string unnamed) =>
        QueueWorld.PlayAsync(QueueWorld.WorkersChannels.Where(channel => channel != unnamed), [], async world =>
    {
        var claims = ClaimsOf(world, AnyJob);
        for (var read = 0; read < 2; read++)
        {
            var refused = await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(claims.NextAsync()));
            Assert.Equal(BusRequestErrorCode.Unsubscribed, refused.Code);
            Assert.Contains(unnamed, refused.Message);
        }
        await world.CameAsync(claims.StopAsync());
        Assert.Empty(world.Order);
    });

    [Fact]
    public void AWorkersStreamNamesAllThatClaimingReads()
    {
        var read = BusRegistry.ReplyChannelsFor([Register, Claim, Settle, Status]).Append(BusChannels.JobAnnounce.Name);
        Assert.Equal(read.Order(StringComparer.Ordinal), WorkerRules.JobClaimChannels.Order(StringComparer.Ordinal));
    }

    // Of the claims refused before anyone reads the refusals, the latest errorsKeptForFirstReaderCount
    // (protocol/specs/src/client/timing.json) are kept, the oldest dropped beyond that: the first reader hears those, in
    // the order refused.
    [Fact]
    public Task TheFirstReaderOfRefusalsNobodyReadHearsTheLatestInOrder() => QueueWorld.PlayAsync(async world =>
    {
        var most = Timings.ErrorsKeptForFirstReaderCount;
        var said = Enumerable.Range(0, most + 3).Select(at => $"refusal {at}").ToArray();
        world.Refuse(Claim, [.. said.Select(message => Js.Of(new { message }))]);
        var claims = ClaimsOf(world, AnyJob);
        _ = claims.NextAsync();
        for (var refused = 1; refused < said.Length; refused++)
        {
            await world.SettleAsync();
            world.Announce(Jobs.Waiting("highlighting"));
        }
        await world.SettleAsync();
        world.Counts(1, said.Length);

        await using var first = claims.Refused().GetAsyncEnumerator();
        var heard = new List<string>();
        for (var kept = 0; kept < most; kept++) heard.Add((await world.NextAsync(first)).Message);
        Assert.Equal(said.TakeLast(most), heard);
        var further = Spawning.AsTask(first.MoveNextAsync());
        await world.CameAsync(claims.StopAsync());
        Assert.False(await world.CameAsync(further));
    });

    // The held job.

    [Fact]
    public Task AHeldJobSaysWhatItReachedAndItsEndByItsJobAndItsAttempt() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Running("job-1", Jobs.ToHighlight).WithMetadata(new { retryCount = 1 }).With(new { attempt = 2 }));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        var place = new UnitCursor { Next = 1200, Size = 800, Found = 4, Emitted = 3, Errors = 0 };
        await world.CameAsync(job.ProgressAsync(new JobProgress { Percentage = 40 }));
        await world.CameAsync(job.CheckpointAsync(new JobCheckpoint { CompletedUnits = ["Person"], UnitCursors = new Dictionary<string, UnitCursor> { ["Place"] = place } }));
        await world.CameAsync(job.CommitAsync(job.ResourceId, Batch("ann-1")));
        await world.TakenAsync(job.CompleteAsync(QueueWorld.Found(9)));

        Assert.Equal(["job:report-progress", "job:checkpoint", Settle], world.Said.Select(said => said.Channel));
        Js.Same(new JsonObject[]
        {
            Js.Of(new { jobId = "job-1", attempt = 2, progress = new { percentage = 40 } }),
            Js.Of(new { jobId = "job-1", attempt = 2, completedUnits = new[] { "Person" }, unitCursors = new { Place = place } }),
            Js.Of(new { jobId = "job-1", attempt = 2, outcome = "completed", result = new { found = 9 } }),
        }, world.Said.Select(said => said.Payload));
    });

    // WORKER-CONTRACT R1: what a yield job makes its resource from stands beside the job in the claim's answer, and is held
    // with its params.
    [Fact]
    public Task AYieldJobIsHeldWithTheContextThatCameBesideIt() => QueueWorld.PlayAsync(async world =>
    {
        var gathered = ContextOn(new { kind = "annotation", annotation = AnAnnotation("ann-7"), sourceResource = ResourceOne });
        world.Queue.Offered.Enqueue(Js.Of(new { job = Jobs.Running("job-1", Jobs.ToMake, "yield"), context = gathered }));
        var job = Assert.IsType<HeldYieldJob>(await world.CameAsync(ClaimsOf(world, AnyJob).NextAsync()));

        Js.Same(gathered, job.Params.AdditionalProperties["context"]);
        Js.Same(gathered, Assert.IsType<YieldJobParams.GenerationJobParams>(job.Description).Value.Context);
        var result = new YieldJobDone { Truncated = false, Citations = 2, CitationsDropped = 1 };
        await world.TakenAsync(job.CompleteAsync(new YieldJobResult.YieldJobDone(result)));
        Js.Same(result, Assert.Single(world.Ends)["result"]);
    });

    // WORKER-CONTRACT R3.
    [Fact]
    public Task AJobWhoseParamsAreNotItsJobTypesIsFailedAtOnceAndNeverHandedOut() => QueueWorld.PlayAsync(async world =>
    {
        world.Queue.Offered.Enqueue(Js.Of(new { job = Jobs.Running("job-1", Jobs.ToMake.Without("title"), "yield"), context = AboutTheResource() }));
        world.Offer(Jobs.Running("job-2", Jobs.ToHighlight.With(new { density = "many" })));
        // The queue gives what it is made from, or it cannot be made.
        world.Offer(Jobs.Running("job-3", Jobs.ToMake, "yield"));
        world.Offer(Jobs.Highlighting("job-4"));
        var claims = ClaimsOf(world, AnyJob);

        var job = await world.JobAsync(claims);

        Assert.Equal("job-4", job.JobId.Value);
        // It goes on claiming after each, and none is a refusal.
        world.Counts(1, 4);
        Js.Same(new[]
        {
            FailedAs("job-1", "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`", FailureClass.Deterministic),
            FailedAs("job-2", "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed", FailureClass.Deterministic),
            FailedAs("job-3", "the params of a `yield` job are not `YieldJobParams`'s: it has no `context`", FailureClass.Deterministic),
        }, world.Ends);
        await world.FinishAsync(job);
    });

    // WORKER-CONTRACT L8.
    [Fact]
    public Task EachCallOfAHeldJobSaysTheInstrumentItWasGivenAndTheJobKeepsNone() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2", "job-3", "job-4"));
        var claims = ClaimsOf(world, AnyJob);
        var job = await world.JobAsync(claims);
        await world.CameAsync(job.ProgressAsync(new JobProgress { Percentage = 40 }));
        await world.CameAsync(job.CheckpointAsync(new JobCheckpoint { CompletedUnits = ["Person"] }));
        foreach (var instrument in new[] { Used("a"), null, [] }) await world.CameAsync(job.CommitAsync(job.ResourceId, Batch("ann-1"), instrument));
        await world.FinishAsync(job);
        await world.TakenAsync((await world.JobAsync(claims)).CompleteAsync(QueueWorld.Found(0), Used("b")));
        await world.TakenAsync((await world.JobAsync(claims)).FailAsync("the model timed out", instrument: Used("c")));
        await world.TakenAsync((await world.JobAsync(claims)).ReleaseAsync(instrument: Used("d")));

        var said = world.Requested("job:report-progress", "job:checkpoint", Commit, Settle);
        Assert.Equal(new (string, string?)[]
        {
            ("job:report-progress", null), ("job:checkpoint", null),
            (Commit, """[{"name":"a"}]"""), (Commit, null), (Commit, "[]"),
            (Settle, null), (Settle, """[{"name":"b"}]"""), (Settle, """[{"name":"c"}]"""), (Settle, """[{"name":"d"}]"""),
        }, said.Select(one => (one.Channel, one.Payload["instrument"]?.ToJsonString())));
    });

    [Fact]
    public Task AFailureAndAReleaseSayWhatWasReached() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2"));
        var claims = ClaimsOf(world, AnyJob);
        var cursors = new Dictionary<string, UnitCursor> { ["Place"] = new() { Next = 1200, Size = 800, Found = 4, Emitted = 3, Errors = 0 } };
        await world.TakenAsync((await world.JobAsync(claims)).FailAsync("the answer was withheld",
            new JobFailure { CompletedUnits = ["Person"], UnitCursors = cursors, FailureClass = FailureClass.Withheld }));
        await world.TakenAsync((await world.JobAsync(claims)).ReleaseAsync(new JobReached { CompletedUnits = ["Person"], UnitCursors = cursors }));
        var reached = new { completedUnits = new[] { "Person" }, unitCursors = cursors };
        Js.Same(new[] { FailedAs("job-1", "the answer was withheld", FailureClass.Withheld).With(reached), GivenBack("job-2").With(reached) }, world.Ends);
    });

    // WORKER-CONTRACT L4: an error is cut to the longest its schema allows, by whole characters.
    [Theory]
    [InlineData("é")]
    [InlineData("\U0001F600")]
    public Task AnErrorLongerThanItsSchemaAllowsIsCutToItsLongest(string character) => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2"));
        const int longest = 2000;
        var allowed = string.Concat(Enumerable.Repeat(character, longest));
        var claims = ClaimsOf(world, AnyJob);
        await world.TakenAsync((await world.JobAsync(claims)).FailAsync(allowed + character));
        await world.TakenAsync((await world.JobAsync(claims)).FailAsync(allowed));
        Assert.Equal([allowed, allowed], world.Ends.Select(end => Jobs.Text(end, "error")));
    });

    // WORKER-CONTRACT L5: work that is done is not lost because nobody could write that it is.
    [Fact]
    public Task AnEndIsSaidUntilItIsAnsweredAndTheJobIsHeldUntilThen() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = ClaimsOf(world, AnyJob);
        var job = await world.JobAsync(claims);
        world.Refuse(Settle, Js.Of(new { message = "lost" }), QueueWorld.NobodyAnswers(Settle));

        var began = world.NowMs;
        var ending = job.CompleteAsync(QueueWorld.Found(9));
        await world.SettleAsync();
        world.Announce(Jobs.Waiting("highlighting"));
        await world.PassAsync(ClaimTimeoutMs);
        world.Counts(1, 1);
        Assert.NotNull(claims.Vitals().ActiveJob);

        await world.TakenAsync(ending);
        Assert.Equal(ClaimTimeoutMs + 2 * AskAgainMs, world.NowMs - began);
        Assert.Equal(3, world.Ends.Count);
        Assert.All(world.Ends, end => Js.Same(new { jobId = "job-1", attempt = 1, outcome = "completed", result = new { found = 9 } }, end));
        await world.SettleAsync();
        world.Counts(1, 2);
    }, new FaultAction.Deliver(), new FaultAction.DropReply());

    // WORKER-CONTRACT L6: an end the queue refuses as it was said is said once more as a failure with an error alone, the
    // attempt's own where it had one, and its call is told of the refusal.
    [Theory]
    [InlineData(true, "no such category")]
    [InlineData(false, "the model timed out")]
    public Task AnEndTheQueueRefusesIsSaidOnceMoreAsAFailure(bool done, string error) => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        world.Refuse(Settle, Js.Of(new { message = "no such category" }));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        var refused = await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(done
            ? job.CompleteAsync(QueueWorld.Found(9), Used("a"))
            : job.FailAsync("the model timed out", new JobFailure { CompletedUnits = ["Person"], FailureClass = FailureClass.Transient }, Used("a"))));
        Assert.Equal((BusRequestErrorCode.Rejected, "no such category"), (refused.Code, refused.Message));
        Js.Same(new[] { FailedAs("job-1", error) }, world.Ends.Skip(1));
        await world.SettleAsync();
        world.Counts(1, 2);
    });

    // An attempt whose end is refused twice is over, and so is one of a job the queue does not have.
    [Theory]
    [InlineData(null, 2)]
    [InlineData("not-found", 1)]
    public Task AnAttemptWhoseEndIsRefusedForGoodIsOver(string? code, int said) => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2"));
        var refusal = Js.Of(new { message = "refused first" });
        if (code is not null) refusal["code"] = code;
        world.Refuse(Settle, refusal, Js.Of(new { message = "refused again" }));
        var claims = ClaimsOf(world, AnyJob);
        var job = await world.JobAsync(claims);
        var refused = await Assert.ThrowsAsync<BusRequestError>(() => world.CameAsync(job.CompleteAsync(QueueWorld.Found(9))));
        Assert.Equal("refused first", refused.Message);
        Assert.Equal(said, world.Ends.Count);
        Assert.Equal("job-2", (await world.JobAsync(claims)).JobId.Value);
        Assert.Equal(0, claims.Vitals().JobsCompleted);
    });

    // WORKER-CONTRACT X2, X3, X4.
    [Theory]
    [InlineData("a stop is asked for")]
    [InlineData("another attempt runs")]
    [InlineData("it has failed")]
    [InlineData("the queue let it go")]
    public Task TheWorkIsSignalledWhenAStopIsAskedForOrItsAttemptIsOver(string why) => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        var signals = 0;
        using var told = job.Cancelled.Register(() => signals++);
        // Another job's stop, a report of its own, and a copy no later than one that was heard already.
        world.Announce(Jobs.Running("job-7", Jobs.ToHighlight, revision: 5).With(Jobs.StopAsked));
        world.Announce(JobOne(3).With(new { progress = new { percentage = 5 } }));
        world.Announce(JobOne(3).With(Jobs.StopAsked));
        await world.SettleAsync();
        Assert.Equal(0, signals);

        world.Relay(why switch
        {
            "a stop is asked for" => Js.Of(new { jobId = "job-1", job = JobOne(4).With(Jobs.StopAsked) }),
            "another attempt runs" => Js.Of(new { jobId = "job-1", job = JobOne(4).With(new { attempt = 2 }) }),
            "it has failed" => Js.Of(new { jobId = "job-1", job = Jobs.At("job-1", "failed", 4) }),
            "the queue let it go" => Js.Of(new { jobId = "job-1" }),
            _ => throw new InvalidOperationException("Nothing is said for " + why + "."),
        });
        world.Announce(JobOne(5).With(Jobs.StopAsked));
        await world.SettleAsync();
        Assert.Equal(1, signals);
        Assert.False(job.Settled);
        await world.TakenAsync(job.ReleaseAsync());
    });

    // A job a stop was asked for before its claim was answered is held as one that should stop.
    [Fact]
    public Task AJobClaimedWithAStopAskedForIsSignalledFromTheStart() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(JobOne(3).With(Jobs.StopAsked));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        Assert.True(job.Cancelled.IsCancellationRequested);
        await world.TakenAsync(job.ReleaseAsync());
    });

    // What is announced of a job right behind the reply that hands it over is read all the same, whichever the worker has come
    // to handle first.
    [Fact]
    public Task AStopAnnouncedRightBehindTheReplyThatHandsTheJobOverIsHeard() => QueueWorld.PlayAsync(async world =>
    {
        var coming = ClaimsOf(world, AnyJob).NextAsync();
        await world.SettleAsync();
        world.AnswerFirstClaim(JobOne(2));
        world.Announce(JobOne(3).With(Jobs.StopAsked));
        var job = Assert.IsType<HeldMarkJob>(await world.CameAsync(coming));
        await world.SettleAsync();
        Assert.True(job.Cancelled.IsCancellationRequested);
        await world.TakenAsync(job.ReleaseAsync());
    }, QueueWorld.FirstClaimUnanswered);

    // WORKER-CONTRACT X1: a worker that may have missed an announcement asks how its job stands.
    [Fact]
    public Task AWorkerWhoseStreamOpensAgainAsksHowTheJobItHoldsStands() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        Assert.Empty(world.Sent(Status));
        await world.DropAsync();
        world.Hold(JobOne(4).With(Jobs.StopAsked).With(new { worker = world.Sent(Claim)[0]["worker"] }));
        await world.OpenAsync();
        Js.Same(new[] { new { jobId = "job-1" } }, world.Sent(Status));
        Assert.True(job.Cancelled.IsCancellationRequested);
        await world.TakenAsync(job.ReleaseAsync());
    });

    // An ask how the job held stands that may yet be answered is made again; one that finds no such job signals the work.
    [Fact]
    public Task AnAskHowTheJobStandsIsMadeAgainWhereItMayYetBeAnswered() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        world.Refuse(Status, QueueWorld.NobodyAnswers(Status), Js.Of(new { message = "no such job", code = "not-found" }));
        world.AnnounceUnreadably();
        await world.PassAsync(AskAgainMs - 1);
        Assert.Equal((1, false), (world.Sent(Status).Count, job.Cancelled.IsCancellationRequested));
        await world.PassAsync(1);
        Assert.Equal((2, true), (world.Sent(Status).Count, job.Cancelled.IsCancellationRequested));
        await world.TakenAsync(job.ReleaseAsync());
    });

    [Fact]
    public Task AJobItsCodeLetsGoOfWithoutAnEndIsFailedAndTheWorkerClaimsAgain() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2"));
        var claims = ClaimsOf(world, AnyJob);
        var kaboom = await Assert.ThrowsAsync<FormatException>(async () =>
        {
            using var job = await world.JobAsync(claims);
            throw new FormatException("kaboom");
        });
        Assert.Equal("kaboom", kaboom.Message);
        var next = await world.JobAsync(claims);
        Assert.Equal("job-2", next.JobId.Value);
        Js.Same(new[] { FailedAs("job-1", "The worker let go of the job without settling it") }, world.Ends);

        // One that was ended says nothing more as its code lets go of it.
        await world.FinishAsync(next);
        next.Dispose();
        await world.SettleAsync();
        Assert.Equal(2, world.Ends.Count);
    });

    [Fact]
    public Task AJobThatWasEndedSaysNothingMoreAndCannotBeEndedAgain() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        var ending = job.CompleteAsync(QueueWorld.Found(0));
        // It is ended as soon as its end is called for, answered or not.
        Assert.True(job.Settled);
        foreach (var (channel, say) in new (string, Func<Task>)[]
        {
            ("job:report-progress", () => job.ProgressAsync(new JobProgress { Percentage = 50 })),
            ("job:checkpoint", () => job.CheckpointAsync(new JobCheckpoint { CompletedUnits = [] })),
            (Commit, () => job.CommitAsync(job.ResourceId, Batch("ann-1"))),
            (Commit, () => job.CommitAsync(job.ResourceId, [])),
            (Settle, () => job.CompleteAsync(QueueWorld.Found(0))),
            (Settle, () => job.FailAsync("too late")),
            (Settle, () => job.ReleaseAsync()),
        })
        {
            var refused = await Assert.ThrowsAsync<TransportError>(say);
            Assert.Equal((TransportErrorCode.Error, "Job job-1 is already settled: it cannot say " + channel), (refused.Code, refused.Message));
        }
        await world.TakenAsync(ending);
        await world.SettleAsync();
        Assert.Single(world.Said);
        Assert.Empty(world.Sent(Commit));
    });

    // A caller that no longer waits for the answer has ended its job all the same: the worker says it.
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public Task AnEndWhoseCallerWaitsNoLongerIsSaidAllTheSame(bool beforeItsCall) => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        world.Refuse(Settle, QueueWorld.NobodyAnswers(Settle));
        var job = await world.JobAsync(ClaimsOf(world, AnyJob));
        using var hurried = new CancellationTokenSource();
        if (beforeItsCall) hurried.Cancel();
        var ending = job.CompleteAsync(QueueWorld.Found(0), cancellation: hurried.Token);
        await world.SettleAsync();
        hurried.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => world.CameAsync(ending));
        await world.PassAsync(2 * AskAgainMs);
        Assert.Equal(2, world.Ends.Count);
        Assert.All(world.Ends, end => Js.Same(new { jobId = "job-1", attempt = 1, outcome = "completed", result = new { found = 0 } }, end));
        world.Counts(1, 2);
    });

    // A worker that stops.

    // WORKER-CONTRACT Q1.
    [Fact]
    public Task AWorkerThatStopsIsListedAsTakingNoneAndGivesBackTheJobItHolds() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2"));
        var claims = ClaimsOf(world, Marking("highlighting"));
        var job = await world.JobAsync(claims);

        var stopping = claims.StopAsync();
        await world.CameAsync(claims.StopAsync());
        await world.CameAsync(stopping);

        var listed = world.Sent(Register)[1];
        Assert.Equal(2, listed["number"].Deserialize<int>());
        // It is there without an id.
        Js.Same(new[] { new { accepts = new[] { new { jobType = "mark", @params = new { motivation = "highlighting" } } } } }, listed["workers"]);
        Js.Same(new[] { GivenBack("job-1") }, world.Ends);
        // The work went on, and is told that the job is not its to end.
        Assert.Contains("already settled", (await Assert.ThrowsAsync<TransportError>(() => job.FailAsync("too late"))).Message);
        Assert.Null(await world.CameAsync(claims.NextAsync()));
        Assert.Single(world.Ends);
        world.Counts(2, 1);
    });

    [Fact]
    public Task AWorkerThatStopsWhileItClaimsGivesBackWhatItWasGiven() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = ClaimsOf(world, AnyJob);
        var coming = claims.NextAsync();
        await world.PassAsync(10);
        await world.CameAsync(claims.StopAsync());
        Assert.Null(await world.CameAsync(coming));
        await world.PassAsync(100);
        Js.Same(new[] { GivenBack("job-1") }, world.Ends);
    }, new FaultAction.Delay(TimeSpan.FromMilliseconds(50)));

    // The list shows the job as held, and is answered once it is over.
    [Fact]
    public Task AJobThatEndsAsItsWorkerStopsIsNotGivenBackAfterIt() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = ClaimsOf(world, AnyJob);
        var job = await world.JobAsync(claims);
        var stopping = claims.StopAsync();
        await world.PassAsync(10);
        await world.FinishAsync(job);
        await world.CameAsync(stopping);
        await world.PassAsync(100);
        Js.Same(new[] { new { jobId = "job-1", attempt = 1, outcome = "completed", result = new { found = 0 } } }, world.Ends);
    }, new FaultAction.Deliver(), new FaultAction.Delay(TimeSpan.FromMilliseconds(50)));

    // A job that was claimed, and that nobody has read when its worker stops, has no code to end it.
    [Fact]
    public Task AJobNobodyHasReadIsGivenBackWhenItsWorkerStops() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = ClaimsOf(world, AnyJob);
        using var hurried = new CancellationTokenSource();
        var coming = claims.NextAsync(hurried.Token);
        hurried.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => world.CameAsync(coming));
        world.Counts(1, 1);

        await world.CameAsync(claims.StopAsync());

        Js.Same(new[] { GivenBack("job-1") }, world.Ends);
        Assert.Null(await world.CameAsync(claims.NextAsync()));
    });

    // One that nobody answers has waited as long as a claim does, and what it leaves is the queue's to find.
    [Fact]
    public Task AWorkerThatStopsWaitsForNoAnswerLongerThanAClaimDoes() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1"));
        var claims = ClaimsOf(world, AnyJob);
        await world.JobAsync(claims);
        var began = world.NowMs;
        await world.CameAsync(claims.StopAsync());
        Assert.Equal(ClaimTimeoutMs, world.NowMs - began);
        Assert.Empty(world.Ends);
    }, new FaultAction.Deliver(), new FaultAction.DropReply());

    // One of two workers that stops takes nothing from the other.
    [Fact]
    public Task OneWorkerOfTwoStopsAndTheOtherWorksOn() => QueueWorld.PlayAsync(async world =>
    {
        world.Offer(Jobs.Highlighting("job-1", "job-2"));
        var stopping = ClaimsOf(world, AnyJob);
        await world.JobAsync(stopping);
        var staying = new Worker(AnyJob);
        var others = world.Client.Job.Claim(staying);
        var job = await world.JobAsync(others);

        await world.CameAsync(stopping.StopAsync());

        Js.Same(new[] { GivenBack("job-1") }, world.Ends);
        Assert.Equal([null, staying.Id.Value], WorkersIn(world.Sent(Register)[^1]).Select(worker => worker["id"]?.GetValue<string>()));
        world.Offer(Jobs.Highlighting("job-3"));
        await world.FinishAsync(job);
        await world.FinishAsync(await world.JobAsync(others));
    });

    [Fact]
    public Task AClientThatClosesEndsItsWorkersClaims() => QueueWorld.PlayAsync(async world =>
    {
        var claims = ClaimsOf(world, AnyJob);
        var coming = claims.NextAsync();
        await world.SettleAsync();
        world.Client.Dispose();
        Assert.Null(await world.CameAsync(coming));
        await world.CameAsync(claims.StopAsync());
    });

    // WORKER-CONTRACT L7: the job in hand is its worker's, and not its client's.
    [Fact]
    public Task AnEndAClosedClientCouldNotSayIsSaidByTheNextTheWorkerIsGivenTo() => QueueWorld.PlayTwoAsync(async (first, second) =>
    {
        first.Offer(Jobs.Highlighting("job-1"));
        first.Refuse(Settle, QueueWorld.NobodyAnswers(Settle));
        var worker = new Worker(AnyJob);
        var claims = first.Client.Job.Claim(worker);
        var ending = (await first.JobAsync(claims)).CompleteAsync(QueueWorld.Found(9));
        await first.SettleAsync();

        first.Client.Dispose();

        Assert.Equal(BusRequestErrorCode.Closed, (await Assert.ThrowsAsync<BusRequestError>(() => first.CameAsync(ending))).Code);
        Assert.Null(await first.CameAsync(claims.NextAsync()));

        second.Hold(Jobs.Running("job-1", Jobs.ToHighlight).With(new { worker = worker.Id.Value }));
        second.Offer(Jobs.Highlighting("job-2"));
        var next = await second.JobAsync(second.Client.Job.Claim(worker));
        Assert.Equal("job-2", next.JobId.Value);
        Assert.Equal([Register, Settle, Claim], second.Order);
        Js.Same(new { found = 9 }, second.Ends[0]["result"]);
        await second.FinishAsync(next);
    });

    // A worker that is given to another client while the first still works takes its job with it, and the first client's claims
    // end.
    [Fact]
    public Task AWorkerGivenToAnotherClientGoesOnThereWithTheJobInHand() => QueueWorld.PlayTwoAsync(async (first, second) =>
    {
        first.Offer(Jobs.Highlighting("job-1"));
        var worker = new Worker(AnyJob);
        var before = first.Client.Job.Claim(worker);
        var job = await first.JobAsync(before);
        second.Hold(Jobs.Running("job-1", Jobs.ToHighlight).With(new { worker = worker.Id.Value }));
        second.Offer(Jobs.Highlighting("job-2"));
        var coming = second.Client.Job.Claim(worker).NextAsync();
        await second.SettleAsync();
        second.Counts(1, 0);

        await second.FinishAsync(job);

        Assert.Empty(first.Said);
        Js.Same(new[] { new { jobId = "job-1", attempt = 1, outcome = "completed", result = new { found = 0 } } }, second.Ends);
        await second.FinishAsync(Assert.IsType<HeldMarkJob>(await second.CameAsync(coming)));
        Assert.Null(await first.CameAsync(before.NextAsync()));
    });

    // What a held job says while no client has its worker is refused, and its end is kept for the next.
    [Fact]
    public Task AJobHeldByAWorkerNoClientHasIsEndedByTheNext() => QueueWorld.PlayTwoAsync(async (first, second) =>
    {
        first.Offer(Jobs.Highlighting("job-1"));
        var worker = new Worker(AnyJob);
        var job = await first.JobAsync(first.Client.Job.Claim(worker));
        first.Client.Dispose();
        await first.SettleAsync();
        Assert.Equal(BusRequestErrorCode.Closed, (await Assert.ThrowsAsync<BusRequestError>(() => job.ProgressAsync(new JobProgress { Percentage = 50 }))).Code);
        Assert.Equal(BusRequestErrorCode.Closed, (await Assert.ThrowsAsync<BusRequestError>(() => job.CommitAsync(job.ResourceId, Batch("ann-1")))).Code);
        Assert.False(job.Settled);
        var ending = job.CompleteAsync(QueueWorld.Found(1));
        Assert.Equal(BusRequestErrorCode.Closed, (await Assert.ThrowsAsync<BusRequestError>(() => first.CameAsync(ending))).Code);
        Assert.True(job.Settled);

        second.Hold(Jobs.Running("job-1", Jobs.ToHighlight).With(new { worker = worker.Id.Value }));
        _ = second.Client.Job.Claim(worker).NextAsync();
        await second.SettleAsync();
        Js.Same(new { found = 1 }, Assert.Single(second.Ends)["result"]);
    });
}
