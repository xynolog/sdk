using System.Text.Json;
using Xynolog.Serialization;
using Xunit;

namespace Xynolog.Tests;

/// <summary>
/// A value is held to a schema's pattern as ECMA-262 reads it, by code point: <c>\s</c> is ECMA-262's white space,
/// <c>.</c> is any code point but a line terminator, and <c>$</c> ends the text.
/// </summary>
public sealed class PatternTests
{
    [Theory]
    // UserId: ^did:\S+$
    [InlineData("UserId", "\"did:x\"", true)]
    [InlineData("UserId", "\"did:\\u00A0\"", false)]
    [InlineData("UserId", "\"did:\\u3000\"", false)]
    [InlineData("UserId", "\"did:\\u2028\"", false)]
    [InlineData("UserId", "\"did:\\uFEFF\"", false)]
    [InlineData("UserId", "\"did:\\u0085\"", true)]
    [InlineData("UserId", "\"did:\\uD83D\\uDE00\"", true)]
    [InlineData("UserId", "\"did:\\uD83D\\uDE00\\u00A0\"", false)]
    [InlineData("UserId", "\"did:x\\n\"", false)]
    // PersistedEventId: ^p-.+-[0-9]+$
    [InlineData("PersistedEventId", "\"p-a-1\"", true)]
    [InlineData("PersistedEventId", "\"p-\\r-1\"", false)]
    [InlineData("PersistedEventId", "\"p-\\u2028-1\"", false)]
    [InlineData("PersistedEventId", "\"p-\\u2029-1\"", false)]
    [InlineData("PersistedEventId", "\"p-\\u0085-1\"", true)]
    [InlineData("PersistedEventId", "\"p-a-1\\n\"", false)]
    // AnnotationId: ^[A-Za-z0-9_-]{1,128}$
    [InlineData("AnnotationId", "\"a\\n\"", false)]
    // Target's repo: ^[^/\s]+/[^/\s]+$
    [InlineData("Target", "{\"kind\":\"codespace\",\"repo\":\"a/b\"}", true)]
    [InlineData("Target", "{\"kind\":\"codespace\",\"repo\":\"a\\u00A0/b\"}", false)]
    [InlineData("Target", "{\"kind\":\"codespace\",\"repo\":\"a\\uFEFF/b\"}", false)]
    [InlineData("Target", "{\"kind\":\"codespace\",\"repo\":\"a\\u0085/b\"}", true)]
    public void AValueIsHeldToItsSchemasPatternAsEcma262ReadsIt(string schema, string json, bool admitted)
    {
        using var value = JsonDocument.Parse(json);
        if (admitted) WireJson.Validate(schema, value.RootElement);
        else Assert.Throws<JsonException>(() => WireJson.Validate(schema, value.RootElement));
    }
}
