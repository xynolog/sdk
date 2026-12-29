using System.Diagnostics;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog;

/// <summary>A job a worker holds, from its claim until its attempt is over: what it asks for, and what the worker says of it.
/// It is a <see cref="HeldMarkJob"/> or a <see cref="HeldYieldJob"/>, whose own are what it was asked to do and how it is
/// completed.
/// <para>Its attempt is ended once: <c>CompleteAsync</c>, <see cref="FailAsync"/> and <see cref="ReleaseAsync"/> each say how,
/// and a second is refused, as a <see cref="TransportError"/> of <see cref="TransportErrorCode.Error"/>. An end is said until
/// the queue answers it, and the call returns the answer: whether it was accepted, and the job as it is then. The worker holds
/// the job until then, and claims no other. A caller whose cancellation is cancelled waits no longer, and takes nothing back:
/// the end is said all the same. Where the client closes first the call fails with
/// <see cref="BusRequestErrorCode.Closed"/>, and the next client the worker is given to says the end.</para>
/// <para>Its code has it until it disposes of it, which lets go of it: an attempt it did not end is ended as failed, of no
/// class, and the job's budget says whether it is tried again.</para>
/// <para>A message whose call takes an <c>instrument</c>, what the worker did that part with, carries what the call was given
/// and nothing else: the job keeps none from one call for the next.</para></summary>
public partial interface IHeldJob : IDisposable
{
    /// <summary>The job as its claim handed it.</summary>
    public HeldJobRecord Record { get; }
    /// <summary>The trace the job is run in, which its messages continue: the one its reply arrived in, or, for a reply that
    /// arrived in none, one begun for the job as its reply was read, which is no claim's and no other job's.</summary>
    public ActivityContext Trace { get; }
    /// <summary>Cancelled when the work should stop: somebody asked for a stop, or the attempt is over at the queue. The work
    /// stops where it can, and the worker says <see cref="ReleaseAsync"/>. An attempt that was ended is told nothing.</summary>
    public CancellationToken Cancelled { get; }
    /// <summary>Whether the attempt was ended here: completed, failed or released.</summary>
    public bool Settled { get; }
    /// <summary>Says how far the job has got. It counts as activity.</summary>
    public Task ProgressAsync(JobProgress progress, CancellationToken cancellation = default);
    /// <summary>Says what a later attempt resumes from: the units finished, and the furthest each unit begun got, a finished
    /// unit's cursor where it ended. It counts as activity.</summary>
    public Task CheckpointAsync(JobCheckpoint checkpoint, CancellationToken cancellation = default);
    /// <summary>Writes annotations the job made to a resource, and returns once the record has answered that it holds
    /// them. The batch is the one given at the call, whatever is done with its list after. A batch of none sends nothing. It
    /// counts as activity.
    /// <para>While the record has not answered, the same batch is sent again, for up to twice
    /// <see cref="ClaimOptions.MarkCommitTimeoutMs"/> from the call: an annotation is recorded once, by its id. After an
    /// answer that cannot be read it is sent again once. The record's refusal fails the commit at once, with its reason.
    /// Any other failure is the last sending's own, and the record may hold the batch in spite of it.</para>
    /// <para>A commit still waiting when the attempt is ended, or its worker stops, fails then with
    /// <see cref="BusRequestErrorCode.Closed"/>. One whose <paramref name="cancellation"/> is cancelled ends as an
    /// <see cref="OperationCanceledException"/>. Neither is sent again.</para></summary>
    public Task CommitAsync(ResourceId resourceId, IReadOnlyList<Annotation> annotations, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default);
    /// <summary>Ends the attempt: it could not be done, for <paramref name="error"/>, and for the class of failure where that is
    /// known. The queue decides whether it is tried again, and its answer shows it. An error longer than a job's holds is cut
    /// to it.</summary>
    public Task<JobReply> FailAsync(string error, JobFailure? failure = null, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default);
    /// <summary>Ends the attempt: lets go of the job, once the work has stopped, with what it reached. The job is cancelled when
    /// a stop was asked for, and otherwise waits for somebody again, with no retry spent.</summary>
    public Task<JobReply> ReleaseAsync(JobReached? reached = null, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default);
}

/// <summary>A held job, whatever its verb.</summary>
public abstract partial class HeldJob : IHeldJob
{
    private static readonly IReadOnlyDictionary<string, UnitCursor> NoCursors =
        System.Collections.ObjectModel.ReadOnlyDictionary<string, UnitCursor>.Empty;
    private readonly Worker worker;
    private readonly Holding holding;

