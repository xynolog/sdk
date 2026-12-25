using System.Globalization;
using System.Text.Json;
using Xynolog.Services;
using Xunit;

namespace Xynolog.Tests;

// A text of the services' tables, filled by its method: each placeholder is
// the argument of its name, and a number is written in the digits its table
// states. Every method, each placeholder given its own name, answers the text
// of its table as ServiceTables holds it.
public sealed class ServiceTextsTests
{
    [Fact]
    public void ARefusalIsItsTextWithEachPlaceholderFilled() =>
        Assert.Equal(
            "mark:commit refused: cites job job-1, but the log of res-1 holds no assignment of it, and the job did not make it",
            ServiceTexts.ArchivistMessagesRefusalsUnassignedJob(channel: "mark:commit", jobId: "job-1", resourceId: "res-1"));

    [Fact]
    public void ATextWithNoPlaceholderIsItsText() =>
        Assert.Equal("Not found", ServiceTexts.GatewayMessagesMessagesNotFound());

    [Fact]
    public void APathIsFilledAndAnEventFilesNumberIsWrittenInItsDigits()
    {
        Assert.Equal(".xynolog/events/2b/bb/res-1", ServiceTexts.ArchivistLayoutStreamsResourcePath(shard: "2b/bb", resourceId: "res-1"));
        Assert.Equal("events-000007.jsonl", ServiceTexts.ArchivistLayoutEventFileName(number: 7));
        Assert.Equal("events-1234567.jsonl", ServiceTexts.ArchivistLayoutEventFileName(number: 1234567));
    }

    [Fact]
    public void EveryTextGivenItsPlaceholdersNamesIsItsTablesText()
    {
        Assert.NotEmpty(ServiceTextRows.Rows);
        foreach (var row in ServiceTextRows.Rows.Values)
            Assert.Equal(TextAt(row.Table, row.Value, row.Place), row.Filled);
        Assert.NotEmpty(ServiceTextRows.Numbered);
        foreach (var row in ServiceTextRows.Numbered.Values)
            Assert.Equal(TextAt(row.Table, row.Value, row.Place).Replace("{number}", row.Number, StringComparison.Ordinal), row.Filled);
    }

    // The text at place in a table, as ServiceTables holds it.
    private static string TextAt(string table, object value, IReadOnlyList<string> place)
    {
        var element = JsonSerializer.SerializeToElement(value, value.GetType());
        foreach (var step in place)
            element = element.ValueKind == JsonValueKind.Array
                ? element[int.Parse(step, CultureInfo.InvariantCulture)]
                : element.GetProperty(step);
        return element.GetString() ?? throw new InvalidOperationException(table + " holds no text at " + string.Join('/', place));
    }
}
