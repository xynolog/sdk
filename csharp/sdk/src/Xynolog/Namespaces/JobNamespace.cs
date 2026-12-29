using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Jobs;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog.Namespaces;

/// <summary>Jobs: asking for one, taking one, ending one's attempt at it and asking for one to be stopped; how each stands, by
/// itself, in a list and as it is announced; who takes which; and, for a worker, the claiming of them.
/// <para>A job has somebody who asked for it, and, while it runs, somebody who holds it. The queue alone says who that is and
/// how the job ended. So a call that comes too late is answered and does not fail: <see cref="JobReply.Accepted"/> says whether
/// the queue did it, and <see cref="JobReply.Job"/> is the job as the queue has it.</para></summary>
internal sealed class JobNamespace(HttpTransport transport, Bus wire, EventBus bus, Roster roster) : IJobNamespace
{
    /// <summary>Observes the dispatcher's announcements of jobs on this client's own bus, from now on: each a job as the
    /// queue has it after a change, or the id of one the queue has let go of.</summary>
    public IAsyncEnumerable<Heard<JobAnnouncement>> Announce(CancellationToken cancellation = default) =>
        bus.Frames(BusChannels.JobAnnounce, cancellation: cancellation);

    /// <summary>Asks the queue for the job as it holds it, in the state it is in. The params of a yield job are given without
    /// the context it is made from.</summary>
    public async Task<Job> StatusAsync(JobId jobId, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.JobStatusRequested, new JobStatusRequest { JobId = jobId },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Asks the queue for one page of the jobs it has, or of one resource's, oldest first, the ended among them. A
    /// page begins <see cref="JobListRequest.After"/> the <see cref="JobListResponse.Next"/> of the one before, and one
    /// with no <see cref="JobListResponse.Next"/> is the last.</summary>
    public async Task<JobListResponse> ListAsync(JobListRequest page, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.JobListRequested, page, cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Asks for the job, of <paramref name="askedOf"/> alone where somebody is named, and follows it no further: the
    /// answer is the job as the queue has it. Asked twice, two jobs are.</summary>
    public async Task<Job> CreateAsync(JobDescription job, UserId? askedOf = null, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.JobCreate, Asking(job, askedOf), cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Takes the job, as the caller saw it. They hold it from then on when the answer is that it was accepted, with
    /// the context a resource is made from and what an earlier attempt made. Whoever holds a job already takes it again, and
    /// is answered the same.</summary>
    public async Task<JobTakeReply> TakeAsync(Job job, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default)
    {
        ArgumentNullException.ThrowIfNull(job);
        return (await wire.RequestAsync(BusOperations.JobTake, new JobTakeCommand
        {
            JobId = JobDescriptions.PartsOf(job).Metadata.Id,
            LastAttempt = LastAttemptOf(job),
            Instrument = instrument,
        }, cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;
    }

    /// <summary>Says that the job, which the caller holds, is done, with its result where there is one to give.</summary>
    public Task<JobReply> CompleteAsync(JobRunning job, JobResult? result = null, IReadOnlyList<Instrument>? instrument = null,
        CancellationToken cancellation = default)
    {
        ArgumentNullException.ThrowIfNull(job);
        return SettleAsync(new JobSettleCommand.CompletedJobSettleCommand(new CompletedJobSettleCommand
        {
            JobId = job.Metadata.Id,
            Attempt = job.Attempt,
            Result = result,
            Instrument = instrument,
        }), cancellation);
    }

    /// <summary>Gives back the job, which the caller holds, for somebody else to take, and says how far they came. It counts as
    /// no failure.</summary>
    public Task<JobReply> ReleaseAsync(JobRunning job, JobReached? reached = null, IReadOnlyList<Instrument>? instrument = null,
        CancellationToken cancellation = default)
    {
        ArgumentNullException.ThrowIfNull(job);
        return SettleAsync(new JobSettleCommand.ReleasedJobSettleCommand(new ReleasedJobSettleCommand
        {
            JobId = job.Metadata.Id,
            Attempt = job.Attempt,
            CompletedUnits = reached?.CompletedUnits,
            UnitCursors = reached?.UnitCursors,
            Instrument = instrument,
        }), cancellation);
    }

    /// <summary>Asks for the job to be stopped. One nobody holds is cancelled at once; of one that runs its holder is told, who
    /// ends it.</summary>
    public async Task<JobReply> CancelAsync(JobId jobId, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.JobCancelRequested, new JobCancelRequest { JobId = jobId, Instrument = instrument },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Asks who takes jobs here, by account: the workers each said last that it runs, what each takes and with which
    /// engine, and when that was said. It does not say that they are there now.</summary>
    public async Task<IReadOnlyList<JobWorkersOfAccount>> WorkersAsync(CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.JobWorkersRequested, new JobWorkersRequest(), cancellation: cancellation)
            .ConfigureAwait(Spawning.Captures)).Response.Accounts;

    /// <summary>Claims, for <paramref name="worker"/>, the jobs it accepts, and holds one at a time, waiting as long as the
    /// options say, and as protocol/specs/src/client/timing.json says for a wait they leave out. Claiming begins when the
    /// claims are first read. The worker is the caller's: given to another client's claims later, it brings the job it
    /// holds.</summary>
    public Claims Claim(Worker worker, ClaimOptions? options = null)
    {
        ArgumentNullException.ThrowIfNull(worker);
        return new(transport, wire, roster, worker, options ?? new ClaimOptions());
    }

    /// <summary>The asking for <paramref name="job"/>, of <paramref name="askedOf"/> where somebody is asked by name. Its key
    /// is made here, a new one for each: asked twice, two jobs are.</summary>
    internal static JobCreateCommand Asking(JobDescription job, UserId? askedOf)
    {
        ArgumentNullException.ThrowIfNull(job);
        return new JobCreateCommand { Key = Guid.NewGuid().ToString(), AskedOf = askedOf, Job = job };
    }

    /// <summary>The attempt of <paramref name="job"/> that is over last: 0 when none is. Whoever takes a job says which they
    /// saw, so that one taken since is not taken twice. A job that has ended says none, and is nobody's to take.</summary>
    private static long LastAttemptOf(Job job) => job switch
    {
        Job.JobPending({ LastAttempt: { } last }) => last.Attempt.Value,
        Job.JobRunning({ LastAttempt: { } last }) => last.Attempt.Value,
        _ => 0,
    };

    private async Task<JobReply> SettleAsync(JobSettleCommand end, CancellationToken cancellation) =>
        (await wire.RequestAsync(BusOperations.JobSettle, end, cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;
}
