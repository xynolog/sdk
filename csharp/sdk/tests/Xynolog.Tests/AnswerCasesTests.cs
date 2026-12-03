using System.Diagnostics;
using System.Reflection;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xunit;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Types;

namespace Xynolog.Tests;

/// <summary>
/// The wire's answer, held to protocol/specs/src/bus/answer-cases.json: the table every SDK's <c>answer</c> runs. Each
/// case's frame is read as its operation's request channel's with <see cref="Bus.Heard{T}"/>, and answered with a
/// handler that does what the case's <c>handled</c> says; what the answer emits is held to its <c>sends</c>.
/// </summary>
public sealed class AnswerCasesTests
{
    private static JsonDocument ReadCases() =>
        JsonDocument.Parse(File.ReadAllText(Path.Join(AppContext.BaseDirectory, "specs", "bus/answer-cases.json")));

    public static TheoryData<string> AnswerCases()
    {
        using var table = ReadCases();
        var cases = new TheoryData<string>();
        foreach (var row in table.RootElement.GetProperty("cases").EnumerateArray()) cases.Add(Text(row, "why"));
        return cases;
    }

    [Theory]
    [MemberData(nameof(AnswerCases))]
    public async Task AnswerSendsWhatTheCaseSays(string why)
    {
        using var table = ReadCases();
        var stated = table.RootElement.GetProperty("cases").EnumerateArray().Single(row => Text(row, "why") == why).Clone();
        var operationName = Text(stated, "operation");
        var operation = typeof(BusOperations).GetProperties(BindingFlags.Public | BindingFlags.Static)
            .Single(property => property.PropertyType.IsGenericType
                && property.PropertyType.GetGenericTypeDefinition() == typeof(BusOperation<,,>) && RequestName(property) == operationName);
        var answer = typeof(AnswerCasesTests).GetMethod(nameof(AnswerAsync), BindingFlags.NonPublic | BindingFlags.Static)
            ?.MakeGenericMethod(operation.PropertyType.GetGenericArguments())
            ?? throw new InvalidOperationException("No AnswerAsync to run the case with.");
        var sent = await (Task<JsonElement?>)(answer.Invoke(null, [operation.GetValue(null), stated])
            ?? throw new InvalidOperationException("AnswerAsync gave no task."));

        var sends = stated.GetProperty("sends");
        if (sends.ValueKind == JsonValueKind.Null)
        {
            Assert.Null(sent);
            return;
        }
        var body = Assert.NotNull(sent);
        Assert.Equal(Text(sends, "channel"), Text(body, "channel"));
        Assert.Equal(CorrelationId(sends), CorrelationId(body));
        Assert.True(JsonNode.DeepEquals(JsonNode.Parse(sends.GetProperty("payload").GetRawText()), JsonNode.Parse(body.GetProperty("payload").GetRawText())),
            "sent " + body.GetProperty("payload").GetRawText() + ", the case says " + sends.GetProperty("payload").GetRawText());
    }

