using System.Text;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog.Resources;

/// <summary>A resource's anchored text: the text of a PDF, or of another file whose text is not its bytes, with where each
/// word is. It is one of the resource's files, which <c>Browse.ResourceAnchoredTextAsync</c> asks for and unpacks. This
/// unpacks one that a program holds already (protocol/specs/src/text/unpack-cases.json).</summary>
public static class AnchoredTexts
{
    private static readonly UTF8Encoding Utf8 = new(encoderShouldEmitUTF8Identifier: false, throwOnInvalidBytes: true);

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
