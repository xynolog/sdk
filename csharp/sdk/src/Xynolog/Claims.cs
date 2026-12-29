using System.Diagnostics;
using System.Text.Json;
using System.Threading.Channels;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog;

/// <summary>
/// A worker's claims, from <c>Job.Claim</c>: each job the worker comes to hold, one at a time, and each claim that was
/// refused. What a worker promises the queue, and everyone who follows a job, is protocol/contract/WORKER-CONTRACT.md.
/// <para>Claiming begins as the claims are first read. The client then says which workers it was given, and each asks the queue
/// for a job at every moment it becomes idle, and never otherwise: once the list is answered, once the end of its attempt is
/// answered, and when an announcement wakes it. Queue state is the truth, and no message carries correctness.</para>
/// <para>It ends when <see cref="StopAsync"/> is called, when the worker is given to another client, when the client closes, or
/// when the transport's stream ends.</para>
/// <para>The claiming goes on beside whoever holds the job, who is busy with the work and reads nothing: so a stop reaches the
/// held job, a stall is looked for, and every announcement is read.</para>
/// </summary>
public sealed class Claims
{
    private readonly object gate = new();
    private readonly HttpTransport transport;
    private readonly JsonElement command;
    private readonly int stallMs;
    private readonly int stallCheckMs;
    private readonly Channel<HeldJob> handed = Channel.CreateUnbounded<HeldJob>();
    private readonly Broadcast<ClaimRefusal> refusals = new(keptForFirst: XynologError.KeptForFirstReader);
    private readonly Broadcast<HeldJobStall> stalls = new(keptForFirst: XynologError.KeptForFirstReader);
    private readonly TaskCompletionSource over = new(Spawning.CompletionOptions);
    private readonly CancellationTokenSource stopped = new();
    // Cancelled once the claiming is over, and with it what the claims asked for.
    private readonly CancellationTokenSource life = new();
    // Cancelled once the worker is told to stop: an end is said once more then, and no longer.
    private readonly CancellationTokenSource stopping = new();
    private bool begun;

    // What happens to the claims, handled in order and one at a time by RunAsync. All that follows here is its own.
    private readonly Channel<Action> happenings = Channel.CreateUnbounded<Action>();
    // Whether the client's list was ever answered, and whether it is still: a drop takes it back.
    private bool known;
    private bool listed;
    private bool takesNoMore;
    // Whether an idle moment has asked for a claim. While one is in flight it earns one more.
    private bool wants;
    private CancellationTokenSource? claiming;
    private CancellationTokenSource? claimAgain;
    // Whether the client says its list again because the queue did not know the worker, and whether the claim in flight is the
    // first after that.
    private bool unknown;
    private bool firstSince;
    // Each job handed over by a reply that was delivered during the claim in flight, with what was announced of it since. The
    // reply is read from the stream beside what follows it there, so an announcement of the job may come before the answer.
    private Dictionary<string, List<Carried>> arrived = [];
    // Whether the end of the attempt in hand is being said, and whether it went unanswered, and is said here no more.
    private bool saying;
    private bool unanswered;
    // Whether the job held may have changed unheard since it was last asked for. What an earlier client missed is not known.
    private bool missed = true;
    private CancellationTokenSource? inquiry;
    private CancellationTokenSource? askAgain;
    // What the worker waits for once it takes no more, and how many attempts nobody here has are being given back.
    private LastList? lastList;
    private int givingBack;
    // The job nobody had read when the worker was told to stop.
    private HeldJob? unread;
    private bool finished;
    private bool displaced;

    /// <summary>The last list of a worker that stops: the attempt that was in hand as it was asked for, which may have been
    /// ended since, and the wait for its answer.</summary>
    private sealed record LastList(Holding? InHand, CancellationTokenSource Unanswered);

