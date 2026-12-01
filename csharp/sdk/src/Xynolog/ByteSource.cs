namespace Xynolog.Types;

/// <summary>Bytes an upload sends, the same bytes from the first each time it sends them: a file the host holds
/// (<see cref="Held"/>), or bytes the caller gives a way to open (<see cref="Produced"/>).</summary>
public partial record ByteSource;

/// <summary>Makes an upload's bytes of bytes the caller holds in memory.</summary>
public static class ByteSources
{
    /// <summary>A source of <paramref name="bytes"/>, held whole, which states their length. Each opening reads the same
    /// array, so it is not to be changed while an upload of it is sent.</summary>
    public static ByteSource.Produced ByteSourceOf(byte[] bytes)
    {
        ArgumentNullException.ThrowIfNull(bytes);
        return new(() => new MemoryStream(bytes, writable: false), bytes.LongLength);
    }
}