    private protected HeldJob(Worker worker, Holding holding)
    {
        this.worker = worker;
        this.holding = holding;
    }

    /// <summary>
    /// The attempt a claim of <paramref name="worker"/> was answered with, run in the trace its answer arrived in, or, where
    /// it arrived in none, one of its own begun here (WORKER-CONTRACT T1); and the job, for its code. No job where the params
    /// are not its type's: the attempt is ended here, and never run (R3). Parameters that are wrong are wrong at every attempt.
    /// </summary>
    internal static (Holding Held, HeldJob? Job) HandedOver(Worker worker, JobClaimReply claimed, ActivityContext arrivedIn)
    {
        var (metadata, asked) = (claimed.Job.Metadata, claimed.Job.Params);
        // What a yield job is to make its resource from stands beside the job, and is held with the rest of its params (R1).
        if (claimed.Context is { } context)
            asked = asked with
            {
                AdditionalProperties = new Dictionary<string, JsonElement>(asked.AdditionalProperties) { ["context"] = JsonSerializer.SerializeToElement(context) },
            };
        var holding = new Holding(new HeldJobRecord
        {
            JobId = metadata.Id,
            JobType = metadata.Type,
            ResourceId = asked.ResourceId,
            Params = asked,
            Attempt = claimed.Job.Attempt,
            // Both are on a job an attempt of which has checkpointed. Absent, each is none.
            CompletedUnits = metadata.CompletedUnits ?? [],
            UnitCursors = metadata.UnitCursors ?? NoCursors,
            RetryCount = metadata.RetryCount,
            MaxRetries = metadata.MaxRetries,
        }, arrivedIn != default ? arrivedIn : Http.SdkTelemetry.UnrecordedTrace(), metadata.Revision, claimed.Job.CancelRequested is not null);
        string? fault;
        HeldJob? job = metadata.Type switch
        {
            JobType.Mark => JobDescriptions.TryRead<MarkJobParams>(metadata.Type, asked, out var marking, out fault)
                ? new HeldMarkJob(worker, holding, marking) : null,
            JobType.Yield => JobDescriptions.TryRead<YieldJobParams>(metadata.Type, asked, out var yielding, out fault)
                ? new HeldYieldJob(worker, holding, yielding) : null,
        };
        if (fault is not null) holding.TryFail(fault, FailureClass.Deterministic);
        return (holding, job);
    }

    /// <inheritdoc/>
    public HeldJobRecord Record => holding.Record;
    /// <inheritdoc/>
    public ActivityContext Trace => holding.Trace;
    /// <inheritdoc/>
    public CancellationToken Cancelled => holding.Cancelled;
    /// <inheritdoc/>
    public bool Settled => holding.Settled;

    /// <inheritdoc/>
    public Task ProgressAsync(JobProgress progress, CancellationToken cancellation = default) =>
        SayAsync(BusChannels.JobReportProgress, new JobReportProgressCommand { JobId = JobId, Attempt = Attempt, Progress = progress }, cancellation);

    /// <inheritdoc/>
    public Task CheckpointAsync(JobCheckpoint checkpoint, CancellationToken cancellation = default)
    {
        ArgumentNullException.ThrowIfNull(checkpoint);
        return SayAsync(BusChannels.JobCheckpoint, new JobCheckpointCommand
        {
            JobId = JobId,
            Attempt = Attempt,
            CompletedUnits = checkpoint.CompletedUnits,
            UnitCursors = checkpoint.UnitCursors,
        }, cancellation);
    }

    /// <inheritdoc/>
    public async Task CommitAsync(ResourceId resourceId, IReadOnlyList<Annotation> annotations, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default)
    {
        ArgumentNullException.ThrowIfNull(annotations);
        cancellation.ThrowIfCancellationRequested();
        var by = By(BusOperations.MarkCommit.Request.Name);
        if (annotations.Count == 0) return;
        worker.Active(by.Clock);
        var batch = new MarkCommitCommand
        {
            JobId = JobId,
            Attempt = Attempt,
            ResourceId = resourceId,
            Annotations = [.. annotations],
            Instrument = instrument is null ? null : [.. instrument],
        };
        using var abandoned = CancellationTokenSource.CreateLinkedTokenSource(cancellation, holding.Over, by.Stopped);
        using var context = InOwnTrace();
        try { await EstablishAsync(by, batch, abandoned.Token).ConfigureAwait(Spawning.Captures); }
        catch (OperationCanceledException) when (!cancellation.IsCancellationRequested)
        {
            throw new BusRequestError(BusRequestErrorCode.Closed, (Settled ? "The attempt was ended" : "The worker stopped") + " while " +
                BusOperations.MarkCommit.Request.Name + " of job " + JobId.Value + " waited for the record");
        }
    }

