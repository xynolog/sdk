using System.Text.Json;
using System.Text.RegularExpressions;

namespace Xynolog.Serialization;

internal static partial class WireJson
{
    private static readonly JsonDocument Schemas = JsonDocument.Parse(SchemaSource);

    // Each pattern the schemas state, by its text, as WireSchemas.g.cs spells it for .NET. NonBacktracking matches in
    // time linear in the text, so a match needs no timeout.
    private static readonly Dictionary<string, Regex> Patterns = Compiled();

    private static Dictionary<string, Regex> Compiled()
    {
        using var source = JsonDocument.Parse(PatternSource);
        return source.RootElement.EnumerateObject().ToDictionary(
            pattern => pattern.Name,
            pattern => new Regex(pattern.Value.GetString() ?? throw new JsonException(pattern.Name + ": null spelling"), RegexOptions.NonBacktracking | RegexOptions.CultureInvariant),
            StringComparer.Ordinal);
    }

    internal static JsonElement Definition(string name) => Schemas.RootElement.GetProperty(name);

    // A model's schema is its name without the count of type parameters .NET appends (SearchState`1). A case declared
    // within a generic union is its member, whose schema is named the union's name and the case's (JobEvent<C>.Created
    // is JobEventCreated).
    internal static string SchemaOf(Type type) =>
        (type.DeclaringType is { } union ? SchemaOf(union) : "") + (type.Name.IndexOf('`') is var tick and >= 0 ? type.Name[..tick] : type.Name);

    internal static bool Declares(string schema, string member) => Declares(Definition(schema), member);

    private static bool Declares(JsonElement schema, string member)
    {
        if (schema.TryGetProperty("$ref", out var reference))
            return Declares(Path.GetFileNameWithoutExtension(reference.GetString()) ?? throw new JsonException("Missing schema reference"), member);
        if (schema.TryGetProperty("properties", out var properties) && properties.TryGetProperty(member, out _)) return true;
        foreach (var composition in new[] { "allOf", "oneOf", "anyOf" })
            if (schema.TryGetProperty(composition, out var parts) && parts.EnumerateArray().Any(part => Declares(part, member))) return true;
        return false;
    }

    internal static void Validate(string name, JsonElement value) => Validate(Definition(name), value, name);

