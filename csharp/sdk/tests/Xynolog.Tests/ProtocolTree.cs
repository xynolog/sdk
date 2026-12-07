using System.Reflection;

namespace Xynolog.Tests;

/// <summary>The root of Protocol's printed tree, as the project names it: sdk's protocol checkout, which the tree is laid
/// over before the tests run. Every test reads the tree through <see cref="Protocol.ProtocolData"/>, given this root.</summary>
internal static class ProtocolTree
{
    internal static string Root { get; } =
        typeof(ProtocolTree).Assembly.GetCustomAttributes<AssemblyMetadataAttribute>().Single(metadata => metadata.Key == "ProtocolRoot").Value
        ?? throw new InvalidOperationException("The project names no root of Protocol's tree.");
}
