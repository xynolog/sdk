using System.Text.Json;
using Microsoft.Extensions.Time.Testing;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    [Theory]
    [InlineData("annotation")]
    [InlineData("delete")]
    [InlineData("archive")]
    [InlineData("unarchive")]
    [InlineData("updateEntityTypes")]
    [InlineData("nameConversation")]
    public async Task MarkCommandsFollowTheirSurfaceCases(string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var row = SurfaceStated("mark", method);
        var annotationId = AnnotationId.Parse("ann-1");

        foreach (var example in row.Cases)
        {
            var args = example.Args;
            var resource = args.TryGetProperty("resourceId", out var resourceId) ? resourceId.Deserialize<ResourceId>() : default;
            var instrument = SurfaceInstrument(args);
            switch (method)
            {
                case "annotation":
                    server.Answer = sent => Reply(server, sent, BusOperations.MarkCreateRequest.Result.Name,
                        new MarkCreateOk { Response = new MarkCreateOkResponse { AnnotationId = annotationId } });
                    var created = await client.Mark.AnnotationAsync(Required<CreateAnnotationRequest>(args.GetProperty("input")), instrument, deadline.Token);
                    Assert.Equal(annotationId, created.AnnotationId);
                    break;
                case "delete":
                    var deleted = args.GetProperty("annotationId").Deserialize<AnnotationId>();
                    server.Answer = sent => Reply(server, sent, BusOperations.MarkDelete.Result.Name,
                        new MarkDeleteOk { Response = new MarkDeleteOkResponse { AnnotationId = deleted } });
                    await client.Mark.DeleteAsync(resource, deleted, instrument, deadline.Token);
                    break;
                case "archive":
                    server.Answer = sent => Reply(server, sent, BusOperations.MarkArchive.Result.Name, new EmptyBusPayload());
                    await client.Mark.ArchiveAsync(resource, instrument, deadline.Token);
                    break;
                case "unarchive":
                    server.Answer = sent => Reply(server, sent, BusOperations.MarkUnarchive.Result.Name, new EmptyBusPayload());
                    await client.Mark.UnarchiveAsync(resource, instrument, deadline.Token);
                    break;
                case "updateEntityTypes":
                    server.Answer = sent => Reply(server, sent, BusOperations.MarkUpdateEntityTypes.Result.Name, new EmptyBusPayload());
                    await client.Mark.UpdateEntityTypesAsync(resource, Required<string[]>(args.GetProperty("current")),
                        Required<string[]>(args.GetProperty("updated")), instrument, deadline.Token);
                    break;
                case "nameConversation":
                    server.Answer = sent => Reply(server, sent, BusOperations.MarkNameConversation.Result.Name, new EmptyBusPayload());
                    await client.Mark.NameConversationAsync(args.GetProperty("conversationId").Deserialize<ConversationId>(), Text(args, "name"), instrument, deadline.Token);
                    break;
                default: throw new InvalidOperationException("Unknown Mark command: " + method);
            }
            await ExpectRequestAsync(server, row, example, deadline.Token);
        }
    }

    // Only an instrument not given is left out: one that names nothing is the knowledge base's to refuse.
    [Fact]
    public async Task ACommandSendsAnInstrumentThatNamesNothingAsGiven()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        server.Answer = sent => Reply(server, sent, BusOperations.MarkArchive.Result.Name, new EmptyBusPayload());
        await client.Mark.ArchiveAsync(ResourceId.Parse("res-1"), [], deadline.Token);
        var (archive, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal("[]", archive.GetProperty("payload").GetProperty("instrument").GetRawText());
    }

    [Theory]
    [InlineData("request")]
    [InlineData("submit")]
    [InlineData("reportDeleteError")]
    public async Task MarkSignalsFollowTheirSurfaceCases(string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var row = SurfaceStated("mark", method);

        async Task VerifyAsync<T>(BusChannel<T> channel, Action emit, ClientSurfaceCasesItem example) where T : class
        {
            using var listening = client.Bus.Listen([channel.Name]);
            emit();
            var frame = Assert.IsType<ReceivedBusFrame>(await listening.Reader.ReadAsync(deadline.Token)).Frame;
            Assert.Equal(SurfaceLocal(row), frame.Channel);
            Assert.True(JsonElement.DeepEquals(ExpandSurfaceFixtures(example.Sends), frame.Payload));
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }

        foreach (var example in row.Cases)
        {
            var args = ExpandSurfaceFixtures(example.Args);
            switch (method)
            {
                case "request":
                    var request = Required<MarkRequestedEvent>(args);
                    await VerifyAsync(BusChannels.MarkRequested, () => client.Mark.Request(request.Source, request.Selector, request.Motivation), example);
                    break;
                case "submit":
                    await VerifyAsync(BusChannels.MarkSubmit, () => client.Mark.Submit(Required<MarkSubmitEvent>(args.GetProperty("input"))), example);
                    break;
                case "reportDeleteError":
                    await VerifyAsync(BusChannels.MarkDeleteError, () => client.Mark.ReportDeleteError(Required<ResourceErrorEvent>(args.GetProperty("input"))), example);
                    break;
                default: throw new InvalidOperationException("Unknown Mark signal: " + method);
            }
        }
    }

    [Theory]
    [InlineData("queued")]
    [InlineData("progress")]
    [InlineData("complete")]
    [InlineData("fail")]
    [InlineData("conclude")]
    [InlineData("announce")]
    public async Task JobEventsFollowTheirSurfaceCases(string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var row = SurfaceStated("job", method);
        var channel = SurfaceObserves(row);
        using var client = new XynologClient(new HttpTransport("http://unit.test", "token", [channel], new TransportTiming(), httpClient: http), new ClientTiming());
        await OpenAsync(client.Transport);

        async Task VerifyAsync<T>(IAsyncEnumerable<Heard<T>> events) where T : class
        {
            await using var frames = events.GetAsyncEnumerator(deadline.Token);
            foreach (var example in row.Cases)
            {
                var payload = example.Sends;
                var next = frames.MoveNextAsync().AsTask();
                server.Stream.Push("event: bus-event\ndata: " + JsonSerializer.Serialize(new { channel, payload }) + "\n\n");
                Assert.True(await next);
                var delivered = Assert.IsType<Heard<T>.Delivered>(frames.Current);
                Assert.True(JsonElement.DeepEquals(payload, JsonSerializer.SerializeToElement(delivered.Frame.Payload)));
            }
        }

        switch (method)
        {
            case "queued": await VerifyAsync(client.Job.Queued()); break;
            case "progress": await VerifyAsync(client.Job.Progress()); break;
            case "complete": await VerifyAsync(client.Job.Complete()); break;
            case "fail": await VerifyAsync(client.Job.Fail()); break;
            case "conclude": await VerifyAsync(client.Job.Conclude()); break;
            case "announce": await VerifyAsync(client.Job.Announce()); break;
            default: throw new InvalidOperationException("Unknown Job event: " + method);
        }
    }

    [Theory]
    [InlineData("status")]
    [InlineData("cancel")]
    [InlineData("pollUntilComplete")]
    [InlineData("list")]
    public async Task JobRequestsFollowTheirSurfaceCases(string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var row = SurfaceStated("job", method);

        foreach (var example in row.Cases)
        {
            var job = example.Args.TryGetProperty("jobId", out var jobId) ? jobId.Deserialize<JobId>() : default;
            var running = new Job.JobRunning(RunningMarkJob() with { Metadata = MetadataOf(job, JobType.Mark) });
            var finished = CompleteJob(job, JobType.Mark, new JobStoredResult.JobResult(new JobResult.MarkJobDone(new MarkJobDone { Found = 3, Persisted = 2 })));
            switch (method)
            {
                case "status":
                    server.Answer = sent => Reply(server, sent, BusOperations.JobStatusRequested.Result.Name, new JobStatusResult { Response = finished });
                    AssertWrittenAlike(finished, await client.Job.StatusAsync(job, deadline.Token));
                    break;
                case "list":
                    var page = Required<JobListRequest>(example.Args.GetProperty("page"));
                    var listed = new JobListResponse
                    {
                        Jobs = [new Job.JobRunning(RunningMarkJob())],
                        Total = 2,
                        Limit = page.Limit,
                        Next = new JobPosition { Created = "2026-01-01T00:00:01Z", Id = JobId.Parse("job-2") },
                    };
                    server.Answer = sent => Reply(server, sent, BusOperations.JobListRequested.Result.Name, new JobListResult { Response = listed });
                    AssertWrittenAlike(listed, await client.Job.ListAsync(page, deadline.Token));
                    break;
                case "cancel":
                    foreach (var accepted in new[] { false, true })
                    {
                        server.Answer = sent => Reply(server, sent, BusOperations.JobCancelRequested.Result.Name,
                            new JobCancelResultBusEnvelope { Response = new JobCancelResult { Cancelled = accepted } });
                        Assert.Equal(accepted, await client.Job.CancelAsync(job, deadline.Token));
                        await ExpectRequestAsync(server, row, example, deadline.Token);
                    }
                    continue;
                case "pollUntilComplete":
                    var seen = new List<Job>();
                    var responses = new Queue<Job>([running, finished]);
                    server.Answer = sent => Reply(server, sent, BusOperations.JobStatusRequested.Result.Name, new JobStatusResult { Response = responses.Dequeue() });
                    AssertWrittenAlike(finished, await client.Job.PollUntilCompleteAsync(job, new JobPollOptions { EveryMs = 1 },
                        onStatus: seen.Add, cancellation: deadline.Token));
                    AssertWrittenAlike<IReadOnlyList<Job>>([running, finished], seen);
                    await ExpectRequestAsync(server, row, example, deadline.Token);
                    break;
                default: throw new InvalidOperationException("Unknown Job request: " + method);
            }
            await ExpectRequestAsync(server, row, example, deadline.Token);
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }
    }

    [Fact]
    public async Task JobPollDeadlineAppliesWhileAStatusReplyIsPending()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        var clock = new FakeTimeProvider();
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http, clock);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var polling = client.Job.PollUntilCompleteAsync(JobId.Parse("job-1"), new JobPollOptions { WithinMs = 100 }, cancellation: deadline.Token);
        await server.Emits.Reader.ReadAsync(deadline.Token);
        clock.Advance(TimeSpan.FromMilliseconds(100));
        var error = await Assert.ThrowsAsync<BusRequestError>(() => polling);
        Assert.Equal("bus.timeout", error.Code);
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }

    private static async Task ExpectRequestAsync(Handler server, ClientSurfaceMethodsItem row, ClientSurfaceCasesItem example, CancellationToken cancellation)
    {
        var (body, _) = await server.Emits.Reader.ReadAsync(cancellation);
        Assert.Equal(SurfaceRequest(row), body.GetProperty("channel").GetString());
        Assert.True(JsonElement.DeepEquals(example.Sends, body.GetProperty("payload")));
    }

    /// <summary>Holds two values to being written as the same JSON: a job's params are held in a dictionary, which a
    /// record compares by reference.</summary>
    private static void AssertWrittenAlike<T>(T expected, T actual)
    {
        var written = JsonSerializer.SerializeToElement(actual);
        Assert.True(JsonElement.DeepEquals(JsonSerializer.SerializeToElement(expected), written), written.GetRawText());
    }

    private const string JobEndedAt = "2026-01-01T00:00:05Z";

    private static JobMetadata MetadataOf(JobId id, JobType type) => RunningMarkJob().Metadata with { Id = id, Type = type };

    private static Job CompleteJob(JobId id, JobType type, JobStoredResult result) => new Job.JobComplete(new JobComplete
    {
        Metadata = MetadataOf(id, type),
        Params = new JobParams { ResourceId = DelegatedResource },
        StartedAt = RunningMarkJob().StartedAt,
        CompletedAt = JobEndedAt,
        Result = result,
    });

    private static Job FailedJob(JobId id, JobType type, string error, FailureClass failureClass) => new Job.JobFailed(new JobFailed
    {
        Metadata = MetadataOf(id, type),
        Params = new JobParams { ResourceId = DelegatedResource },
        CompletedAt = JobEndedAt,
        Error = error,
        FailureClass = failureClass,
    });

    private static Job CancelledJob(JobId id, JobType type) => new Job.JobCancelled(new JobCancelled
    {
        Metadata = MetadataOf(id, type),
        Params = new JobParams { ResourceId = DelegatedResource },
        CompletedAt = JobEndedAt,
    });
}
