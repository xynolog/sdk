using System.Runtime.CompilerServices;
using Xynolog.Errors;
using Xynolog.Types;

namespace Xynolog;

/// <summary>A job another party does, asked for as it is first awaited or read, and followed once. Read, it gives the job at
/// each change, the first as the queue answered the asking with, and as it ended last. Awaited, it gives the job once it is
/// complete. A job that failed or was cancelled is given to its reader, and then thrown as a <see cref="Errors.JobError"/>. It gives
/// up on no job by itself, however long nothing is said of it.</summary>
public sealed class Delegation : IAsyncEnumerable<Job>
{
    private readonly Running<Job> following;

    internal Delegation(Func<Action<Job>?, CancellationToken, Task<JobComplete>> follow) =>
        following = new(async (report, cancellation) => new Job.JobComplete(await follow(report, cancellation).ConfigureAwait(Spawning.Captures)));

    /// <summary>Follows the job, reading it at each change, the last of them its completion.</summary>
    public IAsyncEnumerator<Job> GetAsyncEnumerator(CancellationToken cancellationToken = default) =>
        following.GetAsyncEnumerator(cancellationToken);

    /// <summary>Follows the job and returns it once it is complete.</summary>
    public async Task<JobComplete> CompleteAsync(CancellationToken cancellation = default) =>
        await following.CompleteAsync(cancellation).ConfigureAwait(Spawning.Captures) is Job.JobComplete(var complete)
            ? complete
            : throw new InvalidOperationException("A delegation ended without its completion.");

    /// <summary>Lets the job be awaited for its completion, as <see cref="CompleteAsync"/> does.</summary>
    public TaskAwaiter<JobComplete> GetAwaiter() => CompleteAsync().GetAwaiter();
}
