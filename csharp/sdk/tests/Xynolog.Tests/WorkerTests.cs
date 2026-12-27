using System.Diagnostics;
using System.Net;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.Serialization;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    // Claims.Health copies the vitals into the health member by member. Every member of WorkerVitals, each set to a value
    // of its own, arrives in the health; a member of a type this census cannot fill fails it, so it grows with the type.
    [Fact]
    public void AWorkersHealthCarriesEveryMemberOfItsVitals()
    {
        var vitals = Activator.CreateInstance<WorkerVitals>();
        var members = typeof(WorkerVitals).GetProperties();
        foreach (var member in members) member.SetValue(vitals, VitalsSample(member));
        var health = Claims.Health(vitals, new Engine { Provider = InferenceProvider.Ollama, Model = "model" }, []);
        foreach (var member in members)
            Assert.Equal(member.GetValue(vitals), typeof(WorkerEngineHealth).GetProperty(member.Name)?.GetValue(health));
        Assert.All(typeof(WorkerEngineHealth).GetProperties(), member => Assert.NotNull(member.GetValue(health)));
        // An engine that reads files for their text has no model.
        Assert.DoesNotContain("engine", JsonSerializer.SerializeToElement(Claims.Health(vitals, null, [])).EnumerateObject().Select(member => member.Name));
    }

    private static object VitalsSample(System.Reflection.PropertyInfo member) => member.PropertyType switch
    {
        var type when type == typeof(string) => member.Name,
        var type when type == typeof(long) => (long)member.Name.Length,
        var type when type == typeof(WorkerActiveJob) =>
            new WorkerActiveJob { JobId = JobId.Parse("job-1"), Type = JobType.Mark, Since = member.Name },
        var type => throw new InvalidOperationException("No sample for the vitals member " + member.Name + " of type " + type.Name),
    };

    [Fact]
    public void JobFiltersAnswerTheSharedCases()
    {
        // The rule matches a job as the JSON it is: the case's job, all texts, written as the table's type of it holds it.
        foreach (var row in ProtocolData.JobsFilterCases(ProtocolTree.Root).Cases)
            Assert.Equal(row.Matches, WorkerRules.JobMatchesFilter(row.Filter, JsonSerializer.SerializeToElement(row.Job)));
    }

    [Fact]
    public void WorkerRetriesAnswerTheSharedCases()
    {
        foreach (var row in ProtocolData.JobsRetryCases(ProtocolTree.Root).Cases)
        {
            var failureClass = row.FailureClass is { } kind ? JsonSerializer.SerializeToElement(kind).Deserialize<FailureClass>() : (FailureClass?)null;
            Assert.Equal(row.Retries, WorkerRules.WillRetryAfter(row.RetryCount, row.MaxRetries, failureClass));
        }
    }

    [Fact]
    public async Task StopSettlesAClaimThatArrivesAfterTheWorkerStops()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var row = SurfaceStated("job", "claim");
        foreach (var example in row.Cases)
        {
            var filters = Required<JobFilter[]>(example.Args.GetProperty("options").GetProperty("accepts"));
            var worker = client.Job.Claim(new ClaimOptions { Accepts = filters });
            Assert.False(server.Emits.Reader.TryPeek(out _));
            var next = worker.NextAsync(deadline.Token);
            var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(SurfaceRequest(row), Text(claim, "channel"));
            Assert.True(JsonElement.DeepEquals(example.Sends, claim.GetProperty("payload")));

            var stop = worker.StopAsync();
            Assert.False(stop.IsCompleted);
            Assert.Null(await next);
            Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningMarkJob() });
            var (failure, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(BusChannels.JobFail.Name, Text(failure, "channel"));
            Assert.False(failure.TryGetProperty("scope", out _));
            var command = Required<JobFailCommand>(failure.GetProperty("payload"));
            Assert.Equal(DelegatedJob, command.JobId);
            Assert.True(command.WillRetry);
            Assert.Null(command.FailureClass);
            await stop.WaitAsync(deadline.Token);
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }
    }

    [Fact]
    public async Task AWorkerCannotSettleTheSameJobTwice()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new[] { new { jobType = "mark", @params = new { motivation = "highlighting" } } }));
        var worker = client.Job.Claim(new ClaimOptions { Accepts = filters });
        var next = worker.NextAsync(deadline.Token);
        var (first, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, first, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningMarkJob() });
        var job = Assert.IsType<HeldMarkJob>(await next);

        var result = new MarkJobResult.MarkJobDone(new MarkJobDone { Found = 3, Persisted = 2 });
        var completed = job.CompleteAsync(result, cancellation: deadline.Token);
        var refused = job.FailAsync("late failure", cancellation: deadline.Token);
        await completed;
        await Assert.ThrowsAsync<InvalidOperationException>(() => refused);
        Assert.True(job.Settled);
        Assert.Equal(1, worker.Vitals().JobsCompleted);

        var (completion, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusChannels.JobComplete.Name, Text(completion, "channel"));
        var (nextClaim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusOperations.JobClaim.Request.Name, Text(nextClaim, "channel"));
        Reply(server, nextClaim, BusOperations.JobClaim.Failure.Name, new { message = "No work", code = "none-pending" });
        await worker.StopAsync().WaitAsync(deadline.Token);
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    [Fact]
    public async Task AYieldWorkerNamesItsAnchorInLifecycleAndCompletion()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new[] { new { jobType = "yield", @params = new { yields = "resource" } } }));
        var worker = client.Job.Claim(new ClaimOptions { Accepts = filters });
        var next = worker.NextAsync(deadline.Token);
        var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        var annotation = ReaderCaseAnnotation();
        Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult
        {
            Response = RunningJob("job-1", JobType.Yield, 0, Members(GenerationParameters() with { Context = FocusedOn(annotation) })),
        });
        var job = Assert.IsType<HeldYieldJob>(await next);
        Assert.Equal(annotation.Id, job.AnnotationId);

        await job.StartAsync(cancellation: deadline.Token);
        var start = await ReadJobRequestAsync(server, BusChannels.JobStart.Name, deadline.Token);
        var started = Required<JobStartCommand>(start.GetProperty("payload"));
        Assert.Equal((annotation.Id, JobYield.Resource), (started.AnnotationId, started.Yields));
        await job.ProgressAsync(new JobProgress { Percentage = 50 }, deadline.Token);
        var progress = await ReadJobRequestAsync(server, BusChannels.JobReportProgress.Name, deadline.Token);
        Assert.False(progress.GetProperty("payload").TryGetProperty("yields", out _));
        var report = Required<JobReportProgressCommand>(progress.GetProperty("payload"));
        Assert.Equal(annotation.Id, report.AnnotationId);
        Assert.Equal(annotation.Id, report.Progress?.AnnotationId);

        await job.CompleteAsync(new YieldJobResult.YieldJobDone(new YieldJobDone
        {
            ResourceId = ResourceId.Parse("res-2"),
            ResourceName = "Generated",
            Truncated = false,
            Citations = 0,
            CitationsDropped = 0,
        }), cancellation: deadline.Token);
        var completed = await ReadJobRequestAsync(server, BusChannels.JobComplete.Name, deadline.Token);
        Assert.Equal(annotation.Id, Required<YieldJobCompleteCommand>(completed.GetProperty("payload")).AnnotationId);
        var (nextClaim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, nextClaim, BusOperations.JobClaim.Failure.Name, new { message = "No work", code = "none-pending" });
        await worker.StopAsync().WaitAsync(deadline.Token);
    }

    /// <summary>A job that reads a file for its text is a yield job too: its description is that kind's params, no annotation
    /// anchors it, and its start says what it yields, which no message after it does.</summary>
    [Fact]
    public async Task AWorkerIsHandedAJobForATextAndSaysWhatItYields()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new[] { new { jobType = "yield", @params = new { yields = "anchored-text", mediaType = "application/pdf" } } }));
        var worker = client.Job.Claim(new ClaimOptions { Accepts = filters });
        var next = worker.NextAsync(deadline.Token);
        var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        var parameters = new AnchoredTextJobParams { MediaType = DerivedTextMediaType.ApplicationPdf, Replaces = SumOf(NoTextLayer) };
        Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningJob("job-1", JobType.Yield, 0, Members(parameters)) });
        var job = Assert.IsType<HeldYieldJob>(await next);
        Assert.Equal(parameters, Assert.IsType<YieldJobParams.AnchoredTextJobParams>(job.Description).Value);
        Assert.Null(job.AnnotationId);

        await job.StartAsync(cancellation: deadline.Token);
        var start = await ReadJobRequestAsync(server, BusChannels.JobStart.Name, deadline.Token);
        Assert.Equal("anchored-text", Text(start.GetProperty("payload"), "yields"));
        await job.ProgressAsync(new JobProgress { Percentage = 50 }, deadline.Token);
        var progress = await ReadJobRequestAsync(server, BusChannels.JobReportProgress.Name, deadline.Token);
        Assert.False(progress.GetProperty("payload").TryGetProperty("yields", out _));
        await job.CompleteAsync(new YieldJobResult.AnchoredTextJobDone(TextAdded), cancellation: deadline.Token);
        var completed = (await ReadJobRequestAsync(server, BusChannels.JobComplete.Name, deadline.Token)).GetProperty("payload");
        Assert.True(JsonElement.DeepEquals(JsonSerializer.SerializeToElement(TextAdded), completed.GetProperty("result")), completed.GetRawText());
        Assert.False(completed.TryGetProperty("yields", out _));
        var (nextClaim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, nextClaim, BusOperations.JobClaim.Failure.Name, new { message = "No work", code = "none-pending" });
        await worker.StopAsync().WaitAsync(deadline.Token);
    }

    // WORKER-CONTRACT A4: a commit is answered on these, and the worker asks nothing else about it.
    [Fact]
    public void AWorkerThatCommitsNamesTheRepliesOfACommitInItsStream()
    {
        Assert.Equal(["mark:commit-ok", "mark:commit-failed"], WorkerRules.JobCommitChannels);
        Assert.Equal(BusRegistry.ReplyChannelsFor(BusOperations.MarkCommit.Request.Name), WorkerRules.JobCommitChannels);
    }

    [Fact]
    public async Task ABatchOfNoAnnotationsIsNoCommit()
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        await holding.Job.CommitAsync(DelegatedResource, [], cancellation: holding.Deadline);
        await holding.FailAsync();
    }

    [Fact]
    public async Task ACommitNobodyAnswersIsSentAgainAtOnceAsARequestOfItsOwn()
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        var committing = holding.Job.CommitAsync(ResourceId.Parse("res-new"), [ReaderCaseAnnotation()], [new Instrument { Name = "a" }], holding.Deadline);
        var first = await holding.CommitAsync();
        await holding.PassAsync(Holding.Each);
        var second = await holding.CommitAsync();

        Assert.True(JsonElement.DeepEquals(first.GetProperty("payload"), second.GetProperty("payload")));
        Assert.NotEqual(Text(first, "correlationId"), Text(second, "correlationId"));
        Assert.False(committing.IsCompleted, "established before the record acknowledged it");
        holding.Acknowledge(second);
        await committing;
        await holding.FailAsync();
    }

    [Fact]
    public async Task ACommitNobodyEverAnswersFailsAsItsSecondSendingDid()
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        for (var sending = 0; sending < 2; sending++)
        {
            await holding.CommitAsync();
            await holding.PassAsync(Holding.Each);
        }
        Assert.Equal(BusRequestErrorCode.Timeout, (await Assert.ThrowsAsync<BusRequestError>(() => committing)).Code);
        await holding.FailAsync();
    }

    // An answer that cannot be read is no yes, and no refusal either.
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task ACommitAnsweredWithWhatCannotBeReadIsSentAgainOnce(bool twice)
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        holding.AnswerUnreadably(await holding.CommitAsync());
        await holding.PassAsync(Holding.Again);
        var second = await holding.CommitAsync();
        if (twice)
        {
            holding.AnswerUnreadably(second);
            Assert.Equal(TransportErrorCode.Error, (await Assert.ThrowsAsync<TransportError>(() => committing)).Code);
        }
        else
        {
            holding.Acknowledge(second);
            await committing;
        }
        await holding.FailAsync();
    }

    /// <summary>The codes a failure may state: each the wire lists, one from a later peer, and none.</summary>
    public static TheoryData<string?> StatedCodes =>
        [.. Enum.GetValues<CommandErrorCode>().Select(WireEnumConverter<CommandErrorCode>.Wire), "not-a-code-yet", null];

    [Theory]
    [MemberData(nameof(StatedCodes))]
    public async Task ACommitAnsweredWithAFailureIsSentAgainExactlyWhenTheFollowRuleNamesItsCode(string? stated)
    {
        CommandErrorCode? listed = null;
        foreach (var code in Enum.GetValues<CommandErrorCode>())
            if (WireEnumConverter<CommandErrorCode>.Wire(code) == stated) listed = code;
        var expected = FailureCodes.Of(listed);

        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        holding.Refuse(await holding.CommitAsync(), stated);
        if (ProtocolFacts.RetryFollow(RequestFailureCode.OfBusRequest(expected)))
        {
            await holding.PassAsync(Holding.Again);
            holding.Acknowledge(await holding.CommitAsync());
            await committing;
        }
        else
        {
            var refused = await Assert.ThrowsAsync<BusRequestError>(() => committing);
            Assert.Equal(expected, refused.Code);
            Assert.Equal("refused", refused.Message);
        }
        await holding.FailAsync();
    }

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
    public async Task ACommitTheGatewayDoesNotTakeIsSentAgainExactlyWhenTheFollowRuleNamesItsCode(HttpStatusCode status)
    {
        var expected = TransportErrorCode.Of((int)status);
        var emits = 0;
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler
        {
            // The claim is the first emit, and the commit the second.
            EmitStatus = _ => Interlocked.Increment(ref emits) == 2 ? status : HttpStatusCode.Accepted,
        });
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        await holding.CommitAsync();
        if (ProtocolFacts.RetryFollow(RequestFailureCode.OfTransport(expected)))
        {
            await holding.PassAsync(Holding.Again);
            holding.Acknowledge(await holding.CommitAsync());
            await committing;
        }
        else
        {
            Assert.Equal(expected, (await Assert.ThrowsAsync<TransportError>(() => committing)).Code);
        }
        await holding.FailAsync();
    }

    // A commit has 2468 ms. Sent again after 900, it is sent at 0, 900 and 1800, and is over at 1800; after 2468, its
    // second sending would begin at the end of its time.
    [Theory]
    [InlineData(900, 3)]
    [InlineData(2468, 1)]
    public async Task ACommitIsOverAtOnceWhenItsNextSendingWouldBeginAfterItsTime(int againMs, int sendings)
    {
        var again = TimeSpan.FromMilliseconds(againMs);
        using var holding = await Holding.BeginAsync(again, new Handler());
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        for (var sending = 1; sending <= sendings; sending++)
        {
            holding.Refuse(await holding.CommitAsync(), "peer-unavailable");
            if (sending < sendings) await holding.PassAsync(again);
        }
        Assert.Equal(BusRequestErrorCode.PeerUnavailable, (await Assert.ThrowsAsync<BusRequestError>(() => committing)).Code);
        await holding.FailAsync();
    }

    // A wait can end late, as on a machine that slept.
    [Fact]
    public async Task ACommitWhoseWaitEndsAfterItsTimeIsNotSentAgain()
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        await holding.WaitingAsync(betweenSendings: true);
        holding.Clock.Advance(2 * Holding.Each);
        Assert.Equal(BusRequestErrorCode.PeerUnavailable, (await Assert.ThrowsAsync<BusRequestError>(() => committing)).Code);
        await holding.FailAsync();
    }

    // Its third sending, at 1800 of its 2468 ms, is given the 668 that are left, and is the last though it is the first
    // that nobody answers.
    [Fact]
    public async Task ASendingIsGivenNoMoreThanWhatIsLeftOfItsCommitsTime()
    {
        var again = TimeSpan.FromMilliseconds(900);
        using var holding = await Holding.BeginAsync(again, new Handler());
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        for (var sending = 1; sending <= 2; sending++)
        {
            holding.Refuse(await holding.CommitAsync(), "peer-unavailable");
            await holding.PassAsync(again);
        }
        await holding.CommitAsync();
        await holding.PassAsync(TimeSpan.FromMilliseconds(668));
        Assert.Equal(BusRequestErrorCode.Timeout, (await Assert.ThrowsAsync<BusRequestError>(() => committing)).Code);
        await holding.FailAsync();
    }

    // The clock stands still, so whatever waited for the commit's next moment would wait for good.
    [Theory]
    [InlineData("job:complete", false)]
    [InlineData("job:complete", true)]
    [InlineData("job:fail", false)]
    [InlineData("job:fail", true)]
    [InlineData("job:cancel", false)]
    [InlineData("job:cancel", true)]
    public async Task ASettleDoesNotWaitForACommitWhichFailsAsClosed(string outcome, bool betweenSendings)
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        await holding.WaitingAsync(betweenSendings);

        await (outcome switch
        {
            "job:complete" => holding.Job.CompleteAsync(new MarkJobResult.MarkJobDone(new MarkJobDone { Found = 1, Persisted = 0 }), cancellation: holding.Deadline),
            "job:fail" => holding.Job.FailAsync("the batch was not saved", cancellation: holding.Deadline),
            "job:cancel" => holding.Job.CancelAsync(cancellation: holding.Deadline),
            _ => throw new InvalidOperationException("No settle says " + outcome),
        }).WaitAsync(holding.Deadline);

        Assert.Equal(BusRequestErrorCode.Closed, (await Assert.ThrowsAsync<BusRequestError>(() => committing.WaitAsync(holding.Deadline))).Code);
        await holding.SettledAsync(outcome);
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task AWorkerThatStopsDoesNotWaitForACommitWhichFailsAsClosed(bool betweenSendings)
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        await holding.WaitingAsync(betweenSendings);

        await holding.Worker.StopAsync().WaitAsync(holding.Deadline);

        Assert.Equal(BusRequestErrorCode.Closed, (await Assert.ThrowsAsync<BusRequestError>(() => committing.WaitAsync(holding.Deadline))).Code);
        await holding.NoCommitWaitsAsync();
        var failed = await ReadJobRequestAsync(holding.Server, BusChannels.JobFail.Name, holding.Deadline);
        Assert.Equal("The worker stopped while it held the job", Text(failed.GetProperty("payload"), "error"));
        Assert.False(holding.Server.Emits.Reader.TryPeek(out _), "the batch is not sent again");
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task ACommitItsCallerAbandonsEndsAsCancelledAndIsNotSentAgain(bool betweenSendings)
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        using var caller = new CancellationTokenSource();
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: caller.Token);
        await holding.WaitingAsync(betweenSendings);

        await caller.CancelAsync();

        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => committing.WaitAsync(holding.Deadline));
        Assert.False(holding.Job.Settled);
        await holding.FailAsync();
    }

    // WORKER-CONTRACT X1: the work is told, and the commit goes on.
    [Fact]
    public async Task ACancellationAskedOfTheJobEndsNoCommit()
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        var committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        await holding.WaitingAsync(betweenSendings: true);
        PushJobFrame(holding.Server, BusChannels.JobCancelRequested, new JobCancelRequest { JobId = DelegatedJob });
        while (!holding.Job.Cancelled.IsCancellationRequested) await Task.Delay(1, holding.Deadline);

        holding.Clock.Advance(Holding.Again);
        holding.Acknowledge(await holding.CommitAsync());
        await committing;
        await holding.FailAsync();
    }

    [Fact]
    public async Task ACommitSendsTheBatchItWasCalledWithWhateverItsCallerDoesWithItsLists()
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        var annotations = new List<Annotation> { ReaderCaseAnnotation() };
        var instrument = new List<Instrument> { new() { Name = "a" } };
        var committing = holding.Job.CommitAsync(DelegatedResource, annotations, instrument, holding.Deadline);
        var first = await holding.CommitAsync();
        annotations.Clear();
        instrument.Clear();
        await holding.PassAsync(Holding.Each);
        var second = await holding.CommitAsync();

        Assert.Equal(1, second.GetProperty("payload").GetProperty("annotations").GetArrayLength());
        Assert.True(JsonElement.DeepEquals(first.GetProperty("payload"), second.GetProperty("payload")));
        holding.Acknowledge(second);
        await committing;
        await holding.FailAsync();
    }

    // WORKER-CONTRACT T1: whatever trace the code that commits is in.
    [Fact]
    public async Task EverySendingOfACommitIsInTheJobsTrace()
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        await holding.Server.EmitTraces.Reader.ReadAsync(holding.Deadline);
        Task committing;
        using (new Activity("elsewhere").Start())
            committing = holding.Job.CommitAsync(DelegatedResource, [ReaderCaseAnnotation()], cancellation: holding.Deadline);
        holding.Refuse(await holding.CommitAsync(), "peer-unavailable");
        await holding.PassAsync(Holding.Again);
        await holding.CommitAsync();
        await holding.PassAsync(Holding.Each);
        holding.Acknowledge(await holding.CommitAsync());
        await committing;

        for (var sending = 0; sending < 3; sending++)
            Assert.Equal(holding.Job.Trace.TraceId.ToHexString(), (await holding.Server.EmitTraces.Reader.ReadAsync(holding.Deadline))?.Split('-')[1]);
        await holding.FailAsync();
    }

    [Fact]
    public async Task ASettledJobCommitsNothing()
    {
        using var holding = await Holding.BeginAsync(Holding.Again, new Handler());
        await holding.FailAsync();
        foreach (var batch in new Annotation[][] { [ReaderCaseAnnotation()], [] })
            await Assert.ThrowsAsync<InvalidOperationException>(() => holding.Job.CommitAsync(DelegatedResource, batch, cancellation: holding.Deadline));
        Assert.False(holding.Server.Emits.Reader.TryPeek(out _));
    }

    /// <summary>A worker that holds a mark job, its stream naming the channels a commit is answered on, and the gateway it
    /// commits to, which answers nothing of itself. Its clock moves only where the test moves it, and no other timer on it
    /// is as long as a commit's waits. An emit is tried once, so a commit is sent again only by its own rule.</summary>
    private sealed class Holding : IDisposable
    {
        internal static readonly TimeSpan Each = TimeSpan.FromMilliseconds(1234);
        internal static readonly TimeSpan Again = TimeSpan.FromMilliseconds(321);
        private readonly HttpClient http;
        private readonly XynologClient client;
        private readonly CancellationTokenSource deadline;
        private readonly TimeSpan again;

        private Holding(TimeSpan again, Handler server, HttpClient http, TestClock clock, XynologClient client, CancellationTokenSource deadline, Claims worker, HeldMarkJob job)
        {
            this.again = again;
            Server = server;
            this.http = http;
            Clock = clock;
            this.client = client;
            this.deadline = deadline;
            Worker = worker;
            Job = job;
        }

        internal Handler Server { get; }
        internal TestClock Clock { get; }
        internal Claims Worker { get; }
        internal HeldMarkJob Job { get; }
        internal CancellationToken Deadline => deadline.Token;

        /// <summary>Holds a job whose commits, sent to <paramref name="server"/>, are sent again after
        /// <paramref name="again"/>.</summary>
        internal static async Task<Holding> BeginAsync(TimeSpan again, Handler server)
        {
            var http = new HttpClient(server);
            var clock = new TestClock();
            var transport = new HttpTransport("http://unit.test", "token",
                WorkerRules.JobClaimChannels.Concat(WorkerRules.JobCommitChannels),
                new TransportTiming { EmitRetry = new RetryBudget { Attempts = 1, InitialDelayMs = 1, MaxDelayMs = 1 } },
                httpClient: http, timeProvider: clock);
            var client = new XynologClient(transport, new ClientTiming());
            var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(30));
            await OpenAsync(transport);
            var worker = client.Job.Claim(new ClaimOptions
            {
                Accepts = HighlightingFilters(),
                MarkCommitTimeoutMs = (long)Each.TotalMilliseconds,
                MarkCommitAgainMs = (long)again.TotalMilliseconds,
            });
            var next = worker.NextAsync(deadline.Token);
            var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningMarkJob() });
            return new Holding(again, server, http, clock, client, deadline, worker, Assert.IsType<HeldMarkJob>(await next));
        }

        /// <summary>The next message the worker sent, which is a commit.</summary>
        internal Task<JsonElement> CommitAsync() => ReadJobRequestAsync(Server, BusOperations.MarkCommit.Request.Name, Deadline);

        internal void Acknowledge(JsonElement commit) => Reply(Server, commit, BusOperations.MarkCommit.Result.Name,
            new MarkCommitOk { Response = new MarkCommitOkResponse { Persisted = 1, AnnotationIds = [ReaderCaseAnnotation().Id] } });

        internal void AnswerUnreadably(JsonElement commit) => Reply(Server, commit, BusOperations.MarkCommit.Result.Name, new { });

        internal void Refuse(JsonElement commit, string? code)
        {
            var failure = new JsonObject { ["message"] = "refused" };
            if (code is not null) failure["code"] = code;
            Reply(Server, commit, BusOperations.MarkCommit.Failure.Name, failure);
        }

        /// <summary>Lets <paramref name="wait"/> pass, once something waits for just that long.</summary>
        internal async Task PassAsync(TimeSpan wait)
        {
            await Clock.WaitForAsync(wait);
            Clock.Advance(wait);
        }

        /// <summary>Once the commit just called waits: for the answer to its first sending, or, with that one refused, to
        /// be sent again.</summary>
        internal async Task WaitingAsync(bool betweenSendings)
        {
            var commit = await CommitAsync();
            if (!betweenSendings) return;
            Refuse(commit, "peer-unavailable");
            await Clock.WaitForAsync(Again);
        }

        /// <summary>Returns once nothing of a commit waits, for an answer or to be sent again: no later moment has it
        /// send more.</summary>
        internal async Task NoCommitWaitsAsync()
        {
            await Clock.WaitForNoneAsync(Each);
            await Clock.WaitForNoneAsync(again);
        }

        /// <summary>Fails the job, once nothing of a commit waits, which is the next the gateway hears of the
        /// worker.</summary>
        internal async Task FailAsync()
        {
            await NoCommitWaitsAsync();
            await Job.FailAsync("the batch was not saved", cancellation: Deadline);
            await SettledAsync(BusChannels.JobFail.Name);
        }

        /// <summary>The job was settled with <paramref name="outcome"/>, and all the worker sends after it is its next
        /// claim.</summary>
        internal async Task SettledAsync(string outcome)
        {
            await ReadJobRequestAsync(Server, outcome, Deadline);
            await NoCommitWaitsAsync();
            var (claim, _) = await Server.Emits.Reader.ReadAsync(Deadline);
            Assert.Equal(BusOperations.JobClaim.Request.Name, Text(claim, "channel"));
            Reply(Server, claim, BusOperations.JobClaim.Failure.Name, new { message = "No work", code = "none-pending" });
            await Worker.StopAsync().WaitAsync(Deadline);
            Assert.False(Server.Emits.Reader.TryPeek(out _));
        }

        public void Dispose()
        {
            client.Dispose();
            http.Dispose();
            Server.Dispose();
            deadline.Dispose();
        }
    }

    // WORKER-CONTRACT L9: a start, each commit, and the completion or the failure that settles a job carry the instrument
    // their own call was given, and none where it was given none. Every other call here is given one, under a name of its
    // own, so one the job kept would be seen on the next.
    [Theory]
    [InlineData(JobType.Mark, false, true)]
    [InlineData(JobType.Mark, false, false)]
    [InlineData(JobType.Yield, false, true)]
    [InlineData(JobType.Yield, false, false)]
    [InlineData(JobType.Mark, true, true)]
    [InlineData(JobType.Mark, true, false)]
    public async Task AHeldJobsMessagesEachCarryTheInstrumentTheirOwnCallWasGiven(JobType type, bool fails, bool given)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token",
            WorkerRules.JobClaimChannels.Concat(WorkerRules.JobCommitChannels), new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var annotation = ReaderCaseAnnotation();
        server.Answer = sent =>
        {
            if (Text(sent, "channel") == BusOperations.MarkCommit.Request.Name)
                Reply(server, sent, BusOperations.MarkCommit.Result.Name, new MarkCommitOk { Response = new MarkCommitOkResponse { Persisted = 1, AnnotationIds = [annotation.Id] } });
        };
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new object[] { new { jobType = "mark", @params = new { motivation = "highlighting" } }, new { jobType = "yield", @params = new { yields = "resource" } } }));
        var worker = client.Job.Claim(new ClaimOptions { Accepts = filters });
        var next = worker.NextAsync(deadline.Token);
        var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult
        {
            Response = type == JobType.Mark ? RunningMarkJob() : RunningJob("job-1", type, 0, Members(GenerationParameters())),
        });
        var job = await next ?? throw new InvalidOperationException("No job was handed out");

        await HoldAsync("start", BusChannels.JobStart.Name, instrument => job.StartAsync(instrument, deadline.Token));
        foreach (var commit in new[] { "first commit", "second commit" })
            await HoldAsync(commit, BusOperations.MarkCommit.Request.Name, instrument => job.CommitAsync(job.ResourceId, [annotation], instrument, deadline.Token));
        if (fails) await HoldAsync("failure", BusChannels.JobFail.Name, instrument => job.FailAsync("the model did not answer", instrument: instrument, cancellation: deadline.Token));
        else await HoldAsync("completion", BusChannels.JobComplete.Name, CompleteAsync);

        var (nextClaim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, nextClaim, BusOperations.JobClaim.Failure.Name, new { message = "No work", code = "none-pending" });
        await worker.StopAsync().WaitAsync(deadline.Token);

        async Task HoldAsync(string call, string channel, Func<Instrument[]?, Task> make)
        {
            await make(given ? [new Instrument { Name = call }] : null);
            var payload = (await ReadJobRequestAsync(server, channel, deadline.Token)).GetProperty("payload");
            Assert.Equal(given ? "[{\"name\":\"" + call + "\"}]" : null, payload.TryGetProperty("instrument", out var instrument) ? instrument.GetRawText() : null);
            given = !given;
        }

        Task CompleteAsync(Instrument[]? instrument) => job switch
        {
            HeldMarkJob marking => marking.CompleteAsync(new MarkJobResult.MarkJobDone(new MarkJobDone { Found = 2, Persisted = 2 }), instrument, deadline.Token),
            HeldYieldJob generating => generating.CompleteAsync(new YieldJobResult.YieldJobDone(new YieldJobDone
            {
                ResourceId = ResourceId.Parse("res-2"),
                ResourceName = "Generated",
                Truncated = false,
                Citations = 0,
                CitationsDropped = 0,
            }), instrument, deadline.Token),
            var other => throw new InvalidOperationException("Held as neither verb's: " + other),
        };
    }

    // WORKER-CONTRACT L8 and L9: a worker stopped while it holds a job fails it in the SDK's own words, which are not the
    // worker's code's, so they carry no instrument, though its start did.
    [Fact]
    public async Task AWorkerStoppedWhileItHoldsAJobFailsItWithNoInstrument()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var worker = client.Job.Claim(new ClaimOptions { Accepts = HighlightingFilters() });
        var next = worker.NextAsync(deadline.Token);
        var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningMarkJob() });
        var job = Assert.IsType<HeldMarkJob>(await next);
        await job.StartAsync([new Instrument { Name = "gemma3:27b", Provider = "ollama" }], deadline.Token);
        var started = await ReadJobRequestAsync(server, BusChannels.JobStart.Name, deadline.Token);
        Assert.True(started.GetProperty("payload").TryGetProperty("instrument", out _));

        await worker.StopAsync().WaitAsync(deadline.Token);
        var failed = await ReadJobRequestAsync(server, BusChannels.JobFail.Name, deadline.Token);
        const string failure = """
            {"resourceId":"res-1","jobId":"job-1","jobType":"mark","attempt":1,"error":"The worker stopped while it held the job","willRetry":true}
            """;
        Assert.True(JsonElement.DeepEquals(JsonSerializer.Deserialize<JsonElement>(failure), failed.GetProperty("payload")),
            failed.GetProperty("payload").GetRawText());
    }

    // A job whose params are not its job type's is failed at once, deterministically, and never handed out: no job:start,
    // no refusal, and the worker claims again straight away.
    [Fact]
    public async Task AJobWhoseParamsAreNotItsJobTypesIsFailedAtOnceAndNeverHandedOut()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new object[] { new { jobType = "mark", @params = new { motivation = "highlighting" } }, new { jobType = "yield", @params = new { yields = "resource" } } }));
        var worker = client.Job.Claim(new ClaimOptions { Accepts = filters });
        await using var refused = worker.Refused(deadline.Token).GetAsyncEnumerator();
        var told = refused.MoveNextAsync().AsTask();
        var next = worker.NextAsync(deadline.Token);

        var untitled = Members(GenerationParameters());
        untitled.Remove("title");
        // A null where the context allows none is a fault, not an absence.
        var context = Members(FocusedOn(ReaderCaseAnnotation()));
        context["semanticContext"] = null;
        var unread = Members(GenerationParameters());
        unread["context"] = context;
        var malformed = new (JobRunning Job, string Failure)[]
        {
            (RunningJob("job-1", JobType.Yield, 0, untitled), """
                {"resourceId":"res-1","jobId":"job-1","jobType":"yield","attempt":1,"error":"the params of a `yield` job are not `YieldJobParams`'s: it has no `title`","failureClass":"deterministic","willRetry":false}
                """),
            (RunningJob("job-2", JobType.Mark, 1, new JsonObject { ["motivation"] = "highlighting", ["density"] = "many" }), """
                {"resourceId":"res-1","jobId":"job-2","jobType":"mark","attempt":2,"error":"the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed","failureClass":"deterministic","willRetry":false}
                """),
            (RunningJob("job-3", JobType.Yield, 0, unread), """
                {"resourceId":"res-1","jobId":"job-3","jobType":"yield","attempt":1,"error":"the params of a `yield` job are not `YieldJobParams`'s: its `context.semanticContext` is malformed","failureClass":"deterministic","willRetry":false}
                """),
        };
        foreach (var (job, failure) in malformed)
        {
            var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(BusOperations.JobClaim.Request.Name, Text(claim, "channel"));
            await server.EmitTraces.Reader.ReadAsync(deadline.Token);
            // The job is dispatched in a trace of its own, which its failure continues.
            var traceId = job.Metadata.Id.Value.Replace("job-", "4bf92f3577b34da6a3ce929d0e0e473", StringComparison.Ordinal);
            var claimed = Members(new JobClaimedResult { Response = job });
            claimed["_trace"] = new JsonObject { ["traceparent"] = "00-" + traceId + "-00f067aa0ba902b7-01" };
            Reply(server, claim, BusOperations.JobClaim.Result.Name, claimed);
            var (failed, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(BusChannels.JobFail.Name, Text(failed, "channel"));
            Assert.True(JsonElement.DeepEquals(JsonSerializer.Deserialize<JsonElement>(failure), failed.GetProperty("payload")),
                failed.GetProperty("payload").GetRawText());
            Assert.StartsWith("00-" + traceId + "-", await server.EmitTraces.Reader.ReadAsync(deadline.Token));
        }
        var (fourth, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusOperations.JobClaim.Request.Name, Text(fourth, "channel"));
        Reply(server, fourth, BusOperations.JobClaim.Result.Name, new JobClaimedResult
        {
            Response = RunningJob("job-4", JobType.Mark, 0, new JsonObject { ["motivation"] = "highlighting" }),
        });
        Assert.Equal(JobId.Parse("job-4"), Assert.IsType<HeldMarkJob>(await next).JobId);
        Assert.False(server.Emits.Reader.TryPeek(out _), "no job:start for any");

        await worker.StopAsync().WaitAsync(deadline.Token);
        Assert.False(await told.WaitAsync(deadline.Token), "none is a refusal");
    }

    // worker/job-trace-traceless (WORKER-CONTRACT T1): a job whose reply carried no trace has one of its own all the same,
    // begun as the reply is read: the failure the SDK sends for params not its job type's is in it, a held job states it
    // and every message the job sends is in it though the code sending it is in no trace, and it is no claim's and no
    // other job's.
    [Fact]
    public async Task AJobHandedOverInNoTraceHasATraceOfItsOwn()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new object[] { new { jobType = "mark", @params = new { motivation = "highlighting" } }, new { jobType = "yield", @params = new { yields = "resource" } } }));
        var worker = client.Job.Claim(new ClaimOptions { Accepts = filters });
        var next = worker.NextAsync(deadline.Token);
        var claimTraces = new List<string?>();
        async Task<(JsonElement Body, string? Trace)> SentAsync()
        {
            var (body, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            return (body, await server.EmitTraces.Reader.ReadAsync(deadline.Token));
        }
        static string? TraceOf(string? traceparent) => traceparent?.Split('-')[1];

        var untitled = Members(GenerationParameters());
        untitled.Remove("title");
        var (first, firstTrace) = await SentAsync();
        claimTraces.Add(TraceOf(firstTrace));
        Reply(server, first, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningJob("job-1", JobType.Yield, 0, untitled) });
        var (failed, failedTrace) = await SentAsync();
        Assert.Equal(BusChannels.JobFail.Name, Text(failed, "channel"));
        var malformedTrace = TraceOf(failedTrace) ?? throw new InvalidOperationException("The SDK's job:fail was sent under no trace");

        var (second, secondTrace) = await SentAsync();
        Assert.Equal(BusOperations.JobClaim.Request.Name, Text(second, "channel"));
        claimTraces.Add(TraceOf(secondTrace));
        Reply(server, second, BusOperations.JobClaim.Result.Name, new JobClaimedResult
        {
            Response = RunningJob("job-2", JobType.Mark, 0, new JsonObject { ["motivation"] = "highlighting" }),
        });
        var job = Assert.IsType<HeldMarkJob>(await next);
        Assert.NotEqual(default, job.Trace);
        var held = job.Trace.TraceId.ToHexString();
        await job.StartAsync(cancellation: deadline.Token);
        var (started, startedTrace) = await SentAsync();
        Assert.Equal(BusChannels.JobStart.Name, Text(started, "channel"));
        Assert.Equal(held, TraceOf(startedTrace));
        await job.CompleteAsync(new MarkJobResult.MarkJobDone(new MarkJobDone { Found = 9, Persisted = 7 }), cancellation: deadline.Token);
        var (completed, completedTrace) = await SentAsync();
        Assert.Equal(BusChannels.JobComplete.Name, Text(completed, "channel"));
        Assert.Equal(held, TraceOf(completedTrace));

        var (third, thirdTrace) = await SentAsync();
        Assert.Equal(BusOperations.JobClaim.Request.Name, Text(third, "channel"));
        claimTraces.Add(TraceOf(thirdTrace));
        Reply(server, third, BusOperations.JobClaim.Failure.Name, new { message = "No work", code = "none-pending" });
        await worker.StopAsync().WaitAsync(deadline.Token);

        Assert.NotEqual(malformedTrace, held);
        Assert.DoesNotContain(malformedTrace, claimTraces);
        Assert.DoesNotContain(held, claimTraces);
    }

    // WORKER-CONTRACT R3 (heldJob's description): a held job gives its params as the worker read them, typed by its
    // verb, so whoever holds it reads them there. Each case's job is claimed, and its description is the params the
    // case's claimed step states, without what the dispatcher adds: the members JobParams declares.
    [Theory]
    [InlineData("lifecycle")]
    [InlineData("anchored-job")]
    public async Task AHeldJobGivesItsParamsAsItsVerbsDescription(string name)
    {
        var corpus = JsonNode.Parse(ProtocolData.WorkerSuite(ProtocolTree.Root).Single(found => found.Name == name).Json.GetRawText())
            ?? throw new InvalidOperationException(name + " is null");
        var names = new Dictionary<string, JsonNode?>(StringComparer.Ordinal)
        {
            ["r1"] = "r1",
            ["client"] = "did:web:example.org:users:client",
        };
        JsonNode? Resolved(JsonNode? node) => node switch
        {
            JsonObject { Count: 1 } bound when bound["$var"] is JsonValue variable => names[variable.GetValue<string>()]?.DeepClone(),
            JsonObject members => new JsonObject(members.Select(member => KeyValuePair.Create(member.Key, Resolved(member.Value)))),
            JsonArray items => new JsonArray(items.Select(Resolved).ToArray()),
            _ => node?.DeepClone(),
        };
        JsonNode? claimed = null;
        foreach (var step in (corpus["steps"] ?? throw new InvalidOperationException(name + " has no steps")).AsArray())
        {
            if (step?["let"] is JsonObject bindings)
                foreach (var binding in bindings) names[binding.Key] = Resolved(binding.Value);
            claimed ??= Resolved(step?["claimed"]);
        }
        var held = Required<JobParams>(JsonSerializer.SerializeToElement(claimed?["params"] ?? throw new InvalidOperationException(name + " claims no job")));
        var stated = JsonSerializer.SerializeToNode(held.AdditionalProperties) ?? throw new InvalidOperationException(name + ": no params");

        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var worker = client.Job.Claim(new ClaimOptions { Accepts = Required<JobFilter[]>(JsonSerializer.SerializeToElement(names["accepts"])) });
        var next = worker.NextAsync(deadline.Token);
        var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, claim, BusOperations.JobClaim.Result.Name, new JsonObject { ["response"] = names["job"]?.DeepClone() });
        JsonNode? description = await next switch
        {
            HeldMarkJob marking => JsonSerializer.SerializeToNode(marking.Description),
            HeldYieldJob generating => JsonSerializer.SerializeToNode(generating.Description),
            var other => throw new InvalidOperationException("Held as neither verb's: " + other),
        };
        await worker.StopAsync().WaitAsync(deadline.Token);

        Assert.True(JsonNode.DeepEquals(stated, description), name + ": the description is " + description?.ToJsonString() + ", not " + stated.ToJsonString());
    }

    // WORKER-CONTRACT T1: the fresh trace of a job whose reply carried none is the one the reply's bus.recv span began, in
    // no other, when the tracing the process installed records that span (the sampled flag, 01; the tracer may set
    // others, as .NET's does its random trace id's 02). With nothing listening, or a sampler that drops the span, it is
    // a trace of the job's own, written unsampled, -00: the dropped span's ids are handed on to nothing.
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
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var worker = client.Job.Claim(new ClaimOptions
        {
            Accepts = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new object[] { new { jobType = "mark", @params = new { motivation = "highlighting" } } })),
        });
        var next = worker.NextAsync(deadline.Token);
        var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        await server.EmitTraces.Reader.ReadAsync(deadline.Token);
        Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult
        {
            Response = RunningJob("job-1", JobType.Mark, 0, new JsonObject { ["motivation"] = "highlighting" }),
        });
        var job = Assert.IsType<HeldMarkJob>(await next);
        await job.StartAsync(cancellation: deadline.Token);
        var (started, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusChannels.JobStart.Name, Text(started, "channel"));
        var traceparent = (await server.EmitTraces.Reader.ReadAsync(deadline.Token) ?? throw new InvalidOperationException("job:start was sent under no trace")).Split('-');
        await worker.StopAsync().WaitAsync(deadline.Token);

        Assert.Equal(job.Trace.TraceId.ToHexString(), traceparent[1]);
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
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task CancellationAtClaimHandoverIsRoutedInReceiveOrder(bool afterReply)
    {
        var acknowledged = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        using var server = new Handler
        {
            BeforeEmitReply = (body, cancellation) => Text(body, "channel") == BusOperations.JobClaim.Request.Name
                ? acknowledged.Task.WaitAsync(cancellation) : Task.CompletedTask,
        };
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var example = SurfaceStated("job", "claim").Cases[0];
        var worker = client.Job.Claim(new ClaimOptions { Accepts = Required<JobFilter[]>(example.Sends.GetProperty("accepts")) });
        var next = worker.NextAsync(deadline.Token);
        var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);

        var job = RunningMarkJob();
        void Answer() => Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = job });
        if (afterReply) Answer();
        PushJobFrame(server, BusChannels.JobCancelRequested, new JobCancelRequest { JobId = DelegatedJob });
        if (!afterReply) Answer();
        PushJobFrame(server, BusChannels.JobQueued, new JobQueuedEvent.MarkJobQueuedEvent(new MarkJobQueuedEvent
        {
            JobId = JobId.Parse("other-job"),
            ResourceId = DelegatedResource,
            UserId = job.Metadata.UserId,
            Params = Highlighting(),
        }));
        while (worker.Vitals().LastQueuedEventAt is null) await Task.Delay(1, deadline.Token);

        acknowledged.SetResult();
        var held = Assert.IsType<HeldMarkJob>(await next);
        Assert.Equal(afterReply, held.Cancelled.IsCancellationRequested);
        await worker.StopAsync().WaitAsync(deadline.Token);
    }

    [Fact]
    public async Task ARefusedAnnouncementIsHeardAndClaimsAsAMatchingOneDoes()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var worker = client.Job.Claim(new ClaimOptions { Accepts = HighlightingFilters() });
        var next = worker.NextAsync(deadline.Token);
        var (first, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, first, BusOperations.JobClaim.Failure.Name, new { message = "No pending job matches", code = "none-pending" });
        Assert.Null(worker.Vitals().LastQueuedEventAt);

        // No filter can be compared with what cannot be read.
        PushRawFrame(server, BusChannels.JobQueued.Name, "job-8");
        var (second, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusOperations.JobClaim.Request.Name, Text(second, "channel"));
        Assert.NotNull(worker.Vitals().LastQueuedEventAt);
        Reply(server, second, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningMarkJob() });
        Assert.Equal(DelegatedJob, Assert.IsType<HeldMarkJob>(await next).JobId);
        await worker.StopAsync().WaitAsync(deadline.Token);
    }

    [Fact]
    public async Task ARefusedAnnouncementWhileAClaimIsInFlightEarnsOneMoreClaim()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var worker = client.Job.Claim(new ClaimOptions { Accepts = HighlightingFilters() });
        var next = worker.NextAsync(deadline.Token);
        var (first, _) = await server.Emits.Reader.ReadAsync(deadline.Token);

        PushRawFrame(server, BusChannels.JobQueued.Name, "job-9");
        while (worker.Vitals().LastQueuedEventAt is null) await Task.Delay(1, deadline.Token);
        Assert.False(server.Emits.Reader.TryPeek(out _), "one claim is in flight at a time");
        Reply(server, first, BusOperations.JobClaim.Failure.Name, new { message = "No pending job matches", code = "none-pending" });
        var (second, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusOperations.JobClaim.Request.Name, Text(second, "channel"));
        Reply(server, second, BusOperations.JobClaim.Failure.Name, new { message = "No pending job matches", code = "none-pending" });
        await worker.StopAsync().WaitAsync(deadline.Token);
        Assert.Null(await next);
        Assert.False(server.Emits.Reader.TryPeek(out _), "and exactly one");
    }

    [Fact]
    public async Task ARefusedAnnouncementWhileAJobIsHeldIsHeardAndIgnored()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var worker = client.Job.Claim(new ClaimOptions { Accepts = HighlightingFilters() });
        var next = worker.NextAsync(deadline.Token);
        var (first, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, first, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningMarkJob() });
        var job = Assert.IsType<HeldMarkJob>(await next);

        PushRawFrame(server, BusChannels.JobQueued.Name, "job-8");
        while (worker.Vitals().LastQueuedEventAt is null) await Task.Delay(1, deadline.Token);
        Assert.False(server.Emits.Reader.TryPeek(out _));
        await job.CompleteAsync(new MarkJobResult.MarkJobDone(new MarkJobDone { Found = 0, Persisted = 0 }), cancellation: deadline.Token);
        var (completion, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusChannels.JobComplete.Name, Text(completion, "channel"));
        var (settled, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusOperations.JobClaim.Request.Name, Text(settled, "channel"));
        Reply(server, settled, BusOperations.JobClaim.Failure.Name, new { message = "No pending job matches", code = "none-pending" });
        await worker.StopAsync().WaitAsync(deadline.Token);
        Assert.False(server.Emits.Reader.TryPeek(out _), "the settle claims, and nothing was owed");
    }

    // Of the claims refused before anyone reads the refusals, the latest errorsKeptForFirstReaderCount
    // (protocol/specs/src/client/timing.json) are kept, the oldest dropped beyond that: the first reader hears those, in
    // the order refused.
    [Fact]
    public async Task TheFirstReaderOfRefusalsNobodyReadHearsTheLatestInOrder()
    {
        var most = Timings.ErrorsKeptForFirstReaderCount;
        var details = Enumerable.Range(0, most + 3).Select(at => $"refusal {at}").ToArray();
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        var worker = client.Job.Claim(new ClaimOptions { Accepts = HighlightingFilters() });
        var next = worker.NextAsync(deadline.Token);
        foreach (var detail in details)
        {
            var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(BusOperations.JobClaim.Request.Name, Text(claim, "channel"));
            Reply(server, claim, BusOperations.JobClaim.Failure.Name, new { message = detail, code = "unauthorized" });
            PushRawFrame(server, BusChannels.JobQueued.Name, "job-8");
        }
        // A claim is made only once the one before it has said its refusal, so by this one each has been said.
        var (last, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, last, BusOperations.JobClaim.Failure.Name, new { message = "No pending job matches", code = "none-pending" });

        await using var refused = worker.Refused(deadline.Token).GetAsyncEnumerator();
        var told = refused.MoveNextAsync().AsTask();
        await worker.StopAsync().WaitAsync(deadline.Token);
        var heard = new List<string>();
        while (await told.WaitAsync(deadline.Token))
        {
            heard.Add(refused.Current.Message);
            told = refused.MoveNextAsync().AsTask();
        }
        Assert.Equal(details.TakeLast(most), heard);
        Assert.Null(await next);
    }

    // Of the stalls found before anyone reads them, the latest errorsKeptForFirstReaderCount
    // (protocol/specs/src/client/timing.json) are kept, the oldest dropped beyond that: the first reader hears those, in
    // the order found. A held job stalls once, so each stall is another job's. The case runs on one thread, its clock
    // moving only here, so once what a pass made ready has run, the job's stall has been found, before it is settled.
    [Fact]
    public async Task TheFirstReaderOfStallsNobodyReadHearsTheLatestInOrder()
    {
        var most = Timings.ErrorsKeptForFirstReaderCount;
        var quiet = TimeSpan.FromMilliseconds(Timings.HeldJobStallMs + Timings.HeldJobStallCheckMs);
        await CaseContext.PlayAsync(async context =>
        {
            var clock = new StateCaseClock(DateTimeOffset.UnixEpoch);
            using var server = new Handler();
            using var http = new HttpClient(server);
            using var transport = new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http, timeProvider: clock);
            using var client = new XynologClient(transport, new ClientTiming());
            await OpenAsync(transport);
            var worker = client.Job.Claim(new ClaimOptions { Accepts = HighlightingFilters() });
            var claimedAt = new List<DateTimeOffset>();
            for (var at = 0; at < most + 3; at++)
            {
                var next = worker.NextAsync();
                var (claim, _) = await server.Emits.Reader.ReadAsync();
                Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningMarkJob() });
                var job = Assert.IsType<HeldMarkJob>(await next);
                claimedAt.Add(clock.GetUtcNow());
                // Past the stall threshold by one look: the first look past it finds the job stalled.
                var until = clock.GetTimestamp() + quiet.Ticks;
                while (clock.FireNext(until)) await context.DrainAsync();
                await context.DrainAsync();
                await job.CompleteAsync(new MarkJobResult.MarkJobDone(new MarkJobDone { Found = 0, Persisted = 0 }));
                var (completion, _) = await server.Emits.Reader.ReadAsync();
                Assert.Equal(BusChannels.JobComplete.Name, Text(completion, "channel"));
            }
            var (last, _) = await server.Emits.Reader.ReadAsync();
            Reply(server, last, BusOperations.JobClaim.Failure.Name, new { message = "No pending job matches", code = "none-pending" });
            await context.DrainAsync();

            await using var stalls = worker.Stalled().GetAsyncEnumerator();
            var told = stalls.MoveNextAsync().AsTask();
            await worker.StopAsync();
            var heard = new List<DateTimeOffset>();
            while (await told)
            {
                heard.Add(DateTimeOffset.Parse(stalls.Current.HeldSince, System.Globalization.CultureInfo.InvariantCulture));
                told = stalls.MoveNextAsync().AsTask();
            }
            Assert.Equal(claimedAt.TakeLast(most), heard);
        });
    }

    private static JobFilter[] HighlightingFilters() =>
        Required<JobFilter[]>(JsonSerializer.SerializeToElement(new[] { new { jobType = "mark", @params = new { motivation = "highlighting" } } }));

    /// <summary>A running job of <paramref name="type"/>, its params those the caller sent, <paramref name="parameters"/>,
    /// and the resource the dispatcher adds.</summary>
    private static JobRunning RunningJob(string id, JobType type, long retryCount, JsonObject parameters)
    {
        var job = RunningMarkJob();
        return job with
        {
            Metadata = job.Metadata with { Id = JobId.Parse(id), Type = type, RetryCount = retryCount },
            Params = new JobParams
            {
                ResourceId = DelegatedResource,
                AdditionalProperties = parameters.ToDictionary(member => member.Key, member => JsonSerializer.SerializeToElement(member.Value)),
            },
        };
    }

    private static JsonObject Members<T>(T value) => JsonSerializer.SerializeToNode(value)?.AsObject()
        ?? throw new InvalidOperationException(typeof(T).Name + " is null.");

    private static Annotation ReaderCaseAnnotation() =>
        Required<Annotation>(ProtocolData.AnnotationsReaderCases(ProtocolTree.Root).Cases[0].Annotation);

    /// <summary>A gathered context focused on <paramref name="annotation"/>.</summary>
    private static GatheredContext FocusedOn(Annotation annotation) => GenerationParameters().Context with
    {
        Focus = new GatheredContextFocus.Annotation(new GatheredContextFocusAnnotation
        {
            Annotation = annotation,
            SourceResource = SourceResource(),
        }),
    };

    private static JobRunning RunningMarkJob() => Required<JobRunning>(JsonSerializer.Deserialize<JsonElement>("""
        {"status":"running","metadata":{"id":"job-1","type":"mark","userId":"did:web:example.org:users:alice","created":"2026-01-01T00:00:00Z","revision":2,"retryCount":0,"maxRetries":3},"params":{"resourceId":"res-1","motivation":"highlighting"},"startedAt":"2026-01-01T00:00:01Z","progress":{}}
        """));
}
