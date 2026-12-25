using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Namespaces;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog;

internal sealed class JobFollower(Bus wire, EventBus bus, JobNamespace jobs, TimeProvider clock, CancellationToken closed, ClientTiming timing)
{
    /// <summary>The channels a job is spoken of on: by its worker, and by the dispatcher where it concludes the job
    /// itself.</summary>
    private static readonly string[] LifecycleChannels =
        [BusChannels.JobReportProgress.Name, BusChannels.JobFail.Name, BusChannels.JobComplete.Name, BusChannels.JobConclude.Name];

    internal Delegation<T> Follow<T>(JobCreateCommand command, Func<JobCompleteCommand, T> complete, int? stallMs = null) =>
        new((report, cancellation) => FollowAsync(command, complete, stallMs, report, cancellation));

    private async Task<T> FollowAsync<T>(JobCreateCommand command, Func<JobCompleteCommand, T> complete, int? stallMs,
        Action<JobEvent<T>>? report, CancellationToken cancellation)
    {
        using var lifetime = CancellationTokenSource.CreateLinkedTokenSource(cancellation, closed);
        var stop = lifetime.Token;
        using var events = bus.Listen(LifecycleChannels);
        var start = clock.GetTimestamp();
        double Now() => clock.GetElapsedTime(start).TotalMilliseconds;

        CancellationTokenSource? pollLifetime = null;
        Task<Job?>? polling = null;
        void StopPoll()
        {
            pollLifetime?.Cancel();
            pollLifetime?.Dispose();
            if (polling is not null) _ = ObserveDroppedPollAsync(polling);
            pollLifetime = null;
            polling = null;
        }

        try
        {
            stop.ThrowIfCancellationRequested();
            var created = await CreateAsync(command, stallMs, stop).ConfigureAwait(Spawning.Captures);
            report?.Invoke(new JobEvent<T>.Created { Data = created });
            var job = created.JobId;
            double? askAt = Now() + timing.JobSilenceMs;
            double? stallAt = stallMs;
            Task<bool>? ready = null;

            while (true)
            {
                stop.ThrowIfCancellationRequested();

                // One subscription queues all lifecycle channels in arrival order, including
                // frames that arrived before the create reply named the job.
                if (events.Reader.TryRead(out var carried))
                {
                    var heard = Read(carried);
                    if (heard is Heard<Lifecycle>.Refused(var refusal))
                    {
                        // A refused frame names no job: it may be this job's or another's, and it is no word of the job.
                        report?.Invoke(new JobEvent<T>.Refused { Data = new JobEventRefusedData { Channel = refusal.Channel, Member = refusal.Member, Reason = refusal.Reason } });
                        continue;
                    }
                    if (heard is Heard<Lifecycle>.Delivered { Frame.Payload: var update } && update.Id == job)
                    {
                        StopPoll();
                        var now = Now();
                        stallAt = now + stallMs;
                        switch (update)
                        {
                            case Lifecycle.Progress(var progress):
                                if (progress.Progress is { } detail) report?.Invoke(new JobEvent<T>.Progress { Data = detail });
                                askAt = now + timing.JobSilenceMs;
                                break;
                            case Lifecycle.Failed(var failure):
                                if (failure.WillRetry != true) throw Failed(job, failure.Error, failure.FailureClass);
                                report?.Invoke(new JobEvent<T>.Failed { Data = failure });
                                askAt = null;
                                break;
                            case Lifecycle.Cancelled:
                                throw Cancelled(job);
                            case Lifecycle.Complete(var value):
                                return complete(value);
                        }
                        continue;
                    }
                }

                var elapsed = Now();
                if (stallAt <= elapsed)
                {
                    _ = CancelStalledAsync(job);
                    throw Stalled(job);
                }

                if (polling is { IsCompleted: true })
                {
                    var status = await polling.ConfigureAwait(Spawning.Captures);
                    StopPoll();
                    if (status is not null)
                    {
                        if (MetadataOf(status).Id != job)
                            throw new TransportError(TransportErrorCode.Error, "The status is not the followed job's.");
                        switch (status)
                        {
                            case Job.JobComplete(var completed):
                                return complete(JobCompletion.FromStatus(completed));
                            case Job.JobFailed(var failed):
                                throw Failed(job, failed.Error, failed.FailureClass);
                            case Job.JobCancelled:
                                throw Cancelled(job);
                        }
                    }
                }

                if (polling is null && askAt <= elapsed)
                {
                    pollLifetime = CancellationTokenSource.CreateLinkedTokenSource(stop);
                    polling = PollAsync(job, pollLifetime.Token);
                    askAt = elapsed + timing.JobStatusPollMs;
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
                var waits = new List<Task>(3) { ready };
                if (polling is not null) waits.Add(polling);
                var next = Math.Min(stallAt ?? double.PositiveInfinity,
                    (polling is null ? askAt : null) ?? double.PositiveInfinity);
                if (double.IsFinite(next))
                {
                    var delay = TimeSpan.FromMilliseconds(Math.Ceiling(Math.Max(0, next - Now())));
                    waits.Add(Task.Delay(delay, clock, timer.Token));
                }
                await Spawning.WhenAny(waits).ConfigureAwait(Spawning.Captures);
                timer.Cancel();
            }
        }
        catch (OperationCanceledException) when (!cancellation.IsCancellationRequested && closed.IsCancellationRequested)
        {
            throw Closed();
        }
        finally
        {
            StopPoll();
            lifetime.Cancel();
        }
    }

    private async Task<JobCreatedResultResponse> CreateAsync(JobCreateCommand command, int? stallMs, CancellationToken cancellation)
    {
        using var deadline = new CancellationTokenSource(
            stallMs is int duration ? TimeSpan.FromMilliseconds(duration) : Timeout.InfiniteTimeSpan, clock);
        using var creating = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token, cancellation);
        try
        {
            return (await wire.RequestAsync(BusOperations.JobCreate, command, cancellation: creating.Token)
                .ConfigureAwait(Spawning.Captures)).Response;
        }
        catch (OperationCanceledException) when (deadline.IsCancellationRequested && !cancellation.IsCancellationRequested)
        {
            throw Stalled(null);
        }
    }

