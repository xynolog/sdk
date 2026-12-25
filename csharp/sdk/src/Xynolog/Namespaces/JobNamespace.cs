using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Http;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog.Namespaces;

/// <summary>Jobs: their lifecycle as it is announced, their status, the list of those the queue has, their cancellation,
/// and, for a worker, the claiming of them.</summary>
internal sealed class JobNamespace : IJobNamespace
{
    private readonly Bus wire;
    private readonly EventBus bus;
    private readonly HttpTransport transport;
    private readonly TimeProvider clock;
    private readonly CancellationToken closed;

    internal JobNamespace(Bus wire, EventBus bus, HttpTransport transport)
    {
        this.wire = wire;
        this.bus = bus;
        this.transport = transport;
        clock = transport.Clock;
        closed = transport.Closed;
    }

    /// <summary>Claims, for a worker, each job it comes to hold that one of the options' filters accepts, waiting as long as
    /// the options say, and as protocol/specs/src/client/timing.json says for a wait they leave out.</summary>
    public Claims Claim(ClaimOptions options) => new(transport, wire, options);

    /// <summary>Observes queued jobs. Wire announcements require a transport subscribed to this channel.</summary>
    public IAsyncEnumerable<Heard<JobQueuedEvent>> Queued(CancellationToken cancellation = default) =>
        bus.Frames(BusChannels.JobQueued, cancellation: cancellation);

    /// <summary>Observes jobs' progress reports on this client's own bus, from now on.</summary>
    public IAsyncEnumerable<Heard<JobReportProgressCommand>> Progress(CancellationToken cancellation = default) =>
        bus.Frames(BusChannels.JobReportProgress, cancellation: cancellation);

    /// <summary>Observes jobs' completions on this client's own bus, from now on.</summary>
    public IAsyncEnumerable<Heard<JobCompleteCommand>> Complete(CancellationToken cancellation = default) =>
        bus.Frames(BusChannels.JobComplete, cancellation: cancellation);

    /// <summary>Observes jobs' failures on this client's own bus, from now on.</summary>
    public IAsyncEnumerable<Heard<JobFailCommand>> Fail(CancellationToken cancellation = default) =>
        bus.Frames(BusChannels.JobFail, cancellation: cancellation);

    /// <summary>Observes the dispatcher's conclusions of jobs on this client's own bus, from now on: a cancellation, or the
    /// failure of a job whose worker went silent.</summary>
    public IAsyncEnumerable<Heard<JobConclusion>> Conclude(CancellationToken cancellation = default) =>
        bus.Frames(BusChannels.JobConclude, cancellation: cancellation);

    /// <summary>Observes the dispatcher's announcements of jobs on this client's own bus, from now on: each a job as the
    /// queue has it after a change, or the id of one the queue has let go of.</summary>
    public IAsyncEnumerable<Heard<JobAnnouncement>> Announce(CancellationToken cancellation = default) =>
        bus.Frames(BusChannels.JobAnnounce, cancellation: cancellation);

    /// <summary>Asks the queue for the job as it holds it, in the state it is in.</summary>
    public async Task<Job> StatusAsync(JobId jobId, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.JobStatusRequested, new JobStatusRequest { JobId = jobId },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Asks the queue for one page of the jobs it has, or of one resource's, oldest first, the ended among them. A
    /// page begins <see cref="JobListRequest.After"/> the <see cref="JobListResponse.Next"/> of the one before, and one
    /// with no <see cref="JobListResponse.Next"/> is the last.</summary>
    public async Task<JobListResponse> ListAsync(JobListRequest page, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.JobListRequested, page, cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Reports whether the queue accepted cancellation of the job.</summary>
    public async Task<bool> CancelAsync(JobId jobId, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.JobCancelRequested, new JobCancelRequest { JobId = jobId },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response.Cancelled;

    /// <summary>Returns the job once it has ended, reporting it as each ask along the way found it. It asks every
    /// <see cref="JobPollOptions.EveryMs"/>, jobPollMs when the options name none, and fails as timed out at
    /// <see cref="JobPollOptions.WithinMs"/> from its first ask, jobPollTimeoutMs when they name none.</summary>
    public async Task<Job> PollUntilCompleteAsync(JobId jobId, JobPollOptions? options = null,
        Action<Job>? onStatus = null, CancellationToken cancellation = default)
    {
        var everyMs = options?.EveryMs ?? Timings.JobPollMs;
        var limitMs = options?.WithinMs ?? Timings.JobPollTimeoutMs;
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(everyMs, nameof(options));
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(limitMs, nameof(options));
        var interval = TimeSpan.FromMilliseconds(everyMs);
        using var deadline = new CancellationTokenSource(TimeSpan.FromMilliseconds(limitMs), clock);
        using var waiting = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token, closed, cancellation);
        try
        {
            while (true)
            {
                waiting.Token.ThrowIfCancellationRequested();
                var job = await StatusAsync(jobId, waiting.Token).ConfigureAwait(Spawning.Captures);
                waiting.Token.ThrowIfCancellationRequested();
                onStatus?.Invoke(job);
                if (job is not (Job.JobPending or Job.JobRunning)) return job;
                await Task.Delay(interval, clock, waiting.Token).ConfigureAwait(Spawning.Captures);
            }
        }
        catch (OperationCanceledException) when (!cancellation.IsCancellationRequested && closed.IsCancellationRequested)
        {
            throw new BusRequestError(BusRequestErrorCode.Closed, "The client closed while polling the job");
        }
        catch (OperationCanceledException) when (!cancellation.IsCancellationRequested && deadline.IsCancellationRequested)
        {
            throw new BusRequestError(BusRequestErrorCode.Timeout, "Job polling timed out");
        }
    }
}
