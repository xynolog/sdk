using System.Text.Json;
using Xynolog.Annotations;
using Xynolog.Errors;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>The text under a rectangle on a page, held to the cases of
/// protocol/specs/src/annotations/text-under-cases.json.</summary>
public sealed class TextUnderTests
{
    [Fact]
    public void TheTextUnderARectangleRunsTheSharedCases()
    {
        var cases = ProtocolData.AnnotationsTextUnderCases(ProtocolTree.Root).Cases;
        Assert.Contains(cases, row => row is AnnotationsTextUnderCasesCasesItem.Answered);
        Assert.Contains(cases, row => row is AnnotationsTextUnderCasesCasesItem.Refused);
        foreach (var row in cases)
        {
            switch (row)
            {
                case AnnotationsTextUnderCasesCasesItem.Answered(var answered):
                    var under = AnnotationTools.TextUnder(Anchored(answered.Anchored), Rectangle(answered.Rect));
                    Assert.True(answered.Under == under, answered.Why + ": " + under);
                    break;
                case AnnotationsTextUnderCasesCasesItem.Refused(var refused):
                    var error = Assert.Throws<SpanRefusedError>(() => AnnotationTools.TextUnder(Anchored(refused.Anchored), Rectangle(refused.Rect)));
                    Assert.True(refused.Refused == error.Code, refused.Why + ": " + error.Code);
                    break;
            }
        }
    }

    private static AnchoredText Anchored(JsonElement stated) =>
        stated.Deserialize<AnchoredText>() ?? throw new InvalidOperationException("A case's anchored text is null");

    private static PdfCoordinate Rectangle(AnnotationsTextUnderCasesPdfCoordinate stated) =>
        new() { Page = stated.Page, X = stated.X, Y = stated.Y, Width = stated.Width, Height = stated.Height };
}
