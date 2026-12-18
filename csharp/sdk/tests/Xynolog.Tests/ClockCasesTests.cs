using System.Globalization;
using System.Net;
using System.Text.Json;
using Xynolog.Discovery;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.Session;
using Xynolog.SignIn;
using Xynolog.Storage;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>
/// The time a client keeps, against protocol/specs/src/client/clock-cases.json. Each case builds its subject over a
/// network faked in this process, on a <see cref="StateCaseClock"/> that moves only when the case moves it, at this
/// SDK's timings, which are the table's, and with <see cref="ZeroRandom"/>, the lowest draw a source can give. A pass
/// stops the clock at each instant a timer falls due, in turn, and lets what falls due run there, so a wait ends at
/// the instant it was set to end, or the case fails. The clock is not FakeTimeProvider: it tells no one when its next
/// timer falls due, so a pass could stop at each such instant only by moving a millisecond at a time. A case plays on
/// a <see cref="CaseContext"/>, so a settle ends once the case's queue is empty, when nothing the case made ready is
/// left to run, and the wall clock plays no part in it.
/// </summary>
public sealed class ClockCasesTests
{
    private const string GatewayUrl = "http://gateway.test";
    private const string IssuerUrl = "http://issuer.test/realms/xynolog";
    private const string Subscribe = "/bus/subscribe";
    private const string Emit = "/bus/emit";
    private const string Health = "/api/health";
    private static readonly DateTimeOffset Began = DateTimeOffset.FromUnixTimeSeconds(2000000000);
    private static readonly ResourceId Resource = ResourceId.Parse("res-1");

    private static readonly IReadOnlyDictionary<ClientClockCasesSubject, Build> Subjects = new Dictionary<ClientClockCasesSubject, Build>
    {
        [ClientClockCasesSubject.RefusedStream] = RefusedStreamAsync,
        [ClientClockCasesSubject.UnansweredStream] = UnansweredStreamAsync,
        [ClientClockCasesSubject.DegradedStream] = DegradedStreamAsync,
        [ClientClockCasesSubject.ScopeTaken] = ScopeTakenAsync,
        [ClientClockCasesSubject.ScopeLetGo] = ScopeLetGoAsync,
        [ClientClockCasesSubject.HandoffLinger] = HandoffLingerAsync,
        [ClientClockCasesSubject.Renewal] = RenewalAsync,
        [ClientClockCasesSubject.DeviceGrant] = DeviceGrantAsync,
        [ClientClockCasesSubject.HeldJobStall] = HeldJobStallAsync,
        [ClientClockCasesSubject.Discovery] = DiscoveryAsync,
        [ClientClockCasesSubject.InvalidationWindow] = InvalidationWindowAsync,
        [ClientClockCasesSubject.SaveDebounce] = SaveDebounceAsync,
        [ClientClockCasesSubject.JobFollower] = JobFollowerAsync,
        [ClientClockCasesSubject.UnansweredRequest] = UnansweredRequestAsync,
        [ClientClockCasesSubject.UnansweredEmit] = UnansweredEmitAsync,
        [ClientClockCasesSubject.RefusedBusRequest] = RefusedBusRequestAsync,
        [ClientClockCasesSubject.TimedOutBusRequest] = TimedOutBusRequestAsync,
        [ClientClockCasesSubject.JobPoll] = JobPollAsync,
        [ClientClockCasesSubject.JobPollTimeout] = JobPollTimeoutAsync,
        [ClientClockCasesSubject.RefusedAgentSignIn] = RefusedAgentSignInAsync,
        [ClientClockCasesSubject.UnreachableAgentSignIn] = UnreachableAgentSignInAsync,
        [ClientClockCasesSubject.RefusedAgentGrant] = RefusedAgentGrantAsync,
        [ClientClockCasesSubject.SharedAccountToken] = SharedAccountTokenAsync,
        [ClientClockCasesSubject.RefusedAccountToken] = RefusedAccountTokenAsync,
    };

    // Each case by its subject, as the table writes it, and its name.
    public static IEnumerable<object[]> Cases() =>
        ProtocolData.ClientClockCases(ProtocolTree.Root).Cases.Select(row => new object[] { Named(row.Subject), row.Case });

    [Fact]
    public void ThisRunnerBuildsEverySubjectTheTableNamesAndNoOther()
    {
        var named = ProtocolData.ClientClockCases(ProtocolTree.Root).Cases.Select(row => row.Subject).Distinct();
        Assert.Equal(named.Order(), Subjects.Keys.Order());
    }

    [Theory]
    [MemberData(nameof(Cases))]
    public async Task AWaitEndsWhenItsCaseSays(string subject, string name) =>
        await PlayAsync(ProtocolData.ClientClockCases(ProtocolTree.Root).Cases.Single(row => Named(row.Subject) == subject && row.Case == name));

    [Fact]
    public async Task TheRunnerFailsACaseWhoseWaitEndsAMillisecondEarly()
    {
        var told = ProtocolData.ClientClockCases(ProtocolTree.Root).Cases.First(row => row.Subject == ClientClockCasesSubject.RefusedStream);
        var steps = told.Steps.ToArray();
        // The last millisecond of the first wait: the case is told the stream was opened again in it.
        Assert.Equal(new ClientClockCasesStepsItem.Counted(new ClientClockCasesCounted { Counted = 1 }), steps[2]);
        steps[2] = new ClientClockCasesStepsItem.Counted(new ClientClockCasesCounted { Counted = 2 });
        var failure = await Assert.ThrowsAsync<CaseFailed>(() => PlayAsync(told with { Steps = steps }));
        Assert.StartsWith("steps[2] ", failure.Message, StringComparison.Ordinal);
    }

