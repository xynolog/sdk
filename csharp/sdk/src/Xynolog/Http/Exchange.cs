using Xynolog.Protocol;
using Xynolog.Errors;
using System.Net.Http.Json;
using System.Text.Json;
using Xynolog.Identifiers;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog.Http;

/// <summary>The connection to a knowledge base's gateway: its bus stream, emits and requests, and the gateway's own
/// HTTP operations.</summary>
public sealed partial class HttpTransport
{
    /// <summary>Asks the gateway whether it is healthy.</summary>
    public Task<HealthResponse> HealthCheckAsync(CancellationToken cancellation = default) => AnswerAsync<HealthResponse>(GatewayRoute.GetHealth.Method, GatewayRoute.GetHealth.Path, cancellation: cancellation);
    /// <summary>Reads the gateway's status: its version, its features, and whom the credential authenticates
    /// as.</summary>
    public Task<StatusResponse> GetStatusAsync(CancellationToken cancellation = default) => AnswerAsync<StatusResponse>(GatewayRoute.GetStatus.Method, GatewayRoute.GetStatus.Path, cancellation: cancellation);
    /// <summary>Asks the gateway whom the transport's credential belongs to.</summary>
    public Task<UserResponse> GetCurrentUserAsync(CancellationToken cancellation = default) => AnswerAsync<UserResponse>(GatewayRoute.GetCurrentUser.Method, GatewayRoute.GetCurrentUser.Path, cancellation: cancellation);
    /// <summary>Reads, without a credential, the gateway's protected resource metadata, which names the authorization
    /// servers it trusts.</summary>
    public Task<ProtectedResourceMetadata> GetProtectedResourceMetadataAsync(CancellationToken cancellation = default) => AnswerAsync<ProtectedResourceMetadata>(GatewayRoute.GetProtectedResourceMetadata.Method, GatewayRoute.GetProtectedResourceMetadata.Path, authenticated: false, cancellation: cancellation);
    /// <summary>Asks the gateway for a media token, and gives the address made of it: the one that opens the file of
    /// <paramref name="resource"/> that has <paramref name="checksum"/>, for what is given an address and nothing else,
    /// such as an image, a media player or a download link. It is good for its <see cref="MediaUrl.ExpiresInSeconds"/>,
    /// counted from the call. Each call asks for a new one.</summary>
    public async Task<MediaUrl> GetMediaUrlAsync(ResourceId resource, string checksum, CancellationToken cancellation = default)
    {
        var minted = await AnswerAsync<MediaTokenResponse>(GatewayRoute.CreateMediaToken.Method, GatewayRoute.CreateMediaToken.Path,
            () => JsonContent.Create(new MediaTokenRequest { ResourceId = resource, Checksum = checksum }), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
        return new MediaUrl { Url = BaseUrl + HttpContentTransport.MediaPath(resource, checksum, minted.Token), ExpiresInSeconds = minted.ExpiresInSeconds };
    }

    internal async Task<T> AnswerAsync<T>(HttpMethod method, string path, Func<HttpContent>? content = null, bool authenticated = true, string? accept = null, CancellationToken cancellation = default, Resend resend = Resend.AsTheRuleSays) where T : class
    {
        using var response = await ExchangeAsync(method, path, content, authenticated, accept: accept, cancellation: cancellation, resend: resend).ConfigureAwait(Spawning.Captures);
        return await ReplyAsync<T>(response, path, cancellation).ConfigureAwait(Spawning.Captures);
    }

    /// <summary>The reply to <paramref name="path"/> as <typeparamref name="T"/>, held to the table before it is decoded,
    /// as every reply is (<see cref="Required.TryRead"/>): one with a fault is refused, naming the fault.</summary>
    internal async Task<T> ReplyAsync<T>(HttpResponseMessage response, string path, CancellationToken cancellation) where T : class
    {
        using var deadline = new CancellationTokenSource(TimeSpan.FromMilliseconds(timing.HttpRequestTimeoutMs), clock);
        using var linked = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token, lifetime.Token, cancellation);
        try
        {
            var reply = await ReceivedJson.ReadAsync(response.Content, linked.Token).ConfigureAwait(Spawning.Captures);
            return Required.TryRead<T>(reply, out var decoded, out var fault)
                ? decoded
                : throw Report(new TransportError(TransportErrorCode.Error, $"{path}: the reply is not a {typeof(T).Name}: {fault.Said()}", (int)response.StatusCode));
        }
        catch (OperationCanceledException) when (!cancellation.IsCancellationRequested)
        {
            throw Report(new TransportError(TransportErrorCode.Unavailable, path + ": response was not read"));
        }
        catch (JsonException error)
        {
            throw Report(new TransportError(TransportErrorCode.Error, error.Message, (int)response.StatusCode, error));
        }
    }

