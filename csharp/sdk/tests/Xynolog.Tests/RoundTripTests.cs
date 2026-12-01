using System.Reflection;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Serialization;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed class RoundTripTests
{
    /// <summary>What a payload the corpus states to see a client turn it away is read as: refused, or read without the
    /// members at <c>ReadWithout</c>'s paths, a code it does not recognize, which a reader leaves out.</summary>
    private sealed record TurnedAway(string File, string Payload, string[]? ReadWithout, string Why);

    /// <summary>Each payload the corpus states to see a client turn it away, in the file it is in. Each must be found,
    /// and be read as it says.</summary>
    private static readonly TurnedAway[] TurnedAwayPayloads =
    [
        new("failure-codes.json", "{\"message\":\"a code from the future\",\"code\":\"not-invented-yet\"}", ["$.code"],
            "a failure's code no client knows: the request is rejected (errors/codes.json, busRequest's unrecognizedFailure), and the failure is its channel's"),
        new("failure-codes.json", "{\"code\":\"not-found\"}", null,
            "a failure with no words, which the case expects every client to refuse"),
        new("malformed-reply.json", "{\"response\":{\"status\":\"running\",\"params\":{\"resourceId\":\"r1\"}}}", null,
            "a reply missing what its schema requires, which the case expects a client to refuse"),
    ];

    /// <summary>Every payload the corpora state is read as its channel reads what it receives: a member a gateway stamps
    /// (its name begins <c>_</c>) that the schema does not declare left out, held to the table (a member that holds a
    /// text none of those its shape recognizes left out), and decoded; and what it decodes is written back as it was
    /// read.</summary>
    [Fact]
    public void EveryResolvedCorpusPayloadRoundTrips()
    {
        var root = AppContext.BaseDirectory;
        using var registry = JsonDocument.Parse(File.ReadAllText(Path.Combine(root, "specs/bus/registry.json")));
        var channels = registry.RootElement.GetProperty("channels").EnumerateArray()
            .Where(channel => channel.GetProperty("shape").GetString() is "schema" or "storedEvent" or "envelope")
            .ToDictionary(channel => channel.GetProperty("channel").GetString() ?? throw new InvalidOperationException("Unnamed channel"), channel => channel.Clone());
        var failures = new List<string>();
        var held = 0;
        var found = new HashSet<TurnedAway>();
        foreach (var corpus in new[] { "sdk/wire", "sdk/live", "worker" })
        {
            foreach (var file in Directory.GetFiles(Path.Combine(root, "corpus", corpus), "*.json", SearchOption.AllDirectories))
            {
                var names = new Dictionary<string, JsonNode?>();
                foreach (var name in new[] { "r1", "r2", "r3", "a1", "a2" })
                {
                    names.Add(name, JsonValue.Create(name));
                }
                foreach (var name in new[] { "client", "participant" })
                {
                    names.Add(name, JsonValue.Create("did:web:example.org:users:" + name));
                }
                foreach (var frame in Frames(JsonNode.Parse(File.ReadAllText(file)), names))
                {
                    if (!channels.TryGetValue(frame.Channel, out var channel) || frame.Payload is null)
                    {
                        continue;
                    }
                    var shape = channel.GetProperty("shape").GetString();
                    var payload = shape == "envelope" ? frame.Payload["response"] : frame.Payload;
                    if (payload is null)
                    {
                        continue;
                    }
                    var schema = channel.GetProperty(shape == "storedEvent" ? "payload" : "schema").GetString()
                        ?? throw new InvalidOperationException(frame.Channel + " names no schema");
                    var type = Assembly.Load("Xynolog").GetType("Xynolog.Types." + schema);
                    Assert.NotNull(type);
                    var stated = Path.GetFileName(file) + " " + frame.Channel;
                    var turned = TurnedAwayPayloads.SingleOrDefault(entry =>
                        entry.File == Path.GetFileName(file) && JsonNode.DeepEquals(frame.Payload, JsonNode.Parse(entry.Payload)));
                    if (turned is not null)
                    {
                        found.Add(turned);
                    }
                    var sent = Unstamped(schema, payload);
                    if (Required.FaultOf(schema, JsonSerializer.SerializeToElement(sent), out var element) is { } fault)
                    {
                        if (turned is null || turned.ReadWithout is not null)
                        {
                            failures.Add(stated + ": " + sent.ToJsonString() + " was refused as a " + schema + ": " + fault.Said());
                        }
                        continue;
                    }
                    if (turned is { ReadWithout: null })
                    {
                        failures.Add(stated + ": " + sent.ToJsonString() + " is said to be refused, and was read as a " + schema);
                        continue;
                    }
                    var read = JsonNode.Parse(element.GetRawText()) ?? throw new InvalidOperationException(stated + " read as null");
                    var dropped = LeftOut(sent, read, "$").Order(StringComparer.Ordinal).ToArray();
                    var readWithout = turned?.ReadWithout ?? [];
                    if (!dropped.SequenceEqual(readWithout))
                    {
                        failures.Add(stated + ": " + sent.ToJsonString() + " was read without [" + string.Join(", ", dropped) + "]");
                    }
                    held++;
                    try
                    {
                        var back = JsonSerializer.SerializeToNode(JsonSerializer.Deserialize(element, type), type);
                        if (!JsonNode.DeepEquals(read, back))
                        {
                            failures.Add(stated + " " + schema + ": " + read.ToJsonString() + " became " + back);
                        }
                    }
                    catch (JsonException error)
                    {
                        failures.Add(stated + " " + schema + ": " + error.Message);
                    }
                }
            }
        }
        Assert.True(failures.Count == 0, string.Join("\n", failures));
        Assert.Equal(TurnedAwayPayloads.Length, found.Count);
        Assert.True(held >= 150, "Only " + held + " corpus payloads were checked");
    }

    [Fact]
    public void EveryConformanceCaseRoundTrips()
    {
        var corpus = Path.Combine(AppContext.BaseDirectory, "corpus");
        var cases = new[] { "sdk", "worker" }
            .SelectMany(plane => Directory.GetFiles(Path.Combine(corpus, plane), "*.json", SearchOption.AllDirectories))
            .ToArray();
        Assert.True(cases.Length >= 100, cases.Length + " conformance cases");
        Assert.All(cases, file =>
        {
            var source = JsonNode.Parse(File.ReadAllText(file));
            var back = JsonSerializer.SerializeToNode(source.Deserialize<ConformanceCase>());
            Assert.True(JsonNode.DeepEquals(source, back), Path.GetFileName(file) + " became " + back);
        });
    }

    [Fact]
    public void WhatAModelWritesItReadsBack()
    {
        var models = typeof(ConformanceCase).Assembly.GetTypes()
            .Where(type => type.Namespace == "Xynolog.Types" && type.GetCustomAttribute<WireObjectAttribute>() is not null)
            // A generic model holds JSON where its parameters stand.
            .Select(type => type.IsGenericTypeDefinition ? type.MakeGenericType([.. type.GetGenericArguments().Select(_ => typeof(JsonElement))]) : type)
            .ToArray();
        var written = 0;
        var refused = 0;
        foreach (var type in models)
        {
            JsonElement wire;
            try
            {
                wire = JsonSerializer.SerializeToElement(Activator.CreateInstance(type), type);
            }
            catch (JsonException)
            {
                refused++;
                continue;
            }
            written++;
            var back = JsonSerializer.SerializeToElement(JsonSerializer.Deserialize(wire, type), type);
            Assert.True(JsonElement.DeepEquals(wire, back), type.Name + " wrote " + wire.GetRawText() + " and read back " + back.GetRawText());
        }
        Assert.True(refused > 400, refused + " unset models refused");
        Assert.True(written > 15, written + " unset models written");
    }

    /// <summary><paramref name="payload"/> without each member a gateway stamps that <paramref name="schema"/> does not
    /// declare, as a bus leaves it out before it reads a payload.</summary>
    private static JsonNode Unstamped(string schema, JsonNode payload)
    {
        var copy = payload.DeepClone();
        if (copy is JsonObject members)
        {
            foreach (var name in members.Select(member => member.Key).Where(name => name.StartsWith('_') && !WireJson.Declares(schema, name)).ToArray())
            {
                members.Remove(name);
            }
        }
        return copy;
    }

    /// <summary>The members of <paramref name="read"/> that <paramref name="written"/> leaves out, by path.</summary>
    private static IEnumerable<string> LeftOut(JsonNode? read, JsonNode? written, string path) => (read, written) switch
    {
        (JsonObject before, JsonObject after) => before.SelectMany(member => after.ContainsKey(member.Key)
            ? LeftOut(member.Value, after[member.Key], path + "." + member.Key)
            : [path + "." + member.Key]),
        (JsonArray before, JsonArray after) when before.Count == after.Count =>
            before.SelectMany((item, index) => LeftOut(item, after[index], path + "[" + index + "]")),
        _ => [],
    };

    private static IEnumerable<(string Channel, JsonNode? Payload)> Frames(JsonNode? node, Dictionary<string, JsonNode?> names)
    {
        if (node is JsonObject obj)
        {
            // A frame a carry step writes is one the gateway never sends: it is written for a client to refuse, and its
            // case holds the refusal.
            if (obj["backend"] is JsonValue backend && backend.TryGetValue<string>(out var step) && step == "carry")
            {
                yield break;
            }
            if (obj["let"] is JsonObject bindings)
            {
                foreach (var pair in bindings)
                {
                    if (Resolve(pair.Value, names, out var value))
                    {
                        names[pair.Key] = value;
                    }
                }
            }
            if (obj["channel"] is JsonValue channel && channel.TryGetValue<string>(out var name) && obj.ContainsKey("payload"))
            {
                yield return (name, Resolve(obj["payload"], names, out var payload) ? payload : null);
            }
            foreach (var member in obj)
            {
                foreach (var frame in Frames(member.Value, names))
                {
                    yield return frame;
                }
            }
        }
        else if (node is JsonArray array)
        {
            foreach (var member in array)
            {
                foreach (var frame in Frames(member, names))
                {
                    yield return frame;
                }
            }
        }
    }

    private static bool Resolve(JsonNode? node, Dictionary<string, JsonNode?> names, out JsonNode? result)
    {
        result = null;
        if (node is JsonObject obj)
        {
            if (obj["$var"] is JsonNode variable)
            {
                if (!names.TryGetValue(variable.ToString(), out var bound))
                {
                    return false;
                }
                result = bound?.DeepClone();
                return true;
            }
            if (obj["$join"] is JsonArray parts)
            {
                var text = "";
                foreach (var part in parts)
                {
                    if (!Resolve(part, names, out var value) || value is not JsonValue)
                    {
                        return false;
                    }
                    text += value.ToString();
                }
                result = JsonValue.Create(text);
                return true;
            }
            var resolved = new JsonObject();
            foreach (var member in obj)
            {
                if (!Resolve(member.Value, names, out var value))
                {
                    return false;
                }
                resolved.Add(member.Key, value);
            }
            result = resolved;
        }
        else if (node is JsonArray array)
        {
            var resolved = new JsonArray();
            foreach (var member in array)
            {
                if (!Resolve(member, names, out var value))
                {
                    return false;
                }
                resolved.Add(value);
            }
            result = resolved;
        }
        else
        {
            if (node is JsonValue value && value.TryGetValue<string>(out var text) && text == "_")
            {
                return false;
            }
            result = node?.DeepClone();
        }
        return true;
    }
}