    internal Claims(HttpTransport transport, Bus wire, Roster roster, Worker worker, ClaimOptions options)
    {
        this.transport = transport;
        Wire = wire;
        Roster = roster;
        Worker = worker;
        ClaimTimeoutMs = checked((int)(options.JobClaimTimeoutMs ?? Timings.JobClaimTimeoutMs));
        stallMs = checked((int)(options.HeldJobStallMs ?? Timings.HeldJobStallMs));
        stallCheckMs = checked((int)(options.HeldJobStallCheckMs ?? Timings.HeldJobStallCheckMs));
        CommitTimeoutMs = checked((int)(options.MarkCommitTimeoutMs ?? Timings.MarkCommitTimeoutMs));
        CommitAgainMs = checked((int)(options.MarkCommitAgainMs ?? Timings.MarkCommitAgainMs));
        command = JsonSerializer.SerializeToElement(new JobClaimCommand { Worker = worker.Id });
        Stopped = stopped.Token;
    }

    internal Worker Worker { get; }
    internal Roster Roster { get; }
    internal Bus Wire { get; }
    internal TimeProvider Clock => transport.Clock;

    /// <summary>How long a claim, an end or a list waits for its answer.</summary>
    internal int ClaimTimeoutMs { get; }

    /// <summary>How long one sending of a held job's commit waits for the record's answer. The commit has twice this, from
    /// its call.</summary>
    internal int CommitTimeoutMs { get; }

    /// <summary>How long after a sending failed the commit is sent again, where it did not fail by waiting.</summary>
    internal int CommitAgainMs { get; }

    /// <summary>Cancelled once the worker stopped or its client closed, and not where it was given to another.</summary>
    internal CancellationToken Stopped { get; }

    /// <summary>Waits for the next job this worker comes to hold, beginning its claiming on the first call; null once the claims
    /// have ended. The next is claimed once the end of the one held is answered: whoever is given a job ends it, or disposes of
    /// it, before the next can come. A transport whose stream does not name <see cref="WorkerRules.JobClaimChannels"/> cannot
    /// carry a worker's claims, which are refused with <see cref="BusRequestErrorCode.Unsubscribed"/>.</summary>
    public async Task<IHeldJob?> NextAsync(CancellationToken cancellation = default)
    {
        cancellation.ThrowIfCancellationRequested();
        Begin();
        while (await handed.Reader.WaitToReadAsync(cancellation).ConfigureAwait(Spawning.Captures))
            // One its worker gave back meanwhile is nobody's.
            if (handed.Reader.TryRead(out var job) && !job.Settled) return job;
        return null;
    }

    /// <summary>Each claim, and each list of its client's workers, that was refused, from now on. A refusal ends nothing: the
    /// worker waits for its next idle moment, and what the refusal means is its host's to judge. Of those refused before anyone
    /// reads them, the latest errorsKeptForFirstReaderCount (protocol/specs/src/client/timing.json) are kept for the first
    /// reader, in the order refused.</summary>
    public IAsyncEnumerable<ClaimRefusal> Refused(CancellationToken cancellation = default) => refusals.Observe(cancellation);

    /// <summary>Each held job that has shown no activity for longer than <see cref="ClaimOptions.HeldJobStallMs"/>, from now on,
    /// once per job; what its host does then is the host's. Of those found before anyone reads them, the latest
    /// errorsKeptForFirstReaderCount (protocol/specs/src/client/timing.json) are kept for the first reader, in the order
    /// found.</summary>
    public IAsyncEnumerable<HeldJobStall> Stalled(CancellationToken cancellation = default) => stalls.Observe(cancellation);

    /// <summary>What this worker can say of itself, each stamp null until it has happened (WORKER-CONTRACT V1).
    /// <see cref="WorkerVitals.LastQueuedEventAt"/> is when a job that waits was last heard of, whether the worker takes it or
    /// not: with an empty queue it stands still by design. <see cref="WorkerVitals.LastActivityAt"/> (a claim, a progress report,
    /// a checkpoint, a commit, an end) shows that the work is alive, and is what a stall is found by.</summary>
    public WorkerVitals Vitals() => Worker.Vitals();

