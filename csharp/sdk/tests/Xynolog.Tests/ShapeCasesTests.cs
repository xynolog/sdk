using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Protocol;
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
        var cases = ProtocolData.ClientShapeCases(ProtocolTree.Root).Cases;
        Assert.NotEmpty(cases);
        foreach (var row in cases)
        {
            (string why, string schema, JsonElement value, Fault? expected) = row switch
            {
                ClientShapeCasesCasesItem.ShapeAccepted accepted => (accepted.Value.Why, accepted.Value.Schema, accepted.Value.Value, null),
                ClientShapeCasesCasesItem.ShapeRefused refused => (refused.Value.Why, refused.Value.Schema, refused.Value.Value, At(refused.Value.Member, Reason(refused.Value.Reason))),
            };
            var fault = FaultOf(schema, value, out _);
            Assert.True(fault == expected, why + ": " + value.GetRawText() + " as " + schema + " has the fault " + fault?.Said() + ", not " + expected?.Said());
        }
    }

    // The table's reason, a word of FrameRefusalReason, as the SDK's type of it.
    private static FrameRefusalReason Reason(ClientShapeCasesFrameRefusalReason reason) =>
        JsonSerializer.SerializeToElement(reason).Deserialize<FrameRefusalReason>();

    // Each case's text that its schema states is a code (x-xynolog-codes) is one of the codes CodeVocabularies gives the
    // vocabularies the keyword names, unless the case refuses it there.
    [Fact]
    public void ShapesHoldEachCodeToTheVocabulariesItsSchemaNames()
    {
        var held = 0;
        foreach (var row in ProtocolData.ClientShapeCases(ProtocolTree.Root).Cases)
        {
            (string why, string schema, JsonElement value, string? refusedAt) = row switch
            {
                ClientShapeCasesCasesItem.ShapeAccepted accepted => (accepted.Value.Why, accepted.Value.Schema, accepted.Value.Value, null),
                ClientShapeCasesCasesItem.ShapeRefused refused => (refused.Value.Why, refused.Value.Schema, refused.Value.Value, refused.Value.Member),
            };
            foreach (var (member, names) in CodedMembers(schema))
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

    // What the schema of that name, the stem of its $id, states is a code (x-xynolog-codes): each vocabulary it names, by
    // its member, which is empty for the value itself.
    private static List<(string Member, string[] Names)> CodedMembers(string schema)
    {
        var stated = ProtocolData.Schema(ProtocolTree.Root, ProtocolData.SchemaIds.Single(id => id.EndsWith("/" + schema + ".json", StringComparison.Ordinal)));
        var members = new List<(string Member, JsonElement Schema)> { ("", stated) };
        if (stated.TryGetProperty("properties", out var properties))
            members.AddRange(properties.EnumerateObject().Select(property => (property.Name, property.Value)));
        return members
            .Where(m => m.Schema.ValueKind == JsonValueKind.Object && m.Schema.TryGetProperty("x-xynolog-codes", out _))
            .Select(m => (m.Member, m.Schema.GetProperty("x-xynolog-codes").EnumerateArray().Select(name => name.GetString() ?? throw new InvalidOperationException(schema + " names a vocabulary by no text")).ToArray()))
            .ToList();
    }
}
