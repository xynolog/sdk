using Xynolog.Protocol;
using System.Diagnostics;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Identifiers;
using Xynolog.Serialization;
using Xynolog.Services;
using Xynolog.Types;

namespace Xynolog.Http;

/// <summary>The bus log: with XYNOLOG_BUS_LOG set, a line on standard error for each frame the transport sends or
/// receives, each read of content and each upload, in the one form every Xynolog SDK writes
/// (protocol/specs/src/service-telemetry/log-lines.json, <c>bus</c>).</summary>
internal static class BusLog
{
    private static readonly JsonDocument Table = JsonDocument.Parse(ProtocolTables.Log);
    private static readonly HashSet<string> Names = Table.RootElement.GetProperty("names").EnumerateArray()
        .Select(name => name.GetString() ?? throw new InvalidOperationException("Null withheld name")).ToHashSet(StringComparer.Ordinal);
    private static readonly ServiceTelemetryLogLinesBus Bus = ServiceTables.ServiceTelemetryLogLines.Bus;

    /// <summary>Each of the table's parts, in its order, with the one part whose placeholder its text holds.</summary>
    private static readonly (ServiceTelemetryLogLinesBusPartsItem Row, BusPart Part)[] Parts = Bus.Parts
        .Select(row => (row, Enum.GetValues<BusPart>().Single(part => row.Text.Contains(Placeholder(part), StringComparison.Ordinal))))
        .ToArray();

    internal static JsonNode? Shown(JsonNode? payload)
    {
        if (payload is JsonObject obj)
        {
            var shown = new JsonObject();
            foreach (var member in obj) shown.Add(member.Key, Names.Contains(member.Key) ? JsonValue.Create("[withheld]") : Shown(member.Value));
            return shown;
        }
        if (payload is JsonArray array) return new JsonArray(array.Select(Shown).ToArray());
        return payload?.DeepClone();
    }

    /// <summary>Writes the line of one frame sent or received on <paramref name="channel"/>, or of one read or upload of
    /// content, that travels in <paramref name="trace"/>, when the bus log is written: for what is sent, the trace it is
    /// sent with; for a frame received, the trace it is delivered in; <c>default</c> for none.</summary>
    internal static void Line(ServiceTelemetryLogLinesBusOpsItem op, string channel, ResourceId? scope, string? correlationId, JsonElement payload, ActivityContext trace)
    {
        if (Written) Console.Error.WriteLine(Text(op, channel, scope, correlationId, payload, trace));
    }

    /// <summary>Writes, when the bus log is written, the line of a frame a connection a handoff retired delivered on
    /// <paramref name="channel"/>, after the line of its receipt.</summary>
    internal static void Lingered(string channel)
    {
        if (Written) Console.Error.WriteLine(LingerText(channel));
    }

    /// <summary>The line of one frame or content operation that travels in <paramref name="trace"/>.</summary>
    internal static string Text(ServiceTelemetryLogLinesBusOpsItem op, string channel, ResourceId? scope, string? correlationId, JsonElement payload, ActivityContext trace)
    {
        var line = new StringBuilder(Head(op, channel));
        foreach (var (row, part) in Parts)
        {
            var value = part switch
            {
                BusPart.Scope => scope?.Value,
                BusPart.CorrelationId => correlationId,
                BusPart.TraceId => trace == default ? null : trace.TraceId.ToHexString(),
            };
            if (string.IsNullOrEmpty(value)) continue;
            var shown = row.Characters is long characters ? value[..(int)Math.Min(characters, value.Length)] : value;
            line.Append(row.Text.Replace(Placeholder(part), shown, StringComparison.Ordinal));
        }
        var payloadShown = JsonSerializer.SerializeToElement(Shown(JsonNode.Parse(payload.GetRawText())));
        return line.Append(' ').Append(JsonSerializer.Serialize(payloadShown, WireNumberConverter.Writing(JsonSerializerOptions.Default))).ToString();
    }

    /// <summary>The line of a frame a retired connection delivered: its head, and the table's note.</summary>
    internal static string LingerText(string channel) => Head(ServiceTelemetryLogLinesBusOpsItem.LINGER, channel) + " " + Bus.LingerNote;

    private static bool Written => !string.IsNullOrEmpty(Environment.GetEnvironmentVariable(ServiceEnvironmentVariable.XynologBusLog));

    private static string Head(ServiceTelemetryLogLinesBusOpsItem op, string channel) => Bus.Line
        .Replace("{op}", WireEnumConverter<ServiceTelemetryLogLinesBusOpsItem>.Wire(op), StringComparison.Ordinal)
        .Replace("{channel}", channel, StringComparison.Ordinal);

    private static string Placeholder(BusPart part) => "{" + WireEnumConverter<BusPart>.Wire(part) + "}";
}