    /// <summary>Takes no more jobs, and lets go of the one in hand. The client says so to the queue, and gives back what the
    /// answer shows the worker to hold. An end that is being said is waited for instead. A commit that waits for the record is
    /// not: it fails with <see cref="BusRequestErrorCode.Closed"/>. It ends once each has been answered, or has waited as long as
    /// a claim does. Stopping twice is stopping once.</summary>
    public Task StopAsync()
    {
        lock (gate)
        {
            // Claiming that never began never will.
            if (!begun) Finish();
            begun = true;
        }
        Happened(TakeNoMore);
        return over.Task;
    }

    /// <summary>What a worker's host is told of a request that failed. A failure that no peer stated, that of a reply that cannot
    /// be read among them, has no code.</summary>
    internal static ClaimRefusal RefusalOf(XynologError failed) =>
        new() { Code = (failed as BusRequestError)?.Code, Message = failed.Message };

    private void Begin()
    {
        lock (gate)
        {
            if (begun) return;
            begun = true;
            var missing = WorkerRules.JobClaimChannels.Where(channel => !transport.IsSubscribed(channel)).ToArray();
            if (missing.Length != 0)
            {
                // A worker on such a stream would never be answered, woken or told of a stop, with nothing to show for it.
                Finish(new BusRequestError(BusRequestErrorCode.Unsubscribed, "This transport's stream does not name " + string.Join(", ", missing) +
                    ": a worker on it would never be answered, woken or told of a stop. Give the transport JobClaimChannels."));
                return;
            }
            if (Worker.Attach(this) is { } before) before.Happened(before.Displace);
            // Listened to from before anything is asked, and in one order.
            _ = HearAsync(transport.ReceivedFrames([BusOperations.JobClaim.Result.Name, BusChannels.JobAnnounce.Name], null, life.Token));
            _ = Spawning.Run(RunAsync);
            _ = WatchStallsAsync();
            Roster.Join(this);
        }
    }

    /// <summary>Has <paramref name="what"/> handled, after all that happened before it, and then begins what the claims' state
    /// asks for. After their end it is nothing.</summary>
    internal void Happened(Action what) => happenings.Writer.TryWrite(what);

    private async Task RunAsync()
    {
        // A claim is made in no trace, whatever its caller's code is in.
        Activity.Current = null;
        Exception? fault = null;
        try
        {
            await foreach (var what in Spawning.ReadAll(happenings.Reader, CancellationToken.None).ConfigureAwait(Spawning.Captures))
            {
                what();
                Turn();
                if (finished) break;
            }
        }
        catch (Exception raised) { fault = raised; }
        Finish(fault);
    }

    /// <summary>Begins what the state asks for: the end of the attempt in hand said, the job's status asked for, or a claim made.
    /// The claims have ended once the worker takes no more and has nothing left to say here.</summary>
    private void Turn()
    {
        if (finished) return;
        if (Worker.InHand is not { } held)
        {
            if (!takesNoMore && listed && wants && claiming is null) Claim();
        }
        else if (held.End is { } end)
        {
            Cancel(ref askAgain);
            Cancel(ref inquiry);
            if (known && !unanswered && !saying)
            {
                saying = true;
                _ = Spawning.Run(() => SayAsync(held, end));
            }
        }
        else if (listed && missed && inquiry is null)
        {
            Cancel(ref askAgain);
            missed = false;
            var asked = inquiry = new();
            _ = Spawning.Run(() => InquireAsync(held, asked));
        }
        // An attempt that could not be ended as its worker stopped is the worker's still.
        if (takesNoMore && lastList is null && givingBack == 0) finished = Worker.InHand is null || !saying;
    }

    // What its client tells it.

    /// <summary>The stream dropped: the list is to be said again before the worker claims.</summary>
    internal void Dropped() => (listed, missed) = (false, true);

    /// <summary>The client's list was answered.</summary>
    internal void Listed() => known = listed = wants = true;

    /// <summary>The client's list was not taken.</summary>
    internal void NotListed(ClaimRefusal refusal)
    {
        if (!takesNoMore) refusals.Publish(refusal);
    }

