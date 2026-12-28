using System.Globalization;
using System.Text.Json;
using Xynolog.Jobs;
using Xynolog.Types;

namespace Xynolog;

/// <summary>One of the things a program runs that take jobs: what it takes, and the engine it does them with. A program makes
/// one for each of its loops when it starts, and gives it to <c>Job.Claim</c> of whatever client it has.
/// <para>The job in hand is the worker's, and not its client's. A client can close while the worker's code is busy with the
/// job, or before the end of its attempt is answered: the next client the worker is given to finds the job in hand, and says
/// the end that is still to be said before the worker claims.</para>
/// <para>It is given to one client at a time: given to another, it is taken from the first, whose claims end.</para></summary>
public sealed class Worker
{
    private readonly object gate = new();
    // Each filter as the wire carries it, which is what an announcement is compared with.
    private readonly JsonElement[] filters;
    private InferenceLimits? limits;
    // The claims it is given to: one client's.
    private Claims? at;
    // The attempt in hand: one its code works on, or one whose end is still to be said.
    private Holding? inHand;
    private DateTimeOffset? lastQueued;
    private DateTimeOffset? lastClaimed;
    private DateTimeOffset? lastFinished;
    private DateTimeOffset? lastActivity;
    private long activeAt;
    private long jobsCompleted;

    /// <summary>A worker that takes the jobs <paramref name="accepts"/> describes, with an id made here, which is never
    /// another's. <paramref name="engine"/> is what it does them with, null for one that uses none, and
    /// <paramref name="limits"/> that engine's, null while they are not known.</summary>
    /// <exception cref="ArgumentException"><paramref name="accepts"/> is empty: a worker takes some job.</exception>
    public Worker(IReadOnlyList<JobFilter> accepts, Engine? engine = null, InferenceLimits? limits = null)
    {
        ArgumentNullException.ThrowIfNull(accepts);
        if (accepts.Count == 0) throw new ArgumentException("A worker takes the jobs of at least one filter.", nameof(accepts));
        Accepts = [.. accepts];
        filters = [.. Accepts.Select(filter => JsonSerializer.SerializeToElement(filter))];
        Engine = engine;
        this.limits = limits;
    }

    /// <summary>The worker's id, by which it claims.</summary>
    public JobWorkerId Id { get; } = new(Guid.NewGuid().ToString());
    /// <summary>The jobs it takes: each that matches any one of these.</summary>
    public IReadOnlyList<JobFilter> Accepts { get; }
    /// <summary>What it does them with; null for one that uses none, as one that reads files for their text.</summary>
    public Engine? Engine { get; }
    /// <summary>Its engine's limits; null while they are not known.</summary>
    public InferenceLimits? Limits { get { lock (gate) return limits; } }

    /// <summary>Says that its engine's limits are <paramref name="known"/>. The client it is given to says so to the
    /// queue.</summary>
    public void SetLimits(InferenceLimits known)
    {
        ArgumentNullException.ThrowIfNull(known);
        Claims? given;
        lock (gate)
        {
            if (known == limits) return;
            limits = known;
            given = at;
        }
        given?.Roster.Ask();
    }

    /// <summary>The worker as its client lists it: with its id when it takes jobs, and without when it takes none.</summary>
    internal JobWorker Listed(bool takes) => new() { Id = takes ? Id : null, Accepts = Accepts, Engine = Engine, Limits = Limits };

    /// <summary>Whether it takes a job of <paramref name="type"/> that asks for <paramref name="asked"/>, each as the wire
    /// carries it.</summary>
    internal bool Takes(JsonElement? type, JsonElement? asked)
    {
        var job = JsonSerializer.SerializeToElement(new Dictionary<string, JsonElement?> { ["jobType"] = type, ["params"] = asked });
        return filters.Any(filter => WorkerRules.JobMatchesFilter(filter, job));
    }

    /// <summary>The claims it is given to; null for none.</summary>
    internal Claims? At { get { lock (gate) return at; } }

