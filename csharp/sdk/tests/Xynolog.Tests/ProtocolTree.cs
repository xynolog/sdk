using System.Reflection;
using System.Text.Json;
using Xynolog.Protocol;

namespace Xynolog.Tests;

/// <summary>Protocol's printed tree: its root, and how <see cref="ProtocolData"/>, which every test reads the tree
/// through, reads a file of it.</summary>
internal static class ProtocolTree
{
    /// <summary>The root, as the project names it: sdk's protocol checkout, which the tree is laid over before the tests
    /// run.</summary>
    internal static string Root { get; } =
        typeof(ProtocolTree).Assembly.GetCustomAttributes<AssemblyMetadataAttribute>().Single(metadata => metadata.Key == "ProtocolRoot").Value
        ?? throw new InvalidOperationException("The project names no root of Protocol's tree.");

    /// <summary>The file <paramref name="file"/> of the tree laid at <paramref name="root"/>, read as
    /// <typeparamref name="T"/>. A file the tree lacks, or one <typeparamref name="T"/> does not read, throws.</summary>
    internal static T Load<T>(string root, string file) where T : class => ProtocolTable.Read<T>(File.ReadAllText(Path.Join(root, file)));

    /// <summary>The file <paramref name="file"/> of the tree laid at <paramref name="root"/>, as the JSON it is. A file the
    /// tree lacks throws.</summary>
    internal static JsonElement LoadJson(string root, string file) =>
        JsonSerializer.Deserialize<JsonElement>(File.ReadAllText(Path.Join(root, file)));
}
