using System.Text;
using Xynolog.Protocol;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog;

/// <summary>The rules read from the media types a knowledge base admits, as every SDK reads them
/// (protocol/specs/src/media-types/cases.json).</summary>
public static class MediaTypes
{
    private const string PlainText = "text/plain";
    private static readonly Dictionary<string, MediaTypesRegistryMediaTypesItem> Rows = ProtocolTables.MediaTypesRegistry.MediaTypes
        .ToDictionary(row => WireEnumConverter<SupportedMediaType>.Wire(row.MediaType), StringComparer.Ordinal);

    internal static string Base(string format) => format.AsSpan().SplitAtSemicolon().Trim().ToString().ToLowerInvariant();

    internal static string TextSource(string format)
    {
        var media = Base(format);
        return Rows.TryGetValue(media, out var row) ? row.TextSource :
            media.StartsWith("text/", StringComparison.Ordinal) ? "decode" : "none";
    }

    /// <summary>Whether the text of a resource of <paramref name="format"/> is derived from its bytes, and is its anchored
    /// text, and not decoded from them.</summary>
    internal static bool DerivesText(string format) => TextSource(format) == "derived";

    /// <summary>The format a clone of a resource takes, whose display is of this media type, or null when it has no
    /// display: the same one, bare, when a person can author it, and plain text otherwise.</summary>
    public static string CloneFormat(string? source)
    {
        var media = source is null ? PlainText : Base(source);
        return Rows.TryGetValue(media, out var row) && row.Authorable ? media : PlainText;
    }

    /// <summary>A file name made from a resource's title, for whoever proposes where its content goes: the title in lower
    /// case, every run of characters that are not a to z or 0 to 9 made one hyphen, none at either end, and then the
    /// format's extension. Null for a format the registry has no row for. A title with nothing to keep gives the extension
    /// alone, a hidden file's name, which a knowledge base refuses.</summary>
    public static string? StorageFileName(string name, string format)
    {
        ArgumentNullException.ThrowIfNull(name);
        ArgumentNullException.ThrowIfNull(format);
        if (!Rows.TryGetValue(Base(format), out var row)) return null;
        var slug = new StringBuilder();
        var separated = true;
        foreach (var character in name.ToLowerInvariant())
        {
            if (char.IsAsciiLetterOrDigit(character))
            {
                if (separated && slug.Length > 0) slug.Append('-');
                slug.Append(character);
                separated = false;
            }
            else separated = true;
        }
        return slug.Append(row.Extension).ToString();
    }

    internal static ReadOnlySpan<char> SplitAtSemicolon(this ReadOnlySpan<char> value)
    {
        var end = value.IndexOf(';');
        return end < 0 ? value : value[..end];
    }
}
