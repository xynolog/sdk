using System.Diagnostics;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog;

/// <summary>A job a worker has claimed: what it asks for, and the lifecycle messages that report on it and settle it. A
/// message whose call takes an <c>instrument</c>, what the worker did that part with, carries what the call was given and
/// nothing else: the job keeps none from one call for the next.</summary>
public partial interface IHeldJob
{
    /// <summary>The job as its claim handed it.</summary>
    public HeldJobRecord Record { get; }
    /// <summary>Which attempt of the job this is, counting from 1.</summary>
    public long Attempt { get; }
    /// <summary>The annotation a yield job's gathered context is focused on, if it is focused on one.</summary>
    public AnnotationId? AnnotationId { get; }
    /// <summary>The trace the job was dispatched in, which its lifecycle messages continue: the one its reply carried, or,
    /// when the reply carried none, a fresh one begun for the job as its reply was read.</summary>
    public ActivityContext Trace { get; }
    /// <summary>Signalled when the job is cancelled while held, so its work can stop.</summary>
    public CancellationToken Cancelled { get; }
    /// <summary>Whether the job has been completed, failed or cancelled, after which it accepts no further
    /// message.</summary>
    public bool Settled { get; }
    /// <summary>Announces that work on the job has begun; it must be the job's first lifecycle message.</summary>
    public Task StartAsync(IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default);
    /// <summary>Reports how far the job has got.</summary>
    public Task ProgressAsync(JobProgress progress, CancellationToken cancellation = default);
    /// <summary>Records the units finished so far, and how far each unfinished one got, so a later attempt resumes from
    /// them.</summary>
    public Task CheckpointAsync(JobCheckpoint checkpoint, CancellationToken cancellation = default);
    /// <summary>Writes annotations the job made to a resource, and returns once the record has answered that it holds
    /// them. The batch is the one given at the call, whatever is done with its list after. A batch of none sends nothing.
    /// <para>While the record has not answered, the same batch is sent again, for up to twice
    /// <see cref="ClaimOptions.MarkCommitTimeoutMs"/> from the call: an annotation is recorded once, by its id. After an
    /// answer that cannot be read it is sent again once. The record's refusal fails the commit at once, with its reason.
    /// Any other failure is the last sending's own, and the record may hold the batch in spite of it.</para>
    /// <para>A commit still waiting when the job is settled, or its worker stops, fails then with
    /// <see cref="BusRequestErrorCode.Closed"/>. One whose <paramref name="cancellation"/> is cancelled ends as an
    /// <see cref="OperationCanceledException"/>. Neither is sent again.</para></summary>
    public Task CommitAsync(ResourceId resourceId, IReadOnlyList<Annotation> annotations, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default);
    /// <summary>Settles the job as failed, saying whether it will be retried and what a retry may resume from.</summary>
    public Task FailAsync(string error, JobFailure? failure = null, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default);
    /// <summary>Settles the job as cancelled, with what was finished before it stopped.</summary>
    public Task CancelAsync(JobReached? reached = null, CancellationToken cancellation = default);
}

/// <summary>A claimed job. Its lifecycle operations are serialized and it settles once. A commit waits for the record
/// beside them, and holds none of them up.</summary>
public abstract partial class HeldJob : IHeldJob
{
    private static readonly IReadOnlyDictionary<string, UnitCursor> EmptyCursors =
        System.Collections.ObjectModel.ReadOnlyDictionary<string, UnitCursor>.Empty;
    private readonly Claims holder;
    private readonly Bus wire;
    private readonly SemaphoreSlim turn = new(1, 1);
    private readonly CancellationTokenSource cancelled = new();
    // Cancelled as the job is settled, which ends a commit that waits for the record.
    private readonly CancellationTokenSource settlement = new();
    private readonly CancellationToken settled;
    private Task? signalling;
    private bool begun;

    // What the job yields, which its start alone says: null for a mark job.
    private readonly JobYield? yields;