    /// <summary>The client closed, or its stream ended.</summary>
    internal void Closed() => finished = true;

    /// <summary>The worker was given to another client.</summary>
    private void Displace() => finished = displaced = true;

    // A claim.

    /// <summary>Asks once. A claim names its worker, never a job. A reply that does not read as a claimed job is refused and
    /// never run (WORKER-CONTRACT C9).</summary>
    private void Claim()
    {
        Cancel(ref claimAgain);
        (wants, firstSince, unknown) = (false, unknown, false);
        arrived = [];
        var asked = claiming = new();
        _ = Spawning.Run(() => ClaimAsync(asked));
    }

    private async Task ClaimAsync(CancellationTokenSource asked)
    {
        Action answered;
        try
        {
            var reply = await transport.RequestFrameAsync(BusOperations.JobClaim.Request.Name, command, ClaimTimeoutMs, asked.Token)
                .ConfigureAwait(Spawning.Captures);
            var claimed = Bus.Decoded<JobClaimedResult>(reply.Frame.Channel, reply.Frame.Payload).Response;
            answered = () => Claimed(claimed, reply.Trace);
        }
        catch (OperationCanceledException) when (asked.IsCancellationRequested) { return; }
        catch (XynologError failed) { answered = () => NotClaimed(failed); }
        Happened(() =>
        {
            if (claiming != asked) return;
            claiming = null;
            answered();
        });
    }

    private void Claimed(JobClaimReply claimed, ActivityContext arrivedIn)
    {
        var (held, job) = HeldJob.HandedOver(Worker, claimed, arrivedIn);
        // What was said of the job while the stream was down is not known.
        missed = !listed;
        Worker.Hold(held, Clock);
        if (arrived.TryGetValue(held.Record.JobId.Value, out var since))
            foreach (var said in since) Follow(held, said);
        arrived = [];
        if (job is not null) handed.Writer.TryWrite(job);
    }

    private void NotClaimed(XynologError failed)
    {
        switch (failed)
        {
            case BusRequestError { Code: BusRequestErrorCode.NonePending }:
                return;
            case BusRequestError { Code: BusRequestErrorCode.NotRegistered } when !firstSince:
                unknown = true;
                listed = false;
                Roster.Ask();
                return;
            case { IsAskedAgain: true }:
                claimAgain = AfterAskAgain(() => wants = true);
                break;
        }
        refusals.Publish(RefusalOf(failed));
    }

    // The attempt in hand.

    private async Task SayAsync(Holding held, JobEnd end)
    {
        var came = await end.SayAsync(transport, ClaimTimeoutMs, AskAgainMs, stopping.Token, life.Token).ConfigureAwait(Spawning.Captures);
        Happened(() =>
        {
            saying = false;
            if (came is null)
            {
                unanswered = true;
                return;
            }
            Worker.Finished(end.Completes && came is Ended.Answered({ Accepted: true }), Clock);
            held.Answered(came);
            wants = true;
        });
    }

    /// <summary>Asks how the job held stands, in its trace, as every message of the job is (WORKER-CONTRACT T1).</summary>
    private async Task InquireAsync(Holding held, CancellationTokenSource asked)
    {
        Action answered;
        try
        {
            using var context = HeldJob.InTrace(held.Trace, "job message");
            var stands = (await Wire.RequestAsync(BusOperations.JobStatusRequested, new JobStatusRequest { JobId = held.Record.JobId }, cancellation: asked.Token)
                .ConfigureAwait(Spawning.Captures)).Response;
            answered = () => held.Stands(stands);
        }
        catch (OperationCanceledException) when (asked.IsCancellationRequested) { return; }
        catch (BusRequestError failed) when (failed.Code == BusRequestErrorCode.NotFound) { answered = held.Signal; }
        catch (XynologError failed)
        {
            answered = () =>
            {
                if (failed.IsAskedAgain) askAgain = AfterAskAgain(() => missed = true);
            };
        }
        Happened(() =>
        {
            if (inquiry != asked) return;
            inquiry = null;
            answered();
        });
    }

