using System.Diagnostics.CodeAnalysis;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog.Resources;

/// <summary>A resource's anchored text: the text of a PDF, or of another file whose text is not its bytes, with where each
/// word is. It is one of the resource's files. These say which (protocol/specs/src/text/anchored-text-cases.json), and read
/// that file's bytes (protocol/specs/src/text/unpack-cases.json), as every SDK does. <c>Browse.ResourceAnchoredTextAsync</c>
/// finds the file, reads it and unpacks it.</summary>
public static class AnchoredTexts
{
    private static readonly UTF8Encoding Utf8 = new(encoderShouldEmitUTF8Identifier: false, throwOnInvalidBytes: true);

    /// <summary>
    /// Whether a reader of <paramref name="resource"/> has an anchored text to take: its <paramref name="checksum"/>, or
    /// why there is none, <paramref name="absent"/>. The one to take says it was read from the display's bytes, wherever
    /// it is among the representations. One read from other bytes would put its words where they are not, and is passed
    /// over. There is none to take of a display whose media type has no anchored text (<c>no-map</c>), nor where none was
    /// read from its bytes (<c>not-yet</c>).
    /// </summary>
    public static bool AnchoredTextChecksum(ResourceDescriptor resource, [NotNullWhen(true)] out string? checksum,
        [NotNullWhen(false)] out AnchoredTextAbsent? absent)
    {
        checksum = null;
        absent = null;
        if (ResourceReaders.PrimaryRepresentation(resource) is not { } display || !MediaTypes.DerivesText(display.MediaType))
        {
            absent = new AnchoredTextAbsent { Kind = AnchoredTextAbsentKind.NoMap };
            return false;
        }
        if (display.Checksum is { } read)
            checksum = ResourceReaders.Representations(resource)
                .FirstOrDefault(held => held.Rel == RepresentationRel.AnchoredText && held.ContentChecksum == read && held.Checksum is not null)?.Checksum;
        if (checksum is not null) return true;
        absent = new AnchoredTextAbsent { Kind = AnchoredTextAbsentKind.NotYet };
        return false;
    }

    /// <summary>
    /// The bytes of an anchored text unpacked: the text with an item for each word, in the file's order, and what the file
    /// says of how it was read; or the decline that says why there is none. A file is taken whole or refused whole.
    /// </summary>
    /// <exception cref="TransportError">The file is no JSON, is not of the shape <c>PageAnchoredText</c>, or has a word that
    /// is no stretch of its text: the error's code is <c>error</c>.</exception>
    public static ExtractionOutcome UnpackAnchoredText(ReadOnlySpan<byte> data)
    {
        JsonElement value;
        try { value = ReceivedJson.Read(Utf8.GetString(data)); }
        catch (Exception error) when (error is JsonException or DecoderFallbackException) { throw NoAnchoredText("it is no JSON"); }
        if (!Required.TryRead<PageAnchoredText>(value, out var packed, out var fault)) throw NoAnchoredText(fault.Said());
        return packed switch
        {
            PageAnchoredText.PageAnchoredTextDeclined(var declined) =>
                new ExtractionOutcome.ExtractionDeclined(new ExtractionDeclined { Declined = declined.Declined }),
            PageAnchoredText.PageAnchoredTextExtracted(var extracted) => new ExtractionOutcome.ExtractedText(new ExtractedText
            {
                Text = extracted.Text,
                Items = Items(extracted),
                Method = extracted.Method,
                PdfClass = extracted.PdfClass,
                OcrConfidence = extracted.OcrConfidence,
                UnreadPages = extracted.UnreadPages,
            }),
        };
    }

    /// <summary>The checksum a representation of <paramref name="bytes"/> states: their SHA-256, in lowercase
    /// hexadecimal.</summary>
    internal static string ChecksumOf(ReadOnlySpan<byte> bytes) => Convert.ToHexStringLower(SHA256.HashData(bytes));

    private static List<PdfTextItem> Items(PageAnchoredTextExtracted extracted)
    {
        var length = extracted.Text.EnumerateRunes().Count();
        var items = new List<PdfTextItem>();
        foreach (var (at, line) in extracted.Lines.Index())
            foreach (var (place, word) in line.Words.Index())
            {
                // A word is [x, width, start, end].
                if (word is not [var x, var width, var start, var end] || !double.IsInteger(start) || !double.IsInteger(end)
                    || start < 0 || start >= end || end > length)
                    throw NoAnchoredText($"its `lines[{at}].words[{place}]` is no stretch of its text");
                items.Add(new PdfTextItem { Start = (long)start, End = (long)end, Page = line.P, X = x, Y = line.Y, Width = width, Height = line.H });
            }
        return items;
    }

    private static TransportError NoAnchoredText(string why) => new(TransportErrorCode.Error, "The file is not an anchored text: " + why);
}
