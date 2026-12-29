using System.Text;
using Xynolog.Errors;
using Xynolog.Types;

namespace Xynolog.Annotations;

public static partial class AnnotationTools
{
    // A rectangle drawn by hand runs over the edges of the lines beside the ones it is meant for, and clips a word it
    // is not meant for: an item is under it when it has this much of the item's area.
    private const double Covered = 0.5;

    /// <summary>
    /// The text under a rectangle on a page of a PDF, for the quote of an annotation drawn there: the items at least
    /// half of which it covers, in the text's order, each whole. Between two of them stands the text's own white
    /// space, or one space for words the rectangle missed. It is empty where the rectangle covers none, and then the
    /// annotation has no quote.
    /// </summary>
    /// <param name="anchored">The PDF's anchored text.</param>
    /// <param name="rectangle">The rectangle, measured as the text's items are.</param>
    /// <exception cref="SpanRefusedError">An item of the anchored text is no stretch of its text.</exception>
    public static string TextUnder(AnchoredText anchored, PdfCoordinate rectangle)
    {
        var text = new ScalarText(anchored.Text);
        RefuseStrays(anchored, text);
        var quoted = new StringBuilder();
        long? quotedTo = null;
        foreach (var item in anchored.Items.Where(item => IsUnder(rectangle, item)).OrderBy(item => item.Start))
        {
            if (quotedTo is long end)
            {
                var gap = text.Slice((int)Math.Min(end, item.Start), (int)item.Start);
                quoted.Append(string.IsNullOrWhiteSpace(gap) ? gap : " ");
            }
            quoted.Append(text.Slice((int)item.Start, (int)item.End));
            quotedTo = item.End;
        }
        return quoted.ToString().Trim();
    }

    /// <summary>Whether an item is under a rectangle. An item of no area never is.</summary>
    private static bool IsUnder(PdfCoordinate rectangle, PdfTextItem item)
    {
        var width = Math.Min(item.X + item.Width, rectangle.X + rectangle.Width) - Math.Max(item.X, rectangle.X);
        var height = Math.Min(item.Y + item.Height, rectangle.Y + rectangle.Height) - Math.Max(item.Y, rectangle.Y);
        return item.Page == rectangle.Page && width > 0 && height > 0 && width * height >= Covered * item.Width * item.Height;
    }

    /// <summary>
    /// Refuses an anchored text that has an item which is no stretch of its text. The items are what say where the
    /// text is on a page, by their own offsets, so one such item leaves none of them to be believed.
    /// </summary>
    private static void RefuseStrays(AnchoredText anchored, ScalarText text)
    {
        if (anchored.Items.Any(item => !ValidSpan(item.Start, item.End, text.Length)))
            throw Refused(SpanRefusal.ItemOutOfRange);
    }
}
