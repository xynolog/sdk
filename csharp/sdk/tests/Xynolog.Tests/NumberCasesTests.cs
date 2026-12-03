using System.Text.Json;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

// protocol/specs/src/json/number-cases.json: the text every SDK writes a `number` member as. Each case's `read` is read
// as a number member of a model, a prompt score's score and a word's position in a line of anchored text, and the model
// is written back: each number is written as the case's `written`, byte for byte. A NaN or an infinity has no text, and
// RFC 8785 refuses to write one: so does every writer of a number.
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
}
