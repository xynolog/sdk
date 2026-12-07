using System.Text.Json;

namespace Xynolog.Protocol;

internal static class ProtocolTable
{
    internal static T Read<T>(string table) where T : class =>
        JsonSerializer.Deserialize<T>(table) ?? throw new InvalidOperationException("A Protocol table is null.");

    /// <summary>The file <paramref name="file"/> of Protocol's printed tree laid at <paramref name="root"/>, read as
    /// <typeparamref name="T"/>. A file the tree lacks, or one <typeparamref name="T"/> does not read, throws.</summary>
    internal static T Load<T>(string root, string file) where T : class => Read<T>(File.ReadAllText(Path.Join(root, file)));

    /// <summary>The file <paramref name="file"/> of Protocol's printed tree laid at <paramref name="root"/>, as the JSON
    /// it is. A file the tree lacks throws.</summary>
    internal static JsonElement LoadJson(string root, string file) =>
        JsonSerializer.Deserialize<JsonElement>(File.ReadAllText(Path.Join(root, file)));
}
