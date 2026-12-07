using Xynolog.Protocol;
using Xunit;

namespace Xynolog.Tests;

/// <summary>What the bus's registry gives beside its channels, held to protocol/specs/src/bus/registry.json.</summary>
public sealed class BusRegistryTests
{
    private static readonly BusRegistryTable Registry = ProtocolData.BusRegistry(ProtocolTree.Root);

    /// <summary>The channel a row of the registry's channels names, whatever its shape.</summary>
    internal static string Channel(BusRegistryChannelsItem row) => row switch
    {
        BusRegistryChannelsItem.Schema schema => schema.Value.Channel,
        BusRegistryChannelsItem.Envelope envelope => envelope.Value.Channel,
        BusRegistryChannelsItem.StoredEvent stored => stored.Value.Channel,
        BusRegistryChannelsItem.Void none => none.Value.Channel,
        BusRegistryChannelsItem.Empty empty => empty.Value.Channel,
    };

    [Fact]
    public void EachOperationsRepliesAreItsResultAndItsFailure()
    {
        var operations = Registry.Operations;
        Assert.NotEmpty(operations);
        foreach (var operation in operations)
            Assert.Equal([operation.Result, operation.Failure], BusRegistry.ReplyChannelsFor(operation.Request));
    }

    [Fact]
    public void RepliesAreNamedOnceInTheOrderAskedAndAChannelThatIsNoRequestHasNone()
    {
        var operations = Registry.Operations;
        var (first, second) = (operations[0], operations[1]);
        var requests = operations.Select(operation => operation.Request).ToHashSet(StringComparer.Ordinal);
        var unasked = Registry.Channels.Select(Channel).First(channel => !requests.Contains(channel));
        Assert.Equal([first.Result, first.Failure, second.Result, second.Failure],
            BusRegistry.ReplyChannelsFor(first.Request, second.Request, first.Request, unasked));
        Assert.Empty(BusRegistry.ReplyChannelsFor(unasked));
    }

    [Fact]
    public void TheEventsOfTheRecordAreTheRegistrysInItsOrder()
    {
        var ofTheRecord = Registry.Channels.Select(row => row switch
        {
            BusRegistryChannelsItem.StoredEvent stored => stored.Value.Channel,
            BusRegistryChannelsItem.Schema or BusRegistryChannelsItem.Envelope or BusRegistryChannelsItem.Void or BusRegistryChannelsItem.Empty => null,
        }).OfType<string>().ToArray();
        Assert.NotEmpty(ofTheRecord);
        Assert.Equal(ofTheRecord, BusRegistry.PersistedEventTypes);
    }

    [Fact]
    public void ARequestWhoseRepliesCannotArriveIsRefusedAsTheConformanceCaseSays()
    {
        var held = ProtocolData.SdkSuite(ProtocolTree.Root).Single(found => found.Name == "request-unsubscribed").Json;
        var fails = held.GetProperty("steps").EnumerateArray().Single(step => step.TryGetProperty("fails", out _)).GetProperty("fails");
        var reply = Registry.Operations[0].Result;
        var refusal = BusRegistry.Unsubscribed(reply);
        Assert.Equal(fails.GetProperty("code").GetString(), refusal.Code);
        Assert.Contains(reply, refusal.Message, StringComparison.Ordinal);
    }
}
