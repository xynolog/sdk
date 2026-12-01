using System.Reflection;
using System.Text.Json;
using Xynolog.Serialization;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed class GenerationTests
{
    [Fact]
    public void EveryIdentifierKindRunsItsSharedCases()
    {
        var assembly = Assembly.Load("Xynolog");
        using var document = JsonDocument.Parse(File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "specs/identifiers/kinds.json")));
        foreach (var kind in document.RootElement.GetProperty("kinds").EnumerateArray())
        {
            var name = kind.GetProperty("schema").GetString() ?? throw new InvalidOperationException("An identifier kind has no name.");
            var type = assembly.GetType("Xynolog.Identifiers." + name);
            Assert.NotNull(type);
            var parse = type.GetMethod("Parse", [typeof(string)]);
            Assert.NotNull(parse);
            var keyed = typeof(Dictionary<,>).MakeGenericType(type, typeof(string));
            foreach (var accepted in kind.GetProperty("accepts").EnumerateArray())
            {
                var text = accepted.GetProperty("id").GetString();
                var value = parse.Invoke(null, [text]);
                Assert.Equal(text, value?.ToString());
                Assert.Equal(JsonSerializer.Serialize(text), JsonSerializer.Serialize(value, type));
                Assert.Equal(value, JsonSerializer.Deserialize(JsonSerializer.Serialize(text), type));
                var map = "{" + JsonSerializer.Serialize(text) + ":\"x\"}";
                Assert.Equal(map, JsonSerializer.Serialize(JsonSerializer.Deserialize(map, keyed), keyed));
            }
            foreach (var refused in kind.GetProperty("refuses").EnumerateArray())
            {
                var text = refused.GetProperty("id").GetString();
                var error = Assert.Throws<TargetInvocationException>(() => parse.Invoke(null, [text]));
                Assert.IsType<FormatException>(error.InnerException);
                Assert.Throws<JsonException>(() => JsonSerializer.Deserialize(JsonSerializer.Serialize(text), type));
                Assert.Throws<JsonException>(() => JsonSerializer.Deserialize("{" + JsonSerializer.Serialize(text) + ":\"x\"}", keyed));
            }
        }
    }

    /// <summary>Every code point the spec's <c>\s</c> names: ECMA-262's white space and line terminators.</summary>
    public static TheoryData<int> EcmaWhiteSpace =>
    [
        0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x20, 0xA0, 0x1680,
        0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007, 0x2008, 0x2009, 0x200A,
        0x2028, 0x2029, 0x202F, 0x205F, 0x3000, 0xFEFF,
    ];

    [Theory]
    [MemberData(nameof(EcmaWhiteSpace))]
    public void AUserIdHoldsNoWhiteSpaceAsEcma262ReadsIt(int point) =>
        Assert.Throws<FormatException>(() => Xynolog.Identifiers.UserId.Parse("did:web:a" + char.ConvertFromUtf32(point) + "b"));

    [Theory]
    [InlineData(0x1C)]
    [InlineData(0x1F)]
    [InlineData(0x85)]
    [InlineData(0x180E)]
    [InlineData(0x200B)]
    public void AUserIdHoldsWhatEcma262ReadsAsNoWhiteSpace(int point)
    {
        var text = "did:web:a" + char.ConvertFromUtf32(point) + "b";
        Assert.Equal(text, Xynolog.Identifiers.UserId.Parse(text).ToString());
    }

    [Fact]
    public void AGeneratedCommandRoundTripsAndKeepsTypedIds()
    {
        var type = Assembly.Load("Xynolog").GetType("Xynolog.Types.MarkDeleteCommand");
        Assert.NotNull(type);
        Assert.Equal("Xynolog.Identifiers.ResourceId", Nullable.GetUnderlyingType(type.GetProperty("ResourceId")?.PropertyType ?? throw new InvalidOperationException())?.FullName);
        const string source = "{\"annotationId\":\"a-1\",\"resourceId\":\"res-1\"}";
        var value = JsonSerializer.Deserialize(source, type);
        Assert.True(System.Text.Json.Nodes.JsonNode.DeepEquals(
            System.Text.Json.Nodes.JsonNode.Parse(source), JsonSerializer.SerializeToNode(value, type)));
        var error = Assert.Throws<JsonException>(() => JsonSerializer.Deserialize("{\"resourceId\":\"res-1\"}", type));
        Assert.Contains("annotationId", error.Message);
    }

    [Theory]
    [InlineData("{\"annotations\":[],\"total\":0}")]
    [InlineData("{\"annotations\":[],\"total\":0,\"motivation\":\"highlighting\"}")]
    public void AnOptionalMemberIsAbsentOrAValue(string source)
    {
        using var document = JsonDocument.Parse(source);
        Assert.Null(Required.FaultOf("GetAnnotationsResponse", document.RootElement, out _));
        var value = JsonSerializer.Deserialize<GetAnnotationsResponse>(source);
        Assert.True(System.Text.Json.Nodes.JsonNode.DeepEquals(
            System.Text.Json.Nodes.JsonNode.Parse(source), JsonSerializer.SerializeToNode(value)));
    }

    [Fact]
    public void ANullForAnOptionalMemberThatMayNotBeNullIsRefused()
    {
        using var document = JsonDocument.Parse("{\"annotations\":[],\"total\":0,\"motivation\":null}");
        Assert.Equal(Required.At("motivation", FrameRefusalReason.Malformed),
            Required.FaultOf("GetAnnotationsResponse", document.RootElement, out _));
    }

    [Fact]
    public void EveryRootSchemaHasItsExpectedPublicType()
    {
        var assembly = Assembly.Load("Xynolog");
        foreach (var path in Directory.GetFiles(Path.Combine(AppContext.BaseDirectory, "specs/components/schemas"), "*.json"))
        {
            using var document = JsonDocument.Parse(File.ReadAllText(path));
            var schema = document.RootElement;
            var name = Path.GetFileNameWithoutExtension(path);
            var plainString = schema.TryGetProperty("type", out var type) && type.GetString() == "string" && !schema.TryGetProperty("enum", out _);
            var identifier = assembly.GetType("Xynolog.Identifiers." + name);
            if (!plainString || identifier is not null)
            {
                Assert.NotNull(identifier ?? assembly.GetType("Xynolog.Types." + name));
            }
        }
    }
}
