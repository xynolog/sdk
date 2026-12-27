using System.Net;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.State;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    private static readonly JobId DelegatedJob = JobId.Parse("job-1");
    private static readonly ResourceId DelegatedResource = ResourceId.Parse("res-1");
    private static readonly TimeSpan AskAgain = TimeSpan.FromMilliseconds(new ClientTiming().JobAskAgainMs);

    [Theory]
    [InlineData("mark", "delegate")]
    [InlineData("yield", "delegate")]
    [InlineData("yield", "delegateAnchoredText")]
    public async Task DelegationSurfaceNamesTheJobBeforeEarlyFrames(string space, string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var row = SurfaceStated(space, method);

        async Task VerifyAsync<T>(Delegation<T> delegation, JobCompleteCommand complete, JobType type, ClientSurfaceCasesItem example)
        {
            server.Answer = sent =>
            {
                PushJobFrame(server, BusChannels.JobReportProgress, Progress(JobId.Parse("other-job"), type, 90));
                PushJobFrame(server, BusChannels.JobReportProgress, Progress(DelegatedJob, type, 10));
                PushJobFrame(server, BusChannels.JobFail, Setback(type));
                PushJobFrame(server, BusChannels.JobReportProgress, Progress(DelegatedJob, type, 20));
                PushJobFrame(server, BusChannels.JobComplete, complete);
                AnswerCreate(server, sent);
            };
            Assert.False(server.Emits.Reader.TryPeek(out _));
            await using var reader = delegation.GetAsyncEnumerator(deadline.Token);
            Assert.False(server.Emits.Reader.TryPeek(out _));
            Assert.Throws<InvalidOperationException>(() => delegation.GetAsyncEnumerator());
            await Assert.ThrowsAsync<InvalidOperationException>(() => delegation.CompleteAsync(deadline.Token));

            Assert.True(await reader.MoveNextAsync());
            Assert.Equal(DelegatedJob, Assert.IsType<JobEvent<T>.Created>(reader.Current).Data.JobId);
            Assert.True(await reader.MoveNextAsync());
            Assert.Equal(10, Assert.IsType<JobEvent<T>.Progress>(reader.Current).Data.Percentage);
            Assert.True(await reader.MoveNextAsync());
            Assert.Equal("retry", Assert.IsType<JobEvent<T>.Failed>(reader.Current).Data.Error);
            Assert.True(await reader.MoveNextAsync());
            Assert.Equal(20, Assert.IsType<JobEvent<T>.Progress>(reader.Current).Data.Percentage);
            Assert.True(await reader.MoveNextAsync());
            Assert.True(JsonElement.DeepEquals(JsonSerializer.SerializeToElement(complete),
                JsonSerializer.SerializeToElement(Assert.IsType<JobEvent<T>.Complete>(reader.Current).Data)));
            Assert.False(await reader.MoveNextAsync());

            var (body, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(SurfaceRequest(row), body.GetProperty("channel").GetString());
            Assert.True(JsonElement.DeepEquals(ExpandSurfaceFixtures(example.Sends), body.GetProperty("payload")));
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }

        foreach (var example in row.Cases)
        {
            var args = ExpandSurfaceFixtures(example.Args);
            if (space == "mark")
            {
                var resource = args.GetProperty("resourceId").Deserialize<ResourceId>();
                await VerifyAsync(client.Mark.Delegate(resource, Required<MarkJobParams>(args.GetProperty("params"))),
                    new JobCompleteCommand.MarkJobCompleteCommand(new MarkJobCompleteCommand
                    {
                        JobId = DelegatedJob,
                        ResourceId = resource,
                    }), JobType.Mark, example);
            }
            else if (method == "delegateAnchoredText")
            {
                var resource = args.GetProperty("resourceId").Deserialize<ResourceId>();
                await VerifyAsync(client.Yield.DelegateAnchoredText(resource, Required<AnchoredTextJobParams>(args.GetProperty("params"))),
                    new JobCompleteCommand.YieldJobCompleteCommand(new YieldJobCompleteCommand
                    {
                        JobId = DelegatedJob,
                        ResourceId = resource,
                        Result = new YieldJobResult.AnchoredTextJobDone(TextAdded),
                    }), JobType.Yield, example);
            }
            else
            {
                var parameters = Required<GenerationJobParams>(args.GetProperty("params"));
                var delegation = args.TryGetProperty("stallDeadlineMs", out var stall)
                    ? client.Yield.Delegate(parameters, stall.GetInt32())
                    : client.Yield.Delegate(parameters);
                await VerifyAsync(delegation, new JobCompleteCommand.YieldJobCompleteCommand(new YieldJobCompleteCommand
                {
                    JobId = DelegatedJob,
                    ResourceId = DelegatedResource,
                }), JobType.Yield, example);
            }
        }
    }

    [Theory]
    [InlineData("complete")]
    [InlineData("failed")]
    [InlineData("cancelled")]
    public async Task AnAnnouncedEndEndsTheDelegationAsItsJobEnded(string terminal)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var following = client.Yield.Delegate(GenerationParameters()).CompleteAsync(deadline.Token);
        await AcceptDelegationAsync(server, deadline.Token);

        var generated = new YieldJobDone { ResourceId = ResourceId.Parse("generated"), ResourceName = "Notes", Truncated = true, Citations = 2, CitationsDropped = 1 };
        Announce(server, terminal switch
        {
            "complete" => CompleteJob(DelegatedJob, JobType.Yield, new JobStoredResult.JobResult(new JobResult.YieldJobDone(generated))),
            "failed" => FailedJob(DelegatedJob, JobType.Yield, "model refused", FailureClass.Withheld),
            "cancelled" => CancelledJob(DelegatedJob, JobType.Yield),
            _ => throw new InvalidOperationException("No job ends " + terminal),
        });

        if (terminal == "complete")
        {
            var completion = await following;
            Assert.Equal(DelegatedResource, completion.ResourceId);
            Assert.Equal(generated, Assert.IsType<YieldJobResult.YieldJobDone>(completion.Result).Value);
        }
        else
        {
            var error = await Assert.ThrowsAsync<JobError>(() => following);
            Assert.Equal(DelegatedJob, error.JobId);
            Assert.Equal("job." + terminal, error.Code);
            if (terminal == "failed")
            {
                Assert.Equal("model refused", error.Message);
                Assert.Equal(FailureClass.Withheld, error.FailureClass);
            }
        }
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    [Fact]
    public async Task AnAskThatFailsWithACodeTheFollowRuleDoesNotNameEndsTheFollowerAndCancelsNothing()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var following = client.Yield.Delegate(GenerationParameters()).CompleteAsync(deadline.Token);
        await AcceptDelegationAsync(server, deadline.Token);

        PushRawFrame(server, BusChannels.JobReportProgress.Name, new { resourceId = "res-1", jobType = "yield", percentage = 10 });
        var ask = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);
        Reply(server, ask, BusOperations.JobStatusRequested.Failure.Name, new { message = "no such job" });

        var error = await Assert.ThrowsAsync<BusRequestError>(() => following);
        Assert.Equal(BusRequestErrorCode.Rejected, error.Code);
        Assert.Equal(DelegationFailureCode.OfBusRequest(BusRequestErrorCode.Rejected), error.DelegationFailureCode);
        clock.Advance(AskAgain);
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    /// <summary>A page that is read says nothing, and a scan's may take minutes: no silence is a stall, and nobody cancels
    /// the job. Three hours pass in it, and a deadline that had run out by then would end it before the follower asks for its
    /// status, as it does when the stream is opened again. The status is the job's end.</summary>
    [Fact]
    public async Task AJobForATextThatRunsAndSaysNothingIsWaitedFor()
    {
        var clock = new TestClock();
        var over = new Job.JobComplete(new JobComplete
        {
            Metadata = MetadataOf(DelegatedJob, JobType.Yield) with { Revision = RunningMarkJob().Metadata.Revision + 1 },
            Params = new JobParams { ResourceId = DelegatedResource },
            StartedAt = RunningMarkJob().StartedAt,
            CompletedAt = JobEndedAt,
            Result = new JobStoredResult.JobResult(new JobResult.AnchoredTextJobDone(TextAdded)),
        });
        using var gateway = new FaultyTransport(respond: (operation, _) => operation == BusOperations.JobStatusRequested.Request.Name
            ? JsonSerializer.SerializeToElement<Job>(over)
            : throw new InvalidOperationException("Nobody asks for " + operation), timeProvider: clock);
        gateway.QueueReplies(BusOperations.JobCreate.Request.Name, JsonSerializer.SerializeToElement(new JobCreatedResultResponse { JobId = DelegatedJob }));
        using var http = new HttpClient(gateway, disposeHandler: false);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var delegation = client.Yield.DelegateAnchoredText(DelegatedResource, new AnchoredTextJobParams { MediaType = DerivedTextMediaType.ApplicationPdf });
        await using var events = delegation.GetAsyncEnumerator(deadline.Token);
        Assert.True(await events.MoveNextAsync());
        gateway.Deliver(new BusFrame
        {
            Channel = BusChannels.JobAnnounce.Name,
            Payload = JsonSerializer.SerializeToElement(new JobAnnouncement
            {
                JobId = DelegatedJob,
                Job = new Job.JobRunning(RunningJob(DelegatedJob.Value, JobType.Yield, 0, Members(new AnchoredTextJobParams { MediaType = DerivedTextMediaType.ApplicationPdf }))),
            }),
        });
        // The follower has read what came before the report it gives.
        gateway.Deliver(ProgressFrame(JobType.Yield));
        Assert.True(await events.MoveNextAsync());
        Assert.IsType<JobEvent<YieldJobCompleteCommand>.Progress>(events.Current);

        var ended = events.MoveNextAsync().AsTask();
        clock.Advance(TimeSpan.FromHours(3));
        gateway.DropStream();
        await UntilAsync(() =>
        {
            // The wait before the stream is opened again passes. Once it is open, no time passes in the ask.
            if (client.Transport.State != ConnectionState.Open) clock.Advance(TimeSpan.FromSeconds(1));
            return ended.IsCompleted;
        }, deadline.Token);
        Assert.True(await ended);
        var completed = Assert.IsType<JobEvent<YieldJobCompleteCommand>.Complete>(events.Current).Data;
        Assert.Equal(TextAdded, Assert.IsType<YieldJobResult.AnchoredTextJobDone>(completed.Result).Value);
        Assert.DoesNotContain(BusOperations.JobCancelRequested.Request.Name, gateway.RequestLog.Select(entry => entry.Channel));
    }

    [Fact]
    public async Task AGenerationThatStallsIsAskedToBeCancelledAndIsNamedByTheFailure()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var stall = TimeSpan.FromMilliseconds(500);
        var following = client.Yield.Delegate(GenerationParameters(), 500).CompleteAsync(deadline.Token);
        await AcceptDelegationAsync(server, deadline.Token);
        var running = new Job.JobRunning(RunningJob(DelegatedJob.Value, JobType.Yield, 0, Members(GenerationParameters())));
        Announce(server, running);
        await clock.WaitForAsync(stall);
        clock.Advance(stall / 2);

        // Neither a refused frame nor a status no later than what was announced starts the deadline again: what is left of it is waited out.
        PushRawFrame(server, BusChannels.JobReportProgress.Name, new { resourceId = "res-1", jobType = "yield", percentage = 10 });
        var ask = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);
        await clock.WaitForAsync(stall / 2);
        Reply(server, ask, BusOperations.JobStatusRequested.Result.Name, new JobStatusResult { Response = running });
        await clock.WaitForAsync(stall / 2);
        clock.Advance(stall / 2);
        var cancel = await ReadJobRequestAsync(server, BusOperations.JobCancelRequested.Request.Name, deadline.Token);
        Reply(server, cancel, BusOperations.JobCancelRequested.Result.Name,
            new JobCancelResultBusEnvelope { Response = new JobCancelResult { Cancelled = true } });
        var error = await Assert.ThrowsAsync<JobError>(() => following);
        Assert.Equal((JobErrorCode.Stalled, DelegatedJob), (error.Code, error.JobId));
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    [Fact]
    public async Task ACancellationTheDispatcherAnnouncesEndsTheFollowerOfItsJobAlone()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        server.Answer = sent =>
        {
            PushJobFrame(server, BusChannels.JobConclude, Cancellation(JobId.Parse("other-job")));
            PushJobFrame(server, BusChannels.JobReportProgress, Progress(DelegatedJob, JobType.Mark, 10));
            PushJobFrame(server, BusChannels.JobConclude, Cancellation(DelegatedJob));
            AnswerCreate(server, sent);
        };
        await using var reader = client.Mark.Delegate(DelegatedResource, Highlighting()).GetAsyncEnumerator(deadline.Token);

        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(DelegatedJob, Assert.IsType<JobEvent<MarkJobCompleteCommand>.Created>(reader.Current).Data.JobId);
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(10, Assert.IsType<JobEvent<MarkJobCompleteCommand>.Progress>(reader.Current).Data.Percentage);
        var error = await Assert.ThrowsAsync<JobError>(() => reader.MoveNextAsync().AsTask());
        Assert.Equal((JobErrorCode.Cancelled, DelegatedJob), (error.Code, error.JobId));

        var (create, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusOperations.JobCreate.Request.Name, create.GetProperty("channel").GetString());
        Assert.False(server.Emits.Reader.TryPeek(out _), "a job said to be cancelled is not asked about");
    }

    // The conclusion of a job whose worker went silent is the job:fail it stands for: a setback says what a job:fail
    // names and nothing else, and one that is final ends the follower with its class.
    [Fact]
    public async Task TheConclusionOfASilentWorkersJobIsReadAsTheFailureItStandsFor()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        await using var reader = client.Yield.Delegate(GenerationParameters()).GetAsyncEnumerator(deadline.Token);
        var created = reader.MoveNextAsync().AsTask();
        await AcceptDelegationAsync(server, deadline.Token);
        Assert.True(await created);

        client.Bus.Emit(BusChannels.JobConclude, Swept(1, true));
        Assert.True(await reader.MoveNextAsync());
        var setback = JsonSerializer.SerializeToElement(reader.Current);
        Assert.True(JsonElement.DeepEquals(JsonSerializer.Deserialize<JsonElement>("""
            {"kind":"failed","data":{"_userId":"did:web:example.org:services:dispatcher","resourceId":"res-1","jobId":"job-1","jobType":"yield","attempt":1,"error":"worker presumed dead","failureClass":"transient","willRetry":true}}
            """), setback), setback.GetRawText());

        client.Bus.Emit(BusChannels.JobConclude, Swept(2, false));
        var error = await Assert.ThrowsAsync<JobError>(() => reader.MoveNextAsync().AsTask());
        Assert.Equal((JobErrorCode.Failed, "worker presumed dead", DelegatedJob, FailureClass.Transient),
            (error.Code, error.Message, error.JobId, error.FailureClass));
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    [Theory]
    [InlineData(false, false)]
    [InlineData(false, true)]
    [InlineData(true, false)]
    [InlineData(true, true)]
    public async Task AFollowerLetGoOfWhileItAsksOrWaitsToAskAgainAsksNothingMoreAndLeavesNoTimer(bool close, bool failed)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        // Waits that no timer of the transport's is made for.
        var (answered, askAgain) = (TimeSpan.FromSeconds(19), TimeSpan.FromSeconds(17));
        var timing = new ClientTiming { BusRequestTimeoutMs = (int)answered.TotalMilliseconds, JobAskAgainMs = (int)askAgain.TotalMilliseconds };
        using var client = new XynologClient("http://unit.test", timing, new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        await using var reader = client.Mark.Delegate(DelegatedResource, Highlighting()).GetAsyncEnumerator(deadline.Token);
        var first = reader.MoveNextAsync().AsTask();
        await AcceptDelegationAsync(server, deadline.Token);
        Assert.True(await first);
        PushRawFrame(server, BusChannels.JobReportProgress.Name, new { resourceId = "res-1", jobType = "mark", percentage = 10 });
        Assert.True(await reader.MoveNextAsync());
        var ask = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);
        if (failed)
        {
            Reply(server, ask, BusOperations.JobStatusRequested.Failure.Name, new { message = "not connected yet", code = "peer-unavailable" });
            await clock.WaitForAsync(askAgain);
        }

        if (close)
        {
            client.Dispose();
            var error = await Assert.ThrowsAsync<BusRequestError>(() => reader.MoveNextAsync().AsTask());
            Assert.Equal("bus.closed", error.Code);
        }
        else
        {
            await reader.DisposeAsync();
        }
        await clock.WaitForNoneAsync(answered);
        await clock.WaitForNoneAsync(askAgain);
        clock.Advance(askAgain);
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    // While job:create is unanswered the follower reads no state of its stream, so the drop is over before it looks.
    [Fact]
    public Task ADropThatIsOverBeforeItsFollowerLooksIsNoticedAndTheStatusAskedForOnce() => CaseContext.PlayAsync(async context =>
    {
        var asked = new List<JsonElement>();
        using var server = new Handler { Answer = asked.Add };
        using var http = new HttpClient(server);
        // A stream that drops is opened again at once.
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming { ReconnectMs = 0 }, "token", http, new StateCaseClock(DateTimeOffset.UnixEpoch));
        await OpenAsync(client.Transport);
        var following = client.Mark.Delegate(DelegatedResource, Highlighting()).CompleteAsync();
        await context.DrainAsync();
        var create = Assert.Single(asked);

        var dropped = server.Stream;
        dropped.Finish();
        await context.DrainAsync();
        Assert.NotSame(dropped, server.Stream);
        Assert.Equal(ConnectionState.Open, client.State);
        Assert.Single(asked);

        AnswerCreate(server, create);
        await context.DrainAsync();
        Assert.Equal(2, asked.Count);
        Assert.Equal(BusOperations.JobStatusRequested.Request.Name, asked[1].GetProperty("channel").GetString());
        Reply(server, asked[1], BusOperations.JobStatusRequested.Result.Name,
            new JobStatusResult { Response = CompleteJob(DelegatedJob, JobType.Mark, new JobStoredResult.Empty(new JobStoredResultEmpty())) });
        Assert.Equal(DelegatedJob, (await following).JobId);
        Assert.Equal(2, asked.Count);
    });

    [Fact]
    public Task AFollowerThatBeginsWhileItsStreamIsDownAsksAtNoFirstOpeningAndAtTheNext() => CaseContext.PlayAsync(async context =>
    {
        const int reconnectMs = 1_000;
        var clock = new StateCaseClock(DateTimeOffset.UnixEpoch);
        var isUp = false;
        var asked = new List<string?>();
        using var server = new Handler { SubscribeStatus = _ => isUp ? HttpStatusCode.OK : HttpStatusCode.ServiceUnavailable };
        server.Answer = sent =>
        {
            asked.Add(sent.GetProperty("channel").GetString());
            if (asked.Count == 1) AnswerCreate(server, sent);
        };
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming { ReconnectMs = reconnectMs }, "token", http, clock, new ZeroRandom());

        async Task ReconnectAsync()
        {
            await context.DrainAsync();
            // Equal jitter over ZeroRandom waits half of it.
            var target = clock.GetTimestamp() + TimeSpan.FromMilliseconds(reconnectMs / 2).Ticks;
            while (clock.FireNext(target)) await context.DrainAsync();
            await context.DrainAsync();
            Assert.Equal(ConnectionState.Open, client.State);
        }

        await using var reader = client.Mark.Delegate(DelegatedResource, Highlighting()).GetAsyncEnumerator();
        var first = reader.MoveNextAsync().AsTask();
        await context.DrainAsync();
        Assert.Empty(asked);
        isUp = true;
        await ReconnectAsync();
        Assert.True(await first);
        await context.DrainAsync();
        Assert.Equal([BusOperations.JobCreate.Request.Name], asked);

        server.Stream.Finish();
        await ReconnectAsync();
        Assert.Equal([BusOperations.JobCreate.Request.Name, BusOperations.JobStatusRequested.Request.Name], asked);
    });

    // A scope taken opens a stream in place of the first, which is read until it is closed.
    [Fact]
    public Task AFollowerWhoseStreamIsHandedToAnotherAndNeverDropsAsksNothing() => CaseContext.PlayAsync(async context =>
    {
        var clock = new StateCaseClock(DateTimeOffset.UnixEpoch);
        var timing = new TransportTiming();
        var asked = new List<string?>();
        using var server = new Handler();
        server.Answer = sent =>
        {
            asked.Add(sent.GetProperty("channel").GetString());
            if (asked.Count == 1) AnswerCreate(server, sent);
        };
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), timing, "token", http, clock);
        await OpenAsync(client.Transport);
        await using var reader = client.Mark.Delegate(DelegatedResource, Highlighting()).GetAsyncEnumerator();
        Assert.True(await reader.MoveNextAsync());

        var first = server.Stream;
        using var scope = client.Transport.SubscribeToResource(DelegatedResource);
        await context.DrainAsync();
        var target = clock.GetTimestamp() + TimeSpan.FromMilliseconds(Timings.ReconnectDebounceMs + timing.LingerMs).Ticks;
        while (clock.FireNext(target)) await context.DrainAsync();
        await context.DrainAsync();
        Assert.NotSame(first, server.Stream);
        Assert.Equal([BusOperations.JobCreate.Request.Name], asked);
    });

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task MarkRejectsAnotherVerbsCompletionFromEitherSource(bool announced)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var delegation = client.Mark.Delegate(DelegatedResource, Highlighting());
        async Task<MarkJobCompleteCommand> AwaitCompletionAsync() => await delegation;
        var following = AwaitCompletionAsync();
        await AcceptDelegationAsync(server, deadline.Token);

        if (announced)
        {
            Announce(server, CompleteJob(DelegatedJob, JobType.Yield, new JobStoredResult.Empty(new JobStoredResultEmpty())));
        }
        else
        {
            PushJobFrame(server, BusChannels.JobComplete, new JobCompleteCommand.YieldJobCompleteCommand(new YieldJobCompleteCommand
            {
                JobId = DelegatedJob,
                ResourceId = DelegatedResource,
            }));
        }

        var error = await Assert.ThrowsAsync<TransportError>(() => following.WaitAsync(deadline.Token));
        Assert.Equal(TransportErrorCode.Error, error.Code);
    }

    [Fact]
    public async Task RefusedLifecycleFramesAreReportedInArrivalOrderOnceTheJobIsNamedAndTheFollowingGoesOn()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        server.Answer = sent =>
        {
            // A refused frame has the follower ask for the job's status too, which nothing answers here.
            if (sent.GetProperty("channel").GetString() != BusOperations.JobCreate.Request.Name) return;
            PushRawFrame(server, BusChannels.JobReportProgress.Name, new { resourceId = "res-1", jobType = "mark", percentage = 10 });
            AnswerCreate(server, sent);
            PushRawFrame(server, BusChannels.JobComplete.Name, new { jobId = "job-1", resourceId = "res-1", jobType = "summary" });
            PushRawFrame(server, BusChannels.JobConclude.Name, new { resourceId = "res-1", jobType = "mark", outcome = "cancelled", requester = "did:web:example.org:users:alice" });
            PushRawFrame(server, BusChannels.JobAnnounce.Name, new { });
            PushJobFrame(server, BusChannels.JobReportProgress, Progress(DelegatedJob, JobType.Mark, 30));
            PushJobFrame(server, BusChannels.JobComplete, new JobCompleteCommand.MarkJobCompleteCommand(new MarkJobCompleteCommand
            {
                JobId = DelegatedJob,
                ResourceId = DelegatedResource,
            }));
        };
        await using var reader = client.Mark.Delegate(DelegatedResource, Highlighting()).GetAsyncEnumerator(deadline.Token);

        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(DelegatedJob, Assert.IsType<JobEvent<MarkJobCompleteCommand>.Created>(reader.Current).Data.JobId);
        // A refused frame names no job: the one that came before the job had its id is reported once it has one.
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(new JobEvent<MarkJobCompleteCommand>.Refused { Data = new JobEventRefusedData { Channel = BusChannels.JobReportProgress.Name, Member = "payload.jobId", Reason = FrameRefusalReason.Lacks } }, reader.Current);
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(new JobEvent<MarkJobCompleteCommand>.Refused { Data = new JobEventRefusedData { Channel = BusChannels.JobComplete.Name, Member = "payload.jobType", Reason = FrameRefusalReason.Malformed } }, reader.Current);
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(new JobEvent<MarkJobCompleteCommand>.Refused { Data = new JobEventRefusedData { Channel = BusChannels.JobConclude.Name, Member = "payload.jobId", Reason = FrameRefusalReason.Lacks } }, reader.Current);
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(new JobEvent<MarkJobCompleteCommand>.Refused { Data = new JobEventRefusedData { Channel = BusChannels.JobAnnounce.Name, Member = "payload.jobId", Reason = FrameRefusalReason.Lacks } }, reader.Current);
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(30, Assert.IsType<JobEvent<MarkJobCompleteCommand>.Progress>(reader.Current).Data.Percentage);
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(DelegatedJob, Assert.IsType<JobEvent<MarkJobCompleteCommand>.Complete>(reader.Current).Data.JobId);
        Assert.False(await reader.MoveNextAsync());
    }

    [Fact]
    public async Task ARefusedCompletionIsNotTakenForTheEndWhichIsLearnedFromTheJobsStatus()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        await using var reader = client.Mark.Delegate(DelegatedResource, Highlighting()).GetAsyncEnumerator(deadline.Token);
        var created = reader.MoveNextAsync().AsTask();
        await AcceptDelegationAsync(server, deadline.Token);
        Assert.True(await created);
        Assert.IsType<JobEvent<MarkJobCompleteCommand>.Created>(reader.Current);

        PushRawFrame(server, BusChannels.JobComplete.Name, new { resourceId = "res-1", jobType = "mark" });
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(new JobEvent<MarkJobCompleteCommand>.Refused { Data = new JobEventRefusedData { Channel = BusChannels.JobComplete.Name, Member = "payload.jobId", Reason = FrameRefusalReason.Lacks } }, reader.Current);

        var status = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);
        Reply(server, status, BusOperations.JobStatusRequested.Result.Name,
            new JobStatusResult { Response = CompleteJob(DelegatedJob, JobType.Mark, new JobStoredResult.Empty(new JobStoredResultEmpty())) });
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(DelegatedJob, Assert.IsType<JobEvent<MarkJobCompleteCommand>.Complete>(reader.Current).Data.JobId);
        Assert.False(await reader.MoveNextAsync());
    }

    [Fact]
    public async Task AMarkJobWhoseFollowerEndsOnAnErrorThatIsNoFollowersIsEndedAllTheSame()
    {
        var clock = new TestClock();
        using var gateway = Unanswerable(clock);
        using var http = new HttpClient(gateway, disposeHandler: false);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        using var unit = new MarkStateUnit(client, DelegatedResource);

        unit.RequestDelegate(Highlighting());
        await UntilAsync(() => unit.JobId.Value == DelegatedJob, deadline.Token);
        gateway.Deliver(ProgressFrame(JobType.Mark));
        await UntilAsync(() => unit.Progress.Value is not null, deadline.Token);
        Assert.Equal(Motivation.Highlighting, unit.DelegatingMotivation.Value);

        // A report that names no job has the follower ask, and the ask fails with an error that is none of a follower's.
        gateway.Deliver(UnnamedProgressFrame());
        await UntilAsync(() => unit.JobId.Value is null, deadline.Token);
        // Ended as a job that failed is, with no failure of a follower's to say why.
        Assert.Null(unit.DelegatingMotivation.Value);
        Assert.Null(unit.Progress.Value);
        Assert.Null(unit.ProgressMotivation.Value);
        Assert.Null(unit.Failure.Value);
    }

    [Fact]
    public async Task ARunWhoseFollowerEndsOnAnErrorThatIsNoFollowersIsEndedAllTheSame()
    {
        var clock = new TestClock();
        using var gateway = Unanswerable(clock);
        using var http = new HttpClient(gateway, disposeHandler: false);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        using var unit = new YieldStateUnit(client, "en");

        unit.Generate(GenerationParameters());
        await UntilAsync(() => unit.JobId.Value == DelegatedJob, deadline.Token);
        gateway.Deliver(ProgressFrame(JobType.Yield));
        await UntilAsync(() => unit.Progress.Value is not null, deadline.Token);
        Assert.True(unit.IsGenerating.Value);

        // A report that names no job has the follower ask, and the ask fails with an error that is none of a follower's.
        gateway.Deliver(UnnamedProgressFrame());
        await UntilAsync(() => !unit.IsGenerating.Value, deadline.Token);
        // Ended as a run that failed is, with no failure of a follower's to say why.
        Assert.Null(unit.JobId.Value);
        Assert.Null(unit.Progress.Value);
        Assert.Null(unit.Outcome.Value);
        Assert.Null(unit.Failure.Value);
    }

    /// <summary>A gateway that answers <c>job:create</c> with job-1 and can make no answer to anything else: asking
    /// throws an error that is none of a follower's.</summary>
    private static FaultyTransport Unanswerable(TestClock clock)
    {
        var gateway = new FaultyTransport(
            respond: (_, _) => throw new InvalidOperationException("The scripted gateway could not make its answer."),
            timeProvider: clock);
        gateway.QueueReplies(BusOperations.JobCreate.Request.Name,
            JsonSerializer.SerializeToElement(new JobCreatedResultResponse { JobId = DelegatedJob }));
        return gateway;
    }

    private static BusFrame ProgressFrame(JobType type) => new()
    {
        Channel = BusChannels.JobReportProgress.Name,
        Payload = JsonSerializer.SerializeToElement(Progress(DelegatedJob, type, 5)),
    };

    private static BusFrame UnnamedProgressFrame() => new()
    {
        Channel = BusChannels.JobReportProgress.Name,
        Payload = JsonSerializer.SerializeToElement(new { resourceId = "res-1", jobType = "mark", percentage = 5 }),
    };

    /// <summary>Says what the queue has of the job job-1, as the dispatcher does after each change of it.</summary>
    private static void Announce(Handler server, Job job) =>
        PushJobFrame(server, BusChannels.JobAnnounce, new JobAnnouncement { JobId = DelegatedJob, Job = job });

    private static void PushJobFrame<T>(Handler server, BusChannel<T> channel, T payload) where T : class =>
        server.Stream.Push("event: bus-event\ndata: " + JsonSerializer.Serialize(new { channel = channel.Name, payload }) + "\n\n");

    /// <summary>A frame of <paramref name="channel"/> whose payload is not the channel's.</summary>
    private static void PushRawFrame(Handler server, string channel, object payload) =>
        server.Stream.Push("event: bus-event\ndata: " + JsonSerializer.Serialize(new { channel, payload }) + "\n\n");

    private static JobReportProgressCommand Progress(JobId id, JobType type, double percentage) => new()
    {
        JobId = id,
        JobType = type,
        ResourceId = DelegatedResource,
        Percentage = percentage,
        Progress = new JobProgress { Percentage = percentage },
    };

    private static JobFailCommand Setback(JobType type) => new()
    {
        JobId = DelegatedJob,
        JobType = type,
        ResourceId = DelegatedResource,
        WillRetry = true,
        Error = "retry",
    };

    private static JobConclusion Cancellation(JobId id) => new JobConclusion.CancelledJobConclusion(new CancelledJobConclusion
    {
        JobId = id,
        JobType = JobType.Mark,
        ResourceId = DelegatedResource,
        Requester = UserId.Parse("did:web:example.org:users:alice"),
        CancelledBy = UserId.Parse("did:web:example.org:users:alice"),
    });

    /// <summary>What the dispatcher says of the yield job job-1 once the worker of its <paramref name="attempt"/> went
    /// silent.</summary>
    private static JobConclusion Swept(long attempt, bool willRetry) => new JobConclusion.FailedJobConclusion(new FailedJobConclusion
    {
        UserId = UserId.Parse("did:web:example.org:services:dispatcher"),
        JobId = DelegatedJob,
        JobType = JobType.Yield,
        ResourceId = DelegatedResource,
        Requester = UserId.Parse("did:web:example.org:users:alice"),
        Attempt = attempt,
        Error = "worker presumed dead",
        FailureClass = FailureClass.Transient,
        WillRetry = willRetry,
    });

    private static MarkJobParams Highlighting() =>
        JsonSerializer.Deserialize<MarkJobParams>("""{"motivation":"highlighting"}""") ?? throw new InvalidOperationException("Missing mark params");

    private static readonly AnchoredTextJobDone TextAdded = new() { AnchoredText = AnchoredTextJobDoneAnchoredText.Added, ContentChecksum = SumOf("a PDF") };

    private static GenerationJobParams GenerationParameters() => new()
    {
        Context = Required<GatheredContext>(SurfaceFixture("context")),
        Title = "Notes",
        StorageUri = "file://notes.md",
    };

    private static async Task AcceptDelegationAsync(Handler server, CancellationToken cancellation)
    {
        var (create, _) = await server.Emits.Reader.ReadAsync(cancellation);
        Assert.Equal(BusOperations.JobCreate.Request.Name, create.GetProperty("channel").GetString());
        AnswerCreate(server, create);
    }

    private static void AnswerCreate(Handler server, JsonElement create) =>
        Reply(server, create, BusOperations.JobCreate.Result.Name,
            new JobCreatedResult { Response = new JobCreatedResultResponse { JobId = DelegatedJob } });

    private static async Task<JsonElement> ReadJobRequestAsync(Handler server, string channel, CancellationToken cancellation)
    {
        var (request, _) = await server.Emits.Reader.ReadAsync(cancellation);
        Assert.Equal(channel, request.GetProperty("channel").GetString());
        Assert.Equal(DelegatedJob, request.GetProperty("payload").GetProperty("jobId").Deserialize<JobId>());
        return request;
    }
}