    /// <summary>The attempt in hand; null for none.</summary>
    internal Holding? InHand { get { lock (gate) return inHand; } }

    /// <summary>Gives it to <paramref name="claims"/>, and takes it from the claims that had it, which it returns.</summary>
    internal Claims? Attach(Claims claims)
    {
        lock (gate)
        {
            var before = at;
            at = claims;
            return before;
        }
    }

    /// <summary>Takes it from <paramref name="claims"/>, which have ended. A call that waits for the answer to an end fails,
    /// and the end stays the worker's to say.</summary>
    internal void Detach(Claims claims)
    {
        Holding? held;
        lock (gate)
        {
            if (at != claims) return;
            at = null;
            held = inHand;
        }
        held?.LetGo();
    }

    /// <summary>Has the claims it is given to say the end <paramref name="held"/> was given. With none, the next client it is
    /// given to says it.</summary>
    internal void Ended(Holding held)
    {
        if (At is { } claims) claims.Happened(static () => { });
        else held.LetGo();
    }

    /// <summary>Takes <paramref name="held"/> as the attempt in hand.</summary>
    internal void Hold(Holding held, TimeProvider clock)
    {
        lock (gate)
        {
            inHand = held;
            lastClaimed = Active(clock);
        }
    }

    /// <summary>Says that the end of the attempt in hand was answered: <paramref name="completed"/> when that is how it
    /// ended.</summary>
    internal void Finished(bool completed, TimeProvider clock)
    {
        lock (gate)
        {
            inHand = null;
            lastFinished = Active(clock);
            if (completed) jobsCompleted++;
        }
    }

    /// <summary>Says that its work shows it is alive, and when.</summary>
    internal DateTimeOffset Active(TimeProvider clock)
    {
        lock (gate)
        {
            activeAt = clock.GetTimestamp();
            var now = clock.GetUtcNow();
            lastActivity = now;
            return now;
        }
    }

    /// <summary>Says that a job that waits was heard of.</summary>
    internal void Queued(TimeProvider clock)
    {
        lock (gate) lastQueued = clock.GetUtcNow();
    }

    /// <summary>The attempt in hand, when it has shown no activity for longer than <paramref name="thresholdMs"/>; null
    /// otherwise. One is reported once. One whose end waits for its answer is never stalled.</summary>
    internal HeldJobStall? Stalled(int thresholdMs, TimeProvider clock)
    {
        lock (gate)
        {
            if (inHand is not { Settled: false, StallReported: false } held || lastClaimed is not { } since || lastActivity is not { } active)
                return null;
            var silentFor = clock.GetElapsedTime(activeAt).TotalMilliseconds;
            if (silentFor <= thresholdMs) return null;
            held.StallReported = true;
            return new HeldJobStall
            {
                JobId = held.Record.JobId,
                JobType = held.Record.JobType,
                HeldSince = Stamp(since),
                LastActivityAt = Stamp(active),
                SilentForMs = (long)silentFor,
                ThresholdMs = thresholdMs,
            };
        }
    }

    internal WorkerVitals Vitals()
    {
        lock (gate)
        {
            return new WorkerVitals
            {
                LastQueuedEventAt = Stamp(lastQueued),
                LastClaimAt = Stamp(lastClaimed),
                LastFinishedAt = Stamp(lastFinished),
                LastActivityAt = Stamp(lastActivity),
                ActiveJob = inHand is { Record: var record } && lastClaimed is { } since
                    ? new WorkerActiveJob { JobId = record.JobId, Type = record.JobType, Since = Stamp(since) }
                    : null,
                JobsCompleted = jobsCompleted,
            };
        }
    }

    private static string? Stamp(DateTimeOffset? at) => at is { } known ? Stamp(known) : null;

    private static string Stamp(DateTimeOffset at) =>
        at.ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss.fff'Z'", CultureInfo.InvariantCulture);
}
