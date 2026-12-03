using System.Text.Json;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

// protocol/specs/src/json/number-cases.json: the text every SDK writes a number a payload holds as, whether or not it
// reads it. Each case's `read` is read as a number member of a model, a prompt score's score and a word's position in a
// line of anchored text, and the model is written back. It is read again as a member no type names: of a frame's
// payload, at its top and within a list, the frame read as the transport reads one and its payload emitted, and of an
// open model's other members, the model written back. Each number is written as the case's `written`, byte for byte. A
// NaN or an infinity has no text, and RFC 8785 refuses to write one: so does every writer of a number.
public sealed partial class TransportTests
{
    [Fact]
    public void NumbersRunTheSharedCases()
    {
        using var table = ReadSpec("json/number-cases.json");
        var cases = table.RootElement.GetProperty("cases").EnumerateArray().ToArray();
        Assert.NotEmpty(cases);
        foreach (var row in cases)
        {
            var why = Text(row, "why");
            var read = Text(row, "read");
            var written = Text(row, "written");
            var score = JsonSerializer.Serialize(JsonSerializer.Deserialize<LibrarianPromptScore>("{\"candidate\":0,\"score\":" + read + "}"));
            Assert.True(score == "{\"candidate\":0,\"score\":" + written + "}", why + ": " + read + " as a score is written " + score);
            var line = JsonSerializer.Serialize(JsonSerializer.Deserialize<AnchoredTextExtractedEntryLinesItem>("{\"p\":1,\"y\":0,\"h\":0,\"words\":[[" + read + ",0,0,1]]}"));
            Assert.True(line == "{\"p\":1,\"y\":0,\"h\":0,\"words\":[[" + written + ",0,0,1]]}", why + ": " + read + " as a word's position is written " + line);
        }
    }

    [Fact]
    public async Task NumbersAPayloadCarriesRunTheSharedCases()
    {
        using var table = ReadSpec("json/number-cases.json");
        var cases = table.RootElement.GetProperty("cases").EnumerateArray().ToArray();
        Assert.NotEmpty(cases);
        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        foreach (var row in cases)
        {
            var why = Text(row, "why");
            var read = Text(row, "read");
            var written = Text(row, "written");
            var frame = JsonSerializer.Deserialize<BusFrame>("{\"channel\":\"browse:click\",\"payload\":{\"carried\":" + read + ",\"within\":[" + read + "]}}")
                ?? throw new InvalidOperationException("A frame is null.");
            await transport.EmitAsync(frame.Channel, frame.Payload, cancellation: deadline.Token);
            var sent = (await server.Emits.Reader.ReadAsync(deadline.Token)).Body.GetProperty("payload").GetRawText();
            Assert.True(sent == "{\"carried\":" + written + ",\"within\":[" + written + "]}", why + ": " + read + " carried in an emitted payload is sent " + sent);
            var agent = JsonSerializer.Serialize(JsonSerializer.Deserialize<AgentSoftware>("{\"@type\":\"Software\",\"carried\":" + read + "}"));
            Assert.True(agent == "{\"@type\":\"Software\",\"carried\":" + written + "}", why + ": " + read + " among an open model's other members is written " + agent);
        }
    }

    [Theory]
    [InlineData(double.NaN)]
    [InlineData(double.PositiveInfinity)]
    [InlineData(double.NegativeInfinity)]
    public async Task ANumberWithNoFiniteValueIsRefusedWhereverItIsWritten(double value)
    {
        var progress = new JobReportProgressCommand
        {
            ResourceId = ResourceId.Parse("res-1"),
            JobId = JobId.Parse("job-1"),
            JobType = JobType.Mark,
            Percentage = 50,
            Progress = new JobProgress { Percentage = value },
        };

        using var server = new Handler();
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client);
        var emitted = await Assert.ThrowsAsync<JsonException>(() => new Bus(transport, new ClientTiming()).EmitAsync(BusChannels.JobReportProgress, progress));
        Assert.Contains("is no JSON number", emitted.Message);
        Assert.False(server.Emits.Reader.TryPeek(out _));

        using var bus = new EventBus();
        Assert.Contains("is no JSON number", Assert.Throws<JsonException>(() => bus.Emit(BusChannels.JobReportProgress, progress)).Message);

        // An open payload's members are JsonElements, which hold JSON text: a double becomes one only by being written,
        // which refuses it.
        Assert.ThrowsAny<ArgumentException>(() => JsonSerializer.SerializeToElement(value));
    }

    // A local signal returns nothing (client/surface.json), so a payload with no finite number fails in the caller's own
    // call and is never published: the first frame heard is the finite click after it.
    [Theory]
    [InlineData(double.NaN)]
    [InlineData(double.PositiveInfinity)]
    [InlineData(double.NegativeInfinity)]
    public async Task ASignalWithNoFiniteNumberThrowsAndPublishesNothing(double value)
    {
        static AnchorRect Rect(double x) => new() { X = x, Y = 0, Width = 1, Height = 1, Top = 0, Right = 1, Bottom = 1, Left = 0 };
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        using var listening = client.Bus.Listen([BusChannels.BrowseClick.Name]);
        var annotation = AnnotationId.Parse("ann-1");

        Assert.Contains("is no JSON number", Assert.Throws<JsonException>(() => client.Browse.Click(annotation, Rect(value))).Message);
        client.Browse.Click(annotation, Rect(1));

        var frame = Assert.IsType<ReceivedBusFrame>(await listening.Reader.ReadAsync(deadline.Token)).Frame;
        Assert.Equal(1d, frame.Payload.GetProperty("anchorRect").GetProperty("x").GetDouble());
        Assert.False(listening.Reader.TryPeek(out _));
        Assert.False(server.Emits.Reader.TryPeek(out _));
    }
}
