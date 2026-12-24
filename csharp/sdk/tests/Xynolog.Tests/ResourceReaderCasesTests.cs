using System.Text.Json;
using Xynolog.Protocol;
using Xynolog.Resources;
using Xynolog.Types;
using Xunit;
using static Xynolog.Resources.ResourceReaders;
using static Xynolog.Serialization.Required;

namespace Xynolog.Tests;

// The readers of a resource's description, held to protocol/specs/src/resources/reader-cases.json, the table
// every SDK's readers run. Each resource is held to the table of what its schema requires before it is decoded:
// a refused case is refused there, for the fault it states, and its decoder refuses it too.
public sealed partial class TransportTests
{
    [Fact]
    public void ResourceReadersRunTheSharedCases()
    {
        var (one, several, none) = (0, 0, 0);
        var reasons = new SortedSet<FrameRefusalReason>();
        foreach (var row in ProtocolData.ResourcesReaderCases(ProtocolTree.Root).Cases)
        {
            switch (row)
            {
                case ResourcesReaderCasesCasesItem.Refused(var refused):
                    var fault = FaultOf("ResourceDescriptor", refused.Resource, out _);
                    Assert.NotNull(fault);
                    Assert.True(fault.Member == refused.Member, refused.Why + ": the fault is at " + fault.Member);
                    var reason = ResourceReaderReason(refused.Reason);
                    Assert.True(fault.Reason == reason, refused.Why + ": the fault " + fault.Reason);
                    reasons.Add(reason);
                    Assert.Throws<JsonException>(() => refused.Resource.Deserialize<ResourceDescriptor>());
                    break;
                case ResourcesReaderCasesCasesItem.Read(var read):
                    Assert.Null(FaultOf("ResourceDescriptor", read.Resource, out _));
                    var descriptor = Required<ResourceDescriptor>(read.Resource);
                    switch (descriptor.Representations)
                    {
                        case ResourceDescriptorRepresentations.Representation: one++; break;
                        case ResourceDescriptorRepresentations.List(var listed) when listed.Count == 0: none++; break;
                        case ResourceDescriptorRepresentations.List: several++; break;
                    }
                    var primary = PrimaryRepresentation(descriptor);
                    Assert.True(read.PrimaryRepresentation is { } representation
                        ? primary is not null && JsonElement.DeepEquals(representation, JsonSerializer.SerializeToElement(primary))
                        : primary is null, read.Why + ": the primary representation");
                    var mediaType = PrimaryMediaType(descriptor);
                    Assert.True(read.PrimaryMediaType == mediaType, read.Why + ": the primary media type is " + mediaType);
                    Assert.True(read.EntityTypes.SequenceEqual(ResourceEntityTypes(descriptor), StringComparer.Ordinal), read.Why + ": the entity types");
                    break;
            }
        }
        Assert.True(one > 0 && several > 0 && none > 0);
        Assert.True(reasons.SetEquals([FrameRefusalReason.Lacks, FrameRefusalReason.Malformed]), string.Join(", ", reasons));
    }

    // An application asks for a resource's display too, and this project sees what an application does not.
    [Fact]
    public void AnApplicationCanReadAResourcesDisplay()
    {
        Assert.True(typeof(ResourceReaders).IsPublic);
        Assert.All([nameof(PrimaryRepresentation), nameof(PrimaryMediaType)], reader => Assert.NotNull(typeof(ResourceReaders).GetMethod(reader)));
    }

    // The table's reason, a word of FrameRefusalReason, as the SDK's type of it.
    private static FrameRefusalReason ResourceReaderReason(ResourcesReaderCasesReason reason) =>
        JsonSerializer.SerializeToElement(reason).Deserialize<FrameRefusalReason>();
}
