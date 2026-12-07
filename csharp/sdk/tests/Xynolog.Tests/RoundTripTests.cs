using System.Reflection;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Serialization;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed class RoundTripTests
{
    /// <summary>Every payload the corpora state is read as its channel reads what it receives: a member a gateway stamps
    /// (its name begins <c>_</c>) that the schema does not declare left out, held to the table (a member that holds a
    /// text none of those its shape recognizes left out), and decoded; and what it decodes is written back as it was
    /// read, each integer as the same JSON integer. A payload a backend step marks <c>turnedAway</c> is read as the mark says: refused, or read without the
    /// members it names, and every marked payload is read. A payload that holds a <c>$number</c>, a number by the text it
    /// is written as, is passed over: that text is a read or a written text of json/number-cases.json, which
    /// NumberCasesTests holds.</summary>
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
        var marked = 0;
        var markedRead = 0;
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
                var text = File.ReadAllText(file);
                marked += (JsonSerializer.Deserialize<ConformanceCase>(text) ?? throw new InvalidOperationException(file + " is null")).Steps
                    .Count(step => step is ConformanceStep.Backend { Value.TurnedAway: not null });
                foreach (var frame in Frames(JsonNode.Parse(text), names, null))
                {
                    if (!channels.TryGetValue(frame.Channel, out var channel) || frame.Payload is null)
                    {
                        continue;
                    }
                    var shape = channel.GetProperty("shape").GetString();
                    var within = shape == "envelope" ? "response" : "";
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
                    var refused = frame.TurnedAway is ConformanceStepBackendTurnedAway.Refused;
                    string[] readWithout = frame.TurnedAway is ConformanceStepBackendTurnedAway.Object { Value: var without }
                        ? [.. without.ReadWithout.Order(StringComparer.Ordinal)]
                        : [];
                    if (frame.TurnedAway is not null)
                    {
                        markedRead++;
                    }
                    var sent = Unstamped(schema, payload);
                    if (Required.FaultOf(schema, JsonSerializer.SerializeToElement(sent), out var element) is { } fault)
                    {
                        if (!refused)
                        {
                            failures.Add(stated + ": " + sent.ToJsonString() + " was refused as a " + schema + ": " + fault.Said());
                        }
                        continue;
                    }
                    if (refused)
                    {
                        failures.Add(stated + ": " + sent.ToJsonString() + " is said to be refused, and was read as a " + schema);
                        continue;
                    }
                    var read = JsonNode.Parse(element.GetRawText()) ?? throw new InvalidOperationException(stated + " read as null");
                    var dropped = LeftOut(sent, read, within).Order(StringComparer.Ordinal).ToArray();
                    if (!dropped.SequenceEqual(readWithout))
                    {
                        failures.Add(stated + ": " + sent.ToJsonString() + " was read without [" + string.Join(", ", dropped) + "]");
                    }
                    held++;
                    try
                    {
                        var back = JsonSerializer.SerializeToNode(JsonSerializer.Deserialize(element, type), type);
                        if (!WrittenAsRead(read, back))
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
        Assert.True(marked > 0, "No payload of the corpora is marked turned away");
        Assert.True(marked == markedRead, marked + " payloads are marked turned away, and " + markedRead + " of them were read");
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
            Assert.True(WrittenAsRead(source, back), Path.GetFileName(file) + " became " + back);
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
                // An unset model is refused when it is written, or what it writes is no value the table admits.
                wire = Required.Held(WireJson.SchemaOf(type), JsonSerializer.SerializeToElement(Activator.CreateInstance(type), type));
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

    [Fact]
    public void ANumberIsWrittenBackAsItWasRead()
    {
        Assert.True(WrittenAsRead(JsonNode.Parse("""{"total":1,"ratio":0.5}"""), JsonNode.Parse("""{"ratio":0.5,"total":1}""")));
        Assert.True(JsonNode.DeepEquals(JsonNode.Parse("1"), JsonNode.Parse("1.0")));
        Assert.False(WrittenAsRead(JsonNode.Parse("""{"total":1}"""), JsonNode.Parse("""{"total":1.0}""")));
        Assert.False(WrittenAsRead(JsonNode.Parse("""[100]"""), JsonNode.Parse("""[1e2]""")));
        Assert.False(WrittenAsRead(JsonNode.Parse("""{"ratio":0.5}"""), JsonNode.Parse("""{"ratio":0.50}""")));
    }

    /// <summary>Whether <paramref name="written"/> is <paramref name="read"/>, where each number <paramref name="read"/>
    /// holds is written as it was read: <c>1</c> is not <c>1.0</c>, and <c>0.5</c> is not <c>0.50</c>.</summary>
    private static bool WrittenAsRead(JsonNode? read, JsonNode? written) => (read, written) switch
    {
        (JsonObject before, JsonObject after) => before.Count == after.Count
            && before.All(member => after.TryGetPropertyValue(member.Key, out var value) && WrittenAsRead(member.Value, value)),
        (JsonArray before, JsonArray after) => before.Count == after.Count
            && before.Zip(after).All(pair => WrittenAsRead(pair.First, pair.Second)),
        (JsonValue before, JsonValue after) when before.GetValueKind() == JsonValueKind.Number
            => after.GetValueKind() == JsonValueKind.Number && before.ToJsonString() == after.ToJsonString(),
        _ => JsonNode.DeepEquals(read, written),
    };

    /// <summary><paramref name="payload"/> without each member a gateway stamps that <paramref name="schema"/> does not
    /// declare, as a bus leaves it out before it reads a payload.</summary>
    private static JsonNode Unstamped(string schema, JsonNode payload)
    {
        var copy = payload.DeepClone();
        if (copy is JsonObject members)
        {
            foreach (var name in members.Select(member => member.Key).Where(name => name.StartsWith('_') && !Required.Declares(schema, name)).ToArray())
            {
                members.Remove(name);
            }
        }
        return copy;
    }

    /// <summary>The members of <paramref name="read"/> that <paramref name="written"/> leaves out, each by the names of
    /// the members it is within, from <paramref name="path"/>'s, and its own, joined by dots.</summary>
    private static IEnumerable<string> LeftOut(JsonNode? read, JsonNode? written, string path) => (read, written) switch
    {
        (JsonObject before, JsonObject after) => before.SelectMany(member => after.ContainsKey(member.Key)
            ? LeftOut(member.Value, after[member.Key], Within(path, member.Key))
            : [Within(path, member.Key)]),
        (JsonArray before, JsonArray after) when before.Count == after.Count =>
            before.SelectMany((item, index) => LeftOut(item, after[index], path + "[" + index + "]")),
        _ => [],
    };

    private static string Within(string path, string name) => path.Length == 0 ? name : path + "." + name;

    /// <summary>Each frame <paramref name="node"/> states, its payload resolved, with the <c>turnedAway</c> mark of the
    /// backend step it is in.</summary>
    private static IEnumerable<(string Channel, JsonNode? Payload, ConformanceStepBackendTurnedAway? TurnedAway)> Frames(
        JsonNode? node, Dictionary<string, JsonNode?> names, ConformanceStepBackendTurnedAway? turnedAway)
    {
        if (node is JsonObject obj)
        {
            // A frame a carry step writes the proxy writes past the gateway: one the gateway never sends, for a client to
            // refuse, or one carrying its trace as only a gateway that exports writes it; its case holds what the client
            // does with it. Only an emit is marked.
            if (obj["backend"] is JsonValue backend && backend.TryGetValue<string>(out var step))
            {
                if (step == "carry")
                {
                    yield break;
                }
                turnedAway = (obj.Deserialize<ConformanceStepBackend>() ?? throw new InvalidOperationException("A backend step is null")).TurnedAway;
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
                yield return (name, Resolve(obj["payload"], names, out var payload) ? payload : null, turnedAway);
            }
            foreach (var member in obj)
            {
                foreach (var frame in Frames(member.Value, names, turnedAway))
                {
                    yield return frame;
                }
            }
        }
        else if (node is JsonArray array)
        {
            foreach (var member in array)
            {
                foreach (var frame in Frames(member, names, turnedAway))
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
            if (obj.ContainsKey("$number"))
            {
                return false;
            }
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