    /// <summary>Sends <paramref name="batch"/> until the record answers for it, or until twice the time one sending waits
    /// is spent from the call (WORKER-CONTRACT A5). A commit that is over fails as its last sending did.</summary>
    private async Task EstablishAsync(Claims by, MarkCommitCommand batch, CancellationToken abandoned)
    {
        var called = by.Clock.GetTimestamp();
        var each = TimeSpan.FromMilliseconds(by.CommitTimeoutMs);
        var left = 2 * each;
        var timedOut = false;
        var unread = false;
        while (true)
        {
            // Each is cancelled at once, and the token linked to them a moment after.
            holding.Over.ThrowIfCancellationRequested();
            by.Stopped.ThrowIfCancellationRequested();
            var within = left < each ? left : each;
            try
            {
                await by.Wire.RequestAsync(BusOperations.MarkCommit, batch, (int)Math.Ceiling(within.TotalMilliseconds), abandoned)
                    .ConfigureAwait(Spawning.Captures);
                return;
            }
            catch (XynologError error)
            {
                var again = TimeSpan.FromMilliseconds(by.CommitAgainMs);
                if (error is BusRequestError { Code: BusRequestErrorCode.Timeout })
                {
                    if (timedOut || within < each) throw;
                    timedOut = true;
                    again = TimeSpan.Zero;
                }
                else if (!error.IsAskedAgain)
                {
                    if (unread || error is not TransportError { Code: TransportErrorCode.Error }) throw;
                    unread = true;
                }
                if (Left() <= again) throw;
                await Task.Delay(again, by.Clock, abandoned).ConfigureAwait(Spawning.Captures);
                left = Left();
                if (left <= TimeSpan.Zero) throw;
            }
        }

        TimeSpan Left() => 2 * each - by.Clock.GetElapsedTime(called);
    }

    /// <inheritdoc/>
    public Task<JobReply> FailAsync(string error, JobFailure? failure = null, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default)
    {
        ArgumentNullException.ThrowIfNull(error);
        return SettleAsync(new JobSettleCommand.FailedJobSettleCommand(new FailedJobSettleCommand
        {
            JobId = JobId,
            Attempt = Attempt,
            Error = JobEnd.ErrorOf(error),
            FailureClass = failure?.FailureClass,
            CompletedUnits = failure?.CompletedUnits,
            UnitCursors = failure?.UnitCursors,
            Instrument = instrument,
        }), cancellation);
    }