    // An ask that failed with a code the follow rule names, or one given up, is asked again at the next poll; one that
    // failed with any other ends the follower with its error, and the job is not cancelled.
    private async Task<Job?> PollAsync(JobId job, CancellationToken cancellation)
    {
        try { return await jobs.StatusAsync(job, cancellation).ConfigureAwait(Spawning.Captures); }
        catch (Exception error) when (error is OperationCanceledException ||
            (error is IRequestFailure failure && ProtocolFacts.RetryFollow(failure.RequestFailureCode)))
        {
            return null;
        }
    }

    private async Task CancelStalledAsync(JobId job)
    {
        try { await jobs.CancelAsync(job, closed).ConfigureAwait(Spawning.Captures); }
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

    private static JobError Stalled(JobId? job) =>
        new(JobErrorCode.Stalled, "The job stalled without an update.", job);

    private static BusRequestError Closed() => new(BusRequestErrorCode.Closed, "The client closed while following a job.");

    private static async Task ObserveDroppedPollAsync(Task poll) => await poll.ConfigureAwait(Spawning.Options(ConfigureAwaitOptions.SuppressThrowing));

    private abstract record Lifecycle(JobId Id)
    {
        internal sealed record Progress(JobReportProgressCommand Value) : Lifecycle(Value.JobId);
        internal sealed record Failed(JobFailCommand Value) : Lifecycle(Value.JobId);
        internal sealed record Cancelled(CancelledJobConclusion Value) : Lifecycle(Value.JobId);
        internal sealed record Complete(JobCompleteCommand Value) : Lifecycle(JobCompletion.Id(Value));
    }
}
