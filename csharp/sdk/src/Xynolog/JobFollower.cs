using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Jobs;
using Xynolog.Namespaces;
using Xynolog.Protocol;
using Xynolog.State;
using Xynolog.Types;

namespace Xynolog;

/// <summary>
/// Follows one job from its creation to its end (protocol/contract/JOBS.md § Following a job). It gives the job as the queue
/// answered its asking with, and then each copy later than the last it gave, by its revision. It is told how the job goes
/// (<c>job:announce</c>), and asks for its status only when it may have missed something, never because time has passed: its
/// stream opened again after a drop, an announcement was refused, or the queue let go of the job. It has one ask unanswered at
/// a time, and whatever comes up meanwhile is one more.
/// </summary>
internal sealed class JobFollower(HttpTransport transport, Bus wire, EventBus bus, ClientTiming timing)
{
    /// <summary>The asking for <paramref name="job"/>, of <paramref name="askedOf"/> where somebody is named, and the
    /// following of it.</summary>
    internal Delegation Follow(JobDescription job, UserId? askedOf)
    {
        var create = JobNamespace.Asking(job, askedOf);
        return new((report, cancellation) => FollowAsync(create, report, cancellation));
    }

    private async Task<JobComplete> FollowAsync(JobCreateCommand create, Action<Job>? report, CancellationToken cancellation)
    {
        using var lifetime = CancellationTokenSource.CreateLinkedTokenSource(cancellation, transport.Closed);
        var stop = lifetime.Token;
        // Listened to from before the job is asked for, and kept until it is read here: an announcement of the job can be read
        // from the stream beside the reply that names it.
        using var announcements = bus.Listen([BusChannels.JobAnnounce.Name]);
        var start = transport.Clock.GetTimestamp();
        double Now() => transport.Clock.GetElapsedTime(start).TotalMilliseconds;

        var states = transport.States(stop).GetAsyncEnumerator(stop);
        Task<bool>? nextState = null;
        Task<Job>? asking = null;
        try
        {
            stop.ThrowIfCancellationRequested();
            // Each state is kept until it is read here, so a drop that is over at once is noticed, and one that comes before
            // the job has its id.
            nextState = Spawning.AsTask(states.MoveNextAsync());
            var created = (await wire.RequestAsync(BusOperations.JobCreate, create, cancellation: stop).ConfigureAwait(Spawning.Captures)).Response;
            var followed = new Followed(JobDescriptions.PartsOf(created).Metadata.Id, report);
            if (followed.Give(created) is { } doneAtOnce) return doneAtOnce;
            var hasOpened = false;
            // Whether something has come up to ask the job's status for since the last ask was made.
            var toAsk = false;
            double? askAt = null;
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

                if (askAt <= Now()) toAsk = true;
                if (toAsk && asking is null)
                {
                    toAsk = false;
                    askAt = null;
                    asking = AskAsync(followed.Id, stop);
                }

                if (announcements.Reader.TryRead(out var carried))
                {
                    switch (Bus.Heard(BusChannels.JobAnnounce, carried))
                    {
                        // One refused names no job, and may have been of this one.
                        case Heard<JobAnnouncement>.Refused:
                        // The queue let go of the job, which its status says too, as the end.
                        case Heard<JobAnnouncement>.Delivered { Frame.Payload: { Job: null } gone } when gone.JobId == followed.Id:
                            toAsk = true;
                            break;
                        case Heard<JobAnnouncement>.Delivered { Frame.Payload: { Job: { } copy } said } when said.JobId == followed.Id:
                            if (followed.Give(copy) is { } announcedDone) return announcedDone;
                            break;
                    }
                    continue;
                }
                if (asking is { IsCompleted: true })
                {
                    var asked = asking;
                    asking = null;
                    try
                    {
                        if (followed.Give(await asked.ConfigureAwait(Spawning.Captures)) is { } askedDone) return askedDone;
                    }
                    catch (XynologError error) when (error.IsAskedAgain)
                    {
                        askAt = Now() + timing.JobAskAgainMs;
                    }
                    continue;
                }

                ready ??= Spawning.AsTask(announcements.Reader.WaitToReadAsync(stop));
                if (ready.IsCompleted)
                {
                    if (!await ready.ConfigureAwait(Spawning.Captures)) throw Closed();
                    ready = null;
                    continue;
                }

                using var timer = CancellationTokenSource.CreateLinkedTokenSource(stop);
                var waits = new List<Task>(4) { ready };
                if (nextState is not null) waits.Add(nextState);
                if (asking is not null) waits.Add(asking);
                if (askAt is { } next)
                    waits.Add(Task.Delay(TimeSpan.FromMilliseconds(Math.Ceiling(Math.Max(0, next - Now()))), transport.Clock, timer.Token));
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

    private async Task<Job> AskAsync(JobId job, CancellationToken cancellation) =>
        (await wire.RequestAsync(BusOperations.JobStatusRequested, new JobStatusRequest { JobId = job }, cancellation: cancellation)
            .ConfigureAwait(Spawning.Captures)).Response;

    private static BusRequestError Closed() => new(BusRequestErrorCode.Closed, "The client closed while following a job.");

    /// <summary>The job followed, by the last copy given of it.</summary>
    private sealed class Followed(JobId id, Action<Job>? report)
    {
        private long revision;

        internal JobId Id { get; } = id;

        /// <summary>Gives <paramref name="job"/>, unless it is no later than the last given. One that is complete is the
        /// follower's end, which it returns; one that failed or was cancelled is given, and ends it with a
        /// <see cref="Errors.JobError"/>.</summary>
        internal JobComplete? Give(Job job)
        {
            var given = JobDescriptions.PartsOf(job).Metadata.Revision;
            if (given <= revision) return null;
            revision = given;
            if (job is Job.JobComplete(var complete)) return complete;
            report?.Invoke(job);
            return job switch
            {
                Job.JobFailed(var failed) => throw new Errors.JobError(JobErrorCode.Failed, failed.Error.Value, Id, failed.FailureClass),
                Job.JobCancelled => throw new Errors.JobError(JobErrorCode.Cancelled, "The job was cancelled.", Id),
                _ => null,
            };
        }
    }
}
