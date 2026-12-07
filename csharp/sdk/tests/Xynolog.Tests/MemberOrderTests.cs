using System.Text.Json;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>A model's members are written in the order they are declared, its schema's order.</summary>
public sealed class MemberOrderTests
{
    [Fact]
    public void AModelIsWrittenInItsSchemasOrder()
    {
        const string wire = "{\"kind\":\"http\",\"host\":\"kb.example\",\"port\":443,\"protocol\":\"https\"}";
        Assert.Equal(wire, JsonSerializer.Serialize(JsonSerializer.Deserialize<HttpEndpoint>(wire)));
    }
}
