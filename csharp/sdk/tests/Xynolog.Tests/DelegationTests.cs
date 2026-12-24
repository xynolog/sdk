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
    private static readonly TimeSpan JobSilence = TimeSpan.FromMilliseconds(new ClientTiming().JobSilenceMs);
    private static readonly TimeSpan JobPoll = TimeSpan.FromMilliseconds(new ClientTiming().JobStatusPollMs);

    [Theory]
    [InlineData("mark")]
    [InlineData("yield")]
    public async Task DelegationSurfaceNamesTheJobBeforeEarlyFrames(string space)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var row = SurfaceStated(space, "delegate");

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
    public async Task SilentDelegationAsksAgainAtACodeTheFollowRuleNamesAndLearnsTheTerminalStatus(string terminal)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var following = client.Yield.Delegate(GenerationParameters()).CompleteAsync(deadline.Token);
        await AcceptDelegationAsync(server, deadline.Token);

        await clock.WaitForAsync(JobSilence);
        clock.Advance(JobSilence);
        var first = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);
        Reply(server, first, BusOperations.JobStatusRequested.Failure.Name, new { message = "not connected yet", code = "peer-unavailable" });

        await clock.WaitForAsync(JobPoll);
        clock.Advance(JobPoll);
        var second = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);
        var generated = new YieldJobDone { ResourceId = ResourceId.Parse("generated"), ResourceName = "Notes", Truncated = true, Citations = 2, CitationsDropped = 1 };
        Reply(server, second, BusOperations.JobStatusRequested.Result.Name, new JobStatusResult
        {
            Response = terminal switch
            {
                "complete" => CompleteJob(DelegatedJob, JobType.Yield, new JobStoredResult.JobResult(new JobResult.YieldJobDone(generated))),
                "failed" => FailedJob(DelegatedJob, JobType.Yield, "model refused", FailureClass.Withheld),
                "cancelled" => CancelledJob(DelegatedJob, JobType.Yield),
                _ => throw new InvalidOperationException("No job ends " + terminal),
            },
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

        await clock.WaitForAsync(JobSilence);
        clock.Advance(JobSilence);
        var ask = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);
        Reply(server, ask, BusOperations.JobStatusRequested.Failure.Name, new { message = "no such job" });

        var error = await Assert.ThrowsAsync<BusRequestError>(() => following);
        Assert.Equal(BusRequestErrorCode.Rejected, error.Code);
        Assert.Equal(DelegationFailureCode.OfBusRequest(BusRequestErrorCode.Rejected), error.DelegationFailureCode);
        clock.Advance(JobPoll + JobSilence);
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    [Fact]
    public async Task SetbackSupersedesAnInFlightStatusAndFollowingContinues()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        await using var reader = client.Mark.Delegate(DelegatedResource, Highlighting()).GetAsyncEnumerator(deadline.Token);
        var first = reader.MoveNextAsync().AsTask();
        await AcceptDelegationAsync(server, deadline.Token);
        Assert.True(await first);
        await clock.WaitForAsync(JobSilence);
        clock.Advance(JobSilence);
        var stale = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);

        client.Bus.Emit(BusChannels.JobFail, Setback(JobType.Mark));
        Assert.True(await reader.MoveNextAsync());
        Assert.IsType<JobEvent<MarkJobCompleteCommand>.Failed>(reader.Current);
        Reply(server, stale, BusOperations.JobStatusRequested.Result.Name,
            new JobStatusResult { Response = FailedJob(DelegatedJob, JobType.Mark, "retry", FailureClass.Transient) });
        clock.Advance(JobSilence + JobPoll);
        client.Bus.Emit(BusChannels.JobComplete, new JobCompleteCommand.MarkJobCompleteCommand(new MarkJobCompleteCommand
        {
            JobId = DelegatedJob,
            ResourceId = DelegatedResource,
        }));

        Assert.True(await reader.MoveNextAsync());
        Assert.IsType<JobEvent<MarkJobCompleteCommand>.Complete>(reader.Current);
        Assert.False(await reader.MoveNextAsync());
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    [Fact]
    public async Task YieldStallRestartsOnSetbackAndCancelsOnlyTheNamedJob()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var stall = TimeSpan.FromMilliseconds(500);
        await using var reader = client.Yield.Delegate(GenerationParameters(), 500).GetAsyncEnumerator(deadline.Token);
        var first = reader.MoveNextAsync().AsTask();
        await clock.WaitForAsync(stall); // The deadline while awaiting job:create.
        await AcceptDelegationAsync(server, deadline.Token);
        Assert.True(await first);
        await clock.WaitForAsync(stall);
        clock.Advance(stall - TimeSpan.FromMilliseconds(1));

        client.Bus.Emit(BusChannels.JobFail, Setback(JobType.Yield));
        Assert.True(await reader.MoveNextAsync());
        Assert.IsType<JobEvent<YieldJobCompleteCommand>.Failed>(reader.Current);
        await clock.WaitForAsync(stall);
        clock.Advance(stall);
        var cancel = await ReadJobRequestAsync(server, BusOperations.JobCancelRequested.Request.Name, deadline.Token);
        Reply(server, cancel, BusOperations.JobCancelRequested.Result.Name,
            new JobCancelResultBusEnvelope { Response = new JobCancelResult { Cancelled = true } });
        var error = await Assert.ThrowsAsync<JobError>(() => reader.MoveNextAsync().AsTask());
        Assert.Equal("job.stalled", error.Code);
        Assert.Equal(DelegatedJob, error.JobId);
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    [Fact]
    public async Task ACancellationTheDispatcherAnnouncesEndsTheFollowerOfItsJobAlone()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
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

        clock.Advance(JobSilence + JobPoll);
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
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var stall = 2 * JobSilence;
        await using var reader = client.Yield.Delegate(GenerationParameters(), (long)stall.TotalMilliseconds).GetAsyncEnumerator(deadline.Token);
        var created = reader.MoveNextAsync().AsTask();
        await clock.WaitForAsync(stall); // The deadline while awaiting job:create.
        await AcceptDelegationAsync(server, deadline.Token);
        Assert.True(await created);
        await clock.WaitForAsync(JobSilence);
        clock.Advance(JobSilence - TimeSpan.FromMilliseconds(1));

        client.Bus.Emit(BusChannels.JobConclude, Swept(1, true));
        Assert.True(await reader.MoveNextAsync());
        var setback = JsonSerializer.SerializeToElement(reader.Current);
        Assert.True(JsonElement.DeepEquals(JsonSerializer.Deserialize<JsonElement>("""
            {"kind":"failed","data":{"_userId":"did:web:example.org:services:dispatcher","resourceId":"res-1","jobId":"job-1","jobType":"yield","attempt":1,"error":"worker presumed dead","failureClass":"transient","willRetry":true}}
            """), setback), setback.GetRawText());
        // The attempt that died is not asked about: all the follower waits for is the stall deadline, begun again.
        await clock.WaitForAsync(stall);
        clock.Advance(stall - TimeSpan.FromMilliseconds(1));

        client.Bus.Emit(BusChannels.JobConclude, Swept(2, false));
        var error = await Assert.ThrowsAsync<JobError>(() => reader.MoveNextAsync().AsTask());
        Assert.Equal((JobErrorCode.Failed, "worker presumed dead", DelegatedJob, FailureClass.Transient),
            (error.Code, error.Message, error.JobId, error.FailureClass));
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task DisposingTheReaderOrClosingTheClientEndsFollowing(bool close)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        await using var reader = client.Mark.Delegate(DelegatedResource, Highlighting()).GetAsyncEnumerator(deadline.Token);
        var first = reader.MoveNextAsync().AsTask();
        await AcceptDelegationAsync(server, deadline.Token);
        Assert.True(await first);
        await clock.WaitForAsync(JobSilence);
        if (close)
        {
            client.Dispose();
            var error = await Assert.ThrowsAsync<BusRequestError>(() => reader.MoveNextAsync().AsTask());
            Assert.Equal("bus.closed", error.Code);
        }
        else
        {
            await reader.DisposeAsync();
            clock.Advance(JobSilence + JobPoll);
        }
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task MarkRejectsAnotherVerbsCompletionFromEitherSource(bool fromStatus)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var delegation = client.Mark.Delegate(DelegatedResource, Highlighting());
        async Task<MarkJobCompleteCommand> AwaitCompletionAsync() => await delegation;
        var following = AwaitCompletionAsync();
        await AcceptDelegationAsync(server, deadline.Token);

        if (fromStatus)
        {
            await clock.WaitForAsync(JobSilence);
            clock.Advance(JobSilence);
            var status = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);
            Reply(server, status, BusOperations.JobStatusRequested.Result.Name,
                new JobStatusResult { Response = CompleteJob(DelegatedJob, JobType.Yield, new JobStoredResult.Empty(new JobStoredResultEmpty())) });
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
            PushRawFrame(server, BusChannels.JobReportProgress.Name, new { resourceId = "res-1", jobType = "mark", percentage = 10 });
            AnswerCreate(server, sent);
            PushRawFrame(server, BusChannels.JobComplete.Name, new { jobId = "job-1", resourceId = "res-1", jobType = "summary" });
            PushRawFrame(server, BusChannels.JobConclude.Name, new { resourceId = "res-1", jobType = "mark", outcome = "cancelled", requester = "did:web:example.org:users:alice" });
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
        Assert.Equal(30, Assert.IsType<JobEvent<MarkJobCompleteCommand>.Progress>(reader.Current).Data.Percentage);
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(DelegatedJob, Assert.IsType<JobEvent<MarkJobCompleteCommand>.Complete>(reader.Current).Data.JobId);
        Assert.False(await reader.MoveNextAsync());
    }

    [Fact]
    public async Task ARefusedCompletionIsNoWordOfTheJobAndItsSilenceEndsInAStatusRequestAsItWould()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        await using var reader = client.Mark.Delegate(DelegatedResource, Highlighting()).GetAsyncEnumerator(deadline.Token);
        var created = reader.MoveNextAsync().AsTask();
        await AcceptDelegationAsync(server, deadline.Token);
        Assert.True(await created);
        Assert.IsType<JobEvent<MarkJobCompleteCommand>.Created>(reader.Current);

        await clock.WaitForAsync(JobSilence);
        clock.Advance(JobSilence - TimeSpan.FromMilliseconds(1));
        PushRawFrame(server, BusChannels.JobComplete.Name, new { resourceId = "res-1", jobType = "mark" });
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(new JobEvent<MarkJobCompleteCommand>.Refused { Data = new JobEventRefusedData { Channel = BusChannels.JobComplete.Name, Member = "payload.jobId", Reason = FrameRefusalReason.Lacks } }, reader.Current);

        // The refusal is not taken for the end, nor for word of the job: what is left of its silence is waited out.
        await clock.WaitForAsync(TimeSpan.FromMilliseconds(1));
        clock.Advance(TimeSpan.FromMilliseconds(1));
        var status = await ReadJobRequestAsync(server, BusOperations.JobStatusRequested.Request.Name, deadline.Token);
        Reply(server, status, BusOperations.JobStatusRequested.Result.Name,
            new JobStatusResult { Response = CompleteJob(DelegatedJob, JobType.Mark, new JobStoredResult.Empty(new JobStoredResultEmpty())) });
        Assert.True(await reader.MoveNextAsync());
        Assert.Equal(DelegatedJob, Assert.IsType<JobEvent<MarkJobCompleteCommand>.Complete>(reader.Current).Data.JobId);
        Assert.False(await reader.MoveNextAsync());
    }

    [Fact]
    public async Task AMarkUnitsSilenceGoesOnBeingCountedThroughARefusedFrame()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new TestClock();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var silence = TimeSpan.FromMilliseconds(Timings.DelegateSilenceMs);
        using var unit = new MarkStateUnit(client, DelegatedResource);
        await using var timeouts = client.Bus.Frames(BusChannels.MarkDelegateTimeout, cancellation: deadline.Token).GetAsyncEnumerator();
        var timedOut = timeouts.MoveNextAsync().AsTask();

        unit.RequestDelegate(Highlighting());
        await AcceptDelegationAsync(server, deadline.Token);
        // One silence is counted from the delegation, and counted again from the job's first word, its id.
        await clock.WaitForAsync(silence);
        await clock.WaitForAsync(silence);
        Assert.Equal(DelegatedJob, unit.JobId.Value);
        clock.Advance(silence - TimeSpan.FromMilliseconds(1));
        PushRawFrame(server, BusChannels.JobReportProgress.Name, new { resourceId = "res-1", jobType = "mark", percentage = 10 });

        // A refused frame is no word of the job: what is left of the silence is waited out, and it ends in its time.
        await clock.WaitForAsync(TimeSpan.FromMilliseconds(1));
        clock.Advance(TimeSpan.FromMilliseconds(1));
        Assert.True(await timedOut);
        var timeout = Assert.IsType<Heard<MarkDelegateTimeoutEvent>.Delivered>(timeouts.Current).Frame.Payload;
        Assert.Equal((DelegatedResource, Motivation.Highlighting), (timeout.ResourceId, timeout.Motivation));
        Assert.Equal(0, unit.Progress.Value?.Percentage);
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

        // The job says nothing, and the ask for its status fails with an error that is none of a follower's.
        clock.Advance(JobSilence);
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

        // The job says nothing, and the ask for its status fails with an error that is none of a follower's.
        clock.Advance(JobSilence);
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
