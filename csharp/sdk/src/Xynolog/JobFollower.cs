using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Namespaces;
using Xynolog.Protocol;
using Xynolog.State;
using Xynolog.Types;

namespace Xynolog;

/// <summary>Follows one job from its creation to its end (protocol/contract/JOBS.md § Following a job). It is told how
/// the job goes, and asks for its status only when it may have missed something, never because time has
/// passed.</summary>
internal sealed class JobFollower(HttpTransport transport, Bus wire, EventBus bus, JobNamespace jobs, ClientTiming timing)
{
    /// <summary>The channels a job is spoken of on: by its worker, and by the dispatcher, where it concludes the job
    /// itself and after each change, which gives the job as the queue has it.</summary>
    private static readonly string[] LifecycleChannels =
        [BusChannels.JobReportProgress.Name, BusChannels.JobFail.Name, BusChannels.JobComplete.Name, BusChannels.JobConclude.Name, BusChannels.JobAnnounce.Name];

    internal Delegation<T> Follow<T>(JobCreateCommand command, Func<JobCompleteCommand, T> complete, int? stallMs = null) =>
        new((report, cancellation) => FollowAsync(command, complete, stallMs, report, cancellation));

    private async Task<T> FollowAsync<T>(JobCreateCommand command, Func<JobCompleteCommand, T> complete, int? stallMs,
        Action<JobEvent<T>>? report, CancellationToken cancellation)
    {
        using var lifetime = CancellationTokenSource.CreateLinkedTokenSource(cancellation, transport.Closed);
        var stop = lifetime.Token;
        using var events = bus.Listen(LifecycleChannels);
        var start = transport.Clock.GetTimestamp();
        double Now() => transport.Clock.GetElapsedTime(start).TotalMilliseconds;

        var states = transport.States(stop).GetAsyncEnumerator(stop);
        Task<bool>? nextState = null;
        Task<Job>? asking = null;
        try
        {
            stop.ThrowIfCancellationRequested();
            // Listened to from before the job is asked for. Each state is kept until it is read here, so a drop that is
            // over at once is noticed, and one that comes before the job has its id.
            nextState = Spawning.AsTask(states.MoveNextAsync());
            var created = (await wire.RequestAsync(BusOperations.JobCreate, command, cancellation: stop).ConfigureAwait(Spawning.Captures)).Response;
            report?.Invoke(new JobEvent<T>.Created { Data = created });
            var job = created.JobId;
            var hasOpened = false;
            // The revision of the latest copy of the job taken, announced or asked for.
            var revision = -1L;
            // Whether something has come up to ask the job's status for since the last ask was made.
            var toAsk = false;
            double? askAt = null;
            double? stallAt = null;
            Task<bool>? ready = null;

            while (true)
            {
                stop.ThrowIfCancellationRequested();

                while (nextState is { IsCompleted: true })
                {
                    if (!await nextState.ConfigureAwait(Spawning.Captures))
                    {
                        nextState = null;
                        break;
                    }
                    if (states.Current == ConnectionState.Open)
                    {
                        // The first opening follows no drop, and job:create waits for it, so nothing was said of the job before it.
                        toAsk |= hasOpened;
                        hasOpened = true;
                    }
                    nextState = Spawning.AsTask(states.MoveNextAsync());
                }

                // One subscription queues all lifecycle channels in arrival order, including
                // frames that arrived before the create reply named the job.
                Lifecycle? said = null;
                if (events.Reader.TryRead(out var carried))
                {
                    var heard = Read(carried);
                    if (heard is Heard<Lifecycle>.Refused(var refusal))
                    {
                        // A refused frame names no job, and is no word of the job, but what was refused may have been.
                        report?.Invoke(new JobEvent<T>.Refused { Data = new JobEventRefusedData { Channel = refusal.Channel, Member = refusal.Member, Reason = refusal.Reason } });
                        toAsk = true;
                        continue;
                    }
                    if (heard is Heard<Lifecycle>.Delivered { Frame.Payload: var delivered }) said = delivered;
                }
                else if (asking is { IsCompleted: true })
                {
                    try
                    {
                        // A status says what an announcement of the job would.
                        said = new Lifecycle.Announced(new JobAnnouncement { JobId = job, Job = await asking.ConfigureAwait(Spawning.Captures) });
                    }
                    catch (Exception error) when (error is IRequestFailure failure && ProtocolFacts.RetryFollow(failure.RequestFailureCode))
                    {
                        askAt = Now() + timing.JobAskAgainMs;
                    }
                    asking = null;
                }

                if (said is not null)
                {
                    if (said.Id != job) continue;
                    switch (said)
                    {
                        case Lifecycle.Progress(var progress):
                            if (progress.Progress is { } detail) report?.Invoke(new JobEvent<T>.Progress { Data = detail });
                            // Channels have no order between them, so a report may be of an attempt that is over: it starts no deadline that is stopped.
                            if (stallAt is not null) stallAt = Now() + stallMs;
                            break;
                        case Lifecycle.Failed(var failure):
                            if (failure.WillRetry != true) throw Failed(job, failure.Error, failure.FailureClass);
                            report?.Invoke(new JobEvent<T>.Failed { Data = failure });
                            stallAt = null;
                            break;
                        case Lifecycle.Cancelled:
                            throw Cancelled(job);
                        case Lifecycle.Complete(var value):
                            return complete(value);
                        case Lifecycle.Announced({ Job: null }):
                            // The queue let go of the job, which its status says too, as the end.
                            toAsk = true;
                            break;
                        case Lifecycle.Announced({ Job: { } copy }) when MetadataOf(copy).Revision > revision:
                            revision = MetadataOf(copy).Revision;
                            switch (copy)
                            {
                                case Job.JobPending:
                                    stallAt = null;
                                    break;
                                case Job.JobRunning:
                                    stallAt = Now() + stallMs;
                                    break;
                                case Job.JobComplete(var completed):
                                    return complete(JobCompletion.Of(completed));
                                case Job.JobFailed(var failed):
                                    throw Failed(job, failed.Error, failed.FailureClass);
                                case Job.JobCancelled:
                                    throw Cancelled(job);
                            }
                            break;
                    }
                    continue;
                }

                if (stallAt <= Now())
                {
                    _ = CancelStalledAsync(job);
                    throw Stalled(job);
                }

                if (askAt <= Now()) toAsk = true;
                if (toAsk && asking is null)
                {
                    toAsk = false;
                    askAt = null;
                    asking = AskAsync(job, stop);
                }

                if (ready is { IsCompleted: true })
                {
                    if (!await ready.ConfigureAwait(Spawning.Captures)) throw Closed();
                    ready = null;
                }
                ready ??= Spawning.AsTask(events.Reader.WaitToReadAsync(stop));
                if (ready.IsCompletedSuccessfully)
                {
                    if (!await ready.ConfigureAwait(Spawning.Captures)) throw Closed();
                    ready = null;
                    continue;
                }

                using var timer = CancellationTokenSource.CreateLinkedTokenSource(stop);
                var waits = new List<Task>(4) { ready };
                if (nextState is not null) waits.Add(nextState);
                if (asking is not null) waits.Add(asking);
                var next = Math.Min(stallAt ?? double.PositiveInfinity, askAt ?? double.PositiveInfinity);
                if (double.IsFinite(next))
                {
                    var delay = TimeSpan.FromMilliseconds(Math.Ceiling(Math.Max(0, next - Now())));
                    waits.Add(Task.Delay(delay, transport.Clock, timer.Token));
                }
                await Spawning.WhenAny(waits).ConfigureAwait(Spawning.Captures);
                timer.Cancel();
            }
        }
        catch (OperationCanceledException) when (!cancellation.IsCancellationRequested && transport.Closed.IsCancellationRequested)
        {
            throw Closed();
        }
        finally
        {
            lifetime.Cancel();
            if (asking is not null) await UnitWork.ObserveAsync(asking).ConfigureAwait(Spawning.Captures);
            // An enumerator is disposed of once no step of it is under way.
            if (nextState is not null) await UnitWork.ObserveAsync(nextState).ConfigureAwait(Spawning.Captures);
            await states.DisposeAsync().ConfigureAwait(Spawning.Captures);
        }
    }

