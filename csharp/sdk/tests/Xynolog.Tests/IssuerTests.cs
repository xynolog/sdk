using System.Net;
using System.Text.Json;
using System.Threading.Channels;
using Microsoft.Extensions.Time.Testing;
using Xynolog.Errors;
using Xynolog.Protocol;
using Xynolog.SignIn;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed class IssuerTests
{
    private static StoredSession Held() => new()
    {
        Access = new AccessToken("old"),
        Refresh = "refresh &+=",
        ClientId = SignInPolicy.ScriptClientId,
        TokenEndpoint = "https://issuer.example/token",
    };

    [Fact]
    public async Task RefreshUsesTheStoredIssuerAndKeepsAnUnrotatedRefreshToken()
    {
        using var handler = new Handler(async (request, cancellation) =>
        {
            Assert.Equal("https://issuer.example/token", request.RequestUri?.AbsoluteUri);
            Assert.Equal(HttpMethod.Post, request.Method);
            Assert.Null(request.Headers.Authorization);
            Assert.Equal("application/x-www-form-urlencoded", request.Content?.Headers.ContentType?.MediaType);
            var form = await (request.Content ?? throw new InvalidOperationException("No form")).ReadAsStringAsync(cancellation);
            Assert.Contains("refresh_token=refresh+%26%2B%3D", form, StringComparison.Ordinal);
            Assert.Contains("client_id=" + SignInPolicy.ScriptClientId, form, StringComparison.Ordinal);
            return Answer(200, "{\"access_token\":\"new\"}");
        });
        using var client = new HttpClient(handler);
        var kept = new MemorySignIn(Held());
        using (var issuer = new SignIn.Issuer(new TransportTiming(), client)) Assert.Equal("new", await issuer.RenewAsync(kept, "old"));
        Assert.Equal("refresh &+=", (await kept.HeldAsync())?.Refresh);
        using var form = new FormUrlEncodedContent(new Dictionary<string, string>
        { ["refresh_token"] = "refresh &+=", ["client_id"] = SignInPolicy.ScriptClientId });
        using var stillUsable = await client.PostAsync("https://issuer.example/token", form);
        Assert.Equal(HttpStatusCode.OK, stillUsable.StatusCode);
    }

    [Theory]
    [InlineData(400, "{}")]
    [InlineData(401, "{}")]
    [InlineData(404, "{}")]
    [InlineData(200, "{}")]
    [InlineData(200, "not JSON")]
    [InlineData(200, "{\"access_token\":\"new\",\"expires_in\":1e400}")]
    [InlineData(200, "{\"access_token\":\"new\",\"unread\":\"a\u0001b\"}")]
    [InlineData(200, "{\"access_token\":\"new\",\"refresh_token\":null}")]
    public async Task DefinitiveOrMalformedAnswersAreNotRetried(int status, string body)
    {
        var calls = 0;
        using var handler = new Handler((_, _) => { calls++; return Task.FromResult(Answer(status, body)); });
        using var client = new HttpClient(handler);
        using var issuer = new SignIn.Issuer(new TransportTiming(), client);
        var kept = new MemorySignIn(Held());
        var error = await Assert.ThrowsAsync<SignInError>(() => issuer.RenewAsync(kept, "old"));
        Assert.Equal("exchange", error.Code);
        Assert.Equal(status, error.Status);
        Assert.Equal(1, calls);
        Assert.Equal(Held(), await kept.HeldAsync());
    }

    [Fact]
    public async Task RefreshRetriesUseThePublicClockAndOwnedBudget()
    {
        var clock = new TestClock();
        var calls = 0;
        using var handler = new Handler((_, _) => { calls++; return Task.FromResult(Answer(503, "{}")); });
        using var client = new HttpClient(handler);
        using var issuer = new SignIn.Issuer(new TransportTiming(), client, clock, new ZeroRandom());
        var attempts = Timings.RefreshRetry.Attempts;
        double cap = Timings.RefreshRetry.InitialDelayMs;
        var renewal = issuer.RenewAsync(new MemorySignIn(Held()), "old");
        for (var attempt = 1; attempt < attempts; attempt++)
        {
            await clock.WaitForAsync(TimeSpan.FromMilliseconds(cap / 2));
            Assert.Equal(attempt, calls);
            clock.Advance(TimeSpan.FromMilliseconds(cap / 2));
            cap = Math.Min(cap * 2, Timings.RefreshRetry.MaxDelayMs);
        }
        await Assert.ThrowsAsync<SignInError>(() => renewal);
        Assert.Equal(attempts, calls);
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task CallerCancellationAndDisposalEndAnUnansweredGrant(bool dispose)
    {
        var entered = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        using var handler = new Handler(async (_, cancellation) =>
        {
            entered.SetResult();
            await Task.Delay(Timeout.InfiniteTimeSpan, cancellation);
            throw new InvalidOperationException("An infinite wait returned");
        });
        using var client = new HttpClient(handler);
        using var issuer = new SignIn.Issuer(new TransportTiming(), client);
        using var cancellation = new CancellationTokenSource();
        var renewal = issuer.RenewAsync(new MemorySignIn(Held()), "old", cancellation.Token);
        await entered.Task;
        if (dispose) issuer.Dispose(); else cancellation.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => renewal);
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task AnUnansweredGrantCanRetryAndRotateTheRefreshToken(bool timeout)
    {
        var clock = new TestClock();
        var calls = 0;
        using var handler = new Handler(async (_, cancellation) =>
        {
            if (++calls > 1) return Answer(200, "{\"access_token\":\"new\",\"refresh_token\":\"rotated\"}");
            if (timeout) await Task.Delay(Timeout.InfiniteTimeSpan, cancellation);
            throw new HttpRequestException("unreachable");
        });
        using var client = new HttpClient(handler);
        using var issuer = new SignIn.Issuer(new TransportTiming(), client, clock, new ZeroRandom());
        var kept = new MemorySignIn(Held());
        var renewal = issuer.RenewAsync(kept, "old");
        if (timeout)
        {
            var deadline = TimeSpan.FromMilliseconds(new TransportTiming().HttpRequestTimeoutMs);
            await clock.WaitForAsync(deadline);
            Assert.False(renewal.IsCompleted);
            clock.Advance(deadline);
        }
        var pause = TimeSpan.FromMilliseconds(Timings.RefreshRetry.InitialDelayMs / 2.0);
        await clock.WaitForAsync(pause);
        Assert.Equal(1, calls);
        clock.Advance(pause);
        Assert.Equal("new", await renewal);
        Assert.Equal("rotated", (await kept.HeldAsync())?.Refresh);
    }

    [Fact]
    public async Task HeadersWithoutABodyAreNoIssuerVerdict()
    {
        var clock = new TestClock();
        var calls = 0;
        using var unanswered = new HttpResponseMessage(HttpStatusCode.OK) { Content = new UnansweredContent() };
        using var handler = new Handler((_, _) => Task.FromResult(++calls == 1
            ? unanswered
            : Answer(200, "{\"access_token\":\"new\"}")));
        using var client = new HttpClient(handler);
        using var issuer = new SignIn.Issuer(new TransportTiming(), client, clock, new ZeroRandom());
        var renewal = issuer.RenewAsync(new MemorySignIn(Held()), "old");
        var deadline = TimeSpan.FromMilliseconds(new TransportTiming().HttpRequestTimeoutMs);
        await clock.WaitForAsync(deadline);
        clock.Advance(deadline);
        var pause = TimeSpan.FromMilliseconds(Timings.RefreshRetry.InitialDelayMs / 2.0);
        await clock.WaitForAsync(pause);
        clock.Advance(pause);
        Assert.Equal("new", await renewal);
        Assert.Equal(2, calls);
    }

    [Fact]
    public async Task AnIssuerRequestWaitsTheDeadlineItsCallerGave()
    {
        var clock = new TestClock();
        using var handler = new Handler(async (_, cancellation) =>
        {
            await Task.Delay(Timeout.InfiniteTimeSpan, cancellation);
            throw new InvalidOperationException("An infinite wait returned");
        });
        using var client = new HttpClient(handler);
        using var issuer = new SignIn.Issuer(new TransportTiming { HttpRequestTimeoutMs = 1000 }, client, clock);
        var asking = issuer.AnswerAsync("https://issuer.example/token");
        var deadline = TimeSpan.FromMilliseconds(1000);
        await clock.WaitForAsync(deadline);
        clock.Advance(deadline);
        var error = await Assert.ThrowsAsync<SignInError>(() => asking);
        Assert.Equal("The issuer did not answer within 1000 ms", error.Message);
    }

    private static HttpResponseMessage Answer(int status, string body) => new((HttpStatusCode)status) { Content = new StringContent(body) };
    private sealed class Handler(Func<HttpRequestMessage, CancellationToken, Task<HttpResponseMessage>> answer) : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken) => answer(request, cancellationToken);
    }
    private sealed class UnansweredContent : HttpContent
    {
        protected override async Task<Stream> CreateContentReadStreamAsync(CancellationToken cancellationToken)
        {
            await Task.Delay(Timeout.InfiniteTimeSpan, cancellationToken);
            throw new InvalidOperationException("An infinite wait returned");
        }
        protected override bool TryComputeLength(out long length) { length = 0; return false; }
        protected override Task SerializeToStreamAsync(Stream stream, TransportContext? context) => throw new InvalidOperationException("A cancellable read is required");
        protected override Task SerializeToStreamAsync(Stream stream, TransportContext? context, CancellationToken cancellationToken) => Task.Delay(Timeout.InfiniteTimeSpan, cancellationToken);
    }

}
