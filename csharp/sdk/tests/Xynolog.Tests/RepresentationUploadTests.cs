using System.Net;
using System.Text;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

// A resource's further files: sent with it, added to it, and read by their checksums.
public sealed partial class TransportTests
{
    [Fact]
    public async Task AnUploadSendsItsFurtherFilesInOrderEachWithItsBytesAndWhatIsStatedOfIt()
    {
        byte[] strokes = [0, 1, 2, 253, 254, 255];
        var words = Encoding.UTF8.GetBytes("Las palabras");
        var sent = await SentAsync(content => content.PutBinaryAsync(SampleUpload() with
        {
            Representations =
            [
                Added(ByteSources.ByteSourceOf(strokes)),
                new PutRepresentationRequest { File = ByteSources.ByteSourceOf(words), Format = "text/plain", Rel = AddedRepresentationRole.Other, StorageUri = "file://uploads/sketch.txt", Language = "es" },
            ],
        }), "{\"resourceId\":\"r-uploaded\"}");

        var files = sent.Where(part => part.FileName is not null).ToArray();
        Assert.Equal(
            [("file", "A name", "image/png"), ("representation", "sketch.drawing", "application/vnd.apple.drawing"), ("representation", "sketch.txt", "text/plain")],
            files.Select(part => (part.Name, part.FileName, part.MediaType)));
        Assert.Equal([SampleBytes, strokes, words], files.Select(part => part.Bytes));
        using var described = JsonDocument.Parse(Assert.Single(sent, part => part.Name == "representationFields").Text);
        using var expected = JsonDocument.Parse("""
            [{"format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://uploads/sketch.drawing"},
             {"format":"text/plain","rel":"other","storageUri":"file://uploads/sketch.txt","language":"es"}]
            """);
        Assert.True(JsonElement.DeepEquals(expected.RootElement, described.RootElement), described.RootElement.GetRawText());
    }

    // An anchored text, the smallest there is.
    private const string NoTextLayer = """{"declined":"no-text-layer"}""";