    private async Task<Job> AskAsync(JobId job, CancellationToken cancellation)
    {
        var answered = await jobs.StatusAsync(job, cancellation).ConfigureAwait(Spawning.Captures);
        return MetadataOf(answered).Id == job
            ? answered
            : throw new TransportError(TransportErrorCode.Error, "The status is not the followed job's.");
    }

    private async Task CancelStalledAsync(JobId job)
    {
        try { await jobs.CancelAsync(job, transport.Closed).ConfigureAwait(Spawning.Captures); }
        catch (Exception error) when (error is BusRequestError or TransportError or OperationCanceledException)
        {
            // The local stall is terminal even when the cancellation request cannot be delivered.
        }
    }

    /// <summary>What a frame of a job's lifecycle says of its job, read as its channel types it; or, in its place, the
    /// refusal of a frame refused.</summary>
    private static Heard<Lifecycle> Read(Carried carried)
    {
        if (carried.Channel == BusChannels.JobReportProgress.Name) return Said(Bus.Heard(BusChannels.JobReportProgress, carried), progress => new Lifecycle.Progress(progress));
        if (carried.Channel == BusChannels.JobFail.Name) return Said(Bus.Heard(BusChannels.JobFail, carried), failure => new Lifecycle.Failed(failure));
        if (carried.Channel == BusChannels.JobComplete.Name) return Said(Bus.Heard(BusChannels.JobComplete, carried), completion => new Lifecycle.Complete(completion));
        if (carried.Channel == BusChannels.JobAnnounce.Name) return Said(Bus.Heard(BusChannels.JobAnnounce, carried), announced => new Lifecycle.Announced(announced));
        return Bus.Heard(BusChannels.JobConclude, carried) switch
        {
            Heard<JobConclusion>.Delivered { Frame: var delivered } => delivered.Payload switch
            {
                JobConclusion.CancelledJobConclusion(var cancelled) => Told(delivered, new Lifecycle.Cancelled(cancelled)),
                // A failed conclusion is a job:fail that states more, which reading it as one leaves behind.
                JobConclusion.FailedJobConclusion => Said(Bus.Read<JobFailCommand>(carried), failure => new Lifecycle.Failed(failure)),
            },
            Heard<JobConclusion>.Refused refused => new Heard<Lifecycle>.Refused(refused.Refusal),
        };
    }