    private static Task PlayAsync(ClientClockCasesCasesItem row) => CaseContext.PlayAsync(async context =>
    {
        await using var play = new Case(context);
        var subject = await play.AtOnceAsync(Subjects[row.Subject](row.Given, play));
        var at = 0;
        foreach (var step in row.Steps)
        {
            try { await play.PerformAsync(step, subject); }
            catch (CaseFailed broken) { throw new CaseFailed($"steps[{at}] {step}, at {play.AtMs} ms: {broken.Message}"); }
            at++;
        }
    });

    /// <summary>A subject, by its name in the table.</summary>
    private static string Named(ClientClockCasesSubject subject) =>
        JsonSerializer.SerializeToElement(subject).GetString() ?? throw new InvalidOperationException("A subject has no name");

    /// <summary>A duration as the table states it, in milliseconds: a whole number of them.</summary>
    private static long DurationMs(ClientClockCasesPassPass value) => value switch
    {
        ClientClockCasesPassPass.Integer(var ms) => ms,
        ClientClockCasesPassPass.Object(var timed) => TimedMs(timed),
    };

    /// <summary>A duration of a timing, times what the table scales it by, and the milliseconds it adds.</summary>
    private static long TimedMs(ClientClockCasesObject value)
    {
        var scaled = TimingMs(value.Timing) * (value.Times ?? 1) + (value.PlusMs ?? 0);
        if (!double.IsInteger(scaled)) throw new CaseFailed($"{value} is not a whole number of milliseconds");
        return (long)scaled;
    }

    /// <summary>A duration protocol/specs/src/client/timing.json names, as this SDK reads it. A retry budget's member follows its budget and a `.`.</summary>
    private static double TimingMs(string name) => name.Split('.') switch
    {
        [var single] => ProtocolTiming.Of(single).GetDouble(),
        [var budget, var member] => ProtocolTiming.Of(budget).GetProperty(member).GetDouble(),
        _ => throw new CaseFailed($"{name} is no duration of this SDK's timing"),
    };

    private static int? Seconds(long? stated) => stated is { } seconds ? checked((int)seconds) : null;

    private static JsonElement Parsed(string json) => JsonSerializer.Deserialize<JsonElement>(json);

    private static T Read<T>(string json) where T : class =>
        JsonSerializer.Deserialize<T>(json) ?? throw new InvalidOperationException("A fixture is null");

    private static CaseFailed Unscripted(string operation) =>
        new($"the gateway was asked {operation}, which this subject does not have it answer");

    private static int Sent(FaultyTransport transport, string operation) =>
        transport.RequestLog.Count(entry => entry.Channel == operation);

    // ── The gateway ─────────────────────────────────────────────────────────

    private static HttpTransport Over(Gateway gateway, Case play)
    {
        var http = play.Keep(new HttpClient(gateway) { Timeout = Timeout.InfiniteTimeSpan });
        return play.Keep(new HttpTransport(GatewayUrl, "a-token", BusRegistry.BridgedChannels, new TransportTiming(), httpClient: http,
            timeProvider: play.Clock, random: play.Random));
    }

    private static Task<Subject> RefusedStreamAsync(ClientClockCasesGiven? given, Case play)
    {
        var gateway = new Gateway(StreamAnswer.Refuses, Seconds(given?.RetryAfterSeconds));
        Over(gateway, play);
        return Task.FromResult(new Subject(() => gateway.Asked(Subscribe), null));
    }

    private static Task<Subject> UnansweredStreamAsync(ClientClockCasesGiven? given, Case play)
    {
        var gateway = new Gateway(StreamAnswer.Never, null);
        Over(gateway, play);
        return Task.FromResult(new Subject(() => gateway.Asked(Subscribe), null));
    }

    private static Task<Subject> DegradedStreamAsync(ClientClockCasesGiven? given, Case play)
    {
        var transport = Over(new Gateway(StreamAnswer.Refuses, Seconds(given?.RetryAfterSeconds)), play);
        var degraded = 0;
        play.Running(async stop =>
        {
            await foreach (var state in transport.States(stop))
                if (state == ConnectionState.Degraded) Interlocked.Increment(ref degraded);
        });
        return Task.FromResult(new Subject(() => Volatile.Read(ref degraded), null));
    }

    private static Task<Subject> ScopeTakenAsync(ClientClockCasesGiven? given, Case play)
    {
        var gateway = new Gateway(StreamAnswer.Holds, null);
        var transport = Over(gateway, play);
        return Task.FromResult(new Subject(() => gateway.Asked(Subscribe), () =>
        {
            play.Keep(transport.SubscribeToResource(Resource));
            return Task.CompletedTask;
        }));
    }

    private static async Task<Subject> ScopeLetGoAsync(ClientClockCasesGiven? given, Case play)
    {
        var gateway = new Gateway(StreamAnswer.Holds, null);
        var transport = Over(gateway, play);
        await play.SettleAsync();
        if (transport.State != ConnectionState.Open) throw new CaseFailed($"the stream is {transport.State}, not open");
        var hold = transport.SubscribeToResource(Resource);
        return new Subject(() => gateway.Asked(Subscribe), () =>
        {
            hold.Dispose();
            return Task.CompletedTask;
        });
    }

    private static Task<Subject> HandoffLingerAsync(ClientClockCasesGiven? given, Case play)
    {
        var gateway = new Gateway(StreamAnswer.Holds, null);
        var transport = Over(gateway, play);
        return Task.FromResult(new Subject(() => gateway.Closed, () =>
        {
            play.Keep(transport.SubscribeToResource(Resource));
            return Task.CompletedTask;
        }));
    }

    private static Task<Subject> UnansweredRequestAsync(ClientClockCasesGiven? given, Case play)
    {
        var transport = Over(new Gateway(StreamAnswer.Holds, null, Health), play);
        var asked = play.Running(transport.HealthCheckAsync);
        return Task.FromResult(new Subject(() =>
        {
            if (!asked.IsCompleted) return 0;
            if (asked.Exception?.InnerException is TransportError { Status: null }) return 1;
            throw new CaseFailed($"the health check ended otherwise: {asked.Status}, {asked.Exception?.InnerException?.Message}");
        }, null));
    }

