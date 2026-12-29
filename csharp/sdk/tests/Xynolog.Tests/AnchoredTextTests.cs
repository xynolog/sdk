using System.Net;
using System.Text;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Resources;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

// A resource's anchored text, read and unpacked.
public sealed partial class TransportTests
{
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

    /// <summary>A refusal that doesn't say why there is no text is a failure of the read, and is reported as one. The shared
    /// cases (sdk/live/anchored-text-read) hold the refusals that are answers.</summary>
    [Theory]
    [InlineData(404, "no such page")]
    [InlineData(404, """{"error":"No such page"}""")]
    [InlineData(404, """{"error":"No such page","code":"not-yet"}""")]
    [InlineData(406, """{"error":"Not acceptable"}""")]
    [InlineData(403, """{"error":"Not yours","code":"representation"}""")]
    public async Task ARefusalThatDoesNotSayThereIsNoTextIsAFailure(int status, string body)
    {
        using var server = new Handler
        {
            Other = (_, _) => Task.FromResult(new HttpResponseMessage((HttpStatusCode)status) { Content = new StringContent(body) }),
        };
        using var http = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", ["beckon:focus"], new TransportTiming(), httpClient: http);
        using var content = new HttpContentTransport(transport);
        await using var errors = transport.Errors().GetAsyncEnumerator();

        var failure = await Assert.ThrowsAsync<TransportError>(() => content.GetAnchoredTextAsync(ResourceId.Parse("res-1")));

        Assert.Equal((TransportErrorCode.Of(status), status), (failure.Code, failure.Status));
        Assert.True(await errors.MoveNextAsync());
        Assert.Same(failure, errors.Current);
    }
}
