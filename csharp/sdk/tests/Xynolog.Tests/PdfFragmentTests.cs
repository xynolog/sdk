using System.Text.Json;
using Xynolog.Annotations;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>A rectangle on a page of a PDF as a <c>FragmentSelector</c> and back, held to
/// protocol/specs/src/annotations/pdf-fragment-cases.json: the table every SDK's pair runs. No JSON text is a NaN or an
/// infinity, so what the writer does with one is held here, with a negative zero and the round trip.</summary>
public sealed class PdfFragmentTests
{
    /// <summary>A rectangle around a line of text.</summary>
    private static readonly PdfCoordinate ALine = new() { Page = 1, X = 72, Y = 700, Width = 240, Height = 12 };

    [Fact]
    public void TheFunctionsOfAPdfsRectangleAreTheOnesTheTableNames() =>
        Assert.Equal(new[] { "pdfRectangle", "pdfFragment" }, ProtocolData.AnnotationsPdfFragmentCases(ProtocolTree.Root).Functions);

    [Fact]
    public void ASelectorFindsTheRectangleTheTableSays()
    {
        var cases = ProtocolData.AnnotationsPdfFragmentCases(ProtocolTree.Root).Read;
        Assert.Contains(cases, row => row.Rectangle is not null);
        Assert.Contains(cases, row => row.Rectangle is null);
        foreach (var row in cases)
        {
            var found = AnnotationTools.PdfRectangle(Selector(row.Selector));
            Assert.True(found == (row.Rectangle is { } stated ? Rectangle(stated) : null), row.Why + ": " + found);
        }
    }

    [Fact]
    public void ARectangleIsWrittenOrRefusedAsTheTableSays()
    {
        var (written, refused) = (0, 0);
        foreach (var row in ProtocolData.AnnotationsPdfFragmentCases(ProtocolTree.Root).Written)
        {
            switch (row)
            {
                case AnnotationsPdfFragmentCasesWrittenItem.Written(var stated):
                    written++;
                    var selector = AnnotationTools.PdfFragment(Rectangle(stated.Rectangle));
                    Assert.True(selector == Selector(stated.Selector), stated.Why + ": " + selector.Value);
                    break;
                case AnnotationsPdfFragmentCasesWrittenItem.Refused(var stated):
                    // No PdfCoordinate has a page that is not whole. One of any other page can be made, and is refused
                    // where it is written.
                    if (Made(stated.Rectangle) is not { } rectangle) break;
                    refused++;
                    Assert.Throws<ArgumentException>(() => AnnotationTools.PdfFragment(rectangle));
                    break;
            }
        }
        Assert.True(written > 0 && refused > 0);
    }

    [Theory]
    [InlineData(double.NaN)]
    [InlineData(double.PositiveInfinity)]
    [InlineData(double.NegativeInfinity)]
    public void ARectangleWithANumberThatIsNotFiniteIsRefused(double none)
    {
        foreach (var rectangle in new[] { ALine with { X = none }, ALine with { Y = none }, ALine with { Width = none }, ALine with { Height = none } })
            Assert.Throws<ArgumentException>(() => AnnotationTools.PdfFragment(rectangle));
    }

    [Fact]
    public void ANegativeZeroIsWrittenAs0() =>
        Assert.Equal("page=1&viewrect=0,700,240,12", AnnotationTools.PdfFragment(ALine with { X = double.NegativeZero }).Value);

    [Fact]
    public void ASelectorFindsTheRectangleItWasWrittenOf()
    {
        // Every power of two there is, where the fewest digits that read back as a double are the hardest to find.
        for (var exponent = -1074; exponent < 1024; exponent++)
        {
            var power = Math.ScaleB(1, exponent);
            var rectangle = new PdfCoordinate { Page = 1, X = power, Y = -power, Width = power / 3, Height = power * 1.1 };
            Assert.Equal(rectangle, AnnotationTools.PdfRectangle(AnnotationTools.PdfFragment(rectangle)));
        }
    }

    private static FragmentSelector Selector(JsonElement stated) =>
        stated.Deserialize<FragmentSelector>() ?? throw new InvalidOperationException("A case's selector is null");

    private static PdfCoordinate Rectangle(AnnotationsPdfFragmentCasesPdfCoordinate stated) =>
        new() { Page = stated.Page, X = stated.X, Y = stated.Y, Width = stated.Width, Height = stated.Height };

    /// <summary>The rectangle a refused case states, or null where the SDK's own type holds none such.</summary>
    private static PdfCoordinate? Made(JsonElement stated)
    {
        double Number(string name) => stated.GetProperty(name).GetDouble();
        return stated.GetProperty("page").TryGetInt64(out var page)
            ? new() { Page = page, X = Number("x"), Y = Number("y"), Width = Number("width"), Height = Number("height") }
            : null;
    }
}
