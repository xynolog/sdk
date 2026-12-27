using System.Diagnostics;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Jobs;
using Xynolog.Types;

internal sealed class WorkerDriver : IDisposable
{
    private readonly object gate = new();
    private readonly List<IDisposable> scopes = [];
    private XynologClient? client;
    /// <summary>Who works here, from the first claim on: a later client is given it too.</summary>
    private Worker? worker;
    private Claims? claims;
    /// <summary>The waits <c>open</c> stated of those its claims keep, as <see cref="ClaimOptions"/> names them.</summary>
    private ClaimOptions claimWaits = new();
    private Held? held;

    internal async Task RunAsync(JsonElement args)
    {
        var id = args.GetProperty("id").GetInt64();
        try
        {
            object? answer = null;
            switch (Text(args, "op"))
            {
                case "open":
                    // One that was open is closed first, as the client of a worker whose token is gone: its claims go with it, and
                    // the worker, with the job it holds, does not.
                    client?.Dispose();
                    claims = null;
                    var rows = StatedTiming.Rows(args);
                    var clientTiming = StatedTiming.Read<ClientTiming>(StatedTiming.Take<ClientTiming>(rows));
                    claimWaits = StatedTiming.Read<ClaimOptions>(StatedTiming.Take<ClaimOptions>(rows));
                    var timing = StatedTiming.Read<TransportTiming>(rows);
                    var commits = args.TryGetProperty("commits", out var enabled) && enabled.GetBoolean();
                    var channels = commits ? WorkerRules.JobClaimChannels.Concat(WorkerRules.JobCommitChannels) : WorkerRules.JobClaimChannels;
                    var transport = new HttpTransport(Text(args, "baseUrl"), Text(args, "token"), channels, timing);
                    client = new XynologClient(transport, timing: clientTiming);
                    _ = ReportStatesAsync(transport);
                    _ = ReportErrorsAsync(transport);
                    break;
                case "close":
                    if (claims is not null) await claims.StopAsync().ConfigureAwait(false);
                    Dispose();
                    break;
                case "claim":
                    if (claims is not null) throw new InvalidOperationException("This worker already claims.");
                    // A case that states no filters has the worker made before go on.
                    if (WireDriver.ReadIfStated<JobFilter[]>(args, "accepts") is { } accepts)
                        worker = new Worker(accepts, WireDriver.ReadIfStated<Engine>(args, "engine"), WireDriver.ReadIfStated<InferenceLimits>(args, "limits"));
                    claims = Opened.Job.Claim(Made, claimWaits);
                    _ = ReportJobsAsync(claims);
                    _ = ReportRefusalsAsync(claims);
                    _ = ReportStallsAsync(claims);
                    break;
                case "limits": Made.SetLimits(Required<InferenceLimits>(args, "limits")); break;
                case "vitals":
                    answer = (claims ?? throw new InvalidOperationException("No claims have started.")).Vitals();
                    break;
                case "subscribe-resource":
                    scopes.Add(Opened.Transport.SubscribeToResource(ResourceId.Parse(Text(args, "resource"))));
                    break;
                case "sync": break;
                default: answer = await SayForJobAsync(args).ConfigureAwait(false); break;
            }
            WireDriver.Say(Lines.Ok(id, JsonSerializer.SerializeToElement(answer)));
        }
        catch (XynologError error) { WireDriver.Say(Lines.Failed(id, error)); }
        catch (Exception error) { WireDriver.Say(Lines.Misuse(id, error)); }
    }

    private XynologClient Opened => client ?? throw new InvalidOperationException("No client is open.");
    private Worker Made => worker ?? throw new InvalidOperationException("No worker was made.");

    // Each job is the suite's to end, by its operations: the driver disposes of none.
    private async Task ReportJobsAsync(Claims claiming)
    {
        while (await claiming.NextAsync().ConfigureAwait(false) is { } job)
        {
            var previous = Activity.Current;
            var verb = JsonSerializer.SerializeToElement(job.JobType).GetString();
            var span = DriverSpans.Activities.StartActivity("job:" + verb, ActivityKind.Internal, job.Trace,
                new ActivityTagsCollection { ["job.id"] = job.JobId.Value });
            Activity.Current = previous;
            lock (gate)
            {
                held?.Dispose();
                // A stop asked for before the claim is said after it.
                WireDriver.Say(Lines.Claimed(job));
                held = new Held(job, span, job.Cancelled.Register(() => WireDriver.Say(Lines.Signalled(job.JobId))));
            }
        }
    }

    private static async Task ReportRefusalsAsync(Claims claiming)
    {
        await foreach (var refusal in claiming.Refused().ConfigureAwait(false))
            WireDriver.Say(Lines.Refused(refusal));
    }