    private protected HeldJob(Claims holder, Bus wire, JobRunning job, AnnotationId? annotationId, JobYield? yields, ActivityContext trace)
    {
        this.holder = holder;
        this.wire = wire;
        this.yields = yields;
        Record = new HeldJobRecord
        {
            JobId = job.Metadata.Id,
            JobType = job.Metadata.Type,
            ResourceId = job.Params.ResourceId,
            Params = job.Params,
            CompletedUnits = job.Metadata.CompletedUnits ?? [],
            UnitCursors = job.Metadata.UnitCursors ?? EmptyCursors,
            RetryCount = job.Metadata.RetryCount,
            MaxRetries = job.Metadata.MaxRetries,
        };
        Cancelled = cancelled.Token;
        settled = settlement.Token;
        Trace = trace;
        AnnotationId = annotationId;
    }

    /// <inheritdoc/>
    public HeldJobRecord Record { get; }
    /// <inheritdoc/>
    public long Attempt => RetryCount + 1;
    /// <inheritdoc/>
    public AnnotationId? AnnotationId { get; }
    /// <inheritdoc/>
    public ActivityContext Trace { get; }
    /// <inheritdoc/>
    public CancellationToken Cancelled { get; }
    /// <inheritdoc/>
    public bool Settled => settled.IsCancellationRequested;