    [Fact]
    public async Task TheHandlerRunsInTheTraceTheRequestWasDeliveredIn()
    {
        var operation = BusOperations.GatherLimitsRequested;
        var delivered = new ActivityContext(ActivityTraceId.CreateRandom(), ActivitySpanId.CreateRandom(), ActivityTraceFlags.Recorded);
        var carried = new ReceivedBusFrame(new BusFrame
        {
            Channel = operation.Request.Name,
            CorrelationId = "c-1",
            Payload = JsonSerializer.SerializeToElement(new { }),
        }, delivered);
        using var server = new TransportTests.Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: http);
        var wire = new Bus(transport, new ClientTiming());
        ActivityTraceId? handledIn = null;
        await wire.AnswerAsync(operation, Bus.Heard(operation.Request, carried), request =>
        {
            handledIn = Activity.Current?.TraceId;
            return Task.FromResult(new InferenceLimitsResult { Response = new InferenceLimitsResultResponse { Limits = [] } });
        });
        Assert.Equal(delivered.TraceId, handledIn);
        Assert.True(server.EmitTraces.Reader.TryRead(out var traceparent));
        Assert.NotNull(traceparent);
        Assert.Equal(delivered.TraceId.ToHexString(), traceparent.Split('-')[1]);
    }

    [Fact]
    public async Task TheCallersOwnCancellationIsThrownAgainAndNothingIsSent()
    {
        var operation = BusOperations.GatherLimitsRequested;
        using var server = new TransportTests.Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: http);
        var wire = new Bus(transport, new ClientTiming());
        using var cancelled = new CancellationTokenSource();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => wire.AnswerAsync(operation, Bus.Heard(operation.Request, Request(operation)),
            request =>
            {
                cancelled.Cancel();
                cancelled.Token.ThrowIfCancellationRequested();
                throw new InvalidOperationException("The handler went on past its cancellation.");
            }, cancelled.Token));
        Assert.False(server.Emits.Reader.TryRead(out _));
    }

    [Fact]
    public async Task ACancellationThatIsNotTheCallersIsAnsweredAsAFailure()
    {
        var operation = BusOperations.GatherLimitsRequested;
        using var server = new TransportTests.Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: http);
        var wire = new Bus(transport, new ClientTiming());
        await wire.AnswerAsync(operation, Bus.Heard(operation.Request, Request(operation)),
            request => throw new OperationCanceledException("the engine gave up"));
        Assert.True(server.Emits.Reader.TryRead(out var emitted));
        Assert.Equal(operation.Failure.Name, Text(emitted.Body, "channel"));
        Assert.Equal("""{"message":"the engine gave up"}""", emitted.Body.GetProperty("payload").GetRawText());
    }

    private static ReceivedBusFrame Request<TRequest, TResult, TFailure>(BusOperation<TRequest, TResult, TFailure> operation)
        where TRequest : class where TResult : class where TFailure : class =>
        new(new BusFrame { Channel = operation.Request.Name, CorrelationId = "c-1", Payload = JsonSerializer.SerializeToElement(new { }) }, default);

    /// <summary>Answers the case's frame, read as <paramref name="operation"/>'s request, as its <c>handled</c> says;
    /// what the answer emitted, or null when it emitted nothing.</summary>
    private static async Task<JsonElement?> AnswerAsync<TRequest, TResult, TFailure>(
        BusOperation<TRequest, TResult, TFailure> operation, JsonElement stated)
        where TRequest : class where TResult : class where TFailure : class
    {
        var frame = stated.GetProperty("frame");
        var carried = new ReceivedBusFrame(new BusFrame
        {
            Channel = Text(frame, "channel"),
            CorrelationId = CorrelationId(frame),
            Payload = frame.GetProperty("payload"),
        }, default);
        using var server = new TransportTests.Handler();
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: http);
        var wire = new Bus(transport, new ClientTiming());
        await wire.AnswerAsync(operation, Bus.Heard(operation.Request, carried), request => Handled<TRequest, TResult>(stated));
        if (!server.Emits.Reader.TryRead(out var emitted)) return null;
        Assert.False(server.Emits.Reader.TryRead(out _));
        return emitted.Body;
    }

    /// <summary>What the case's handler does when it is handed the request: answers, fails with a CommandError, or
    /// throws an exception of its own; a case that states none fails if it is handed one.</summary>
    private static Task<TResult> Handled<TRequest, TResult>(JsonElement stated) where TResult : class
    {
        if (!stated.TryGetProperty("handled", out var handled)) throw new Xunit.Sdk.XunitException("A refused request was handed to the handler.");
        var (does, what) = Assert.Single(handled.EnumerateObject().Select(member => (member.Name, member.Value)));
        return does switch
        {
            "answers" => Task.FromResult(Bus.Decoded<TResult>("the case's answer", what)),
            "fails" => throw new CommandFailure(Bus.Decoded<CommandError>("the case's failure", what)),
            "raises" => throw new InvalidOperationException(what.GetString() ?? throw new InvalidOperationException("raises is not a text.")),
            _ => throw new InvalidOperationException("A handler that " + does + " is none the table states."),
        };
    }

    private static string RequestName(PropertyInfo property)
    {
        var operation = property.GetValue(null) ?? throw new InvalidOperationException(property.Name + " is null.");
        var request = operation.GetType().GetProperty("Request")?.GetValue(operation) ?? throw new InvalidOperationException(property.Name + " has no request.");
        return request.GetType().GetProperty("Name")?.GetValue(request) as string ?? throw new InvalidOperationException(property.Name + "'s request has no name.");
    }

    private static string? CorrelationId(JsonElement element) =>
        element.TryGetProperty("correlationId", out var value) && value.ValueKind != JsonValueKind.Null ? value.GetString() : null;

    private static string Text(JsonElement element, string member) =>
        element.GetProperty(member).GetString() ?? throw new InvalidOperationException(member + " is not a text.");
}
