using System.Text.Json;
using Xynolog.Protocol;
using Xynolog.Serialization;
using Xunit;

namespace Xynolog.Tests;

// Every item of Protocol's printed tree reads through ProtocolData, as the loader lists it: each table as its type,
// written back as the JSON it was read from, so a member its type does not hold fails here, each number of both as the
// wire writes the double it is (specs/src/json/number-cases.json); each schema by its $id; each OpenAPI document; and
// each case of each suite of the corpus.
public sealed class ProtocolDataTests
{
    [Fact]
    public void EveryTableReadsAsItsTypeAndWritesBackAsItWasRead()
    {
        foreach (var table in ProtocolData.Tables)
        {
            var read = table.Load(ProtocolTree.Root);
            var written = AsTheWireWrites(JsonSerializer.SerializeToElement(read, read.GetType()));
            var stated = AsTheWireWrites(ProtocolTable.LoadJson(ProtocolTree.Root, table.File));
            Assert.True(JsonElement.DeepEquals(stated, written), table.File + " is not written back as it was read: " + written.GetRawText());
        }
    }

    private static readonly JsonSerializerOptions Carried = new() { Converters = { WireCarriedConverter.Instance } };

    private static JsonElement AsTheWireWrites(JsonElement value) => JsonSerializer.SerializeToElement(value, Carried);

    [Fact]
    public void EverySchemaReadsByItsId()
    {
        foreach (var id in ProtocolData.SchemaIds)
            Assert.Equal(id, ProtocolData.Schema(ProtocolTree.Root, id).GetProperty("$id").GetString());
    }

    [Fact]
    public void EachOpenApiDocumentReadsBundled()
    {
        Assert.Equal(JsonValueKind.Object, ProtocolData.Openapi(ProtocolTree.Root).GetProperty("paths").ValueKind);
        Assert.Equal(JsonValueKind.Object, ProtocolData.ArchivistOpenapi(ProtocolTree.Root).GetProperty("paths").ValueKind);
    }

    [Fact]
    public void EveryCaseOfTheCorpusReadsByItsName()
    {
        foreach (var suite in new[] { ProtocolData.SdkSuite(ProtocolTree.Root), ProtocolData.WorkerSuite(ProtocolTree.Root) })
        {
            Assert.NotEmpty(suite);
            Assert.Equal(suite.Count, suite.Select(found => found.Name).Distinct().Count());
            Assert.All(suite, found => Assert.Equal(JsonValueKind.Object, found.Json.ValueKind));
        }
    }
}