    private static Task<Subject> UnansweredEmitAsync(ClientClockCasesGiven? given, Case play)
    {
        var gateway = new Gateway(StreamAnswer.Holds, null, Emit);
        var transport = Over(gateway, play);
        play.Running(stop => transport.EmitAsync("beckon:hover", Parsed("""{"annotationId":"ann-1"}"""), cancellation: stop));
        return Task.FromResult(new Subject(() => gateway.Asked(Emit), null));
    }

    /// <summary>A bus request of a resource's events, made as the case begins, over a gateway that holds its stream open and refuses every emit.</summary>
    private static (Gateway Gateway, Task Asked) RefusedRequest(ClientClockCasesGiven? given, Case play)
    {
        var gateway = new Gateway(StreamAnswer.Holds, Seconds(given?.RetryAfterSeconds)) { Refused = [Emit] };
        var transport = Over(gateway, play);
        var asked = play.Running(stop => transport.RequestAsync("browse:events-requested", Parsed("""{"resourceId":"res-1"}"""), new ClientTiming().BusRequestTimeoutMs, stop));
        return (gateway, asked);
    }

    private static Task<Subject> RefusedBusRequestAsync(ClientClockCasesGiven? given, Case play)
    {
        var (gateway, asked) = RefusedRequest(given, play);
        return Task.FromResult(new Subject(() =>
        {
            // How it fails is what timedOutBusRequest counts.
            if (asked.IsCompletedSuccessfully) throw new CaseFailed("the request was answered");
            return gateway.Asked(Emit);
        }, null));
    }

    private static Task<Subject> TimedOutBusRequestAsync(ClientClockCasesGiven? given, Case play)
    {
        var (_, asked) = RefusedRequest(given, play);
        return Task.FromResult(new Subject(() =>
        {
            if (!asked.IsCompleted) return 0;
            if (asked.Exception?.InnerException is BusRequestError { Code: "bus.timeout" }) return 1;
            throw new CaseFailed($"the request ended otherwise: {asked.Status}, {asked.Exception?.InnerException?.Message}");
        }, null));
    }

    // ── The issuer ──────────────────────────────────────────────────────────

    private static Task<Subject> DeviceGrantAsync(ClientClockCasesGiven? given, Case play)
    {
        var answers = (given?.Answers ?? throw new CaseFailed("a device grant's case states what the issuer answers")).ToArray();
        var issuer = new DeviceIssuer(Seconds(given?.IntervalSeconds), answers);
        var http = play.Keep(new HttpClient(issuer) { Timeout = Timeout.InfiniteTimeSpan });
        var signIn = play.Keep(new SignIn.Issuer(new TransportTiming(), http, play.Clock, play.Random));
        var endpoint = Read<HttpEndpoint>("""{"kind":"http","host":"gateway.test","port":80,"protocol":"http"}""");
        play.Running(stop => signIn.SignInDeviceAsync(endpoint, new MemorySignIn(), _ => { }, stop));
        return Task.FromResult(new Subject(() => issuer.TokenAsks, null));
    }

    // ── A session ───────────────────────────────────────────────────────────

    private static async Task<Subject> RenewalAsync(ClientClockCasesGiven? given, Case play)
    {
        var lifetime = Seconds(given?.LifetimeSeconds) ?? throw new CaseFailed("a renewal's case states how long its tokens live");
        var renewals = 0;
        string Issued()
        {
            var now = play.Clock.GetUtcNow().ToUnixTimeSeconds();
            return TokenTests.Jwt(new { iat = now, exp = now + lifetime });
        }
        var kept = new MemorySignIn(new StoredSession
        {
            Access = new AccessToken(Issued()),
            Refresh = "a-refresh-token",
            ClientId = SignInPolicy.ScriptClientId,
            TokenEndpoint = IssuerUrl + "/token",
        });
        var alice = Read<UserResponse>("""{"did":"did:web:example.org:users:alice","domain":"example.org","email":null,"name":null,"image":null}""");
        var session = play.Keep(new KeptSession(kept, new TransportTiming(), (_, _) =>
        {
            Interlocked.Increment(ref renewals);
            return Task.FromResult<string?>(Issued());
        }, (_, _) => Task.FromResult(alice), play.Clock, play.Random, onAuthFailed: null));
        await session.ReadyAsync();
        return new Subject(() => Volatile.Read(ref renewals), null);
    }

    // ── An agent's sign-in ──────────────────────────────────────────────────

    private static Task<Subject> RefusedAgentSignInAsync(ClientClockCasesGiven? given, Case play) =>
        Task.FromResult(AgentSignIn(play, new AgentServers(play.Clock, null, GivenStatus(given), false)));

    private static Task<Subject> UnreachableAgentSignInAsync(ClientClockCasesGiven? given, Case play) =>
        Task.FromResult(AgentSignIn(play, new AgentServers(play.Clock, null, null, true)));

    private static Task<Subject> RefusedAgentGrantAsync(ClientClockCasesGiven? given, Case play) =>
        Task.FromResult(AgentSignIn(play, new AgentServers(play.Clock, GivenStatus(given), null, false)));

    private static HttpStatusCode GivenStatus(ClientClockCasesGiven? given) =>
        (HttpStatusCode)checked((int)(given?.Status ?? throw new CaseFailed("an agent's sign-in case states the status it is refused with")));

