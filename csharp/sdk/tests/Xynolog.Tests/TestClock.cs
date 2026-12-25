using System.Collections.Concurrent;
using System.Threading.Channels;
using Microsoft.Extensions.Time.Testing;

namespace Xynolog.Tests;

internal sealed class TestClock : TimeProvider
{
    private readonly FakeTimeProvider fake = new(DateTimeOffset.FromUnixTimeSeconds(2000000000));
    private readonly Channel<TimeSpan> timers = Channel.CreateUnbounded<TimeSpan>();
    private readonly ConcurrentDictionary<object, TimeSpan> undisposed = new();
    private readonly Channel<TimeSpan> disposals = Channel.CreateUnbounded<TimeSpan>();
    public override DateTimeOffset GetUtcNow() => fake.GetUtcNow();
    public override long GetTimestamp() => fake.GetTimestamp();
    public override long TimestampFrequency => fake.TimestampFrequency;
    public override ITimer CreateTimer(TimerCallback callback, object? state, TimeSpan dueTime, TimeSpan period)
    {
        var key = new object();
        undisposed[key] = dueTime;
        var timer = new Timer(fake.CreateTimer(callback, state, dueTime, period), () =>
        {
            undisposed.TryRemove(key, out _);
            disposals.Writer.TryWrite(dueTime);
        });
        timers.Writer.TryWrite(dueTime);
        return timer;
    }
    internal void Advance(TimeSpan elapsed) => fake.Advance(elapsed);
    internal async Task WaitForAsync(TimeSpan due)
    {
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        while (await timers.Reader.ReadAsync(deadline.Token) != due) { }
    }
    /// <summary>Returns once every timer that was made to wait for just <paramref name="due"/> is disposed.</summary>
    internal async Task WaitForNoneAsync(TimeSpan due)
    {
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        while (undisposed.Values.Contains(due)) await disposals.Reader.ReadAsync(deadline.Token);
    }

    private sealed class Timer(ITimer timer, Action disposed) : ITimer
    {
        public bool Change(TimeSpan dueTime, TimeSpan period) => timer.Change(dueTime, period);
        public void Dispose()
        {
            timer.Dispose();
            disposed();
        }
        public async ValueTask DisposeAsync()
        {
            await timer.DisposeAsync();
            disposed();
        }
    }
}
