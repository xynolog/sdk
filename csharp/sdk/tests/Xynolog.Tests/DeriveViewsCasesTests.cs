using System.Text.Json;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

// protocol/specs/src/librarian/derive-views-cases.json: the flat views read off a knowledge graph, so that one graph gives
// one set of connections, citations and sibling entity types in every language. Each case's views, as the table's own
// type of them, are compared as JSON with what is derived, never read into KnowledgeGraphViews, so a member Protocol adds
// is a difference here.
public sealed partial class TransportTests
{
    [Fact]
    public void KnowledgeGraphViewsRunTheSharedCases()
    {
        var focused = false;
        var unfocused = false;
        foreach (var row in ProtocolData.LibrarianDeriveViewsCases(ProtocolTree.Root).Cases)
        {
            AnnotationId? annotation = row.Annotation is { } stated ? AnnotationId.Parse(stated) : null;
            focused |= annotation.HasValue;
            unfocused |= !annotation.HasValue;
            var views = KnowledgeGraphs.DeriveViews(Required<KnowledgeGraph>(row.Graph), ResourceId.Parse(row.Resource), annotation);
            var derived = JsonSerializer.SerializeToElement(views);
            Assert.True(JsonElement.DeepEquals(JsonSerializer.SerializeToElement(row.Views), derived), row.Why + ": " + derived.GetRawText());
        }
        Assert.True(focused, "No case states a focal annotation");
        Assert.True(unfocused, "Every case states a focal annotation");
    }
}