    private static void Validate(JsonElement schema, JsonElement value, string path)
    {
        if (schema.TryGetProperty("$ref", out var reference))
        {
            var target = reference.GetString() ?? throw new JsonException(path + ": null reference");
            Validate(Definition(Path.GetFileNameWithoutExtension(target)), value, path);
            return;
        }
        if (schema.TryGetProperty("allOf", out var parts))
        {
            foreach (var part in parts.EnumerateArray())
            {
                Validate(part, value, path);
            }
        }
        if (schema.TryGetProperty("oneOf", out var exclusive))
        {
            var matched = exclusive.EnumerateArray().Count(alternative => Admitted(alternative, value, path));
            if (matched != 1)
            {
                throw new JsonException(path + ": matches " + matched + " oneOf variants, not one");
            }
        }
        if (schema.TryGetProperty("anyOf", out var alternatives))
        {
            Select(alternatives, value, path);
        }
        if (schema.TryGetProperty("not", out var refused) && Admitted(refused, value, path))
        {
            throw new JsonException(path + ": matches a schema it must not");
        }
        if (schema.TryGetProperty("const", out var constant) && !JsonElement.DeepEquals(constant, value))
        {
            throw new JsonException(path + ": not the constant value");
        }
        if (schema.TryGetProperty("enum", out var choices) && !choices.EnumerateArray().Any(choice => JsonElement.DeepEquals(choice, value)))
        {
            throw new JsonException(path + ": unknown enumeration value");
        }
        if (schema.TryGetProperty("type", out var type))
        {
            var types = type.ValueKind == JsonValueKind.Array
                ? type.EnumerateArray().Select(name => name.GetString()).ToArray()
                : [type.GetString()];
            if (!types.Any(name => Admits(name, value)))
            {
                throw new JsonException(path + ": expected " + string.Join(" or ", types));
            }
        }
        if (value.ValueKind == JsonValueKind.Object)
        {
            if (schema.TryGetProperty("required", out var required))
            {
                foreach (var member in required.EnumerateArray())
                {
                    var name = member.GetString() ?? throw new JsonException(path + ": null required member");
                    if (!value.TryGetProperty(name, out _))
                    {
                        throw new JsonException(path + "." + name + ": missing required member");
                    }
                }
            }
            var hasProperties = schema.TryGetProperty("properties", out var properties);
            foreach (var member in value.EnumerateObject())
            {
                if (hasProperties && properties.TryGetProperty(member.Name, out var child))
                {
                    Validate(child, member.Value, path + "." + member.Name);
                }
                else if (schema.TryGetProperty("additionalProperties", out var additional))
                {
                    if (additional.ValueKind == JsonValueKind.False)
                    {
                        throw new JsonException(path + "." + member.Name + ": unknown member");
                    }
                    if (additional.ValueKind == JsonValueKind.Object)
                    {
                        Validate(additional, member.Value, path + "." + member.Name);
                    }
                }
            }
            if (schema.TryGetProperty("propertyNames", out var names))
            {
                foreach (var member in value.EnumerateObject())
                {
                    using var name = JsonDocument.Parse(JsonSerializer.Serialize(member.Name));
                    Validate(names, name.RootElement, path + "." + member.Name);
                }
            }
            Bound(schema, "minProperties", value.EnumerateObject().Count(), path, true);
            Bound(schema, "maxProperties", value.EnumerateObject().Count(), path, false);
        }
        if (value.ValueKind == JsonValueKind.Array)
        {
            if (schema.TryGetProperty("items", out var items))
            {
                var index = 0;
                foreach (var item in value.EnumerateArray())
                {
                    Validate(items, item, path + "[" + index++ + "]");
                }
            }
            if (schema.TryGetProperty("uniqueItems", out var unique) && unique.GetBoolean())
            {
                var members = value.EnumerateArray().ToArray();
                for (var index = 0; index < members.Length; index++)
                {
                    if (members.Take(index).Any(previous => JsonElement.DeepEquals(previous, members[index])))
                    {
                        throw new JsonException(path + "[" + index + "]: duplicate item");
                    }
                }
            }
            Bound(schema, "minItems", value.GetArrayLength(), path, true);
            Bound(schema, "maxItems", value.GetArrayLength(), path, false);
        }
        if (value.ValueKind == JsonValueKind.String)
        {
            var text = value.GetString() ?? throw new JsonException(path + ": null string");
            Bound(schema, "minLength", text.Length, path, true);
            Bound(schema, "maxLength", text.Length, path, false);
            if (schema.TryGetProperty("pattern", out var pattern) && !Patterns[pattern.GetString() ?? throw new JsonException(path + ": null pattern")].IsMatch(text))
            {
                throw new JsonException(path + ": pattern mismatch");
            }
        }
        if (value.ValueKind == JsonValueKind.Number)
        {
            Bound(schema, "minimum", value.GetDouble(), path, true);
            Bound(schema, "maximum", value.GetDouble(), path, false);
        }
    }

    private static bool Admits(string? type, JsonElement value) => type switch
    {
        "object" => value.ValueKind == JsonValueKind.Object,
        "array" => value.ValueKind == JsonValueKind.Array,
        "string" => value.ValueKind == JsonValueKind.String,
        "integer" => value.ValueKind == JsonValueKind.Number && value.TryGetInt64(out _),
        "number" => value.ValueKind == JsonValueKind.Number,
        "boolean" => value.ValueKind is JsonValueKind.True or JsonValueKind.False,
        "null" => value.ValueKind == JsonValueKind.Null,
        _ => false,
    };

    private static void Bound(JsonElement schema, string keyword, double value, string path, bool minimum)
    {
        if (schema.TryGetProperty(keyword, out var bound) && (minimum ? value < bound.GetDouble() : value > bound.GetDouble()))
        {
            throw new JsonException(path + ": violates " + keyword);
        }
    }

    private static bool Admitted(JsonElement schema, JsonElement value, string path)
    {
        try
        {
            Validate(schema, value, path);
            return true;
        }
        catch (JsonException)
        {
            return false;
        }
    }

    private static int Select(JsonElement alternatives, JsonElement value, string path)
    {
        var index = 0;
        var errors = new List<string>();
        foreach (var alternative in alternatives.EnumerateArray())
        {
            try
            {
                Validate(alternative, value, path);
                return index;
            }
            catch (JsonException error)
            {
                errors.Add(error.Message);
                index++;
            }
        }
        throw new JsonException(path + ": no matching union variant: " + string.Join("; ", errors));
    }

    /// <summary>Validates <paramref name="value"/> against the <paramref name="at"/>th member of the union <paramref name="name"/>, the one it is read as.</summary>
    internal static void ValidateMember(string name, int at, JsonElement value)
    {
        var schema = Definition(name);
        Validate((schema.TryGetProperty("oneOf", out var members) ? members : schema.GetProperty("anyOf"))[at], value, name);
    }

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

    internal static void WriteObject(Utf8JsonWriter writer, string name, Dictionary<string, JsonElement> fields)
    {
        var value = JsonSerializer.SerializeToElement(fields);
        Validate(name, value);
        value.WriteTo(writer);
    }
}
