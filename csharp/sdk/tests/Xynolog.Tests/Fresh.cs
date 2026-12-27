using System.Text.Json;
using System.Text.Json.Nodes;
using Xunit;

namespace Xynolog.Tests;

/// <summary>What the client makes up in the cases of a method of the surface, each value of which a case names
/// <c>{"$fresh": name}</c> where it is sent: one value per name in a case, the same wherever it stands in the case, and never
/// the same in two cases.</summary>
internal sealed class Fresh
{
    private readonly HashSet<string> made = [];
    private Dictionary<string, string> named = [];

    /// <summary>Begins another case, whose names stand for values of its own.</summary>
    internal void NextCase() => named = [];

    /// <summary>Holds that <paramref name="sent"/> is what the case states.</summary>
    internal void Sent(JsonElement stated, JsonElement sent) =>
        Js.Same(Bound(JsonSerializer.SerializeToNode(stated), JsonSerializer.SerializeToNode(sent)), sent);

    private JsonNode? Bound(JsonNode? stated, JsonNode? sent)
    {
        switch (stated)
        {
            case JsonObject { Count: 1 } fresh when fresh["$fresh"] is JsonValue name:
                return Value(name.GetValue<string>(), sent);
            case JsonObject members:
                return new JsonObject(members.Select(member =>
                    KeyValuePair.Create(member.Key, Bound(member.Value, (sent as JsonObject)?[member.Key]))));
            case JsonArray items:
                return new JsonArray([.. items.Select((item, at) => Bound(item, sent is JsonArray { Count: var count } those && at < count ? those[at] : null))]);
            default:
                return stated?.DeepClone();
        }
    }

    private string Value(string name, JsonNode? sent)
    {
        if (named.TryGetValue(name, out var known)) return known;
        var value = Assert.IsAssignableFrom<JsonValue>(sent).GetValue<string>();
        Assert.NotEqual("", value);
        Assert.True(made.Add(value), "`" + name + "` is " + value + " in two cases, or under two names.");
        named.Add(name, value);
        return value;
    }
}
