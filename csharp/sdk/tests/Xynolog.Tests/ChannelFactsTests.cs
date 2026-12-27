using System.Text.Json;
using Xunit;

namespace Xynolog.Tests;

/// <summary>What the SDK says of each channel, held to protocol/specs/src/bus/registry.json.</summary>
public sealed class ChannelFactsTests
{
    private static readonly BusRegistryTable Registry = ProtocolData.BusRegistry(ProtocolTree.Root);
    private static readonly IReadOnlyList<string> NoStamps = [];
    private static readonly string[] Replies = [.. Registry.Operations.SelectMany(operation => new[] { operation.Result, operation.Failure })];

    [Fact]
    public void EachChannelsFactsAreTheRegistrys()
    {
        using var schemas = JsonDocument.Parse(SchemaTexts.ServiceSchemas);
        var definitions = schemas.RootElement.GetProperty("definitions");
        var stamped = false;
        Assert.Equal(Registry.Channels.Select(BusRegistryTests.Channel).Order(StringComparer.Ordinal),
            BusChannels.ChannelFacts.Keys.Order(StringComparer.Ordinal));
        foreach (var row in Registry.Channels)
        {
            var channel = BusRegistryTests.Channel(row);
            var (shape, validate, component) = Payload(row);
            var inProcess = Registry.InProcess.Channels.Contains(channel);
            var expected = new ChannelFacts
            {
                Shape = shape,
                Validate = validate,
                Kind = Registry.Kind.Command.Contains(channel) ? ChannelKind.Command
                    : Registry.Kind.Event.Contains(channel) ? ChannelKind.Event : null,
                Audience = Registry.Audience.Everyone.Contains(channel) ? ChannelAudience.Everyone
                    : Registry.Audience.Scoped.Contains(channel) ? ChannelAudience.Scoped
                    : Registry.Audience.Declared.Contains(channel) ? ChannelAudience.Declared : null,
                Effect = Registry.Effect.Writes.Contains(channel) ? ChannelEffect.Writes
                    : Registry.Effect.Reads.Contains(channel) ? ChannelEffect.Reads : null,
                InProcess = inProcess,
                MayEmit = Emitter(channel, inProcess),
                Instrument = Registry.Instrument.Takes.Contains(channel),
                Delivery = inProcess ? null
                    : Replies.Contains(channel) ? ChannelDelivery.Correlated
                    : row is BusRegistryChannelsItem.StoredEvent && Registry.Audience.Scoped.Contains(channel) ? ChannelDelivery.Positioned
                    : ChannelDelivery.Passing,
                Stamps = NoStamps,
            };
            var stated = BusChannels.ChannelFacts[channel];
            Assert.Equal((channel, expected), (channel, stated with { Stamps = NoStamps }));
            var stamps = component is null ? [] : Stamps(definitions.GetProperty(component), definitions).Distinct().Order(StringComparer.Ordinal).ToArray();
            Assert.Equal([channel, .. stamps], [channel, .. stated.Stamps]);
            stamped |= stamps.Contains(Registry.Stamps.Emitter);
        }
        Assert.True(stamped, "no channel's payload declares who emitted it: no schema was read");
    }

    [Fact]
    public void EachSetOfChannelsIsTheRegistrysInItsOrder()
    {
        var channels = Registry.ChannelOrder.EventMap;
        var scoped = channels.Where(Registry.Audience.Scoped.Contains).ToArray();
        var bridged = channels.Where(channel => Registry.Audience.Everyone.Contains(channel) || Replies.Contains(channel)).ToArray();
        Assert.NotEmpty(scoped);
        Assert.NotEmpty(bridged);
        Assert.Equal(scoped, BusChannels.Scoped);
        Assert.Equal(bridged, BusRegistry.BridgedChannels);
    }

    /// <summary>What the payload of the channel <paramref name="row"/> states is, what an emit on it is validated against,
    /// and the component a frame of it is read as, where it is one.</summary>
    private static (ChannelShape Shape, string? Validate, string? Component) Payload(BusRegistryChannelsItem row) => row switch
    {
        BusRegistryChannelsItem.Schema { Value: var schema } => (new ChannelShape.Schema(schema.Schema), schema.Validate, schema.Schema),
        BusRegistryChannelsItem.Envelope { Value: var envelope } => (new ChannelShape.Envelope(envelope.Schema), envelope.Validate, null),
        BusRegistryChannelsItem.StoredEvent { Value: var stored } => (
            new ChannelShape.StoredEvent(stored.Payload, stored.Enriched is true, new RecordStream(
                stored.Stream.Kind switch
                {
                    BusRegistryKind.Resource => RecordStreamKind.Resource,
                    BusRegistryKind.Vocabulary => RecordStreamKind.Vocabulary,
                    BusRegistryKind.Principal => RecordStreamKind.Principal,
                    BusRegistryKind.Conversation => RecordStreamKind.Conversation,
                }, stored.Stream.NamedBy)),
            stored.Validate, stored.Enriched is true ? "EnrichedResourceEvent" : "StoredEventResponse"),
        BusRegistryChannelsItem.Void { Value: var none } => (new ChannelShape.Void(), none.Validate, null),
        BusRegistryChannelsItem.Empty { Value: var empty } => (new ChannelShape.Empty(), empty.Validate, null),
    };

    /// <summary>Who the registry lets emit <paramref name="channel"/>: whom mayEmit names, the role that answers for a
    /// reply no role lists, and nobody for one that never leaves a process.</summary>
    private static MayEmit Emitter(string channel, bool inProcess)
    {
        var stated = Registry.MayEmit;
        if (stated.Anyone.Contains(channel)) return new MayEmit.Anyone();
        if (stated.Nobody.Contains(channel) || inProcess) return new MayEmit.Nobody();
        var listed = stated.Roles.SingleOrDefault(role => role.Channels.Contains(channel));
        if (listed is not null) return new MayEmit.Role(listed.Role);
        Assert.Contains(channel, Replies);
        return new MayEmit.Role(stated.Replies);
    }

    /// <summary>The stamps <paramref name="schema"/> declares: its properties whose names begin <c>_</c>, and those of each
    /// schema it refers to or is composed of.</summary>
    private static IEnumerable<string> Stamps(JsonElement schema, JsonElement definitions)
    {
        const string definition = "#/definitions/";
        if (schema.TryGetProperty("$ref", out var reference))
        {
            var named = reference.GetString() ?? throw new InvalidOperationException("a $ref is no text");
            Assert.StartsWith(definition, named, StringComparison.Ordinal);
            return Stamps(definitions.GetProperty(named[definition.Length..]), definitions);
        }
        var own = schema.TryGetProperty("properties", out var properties)
            ? properties.EnumerateObject().Select(property => property.Name).Where(name => name.StartsWith('_'))
            : [];
        var parts = new[] { "allOf", "anyOf", "oneOf" }
            .SelectMany(composed => schema.TryGetProperty(composed, out var schemas) ? schemas.EnumerateArray().ToArray() : []);
        return own.Concat(parts.SelectMany(part => Stamps(part, definitions)));
    }
}
