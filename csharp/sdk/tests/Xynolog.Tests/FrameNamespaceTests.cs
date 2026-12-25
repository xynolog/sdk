using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Protocol;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>Adding to the vocabulary, against a gateway that says what each request changed. What each method sends is
/// held by <c>ClientFrameMethodsFollowTheirSurfaceCases</c>.</summary>
public sealed class FrameNamespaceTests
{
    private static readonly string AddType = BusOperations.FrameAddEntityType.Request.Name;
    private static readonly string AddSchema = BusOperations.FrameAddTagSchema.Request.Name;
    private static readonly string[] Types = ["Place", "Person", "Event"];

    /// <summary>Runs <paramref name="act"/> with a client whose gateway says, of as many requests of
    /// <paramref name="operation"/>, whether each changed the vocabulary, and refuses the entity type
    /// <paramref name="refused"/>.</summary>
    private static async Task SayingAsync(string operation, bool[] changed, Func<XynologClient, CancellationToken, Task> act,
        string[] asked, string? refused = null)
    {
        using var gateway = new FaultyTransport
        {
            Refusal = (_, payload) => refused is not null && payload.GetProperty("tag").GetString() == refused
                ? JsonSerializer.SerializeToElement(new { message = "the vocabulary is closed" }) : null,
        };
        gateway.QueueReplies(operation, [.. changed.Select(each => (JsonElement?)JsonSerializer.SerializeToElement(new FrameAddOkResponse { Changed = each }))]);
        using var http = new HttpClient(gateway);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await TransportTests.OpenAsync(client.Transport);
        await act(client, deadline.Token);
        Assert.Equal(asked, gateway.RequestLog.Where(entry => entry.Channel == AddType).Select(entry => entry.Payload.GetProperty("tag").GetString()));
    }

    [Fact]
    public Task AddingAnEntityTypeGivesWhetherTheVocabularyChanged() => SayingAsync(AddType, [true, false], async (client, cancellation) =>
    {
        Assert.True(await client.Frame.AddEntityTypeAsync("Person", cancellation: cancellation));
        Assert.False(await client.Frame.AddEntityTypeAsync("Person", cancellation: cancellation));
    }, asked: ["Person", "Person"]);

    [Fact]
    public Task AddingATagSchemaGivesWhetherTheVocabularyChanged() => SayingAsync(AddSchema, [true, false], async (client, cancellation) =>
    {
        var schema = new TagSchema { Id = "toulmin", Name = "Toulmin", Description = "The parts of an argument", Domain = "general", Tags = [] };
        Assert.True(await client.Frame.AddTagSchemaAsync(schema, cancellation: cancellation));
        Assert.False(await client.Frame.AddTagSchemaAsync(schema, cancellation: cancellation));
    }, asked: []);

    [Fact]
    public Task AddingSeveralGivesThoseThatWereNewInTheOrderGiven() => SayingAsync(AddType, [true, false, true, false], async (client, cancellation) =>
        Assert.Equal(["Place", "Event"], await client.Frame.AddEntityTypesAsync([.. Types, "Place"], cancellation: cancellation)),
        asked: [.. Types, "Place"]);

    [Fact]
    public Task AddingSeveralEndsAtTheFirstThatFails() => SayingAsync(AddType, [true, true], async (client, cancellation) =>
    {
        var refused = await Assert.ThrowsAsync<BusRequestError>(() => client.Frame.AddEntityTypesAsync(Types, cancellation: cancellation));
        Assert.Equal("the vocabulary is closed", refused.Message);
    }, asked: ["Place", "Person"], refused: "Person");
}