    /// <summary>An agent's sign-in at <paramref name="servers"/>, set going as the case begins. It is to fail, and its failure is thrown to it.</summary>
    private static Subject AgentSignIn(Case play, AgentServers servers)
    {
        var http = play.Keep(new HttpClient(servers) { Timeout = Timeout.InfiniteTimeSpan });
        var service = play.Keep(new ServiceToken(IssuerUrl, "smelter", "a-client-secret", new TransportTiming(), http, play.Clock, play.Random));
        var agent = play.Keep(new AgentToken(Read<HttpEndpoint>("""{"kind":"http","host":"gateway.test","port":80,"protocol":"http"}"""), service, new TransportTiming(), http));
        var signingIn = play.Running(agent.SignInAsync);
        return new Subject(() =>
        {
            if (signingIn.IsCompleted && signingIn.Exception is null) throw new CaseFailed($"the sign-in ended {signingIn.Status}, not thrown to its caller");
            return servers.Sent;
        }, null);
    }

    // ── An account's one token ──────────────────────────────────────────────

    private static async Task<Subject> SharedAccountTokenAsync(ClientClockCasesGiven? given, Case play)
    {
        var (servers, service, _) = await SignedInAgentAsync(play);
        return new Subject(() => servers.Grants, () => service.TokenAsync(null, false, CancellationToken.None));
    }

    private static async Task<Subject> RefusedAccountTokenAsync(ClientClockCasesGiven? given, Case play)
    {
        var (servers, service, agent) = await SignedInAgentAsync(play);
        var held = await service.TokenAsync(null, false, CancellationToken.None);
        return new Subject(() => servers.Grants, async () =>
        {
            var refused = held;
            var agentRenewed = agent.RefreshAsync(agent.Token);
            var renewed = service.TokenAsync(refused, false, CancellationToken.None);
            await agentRenewed;
            held = await renewed;
            await service.TokenAsync(refused, false, CancellationToken.None);
        });
    }

    /// <summary>An agent signed in at <see cref="AccountServers"/> as the case begins, and the service whose tokens it
    /// holds, which the runner asks directly as a second client of the account.</summary>
    private static async Task<(AccountServers Servers, ServiceToken Service, AgentToken Agent)> SignedInAgentAsync(Case play)
    {
        var servers = new AccountServers(play.Clock);
        var http = play.Keep(new HttpClient(servers) { Timeout = Timeout.InfiniteTimeSpan });
        var service = play.Keep(new ServiceToken(IssuerUrl, "smelter", "a-client-secret", new TransportTiming(), http, play.Clock, play.Random));
        var agent = play.Keep(new AgentToken(Read<HttpEndpoint>("""{"kind":"http","host":"gateway.test","port":80,"protocol":"http"}"""), service, new TransportTiming(), http));
        await agent.SignInAsync();
        return (servers, service, agent);
    }

    // ── A worker's claims ───────────────────────────────────────────────────

    private static async Task<Subject> HeldJobStallAsync(ClientClockCasesGiven? given, Case play)
    {
        var claim = BusOperations.JobClaim.Request.Name;
        var dispatcher = play.Keep(new FaultyTransport(respond: (operation, _) => operation == claim
            ? Parsed("""{"status":"running","metadata":{"id":"job-1","type":"mark","userId":"did:web:example.org:users:alice","created":"2026-10-01T00:00:00.000Z","retryCount":0,"maxRetries":1},"params":{"resourceId":"res-1","motivation":"highlighting"},"startedAt":"2026-10-01T00:00:01.000Z","progress":{}}""")
            : throw Unscripted(operation), timeProvider: play.Clock));
        var http = play.Keep(new HttpClient(dispatcher, disposeHandler: false) { Timeout = Timeout.InfiniteTimeSpan });
        var client = play.Keep(new XynologClient(new HttpTransport(GatewayUrl, "a-token", WorkerRules.JobClaimChannels,
            new TransportTiming(), httpClient: http, timeProvider: play.Clock, random: play.Random), new ClientTiming()));
        var claims = client.Job.Claim(new ClaimOptions { Accepts = Read<JobFilter[]>("""[{"jobType":"mark","params":{"motivation":"highlighting"}}]""") });
        play.Then(claims.StopAsync);
        var job = await claims.NextAsync() ?? throw new CaseFailed("the claims handed no job");
        var stalls = 0;
        _ = play.Running(async stop =>
        {
            await foreach (var _ in claims.Stalled(stop)) Interlocked.Increment(ref stalls);
        });
        return new Subject(() => Volatile.Read(ref stalls), () => job.ProgressAsync(new JobProgress { Percentage = 50 }));
    }

    // ── Discovery ───────────────────────────────────────────────────────────

    private static Task<Subject> DiscoveryAsync(ClientClockCasesGiven? given, Case play)
    {
        var document = new LauncherDocument(new DiscoveryRead.DiscoveryManaged(new DiscoveryManaged
        {
            Kbs = [Read<DiscoveredKB>(
                """{"host":"localhost","port":4000,"placement":"local","managedBy":"xynolog-launcher","did":"did:web:example.org:kb-a"}""")],
        }));
        play.Running(async stop =>
        {
            await foreach (var _ in LauncherDiscovery.SubscribeDiscovery(document, LauncherDiscovery.DiscoveryInterval, play.Clock, stop)) { }
        });
        return Task.FromResult(new Subject(() => document.Reads, null));
    }

    // ── A client's queries and caches ───────────────────────────────────────

