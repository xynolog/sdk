using System.Globalization;
using System.Text.Json;
using Xynolog.Annotations;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Types;
using Xunit;
using static Xynolog.Annotations.AnnotationTools;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    [Fact]
    public void AnnotationReadersRunTheSharedCases()
    {
        var table = ProtocolData.AnnotationsReaderCases(ProtocolTree.Root);
        foreach (var row in table.Cases)
        {
            var annotation = Required<Annotation>(row.Annotation);
            var selector = TargetSelector(annotation.Target);
            var reads = row.Reads;
            var agreed = new (string Reader, bool Agrees)[]
            {
                ("bodySource", reads.BodySource == BodySource(annotation.Body)?.Value),
                ("isBodyResolved", reads.IsBodyResolved == IsBodyResolved(annotation.Body)),
                ("targetSource", reads.TargetSource == TargetSource(annotation.Target).Value),
                ("targetSelector", AnnotationReadAs(reads.TargetSelector, selector)),
                ("isHighlight", reads.IsHighlight == IsHighlight(annotation)),
                ("isReference", reads.IsReference == IsReference(annotation)),
                ("isAssessment", reads.IsAssessment == IsAssessment(annotation)),
                ("isComment", reads.IsComment == IsComment(annotation)),
                ("isTag", reads.IsTag == IsTag(annotation)),
                ("commentText", reads.CommentText == CommentText(annotation)),
                ("isStubReference", reads.IsStubReference == IsStubReference(annotation)),
                ("isResolvedReference", reads.IsResolvedReference == IsResolvedReference(annotation)),
                ("exactText", reads.ExactText == ExactText(selector)),
                ("annotationExactText", reads.AnnotationExactText == AnnotationExactText(annotation)),
                ("textQuoteSelector", AnnotationReadAs(reads.TextQuoteSelector, TextQuoteSelector(selector))),
                ("entityTypes", reads.EntityTypes.SequenceEqual(EntityTypes(annotation))),
                ("tagCategory", reads.TagCategory == TagCategory(annotation)),
                ("tagSchemaId", reads.TagSchemaId == TagSchemaId(annotation)),
            };
            Assert.Equal(table.Readers.Order(), agreed.Select(reader => reader.Reader).Order());
            foreach (var (reader, agrees) in agreed)
                Assert.True(agrees, row.Why + ": " + reader);
        }
    }

    // What a reader reads, as the table states it, and as the SDK reads it: none, or the same JSON.
    private static bool AnnotationReadAs<T>(JsonElement? stated, T? read) where T : class =>
        stated is { } json ? read is not null && JsonElement.DeepEquals(json, JsonSerializer.SerializeToElement(read)) : read is null;

    // A value the table states in a type of its own, as the SDK reads that value.
    private static T AnnotationAsTheSdkReads<T>(object stated) =>
        JsonSerializer.SerializeToElement(stated, stated.GetType()).Deserialize<T>() is T read ? read : throw new InvalidOperationException("Missing " + typeof(T).Name);

    // Each body as the table's text states it: the loader keeps a number's text, so each whole number is its exact value.
    [Fact]
    public void AnnotationIdsRunTheSharedCases()
    {
        var kinds = new HashSet<string>();
        foreach (var row in ProtocolData.AnnotationsIdCases(ProtocolTree.Root).Cases)
        {
            kinds.Add(row.GetType().Name);
            switch (row)
            {
                case AnnotationsIdCasesCasesItem.Derived(var derived):
                    var id = AnnotationIdentity.Derive(ResourceId.Parse(derived.ResourceId), AnnotationAsTheSdkReads<Motivation>(derived.Motivation), derived.Anchor, derived.Body);
                    Assert.Equal(derived.Id, id.Value);
                    break;
                case AnnotationsIdCasesCasesItem.Refused(var refused):
                    var refusal = Assert.Throws<ArgumentException>(() =>
                        AnnotationIdentity.Derive(ResourceId.Parse(refused.ResourceId), AnnotationAsTheSdkReads<Motivation>(refused.Motivation), refused.Anchor, refused.Body));
                    Assert.Contains("no greater than 2^53", refusal.Message, StringComparison.Ordinal);
                    break;
            }
        }
        Assert.Equal(["Derived", "Refused"], kinds.Order(StringComparer.Ordinal));
    }

    // A whole number is the digits of the number it exactly is, however it is spelled; one past 2^53 is refused, and so
    // is one too vast to expand.
    [Theory]
    [InlineData("9007199254740992", "9007199254740992")]
    [InlineData("9007199254740992.0", "9007199254740992")]
    [InlineData("9.007199254740992e15", "9007199254740992")]
    [InlineData("1e6", "1000000")]
    [InlineData("-0", "0")]
    public void AnAnnotationIdTakesAWholeNumberAtItsExactValue(string spelled, string digits) =>
        Assert.Equal(AnnotationIdOfNumber(digits), AnnotationIdOfNumber(spelled));

    [Theory]
    [InlineData("9007199254740993")]
    [InlineData("9007199254740993.0")]
    [InlineData("9.007199254740993e15")]
    [InlineData("-9007199254740993")]
    [InlineData("1e21")]
    [InlineData("1e999999999")]
    public void AnAnnotationIdRefusesAWholeNumberPast2To53(string spelled) =>
        Assert.Contains("no greater than 2^53", Assert.Throws<ArgumentException>(() => AnnotationIdOfNumber(spelled)).Message, StringComparison.Ordinal);

    [Theory]
    [InlineData("0.5")]
    [InlineData("1e-999999999")]
    public void AnAnnotationIdRefusesANumberThatIsNotWhole(string spelled) =>
        Assert.Contains("uses whole numbers:", Assert.Throws<ArgumentException>(() => AnnotationIdOfNumber(spelled)).Message, StringComparison.Ordinal);

    // A caller's own values are what C# holds: a double is that double, and past 2^53 is refused whatever the type.
    [Fact]
    public void AnAnnotationIdRefusesAWholeNumberACallerGivesPast2To53WhateverItsType()
    {
        foreach (var given in new object[] { 9007199254740993L, -9007199254740993L, long.MinValue, ulong.MaxValue, 9007199254740993m, 9007199254740994.0, -9007199254740994.0, 1e21 })
            Assert.Contains("no greater than 2^53", Assert.Throws<ArgumentException>(() => AnnotationIdOfValue(given)).Message, StringComparison.Ordinal);
        Assert.Equal(AnnotationIdOfValue(9007199254740992L), AnnotationIdOfValue(9007199254740992.0));
        Assert.Equal(AnnotationIdOfValue(-9007199254740992L), AnnotationIdOfValue(-9007199254740992.0));
    }

    // A builder's body holds no number: one beside a textual body's members is not read, so it never reaches the id.
    [Fact]
    public void AnAnnotationBuildersBodyCarriesNoNumberToItsId()
    {
        var body = Required<AnnotationBodies>(JsonDocument.Parse("""{"type":"TextualBody","value":"x","n":9007199254740993}""").RootElement);
        var built = AnnotationOfResource(new OfResource(ResourceId.Parse("res-1"), Motivation.Commenting, null, body), new TestClock());
        Assert.DoesNotContain("9007199254740993", JsonSerializer.Serialize(built.Body), StringComparison.Ordinal);
    }

    private static AnnotationId AnnotationIdOfNumber(string number) =>
        AnnotationIdOf(JsonDocument.Parse("{\"n\":" + number + "}").RootElement);

    private static AnnotationId AnnotationIdOfValue(object number) =>
        AnnotationIdOf(JsonSerializer.SerializeToElement(new Dictionary<string, object> { ["n"] = number }));

    private static AnnotationId AnnotationIdOf(JsonElement body) =>
        AnnotationIdentity.Derive(ResourceId.Parse("res-1"), Motivation.Commenting, "", body);

    [Theory]
    [InlineData("cases")]
    [InlineData("resources")]
    public void AnnotationBuildersRunTheSharedCases(string section)
    {
        var table = ProtocolData.AnnotationsBuilderCases(ProtocolTree.Root);
        var clock = new TestClock();
        if (section == "resources")
        {
            foreach (var row in table.Resources)
            {
                var generator = row.Generator is { } agent ? AnnotationAsTheSdkReads<Agent>(agent) : null;
                var input = new OfResource(ResourceId.Parse(row.ResourceId), AnnotationAsTheSdkReads<Motivation>(row.Motivation), generator, Bodies(row.Body));
                ExpectAnnotation(AnnotationOfResource(input, clock), row.Annotation, row.Why, clock);
            }
            return;
        }

        Assert.Equal("cases", section);
        foreach (var row in table.Cases)
        {
            switch (row)
            {
                case AnnotationsBuilderCasesCasesItem.TextBuilt(var built):
                    ExpectAnnotation(AnnotationOfSpan(Input(built.ResourceId, built.Motivation, built.Generator, Required<TextSpan>(built.Span), new Spanned.Text(built.Text), built.Body), clock),
                        built.Annotation, built.Why, clock);
                    break;
                case AnnotationsBuilderCasesCasesItem.PdfBuilt(var built):
                    ExpectAnnotation(AnnotationOfSpan(Input(built.ResourceId, built.Motivation, built.Generator, Required<TextSpan>(built.Span), new Spanned.Anchored(Required<AnchoredText>(built.Anchored)), built.Body), clock),
                        built.Annotation, built.Why, clock);
                    break;
                case AnnotationsBuilderCasesCasesItem.TextRefused(var refused):
                    ExpectRefused(refused.ResourceId, refused.Motivation, refused.Generator, refused.Span, new Spanned.Text(refused.Text), refused.Body, refused.Refused);
                    break;
                case AnnotationsBuilderCasesCasesItem.PdfRefused(var refused):
                    ExpectRefused(refused.ResourceId, refused.Motivation, refused.Generator, refused.Span, new Spanned.Anchored(Required<AnchoredText>(refused.Anchored)), refused.Body, refused.Refused);
                    break;
            }
        }

        void ExpectRefused(string resource, AnnotationsBuilderCasesMotivation motivation, AnnotationsBuilderCasesGenerator generator, AnnotationsBuilderCasesSpan stated, Spanned source, JsonElement? body, string code)
        {
            TextSpan span;
            try { span = AnnotationAsTheSdkReads<TextSpan>(stated); }
            catch (JsonException)
            {
                // TextSpan's offsets are whole and not negative, so a fraction or a negative offset is refused as it is read,
                // before any builder is called: that refusal is the table's refusal of a span out of range.
                Assert.Equal("span-out-of-range", code);
                return;
            }
            var input = Input(resource, motivation, generator, span, source, body);
            Assert.Equal(code, Assert.Throws<SpanRefusedError>(() => AnnotationOfSpan(input, clock)).Code);
        }

        static OfSpan Input(string resource, AnnotationsBuilderCasesMotivation motivation, AnnotationsBuilderCasesGenerator generator, TextSpan span, Spanned source, JsonElement? body) =>
            new(ResourceId.Parse(resource), AnnotationAsTheSdkReads<Motivation>(motivation), AnnotationAsTheSdkReads<Agent>(generator), span, source, Bodies(body));

        static AnnotationBodies? Bodies(JsonElement? body) => body is { } stated ? Required<AnnotationBodies>(stated) : null;

        static void ExpectAnnotation(Annotation annotation, JsonElement expected, string why, TimeProvider clock)
        {
            Assert.Equal(clock.GetUtcNow(), DateTimeOffset.Parse(annotation.Created, CultureInfo.InvariantCulture));
            var actual = JsonSerializer.SerializeToNode(annotation)?.AsObject() ?? throw new InvalidOperationException("No annotation");
            Assert.True(actual.Remove("created"));
            Assert.True(JsonElement.DeepEquals(expected, JsonSerializer.SerializeToElement(actual)), why + ": " + actual.ToJsonString());
        }
    }

    [Fact]
    public void QuoteRecoveryRunsTheSharedCases()
    {
        var methods = new HashSet<string>();
        var qualities = new HashSet<string>();
        foreach (var row in ProtocolData.AnnotationsReconcileCases(ProtocolTree.Root).Cases)
        {
            var result = Reconcile(row.Text, Required<QuotedText>(row.Quoted));
            if (row.Reconciled is not { } expected)
            {
                Assert.Null(result);
                continue;
            }
            Assert.NotNull(result);
            Assert.Equal(Required<ReconciledSpan>(expected), result);
            Assert.True(JsonElement.DeepEquals(expected, JsonSerializer.SerializeToElement(result)), row.Why);
            methods.Add(AnnotationMember(expected, "anchorMethod"));
            if (expected.TryGetProperty("matchQuality", out var quality))
                qualities.Add(quality.GetString() ?? throw new InvalidOperationException("Missing quality"));

            // A reconciled span is one the builder takes as it is.
            var built = AnnotationOfSpan(new OfSpan(ResourceId.Parse("res-1"), Motivation.Highlighting,
                new Agent.AgentSoftware(new AgentSoftware { Provider = "ollama", Model = "gemma3" }), result, new Spanned.Text(row.Text)));
            var quote = TextQuoteSelector(TargetSelector(built.Target)) ?? throw new InvalidOperationException("No quote selector");
            Assert.Equal(AnnotationMember(expected, "exact"), quote.Exact);
            Assert.Equal(expected.TryGetProperty("prefix", out var prefix) ? prefix.GetString() : null, quote.Prefix);
            Assert.Equal(expected.TryGetProperty("suffix", out var suffix) ? suffix.GetString() : null, quote.Suffix);
        }
        Assert.Equal(Enum.GetNames<AnchorMethod>().Select(JsonNamingPolicy.KebabCaseLower.ConvertName).Order(), methods.Order());
        Assert.Equal(Enum.GetNames<MatchQuality>().Select(JsonNamingPolicy.KebabCaseLower.ConvertName).Order(), qualities.Order());
    }

    // A text member of a value the table states as JSON.
    private static string AnnotationMember(JsonElement value, string name) =>
        value.GetProperty(name).GetString() ?? throw new InvalidOperationException("Missing " + name);

    [Fact]
    public void PdfLocationRunsTheSharedCases()
    {
        foreach (var row in ProtocolData.AnnotationsPdfLocateCases(ProtocolTree.Root).Cases)
        {
            var (items, rectangles) = PdfLocation.Locate(Required<AnchoredText>(row.Anchored), row.Span.Start, row.Span.End);
            var overlapping = JsonSerializer.SerializeToElement(items).EnumerateArray().ToArray();
            Assert.True(row.Overlapping.Count == overlapping.Length && row.Overlapping.Zip(overlapping).All(item => JsonElement.DeepEquals(item.First, item.Second)), row.Why);
            Assert.Equal(row.Rects.Select(rect => (rect.Page, rect.X, rect.Y, rect.Width, rect.Height)),
                rectangles.Select(rect => (rect.Page, rect.X, rect.Y, rect.Width, rect.Height)));
            Assert.Equal(row.Fragments, rectangles.Select(PdfLocation.Fragment));
        }
    }

    [Fact]
    public void TextOffsetsRunTheSharedCasesInBothDirections()
    {
        foreach (var row in ProtocolData.TextOffsetCases(ProtocolTree.Root).Cases)
        {
            var text = new ScalarText(row.Text);
            Assert.Equal(row.CodePoints, text.Length);
            foreach (var span in row.Spans)
            {
                var quote = new ScalarText(span.Exact);
                var found = text.Places(quote).ElementAt(checked((int)span.Occurrence) - 1);
                var start = checked((int)span.Start);
                var end = checked((int)span.End);
                Assert.Equal(start, found);
                Assert.Equal(end, found + quote.Length);
                Assert.Equal(span.Exact, text.Slice(start, end));
            }
        }
    }
}