    /// <summary>Its form states its type and its role, which no caller says, and what it was read from. Its file is named by
    /// that role. An empty language is none, and what is not given is not sent.</summary>
    [Theory]
    [InlineData("")]
    [InlineData("es")]
    public async Task AnAnchoredTextIsSentAsTheTextOfWhatItWasReadFrom(string language)
    {
        var packed = Encoding.UTF8.GetBytes(NoTextLayer);
        var least = new PutAnchoredTextRequest { File = ByteSources.ByteSourceOf(packed), ContentChecksum = "9f86d081", Language = language };
        const string answer = "{\"representation\":{\"mediaType\":\"application/vnd.xynolog.anchored-text+json\",\"checksum\":\"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08\"}}";
        (string, string)[] stated = [("format", AnchoredTextFormat), ("rel", "anchored-text"), ("contentChecksum", "9f86d081")];
        (string, string)[] spoken = language.Length == 0 ? [] : [("language", language)];

        var sent = await SentAsync(content => content.PutAnchoredTextAsync(ResourceId.Parse("r1"), least), answer);
        Assert.Equal([.. stated, .. spoken, ("file", NoTextLayer)], sent.Select(part => (part.Name, part.Text)));
        Assert.Equal(("anchored-text", AnchoredTextFormat), (sent[^1].FileName, sent[^1].MediaType));

        sent = await SentAsync(content => content.PutAnchoredTextAsync(ResourceId.Parse("r1"),
            least with { Replaces = "60303ae2", JobId = JobId.Parse("job-1"), Attempt = new JobAttempt(2), Instrument = [new Instrument { Name = "tesseract" }] }), answer);
        Assert.Equal([.. stated, ("replaces", "60303ae2"), ("jobId", "job-1"), ("attempt", "2"), .. spoken, ("instrument", "[{\"name\":\"tesseract\"}]"), ("file", NoTextLayer)],
            sent.Select(part => (part.Name, part.Text)));
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task AnUploadWithNoFurtherFilesSendsNothingOfThem(bool stated)
    {
        var sent = await SentAsync(content => content.PutBinaryAsync(SampleUpload() with { Representations = stated ? [] : null }), "{\"resourceId\":\"r-uploaded\"}");
        Assert.Equal(["name", "format", "storageUri", "entityTypes", "file"], sent.Select(part => part.Name));
    }

    /// <summary>A file's part is headed by its name and its media type and nothing else, whatever the name holds, a
    /// resource's name or the last segment of where a further file goes: a character that would end the name, or the line,
    /// is escaped, and a file with no name states an empty one. The file's bytes are sent as they are.</summary>
    [Theory]
    [InlineData("", "")]
    [InlineData("  ", "  ")]
    [InlineData("a \"best\" one", "a \\\"best\\\" one")]
    [InlineData("a\\b\\", "a\\\\b\\\\")]
    [InlineData("a\r\nX-Own: 1", "a%0D%0AX-Own: 1")]
    [InlineData("a\0b", "a%00b")]
    [InlineData("un dibujo de ñandú 絵.png", "un dibujo de ñandú 絵.png")]
    public async Task AFilesPartIsHeadedByItsNameAndItsMediaTypeAlone(string holding, string stated)
    {
        byte[] strokes = [0, 1, 2, 253, 254, 255];
        var further = Added(ByteSources.ByteSourceOf(strokes)) with { Format = "text/plain; charset=utf-8", StorageUri = "file://uploads/" + holding };
        string[] Headed(string field, string mediaType) => [$"Content-Disposition: form-data; name={field}; filename=\"{stated}\"", "Content-Type: " + mediaType];

        var sent = await SentAsync(content => content.PutBinaryAsync(SampleUpload() with { Name = holding, Representations = [further] }), "{\"resourceId\":\"r-uploaded\"}", ReadFilesWrittenAsync);
        Assert.Equal([Headed("file", "image/png"), Headed("representation", "text/plain; charset=utf-8")], sent.Select(file => file.Headers));
        Assert.Equal([SampleBytes, strokes], sent.Select(file => file.Bytes));

        var added = Assert.Single(await SentAsync(content => content.PutRepresentationAsync(ResourceId.Parse("r1"), further), "{\"representation\":{\"mediaType\":\"text/plain\",\"checksum\":\"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08\"}}", ReadFilesWrittenAsync));
        Assert.Equal(Headed("file", "text/plain; charset=utf-8"), added.Headers);
        Assert.Equal(strokes, added.Bytes);
    }

    /// <summary>A file whose format is no media type ends its upload before it begins, as the SDK's own error, reported
    /// once: no source is opened, and nothing is sent.</summary>
    [Theory]
    [InlineData("")]
    [InlineData("text")]
    [InlineData("text/plain\r\nX-Own: 1")]
    [InlineData("text/plain;\r\n charset=utf-8")]
    [InlineData("text/plain; a=\"b\r\nX-Own: 1\"")]
    [InlineData("text/plain; a=\"b\\\r\\\nX-Own: 1\"")]
    public async Task AFormatThatIsNoMediaTypeEndsTheUploadBeforeItBegins(string format)
    {
        var source = new CountedSource(SampleBytes, sized: true);
        var added = Added(source.Source) with { Format = format };
        var calls = 0;
        using var server = new Handler();
        server.Other = (_, _) =>
        {
            calls++;
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") });
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        await using var errors = transport.Errors().GetAsyncEnumerator();
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        Func<Task>[] uploads =
        [
            () => content.PutBinaryAsync(Upload(source.Source) with { Format = format }, progress),
            () => content.PutBinaryAsync(Upload(source.Source) with { Representations = [added] }, progress),
            () => content.PutRepresentationAsync(ResourceId.Parse("r1"), added, progress),
        ];
        foreach (var upload in uploads)
        {
            var error = await Assert.ThrowsAsync<TransportError>(() => upload().WaitAsync(TimeSpan.FromSeconds(10)));
            Assert.Equal(TransportErrorCode.Error, error.Code);
            Assert.True(await errors.MoveNextAsync().AsTask().WaitAsync(TimeSpan.FromSeconds(10)));
            Assert.Same(error, errors.Current);
        }
        Assert.Empty(progress.Values);
        Assert.Equal((0, 0), (source.Opened, source.Released));
        Assert.Equal(0, calls);
    }

    /// <summary>JSON has no number that is not finite, so an instrument whose setting is one ends its upload before it
    /// begins, the display's, a further file's and an added file's alike: no source is opened, and nothing is
    /// sent.</summary>
    [Theory]
    [InlineData(double.NaN)]
    [InlineData(double.PositiveInfinity)]
    [InlineData(double.NegativeInfinity)]
    public async Task AnInstrumentWithASettingJsonCannotSayEndsTheUploadBeforeItBegins(double setting)
    {
        IReadOnlyList<Instrument> instrument =
        [
            new Instrument
            {
                Name = "gemma3:27b",
                Settings = new Dictionary<string, InstrumentSettingsValue> { ["temperature"] = new InstrumentSettingsValue.Number(setting) },
            },
        ];
        var source = new CountedSource(SampleBytes, sized: true);
        var added = Added(source.Source) with { Instrument = instrument };
        var calls = 0;
        using var server = new Handler();
        server.Other = (_, _) =>
        {
            calls++;
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") });
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        Func<Task>[] uploads =
        [
            () => content.PutBinaryAsync(Upload(source.Source) with { Instrument = instrument }, progress),
            () => content.PutBinaryAsync(Upload(source.Source) with { Representations = [added] }, progress),
            () => content.PutRepresentationAsync(ResourceId.Parse("r1"), added, progress),
        ];
        foreach (var upload in uploads)
        {
            var refused = await Assert.ThrowsAsync<JsonException>(() => upload().WaitAsync(TimeSpan.FromSeconds(10)));
            Assert.Contains("is no JSON number", refused.Message);
        }
        Assert.Empty(progress.Values);
        Assert.Equal((0, 0), (source.Opened, source.Released));
        Assert.Equal(0, calls);
    }

    /// <summary>An instrument that names nothing is sent as it was given, for the knowledge base to refuse: only one not
    /// given is left out.</summary>
    [Fact]
    public async Task AnInstrumentThatNamesNothingIsSentAsGiven()
    {
        var added = Added(ByteSources.ByteSourceOf(SampleBytes)) with { Instrument = [] };
        var sent = await SentAsync(content => content.PutBinaryAsync(SampleUpload() with { Instrument = [], Representations = [added] }), "{\"resourceId\":\"r-uploaded\"}");
        Assert.Equal("[]", Assert.Single(sent, part => part.Name == "instrument").Text);
        using var described = JsonDocument.Parse(Assert.Single(sent, part => part.Name == "representationFields").Text);
        Assert.Equal("[]", Text(described.RootElement[0], "instrument"));
        var sentAdded = await SentAsync(content => content.PutRepresentationAsync(ResourceId.Parse("r1"), added), "{\"representation\":{\"mediaType\":\"image/png\",\"checksum\":\"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08\"}}");
        Assert.Equal("[]", Assert.Single(sentAdded, part => part.Name == "instrument").Text);
    }

    /// <summary>Progress is one count of every file's bytes, through a sending that got no answer and the one after it. It
    /// has a total, and the body a length, only when every source states its own.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task AnUploadOfSeveralFilesReportsThemAsOneCount(bool sized)
    {
        var clock = new TestClock();
        CountedSource[] sources = [new(LargerThanABuffer, sized: true), new([], sized: true), new(LargerThanABuffer, sized), new(SampleBytes, sized: true)];
        long all = 2 * LargerThanABuffer.Length + SampleBytes.Length;
        var lengths = new List<long?>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            lengths.Add(request.Content?.Headers.ContentLength);
            await ReadPartsAsync(request, cancellation);
            if (lengths.Count == 1) throw new HttpRequestException("The connection closed before any response.");
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: clock);
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        var uploading = content.PutBinaryAsync(Upload(sources[0].Source) with { Representations = [.. sources[1..].Select(source => Added(source.Source))] }, progress);
        await clock.WaitForAsync(RequestRetryPause);
        clock.Advance(RequestRetryPause);
        await uploading.WaitAsync(TimeSpan.FromSeconds(10));

        long? total = sized ? all : null;
        Assert.Equal(total, Assert.IsType<UploadProgress.Started>(progress.Values[0]).Value.TotalBytes);
        var going = progress.Values.OfType<UploadProgress.Progress>().Select(update => update.Value).ToArray();
        Assert.All(going, update => Assert.Equal(total, update.TotalBytes));
        Assert.Contains(LargerThanABuffer.Length, going.Select(update => update.BytesUploaded));
        Assert.Equal(all, going[^1].BytesUploaded);
        AssertNeverLess(progress);
        Assert.IsType<UploadProgress.Finished>(progress.Values[^1]);
        Assert.Equal(2, lengths.Count);
        Assert.All(lengths, length => Assert.Equal(sized, length is not null));
        Assert.All(sources, source => Assert.Equal((2, 2), (source.Opened, source.Released)));
    }

    /// <summary>A further file whose source fails ends the upload, and what was opened of the files on either side of it is
    /// released: the one before it, sent or not, and the one after it, which was never read.</summary>
    [Theory]
    [InlineData("open")]
    [InlineData("read")]
    public async Task AFurtherFileThatFailsEndsTheUploadAndEverySourceOpenedIsReleased(string failure)
    {
        var refusal = new IOException("No such file.");
        var (before, after) = (new CountedSource(SampleBytes, sized: true), new CountedSource(SampleBytes, sized: true));
        var failing = new CountedSource(SampleBytes, sized: true, failing: true);
        var calls = 0;
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            calls++;
            await ReadPartsAsync(request, cancellation);
            return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        await using var errors = transport.Errors().GetAsyncEnumerator();
        using var content = new HttpContentTransport(transport);
        var uploading = content.PutBinaryAsync(Upload(before.Source) with
        {
            Representations = [Added(failure == "open" ? new ByteSource.Produced(() => throw refusal, SampleBytes.Length) : failing.Source), Added(after.Source)],
        });
        var error = await Assert.ThrowsAsync<TransportError>(() => uploading.WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Equal(TransportErrorCode.Error, error.Code);
        Assert.Equal(failure == "open" ? refusal.Message : "The disk went away.", Assert.IsType<IOException>(error.InnerException).Message);
        Assert.Equal((1, 1), (before.Opened, before.Released));
        // Every file is opened before a sending is made, so one that cannot be opened is not sent, nor the next opened.
        var opened = failure == "open" ? 0 : 1;
        Assert.Equal((opened, opened), (failing.Opened, failing.Released));
        Assert.Equal((opened, opened), (after.Opened, after.Released));
        Assert.Equal(opened, calls);
        Assert.True(await errors.MoveNextAsync().AsTask().WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.Same(error, errors.Current);
    }

    [Fact]
    public async Task AFurtherHeldFileThatCannotBeOpenedReleasesTheOneHeldBeforeIt()
    {
        using var held = new TemporaryFile(SampleBytes);
        var missing = new FileInfo(held.File.FullName + ".missing");
        var calls = 0;
        using var server = new Handler();
        server.Other = (_, _) =>
        {
            calls++;
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent("{\"resourceId\":\"r-uploaded\"}") });
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        var progress = new Reported();
        var error = await Assert.ThrowsAsync<TransportError>(() => content.PutBinaryAsync(
            Upload(new ByteSource.Held(held.File)) with { Representations = [Added(new ByteSource.Held(missing))] }, progress).WaitAsync(TimeSpan.FromSeconds(10)));
        Assert.IsType<FileNotFoundException>(error.InnerException);
        Assert.Null(Assert.IsType<UploadProgress.Started>(Assert.Single(progress.Values)).Value.TotalBytes);
        Assert.Equal(0, calls);
        Assert.False(HeldOpen(held.File));
    }

    /// <summary>A file added to a resource is an upload as the resource's own is: its credential is renewed once and it is
    /// sent once more, whole each time and under one key.</summary>
    [Fact]
    public async Task AFileAddedToAResourceIsSentToItAndAnsweredWithTheRepresentation()
    {
        // What the resource holds already is answered as it is held, which may not be as this file states it.
        const string held = """{"representation":{"mediaType":"application/vnd.apple.drawing","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","rel":"other","storageUri":"file://held/before.drawing","byteSize":5}}""";
        var clock = new TestClock();
        var source = new CountedSource(SampleBytes, sized: true);
        var sent = new List<(string? Path, string? Bearer, string Key, List<SentPart> Parts)>();
        using var server = new Handler();
        server.Other = async (request, cancellation) =>
        {
            Assert.Equal(HttpMethod.Post, request.Method);
            sent.Add((request.RequestUri?.PathAndQuery, request.Headers.Authorization?.Parameter,
                Assert.Single(request.Headers.GetValues("Idempotency-Key")), await ReadPartsAsync(request, cancellation)));
            return sent.Count switch
            {
                1 => new HttpResponseMessage(HttpStatusCode.Unauthorized) { Content = new StringContent("{}") },
                2 => new HttpResponseMessage(HttpStatusCode.ServiceUnavailable) { Content = new StringContent("{}") },
                _ => new HttpResponseMessage(HttpStatusCode.Accepted) { Content = new StringContent(held) },
            };
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "old", [], new TransportTiming(),
            refresher: (_, _) => Task.FromResult<string?>("renewed"), httpClient: client, timeProvider: clock);
        using var content = new HttpContentTransport(transport);
        var resource = ResourceId.Parse("r_1-a");
        var progress = new Reported();
        var uploading = content.PutRepresentationAsync(resource, Added(source.Source), progress);
        await clock.WaitForAsync(RequestRetryPause);
        clock.Advance(RequestRetryPause);
        var answer = await uploading.WaitAsync(TimeSpan.FromSeconds(10));

        using var expected = JsonDocument.Parse(held);
        Assert.True(JsonElement.DeepEquals(expected.RootElement, JsonSerializer.SerializeToElement(answer)));
        Assert.Equal(["old", "renewed", "renewed"], sent.Select(sending => sending.Bearer));
        Assert.Single(sent.Select(sending => sending.Key).Distinct());
        Assert.All(sent, sending =>
        {
            Assert.Equal("/resources/r_1-a/representations", sending.Path);
            Assert.Equal([("format", "application/vnd.apple.drawing"), ("rel", "source"), ("storageUri", "file://uploads/sketch.drawing")],
                sending.Parts.Where(part => part.FileName is null).Select(part => (part.Name, part.Text)));
            var file = Assert.Single(sending.Parts, part => part.FileName is not null);
            Assert.Equal(("file", "sketch.drawing", "application/vnd.apple.drawing"), (file.Name, file.FileName, file.MediaType));
            Assert.Equal(SampleBytes, file.Bytes);
        });
        Assert.Equal((3, 3), (source.Opened, source.Released));
        UploadProgress[] reported =
        [
            new UploadProgress.Started(new UploadProgressStarted { TotalBytes = SampleBytes.Length }),
            new UploadProgress.Progress(new UploadProgressProgress { BytesUploaded = SampleBytes.Length, TotalBytes = SampleBytes.Length }),
            new UploadProgress.Finished(new UploadProgressFinished { ResourceId = resource }),
        ];
        Assert.Equal(reported, progress.Values);
    }

    [Theory]
    [InlineData(null, "/resources/r1")]
    [InlineData("9f86d081", "/resources/r1?checksum=9f86d081")]
    [InlineData("a b+c/d&e=", "/resources/r1?checksum=a%20b%2Bc%2Fd%26e%3D")]
    public async Task AReadAsksForARepresentationByItsChecksum(string? checksum, string expected)
    {
        var asked = new List<string?>();
        using var server = new Handler();
        server.Other = (request, _) =>
        {
            asked.Add(request.RequestUri?.PathAndQuery);
            var body = new ByteArrayContent(SampleBytes);
            body.Headers.ContentType = new("application/vnd.apple.drawing");
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = body });
        };
        using var client = new HttpClient(server);
        using var transport = new HttpTransport("http://unit.test", "token", [], new TransportTiming(), httpClient: client, timeProvider: new TestClock());
        using var content = new HttpContentTransport(transport);
        Assert.Equal(SampleBytes, (await content.GetBinaryAsync(ResourceId.Parse("r1"), checksum)).Data.Value);
        using var stream = (await content.GetBinaryStreamAsync(ResourceId.Parse("r1"), checksum)).Stream;
        Assert.Equal([expected, expected], asked);
    }

    /// <summary>Each file's part of an upload's form as it is written: the lines that head it, in alphabetical order, and
    /// its bytes.</summary>
    private static async Task<List<(string[] Headers, byte[] Bytes)>> ReadFilesWrittenAsync(HttpRequestMessage request, CancellationToken cancellation)
    {
        var content = Assert.IsType<MultipartFormDataContent>(request.Content);
        var written = await content.ReadAsByteArrayAsync(cancellation);
        Assert.Equal(content.Headers.ContentLength, written.LongLength);
        var boundary = Assert.Single(content.Headers.ContentType?.Parameters ?? [], parameter => parameter.Name == "boundary").Value?.Trim('"');
        var files = new List<(string[] Headers, byte[] Bytes)>();
        // Latin-1 reads each byte as a character of its own, so the bytes are what they were when it writes them again.
        foreach (var part in ("\r\n" + Encoding.Latin1.GetString(written)).Split("\r\n--" + boundary)[1..^1])
        {
            var end = part.IndexOf("\r\n\r\n", StringComparison.Ordinal);
            var headers = Encoding.UTF8.GetString(Encoding.Latin1.GetBytes(part[2..end])).Split("\r\n");
            if (headers.Any(header => header.Contains("filename", StringComparison.Ordinal)))
                files.Add(([.. headers.Order(StringComparer.Ordinal)], Encoding.Latin1.GetBytes(part[(end + 4)..])));
        }
        return files;
    }

    private static PutRepresentationRequest Added(ByteSource file) =>
        new() { File = file, Format = "application/vnd.apple.drawing", Rel = AddedRepresentationRole.Source, StorageUri = "file://uploads/sketch.drawing" };
}