    private async Task WatchStallsAsync()
    {
        using var interval = new PeriodicTimer(TimeSpan.FromMilliseconds(stallCheckMs), Clock);
        try
        {
            while (await interval.WaitForNextTickAsync(life.Token).ConfigureAwait(Spawning.Captures))
                if (Worker.Stalled(stallMs, Clock) is { } stall) stalls.Publish(stall);
        }
        catch (OperationCanceledException) when (life.IsCancellationRequested) { }
    }

    // What is announced.

    /// <summary>Reads the replies that hand jobs over, and the announcements, as the transport delivers them. The claims end with
    /// the transport: nothing more can be claimed.</summary>
    private async Task HearAsync(IAsyncEnumerable<Carried> frames)
    {
        try
        {
            await foreach (var carried in frames.ConfigureAwait(Spawning.Captures))
                Happened(carried.Channel == BusChannels.JobAnnounce.Name ? () => Announced(carried) : () => Arrives(carried));
        }
        catch (OperationCanceledException) when (life.IsCancellationRequested) { return; }
        Happened(Closed);
    }

    /// <summary>A reply that hands a job over. Every worker's reach a stream that names their channel, and a job is claimed by
    /// one. One that names no job is refused where the claim's answer is read.</summary>
    private void Arrives(Carried carried)
    {
        if (claiming is not null && Text(At(PayloadOf(carried), "response", "job", "metadata", "id")) is { } job) arrived[job] = [];
    }

    /// <summary>An announcement. It wakes an idle worker when it is of a job that waits and that the worker takes, or of one it
    /// is said to hold and does not. It is compared as the stream delivered it, and not as this SDK types it: a job this SDK
    /// cannot type still wakes a worker that takes it. One that was refused may have been of any job.</summary>
    private void Announced(Carried said)
    {
        var refused = said is RefusedBusFrame;
        var payload = PayloadOf(said);
        var of = Text(At(payload, "jobId"));
        var status = Text(At(payload, "job", "status"));
        var waits = status == WireEnumConverter<JobPendingStatus>.Wire(JobPendingStatus.Pending);
        if (waits || refused) Worker.Queued(Clock);
        if (Worker.InHand is { } held)
        {
            if (refused || of == held.Record.JobId.Value) Follow(held, said);
            return;
        }
        foreach (var (job, since) in arrived)
            if (refused || of == job) since.Add(said);
        if (refused || (waits && Worker.Takes(At(payload, "job", "metadata", "type"), At(payload, "job", "params"))) ||
            // The answer to its claim was lost.
            (status == WireEnumConverter<JobRunningStatus>.Wire(JobRunningStatus.Running) && Text(At(payload, "job", "worker")) == Worker.Id.Value))
            wants = true;
    }

    /// <summary>What an announcement says of the job held, or one that was refused, which may have been of it.</summary>
    private void Follow(Holding held, Carried said)
    {
        if (held.Settled) return;
        switch (Bus.Heard(BusChannels.JobAnnounce, said))
        {
            case Heard<JobAnnouncement>.Refused:
                missed = true;
                break;
            case Heard<JobAnnouncement>.Delivered { Frame.Payload.Job: { } job }:
                held.Stands(job);
                break;
            case Heard<JobAnnouncement>.Delivered:
                held.Signal();
                break;
        }
    }

    private static JsonElement? PayloadOf(Carried carried) => carried is ReceivedBusFrame { Frame.Payload: var payload } ? payload : null;

    /// <summary>What <paramref name="value"/> has at the path <paramref name="members"/>; null for nothing.</summary>
    private static JsonElement? At(JsonElement? value, params ReadOnlySpan<string> members)
    {
        foreach (var member in members)
            value = value is { ValueKind: JsonValueKind.Object } within && within.TryGetProperty(member, out var found) ? found : null;
        return value;
    }

    private static string? Text(JsonElement? value) => value is { ValueKind: JsonValueKind.String } text ? text.GetString() : null;

