using Xynolog.Errors;
using Xynolog.Types;

namespace Xynolog.State;

/// <summary>The job a unit asked for last, as state: whether it is under way, the job as it stands and then as it ended, and
/// why it ended without completing. The job is held from the queue's answer to its creation, and stays once it has ended,
/// until it is dismissed or the next is asked for. A job asked for before the last goes on, and is shown no more.</summary>
/// <typeparam name="T">What the unit says of the job that is under way.</typeparam>
internal sealed class Delegated<T>(UnitWork work, T idle)
{
    /// <summary>How many were asked for: the last is the one shown.</summary>
    private long asked;

    internal StateValue<T> UnderWay { get; } = new(idle);
    internal StateValue<Job?> Job { get; } = new(null);
    internal StateValue<IDelegationFailure?> Failure { get; } = new(null);

    /// <summary>Shows, from now on, the job that <paramref name="delegation"/> asks for: as <paramref name="underWay"/> until
    /// it ends.</summary>
    internal void Show(T underWay, Delegation delegation)
    {
        lock (work.Gate)
        {
            if (!work.Active) return;
            var turn = ++asked;
            Job.Set(null);
            Failure.Set(null);
            UnderWay.Set(underWay);
            work.Run(token => FollowAsync(turn, delegation, token));
        }
    }

    /// <summary>Shows the job no more, nor why it ended.</summary>
    internal void Dismiss()
    {
        lock (work.Gate)
        {
            if (!work.Active) return;
            Job.Set(null);
            Failure.Set(null);
        }
    }

    /// <summary>Follows the job no more, once its unit's work has ended: nothing is under way, and the job is held as it was seen
    /// last.</summary>
    internal void Close()
    {
        UnderWay.Set(idle);
        UnderWay.Close();
        Job.Close();
        Failure.Close();
    }

    private async Task FollowAsync(long turn, Delegation delegation, CancellationToken cancellation)
    {
        try
        {
            await foreach (var job in delegation.WithCancellation(cancellation).ConfigureAwait(Spawning.Captures))
                WhileLast(turn, () => Job.Set(job));
        }
        catch (XynologError thrown) when (thrown is IDelegationFailure failure)
        {
            WhileLast(turn, () => Failure.Set(failure));
        }
        finally
        {
            // An error that is no follower's is thrown on, and nothing is under way all the same.
            WhileLast(turn, () => UnderWay.Set(idle));
        }
    }

    private void WhileLast(long turn, Action change)
    {
        lock (work.Gate)
            if (work.Active && asked == turn) change();
    }
}
