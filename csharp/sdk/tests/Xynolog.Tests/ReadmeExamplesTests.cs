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
        var context = SurfaceFixture("context");
        var complete = Jobs.At("job-1", "complete", 3).With(new { made = new { resourceId = "res-new", resourceName = "Notes" } });
        using var gateway = new FaultyTransport(respond: (operation, _) => operation == gathered ? context : Js.Element(complete));
        using var http = new HttpClient(gateway, disposeHandler: false);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        Js.Same(complete, await GatherAndDelegate.RunAsync("http://unit.test", "test", ResourceId.Parse("res-1"), "file://notes.md", http, deadline.Token));
        Assert.Equal(new[] { gathered, create }, gateway.RequestLog.Select(entry => entry.Channel));
        Js.Same(new { jobType = "yield", @params = new { yields = "resource", context, title = "Notes", storageUri = "file://notes.md" } },
            gateway.RequestLog[1].Payload.GetProperty("job"));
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
    public async Task ReadmeWorkerRefreshesARefusedTokenAndGivesBackTheHeldJobOnStop()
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
        var worker = new Worker([Js.Read<JobFilter>(Js.Of(new { jobType = "mark", @params = new { motivation = "highlighting" } }))]);
        var handling = new TaskCompletionSource<IHeldJob>(TaskCreationOptions.RunContinuationsAsynchronously);
        var running = RunWorker.RunAsync(endpoint, service, worker, [new Instrument { Name = "gemma3:4b", Provider = "ollama" }], (job, instrument, cancellation) =>
        {
            Assert.Equal("gemma3:4b", Assert.Single(instrument).Name);
            handling.TrySetResult(job);
            return Task.Delay(Timeout.InfiniteTimeSpan, cancellation);
        }, http: http, cancellation: stop.Token);

        async Task<(JsonElement Sent, string? Token, string? Key)> SentAsync(string channel)
        {
            var (sent, token) = await gateway.Emits.Reader.ReadAsync(deadline.Token);
            Assert.Equal(channel, Text(sent, "channel"));
            return (sent, token, await gateway.EmitKeys.Reader.ReadAsync(deadline.Token));
        }

        var register = BusOperations.JobRegisterWorkers;
        var refused = await SentAsync(register.Request.Name);
        Assert.Equal("first-token", refused.Token);
        var listed = await SentAsync(register.Request.Name);
        Assert.Equal(("renewed-token", refused.Key), (listed.Token, listed.Key));
        Reply(gateway, listed.Sent, register.Result.Name, new { response = new { held = Array.Empty<string>() } });
        var claim = await SentAsync(BusOperations.JobClaim.Request.Name);
        Assert.Equal("renewed-token", claim.Token);
        Assert.NotEqual(listed.Key, claim.Key);
        Reply(gateway, claim.Sent, BusOperations.JobClaim.Result.Name,
            new { response = new { job = Jobs.Running("job-1", Jobs.ToHighlight).With(new { worker = worker.Id.Value }) } });
        var held = await handling.Task.WaitAsync(deadline.Token);

        // The worker is listed as taking no more, and gives its job back.
        gateway.Answer = sent =>
        {
            var channel = Text(sent, "channel");
            if (channel == register.Request.Name)
                Reply(gateway, sent, register.Result.Name, new { response = new { held = new[] { new { jobId = "job-1", worker = worker.Id.Value, attempt = 1 } } } });
            else Reply(gateway, sent, BusOperations.JobSettle.Result.Name, new { response = new { accepted = true, job = Jobs.At("job-1", "pending", 3) } });
        };
        stop.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => running.WaitAsync(deadline.Token));
        gateway.Emits.Writer.Complete();
        var last = new Dictionary<string, JsonElement>();
        await foreach (var (sent, token) in gateway.Emits.Reader.ReadAllAsync(deadline.Token))
        {
            Assert.Equal("renewed-token", token);
            last.Add(Text(sent, "channel"), sent.GetProperty("payload"));
        }
        Assert.Equal([register.Request.Name, BusOperations.JobSettle.Request.Name], last.Keys.Order(StringComparer.Ordinal));
        Js.Same(new { jobId = "job-1", attempt = 1, outcome = "released" }, last[BusOperations.JobSettle.Request.Name]);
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
