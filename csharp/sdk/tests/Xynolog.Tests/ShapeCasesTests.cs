using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Serialization;
using Xynolog.Types;
using Xunit;
using static Xynolog.Serialization.Required;

namespace Xynolog.Tests;

// protocol/specs/src/client/shape-cases.json: the table every SDK's reading of a value runs. Each case's value is held to
// the schema it names, and its first fault is the one the case states, or none.
public sealed partial class TransportTests
{
    [Fact]
    public void ShapesRunTheSharedCases()
    {
        using var table = ReadSpec("client/shape-cases.json");
        var cases = table.RootElement.GetProperty("cases").EnumerateArray().ToArray();
        Assert.NotEmpty(cases);
        foreach (var row in cases)
        {
            var why = Text(row, "why");
            var schema = Text(row, "schema");
            var value = row.GetProperty("value");
            var expected = row.TryGetProperty("refused", out var refused) && refused.GetBoolean()
                ? At(Text(row, "member"), row.GetProperty("reason").Deserialize<FrameRefusalReason>())
                : null;
            var fault = FaultOf(schema, value, out _);
            Assert.True(fault == expected, why + ": " + value.GetRawText() + " as " + schema + " has the fault " + fault?.Said() + ", not " + expected?.Said());
        }
    }

    // Each case's text that its schema states is a code (x-xynolog-codes) is one of the codes CodeVocabularies gives the
    // vocabularies the keyword names, unless the case refuses it there.
    [Fact]
    public void ShapesHoldEachCodeToTheVocabulariesItsSchemaNames()
    {
        using var table = ReadSpec("client/shape-cases.json");
        var held = 0;
        foreach (var row in table.RootElement.GetProperty("cases").EnumerateArray())
        {
            var why = Text(row, "why");
            var value = row.GetProperty("value");
            var refusedAt = row.TryGetProperty("refused", out var refused) && refused.GetBoolean() ? Text(row, "member") : null;
            foreach (var (member, names) in CodedMembers(Text(row, "schema")))
            {
                var at = member.Length == 0
                    ? value
                    : value.ValueKind == JsonValueKind.Object && value.TryGetProperty(member, out var stated) ? stated : default;
                if (at.ValueKind != JsonValueKind.String)
                    continue;
                held++;
                var text = at.GetString() ?? throw new InvalidOperationException(why + ": the code is no text");
                var isCode = names.Any(name => CodeVocabularies.ByName[name].Contains(text));
                Assert.True(isCode != (refusedAt == member), why + ": " + text + " is a code of " + string.Join(", ", names) + ": " + isCode);
            }
        }
        Assert.True(held > 0, "no case's schema states x-xynolog-codes");
    }

    // What the schema of that name, its file under specs, states is a code (x-xynolog-codes): each vocabulary it names, by its
    // member, which is empty for the value itself.
    private static List<(string Member, string[] Names)> CodedMembers(string schema)
    {
        var file = Directory.EnumerateFiles(Path.Join(AppContext.BaseDirectory, "specs"), schema + ".json", SearchOption.AllDirectories).Single();
        using var stated = JsonDocument.Parse(File.ReadAllText(file));
        var members = new List<(string Member, JsonElement Schema)> { ("", stated.RootElement) };
        if (stated.RootElement.TryGetProperty("properties", out var properties))
            members.AddRange(properties.EnumerateObject().Select(property => (property.Name, property.Value)));
        return members
            .Where(m => m.Schema.ValueKind == JsonValueKind.Object && m.Schema.TryGetProperty("x-xynolog-codes", out _))
            .Select(m => (m.Member, m.Schema.GetProperty("x-xynolog-codes").EnumerateArray().Select(name => name.GetString() ?? throw new InvalidOperationException(schema + " names a vocabulary by no text")).ToArray()))
            .ToList();
    }
}
