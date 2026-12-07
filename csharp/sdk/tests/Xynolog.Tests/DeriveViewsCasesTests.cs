using System.Text.Json;
using Xynolog.Identifiers;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

// protocol/specs/src/librarian/derive-views-cases.json: the flat views read off a knowledge graph, so that one graph gives
// one set of connections, citations and sibling entity types in every language. Each case's views are compared as JSON
// with what is derived, never read into KnowledgeGraphViews, so a member Protocol adds is a difference here.
public sealed partial class TransportTests
{
    [Fact]
    public void KnowledgeGraphViewsRunTheSharedCases()
    {
        using var table = ReadSpec("librarian/derive-views-cases.json");
        var focused = false;
        var unfocused = false;
        foreach (var row in table.RootElement.GetProperty("cases").EnumerateArray())
        {
            AnnotationId? annotation = row.TryGetProperty("annotation", out var stated) ? stated.Deserialize<AnnotationId>() : null;
            focused |= annotation.HasValue;
            unfocused |= !annotation.HasValue;
            var views = KnowledgeGraphs.DeriveViews(Required<KnowledgeGraph>(row.GetProperty("graph")),
                row.GetProperty("resource").Deserialize<ResourceId>(), annotation);
            var derived = JsonSerializer.SerializeToElement(views);
            Assert.True(JsonElement.DeepEquals(row.GetProperty("views"), derived), Text(row, "why") + ": " + derived.GetRawText());
        }
        Assert.True(focused, "No case states a focal annotation");
        Assert.True(unfocused, "Every case states a focal annotation");
    }
}