    /// <inheritdoc/>
    public Task StartAsync(IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) => WhileHeldAsync(async () =>
    {
        if (begun) throw new InvalidOperationException("Start must be the job's first lifecycle message.");
        begun = true;
        await wire.EmitAsync(BusChannels.JobStart, new JobStartCommand
        {
            JobId = JobId,
            JobType = JobType,
            ResourceId = ResourceId,
            Attempt = Attempt,
            AnnotationId = AnnotationId,
            Yields = yields,
            Instrument = instrument,
        }, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }, cancellation);

    /// <inheritdoc/>
    public Task ProgressAsync(JobProgress progress, CancellationToken cancellation = default) => WhileHeldAsync(async () =>
    {
        Working();
        await wire.EmitAsync(BusChannels.JobReportProgress, new JobReportProgressCommand
        {
            JobId = JobId,
            JobType = JobType,
            ResourceId = ResourceId,
            Attempt = Attempt,
            AnnotationId = AnnotationId,
            Percentage = progress.Percentage,
            Progress = AnnotationId is { } anchor ? progress with { AnnotationId = anchor } : progress,
        }, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }, cancellation);

    /// <inheritdoc/>
    public Task CheckpointAsync(JobCheckpoint checkpoint, CancellationToken cancellation = default) => WhileHeldAsync(async () =>
    {
        Working();
        await wire.EmitAsync(BusChannels.JobCheckpoint, new JobCheckpointCommand
        {
            JobId = JobId,
            CompletedUnits = checkpoint.CompletedUnits,
            UnitCursors = checkpoint.UnitCursors,
        }, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }, cancellation);

    /// <inheritdoc/>
    public async Task CommitAsync(ResourceId resourceId, IReadOnlyList<Annotation> annotations, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default)
    {
        cancellation.ThrowIfCancellationRequested();
        RequireHeld();
        if (annotations.Count == 0) return;
        var batch = new MarkCommitCommand
        {
            JobId = JobId,
            ResourceId = resourceId,
            Annotations = [.. annotations],
            Instrument = instrument is null ? null : [.. instrument],
        };
        using var abandoned = CancellationTokenSource.CreateLinkedTokenSource(cancellation, settled);
        using var context = InOwnTrace();
        try { await EstablishAsync(batch, abandoned.Token).ConfigureAwait(Spawning.Captures); }
        catch (OperationCanceledException) when (!cancellation.IsCancellationRequested)
        {
            throw new BusRequestError(BusRequestErrorCode.Closed,
                "Job " + JobId.Value + " was settled while " + BusOperations.MarkCommit.Request.Name + " waited for the record");
        }
    }

    /// <summary>Sends <paramref name="batch"/> until the record answers for it, or until twice the time one sending waits
    /// is spent from the call (WORKER-CONTRACT A5). A commit that is over fails as its last sending did.</summary>
    private async Task EstablishAsync(MarkCommitCommand batch, CancellationToken abandoned)
    {
        var clock = holder.Clock;
        var called = clock.GetTimestamp();
        var each = TimeSpan.FromMilliseconds(holder.CommitTimeoutMs);
        var left = 2 * each;
        var timedOut = false;
        var unread = false;
        while (true)
        {
            // A settle cancels this token at once, and the one linked to it a moment after.
            settled.ThrowIfCancellationRequested();
            var within = left < each ? left : each;
            try
            {
                await wire.RequestAsync(BusOperations.MarkCommit, batch, (int)Math.Ceiling(within.TotalMilliseconds), abandoned)
                    .ConfigureAwait(Spawning.Captures);
                return;
            }
            catch (XynologError error)
            {
                var again = TimeSpan.FromMilliseconds(holder.CommitAgainMs);
                if (error is BusRequestError { Code: BusRequestErrorCode.Timeout })
                {
                    if (timedOut || within < each) throw;
                    timedOut = true;
                    again = TimeSpan.Zero;
                }
                else if (error is not IRequestFailure failure || !ProtocolFacts.RetryFollow(failure.RequestFailureCode))
                {
                    if (unread || error is not TransportError { Code: TransportErrorCode.Error }) throw;
                    unread = true;
                }
                if (Left() <= again) throw;
                await Task.Delay(again, clock, abandoned).ConfigureAwait(Spawning.Captures);
                left = Left();
                if (left <= TimeSpan.Zero) throw;
            }
        }

        TimeSpan Left() => 2 * each - clock.GetElapsedTime(called);
    }

    /// <inheritdoc/>
    public Task FailAsync(string error, JobFailure? failure = null, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        SettleAsync(() => SayFailureAsync(error, failure, instrument, cancellation), false, cancellation);

    private Task SayFailureAsync(string error, JobFailure? failure, IReadOnlyList<Instrument>? instrument, CancellationToken cancellation) =>
        wire.EmitAsync(BusChannels.JobFail, new JobFailCommand
        {
            JobId = JobId,
            JobType = JobType,
            ResourceId = ResourceId,
            Attempt = Attempt,
            AnnotationId = AnnotationId,
            Error = error,
            FailureClass = failure?.FailureClass,
            CompletedUnits = failure?.CompletedUnits,
            UnitCursors = failure?.UnitCursors,
            WillRetry = WorkerRules.WillRetryAfter(RetryCount, MaxRetries, failure?.FailureClass),
            Instrument = instrument,
        }, cancellation: cancellation);

    /// <inheritdoc/>
    public Task CancelAsync(JobReached? reached = null, CancellationToken cancellation = default) => SettleAsync(() => wire.EmitAsync(BusChannels.JobCancel, new JobCancelCommand
    {
        JobId = JobId,
        JobType = JobType,
        ResourceId = ResourceId,
        AnnotationId = AnnotationId,
        CompletedUnits = reached?.CompletedUnits,
        UnitCursors = reached?.UnitCursors,
    }, cancellation: cancellation), false, cancellation);

    private protected Task CompleteAsync(JobCompleteCommand command, CancellationToken cancellation) =>
        SettleAsync(() => wire.EmitAsync(BusChannels.JobComplete, command, cancellation: cancellation), true, cancellation);

    internal async Task FailOnStopAsync()
    {
        await turn.WaitAsync().ConfigureAwait(Spawning.Captures);
        try
        {
            if (Settled) return;
            using var context = InTrace(Trace, "worker stop");
            await FinishAsync(() => SayFailureAsync("The worker stopped while it held the job", failure: null, instrument: null, default), false).ConfigureAwait(Spawning.Captures);
        }
        catch (XynologError) { /* The dispatcher's sweep handles a failure the worker could not deliver. */ }
        finally { turn.Release(); }
    }

    /// <summary>A span named <paramref name="name"/> in <paramref name="trace"/>, current until it is disposed, so what
    /// is sent meanwhile continues the trace; none when there is no trace.</summary>
    internal static Activity? InTrace(ActivityContext trace, string name)
    {
        if (trace == default) return null;
        var context = new Activity(name).SetParentId(trace.TraceId, trace.SpanId, trace.TraceFlags);
        context.TraceStateString = trace.TraceState;
        return context.Start();
    }

    /// <summary>A span of the job's trace, current until it is disposed, for what the job sends; none when the code that
    /// sends it is in a span of that trace already, which is kept.</summary>
    private Activity? InOwnTrace() => Activity.Current?.TraceId == Trace.TraceId ? null : InTrace(Trace, "job message");

    internal void SignalCancellation()
    {
        if (!Settled && signalling is null) signalling = Spawning.CancelAsync(cancelled);
    }

    private async Task EndSignalsAsync(Task settling)
    {
        await settling.ConfigureAwait(Spawning.Options(ConfigureAwaitOptions.SuppressThrowing));
        settlement.Dispose();
        if (signalling is not null) await signalling.ConfigureAwait(Spawning.Options(ConfigureAwaitOptions.SuppressThrowing));
        cancelled.Dispose();
    }

    private void Working()
    {
        begun = true;
        holder.Active(this);
    }

    private async Task WhileHeldAsync(Func<Task> action, CancellationToken cancellation)
    {
        await Spawning.WaitAsync(turn, cancellation).ConfigureAwait(Spawning.Captures);
        try
        {
            RequireHeld();
            using var context = InOwnTrace();
            await action().ConfigureAwait(Spawning.Captures);
        }
        finally { turn.Release(); }
    }

    private Task SettleAsync(Func<Task> action, bool completed, CancellationToken cancellation) =>
        WhileHeldAsync(() => FinishAsync(action, completed), cancellation);

    private async Task FinishAsync(Func<Task> action, bool completed)
    {
        // The outcome does not wait for the commit this ends, nor for whatever awaits that commit.
        var settling = Spawning.CancelAsync(settlement);
        var delivered = false;
        try
        {
            await action().ConfigureAwait(Spawning.Captures);
            delivered = true;
        }
        finally
        {
            holder.Release(this, completed && delivered);
            _ = EndSignalsAsync(settling);
        }
    }

    private void RequireHeld()
    {
        if (Settled) throw new InvalidOperationException("Job " + JobId.Value + " is already settled.");
    }
}

/// <summary>A claimed mark job, which completes with the annotations it marked.</summary>
public sealed class HeldMarkJob : HeldJob
{
    internal HeldMarkJob(Claims holder, Bus wire, JobRunning job, MarkJobParams description, ActivityContext trace)
        : base(holder, wire, job, null, null, trace) => Description = description;

    /// <summary>The job's params as the worker read them, a mark job's, without what the dispatcher adds
    /// (WORKER-CONTRACT R3): whoever holds the job reads them here.</summary>
    public MarkJobParams Description { get; }

    /// <summary>Settles the job as completed with its result.</summary>
    public Task CompleteAsync(MarkJobResult result, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) => CompleteAsync(
        new JobCompleteCommand.MarkJobCompleteCommand(new MarkJobCompleteCommand
        {
            JobId = JobId,
            ResourceId = ResourceId,
            Attempt = Attempt,
            Result = result,
            Instrument = instrument,
        }), cancellation);
}

/// <summary>A claimed yield job, which completes with what it yielded: a resource, or the text of a file.</summary>
public sealed class HeldYieldJob : HeldJob
{
    internal HeldYieldJob(Claims holder, Bus wire, JobRunning job, YieldJobParams description, AnnotationId? annotationId,
        ActivityContext trace)
        : base(holder, wire, job, annotationId, YieldOf(description), trace) => Description = description;

    /// <summary>The job's params as the worker read them, a yield job's, without what the dispatcher adds
    /// (WORKER-CONTRACT R3): whoever holds the job reads them here. They are a generation's, or those of a job that reads
    /// a file for its text.</summary>
    public YieldJobParams Description { get; }

    private static JobYield YieldOf(YieldJobParams description) => description switch
    {
        YieldJobParams.GenerationJobParams => JobYield.Resource,
        YieldJobParams.AnchoredTextJobParams => JobYield.AnchoredText,
    };

    /// <summary>Settles the job as completed with its result.</summary>
    public Task CompleteAsync(YieldJobResult result, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) => CompleteAsync(
        new JobCompleteCommand.YieldJobCompleteCommand(new YieldJobCompleteCommand
        {
            JobId = JobId,
            ResourceId = ResourceId,
            Attempt = Attempt,
            AnnotationId = AnnotationId,
            Result = result,
            Instrument = instrument,
        }), cancellation);
}
