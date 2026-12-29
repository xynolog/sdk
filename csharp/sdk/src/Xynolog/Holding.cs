using System.Diagnostics;
using Xynolog.Jobs;
using Xynolog.Types;

namespace Xynolog;

/// <summary>The attempt a worker has in hand: what its messages name it by, how the job stands as far as it knows, and its end
/// once it has one.</summary>
internal sealed class Holding
{
    private readonly object gate = new();
    private readonly CancellationTokenSource cancelled = new();
    private readonly CancellationTokenSource over = new();
    // The revision of the last copy taken of the job.
    private long revision;
    private JobEnd? end;
    // Where the call that waits for the answer to the end is given it.
    private TaskCompletionSource<Ended?>? answer;

    internal Holding(HeldJobRecord record, ActivityContext trace, long revision, bool stopAskedFor)
    {
        Record = record;
        Trace = trace;
        this.revision = revision;
        Cancelled = cancelled.Token;
        Over = over.Token;
        if (stopAskedFor) cancelled.Cancel();
    }

    internal HeldJobRecord Record { get; }
    internal ActivityContext Trace { get; }
    /// <summary>Cancelled once the work is to stop: a stop was asked for, or the attempt is over at the queue.</summary>
    internal CancellationToken Cancelled { get; }
    /// <summary>Cancelled once the attempt has its end.</summary>
    internal CancellationToken Over { get; }
    /// <summary>Whether its stall was reported, which its worker reads and sets.</summary>
    internal bool StallReported { get; set; }
    /// <summary>Whether it has its end.</summary>
    internal bool Settled => End is not null;
    /// <summary>Its end; null until it has one.</summary>
    internal JobEnd? End { get { lock (gate) return end; } }

    internal bool Is(JobHeld shown) => shown.JobId == Record.JobId && shown.Attempt == Record.Attempt;

    /// <summary>Gives it its end, and <paramref name="waiting"/> the answer to that. False where it had one.</summary>
    internal bool TryEnd(JobEnd given, TaskCompletionSource<Ended?>? waiting = null)
    {
        lock (gate)
        {
            if (end is not null) return false;
            end = given;
            answer = waiting;
        }
        _ = Spawning.CancelAsync(over);
        return true;
    }

    /// <summary>Ends it as given back, with nothing more to say of it. False where it had its end.</summary>
    internal bool TryRelease() => TryEnd(new JobEnd(
        new JobSettleCommand.ReleasedJobSettleCommand(new ReleasedJobSettleCommand { JobId = Record.JobId, Attempt = Record.Attempt }), Trace));

    /// <summary>Ends it as failed. False where it had its end.</summary>
    internal bool TryFail(string error, FailureClass? failureClass) => TryEnd(new JobEnd(
        new JobSettleCommand.FailedJobSettleCommand(new FailedJobSettleCommand
        {
            JobId = Record.JobId,
            Attempt = Record.Attempt,
            Error = JobEnd.ErrorOf(error),
            FailureClass = failureClass,
        }), Trace));

    /// <summary>Says what its end came to.</summary>
    internal void Answered(Ended came) => Answer(came);

    /// <summary>Says that nobody says its end any more here: the call that waits for the answer fails.</summary>
    internal void LetGo() => Answer(null);

    private void Answer(Ended? came)
    {
        TaskCompletionSource<Ended?>? waiting;
        lock (gate)
        {
            waiting = answer;
            answer = null;
        }
        waiting?.TrySetResult(came);
    }

    /// <summary>Tells the work, once, that it should stop. An attempt that has its end is told nothing.</summary>
    internal void Signal()
    {
        if (!Settled) _ = Spawning.CancelAsync(cancelled);
    }

    /// <summary>Takes <paramref name="job"/>, as the queue has it. The work is told when a stop was asked for, and when the job
    /// no longer runs in this attempt. A copy no later than the last taken says nothing.</summary>
    internal void Stands(Job job)
    {
        var copied = JobDescriptions.PartsOf(job).Metadata.Revision;
        lock (gate)
        {
            if (copied <= revision) return;
            revision = copied;
        }
        if (job is not Job.JobRunning({ CancelRequested: null } running) || running.Attempt != Record.Attempt) Signal();
    }
}