    private static async Task ReportStallsAsync(Claims claiming)
    {
        await foreach (var stall in claiming.Stalled().ConfigureAwait(false)) WireDriver.Say(Lines.Stalled(stall.JobId));
    }

    private static async Task ReportStatesAsync(HttpTransport transport)
    {
        await foreach (var state in transport.States().ConfigureAwait(false)) WireDriver.Say(Lines.State(state));
    }

    private static async Task ReportErrorsAsync(HttpTransport transport)
    {
        await foreach (var error in transport.Errors().ConfigureAwait(false))
            WireDriver.Say(Lines.ErrorStream(error));
    }

    /// <summary>Has the job held do what <paramref name="args"/> state, and returns what the queue answered an end.</summary>
    private async Task<JobReply?> SayForJobAsync(JsonElement args)
    {
        Held current;
        lock (gate) current = held ?? throw new InvalidOperationException("No job is held.");
        var job = current.Job;
        var instrument = WireDriver.ReadIfStated<Instrument[]>(args, "instrument");
        var previous = Activity.Current;
        // An operation given `continuing` is run as the worker's code serving something else runs it: in a span of
        // that trace, not in the job's.
        var continuing = args.TryGetProperty("continuing", out _);
        var elsewhere = continuing
            ? DriverSpans.Continued(Text(args, "continuing"), "elsewhere")
            : null;
        Activity.Current = continuing ? elsewhere : current.Span;
        try
        {
            switch (Text(args, "op"))
            {
                case "progress":
                    await job.ProgressAsync(new JobProgress
                    {
                        Percentage = args.GetProperty("percentage").GetDouble(),
                        Message = WireDriver.ReadIfStated<JobProgressMessage>(args, "message"),
                    }).ConfigureAwait(false);
                    return null;
                case "checkpoint":
                    await job.CheckpointAsync(new JobCheckpoint
                    {
                        CompletedUnits = Required<string[]>(args, "completedUnits"),
                        UnitCursors = WireDriver.ReadIfStated<Dictionary<string, UnitCursor>>(args, "unitCursors"),
                    }).ConfigureAwait(false);
                    return null;
                case "commit":
                    await job.CommitAsync(ResourceId.Parse(Text(args, "resourceId")), Required<Annotation[]>(args, "annotations"), instrument).ConfigureAwait(false);
                    return null;
                case "complete":
                    return job switch
                    {
                        HeldMarkJob mark => await mark.CompleteAsync(Required<MarkJobResult>(args, "result"), instrument).ConfigureAwait(false),
                        HeldYieldJob yielding => await yielding.CompleteAsync(Required<YieldJobResult>(args, "result"), instrument).ConfigureAwait(false),
                        _ => throw new InvalidOperationException($"a held job of no verb: {job.GetType()}"),
                    };
                case "fail":
                    return await job.FailAsync(Text(args, "error"), new JobFailure
                    {
                        FailureClass = args.TryGetProperty("failureClass", out var failureClass) ? failureClass.Deserialize<FailureClass>() : null,
                        CompletedUnits = WireDriver.ReadIfStated<string[]>(args, "completedUnits"),
                        UnitCursors = WireDriver.ReadIfStated<Dictionary<string, UnitCursor>>(args, "unitCursors"),
                    }, instrument).ConfigureAwait(false);
                case "release":
                    return await job.ReleaseAsync(new JobReached
                    {
                        CompletedUnits = WireDriver.ReadIfStated<string[]>(args, "completedUnits"),
                        UnitCursors = WireDriver.ReadIfStated<Dictionary<string, UnitCursor>>(args, "unitCursors"),
                    }, instrument).ConfigureAwait(false);
                default: throw new InvalidOperationException("Unknown worker operation.");
            }
        }
        finally
        {
            elsewhere?.Dispose();
            Activity.Current = previous;
            if (job.Settled)
            {
                lock (gate)
                {
                    if (held == current)
                    {
                        current.Dispose();
                        held = null;
                    }
                }
            }
        }
    }

    // End of input kills the driver. Only an explicit close settles a held job.
    public void Dispose()
    {
        foreach (var scope in scopes) scope.Dispose();
        client?.Dispose();
        lock (gate)
        {
            held?.Dispose();
            held = null;
        }
    }

    private static string Text(JsonElement args, string name) => args.GetProperty(name).GetString() ?? throw new InvalidOperationException("Missing " + name);
    private static T Required<T>(JsonElement args, string name) where T : class =>
        args.GetProperty(name).Deserialize<T>() ?? throw new InvalidOperationException("Missing " + name);

    private sealed record Held(IHeldJob Job, Activity? Span, CancellationTokenRegistration Cancellation) : IDisposable
    {
        public void Dispose()
        {
            Cancellation.Dispose();
            Span?.Dispose();
        }
    }
}
