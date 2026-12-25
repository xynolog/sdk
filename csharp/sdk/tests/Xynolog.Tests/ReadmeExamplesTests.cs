using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Threading.Channels;
using Xynolog.Identifiers;
using Xynolog.SignIn;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    [Fact]
    public void EveryCSharpReadmeBlockMatchesAnExample()
    {
        var readme = File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "SDK-README.md")).ReplaceLineEndings("\n");
        var blocks = Regex.Matches(readme, @"(?m)^```csharp\n([\s\S]*?)^```$").Select(match => match.Groups[1].Value.TrimEnd()).ToArray();
        var examples = Directory.GetFiles(Path.Combine(AppContext.BaseDirectory, "Examples"), "*.cs")
            .Select(path => File.ReadAllText(path).ReplaceLineEndings("\n").TrimEnd());
        Assert.Equal(examples.Order(StringComparer.Ordinal), blocks.Order(StringComparer.Ordinal));
    }

    [Fact]
    public async Task ReadmeFirstProgramAsksTheKnowledgeBaseItsName()
    {
        using var gateway = new FaultyTransport(respond: (operation, _) =>
        {
            Assert.Equal(BusOperations.BrowseKbRequested.Request.Name, operation);
            return JsonSerializer.SerializeToElement(new KbDescription { Domain = "kb.example", Name = "Papers" });
        });
        using var http = new HttpClient(gateway, disposeHandler: false);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        Assert.Equal("Papers", await NameKnowledgeBase.RunAsync("http://unit.test", "test", http, deadline.Token));
        Assert.Equal(new[] { BusOperations.BrowseKbRequested.Request.Name }, gateway.RequestLog.Select(entry => entry.Channel));
    }

    [Fact]
    public async Task ReadmeExampleGathersThenCompletesADelegation()
    {
        var gathered = BusOperations.GatherResourceRequested.Request.Name;
        var create = BusOperations.JobCreate.Request.Name;
        var seenCreate = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var context = GenerationParameters().Context;
        using var gateway = new FaultyTransport(respond: (operation, _) =>
        {
            if (operation == gathered) return JsonSerializer.SerializeToElement(context);
            Assert.Equal(create, operation);
            seenCreate.TrySetResult();
            return JsonSerializer.SerializeToElement(new JobCreatedResultResponse { JobId = DelegatedJob });
        });
        using var http = new HttpClient(gateway, disposeHandler: false);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var pending = GatherAndDelegate.RunAsync("http://unit.test", "test", DelegatedResource, "file://notes.md", http, deadline.Token);
        if (await Task.WhenAny(pending, seenCreate.Task).WaitAsync(deadline.Token) == pending) await pending;
        var done = new YieldJobCompleteCommand { JobId = DelegatedJob, ResourceId = DelegatedResource };
        gateway.Deliver(new BusFrame
        {
            Channel = BusChannels.JobComplete.Name,
            Payload = JsonSerializer.SerializeToElement<JobCompleteCommand>(new JobCompleteCommand.YieldJobCompleteCommand(done)),
        });
        Assert.Equal(done, await pending);
        Assert.Equal(new[] { gathered, create }, gateway.RequestLog.Select(entry => entry.Channel));
    }

    /// <summary>The example records what the model is given before it is asked, and its answer after.</summary>
    [Fact]
    public async Task ReadmeExampleRecordsARunBetweenTheTwoTurnsOfAConversation()
    {
        var start = BusOperations.ConversationStartRun.Request.Name;
        var happened = new List<string>();
        var answer = new List<SentPart>();
        using var gateway = new FaultyTransport(respond: (operation, _) =>
        {
            happened.Add(operation);
            return null;
        })
        {
            Other = async (request, cancellation) =>
            {
                happened.Add(request.Method + " " + request.RequestUri?.AbsolutePath);
                answer = await ReadPartsAsync(request, cancellation);
                return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = JsonContent.Create(new CreateResourceResponse { ResourceId = ResourceId.Parse("res-" + happened.Count) }) };
            },
        };
        using var http = new HttpClient(gateway, disposeHandler: false);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "test", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await RecordConversation.RunAsync(client, ConversationId.Parse("c-1"), TurnId.Parse("t-1"), RunId.Parse("run-1"), TurnId.Parse("t-2"),
            "Where does the river begin?", (instructions, question, _) =>
            {
                happened.Add("asked");
                Assert.Equal(("Answer in one sentence.", "Where does the river begin?"), (instructions, question));
                return Task.FromResult("It begins in the hills.");
            }, deadline.Token);

        Assert.Equal(["PUT /conversations/c-1/turns/t-1", "POST /given-texts", start, "asked", "PUT /conversations/c-1/turns/t-2"], happened);
        using var expected = JsonDocument.Parse("""
            {"conversationId":"c-1","runId":"run-1","answersTurnId":"t-1","shownFromTurnId":"t-1","givenResourceIds":["res-2"],"instrument":[{"name":"gemma3:27b"}]}
            """);
        Assert.True(JsonElement.DeepEquals(expected.RootElement, Assert.Single(gateway.RequestLog).Payload));
        Assert.Equal([("priorTurnId", "t-1"), ("runId", "run-1"), ("instrument", """[{"name":"gemma3:27b"}]"""), ("file", "It begins in the hills.")],
            answer.Where(part => part.Name is not ("name" or "format")).Select(part => (part.Name, part.Text)));
    }

    [Fact]
    public async Task ReadmeExampleWatchesALiveResource()
    {
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var resource = SourceResource();
        using var gateway = new FaultyTransport(respond: (operation, _) =>
        {
            Assert.Equal(BusOperations.BrowseResourceRequested.Request.Name, operation);
            return JsonSerializer.SerializeToElement(new { resource, lastSequence = 1 });
        });
        using var session = await TestSessions.CreateTestSessionAsync(new(new ClientTiming(), new TransportTiming(), Transport: gateway), deadline.Token);
        session.SetToken("test");
        using var writer = new LineWriter();
        using var stop = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token);
        var watching = WatchResource.RunAsync(session.Client, resource.Id, writer, stop.Token);
        Assert.Equal("Loading…", await writer.Lines.Reader.ReadAsync(deadline.Token));
        Assert.Equal(resource.Name, await writer.Lines.Reader.ReadAsync(deadline.Token));
        stop.Cancel();
        await watching.WaitAsync(deadline.Token);
    }

    [Fact]
    public async Task ReadmeWorkerRefreshesARefusedTokenAndSettlesTheHeldJobOnStop()
    {
        var grants = 0;
        using var gateway = new Handler
        {
            EmitStatus = token => token == "first-token" ? HttpStatusCode.Unauthorized : HttpStatusCode.Accepted,
            Other = (request, _) => Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = request.RequestUri?.AbsolutePath switch
                {
                    "/.well-known/openid-configuration" => JsonContent.Create(new
                    {
                        issuer = "https://issuer.example",
                        authorization_endpoint = "https://issuer.example/authorize",
                        token_endpoint = "https://issuer.example/token",
                    }),
                    "/token" => JsonContent.Create(new
                    {
                        access_token = Interlocked.Increment(ref grants) == 1 ? "first-token" : "renewed-token",
                        expires_in = 60,
                    }),
                    "/api/users/me" => JsonContent.Create(new
                    {
                        did = "did:web:kb.example:agents:worker",
                        domain = "kb.example",
                        email = (string?)null,
                        name = (string?)null,
                        image = (string?)null,
                    }),
                    _ => throw new InvalidOperationException("Unexpected request"),
                },
            }),
        };
        using var http = new HttpClient(gateway, disposeHandler: false);
        using var service = new ServiceToken("https://issuer.example", "worker", "secret", new TransportTiming(), http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        using var stop = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token);
        var endpoint = new HttpEndpoint { Host = "kb.example", Port = 443, Protocol = HttpEndpointProtocol.Https };
        var filters = Required<JobFilter[]>(JsonSerializer.SerializeToElement(new[] { new { jobType = "mark", @params = new { motivation = "highlighting" } } }));
        var handling = new TaskCompletionSource<IHeldJob>(TaskCreationOptions.RunContinuationsAsynchronously);
        var worker = RunWorker.RunAsync(endpoint, service, filters, "gemma3:4b", "ollama", (job, _, cancellation) =>
        {
            handling.TrySetResult(job);
            return Task.Delay(Timeout.InfiniteTimeSpan, cancellation);
        }, http: http, cancellation: stop.Token);

        var (refused, firstToken) = await gateway.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusOperations.JobClaim.Request.Name, Text(refused, "channel"));
        Assert.Equal("first-token", firstToken);
        var (claim, renewedToken) = await gateway.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusOperations.JobClaim.Request.Name, Text(claim, "channel"));
        Assert.Equal("renewed-token", renewedToken);
        var claimKey = await gateway.EmitKeys.Reader.ReadAsync(deadline.Token);
        Assert.Equal(claimKey, await gateway.EmitKeys.Reader.ReadAsync(deadline.Token));
        Reply(gateway, claim, BusOperations.JobClaim.Result.Name, new JobClaimedResult { Response = RunningMarkJob() });
        var (started, startToken) = await gateway.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusChannels.JobStart.Name, Text(started, "channel"));
        Assert.Equal("""[{"name":"gemma3:4b","provider":"ollama"}]""", started.GetProperty("payload").GetProperty("instrument").GetRawText());
        Assert.Equal(renewedToken, startToken);
        Assert.NotEqual(claimKey, await gateway.EmitKeys.Reader.ReadAsync(deadline.Token));
        var held = await handling.Task.WaitAsync(deadline.Token);
        stop.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => worker.WaitAsync(deadline.Token));
        var (failed, stopToken) = await gateway.Emits.Reader.ReadAsync(deadline.Token);
        Assert.Equal(BusChannels.JobFail.Name, Text(failed, "channel"));
        Assert.Equal(renewedToken, stopToken);
        Assert.True(held.Settled);
        Assert.Equal(2, grants);
    }

    private sealed class LineWriter : StringWriter
    {
        internal Channel<string> Lines { get; } = Channel.CreateUnbounded<string>();

        public override Task WriteLineAsync(string? value)
        {
            Lines.Writer.TryWrite(value ?? "");
            return Task.CompletedTask;
        }
    }
}