    /// <inheritdoc/>
    public Task<JobReply> ReleaseAsync(JobReached? reached = null, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        SettleAsync(new JobSettleCommand.ReleasedJobSettleCommand(new ReleasedJobSettleCommand
        {
            JobId = JobId,
            Attempt = Attempt,
            CompletedUnits = reached?.CompletedUnits,
            UnitCursors = reached?.UnitCursors,
            Instrument = instrument,
        }), cancellation);

    private protected Task<JobReply> CompleteAsync(JobResult result, IReadOnlyList<Instrument>? instrument, CancellationToken cancellation) =>
        SettleAsync(new JobSettleCommand.CompletedJobSettleCommand(new CompletedJobSettleCommand
        {
            JobId = JobId,
            Attempt = Attempt,
            Result = result,
            Instrument = instrument,
        }), cancellation);

    /// <summary>Lets go of the job. An attempt that was not ended is ended as failed, of no class: code that lets go of its job
    /// has not done it.</summary>
    public void Dispose()
    {
        if (holding.TryFail("The worker let go of the job without settling it", failureClass: null)) worker.Ended(holding);
        GC.SuppressFinalize(this);
    }

    /// <summary>Gives back a job its code was never handed.</summary>
    internal void GiveBack()
    {
        if (holding.TryRelease()) worker.Ended(holding);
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

    /// <summary>The span what the job says is said in, where the code that says it is in one of the job's trace.</summary>
    private Activity? OwnSpan => Activity.Current is { } current && current.TraceId == Trace.TraceId ? current : null;

    /// <summary>A span of the job's trace, current until it is disposed, for what the job sends; none when the code that
    /// sends it is in a span of that trace already, which is kept.</summary>
    private Activity? InOwnTrace() => OwnSpan is null ? InTrace(Trace, "job message") : null;

    /// <summary>Sends one of the job's messages that nobody answers.</summary>
    private async Task SayAsync<T>(BusChannel<T> channel, T said, CancellationToken cancellation) where T : class
    {
        var by = By(channel.Name);
        worker.Active(by.Clock);
        using var context = InOwnTrace();
        await by.Wire.EmitAsync(channel, said, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }

    /// <summary>Ends the attempt as <paramref name="said"/> has it. The worker's claims say it until it is answered, so that a
    /// caller that waits no longer takes nothing back.</summary>
    private async Task<JobReply> SettleAsync(JobSettleCommand said, CancellationToken cancellation)
    {
        var answer = new TaskCompletionSource<Ended?>(Spawning.CompletionOptions);
        if (!holding.TryEnd(new JobEnd(said, Trace, OwnSpan), answer)) throw AlreadySettled(BusOperations.JobSettle.Request.Name);
        worker.Ended(holding);
        return await Spawning.WaitAsync(answer.Task, cancellation).ConfigureAwait(Spawning.Captures) switch
        {
            Ended.Answered(var reply) => reply,
            Ended.Refused(var why) => throw why,
            null => throw new BusRequestError(BusRequestErrorCode.Closed,
                "The client closed before the end of job " + JobId.Value + " was answered: the next one its worker is given to says it"),
        };
    }

    /// <summary>The claims its messages go by: those of the client its worker is given to.</summary>
    private Claims By(string channel) => Settled
        ? throw AlreadySettled(channel)
        : worker.At ?? throw new BusRequestError(BusRequestErrorCode.Closed,
            "Job " + JobId.Value + " is held by a worker that no client has: it cannot say " + channel);

    private TransportError AlreadySettled(string channel) =>
        new(TransportErrorCode.Error, "Job " + JobId.Value + " is already settled: it cannot say " + channel);
}

/// <summary>A mark job a worker holds, which completes with the annotations it marked.</summary>
public sealed class HeldMarkJob : HeldJob
{
    internal HeldMarkJob(Worker worker, Holding holding, MarkJobParams description) : base(worker, holding) => Description = description;

    /// <summary>The job's params as the worker read them, a mark job's, without what every job's have (WORKER-CONTRACT R3):
    /// whoever holds the job reads them here.</summary>
    public MarkJobParams Description { get; }

    /// <summary>Ends the attempt: the job is done, with what a mark job reports.</summary>
    public Task<JobReply> CompleteAsync(MarkJobResult result, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        CompleteAsync(result switch
        {
            MarkJobResult.MarkJobDone(var done) => (JobResult)new JobResult.MarkJobDone(done),
            MarkJobResult.JobDeclined(var declined) => new JobResult.JobDeclined(declined),
        }, instrument, cancellation);
}

/// <summary>A yield job a worker holds, which completes with what it yielded: a resource, or the text of a file.</summary>
public sealed class HeldYieldJob : HeldJob
{
    internal HeldYieldJob(Worker worker, Holding holding, YieldJobParams description) : base(worker, holding) => Description = description;

    /// <summary>The job's params as the worker read them, a yield job's, without what every job's have (WORKER-CONTRACT R3):
    /// whoever holds the job reads them here. They are a generation's, with the context its resource is made from, or those
    /// of a job that reads a file for its text.</summary>
    public YieldJobParams Description { get; }

    /// <summary>Ends the attempt: the job is done, with what a yield job reports: how its resource was written, what became of
    /// the text it was to add, or a decline.</summary>
    public Task<JobReply> CompleteAsync(YieldJobResult result, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        CompleteAsync(result switch
        {
            YieldJobResult.YieldJobDone(var done) => (JobResult)new JobResult.YieldJobDone(done),
            YieldJobResult.AnchoredTextJobDone(var added) => new JobResult.AnchoredTextJobDone(added),
            YieldJobResult.JobDeclined(var declined) => new JobResult.JobDeclined(declined),
        }, instrument, cancellation);
}