    private static Task<Subject> InvalidationWindowAsync(ClientClockCasesGiven? given, Case play)
    {
        var events = BusOperations.BrowseEventsRequested.Request.Name;
        var gateway = play.Keep(new FaultyTransport(respond: (operation, _) => operation == events
            ? Parsed("""{"events":[],"total":0,"resourceId":"res-1"}""")
            : throw Unscripted(operation), timeProvider: play.Clock));
        var http = play.Keep(new HttpClient(gateway, disposeHandler: false) { Timeout = Timeout.InfiniteTimeSpan });
        var client = play.Keep(new XynologClient(GatewayUrl, new ClientTiming(), new TransportTiming(), "a-token", http, play.Clock, play.Random));
        play.Running(async stop =>
        {
            await foreach (var _ in client.Browse.Events(Resource).WithCancellation(stop)) { }
        });
        var added = new BusFrame
        {
            Channel = BusChannels.MarkAdded.Name,
            Scope = Resource,
            Payload = Parsed("""{"id":"evt-1","type":"mark:added","timestamp":"2026-10-06T00:00:00.000Z","userId":"did:web:example.org:users:alice","version":1,"payload":{},"metadata":{"sequenceNumber":1},"resourceId":"res-1"}"""),
        };
        // The frame enters the client where its stream hands every frame it reads: the stream carries the resource's
        // scope only once reconnectDebounceMs has passed, and the case delivers before any time has.
        return Task.FromResult(new Subject(() => Sent(gateway, events), () =>
        {
            client.Bus.Receive(new ReceivedBusFrame(added, default));
            return Task.CompletedTask;
        }));
    }

    private static Task<Subject> SaveDebounceAsync(ClientClockCasesGiven? given, Case play)
    {
        var saves = new Saves();
        var person = Registry.RegistryStorage.PersonKey(UserId.Parse("did:web:example.org:users:alice"));
        var storage = play.Keep(new LiveCacheStorage(new CachePersistence(saves, "kb-a", person), play.Clock, () => false));
        var cache = play.Keep(new Cache<ResourceId, ResourceDescriptor>((key, _) => throw new CaseFailed($"a cache that is only written fetched {key}"), null,
            play.Clock, TimeSpan.FromMilliseconds(new ClientTiming().InvalidationWindowMs), storage.Changed("resource")));
        storage.Start([storage.Keep("resource", cache, KeptKeys.ByResource<ResourceDescriptor>())], _ => { });
        var changes = 0;
        return Task.FromResult(new Subject(() => saves.Count, () =>
        {
            cache.Set(Resource, Read<ResourceDescriptor>($$"""{"@context":"https://schema.org/","@id":"res-1","name":"{{++changes}}","representations":[]}"""));
            return Task.CompletedTask;
        }));
    }

    private static Task<Subject> JobFollowerAsync(ClientClockCasesGiven? given, Case play)
    {
        var create = BusOperations.JobCreate.Request.Name;
        var status = BusOperations.JobStatusRequested.Request.Name;
        var queue = play.Keep(new FaultyTransport(respond: (operation, _) =>
            operation == create ? Parsed("""{"jobId":"job-1"}""")
            : operation == status ? Parsed("""{"jobId":"job-1","type":"mark","status":"running","userId":"did:web:example.org:users:alice","created":"2026-10-01T00:00:00.000Z"}""")
            : throw Unscripted(operation), timeProvider: play.Clock));
        var http = play.Keep(new HttpClient(queue, disposeHandler: false) { Timeout = Timeout.InfiniteTimeSpan });
        var client = play.Keep(new XynologClient(GatewayUrl, new ClientTiming(), new TransportTiming(), "a-token", http, play.Clock, play.Random));
        var highlighting = Read<MarkJobParams>("""{"motivation":"highlighting"}""");
        play.Running(async stop =>
        {
            await foreach (var _ in client.Mark.Delegate(Resource, highlighting).WithCancellation(stop)) { }
        });
        var progressed = new BusFrame
        {
            Channel = BusChannels.JobReportProgress.Name,
            Payload = Parsed("""{"resourceId":"res-1","jobId":"job-1","jobType":"mark","percentage":10,"progress":{"percentage":10}}"""),
        };
        return Task.FromResult(new Subject(() => Sent(queue, status), () =>
        {
            queue.Deliver(progressed);
            return Task.CompletedTask;
        }));
    }

    /// <summary>A job's pollUntilComplete, naming no interval and no limit, set going as the case begins, over a queue
    /// that answers every ask of the job's status with the job running.</summary>
    private static (FaultyTransport Queue, Task Polled) PolledJob(Case play)
    {
        var queue = play.Keep(new FaultyTransport(respond: (operation, _) => operation == BusOperations.JobStatusRequested.Request.Name
            ? Parsed("""{"jobId":"job-1","type":"mark","status":"running","userId":"did:web:example.org:users:alice","created":"2026-10-01T00:00:00.000Z"}""")
            : throw Unscripted(operation), timeProvider: play.Clock));
        var http = play.Keep(new HttpClient(queue, disposeHandler: false) { Timeout = Timeout.InfiniteTimeSpan });
        var client = play.Keep(new XynologClient(GatewayUrl, new ClientTiming(), new TransportTiming(), "a-token", http, play.Clock, play.Random));
        return (queue, play.Running(stop => client.Job.PollUntilCompleteAsync(JobId.Parse("job-1"), cancellation: stop)));
    }

    private static Task<Subject> JobPollAsync(ClientClockCasesGiven? given, Case play)
    {
        var (queue, polled) = PolledJob(play);
        return Task.FromResult(new Subject(() =>
        {
            // How it fails is what jobPollTimeout counts.
            if (polled.IsCompletedSuccessfully) throw new CaseFailed("the poll ended with the job running");
            return Sent(queue, BusOperations.JobStatusRequested.Request.Name);
        }, null));
    }

    private static Task<Subject> JobPollTimeoutAsync(ClientClockCasesGiven? given, Case play)
    {
        var (_, polled) = PolledJob(play);
        return Task.FromResult(new Subject(() =>
        {
            if (!polled.IsCompleted) return 0;
            if (polled.Exception?.InnerException is BusRequestError { Code: "bus.timeout" }) return 1;
            throw new CaseFailed($"the poll ended otherwise: {polled.Status}, {polled.Exception?.InnerException?.Message}");
        }, null));
    }

    // ── What a case is played with ──────────────────────────────────────────

    private delegate Task<Subject> Build(ClientClockCasesGiven? given, Case play);

