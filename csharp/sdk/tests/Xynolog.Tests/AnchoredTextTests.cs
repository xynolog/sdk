using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Resources;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

// A resource's anchored text, chosen, read and unpacked: the two tables every SDK keeps to, and what a read does when the
// file a description names is not there, or holds other bytes.
public sealed partial class TransportTests
{
    // Two anchored texts, each the smallest there is.
    private const string NoTextLayer = """{"declined":"no-text-layer"}""";
    private const string Encrypted = """{"declined":"encrypted"}""";

    private static readonly (HttpStatusCode Status, string Body) Gone = (HttpStatusCode.NotFound, """{"error":"gone","code":"not-found"}""");
    private static readonly (HttpStatusCode Status, string Body) Another = (HttpStatusCode.OK, Encrypted);

    [Fact]
    public void UnpackingAnAnchoredTextRunsTheSharedCases()
    {
        var cases = ProtocolData.TextUnpackCases(ProtocolTree.Root).Cases;
        Assert.Contains(cases, row => row is TextUnpackCasesCasesItem.Unpacked);
        Assert.Contains(cases, row => row is TextUnpackCasesCasesItem.Refused);
        foreach (var row in cases)
        {
            switch (row)
            {
                case TextUnpackCasesCasesItem.Unpacked(var taken):
                    // What the file does not say is absent from what is written.
                    var unpacked = JsonSerializer.SerializeToElement(AnchoredTexts.UnpackAnchoredText(Encoding.UTF8.GetBytes(taken.Packed)));
                    Assert.True(JsonElement.DeepEquals(taken.Unpacked, unpacked), taken.Why + ": " + unpacked.GetRawText());
                    break;
                case TextUnpackCasesCasesItem.Refused(var refused):
                    var error = Assert.Throws<TransportError>(() => AnchoredTexts.UnpackAnchoredText(Encoding.UTF8.GetBytes(refused.Packed)));
                    Assert.True(error.Code == TransportErrorCode.Error, refused.Why + ": " + error.Code);
                    Assert.StartsWith("The file is not an anchored text: ", error.Message);
                    break;
            }
        }
    }

    [Fact]
    public void ARefusedAnchoredTextSaysWhatIsWrongWithIt()
    {
        const string stray = """{"text":"Ada","lines":[{"p":1,"y":0,"h":1,"words":[[0,1,0,3]]},{"p":1,"y":0,"h":1,"words":[[0,1,0,3],[0,1,3,4]]}],"method":"ocr"}""";
        (byte[] Packed, string Why)[] faults =
        [
            (Encoding.UTF8.GetBytes("no text at all"), "it is no JSON"),
            // A byte that no UTF-8 has, inside a string of what is JSON otherwise.
            ([.. Encoding.UTF8.GetBytes("{\"declined\":\""), 0xff, .. Encoding.UTF8.GetBytes("\"}")], "it is no JSON"),
            (Encoding.UTF8.GetBytes("""{"text":"Ada","lines":[]}"""), "it has no `method`"),
            (Encoding.UTF8.GetBytes(stray), "its `lines[1].words[1]` is no stretch of its text"),
        ];
        foreach (var (packed, why) in faults)
            Assert.Equal("The file is not an anchored text: " + why, Assert.Throws<TransportError>(() => AnchoredTexts.UnpackAnchoredText(packed)).Message);
    }

    /// <summary>The text of a resource is the one the table says, and a read takes it by its checksum. Where there is none
    /// to take, the answer says so, and no file is read.</summary>
    [Fact]
    public async Task ChoosingAnAnchoredTextRunsTheSharedCases()
    {
        var cases = ProtocolData.TextAnchoredTextCases(ProtocolTree.Root).Cases;
        Assert.Contains(cases, row => row is TextAnchoredTextCasesCasesItem.Taken);
        Assert.Contains(cases, row => row is TextAnchoredTextCasesCasesItem.Absent);
        foreach (var row in cases)
        {
            switch (row)
            {
                case TextAnchoredTextCasesCasesItem.Taken(var stated):
                    Assert.True(AnchoredTexts.AnchoredTextChecksum(Required<ResourceDescriptor>(stated.Resource), out var checksum, out var none), stated.Why);
                    Assert.Equal((stated.Taken, null), (checksum, none));
                    var read = await ReadingTextAsync([stated.Resource], (HttpStatusCode.Forbidden, "{}"));
                    Assert.Equal(TransportErrorCode.Forbidden, read.Failure?.Code);
                    Assert.Equal((1, stated.Taken), (read.Described, Assert.Single(read.Files)));
                    break;
                case TextAnchoredTextCasesCasesItem.Absent(var stated):
                    var kind = JsonSerializer.SerializeToElement(stated.Absent).Deserialize<AnchoredTextAbsentKind>();
                    Assert.False(AnchoredTexts.AnchoredTextChecksum(Required<ResourceDescriptor>(stated.Resource), out var taken, out var absent), stated.Why);
                    Assert.Equal((null, kind), (taken, absent.Kind));
                    var unread = await ReadingTextAsync([stated.Resource]);
                    Assert.Equal(new AnchoredTextAnswer.AnchoredTextAbsent(new AnchoredTextAbsent { Kind = kind }), unread.Answer);
                    Assert.Equal((1, 0), (unread.Described, unread.Files.Count));
                    break;
            }
        }
    }

