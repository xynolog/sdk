namespace Xynolog.Types;

/// <summary>Bytes opened afresh each time they are sent: <see cref="Open"/> gives a stream of them from the first byte,
/// which whoever opened it disposes, and <see cref="Length"/> states how many there are, when that is known.</summary>
public sealed partial record ByteSource
{
    /// <summary>A source of <paramref name="bytes"/>, held whole, which states their length. Each opening reads the same
    /// array, so it is not to be changed while an upload of it is sent.</summary>
    public static ByteSource FromBytes(byte[] bytes)
    {
        ArgumentNullException.ThrowIfNull(bytes);
        return new(() => new MemoryStream(bytes, writable: false), bytes.LongLength);
    }
}
