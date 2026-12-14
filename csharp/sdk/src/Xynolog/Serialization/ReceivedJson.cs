using System.Net.Http.Json;
using System.Text.Json;

namespace Xynolog.Serialization;

/// <summary>A received or stored text read as JSON: a response's body, a stored value, a token's claims. Each read
/// throws <see cref="JsonException"/> for text that is no JSON (contract/TRANSPORT-CONTRACT.md): a bare word, a string
/// holding a raw character below U+0020 in a value or a member's name (RFC 8259 § 7), which System.Text.Json refuses
/// itself, and a number anywhere whose text IEEE 754's rounding takes past the greatest finite double.</summary>
internal static class ReceivedJson
{
    internal static JsonElement Read(string text) => Held(JsonSerializer.Deserialize<JsonElement>(text));

    internal static JsonElement Read(ReadOnlySpan<byte> utf8) => Held(JsonSerializer.Deserialize<JsonElement>(utf8));

    internal static async Task<JsonElement> ReadAsync(Stream stream, CancellationToken cancellation) =>
        Held(await JsonSerializer.DeserializeAsync<JsonElement>(stream, cancellationToken: cancellation).ConfigureAwait(Spawning.Captures));

    internal static async Task<JsonElement> ReadAsync(HttpContent content, CancellationToken cancellation) =>
        Held(await content.ReadFromJsonAsync<JsonElement>(cancellation).ConfigureAwait(Spawning.Captures));

    /// <summary>The way from <paramref name="value"/> to the first number it holds, in the order its text holds them,
    /// whose text IEEE 754's rounding takes past the greatest finite double to an infinity, which no SDK can hold
    /// (I-JSON, RFC 7493 § 2.2): <paramref name="way"/> and the names of the members it is within, joined by dots, an
    /// array adding no step. Null when <paramref name="value"/> holds none.</summary>
    internal static string? PastDouble(JsonElement value, string way) => value.ValueKind switch
    {
        JsonValueKind.Number => double.IsFinite(Required.NumberOf(value)) ? null : way,
        JsonValueKind.Array => value.EnumerateArray().Select(item => PastDouble(item, way)).FirstOrDefault(found => found is not null),
        JsonValueKind.Object => value.EnumerateObject().Select(member => PastDouble(member.Value, way + "." + member.Name)).FirstOrDefault(found => found is not null),
        _ => null,
    };

    private static JsonElement Held(JsonElement value) =>
        PastDouble(value, "$") is { } way ? throw new JsonException(way + " holds a number no double holds: it is no JSON.") : value;
}
