using System.Collections.Concurrent;
using System.Diagnostics;

namespace Xynolog.Tests;

/// <summary>
/// One thread and one FIFO queue, which a shared state case's work runs on. Each callback runs in a turn of its own, a
/// context that posts to the same queue, so a continuation captured in one turn and resumed in another is always queued,
/// never run inside the code that completed it. The SDK's <see cref="Spawning"/> keeps the case's work on its turns, so
/// once the queue is empty nothing the case made ready is left to run. Work of the case that runs anywhere else is an
/// escape, and fails the case: a thread other than the case's taking up the case's execution context, or posting to its
/// queue, which a hop that carries no execution context still does. Only a post wakes the case's thread, so a case whose
/// queue is empty before it ends is hung: what would wake it is an escape. One that goes round without getting anywhere
/// fails too: after more turns than any case needs, or, within a turn that never ends, after longer than any case takes.
/// </summary>
internal sealed class CaseContext : SynchronizationContext
{
    private const int MostTurns = 1_000_000;
    private static readonly TimeSpan Longest = TimeSpan.FromMinutes(2);

    private readonly object gate = new();
    private readonly Queue<(SendOrPostCallback Callback, object? State)> queue = new();
    private readonly ConcurrentQueue<string> escapes = new();
    private readonly AsyncLocal<CaseContext?> marked;
    private readonly TaskCompletionSource played = new(TaskCreationOptions.RunContinuationsAsynchronously);
    private readonly Thread thread;
    private bool ended;

    private CaseContext()
    {
        marked = new AsyncLocal<CaseContext?>(Changed);
        thread = new Thread(Loop) { IsBackground = true, Name = "case" };
    }

    /// <summary>
    /// Plays <paramref name="body"/> on a context of its own. The case fails, naming the first escape and its stack, if
    /// any of its work ran on another thread, and fails as hung if its queue is empty before it ends.
    /// </summary>
    internal static async Task PlayAsync(Func<CaseContext, Task> body)
    {
        var context = new CaseContext();
        context.Start(body);
        // The case completes played on its own thread, in its own execution context. Resumed on the test's
        // synchronization context, the rest of this method would be posted there with that context, which a thread
        // other than the case's would then take up.
        try { await context.played.Task.WaitAsync(Longest).ConfigureAwait(false); }
        catch (TimeoutException)
        {
            throw new InvalidOperationException($"The case has not ended in {Longest.TotalMinutes} minutes: a turn of it goes round without getting anywhere.");
        }
        catch (Exception failure) when (!context.escapes.IsEmpty) { throw context.Escape(failure); }
        context.ThrowIfEscaped();
    }

    /// <summary>Whether nothing the case has made ready is left to run.</summary>
    internal bool Idle { get { lock (gate) return queue.Count == 0; } }

    /// <summary>Yields until nothing the case has made ready is left to run, what that made ready included.</summary>
    internal async Task DrainAsync()
    {
        while (!Idle) await Task.Yield();
    }

    /// <summary>Fails the case if any of its work has run on another thread.</summary>
    internal void ThrowIfEscaped()
    {
        if (!escapes.IsEmpty) throw Escape(null);
    }

    public override void Post(SendOrPostCallback d, object? state)
    {
        if (Environment.CurrentManagedThreadId != thread.ManagedThreadId)
            escapes.Enqueue("a post to the case's queue from another thread\n" + new StackTrace(1, false));
        Enqueue(d, state);
    }

    public override void Send(SendOrPostCallback d, object? state) => throw new NotSupportedException("A case's context is never waited on.");

    public override SynchronizationContext CreateCopy() => this;

    private bool IsTurn() => Current is Turn turn && ReferenceEquals(turn.Owner, this);

    private InvalidOperationException Escape(Exception? failure) =>
        new($"Work of the case ran off its thread, {escapes.Count} time(s); the first: {escapes.First()}", failure);

    private void Start(Func<CaseContext, Task> body)
    {
        Enqueue(_ => _ = RunAsync(), null);
        thread.Start();

        async Task RunAsync()
        {
            marked.Value = this;
            Spawning.OnCase.Value = IsTurn;
            try
            {
                await body(this);
                played.SetResult();
            }
            catch (Exception failure) { played.SetException(failure); }
            finally { lock (gate) ended = true; }
        }
    }

    private void Enqueue(SendOrPostCallback callback, object? state)
    {
        lock (gate)
        {
            if (ended) return;
            queue.Enqueue((callback, state));
        }
    }

    private void Loop()
    {
        for (var turns = 0; ; turns++)
        {
            (SendOrPostCallback Callback, object? State) next;
            lock (gate)
            {
                if (turns == MostTurns && !ended)
                {
                    ended = true;
                    played.SetException(new InvalidOperationException($"The case has taken {MostTurns} turns without ending: it goes round without getting anywhere."));
                    return;
                }
                if (queue.Count == 0)
                {
                    if (!ended)
                    {
                        ended = true;
                        played.SetException(new InvalidOperationException("The case is hung: its queue emptied before it ended, so nothing of its own is left to run what it awaits."));
                    }
                    return;
                }
                next = queue.Dequeue();
            }
            SetSynchronizationContext(new Turn(this));
            next.Callback(next.State);
        }
    }

    private void Changed(AsyncLocalValueChangedArgs<CaseContext?> change)
    {
        if (ReferenceEquals(change.CurrentValue, this) && Environment.CurrentManagedThreadId != thread.ManagedThreadId)
            escapes.Enqueue("the case's execution context taken up by another thread\n" + new StackTrace(1, false));
    }

    private sealed class Turn(CaseContext owner) : SynchronizationContext
    {
        internal CaseContext Owner { get; } = owner;

        public override void Post(SendOrPostCallback d, object? state) => Owner.Post(d, state);

        public override void Send(SendOrPostCallback d, object? state) => throw new NotSupportedException("A case's context is never waited on.");

        public override SynchronizationContext CreateCopy() => this;
    }
}