    // Its end.

    /// <summary>The worker is told to stop. Its client says so, and what the answer shows the worker to hold is let go
    /// of.</summary>
    private void TakeNoMore()
    {
        if (takesNoMore) return;
        takesNoMore = true;
        // What the claim in flight is given, the list's answer shows.
        Cancel(ref claimAgain);
        Cancel(ref claiming);
        _ = Spawning.CancelAsync(stopping);
        if (handed.Reader.TryRead(out var job)) unread = job;
        lastList = new(Worker.InHand, After(ClaimTimeoutMs, () => LastListed(null)));
        Roster.Stop(this);
    }

    /// <summary>What the account's workers hold, once this one takes no more: what the client's last list was answered with, or
    /// null where it was not.</summary>
    internal void LastListed(IReadOnlyList<JobHeld>? shown)
    {
        if (lastList is not { } last) return;
        _ = Spawning.CancelAsync(last.Unanswered);
        lastList = null;
        if (shown is null) unanswered = true;
        else known = true;
        foreach (var job in shown ?? [])
        {
            if (job.Worker != Worker.Id) continue;
            if (last.InHand is { } held && held.Is(job)) held.TryRelease();
            else
            {
                givingBack++;
                _ = Spawning.Run(() => GiveBackAsync(job));
            }
        }
        // Not given back, it is the worker's still, and its end is owed.
        unread?.GiveBack();
    }

    /// <summary>Gives back an attempt nobody here has the job of. It is said once.</summary>
    private async Task GiveBackAsync(JobHeld job)
    {
        var end = new JobEnd(new JobSettleCommand.ReleasedJobSettleCommand(new ReleasedJobSettleCommand { JobId = job.JobId, Attempt = job.Attempt }),
            SdkTelemetry.UnrecordedTrace());
        await end.SayAsync(transport, ClaimTimeoutMs, AskAgainMs, stopping.Token, life.Token).ConfigureAwait(Spawning.Captures);
        Happened(() => givingBack--);
    }

    /// <summary>Ends the claims: the worker stopped or was given to another client, or its client closed. Whoever waits for a job
    /// is told of <paramref name="fault"/>, which kept them from claiming.</summary>
    private void Finish(Exception? fault = null)
    {
        happenings.Writer.TryComplete();
        Cancel(ref claiming);
        Cancel(ref claimAgain);
        Cancel(ref inquiry);
        Cancel(ref askAgain);
        if (lastList is { } last) _ = Spawning.CancelAsync(last.Unanswered);
        if (!displaced)
        {
            _ = Spawning.CancelAsync(stopped);
            Worker.Detach(this);
        }
        _ = Spawning.CancelAsync(life);
        Roster.Leave(this, displaced);
        // Nobody has a job that was not read. It is given back, by the next client the worker is given to where this one says
        // nothing more.
        unread?.GiveBack();
        if (handed.Reader.TryRead(out var job)) job.GiveBack();
        stalls.Close();
        refusals.Close();
        handed.Writer.TryComplete(fault);
        over.TrySetResult();
    }

    // What is waited for.

    private int AskAgainMs => Roster.AskAgainMs;

    private CancellationTokenSource AfterAskAgain(Action what) => After(AskAgainMs, what);

    /// <summary>Has <paramref name="what"/> happen after <paramref name="ms"/>, unless what is returned is cancelled
    /// first.</summary>
    private CancellationTokenSource After(int ms, Action what)
    {
        var due = new CancellationTokenSource();
        _ = WaitAsync();
        return due;

        async Task WaitAsync()
        {
            await Task.Delay(TimeSpan.FromMilliseconds(ms), Clock, due.Token).ConfigureAwait(Spawning.Options(ConfigureAwaitOptions.SuppressThrowing));
            Happened(() =>
            {
                if (!due.IsCancellationRequested) what();
            });
        }
    }

    private static void Cancel(ref CancellationTokenSource? asked)
    {
        if (asked is { } under) _ = Spawning.CancelAsync(under);
        asked = null;
    }
}
