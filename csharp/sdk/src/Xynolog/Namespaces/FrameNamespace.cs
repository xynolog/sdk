using Xynolog.Types;

namespace Xynolog.Namespaces;

/// <summary>The knowledge base's vocabulary: what kinds of things exist.</summary>
internal sealed class FrameNamespace : IFrameNamespace
{
    private readonly Bus wire;

    internal FrameNamespace(Bus wire) => this.wire = wire;

    /// <summary>Adds the entity type to the knowledge base's vocabulary.</summary>
    /// <returns>Whether the vocabulary changed: false for a type that was there.</returns>
    public async Task<bool> AddEntityTypeAsync(string type, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.FrameAddEntityType, new FrameAddEntityTypeCommand { Tag = type, Instrument = instrument }, cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response.Changed;

    /// <summary>Adds each entity type to the knowledge base's vocabulary, one after another. The first that fails ends it.</summary>
    /// <returns>The types that were new, in the order they were given.</returns>
    public async Task<IReadOnlyList<string>> AddEntityTypesAsync(IReadOnlyList<string> types, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default)
    {
        List<string> added = [];
        foreach (var type in types)
            if (await AddEntityTypeAsync(type, instrument, cancellation).ConfigureAwait(Spawning.Captures)) added.Add(type);
        return added;
    }

    /// <summary>Adds the tag schema to the knowledge base's vocabulary. One that differs from the one under its id replaces it.</summary>
    /// <returns>Whether the vocabulary changed: false for a schema equal to the one under its id.</returns>
    public async Task<bool> AddTagSchemaAsync(TagSchema schema, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.FrameAddTagSchema, new FrameAddTagSchemaCommand { Schema = schema, Instrument = instrument }, cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response.Changed;
}