    /// <summary>What a case drives: what it counts, and its action, when it has one.</summary>
    private sealed record Subject(Func<int> Counted, Func<Task>? Act);

    private sealed class CaseFailed(string message) : Exception(message);

    /// <summary>A storage that holds nothing and counts each save set in it.</summary>
    private sealed class Saves : ISessionStorage
    {
        private int count;
        internal int Count => Volatile.Read(ref count);
        public string? Get(string key) => null;
        public void Set(string key, string value) => Interlocked.Increment(ref count);
        public void Delete(string key) => throw new CaseFailed($"a cache that only saves deleted {key}");
        public void Update(string key, Func<string?, string?> change) => throw new CaseFailed($"a cache that only saves updated {key}");
        public IDisposable? Subscribe(Action<string, string?> onChange) => null;
    }

    /// <summary>A case's clock, random source and what is to be closed once it is over, on the context it plays on.</summary>
    private sealed class Case(CaseContext context) : IAsyncDisposable
    {
        private readonly Stack<Func<Task>> undo = new();
        private readonly CancellationTokenSource stopping = new();

        internal StateCaseClock Clock { get; } = new(Began);
        internal ZeroRandom Random { get; } = new();

        /// <summary>Where the case's clock stands, in whole milliseconds since the case began.</summary>
        internal long AtMs { get; private set; }

        internal T Keep<T>(T owned) where T : IDisposable
        {
            undo.Push(() =>
            {
                owned.Dispose();
                return Task.CompletedTask;
            });
            return owned;
        }

        internal void Then(Func<Task> undoing) => undo.Push(undoing);

        /// <summary><paramref name="work"/> set going, and stopped once the case is over, however it then ends.</summary>
        internal Task Running(Func<CancellationToken, Task> work)
        {
            var task = work(stopping.Token);
            undo.Push(async () =>
            {
                stopping.Cancel();
                await context.DrainAsync();
                if (!task.IsCompleted) throw new CaseFailed("what it set going did not stop once the case was over");
            });
            return task;
        }

        /// <summary><paramref name="work"/>, which is to end with what is ready, the clock not moving.</summary>
        internal async Task<T> AtOnceAsync<T>(Task<T> work)
        {
            await context.DrainAsync();
            if (!work.IsCompleted) throw new CaseFailed("it did not end without the clock moving");
            return await work;
        }

        internal async Task AtOnceAsync(Task work)
        {
            await context.DrainAsync();
            if (!work.IsCompleted) throw new CaseFailed("it did not end without the clock moving");
            await work;
        }

        /// <summary>Let what is ready run, and what that makes ready, until nothing more is, without moving the clock: what
        /// falls due at this instant runs too.</summary>
        internal async Task SettleAsync()
        {
            do await context.DrainAsync();
            while (Clock.FireNext(Clock.GetTimestamp()));
            context.ThrowIfEscaped();
        }

        /// <summary>Settle, then move the clock <paramref name="ms"/> ahead: to each instant a timer falls due on the way, in turn, and what falls due runs there.</summary>
        private async Task PassAsync(long ms)
        {
            await SettleAsync();
            AtMs += ms;
            var until = AtMs * TimeSpan.TicksPerMillisecond;
            while (Clock.FireNext(until)) await SettleAsync();
            await SettleAsync();
        }

        internal async Task PerformAsync(ClientClockCasesStepsItem step, Subject subject)
        {
            switch (step)
            {
                case ClientClockCasesStepsItem.String(ClientClockCasesItemStepsItem.Settle):
                    await SettleAsync();
                    break;
                case ClientClockCasesStepsItem.String(ClientClockCasesItemStepsItem.Act):
                    var act = subject.Act ?? throw new CaseFailed("the subject has no action");
                    await AtOnceAsync(act());
                    await SettleAsync();
                    break;
                case ClientClockCasesStepsItem.String(var word):
                    throw new CaseFailed($"{word} is no step this runner performs");
                case ClientClockCasesStepsItem.Pass(var passed):
                    await PassAsync(DurationMs(passed.Pass));
                    break;
                case ClientClockCasesStepsItem.Counted(var expected):
                    await SettleAsync();
                    var times = subject.Counted();
                    if (times != expected.Counted) throw new CaseFailed($"counted {times}, not {expected.Counted}");
                    break;
            }
        }

        public async ValueTask DisposeAsync()
        {
            stopping.Cancel();
            while (undo.TryPop(out var next)) await next();
            stopping.Dispose();
        }
    }

    private enum StreamAnswer { Holds, Refuses, Never }

    /// <summary>
    /// A gateway in this process. It answers each request at once, as the subject has it answer, and counts what it is asked: a
    /// subscribe as <paramref name="stream"/> says, a request of a path <see cref="Refused"/> names with a 503, and one of a path
    /// <paramref name="unanswered"/> names never. Its refusals carry a Retry-After of <paramref name="retryAfterSeconds"/>, when it
    /// states one.
    /// </summary>
    private sealed class Gateway(StreamAnswer stream, int? retryAfterSeconds, params string[] unanswered) : HttpMessageHandler
    {
        private readonly object gate = new();

        /// <summary>The paths whose requests it refuses with a 503.</summary>
        internal string[] Refused { get; init; } = [];
        private readonly Dictionary<string, int> asked = new(StringComparer.Ordinal);
        private int closed;

        /// <summary>How many requests of <paramref name="path"/> it has been asked.</summary>
        internal int Asked(string path) { lock (gate) return asked.GetValueOrDefault(path); }

