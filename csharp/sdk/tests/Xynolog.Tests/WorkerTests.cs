using System.Diagnostics;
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
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new[] { new { jobType = "yield" } }));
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
        Assert.Equal(annotation.Id, Required<JobStartCommand>(start.GetProperty("payload")).AnnotationId);
        await job.ProgressAsync(new JobProgress { Percentage = 50 }, deadline.Token);
        var progress = await ReadJobRequestAsync(server, BusChannels.JobReportProgress.Name, deadline.Token);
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

    /// <summary>The codes a failure may state: each the wire lists, one from a later peer, and none.</summary>
    public static TheoryData<string?> StatedCodes =>
        [.. Enum.GetValues<CommandErrorCode>().Select(WireEnumConverter<CommandErrorCode>.Wire), "not-a-code-yet", null];

    // A failure answers the question without establishing the commit, and the job's failure says whether a service gave it.
    [Theory]
    [MemberData(nameof(StatedCodes))]
    public async Task ACommitWhoseLastAnnotationIsAnsweredWithAFailureSaysWhetherAServiceAnswered(string? code)
    {
        var failure = new JsonObject { ["message"] = "refused" };
        if (code is not null) failure["code"] = code;
        var observed = code == WireEnumConverter<CommandErrorCode>.Wire(CommandErrorCode.PeerUnavailable)
            ? DurabilityEvidence.ProbeUnreachable
            : DurabilityEvidence.ProbeRefused;
        Assert.Equal(observed, await DurabilityOfACommitAsync(failure));
    }

    [Fact]
    public async Task ACommitWhoseLastAnnotationIsAskedAfterWithNoReplySaysThatNobodyAnswered() =>
        Assert.Equal(DurabilityEvidence.ProbeUnreachable, await DurabilityOfACommitAsync(failure: null));

    // What a job's failure says of its one commit, which nobody acknowledged and is asked after by its last annotation:
    // a question answered with the failure given, or not at all.
    private static async Task<DurabilityEvidence?> DurabilityOfACommitAsync(JsonObject? failure)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var transport = new HttpTransport("http://unit.test", "token",
            WorkerRules.JobClaimChannels.Concat(WorkerRules.JobCommitChannels), new TransportTiming(), httpClient: http, timeProvider: clock);
        using var client = new XynologClient(transport, new ClientTiming());
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(transport);
        // Only the commit's wait and its question's are this long, so the clock tells them from the rest.
        var unacknowledged = TimeSpan.FromMilliseconds(1234);
        var worker = client.Job.Claim(new ClaimOptions { Accepts = HighlightingFilters(), MarkCommitTimeoutMs = (long)unacknowledged.TotalMilliseconds });
        var next = worker.NextAsync(deadline.Token);
        var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningMarkJob() });
        var job = Assert.IsType<HeldMarkJob>(await next);

        var annotation = ReaderCaseAnnotation();
        var committing = job.CommitAsync(job.ResourceId, [annotation], cancellation: deadline.Token);
        await ReadJobRequestAsync(server, BusOperations.MarkCommit.Request.Name, deadline.Token);
        await clock.WaitForAsync(unacknowledged);
        clock.Advance(unacknowledged);
        var (asked, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusOperations.BrowseAnnotationRequested.Request.Name, Text(asked, "channel"));
        Assert.Equal(annotation.Id, Required<BrowseAnnotationRequest>(asked.GetProperty("payload")).AnnotationId);
        if (failure is not null) Reply(server, asked, BusOperations.BrowseAnnotationRequested.Failure.Name, failure);
        else
        {
            await clock.WaitForAsync(unacknowledged);
            clock.Advance(unacknowledged);
        }
        var error = await Assert.ThrowsAsync<BusRequestError>(() => committing);
        Assert.Equal(BusRequestErrorCode.Timeout, error.Code);

        await job.FailAsync("a commit was not established", cancellation: deadline.Token);
        var failed = await ReadJobRequestAsync(server, BusChannels.JobFail.Name, deadline.Token);
        var (nextClaim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Reply(server, nextClaim, BusOperations.JobClaim.Failure.Name, new { message = "No work", code = "none-pending" });
        await worker.StopAsync().WaitAsync(deadline.Token);
        return Required<JobFailCommand>(failed.GetProperty("payload")).Durability;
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
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new object[] { new { jobType = "mark", @params = new { motivation = "highlighting" } }, new { jobType = "yield" } }));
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
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new object[] { new { jobType = "mark", @params = new { motivation = "highlighting" } }, new { jobType = "yield" } }));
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
                {"resourceId":"res-1","jobId":"job-1","jobType":"yield","attempt":1,"error":"the params of a `yield` job are not `GenerationJobParams`'s: it has no `title`","failureClass":"deterministic","willRetry":false}
                """),
            (RunningJob("job-2", JobType.Mark, 1, new JsonObject { ["motivation"] = "highlighting", ["density"] = "many" }), """
                {"resourceId":"res-1","jobId":"job-2","jobType":"mark","attempt":2,"error":"the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed","failureClass":"deterministic","willRetry":false}
                """),
            (RunningJob("job-3", JobType.Yield, 0, unread), """
                {"resourceId":"res-1","jobId":"job-3","jobType":"yield","attempt":1,"error":"the params of a `yield` job are not `GenerationJobParams`'s: its `context.semanticContext` is malformed","failureClass":"deterministic","willRetry":false}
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
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new object[] { new { jobType = "mark", @params = new { motivation = "highlighting" } }, new { jobType = "yield" } }));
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
