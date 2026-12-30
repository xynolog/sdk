using System.Reflection;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Identifiers;
using Xunit;

namespace Xynolog.Tests;

public sealed class SerializationTests
{
    [Theory]
    [InlineData("Representation", "{\"mediaType\":\"text/plain\",\"checksum\":\"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08\",\"parameters\":{\"nested\":[1,null,true,{\"x\":\"y\"}]},\"extension\":{\"value\":null}}")]
    [InlineData("Representation", "{\"mediaType\":\"text/plain\",\"checksum\":\"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08\",\"storageUri\":\"s3://bucket/a%2Fb\",\"extension\":[null,3]}")]
    [InlineData("Instrument", "{\"name\":\"gemma3:27b\",\"provider\":\"ollama\",\"version\":\"3\",\"settings\":{\"temperature\":0.2,\"think\":false,\"quantization\":\"Q4_K_M\"}}")]
    [InlineData("CommandError", "{\"message\":\"no\",\"code\":\"not-found\"}")]
    public void OpenTreesAndWireSpellingRoundTrip(string schema, string source)
    {
        var type = Model(schema);
        var value = JsonSerializer.Deserialize(source, type);
        Assert.True(JsonNode.DeepEquals(JsonNode.Parse(source), JsonSerializer.SerializeToNode(value, type)));
    }

    [Theory]
    [InlineData("SecretRef", "{\"fromEnv\":\"A\",\"unexpected\":1}", "unexpected")]
    [InlineData("CommandError", "{}", "message")]
    [InlineData("CommandError", "{\"message\":null}", "message")]
    [InlineData("CommandError", "{\"message\":3}", "message")]
    [InlineData("CommandError", "{\"message\":\"no\",\"code\":null}", "code")]
    [InlineData("AgentSoftware", "{\"@type\":\"Person\",\"@id\":\"did:web:kb.example:agents:worker\"}", "@type")]
    [InlineData("AgentSoftware", "{\"@type\":\"Software\"}", "@id")]
    [InlineData("AgentSoftware", "{\"@type\":\"Software\",\"@id\":\"did:web:kb.example:agents:worker\",\"model\":\"gemma3:27b\"}", "model")]
    [InlineData("BrowseResourceResult", "{\"response\":{\"lastSequence\":1}}", "resource")]
    [InlineData("GetAnnotationsResponse", "{\"annotations\":[{}],\"total\":1}", "`annotations.")]
    public void MalformedMembersReportTheirPath(string schema, string source, string member)
    {
        var error = Assert.Throws<JsonException>(() => JsonSerializer.Deserialize(source, Model(schema)));
        Assert.Contains(member, error.Message);
    }

    [Fact]
    public void ACodeNoneOfThoseRecognizedIsReadAsAbsent()
    {
        Assert.Null(JsonSerializer.Deserialize<Xynolog.Types.CommandError>("{\"message\":\"no\",\"code\":\"unknown\"}")?.Code);
    }

    [Fact]
    public void DefaultIdentifiersCannotBeReadOrWritten()
    {
        Assert.Throws<InvalidOperationException>(() => default(ResourceId).Value);
        Assert.Throws<InvalidOperationException>(() => default(ResourceId).ToString());
        Assert.Throws<JsonException>(() => JsonSerializer.Serialize(default(ResourceId)));
        Assert.False(ResourceId.TryParse(null, out var refused));
        Assert.Equal(default, refused);
        Assert.Throws<JsonException>(() => JsonSerializer.Deserialize<ResourceId>("42"));
        Assert.Throws<JsonException>(() => JsonSerializer.Deserialize<ResourceId>("null"));
        Assert.DoesNotContain(typeof(ResourceId).GetConstructors(), constructor => constructor.GetParameters().Length > 0);
    }

    [Fact]
    public void AnUnsetJsonMemberIsRefusedWhenWritten()
    {
        var unset = new Xynolog.Types.ConformanceDriverLineEmissionEmissionStateReady { Value = default };
        var refused = Assert.Throws<JsonException>(() => JsonSerializer.Serialize(unset));
        Assert.Equal("ConformanceDriverLineEmissionEmissionStateReady.value is unset.", refused.Message);
    }

    private static Type Model(string name) => Assembly.Load("Xynolog").GetType("Xynolog.Types." + name)
        ?? throw new InvalidOperationException("Missing generated model " + name);
}