        /// <summary>How many of the streams it held open their readers have closed.</summary>
        internal int Closed => Volatile.Read(ref closed);

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            var path = request.RequestUri?.AbsolutePath;
            if (path is null) return Task.FromException<HttpResponseMessage>(new CaseFailed("a request named no address"));
            lock (gate) asked[path] = asked.GetValueOrDefault(path) + 1;
            if (unanswered.Contains(path, StringComparer.Ordinal) || path == Subscribe && stream == StreamAnswer.Never)
                return NeverAnswered(cancellationToken);
            if (Refused.Contains(path, StringComparer.Ordinal)) return Task.FromResult(Refusal());
            if (path != Subscribe)
                return Task.FromException<HttpResponseMessage>(new CaseFailed($"the gateway was asked {request.Method} {path}, which this subject does not have it answer"));
            if (stream == StreamAnswer.Holds)
            {
                var content = new StreamContent(new HeldOpen(() => Interlocked.Increment(ref closed)));
                content.Headers.ContentType = new("text/event-stream");
                return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = content });
            }
            return Task.FromResult(Refusal());
        }

        private HttpResponseMessage Refusal()
        {
            var refused = new HttpResponseMessage(HttpStatusCode.ServiceUnavailable) { Content = JsonContent.Create(new { error = "The gateway is not ready" }) };
            if (retryAfterSeconds is int seconds) refused.Headers.TryAddWithoutValidation("Retry-After", seconds.ToString(CultureInfo.InvariantCulture));
            return refused;
        }

        /// <summary>
        /// An answer that never comes, ended as canceled once whoever waits gives up. HttpClient awaits its handler with
        /// ConfigureAwait(false), and the BCL runs such a continuation where the handler's task ends only when no
        /// SynchronizationContext is current there; on a case's turn it would run on the thread pool. So the cancellation
        /// is completed with the turn's context lifted for that call, and HttpClient ends the request on the case's thread,
        /// as a connection the caller gave up on ends. This is also why the handler hands back the task itself, never an
        /// await of it: an await would end it on a turn.
        /// </summary>
        private static Task<HttpResponseMessage> NeverAnswered(CancellationToken cancellation)
        {
            var answer = new TaskCompletionSource<HttpResponseMessage>();
            cancellation.Register(() =>
            {
                var turn = SynchronizationContext.Current;
                SynchronizationContext.SetSynchronizationContext(null);
                try { answer.TrySetCanceled(cancellation); }
                finally { SynchronizationContext.SetSynchronizationContext(turn); }
            });
            return answer.Task;
        }
    }

    /// <summary>The body of a stream a gateway holds open and says nothing on. Its reader waits on it until it closes it.</summary>
    private sealed class HeldOpen(Action closed) : Stream
    {
        private readonly TaskCompletionSource closing = new();
        private int disposed;

        public override bool CanRead => true;
        public override bool CanSeek => false;
        public override bool CanWrite => false;
        public override long Length => throw new NotSupportedException();
        public override long Position { get => throw new NotSupportedException(); set => throw new NotSupportedException(); }
        public override void Flush() { }
        public override int Read(byte[] buffer, int offset, int count) => throw new NotSupportedException("A stream held open is read asynchronously");
        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();
        public override void SetLength(long value) => throw new NotSupportedException();
        public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();

        public override async ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default)
        {
            await Spawning.WaitAsync(closing.Task, cancellationToken);
            return 0;
        }

        public override Task<int> ReadAsync(byte[] buffer, int offset, int count, CancellationToken cancellationToken) =>
            ReadAsync(buffer.AsMemory(offset, count), cancellationToken).AsTask();

        protected override void Dispose(bool disposing)
        {
            if (disposing && Interlocked.Exchange(ref disposed, 1) == 0)
            {
                closing.TrySetResult();
                closed();
            }
            base.Dispose(disposing);
        }
    }

    /// <summary>
    /// A knowledge base that trusts an issuer, and the issuer, in this process: what a device grant asks. It mints a code
    /// that lives 900 seconds, with the interval the case states, and answers each ask of its token endpoint with the
    /// next of <paramref name="answers"/>, the last repeating.
    /// </summary>
    private sealed class DeviceIssuer(int? intervalSeconds, string[] answers) : HttpMessageHandler
    {
        private int tokenAsks;

        internal int TokenAsks => Volatile.Read(ref tokenAsks);

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            var address = request.RequestUri ?? throw new CaseFailed("a request named no address");
            var issuer = new Uri(IssuerUrl);
            return Task.FromResult((address.Host, address.AbsolutePath) switch
            {
                ("gateway.test", "/.well-known/oauth-protected-resource") => Answer(HttpStatusCode.OK, new Dictionary<string, object>
                {
                    ["resource"] = GatewayUrl,
                    ["authorization_servers"] = new[] { IssuerUrl },
                    ["bearer_methods_supported"] = new[] { "header" },
                }),
                var (host, path) when host == issuer.Host && path == issuer.AbsolutePath + "/.well-known/openid-configuration" =>
                    Answer(HttpStatusCode.OK, new Dictionary<string, object>
                    {
                        ["issuer"] = IssuerUrl,
                        ["authorization_endpoint"] = IssuerUrl + "/auth",
                        ["token_endpoint"] = IssuerUrl + "/token",
                        ["device_authorization_endpoint"] = IssuerUrl + "/device",
                    }),
                var (host, path) when host == issuer.Host && path == issuer.AbsolutePath + "/device" => Answer(HttpStatusCode.OK, Minted()),
                var (host, path) when host == issuer.Host && path == issuer.AbsolutePath + "/token" => Answer(HttpStatusCode.BadRequest,
                    new Dictionary<string, object> { ["error"] = answers[Math.Min(Interlocked.Increment(ref tokenAsks) - 1, answers.Length - 1)] }),
                _ => throw new CaseFailed($"the issuer was asked {request.Method} {address}, which a device grant does not ask"),
            });
        }

        private Dictionary<string, object> Minted()
        {
            var minted = new Dictionary<string, object>
            {
                ["device_code"] = "the-device-code",
                ["user_code"] = "WDJB-MJHT",
                ["verification_uri"] = "http://issuer.test/device",
                ["expires_in"] = 900,
            };
            if (intervalSeconds is int interval) minted["interval"] = interval;
            return minted;
        }

        private static HttpResponseMessage Answer(HttpStatusCode status, Dictionary<string, object> body) =>
            new(status) { Content = JsonContent.Create(body) };
    }

    /// <summary>
    /// An agent's issuer and the gateway it signs in at, in this process. The issuer answers each ask of its token endpoint
    /// with <paramref name="grantStatus"/>, or a token that lives an hour; the gateway answers who the agent is with
    /// <paramref name="namingStatus"/>, and every connection to it fails as it is made when
    /// <paramref name="unreachable"/>. It counts what the sign-in sent: its grants, and its requests of the gateway, a
    /// connection it tried among them.
    /// </summary>
    private sealed class AgentServers(TimeProvider clock, HttpStatusCode? grantStatus, HttpStatusCode? namingStatus, bool unreachable) : HttpMessageHandler
    {
        private int sent;
        private string? stray;

        internal int Sent => Volatile.Read(ref stray) is string asked
            ? throw new CaseFailed($"the sign-in asked {asked}, which this subject does not have it answer")
            : Volatile.Read(ref sent);

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            var address = request.RequestUri ?? throw new CaseFailed("a request named no address");
            var issuer = new Uri(IssuerUrl);
            if (address.Host == "gateway.test")
            {
                Interlocked.Increment(ref sent);
                if (unreachable)
                    return Task.FromException<HttpResponseMessage>(new HttpRequestException(HttpRequestError.ConnectionError, "the gateway refused the connection"));
                if (address.AbsolutePath != GatewayRoute.GetCurrentUser.Path || namingStatus is not HttpStatusCode refused) return Stray(request);
                return Task.FromResult(Answer(refused, new Dictionary<string, object>()));
            }
            if (address.Host != issuer.Host) return Stray(request);
            if (address.AbsolutePath == issuer.AbsolutePath + "/.well-known/openid-configuration")
                return Task.FromResult(Answer(HttpStatusCode.OK, new Dictionary<string, object>
                {
                    ["issuer"] = IssuerUrl,
                    ["authorization_endpoint"] = IssuerUrl + "/auth",
                    ["token_endpoint"] = IssuerUrl + "/token",
                }));
            if (address.AbsolutePath != issuer.AbsolutePath + "/token") return Stray(request);
            Interlocked.Increment(ref sent);
            if (grantStatus is HttpStatusCode refusing)
                return Task.FromResult(Answer(refusing, new Dictionary<string, object> { ["error"] = "temporarily_unavailable" }));
            var now = clock.GetUtcNow().ToUnixTimeSeconds();
            return Task.FromResult(Answer(HttpStatusCode.OK, new Dictionary<string, object>
            {
                ["access_token"] = TokenTests.Jwt(new { iat = now, exp = now + 3600 }),
                ["token_type"] = "Bearer",
                ["expires_in"] = 3600,
            }));
        }

        private Task<HttpResponseMessage> Stray(HttpRequestMessage request)
        {
            Interlocked.CompareExchange(ref stray, $"{request.Method} {request.RequestUri}", null);
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.NotFound));
        }

        private static HttpResponseMessage Answer<T>(HttpStatusCode status, Dictionary<string, T> body) =>
            new(status) { Content = JsonContent.Create(body) };
    }

    /// <summary>
    /// An account's issuer and the gateway its agent signs in at, in this process. The issuer grants another token each
    /// time it is asked, issued now and living an hour, and counts its grants; the gateway names the agent.
    /// </summary>
    private sealed class AccountServers(TimeProvider clock) : HttpMessageHandler
    {
        private int grants;

        internal int Grants => Volatile.Read(ref grants);

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            var address = request.RequestUri ?? throw new CaseFailed("a request named no address");
            var issuer = new Uri(IssuerUrl);
            if (address.Host == "gateway.test" && address.AbsolutePath == GatewayRoute.GetCurrentUser.Path)
                return Task.FromResult(Answer(new { did = "did:web:example.org:agents:smelter", domain = "example.org", email = (string?)null, name = (string?)null, image = (string?)null }));
            if (address.Host == issuer.Host && address.AbsolutePath == issuer.AbsolutePath + "/.well-known/openid-configuration")
                return Task.FromResult(Answer(new { issuer = IssuerUrl, authorization_endpoint = IssuerUrl + "/auth", token_endpoint = IssuerUrl + "/token" }));
            if (address.Host != issuer.Host || address.AbsolutePath != issuer.AbsolutePath + "/token")
                return Task.FromException<HttpResponseMessage>(new CaseFailed($"the account was asked {request.Method} {address}, which this subject does not have it answer"));
            // The grant's ordinal tells apart two tokens granted in one second.
            var grant = Interlocked.Increment(ref grants);
            var now = clock.GetUtcNow().ToUnixTimeSeconds();
            return Task.FromResult(Answer(new
            {
                access_token = TokenTests.Jwt(new { iat = now, exp = now + 3600, jti = $"grant-{grant}" }),
                token_type = "Bearer",
                expires_in = 3600,
            }));
        }

        private static HttpResponseMessage Answer<T>(T body) => new(HttpStatusCode.OK) { Content = JsonContent.Create(body) };
    }

    /// <summary>A launcher's document: <paramref name="first"/> at the first read, and unchanged at every read after it.</summary>
    private sealed class LauncherDocument(DiscoveryRead.DiscoveryManaged first) : DiscoveryTransport
    {
        private int reads;

        internal int Reads => Volatile.Read(ref reads);

        public Task<DiscoveryRead> ReadAsync(CancellationToken cancellation = default) =>
            Task.FromResult<DiscoveryRead>(Interlocked.Increment(ref reads) == 1 ? first : new DiscoveryRead.DiscoveryUnchanged(new DiscoveryUnchanged()));
    }
}
