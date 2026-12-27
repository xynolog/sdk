using Xynolog.Annotations;
using Xynolog.Errors;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed class TextUnderTests
{
    [Fact]
    public void AnAnchoredTextWithAnItemOutsideItIsRefusedWhereverTheRectangleIs()
    {
        var outside = new PdfTextItem { Start = 0, End = 6, Page = 1, X = 72, Y = 700, Width = 30, Height = 12 };
        var elsewhere = new PdfCoordinate { Page = 2, X = 0, Y = 0, Width = 10, Height = 10 };
        var refused = Assert.Throws<SpanRefusedError>(() =>
            AnnotationTools.TextUnder(new AnchoredText { Text = "Hello", Items = [outside] }, elsewhere));
        Assert.Equal(SpanRefusal.ItemOutOfRange, refused.Code);
    }
}
