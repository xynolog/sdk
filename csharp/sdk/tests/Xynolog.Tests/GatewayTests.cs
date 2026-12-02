using System.Collections.Concurrent;
using System.Net;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;
using Xynolog.Http;
using Xynolog.Errors;
using Xynolog.Session;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed class GatewayTests
{
    [Fact]
    public void EveryGatewayOriginCaseRuns()
    {
        using var table = JsonDocument.Parse(File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "specs/session/gateway-url-cases.json")));
        foreach (var row in table.RootElement.GetProperty("cases").EnumerateArray())
        {
            var endpoint = row.GetProperty("endpoint").Deserialize<HttpEndpoint>() ?? throw new InvalidOperationException("No endpoint");
            var refused = row.GetProperty("origin").ValueKind == JsonValueKind.Null;
            Assert.Equal(!refused, Gateway.IsValidHostname(endpoint.Host));
            if (refused) Assert.Throws<SignInError>(() => Gateway.Origin(endpoint));
            else Assert.Equal(row.GetProperty("origin").GetString(), Gateway.Origin(endpoint));
        }
    }

    [Theory]
    [InlineData(401)]
    [InlineData(429)]
    [InlineData(503)]
    public async Task AskingWhoATokenIsMakesExactlyOneRequestAndOpensNoStream(int status)
    {
        using var handler = new Handler(status);
        using var client = new HttpClient(handler);
        await Assert.ThrowsAsync<TransportError>(() => Gateway.GetCurrentUserAsync("https://gateway.example", "token", new TransportTiming(), client));
        Assert.Equal(1, handler.Calls);
    }

    // SocketsHttpHandler sends a request with no content again by itself, up to three times, when its connection closes
    // before any answer. The SDK's resends are the only ones (TRANSPORT-CONTRACT § Failures). Counted where a gateway on
    // a socket of its own receives them, through the SDK's own handler and through a caller's client whose connection a
    // first answer left open: a session's ask and a read the gateway never answers each reach it twice, and an agent's
    // naming request once (TRANSPORT-HTTP § An agent's sign-in).
    [Theory]
    [InlineData("a session's ask", false, 2)]
    [InlineData("a session's ask", true, 2)]
    [InlineData("a read", false, 2)]
    [InlineData("a read", true, 2)]
    [InlineData("an agent's naming request", false, 1)]
    [InlineData("an agent's naming request", true, 1)]
    public async Task ARequestTheGatewayNeverAnswersReachesItOnlyAsOftenAsTheSdkSendsIt(string request, bool callers, int sent)
    {
        using var gateway = new HangingUpGateway();
        using var client = new HttpClient(new SocketsHttpHandler { UseProxy = false });
        if (callers) (await client.GetAsync(gateway.Url + "/warm")).Dispose();
        var given = callers ? client : null;
        var timing = new TransportTiming();
        async Task Read()
        {
            using var transport = new HttpTransport(gateway.Url, "token", [], timing, httpClient: given);
            await transport.GetCurrentUserAsync();
        }
        Func<Task> asked = request switch
        {
            "a session's ask" => () => Gateway.SessionAskAsync(gateway.Url, "token", timing, given, TimeProvider.System, default),
            "a read" => Read,
            _ => () => Gateway.GetCurrentUserAsync(gateway.Url, "token", timing, given),
        };
        await Assert.ThrowsAsync<TransportError>(asked);
        Assert.Equal(sent, gateway.Sent("GET /api/users/me"));
    }

    /// <summary>A gateway on a socket of its own. It answers a request for /warm, and closes the connection of every
    /// other request unanswered once it has read its head, counting each by its method and path.</summary>
    private sealed class HangingUpGateway : IDisposable
    {
        private readonly TcpListener listener = new(IPAddress.Loopback, 0);
        private readonly CancellationTokenSource stopping = new();
        private readonly ConcurrentDictionary<string, int> sent = new();

        internal HangingUpGateway()
        {
            listener.Start();
            _ = AcceptAsync();
        }

        internal string Url => $"http://127.0.0.1:{((IPEndPoint)listener.LocalEndpoint).Port}";
        internal int Sent(string request) => sent.GetValueOrDefault(request);

        private async Task AcceptAsync()
        {
            try
            {
                while (true) _ = ServeAsync(await listener.AcceptSocketAsync(stopping.Token));
            }
            catch (OperationCanceledException) { }
            catch (SocketException) { }
        }

        private async Task ServeAsync(Socket connection)
        {
            using (connection)
            {
                var received = new List<byte>();
                var buffer = new byte[4096];
                try
                {
                    while (true)
                    {
                        int end;
                        while ((end = CollectionsMarshal.AsSpan(received).IndexOf("\r\n\r\n"u8)) < 0)
                        {
                            var read = await connection.ReceiveAsync(buffer, stopping.Token);
                            if (read == 0) return;
                            received.AddRange(buffer.AsSpan(0, read));
                        }
                        var line = Encoding.ASCII.GetString(CollectionsMarshal.AsSpan(received)[..end]).Split("\r\n")[0].Split(' ');
                        received.RemoveRange(0, end + 4);
                        if (line[1] != "/warm")
                        {
                            sent.AddOrUpdate(line[0] + " " + line[1], 1, (_, count) => count + 1);
                            return;
                        }
                        await connection.SendAsync("HTTP/1.1 200 OK\r\nContent-Length: 0\r\n\r\n"u8.ToArray(), stopping.Token);
                    }
                }
                catch (OperationCanceledException) { }
                catch (SocketException) { }
            }
        }

        public void Dispose()
        {
            stopping.Cancel();
            listener.Stop();
            stopping.Dispose();
        }
    }

    private sealed class Handler(int status) : HttpMessageHandler
    {
        internal int Calls { get; private set; }
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            Calls++;
            Assert.Equal("/api/users/me", request.RequestUri?.AbsolutePath);
            Assert.Equal("token", request.Headers.Authorization?.Parameter);
            return Task.FromResult(new HttpResponseMessage((HttpStatusCode)status) { Content = new StringContent("{}") });
        }
    }
}
