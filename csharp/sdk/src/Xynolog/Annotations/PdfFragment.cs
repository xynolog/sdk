using System.Globalization;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog.Annotations;

// A rectangle on a page of a PDF, written as a FragmentSelector and read from one. A rectangle is in PDF points from the
// bottom-left corner of its page, y growing upward. A selector's value has the parameters of RFC 3778, page and viewrect,
// and not its rectangle, which the RFC measures from the page's top left corner. How a value is written and read is
// Protocol's own rule: protocol/specs/src/annotations/pdf-fragment-cases.json holds it, for this and for every other SDK.
public static partial class AnnotationTools
{
    /// <summary>What the selector of a rectangle on a page of a PDF conforms to.</summary>
    private const string PdfFragments = "http://tools.ietf.org/rfc/rfc3778";

    /// <summary>The greatest page a <see cref="PdfCoordinate"/> has. The first is 1.</summary>
    private const long LastPage = 9007199254740991;

    /// <summary>
    /// The selector of a rectangle on a page of a PDF, for an annotation drawn there. <see cref="PdfRectangle"/> reads it
    /// back as the same rectangle.
    /// </summary>
    /// <param name="rectangle">The rectangle.</param>
    /// <exception cref="ArgumentException">No reader would find the rectangle: its page is below 1 or above
    /// 9007199254740991, or one of its numbers is not finite.</exception>
    public static FragmentSelector PdfFragment(PdfCoordinate rectangle)
    {
        if (rectangle.Page is < 1 or > LastPage)
            throw new ArgumentException(FormattableString.Invariant($"{rectangle.Page} is no page of a PDF: the first is 1, and the last {LastPage}."), nameof(rectangle));
        double[] viewrect = [rectangle.X, rectangle.Y, rectangle.Width, rectangle.Height];
        if (!viewrect.All(double.IsFinite))
            throw new ArgumentException(FormattableString.Invariant($"{rectangle.X},{rectangle.Y},{rectangle.Width},{rectangle.Height} is no rectangle on a page of a PDF: its numbers are not all finite."), nameof(rectangle));
        return new FragmentSelector
        {
            ConformsTo = PdfFragments,
            Value = FormattableString.Invariant($"page={rectangle.Page}&viewrect={string.Join(',', viewrect.Select(WireNumberConverter.DecimalText))}"),
        };
    }

    /// <summary>
    /// The rectangle on a page of a PDF that a selector finds. It is null where the selector finds none: a recording's
    /// selector, or one whose value lacks a <c>page</c> or a <c>viewrect</c> or has one that is none. What the selector
    /// conforms to is not read.
    /// </summary>
    /// <param name="selector">The selector.</param>
    public static PdfCoordinate? PdfRectangle(FragmentSelector selector)
    {
        string? Parameter(string name) =>
            selector.Value.Split('&').FirstOrDefault(piece => piece.StartsWith(name + "=", StringComparison.Ordinal))?[(name.Length + 1)..];
        if (Parameter("page") is not { } digits || !IsDigits(digits)
            || !long.TryParse(digits, NumberStyles.None, CultureInfo.InvariantCulture, out var page) || page is < 1 or > LastPage)
            return null;
        if (Parameter("viewrect")?.Split(',').Select(ViewrectNumber).ToArray() is not [{ } x, { } y, { } width, { } height])
            return null;
        return new PdfCoordinate { Page = page, X = x, Y = y, Width = width, Height = height };
    }

    /// <summary>Whether <paramref name="text"/> is digits, <c>0</c> to <c>9</c> alone, and has one.</summary>
    private static bool IsDigits(string text) => text.Length > 0 && text.All(char.IsAsciiDigit);

    /// <summary>
    /// The number of a <c>viewrect</c> that <paramref name="text"/> is: a minus sign or not, digits, and a point and digits
    /// or not. .NET reads more than that as a number (<c>+1</c>, <c>1e2</c>, <c>.5</c>), and one past the greatest double as
    /// an infinity: each is none.
    /// </summary>
    private static double? ViewrectNumber(string text)
    {
        var magnitude = text.StartsWith('-') ? text[1..] : text;
        if (!magnitude.Split('.', 2).All(IsDigits)) return null;
        var number = double.Parse(text, CultureInfo.InvariantCulture);
        return double.IsFinite(number) ? number : null;
    }
}
