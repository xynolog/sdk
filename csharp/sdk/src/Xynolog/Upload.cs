using System.Runtime.CompilerServices;
using System.Threading.Channels;
using Xynolog.Types;

namespace Xynolog;

/// <summary>
/// An upload that starts immediately. Read what it reports once and await the knowledge base's answer. It reports
/// <see cref="UploadProgress.Started"/> before any bytes are sent, with the length of all its files where each
/// <see cref="ByteSource"/> states one, a <see cref="UploadProgress.Progress"/> as they are sent, and
/// <see cref="UploadProgress.Finished"/> with the resource it made, or added a file to, once the knowledge base has
/// answered. An upload that fails reports no resource, and its failure is thrown to its reader and its awaiter.
/// </summary>
/// <typeparam name="T">What the knowledge base answers the upload with.</typeparam>
public sealed class Upload<T> : IAsyncEnumerable<UploadProgress>, IDisposable
{
    private readonly object gate = new();
    private readonly CancellationTokenSource stopping;
    private readonly Channel<UploadProgress> progress = Channel.CreateUnbounded<UploadProgress>(
        new UnboundedChannelOptions { SingleReader = true });
    private readonly Task<T> completion;
    private bool finished;
    private int consumed;

    internal Upload(Func<IProgress<UploadProgress>, CancellationToken, Task<T>> send, CancellationToken cancellation)
    {
        stopping = CancellationTokenSource.CreateLinkedTokenSource(cancellation);
        completion = SendAsync(send);
    }

    /// <summary>Waits for the knowledge base's answer and returns it; cancelling stops the upload.</summary>
    public async Task<T> CompleteAsync(CancellationToken cancellation = default)
    {
        using var registration = cancellation.Register(Dispose);
        return await Spawning.WaitAsync(completion, cancellation).ConfigureAwait(Spawning.Captures);
    }

    /// <summary>Lets the upload be awaited for the knowledge base's answer, as <see cref="CompleteAsync"/> does.</summary>
    public TaskAwaiter<T> GetAwaiter() => CompleteAsync().GetAwaiter();

    /// <summary>Reads the upload's progress, once; the stream ends when the upload does and throws its failure.</summary>
    public IAsyncEnumerator<UploadProgress> GetAsyncEnumerator(CancellationToken cancellationToken = default)
    {
        if (Interlocked.Exchange(ref consumed, 1) != 0)
            throw new InvalidOperationException("Upload progress can be read once.");
        return ReadAsync(cancellationToken).GetAsyncEnumerator();
    }

    /// <summary>Stops the upload if it has not finished.</summary>
    public void Dispose()
    {
        lock (gate)
        {
            if (!finished) stopping.Cancel();
        }
    }

    private async IAsyncEnumerable<UploadProgress> ReadAsync([EnumeratorCancellation] CancellationToken cancellation)
    {
        try
        {
            await foreach (var update in Spawning.ReadAll(progress.Reader, cancellation).ConfigureAwait(Spawning.Captures))
                yield return update;
            await completion.ConfigureAwait(Spawning.Captures);
        }
        finally { Dispose(); }
    }

    private async Task<T> SendAsync(Func<IProgress<UploadProgress>, CancellationToken, Task<T>> send)
    {
        try
        {
            stopping.Token.ThrowIfCancellationRequested();
            return await send(new Reporter(progress.Writer), stopping.Token).ConfigureAwait(Spawning.Captures);
        }
        finally
        {
            lock (gate)
            {
                finished = true;
                progress.Writer.TryComplete();
                // Dispose under the same lock used to cancel the in-flight upload.
                stopping.Dispose();
            }
        }
    }

    private sealed class Reporter(ChannelWriter<UploadProgress> writer) : IProgress<UploadProgress>
    {
        public void Report(UploadProgress value) => writer.TryWrite(value);
    }
}
