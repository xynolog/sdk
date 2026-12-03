using System.Text.Json;
using Xynolog.Types;
using Xunit;
using static Xynolog.Serialization.Required;

namespace Xynolog.Tests;

// protocol/specs/src/json/binary-cases.json: the text a Binary is held as in JSON. Each case's text is the data of a
// ResourceRepresentation read as the SDK reads one: a case with bytes is read as them, and one without is refused, its
// data malformed. Each case's bytes are written as its text.
public sealed partial class TransportTests
{
    [Fact]
    public void BinariesRunTheSharedCases()
    {
        using var table = ReadSpec("json/binary-cases.json");
        var cases = table.RootElement.GetProperty("cases").EnumerateArray().ToArray();
        Assert.NotEmpty(cases);
        foreach (var row in cases)
        {
            var why = Text(row, "why");
            var text = Text(row, "text");
            var value = JsonSerializer.SerializeToElement(new Dictionary<string, string> { ["data"] = text, ["contentType"] = "application/octet-stream" });
            var refused = row.GetProperty("bytes").ValueKind == JsonValueKind.Null;
            if (!TryRead<ResourceRepresentation>(value, out var representation, out var fault))
            {
                Assert.True(refused && fault == At("data", FrameRefusalReason.Malformed), why + ": " + JsonSerializer.Serialize(text) + " has the fault " + fault.Said());
                continue;
            }
            Assert.False(refused, why + ": " + JsonSerializer.Serialize(text) + " is read");
            var bytes = Convert.FromHexString(Text(row, "bytes").Replace(" ", "", StringComparison.Ordinal));
            Assert.True(representation.Data.Value.AsSpan().SequenceEqual(bytes), why + ": " + JsonSerializer.Serialize(text) + " is read as " + Convert.ToHexString(representation.Data.Value));
            var written = JsonSerializer.SerializeToElement(new ResourceRepresentation { Data = new Binary(bytes), ContentType = "application/octet-stream" }).GetProperty("data");
            Assert.True(written.ValueKind == JsonValueKind.String && written.GetString() == text, why + ": " + Convert.ToHexString(bytes) + " is written " + written.GetRawText());
        }
    }
}
