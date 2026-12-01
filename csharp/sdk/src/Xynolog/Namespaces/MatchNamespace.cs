using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog.Namespaces;

/// <summary>Searching: for what a reference could refer to, and for resources by text.</summary>
internal sealed class MatchNamespace : IMatchNamespace
{
    private readonly Bus wire;
    private readonly LiveQueries live;
    private readonly EventBus bus;

    internal MatchNamespace(Bus wire, EventBus bus, LiveQueries live)
    {
        this.wire = wire;
        this.bus = bus;
        this.live = live;
    }

    /// <summary>A live query of the resources whose text matches the search, a page at a time: the page the filters name,
    /// and the service's own when they name none.</summary>
    public Cached<MatchResourcesResponse> Resources(string search, ResourceSearchFilters? filters = null) =>
        live.MatchedResources.Observe(new MatchResourcesRequest
        {
            Search = search,
            Limit = filters?.Limit,
            Offset = filters?.Offset,
            Archived = filters?.Archived,
            EntityType = filters?.EntityType,
        });

    /// <summary>Searches for the resources the reference could refer to, scored by its gathered context: as many as
    /// <see cref="OptionDefaults.MatchSearchLimit"/> unless the options say otherwise, and scored as the service decides unless they say how.</summary>
    public Running<MatchSearchResult> Search(ResourceId resourceId, AnnotationId referenceId, GatheredContext context,
        MatchSearchOptions? options = null)
    {
        var request = new MatchSearchRequest
        {
            ResourceId = resourceId,
            ReferenceId = referenceId,
            Context = context,
            Limit = options?.Limit ?? OptionDefaults.MatchSearchLimit,
            UseSemanticScoring = options?.UseSemanticScoring,
        };
        return new((_, cancellation) => wire.RequestAsync(BusOperations.MatchSearchRequested, request, cancellation: cancellation));
    }

    /// <summary>Asks, on this client's own bus, for a search of what a reference could refer to, its answer paired with the
    /// correlation id.</summary>
    public void RequestSearch(MatchSearchRequest input, string correlationId) =>
        bus.Emit(BusChannels.MatchSearchRequested, input, correlationId: correlationId);
}
