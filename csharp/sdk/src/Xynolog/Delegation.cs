using System.Runtime.CompilerServices;
using Xynolog.Types;

namespace Xynolog;

/// <summary>A job followed once, by awaiting its completion or reading its lifecycle events.</summary>
public sealed class Delegation<T> : IAsyncEnumerable<JobEvent<T>>
{
    private readonly Running<JobEvent<T>> following;

    internal Delegation(Func<Action<JobEvent<T>>?, CancellationToken, Task<T>> follow) =>
        following = new(async (report, cancellation) => new JobEvent<T>.Complete(new JobEventComplete<T> { Data = await follow(report, cancellation).ConfigureAwait(Spawning.Captures) }));

    /// <summary>Follows the job, reading each event of its lifecycle through its completion.</summary>
    public IAsyncEnumerator<JobEvent<T>> GetAsyncEnumerator(CancellationToken cancellationToken = default) =>
        following.GetAsyncEnumerator(cancellationToken);

    /// <summary>Follows the job and returns its result once it completes.</summary>
    public async Task<T> CompleteAsync(CancellationToken cancellation = default)
    {
        var terminal = await following.CompleteAsync(cancellation).ConfigureAwait(Spawning.Captures);
        return terminal is JobEvent<T>.Complete({ Data: var completion })
            ? completion : throw new InvalidOperationException("A delegation ended without its completion.");
    }

    /// <summary>Lets the job be awaited for its result, as <see cref="CompleteAsync"/> does.</summary>
    public TaskAwaiter<T> GetAwaiter() => CompleteAsync().GetAwaiter();
}
