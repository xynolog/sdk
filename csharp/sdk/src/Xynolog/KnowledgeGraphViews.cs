using System.Text.Json.Serialization;
using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog;

/// <summary>
/// The flat views of a knowledge graph's main resource: what it is connected to, what cites it, and the entity types of
/// the annotations on it, read off the graph the Librarian built rather than kept beside it. A citation is its linking
/// annotation: an annotation node with an <c>annotation-of</c> edge to the citing resource and a <c>cites</c> edge to the
/// main resource. A connection is any other edge out of the main resource, whatever its type. Both are told apart by the
/// edges' ends, never by a match on a free-form relationship type. Protocol's derive-views case table,
/// protocol/specs/src/librarian/derive-views-cases.json, holds the rule.
/// </summary>
public static class KnowledgeGraphViews
{
    /// <summary>The views of the main resource of a graph.</summary>
    /// <param name="graph">The graph the views are read off.</param>
    /// <param name="resource">Its main resource.</param>
    /// <param name="annotation">The focal annotation, whose entity types are no sibling's, where there is one.</param>
    public static GraphViews Derive(KnowledgeGraph graph, ResourceId resource, AnnotationId? annotation = null)
    {
        var main = resource.Value;
        var focal = annotation?.Value;
        // An edge names its ends as text, of either kind of node: the nodes are looked up by that text.
        var nodes = new Dictionary<string, KnowledgeGraphNodesItem>(StringComparer.Ordinal);
        foreach (var node in graph.Nodes) nodes[IdOf(node)] = node;
        // An annotation's id to the resource it is on, from every edge before any is read: a cites edge may come before
        // the annotation-of edge that places its annotation. A peer connection whose type happens to be named cites has
        // no entry here, which keeps both derivations structural.
        var annotationOf = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var edge in graph.Edges)
        {
            if (edge.Type == "annotation-of") annotationOf[edge.Source] = edge.Target;
        }

        var connections = new List<GraphConnection>();
        var citedBy = new List<GraphCiter>();
        var citing = new HashSet<string>(StringComparer.Ordinal);
        foreach (var edge in graph.Edges)
        {
            if (edge.Type == "cites" && edge.Target == main && annotationOf.TryGetValue(edge.Source, out var citer))
            {
                if (citing.Add(citer)) citedBy.Add(new GraphCiter { ResourceId = citer, ResourceName = NameOf(citer, nodes) });
            }
            else if (edge.Source == main)
            {
                connections.Add(new GraphConnection
                {
                    ResourceId = edge.Target,
                    ResourceName = NameOf(edge.Target, nodes),
                    EntityTypes = EntityTypesOf(nodes.GetValueOrDefault(edge.Target)),
                    Bidirectional = edge.Bidirectional ?? false,
                });
            }
        }

        var siblingEntityTypes = new List<string>();
        var stated = new HashSet<string>(StringComparer.Ordinal);
        foreach (var node in graph.Nodes)
        {
            if (node is KnowledgeGraphNodesItem.GraphAnnotationNode(var sibling) && sibling.Id.Value != focal &&
                annotationOf.GetValueOrDefault(sibling.Id.Value) == main)
            {
                foreach (var entityType in sibling.EntityTypes ?? [])
                {
                    if (stated.Add(entityType)) siblingEntityTypes.Add(entityType);
                }
            }
        }

        return new GraphViews { Connections = connections, CitedBy = citedBy, SiblingEntityTypes = siblingEntityTypes };
    }

    private static string IdOf(KnowledgeGraphNodesItem node) => node switch
    {
        KnowledgeGraphNodesItem.GraphResourceNode(var stated) => stated.Id.Value,
        KnowledgeGraphNodesItem.GraphAnnotationNode(var stated) => stated.Id.Value,
    };

    private static string NameOf(string id, Dictionary<string, KnowledgeGraphNodesItem> nodes) => nodes.GetValueOrDefault(id) switch
    {
        KnowledgeGraphNodesItem.GraphResourceNode(var stated) => stated.Label,
        KnowledgeGraphNodesItem.GraphAnnotationNode(var stated) => stated.Label,
        null => id,
    };

    private static IReadOnlyList<string> EntityTypesOf(KnowledgeGraphNodesItem? node) => node switch
    {
        KnowledgeGraphNodesItem.GraphResourceNode(var stated) => stated.EntityTypes ?? [],
        KnowledgeGraphNodesItem.GraphAnnotationNode(var stated) => stated.EntityTypes ?? [],
        null => [],
    };
}

/// <summary>The views of a knowledge graph's main resource, as <see cref="KnowledgeGraphViews.Derive"/> reads them.</summary>
public sealed record GraphViews
{
    /// <summary>One for each edge out of the main resource that is no citation, in the order of the edges.</summary>
    [JsonPropertyName("connections")] public required IReadOnlyList<GraphConnection> Connections { get; init; }

    /// <summary>One for each resource that cites the main resource, in the order of its first citation.</summary>
    [JsonPropertyName("citedBy")] public required IReadOnlyList<GraphCiter> CitedBy { get; init; }

    /// <summary>How many resources cite the main resource.</summary>
    [JsonPropertyName("citedByCount")] public int CitedByCount => CitedBy.Count;

    /// <summary>The entity types of the annotations on the main resource but the focal one, each once, in the order they
    /// are first stated.</summary>
    [JsonPropertyName("siblingEntityTypes")] public required IReadOnlyList<string> SiblingEntityTypes { get; init; }
}

/// <summary>An edge out of a knowledge graph's main resource that is no citation, to its target.</summary>
public sealed record GraphConnection
{
    /// <summary>The id of the edge's target.</summary>
    [JsonPropertyName("resourceId")] public required string ResourceId { get; init; }

    /// <summary>The target node's label, or its id where the graph has no node for it.</summary>
    [JsonPropertyName("resourceName")] public required string ResourceName { get; init; }

    /// <summary>The entity types of the target's node, none where it has no node or its node states none.</summary>
    [JsonPropertyName("entityTypes")] public required IReadOnlyList<string> EntityTypes { get; init; }

    /// <summary>The edge's flag, false where it states none.</summary>
    [JsonPropertyName("bidirectional")] public required bool Bidirectional { get; init; }
}

/// <summary>A resource that cites a knowledge graph's main resource.</summary>
public sealed record GraphCiter
{
    /// <summary>The citing resource's id.</summary>
    [JsonPropertyName("resourceId")] public required string ResourceId { get; init; }

    /// <summary>Its node's label, or its id where the graph has no node for it.</summary>
    [JsonPropertyName("resourceName")] public required string ResourceName { get; init; }
}
