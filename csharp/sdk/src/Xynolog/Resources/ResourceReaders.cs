using Xynolog.Types;

namespace Xynolog.Resources;

/// <summary>Reads a resource's description (protocol/specs/src/resources/reader-cases.json): its representations are one
/// representation or a list of them, and nothing that reads a resource narrows that shape, or picks its display, by
/// hand.</summary>
public static class ResourceReaders
{
    /// <summary>A resource's primary representation: its display, the one whose <c>rel</c> says so, wherever it is
    /// listed. Null for a resource with none: no other stands in for it.</summary>
    public static Representation? PrimaryRepresentation(ResourceDescriptor resource) =>
        Representations(resource).FirstOrDefault(representation => representation.Rel == RepresentationRel.Display);

    /// <summary>A resource's representations, in the order it lists them.</summary>
    internal static IReadOnlyList<Representation> Representations(ResourceDescriptor resource) => resource.Representations switch
    {
        ResourceDescriptorRepresentations.Representation(var only) => [only],
        ResourceDescriptorRepresentations.List(var listed) => listed,
    };

    /// <summary>The media type of a resource's display, as it is stated. Null for a resource with none.</summary>
    public static string? PrimaryMediaType(ResourceDescriptor resource) => PrimaryRepresentation(resource)?.MediaType;

    /// <summary>The entity types a resource states, in the order it states them: none for a resource that states
    /// none.</summary>
    internal static IReadOnlyList<string> ResourceEntityTypes(ResourceDescriptor resource) => resource.EntityTypes is { } stated ? stated : [];
}
