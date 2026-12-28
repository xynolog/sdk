using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Jobs;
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
                    var created = await client.Mark.AnnotationAsync(Required<MarkAnnotationRequest>(args.GetProperty("input")), instrument, deadline.Token);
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

    [Fact]
    public async Task JobAnnouncementsFollowTheirSurfaceCases()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var row = SurfaceStated("job", "announce");
        var channel = SurfaceObserves(row);
        using var client = new XynologClient(new HttpTransport("http://unit.test", "token", [channel], new TransportTiming(), httpClient: http), new ClientTiming());
        await OpenAsync(client.Transport);
        await using var frames = client.Job.Announce().GetAsyncEnumerator(deadline.Token);
        foreach (var example in row.Cases)
        {
            var payload = example.Sends;
            var next = frames.MoveNextAsync().AsTask();
            server.Stream.Push("event: bus-event\ndata: " + JsonSerializer.Serialize(new { channel, payload }) + "\n\n");
            Assert.True(await next);
            Js.Same(payload, Assert.IsType<Heard<JobAnnouncement>.Delivered>(frames.Current).Frame.Payload);
        }
    }

    [Theory]
    [InlineData("status")]
    [InlineData("list")]
    [InlineData("create")]
    [InlineData("take")]
    [InlineData("complete")]
    [InlineData("release")]
    [InlineData("cancel")]
    [InlineData("workers")]
    public async Task JobRequestsFollowTheirSurfaceCases(string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var row = SurfaceStated("job", method);
        var fresh = new Fresh();
        var job = Js.Read<Job>(Jobs.At("job-1", "complete", 3).With(new { result = new { found = 3 }, made = new { annotations = 2 } }));

        foreach (var example in row.Cases)
        {
            fresh.NextCase();
            var args = example.Args;
            var instrument = SurfaceInstrument(args);

            // The caller is given what the queue answers with.
            async Task GivesAsync<T>(string channel, T answer, Func<Task<T>> ask)
            {
                server.Answer = sent => Reply(server, sent, channel, new { response = answer });
                Js.Same(answer, await ask());
                var (body, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
                Assert.Equal(SurfaceRequest(row), Text(body, "channel"));
                fresh.Sent(example.Sends, body.GetProperty("payload"));
                Assert.False(server.Emits.Reader.TryPeek(out _));
            }

            // An ask that comes too late is answered all the same: with how the job stands.
            async Task GivesEitherWayAsync(string channel, Func<Task<JobReply>> ask)
            {
                foreach (var accepted in new[] { true, false }) await GivesAsync(channel, new JobReply { Accepted = accepted, Job = job }, ask);
            }

            switch (method)
            {
                case "status":
                    await GivesAsync(BusOperations.JobStatusRequested.Result.Name, job,
                        () => client.Job.StatusAsync(args.GetProperty("jobId").Deserialize<JobId>(), deadline.Token));
                    break;
                case "list":
                    var page = Required<JobListRequest>(args.GetProperty("page"));
                    await GivesAsync(BusOperations.JobListRequested.Result.Name, new JobListResponse
                    {
                        Jobs = [job],
                        Total = 2,
                        Limit = page.Limit,
                        Next = new JobPosition { Created = "2026-01-01T00:00:01Z", Id = JobId.Parse("job-2") },
                    }, () => client.Job.ListAsync(page, deadline.Token));
                    break;
                case "create":
                    await GivesAsync(BusOperations.JobCreate.Result.Name, Js.Read<Job>(Jobs.At("job-1", "pending", 1)),
                        () => client.Job.CreateAsync(Required<JobDescription>(args.GetProperty("job")), AskedOf(args), deadline.Token));
                    break;
                case "take":
                    foreach (var accepted in new[] { true, false })
                        await GivesAsync(BusOperations.JobTake.Result.Name, new JobTakeReply { Accepted = accepted, Job = job },
                            () => client.Job.TakeAsync(Required<Job>(args.GetProperty("job")), instrument, deadline.Token));
                    break;
                case "complete":
                    var result = args.TryGetProperty("result", out var stated) ? Required<JobResult>(stated) : null;
                    await GivesEitherWayAsync(BusOperations.JobSettle.Result.Name,
                        () => client.Job.CompleteAsync(Required<JobRunning>(args.GetProperty("job")), result, instrument, deadline.Token));
                    break;
                case "release":
                    var reached = args.TryGetProperty("reached", out var done) ? Required<JobReached>(done) : null;
                    await GivesEitherWayAsync(BusOperations.JobSettle.Result.Name,
                        () => client.Job.ReleaseAsync(Required<JobRunning>(args.GetProperty("job")), reached, instrument, deadline.Token));
                    break;
                case "cancel":
                    await GivesEitherWayAsync(BusOperations.JobCancelRequested.Result.Name,
                        () => client.Job.CancelAsync(args.GetProperty("jobId").Deserialize<JobId>(), instrument, deadline.Token));
                    break;
                case "workers":
                    IReadOnlyList<JobWorkersOfAccount> accounts = [Js.Read<JobWorkersOfAccount>(Js.Of(new
                    {
                        account = Jobs.Holder,
                        registeredAt = "2026-01-01T00:00:01.000Z",
                        workers = new[] { new { id = "a-worker", accepts = new[] { new { jobType = "mark", @params = new { motivation = "highlighting" } } } } },
                    }))];
                    server.Answer = sent => Reply(server, sent, BusOperations.JobWorkersRequested.Result.Name, new { response = new { accounts } });
                    Js.Same(accounts, await client.Job.WorkersAsync(deadline.Token));
                    await ExpectRequestAsync(server, row, example, deadline.Token);
                    break;
                default: throw new InvalidOperationException("Unknown Job request: " + method);
            }
        }
    }

    // The one case whose first request is not the operation's: a client says which workers it runs, and claims once that is
    // answered.
    [Fact]
    public async Task ClaimsFollowTheirSurfaceCases()
    {
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var row = SurfaceStated("job", "claim");
        var fresh = new Fresh();
        foreach (var example in row.Cases)
        {
            fresh.NextCase();
            using var server = new Handler();
            using var http = new HttpClient(server);
            using var client = new XynologClient(new HttpTransport("http://unit.test", "token", WorkerRules.JobClaimChannels, new TransportTiming(), httpClient: http), new ClientTiming());
            await OpenAsync(client.Transport);
            var stated = example.Args.GetProperty("worker");
            var worker = new Worker(Required<JobFilter[]>(stated.GetProperty("accepts")), stated.TryGetProperty("engine", out var engine) ? Required<Engine>(engine) : null);
            var coming = client.Job.Claim(worker).NextAsync(deadline.Token);

            var (listed, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(SurfaceRequest(row), Text(listed, "channel"));
            fresh.Sent(example.Sends, listed.GetProperty("payload"));
            Reply(server, listed, BusOperations.JobRegisterWorkers.Result.Name, new { response = example.Answers ?? throw new InvalidOperationException("claim states no answer") });
            foreach (var next in example.Then ?? throw new InvalidOperationException("claim states no follow-up"))
            {
                var follows = next switch
                {
                    ClientSurfaceThenItem.Request(var requested) => requested,
                    ClientSurfaceThenItem.Content => throw new InvalidOperationException("claim follows up on content"),
                };
                var (claim, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
                Assert.Equal(follows.Request, Text(claim, "channel"));
                fresh.Sent(follows.Sends, claim.GetProperty("payload"));
            }
            Assert.False(server.Emits.Reader.TryPeek(out _));
            client.Dispose();
            Assert.Null(await coming);
        }
    }

    [Theory]
    [InlineData("mark", "delegate")]
    [InlineData("yield", "delegate")]
    [InlineData("yield", "delegateAnchoredText")]
    public async Task DelegationsFollowTheirSurfaceCases(string space, string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var row = SurfaceStated(space, method);
        var fresh = new Fresh();
        var complete = Jobs.At("job-1", "complete", 3).With(new { result = new { found = 3 } });
        server.Answer = sent => Reply(server, sent, BusOperations.JobCreate.Result.Name, new { response = complete });

        foreach (var example in row.Cases)
        {
            fresh.NextCase();
            var args = ExpandSurfaceFixtures(example.Args);
            var (asked, askedOf) = (args.GetProperty("params"), AskedOf(args));
            var delegation = (space, method) switch
            {
                ("mark", "delegate") => client.Mark.Delegate(args.GetProperty("resourceId").Deserialize<ResourceId>(), Required<MarkJobParams>(asked), askedOf),
                ("yield", "delegate") => client.Yield.Delegate(Required<GenerationJobParams>(asked), askedOf),
                ("yield", "delegateAnchoredText") => client.Yield.DelegateAnchoredText(args.GetProperty("resourceId").Deserialize<ResourceId>(), Required<AnchoredTextJobParams>(asked), askedOf),
                _ => throw new InvalidOperationException("Unknown delegation: " + space + "." + method),
            };
            Assert.False(server.Emits.Reader.TryPeek(out _));
            Js.Same(complete, await delegation.CompleteAsync(deadline.Token));
            var (body, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(SurfaceRequest(row), Text(body, "channel"));
            fresh.Sent(ExpandSurfaceFixtures(example.Sends), body.GetProperty("payload"));
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }
    }

    private static UserId? AskedOf(JsonElement args) => args.TryGetProperty("askedOf", out var stated) ? stated.Deserialize<UserId>() : null;

    private static async Task ExpectRequestAsync(Handler server, ClientSurfaceMethodsItem row, ClientSurfaceCasesItem example, CancellationToken cancellation)
    {
        var (body, _) = await server.Emits.Reader.ReadAsync(cancellation);
        Assert.Equal(SurfaceRequest(row), body.GetProperty("channel").GetString());
        Assert.True(JsonElement.DeepEquals(example.Sends, body.GetProperty("payload")));
    }
}
