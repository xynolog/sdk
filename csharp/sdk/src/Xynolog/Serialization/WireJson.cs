using System.Text.Json;

namespace Xynolog.Serialization;

internal static class WireJson
{
    // A model's schema is its name without the count of type parameters .NET appends (SearchState`1). A case declared
    // within a generic union is its member, whose schema is named the union's name and the case's (JobEvent<C>.Created
    // is JobEventCreated).
    internal static string SchemaOf(Type type) =>
        (type.DeclaringType is { } union ? SchemaOf(union) : "") + (type.Name.IndexOf('`') is var tick and >= 0 ? type.Name[..tick] : type.Name);

    internal static object Read(JsonElement value, Type type, JsonSerializerOptions options) =>
        JsonSerializer.Deserialize(value, type, options) ?? throw new JsonException("Unexpected null value");

    internal static T Read<T>(JsonElement value, JsonSerializerOptions options) =>
        Read(value, typeof(T), options) is T result ? result : throw new JsonException("Unexpected null value");

    internal static object ReadMember(JsonElement root, string member, Type type, JsonSerializerOptions options)
    {
        if (!root.TryGetProperty(member, out var value))
        {
            throw new JsonException(member + ": missing required member");
        }
        return Read(value, type, options);
    }

    internal static IReadOnlyDictionary<string, JsonElement> Extra(JsonElement root, string[] known) =>
        root.EnumerateObject().Where(member => !known.Contains(member.Name, StringComparer.Ordinal)).ToDictionary(member => member.Name, member => member.Value.Clone());

    internal static void WriteObject(Utf8JsonWriter writer, Dictionary<string, JsonElement> fields)
    {
        writer.WriteStartObject();
        foreach (var (name, value) in fields)
        {
            writer.WritePropertyName(name);
            value.WriteTo(writer);
        }
        writer.WriteEndObject();
    }
}