    private static Heard<Lifecycle> Said<TPayload>(Heard<TPayload> heard, Func<TPayload, Lifecycle> said) where TPayload : class =>
        heard switch
        {
            Heard<TPayload>.Delivered { Frame: var delivered } => Told(delivered, said(delivered.Payload)),
            Heard<TPayload>.Refused refused => new Heard<Lifecycle>.Refused(refused.Refusal),
        };

    /// <summary><paramref name="delivered"/>, its payload read as what it says of its job.</summary>
    private static Heard<Lifecycle> Told<TPayload>(Types.Delivered<TPayload> delivered, Lifecycle said) =>
        new Heard<Lifecycle>.Delivered(new Types.Delivered<Lifecycle>
        {
            Payload = said,
            CorrelationId = delivered.CorrelationId,
            Scope = delivered.Scope,
            UserId = delivered.UserId,
            Trace = delivered.Trace,
        });

    internal static JobMetadata MetadataOf(Job job) => job switch
    {
        Job.JobPending(var pending) => pending.Metadata,
        Job.JobRunning(var running) => running.Metadata,
        Job.JobComplete(var complete) => complete.Metadata,
        Job.JobFailed(var failed) => failed.Metadata,
        Job.JobCancelled(var cancelled) => cancelled.Metadata,
    };

    private static JobError Failed(JobId job, string message, FailureClass? classification) =>
        new(JobErrorCode.Failed, message, job, classification);

    private static JobError Cancelled(JobId job) => new(JobErrorCode.Cancelled, "The job was cancelled.", job);

    private static JobError Stalled(JobId job) =>
        new(JobErrorCode.Stalled, "The job stalled without an update.", job);

    private static BusRequestError Closed() => new(BusRequestErrorCode.Closed, "The client closed while following a job.");

    private abstract record Lifecycle(JobId Id)
    {
        internal sealed record Progress(JobReportProgressCommand Value) : Lifecycle(Value.JobId);
        internal sealed record Failed(JobFailCommand Value) : Lifecycle(Value.JobId);
        internal sealed record Cancelled(CancelledJobConclusion Value) : Lifecycle(Value.JobId);
        internal sealed record Complete(JobCompleteCommand Value) : Lifecycle(JobCompletion.Id(Value));
        internal sealed record Announced(JobAnnouncement Value) : Lifecycle(Value.JobId);
    }
}