    /// <summary>The response to a request the gateway took. One it refused is reported, and thrown.</summary>
    internal async Task<HttpResponseMessage> ExchangeAsync(HttpMethod method, string path, Func<HttpContent>? content = null, bool authenticated = true, bool upload = false, bool keyed = false, string? accept = null, CancellationToken cancellation = default, Resend resend = Resend.AsTheRuleSays)
    {
        var (response, refused) = await ExchangedAsync(method, path, content, authenticated, upload, keyed, accept, cancellation, resend).ConfigureAwait(Spawning.Captures);
        if (refused is null) return response;
        response.Dispose();
        throw Report(refused.Failure);
    }

    /// <summary>What the gateway answered a request with, its refusal among it, which is not reported: some refusals are
    /// answers, and the caller reports one that is none. A request it did not answer is reported, and thrown.</summary>
    internal async Task<Exchanged> ExchangedAsync(HttpMethod method, string path, Func<HttpContent>? content = null, bool authenticated = true, bool upload = false, bool keyed = false, string? accept = null, CancellationToken cancellation = default, Resend resend = Resend.AsTheRuleSays)
    {
        var key = keyed ? Guid.NewGuid().ToString() : null;
        var repeatable = resend != Resend.Never && ProtocolFacts.RetryTransport(503, method.Method, keyed);
        var renewed = false;
        var sent = authenticated ? Token() : null;
        for (var attempt = 0; ; attempt++)
        {
            using var request = Request(method, path, sent);
            if (accept is not null) request.Headers.Accept.ParseAdd(accept);
            if (key is not null) request.Headers.Add(GatewayRequestHeader.IdempotencyKey, key);
            using var deadline = new CancellationTokenSource(upload ? Timeout.InfiniteTimeSpan : TimeSpan.FromMilliseconds(timing.HttpRequestTimeoutMs), clock);
            using var linked = CancellationTokenSource.CreateLinkedTokenSource(deadline.Token, lifetime.Token, cancellation);
            HttpResponseMessage response;
            try
            {
                request.Content = content?.Invoke();
                response = await SendAsync(request, linked.Token).ConfigureAwait(Spawning.Captures);
            }
            catch (Exception error) when (SourceFailure.In(error) is { } failed)
            {
                throw Report(new TransportError(TransportErrorCode.Error, path + ": " + failed.Message, inner: failed.InnerException));
            }
            catch (OperationCanceledException) when (!cancellation.IsCancellationRequested)
            {
                throw Report(new TransportError(TransportErrorCode.Unavailable, path + ": no response"));
            }
            catch (HttpRequestException) when (repeatable && attempt == 0 && !lifetime.IsCancellationRequested)
            {
                await Task.Delay(TimeSpan.FromMilliseconds(Timings.RequestRetryPauseMs), clock, cancellation).ConfigureAwait(Spawning.Captures);
                continue;
            }
            catch (HttpRequestException error)
            {
                throw Report(new TransportError(TransportErrorCode.Unavailable, error.Message, inner: error));
            }
            if (response.IsSuccessStatusCode) return new(response, null);
            var refused = await RefusedAsync(response, cancellation).ConfigureAwait(Spawning.Captures);
            if (refused.Failure.Code == TransportErrorCode.Unauthorized && !renewed && sent is not null)
            {
                renewed = true;
                if (await RenewAsync(sent, cancellation).ConfigureAwait(Spawning.Captures) is { } renewal)
                {
                    sent = renewal;
                    response.Dispose();
                    attempt--;
                    continue;
                }
            }
            if (resend == Resend.AsTheRuleSays && attempt == 0 && ProtocolFacts.RetryTransport((int)response.StatusCode, method.Method, keyed) && refused.Failure.Code != TransportErrorCode.Unauthorized)
            {
                var delay = Math.Max(RetryAfter(response), Timings.RequestRetryPauseMs);
                response.Dispose();
                using var waiting = CancellationTokenSource.CreateLinkedTokenSource(cancellation, lifetime.Token);
                try
                {
                    await Task.Delay(TimeSpan.FromMilliseconds(delay), clock, waiting.Token).ConfigureAwait(Spawning.Captures);
                }
                catch (OperationCanceledException) when (!cancellation.IsCancellationRequested)
                {
                    throw Report(new TransportError(TransportErrorCode.Error, path + ": the transport is closed"));
                }
                continue;
            }
            return new(response, refused);
        }
    }

    internal TransportError Report(TransportError error) { failures.Publish(error); return error; }
}

/// <summary>What a request was answered with: a response, and what it says where it is a refusal.</summary>
internal sealed record Exchanged(HttpResponseMessage Response, Refused? Refused);

/// <summary>A refusal of the gateway's: the failure it is, and its body.</summary>
internal sealed record Refused(TransportError Failure, string Body);

/// <summary>When a request is sent once more (contract/TRANSPORT-CONTRACT.md § Failures).</summary>
internal enum Resend
{
    /// <summary>Never: an agent's naming request.</summary>
    Never,
    /// <summary>Only when it got no answer, its connection failed or closed before any response came: a session's ask
    /// of who its token is, whose every answer is the gateway's word.</summary>
    Unanswered,
    /// <summary>When it got no answer, and when it was answered with a status the transport rule retries.</summary>
    AsTheRuleSays,
}
