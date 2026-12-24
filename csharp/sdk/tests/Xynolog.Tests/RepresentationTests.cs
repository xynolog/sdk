using System.Net;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    [Fact]
    public async Task BrowseTextRunsTheSharedDecodingCases()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var resource = ResourceId.Parse("res-1");
        foreach (var row in ProtocolData.TextDecodeCases(ProtocolTree.Root).Cases)
        {
            (string type, string bytes, string? text, string? refused) = row switch
            {
                TextDecodeCasesCasesItem.Text decoded => (decoded.Value.ContentType, decoded.Value.Bytes, decoded.Value.Text, (string?)null),
                TextDecodeCasesCasesItem.Refused refusal => (refusal.Value.ContentType, refusal.Value.Bytes, null, refusal.Value.Refused),
            };
            server.Other = (_, _) =>
            {
                var content = new ByteArrayContent(Bytes(bytes));
                Assert.True(content.Headers.TryAddWithoutValidation("Content-Type", type));
                return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = content });
            };
            if (refused is not null)
            {
                var error = await Assert.ThrowsAsync<TransportError>(() => client.Browse.ResourceContentAsync(resource, deadline.Token));
                Assert.Contains(refused, error.Message);
            }
            else
            {
                Assert.Equal(text, await client.Browse.ResourceContentAsync(resource, deadline.Token));
            }
        }
    }

    [Fact]
    public void ResourceTextDecodesEveryLabelAndSingleByteMapping()
    {
        foreach (var row in ProtocolData.TextEncodingCases(ProtocolTree.Root).Cases)
        {
            (IReadOnlyList<string> labels, byte[] bytes, string? expected) = row switch
            {
                TextEncodingCasesCasesItem.EveryByte every => (every.Value.Labels, Enumerable.Range(0, 256).Select(value => (byte)value).ToArray(), every.Value.EveryByte),
                TextEncodingCasesCasesItem.Bytes stated => (stated.Value.Labels, Bytes(stated.Value.Bytes), stated.Value.Text),
                TextEncodingCasesCasesItem.Refused refused => (refused.Value.Labels, [], null),
            };
            foreach (var value in labels)
            {
                var label = value.ToUpperInvariant();
                var type = "text/plain; charset=\" " + label + "\t\"";
                if (expected is null)
                {
                    var error = Assert.Throws<TransportError>(() => RepresentationText.Decode(bytes, type));
                    Assert.Contains(label, error.Message);
                }
                else
                {
                    Assert.Equal(expected, RepresentationText.Decode(bytes, type));
                }
            }
        }
    }

    [Fact]
    public void ContentPolicyRunsTheSharedMediaTypeCases()
    {
        var cases = ProtocolData.MediaTypesCases(ProtocolTree.Root);
        foreach (var row in cases.CloneFormat)
            Assert.Equal(row.Format, MediaTypes.CloneFormat(row.Source));
        foreach (var row in cases.StorageFileName)
            Assert.Equal(row.FileName, MediaTypes.StorageFileName(row.Name, row.Format));
        Assert.Throws<KeyNotFoundException>(() => MediaTypes.StorageFileName("Notes", "application/x-proprietary"));
        foreach (var row in cases.TextSource)
        {
            var source = MediaTypes.TextSource(row.Format);
            Assert.Equal(row.TextSource, source);
            Assert.Equal(row.DerivesText, source == "pdf-text-layer");
            Assert.Equal(row.YieldsGeometry, source == "pdf-text-layer");
        }
    }

    private static string Text(JsonElement row, string name) =>
        row.GetProperty(name).GetString() ?? throw new InvalidOperationException("Missing " + name);

    private static byte[] Bytes(string hex) => Convert.FromHexString(hex.Replace(" ", "", StringComparison.Ordinal));
}
