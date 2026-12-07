using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Protocol;
using Xunit;

namespace Xynolog.Tests;

public sealed class RetryTests
{
    [Fact]
    public void EverySdkRetryCaseRuns()
    {
        var table = ProtocolData.RetryCases(ProtocolTree.Root);
        foreach (var row in table.Rules)
        {
            (bool? Decided, bool Expected) outcome = row switch
            {
                // This rule belongs to the worker.
                RetryCasesRulesItem.Job job => (null, job.Value.Retries),
                RetryCasesRulesItem.Boot boot => (ProtocolFacts.RetryEmit(checked((int)boot.Value.Status)), boot.Value.Retries),
                RetryCasesRulesItem.Refresh refresh => (ProtocolFacts.RetryRefresh(Status(refresh.Value.Status)), refresh.Value.Retries),
                RetryCasesRulesItem.Transport transport => (
                    ProtocolFacts.RetryTransport(Status(transport.Value.Status), transport.Value.Method, transport.Value.Keyed ?? false),
                    transport.Value.Retries),
                RetryCasesRulesItem.Follow follow => (ProtocolFacts.RetryFollow(RequestFailureCode.Parse(follow.Value.Code)), follow.Value.Retries),
            };
            if (outcome.Decided is { } retries) Assert.Equal(outcome.Expected, retries);
        }

        foreach (var row in table.RetryAfter)
            Assert.Equal(row.Ms, ProtocolFacts.RetryAfterMilliseconds(row.Header));

        Assert.True(ProtocolFacts.RetryRefresh(502));
        Assert.True(ProtocolFacts.RetryRefresh(504));
    }

    private static int? Status(long? status) => status is { } code ? checked((int)code) : null;

    [Fact]
    public async Task ABudgetIsSpentOnItsDoublingBackoffAndItsLastFailureIsThrownAsItWas()
    {
        var clock = new TestClock();
        var policy = Timings.RefreshRetry;
        var failures = new List<TransportError>();
        var retrying = Retry.RetryWithBackoffAsync(policy, _ =>
        {
            failures.Add(Refused(503));
            return Task.FromException<string>(failures[^1]);
        }, _ => true, _ => null, clock, new ZeroRandom());
        var cap = TimeSpan.FromMilliseconds(policy.InitialDelayMs);
        for (var made = 1; made < policy.Attempts; made++)
        {
            await clock.WaitForAsync(cap / 2);
            Assert.Equal(made, failures.Count);
            clock.Advance(cap / 2);
            cap = cap * 2 < TimeSpan.FromMilliseconds(policy.MaxDelayMs) ? cap * 2 : TimeSpan.FromMilliseconds(policy.MaxDelayMs);
        }
        var thrown = await Assert.ThrowsAsync<TransportError>(() => retrying);
        Assert.Same(failures[^1], thrown);
        Assert.Equal(policy.Attempts, failures.Count);
    }

    [Fact]
    public async Task AFailureNotWorthAnotherAttemptIsThrownAtOnce()
    {
        var made = 0;
        var refused = Refused(400);
        var thrown = await Assert.ThrowsAsync<TransportError>(() => Retry.RetryWithBackoffAsync(Timings.RefreshRetry, _ =>
        {
            made++;
            return Task.FromException<string>(refused);
        }, _ => false, _ => null, new TestClock(), new ZeroRandom()));
        Assert.Same(refused, thrown);
        Assert.Equal(1, made);
    }

    [Fact]
    public async Task AFailureThatIsNoSdkErrorIsThrownAtOnce()
    {
        var made = 0;
        await Assert.ThrowsAsync<InvalidOperationException>(() => Retry.RetryWithBackoffAsync(Timings.RefreshRetry, _ =>
        {
            made++;
            return Task.FromException<string>(new InvalidOperationException("not the SDK's"));
        }, _ => true, _ => null, new TestClock(), new ZeroRandom()));
        Assert.Equal(1, made);
    }

    [Fact]
    public async Task AnAttemptThatSucceedsIsTheAnswer()
    {
        var clock = new TestClock();
        var policy = Timings.RefreshRetry;
        var made = 0;
        var answer = Retry.RetryWithBackoffAsync(policy, _ => ++made < 3 ? Task.FromException<string>(Refused(429)) : Task.FromResult("third time"),
            _ => true, _ => null, clock, new ZeroRandom());
        var cap = TimeSpan.FromMilliseconds(policy.InitialDelayMs);
        for (var waited = 0; waited < 2; waited++)
        {
            await clock.WaitForAsync(cap / 2);
            clock.Advance(cap / 2);
            cap *= 2;
        }
        Assert.Equal("third time", await answer);
        Assert.Equal(3, made);
    }

    [Fact]
    public async Task TheWaitAFailureStatesIsAFloorUnderTheBackoff()
    {
        var clock = new TestClock();
        var policy = Timings.RefreshRetry;
        var stated = TimeSpan.FromMilliseconds(policy.MaxDelayMs) * 2;
        var made = 0;
        var answer = Retry.RetryWithBackoffAsync(policy, _ => ++made == 1 ? Task.FromException<string>(Refused(429)) : Task.FromResult("answered"),
            _ => true, _ => stated, clock, new ZeroRandom());
        await clock.WaitForAsync(stated);
        clock.Advance(stated - TimeSpan.FromTicks(1));
        Assert.Equal(1, made);
        clock.Advance(TimeSpan.FromTicks(1));
        Assert.Equal("answered", await answer);
        Assert.Equal(2, made);
    }

    [Fact]
    public async Task CancellingGivesUpAWaitInProgress()
    {
        var clock = new TestClock();
        var policy = Timings.RefreshRetry;
        using var cancellation = new CancellationTokenSource();
        var made = 0;
        var retrying = Retry.RetryWithBackoffAsync(policy, _ =>
        {
            made++;
            return Task.FromException<string>(Refused(503));
        }, _ => true, _ => null, clock, new ZeroRandom(), cancellation.Token);
        await clock.WaitForAsync(TimeSpan.FromMilliseconds(policy.InitialDelayMs) / 2);
        await cancellation.CancelAsync();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => retrying);
        Assert.Equal(1, made);
    }

    private static TransportError Refused(int status) => new(TransportErrorCode.Of(status), "refused " + status, status);
}
