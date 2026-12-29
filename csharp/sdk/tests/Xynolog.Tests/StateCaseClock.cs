namespace Xynolog.Tests;

/// <summary>A clock a table runner advances one due instant at a time, from <paramref name="start"/>.</summary>
internal sealed class StateCaseClock(DateTimeOffset start) : TimeProvider
{
    private readonly object gate = new();
    // How many timers may wake one after another with no time passing.
    private const int MostAtOnce = 100_000;
    private readonly List<Timer> timers = [];
    private long now;
    private int atOnce;

    public override DateTimeOffset GetUtcNow() => start.AddTicks(GetTimestamp());
    public override long TimestampFrequency => TimeSpan.TicksPerSecond;
    public override long GetTimestamp() { lock (gate) return now; }

    public override ITimer CreateTimer(TimerCallback callback, object? state, TimeSpan dueTime, TimeSpan period)
    {
        var timer = new Timer(this, callback, state);
        timer.Change(dueTime, period);
        return timer;
    }

    internal bool FireNext(long target)
    {
        Timer? due;
        lock (gate)
        {
            due = timers.Where(timer => timer.At <= target).MinBy(timer => timer.At);
            if (due is null) { now = target; return false; }
            // One that was skipped wakes late, and time does not go back for it.
            var at = Math.Max(now, due.At);
            atOnce = at == now ? atOnce + 1 : 0;
            if (atOnce == MostAtOnce) throw new InvalidOperationException($"{MostAtOnce} timers have woken at {at} ticks: the time goes round without getting anywhere.");
            now = at;
            if (due.Period <= TimeSpan.Zero) timers.Remove(due);
            else due.At += due.Period.Ticks;
        }
        due.Fire();
        return true;
    }

    /// <summary>Has the time be <paramref name="at"/> with nothing woken on the way, as on a machine that slept.</summary>
    internal void Skip(long at) { lock (gate) now = at; }

    private sealed class Timer(StateCaseClock clock, TimerCallback callback, object? state) : ITimer
    {
        private bool closed;
        internal long At { get; set; }
        internal TimeSpan Period { get; private set; }

        public bool Change(TimeSpan dueTime, TimeSpan period)
        {
            lock (clock.gate)
            {
                if (closed) return false;
                clock.timers.Remove(this);
                Period = period;
                if (dueTime != Timeout.InfiniteTimeSpan)
                {
                    At = clock.now + dueTime.Ticks;
                    clock.timers.Add(this);
                }
                return true;
            }
        }

        internal void Fire() => callback(state);

        public void Dispose()
        {
            lock (clock.gate) { closed = true; clock.timers.Remove(this); }
        }

        public ValueTask DisposeAsync()
        {
            Dispose();
            return ValueTask.CompletedTask;
        }
    }
}
