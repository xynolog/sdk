using System.Text.Json;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

// protocol/specs/src/json/number-cases.json: the text every SDK writes a `number` member as. Each case's `read` is read
// as a number member of a model, a prompt score's score and a word's position in a line of anchored text, and the model
// is written back: each number is written as the case's `written`, byte for byte.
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
}
