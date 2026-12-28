using System.Diagnostics;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog;

/// <summary>What became of the end of an attempt.</summary>
internal closed record Ended
{
    /// <summary>The queue answered what was said.</summary>
    internal sealed record Answered(JobReply Reply) : Ended;
    /// <summary>The queue refused what was said first.</summary>
    internal sealed record Refused(XynologError Why) : Ended;
}

/// <summary>How an attempt ended, as it is said until it is answered (WORKER-CONTRACT L5, L6). What is said is kept, so that a
/// worker's next client says it on from there.</summary>
internal sealed class JobEnd
{
    private static readonly int? LongestError = Required.LongestText(typeof(Types.JobError));
    private readonly object gate = new();
    private readonly JobId jobId;
    private readonly JobAttempt attempt;
    private readonly ActivityContext trace;
    private readonly Activity? span;
    private JsonElement command;
    // The error the attempt ended with; null for one that ended with none.
    private Types.JobError? error;
    // Why what was said first is not said any more.
    private XynologError? refused;

    /// <summary>The end <paramref name="said"/> says, which is said in <paramref name="trace"/>, and in
    /// <paramref name="span"/>, a span of it, for as long as that lasts.</summary>
    internal JobEnd(JobSettleCommand said, ActivityContext trace, Activity? span = null)
    {
        this.trace = trace;
        this.span = span;
        command = JsonSerializer.SerializeToElement(said);
        (jobId, attempt, error) = said switch
        {
            JobSettleCommand.CompletedJobSettleCommand(var completed) => (completed.JobId, completed.Attempt, (Types.JobError?)null),
            JobSettleCommand.FailedJobSettleCommand(var failed) => (failed.JobId, failed.Attempt, failed.Error.Value.Length == 0 ? null : failed.Error),
            JobSettleCommand.ReleasedJobSettleCommand(var released) => (released.JobId, released.Attempt, null),
        };
        Completes = said is JobSettleCommand.CompletedJobSettleCommand;
    }

    /// <summary>Whether the attempt was ended as done.</summary>
    internal bool Completes { get; }

    /// <summary><paramref name="text"/> as a job's error, cut to the longest its schema allows, which counts code
    /// points.</summary>
    internal static Types.JobError ErrorOf(string text)
    {
        if (LongestError is not { } longest) return new(text);
        var end = 0;
        foreach (var character in text.EnumerateRunes().Take(longest)) end += character.Utf16SequenceLength;
        return new(text[..Math.Min(end, text.Length)]);
    }

    /// <summary>
    /// Says it until it is answered: each saying waits <paramref name="withinMs"/>, and one that failed is said again after
    /// <paramref name="againMs"/>. Null when it was not answered and is said here no more: <paramref name="life"/> is over, the
    /// client closed, or its worker is <paramref name="stopping"/>, which says each thing once more, at once, and no longer.
    /// <para>An attempt of a job the queue does not have is over, and so is one whose end was refused twice.</para>
    /// </summary>
    internal async Task<Ended?> SayAsync(HttpTransport transport, int withinMs, int againMs, CancellationToken stopping, CancellationToken life)
    {
        using var context = Enter();
        while (true)
        {
            JsonElement saying;
            lock (gate) saying = command;
            try
            {
                var answer = await transport.RequestFrameAsync(BusOperations.JobSettle.Request.Name, saying, withinMs, life).ConfigureAwait(Spawning.Captures);
                var reply = Bus.Decoded<JobSettleResult>(answer.Frame.Channel, answer.Frame.Payload).Response;
                lock (gate) return refused is null ? new Ended.Answered(reply) : new Ended.Refused(refused);
            }
            catch (OperationCanceledException) when (life.IsCancellationRequested) { return null; }
            catch (BusRequestError closed) when (closed.Code == BusRequestErrorCode.Closed) { return null; }
            catch (XynologError failed) when (failed.IsAskedAgain)
            {
                if (stopping.IsCancellationRequested) return null;
            }
            catch (XynologError failed)
            {
                if (RefusedAs(failed) is { } refusal) return new Ended.Refused(refusal);
                continue;
            }
            using var woken = CancellationTokenSource.CreateLinkedTokenSource(stopping, life);
            await Task.Delay(TimeSpan.FromMilliseconds(againMs), transport.Clock, woken.Token)
                .ConfigureAwait(Spawning.Options(ConfigureAwaitOptions.SuppressThrowing));
            if (life.IsCancellationRequested) return null;
        }
    }

    /// <summary>What the end comes to where the queue refused what was said of it as <paramref name="failed"/>: the first
    /// refusal, where that was the second or the queue has no such job. Null otherwise, and the attempt is said once more, as
    /// failed with an error alone: its own where it had one, and otherwise the refusal's words.</summary>
    private XynologError? RefusedAs(XynologError failed)
    {
        lock (gate)
        {
            if (refused is not null) return refused;
            if (failed is BusRequestError { Code: BusRequestErrorCode.NotFound }) return failed;
            refused = failed;
            error ??= ErrorOf(failed.Message);
            command = JsonSerializer.SerializeToElement<JobSettleCommand>(new JobSettleCommand.FailedJobSettleCommand(
                new FailedJobSettleCommand { JobId = jobId, Attempt = attempt, Error = error }));
            return null;
        }
    }

    /// <summary>Makes the span the end is said in current. One that has ended cannot be, and what is said then continues its
    /// trace.</summary>
    private Activity? Enter()
    {
        if (span is not null) Activity.Current = span;
        return span is not null && Activity.Current == span ? null : HeldJob.InTrace(trace, "job message");
    }
}
