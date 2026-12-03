using Xynolog.Services;
using Xunit;

namespace Xynolog.Tests;

// A text of the services' tables, filled by its method: each placeholder is
// the argument of its name, and a number is written in the digits its table
// states.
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
        Assert.Equal(".xynolog/events/2b/bb/res-1", ServiceTexts.ArchivistLayoutEventStreamPath(shard: "2b/bb", resourceId: "res-1"));
        Assert.Equal("events-000007.jsonl", ServiceTexts.ArchivistLayoutEventFileName(number: 7));
        Assert.Equal("events-1234567.jsonl", ServiceTexts.ArchivistLayoutEventFileName(number: 1234567));
    }
}