    /// <summary>The file may be written over between the description and the read. What is there now is what a new
    /// description names, so it is asked for once more.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task AnAnchoredTextGoneOrAnotherIsReadAsANewDescriptionNamesIt(bool another)
    {
        var read = await ReadingTextAsync([APaper(NoTextLayer), APaper(Encrypted)], another ? Another : Gone, (HttpStatusCode.OK, Encrypted));
        Assert.Equal(new AnchoredTextAnswer.ExtractionDeclined(new ExtractionDeclined { Declined = ExtractionDeclinedReason.Encrypted }), read.Answer);
        Assert.Equal(2, read.Described);
        Assert.Equal([SumOf(NoTextLayer), SumOf(Encrypted)], read.Files);
    }

    [Fact]
    public async Task ANewDescriptionThatNamesNoAnchoredTextIsTheAnswer()
    {
        var read = await ReadingTextAsync([APaper(NoTextLayer), APaper(null)], Gone);
        Assert.Equal(new AnchoredTextAnswer.AnchoredTextAbsent(new AnchoredTextAbsent { Kind = AnchoredTextAbsentKind.NotYet }), read.Answer);
        Assert.Equal((2, SumOf(NoTextLayer)), (read.Described, Assert.Single(read.Files)));
    }

    [Theory]
    [InlineData(false, false)]
    [InlineData(true, true)]
    [InlineData(false, true)]
    [InlineData(true, false)]
    public async Task AnAnchoredTextGoneOrAnotherTwiceIsAFailureAndIsNotAskedForAgain(bool firstAnother, bool secondAnother)
    {
        var read = await ReadingTextAsync([APaper(NoTextLayer), APaper(NoTextLayer)], firstAnother ? Another : Gone, secondAnother ? Another : Gone);
        Assert.Equal(secondAnother ? TransportErrorCode.Error : TransportErrorCode.NotFound, read.Failure?.Code);
        if (secondAnother) Assert.Equal("The file read as res-1's anchored text is not the one of checksum " + SumOf(NoTextLayer), read.Failure?.Message);
        Assert.Equal((2, 2), (read.Described, read.Files.Count));
    }

    /// <summary>A file with the checksum its description says is the file. That it is no anchored text is not put right by
    /// reading it again, and nor is a refusal.</summary>
    [Fact]
    public async Task AFileThatIsNoAnchoredTextAndAReadThatIsRefusedFailAtOnce()
    {
        var none = await ReadingTextAsync([APaper("no text at all")], (HttpStatusCode.OK, "no text at all"));
        Assert.Equal((TransportErrorCode.Error, "The file is not an anchored text: it is no JSON"), (none.Failure?.Code, none.Failure?.Message));
        Assert.Equal((1, 1), (none.Described, none.Files.Count));
        var refused = await ReadingTextAsync([APaper(NoTextLayer)], (HttpStatusCode.Forbidden, "{}"));
        Assert.Equal(TransportErrorCode.Forbidden, refused.Failure?.Code);
        Assert.Equal((1, 1), (refused.Described, refused.Files.Count));
    }

    private static string SumOf(string text) => Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(text)));

    /// <summary>A PDF's description: its anchored text is <paramref name="packed"/>, or it has none.</summary>
    private static JsonElement APaper(string? packed)
    {
        var display = SumOf("a PDF");
        object[] files = [new { mediaType = "application/pdf", rel = "display", checksum = display }];
        if (packed is not null) files = [.. files, new { mediaType = "application/vnd.xynolog.anchored-text+json", rel = "anchored-text", checksum = SumOf(packed), contentChecksum = display }];
        return JsonSerializer.SerializeToElement(new Dictionary<string, object> { ["@context"] = "https://schema.org/", ["@id"] = "res-1", ["name"] = "A paper", ["representations"] = files });
    }

    /// <summary>What a read of res-1's anchored text gave, how often its description was asked for, and the checksum of each
    /// file it read.</summary>
    private sealed record TextRead(AnchoredTextAnswer? Answer, TransportError? Failure, int Described, List<string?> Files);

    /// <summary>Reads res-1's anchored text where its description is each of <paramref name="described"/>, one each time it
    /// is asked for, and its files are answered as <paramref name="reads"/>.</summary>
    private static async Task<TextRead> ReadingTextAsync(JsonElement[] described, params (HttpStatusCode Status, string Body)[] reads)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var descriptions = 0;
        server.Answer = sent =>
        {
            Assert.Equal(BusOperations.BrowseResourceRequested.Request.Name, Text(sent, "channel"));
            Reply(server, sent, BusOperations.BrowseResourceRequested.Result.Name, new { response = new { resource = described[descriptions++], lastSequence = 1 } });
        };
        var files = new List<string?>();
        server.Other = (request, _) =>
        {
            Assert.Equal("/resources/res-1", request.RequestUri?.AbsolutePath);
            var (status, body) = reads[files.Count];
            files.Add(request.RequestUri?.Query.Replace("?checksum=", "", StringComparison.Ordinal));
            return Task.FromResult(new HttpResponseMessage(status) { Content = new StringContent(body, Encoding.UTF8, "application/vnd.xynolog.anchored-text+json") });
        };
        try { return new(await client.Browse.ResourceAnchoredTextAsync(ResourceId.Parse("res-1"), deadline.Token), null, descriptions, files); }
        catch (TransportError failure) { return new(null, failure, descriptions, files); }
    }
}
