using System.Net;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    [Theory]
    [InlineData("resourceContent", "")]
    [InlineData("resourceGraph", "/jsonld")]
    [InlineData("resourceRepresentation", "")]
    [InlineData("resourceRepresentationStream", "")]
    public async Task BrowseContentFollowsItsSurfaceCases(string method, string suffix)
    {
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var row = SurfaceStated("browse", method);

        foreach (var example in row.Cases)
        {
            using var server = new Handler();
            using var http = new HttpClient(server);
            using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
            var args = example.Args;
            var resource = args.GetProperty("resourceId").Deserialize<ResourceId>();
            var checksum = args.TryGetProperty("checksum", out _) ? Text(args, "checksum") : null;
            var expected = "/resources/" + Text(example.Sends, "resourceId") + suffix
                + (example.Sends.TryGetProperty("checksum", out _) ? "?checksum=" + Text(example.Sends, "checksum") : "");
            var calls = 0;
            server.Other = (request, _) =>
            {
                Assert.Equal(HttpMethod.Get, request.Method);
                Assert.Equal(expected, request.RequestUri?.PathAndQuery);
                calls++;
                HttpContent body = method switch
                {
                    "resourceGraph" => JsonContent.Create(new GetResourceResponse { Resource = SourceResource(), Annotations = [] }),
                    _ => new StringContent("hello", Encoding.UTF8, "text/plain"),
                };
                return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = body });
            };
            switch (method)
            {
                case "resourceContent": Assert.Equal("hello", await client.Browse.ResourceContentAsync(resource, deadline.Token)); break;
                case "resourceGraph": Assert.Equal(resource, (await client.Browse.ResourceGraphAsync(resource, deadline.Token)).Resource.Id); break;
                case "resourceRepresentation":
                    var bytes = await client.Browse.ResourceRepresentationAsync(resource, checksum, deadline.Token);
                    Assert.StartsWith("text/plain", bytes.ContentType);
                    Assert.Equal("hello", Encoding.UTF8.GetString(bytes.Data.Value));
                    break;
                case "resourceRepresentationStream":
                    var streamed = await client.Browse.ResourceRepresentationStreamAsync(resource, checksum, deadline.Token);
                    using (streamed.Stream)
                    {
                        Assert.StartsWith("text/plain", streamed.ContentType);
                        using var text = new StreamReader(streamed.Stream, leaveOpen: true);
                        Assert.Equal("hello", await text.ReadToEndAsync(deadline.Token));
                        client.Dispose();
                        Assert.False(streamed.Stream.CanRead);
                    }
                    break;
                default: throw new InvalidOperationException("Unknown content method " + method);
            }
            Assert.Equal(1, calls);
        }
    }

    [Theory]
    [InlineData("browse", "resourceEvents")]
    [InlineData("browse", "resourceAnchoredText")]
    [InlineData("browse", "annotationHistory")]
    [InlineData("browse", "files")]
    [InlineData("browse", "kb")]
    [InlineData("browse", "profiles")]
    [InlineData("yield", "cloneToken")]
    [InlineData("yield", "fromToken")]
    [InlineData("yield", "createFromToken")]
    [InlineData("yield", "turn")]
    public async Task BrowseAndYieldRequestsFollowTheirSurfaceCases(string space, string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await OpenAsync(client.Transport);
        var row = SurfaceStated(space, method);
        var resource = ResourceId.Parse("res-1");
        var copied = ResourceId.Parse("copy");

        foreach (var example in row.Cases)
        {
            var args = example.Args;
            switch (method)
            {
                case "resourceEvents":
                    server.Answer = sent => Reply(server, sent, BusOperations.BrowseEventsRequested.Result.Name, new BrowseEventsResult
                    {
                        Response = new GetEventsResponse { ResourceId = resource, Events = [], Total = 0 },
                    });
                    Assert.Empty(await client.Browse.ResourceEventsAsync(args.GetProperty("resourceId").Deserialize<ResourceId>(), deadline.Token));
                    break;
                case "resourceAnchoredText":
                    server.Answer = sent => Reply(server, sent, BusOperations.BrowseResourceRequested.Result.Name,
                        new { response = example.Answers ?? throw new InvalidOperationException("resourceAnchoredText states no answer") });
                    var asked = new List<string?>();
                    server.Other = (request, _) =>
                    {
                        asked.Add(request.RequestUri?.PathAndQuery);
                        return Task.FromResult(new HttpResponseMessage(HttpStatusCode.Forbidden) { Content = new StringContent("{}") });
                    };
                    var reading = client.Browse.ResourceAnchoredTextAsync(args.GetProperty("resourceId").Deserialize<ResourceId>(), deadline.Token);
                    // The case states which file is read, and not what it holds: a refusal ends the read there.
                    if (example.Then is null) Assert.IsType<AnchoredTextAnswer.AnchoredTextAbsent>(await reading);
                    else Assert.Equal(TransportErrorCode.Forbidden, (await Assert.ThrowsAsync<TransportError>(() => reading)).Code);
                    Assert.Equal((example.Then ?? []).Select(next => next switch
                    {
                        ClientSurfaceThenItem.Content(var read) => "/resources/" + Text(read.Sends, "resourceId") + "?checksum=" + Text(read.Sends, "checksum"),
                        ClientSurfaceThenItem.Request(var requested) => throw new InvalidOperationException("resourceAnchoredText follows up on the request " + requested.Request),
                    }), asked);
                    break;
                case "annotationHistory":
                    var annotation = args.GetProperty("annotationId").Deserialize<AnnotationId>();
                    server.Answer = sent => Reply(server, sent, BusOperations.BrowseAnnotationHistoryRequested.Result.Name,
                        new BrowseAnnotationHistoryResult
                        {
                            Response = new GetAnnotationHistoryResponse
                            {
                                ResourceId = resource,
                                AnnotationId = annotation,
                                Events = [],
                                Total = 0,
                            }
                        });
                    var history = await client.Browse.AnnotationHistoryAsync(args.GetProperty("resourceId").Deserialize<ResourceId>(), annotation, deadline.Token);
                    Assert.Equal(annotation, history.AnnotationId);
                    break;
                case "files":
                    var listing = new BrowseDirectoryResultResponse { Path = Text(example.Sends, "path"), Entries = [] };
                    server.Answer = sent => Reply(server, sent, BusOperations.BrowseDirectoryRequested.Result.Name, new BrowseDirectoryResult { Response = listing });
                    var files = args.TryGetProperty("dirPath", out var path)
                        ? await client.Browse.FilesAsync(path.GetString() ?? throw new InvalidOperationException("Missing directory"),
                            args.GetProperty("sort").Deserialize<BrowseDirectoryRequestSort>(), deadline.Token)
                        : await client.Browse.FilesAsync(cancellation: deadline.Token);
                    Assert.Equal(listing.Path, files.Path);
                    break;
                case "kb":
                    server.Answer = sent => Reply(server, sent, BusOperations.BrowseKbRequested.Result.Name,
                        new BrowseKbResult { Response = new KbDescription { Domain = "example.org", Name = "Test KB" } });
                    Assert.Equal("example.org", (await client.Browse.KbAsync(deadline.Token)).Domain);
                    break;
                case "profiles":
                    Agent[] profiles = [new Agent.AgentPerson(new AgentPerson { Id = "did:web:kb.example.org:users:alice", Name = "Alice" })];
                    server.Answer = sent => Reply(server, sent, BusOperations.BrowseProfilesRequested.Result.Name,
                        new BrowseProfilesResult { Response = new BrowseProfilesResultResponse { Profiles = profiles } });
                    var dids = args.TryGetProperty("dids", out var named) ? Required<UserId[]>(named) : null;
                    Js.Same(profiles, await client.Browse.ProfilesAsync(dids, deadline.Token));
                    break;
                case "cloneToken":
                    server.Answer = sent => Reply(server, sent, BusOperations.YieldCloneTokenRequested.Result.Name,
                        new CloneResourceWithTokenResponseBusEnvelope
                        {
                            Response = new CloneResourceWithTokenResponse
                            {
                                Token = "token",
                                ExpiresAt = "2030-01-01T00:00:00Z",
                                Resource = SourceResource(),
                            }
                        });
                    Assert.Equal("token", (await client.Yield.CloneTokenAsync(args.GetProperty("resourceId").Deserialize<ResourceId>(), deadline.Token)).Token);
                    break;
                case "fromToken":
                    server.Answer = sent => Reply(server, sent, BusOperations.YieldCloneResourceRequested.Result.Name,
                        new GetResourceByTokenResponseBusEnvelope
                        {
                            Response = new GetResourceByTokenResponse
                            {
                                SourceResource = SourceResource(),
                                ExpiresAt = "2030-01-01T00:00:00Z",
                            }
                        });
                    Assert.Equal(resource, (await client.Yield.FromTokenAsync(Text(args, "token"), deadline.Token)).Id);
                    break;
                case "createFromToken":
                    server.Answer = sent => Reply(server, sent, BusOperations.YieldCloneResourceRequested.Result.Name,
                        new { response = example.Answers ?? throw new InvalidOperationException("createFromToken states no answer") });
                    var uploads = 0;
                    server.Other = async (request, cancellation) =>
                    {
                        Assert.True(server.Emits.Reader.TryPeek(out _));
                        var next = Assert.Single(example.Then ?? throw new InvalidOperationException("createFromToken states no follow-up")) switch
                        {
                            ClientSurfaceThenItem.Content content => content.Value.Sends,
                            ClientSurfaceThenItem.Request requested => throw new InvalidOperationException("createFromToken follows up on the request " + requested.Value.Request),
                        };
                        await VerifyUploadAsync(request, next, cancellation);
                        uploads++;
                        return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = JsonContent.Create(new CreateResourceResponse { ResourceId = copied }) };
                    };
                    var clone = await client.Yield.CreateFromTokenAsync(
                        args.GetProperty("options").Deserialize<CreateFromTokenOptions>() ?? throw new InvalidOperationException("Null options"),
                        deadline.Token);
                    Assert.Equal(copied, clone.ResourceId);
                    Assert.Equal(1, uploads);
                    break;
                case "turn":
                    server.Answer = sent => Reply(server, sent, BusOperations.YieldAddTurn.Result.Name, new EmptyBusPayload());
                    await client.Yield.TurnAsync(args.GetProperty("conversationId").Deserialize<ConversationId>(), args.GetProperty("turnId").Deserialize<TurnId>(),
                        args.GetProperty("resourceId").Deserialize<ResourceId>(), args.GetProperty("priorTurnId").Deserialize<TurnId>(),
                        args.GetProperty("runId").Deserialize<RunId>(), SurfaceInstrument(args), deadline.Token);
                    break;
                default: throw new InvalidOperationException("Unknown request " + method);
            }
            await ExpectRequestAsync(server, row, example, deadline.Token);
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }
    }

    [Theory]
    [InlineData("browse", "click")]
    [InlineData("browse", "openResource")]
    [InlineData("browse", "resourceViewed")]
    [InlineData("yield", "clone")]
    public async Task BrowseAndYieldSignalsFollowTheirSurfaceCases(string space, string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var row = SurfaceStated(space, method);

        async Task VerifyLocalAsync<T>(BusChannel<T> channel, Action signal, ClientSurfaceCasesItem example) where T : class
        {
            using var listening = client.Bus.Listen([channel.Name]);
            signal();
            var frame = Assert.IsType<ReceivedBusFrame>(await listening.Reader.ReadAsync(deadline.Token)).Frame;
            Assert.Equal(SurfaceLocal(row), frame.Channel);
            Assert.True(JsonElement.DeepEquals(example.Sends, frame.Payload));
            Assert.False(server.Emits.Reader.TryPeek(out _));
        }

        foreach (var example in row.Cases)
        {
            var args = example.Args;
            switch (method)
            {
                case "click":
                    var anchorRect = args.TryGetProperty("anchorRect", out var rect) ? rect.Deserialize<AnchorRect>() : null;
                    await VerifyLocalAsync(BusChannels.BrowseClick, () => client.Browse.Click(args.GetProperty("annotationId").Deserialize<AnnotationId>(), anchorRect), example);
                    break;
                case "openResource":
                    await VerifyLocalAsync(BusChannels.BrowseResourceOpen, () => client.Browse.OpenResource(args.GetProperty("resourceId").Deserialize<ResourceId>()), example);
                    break;
                case "resourceViewed":
                    client.Browse.ResourceViewed(args.GetProperty("resourceId").Deserialize<ResourceId>());
                    var (request, _) = await server.Emits.Reader.ReadAsync(deadline.Token);
                    Assert.Equal(SurfaceEmit(row), Text(request, "channel"));
                    Assert.True(JsonElement.DeepEquals(example.Sends, request.GetProperty("payload")));
                    break;
                case "clone":
                    await VerifyLocalAsync(BusChannels.YieldClone, client.Yield.Clone, example);
                    break;
                default: throw new InvalidOperationException("Unknown signal " + method);
            }
        }
    }

    [Theory]
    [InlineData("resource")]
    [InlineData("representation")]
    [InlineData("anchoredText")]
    [InlineData("message")]
    [InlineData("givenText")]
    public async Task AYieldUploadStartsImmediatelyReportsItsProgressOnceAndGivesItsAnswer(string method)
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));

        async Task VerifyAsync<T>(ClientSurfaceCasesItem example, Func<Upload<T>> start, ResourceId finished, T answer)
        {
            var sent = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
            server.Other = async (request, cancellation) =>
            {
                await VerifyUploadAsync(request, example.Sends, cancellation);
                sent.SetResult();
                return new HttpResponseMessage(HttpStatusCode.Accepted) { Content = JsonContent.Create(answer) };
            };
            using var upload = start();
            await sent.Task.WaitAsync(deadline.Token);
            var progress = new List<UploadProgress>();
            await foreach (var update in upload.WithCancellation(deadline.Token)) progress.Add(update);
            Assert.Throws<InvalidOperationException>(() => upload.GetAsyncEnumerator());
            var data = example.Args.GetProperty("data");
            long[] lengths = [Text(data, "file").Length, .. data.TryGetProperty("representations", out var further) ? further.EnumerateArray().Select(file => (long)Text(file, "file").Length) : []];
            // Each file goes in one read, so each is one report of what has gone of them all.
            UploadProgress[] reported =
            [
                new UploadProgress.Started(new UploadProgressStarted { TotalBytes = lengths.Sum() }),
                .. lengths.Select((_, file) => new UploadProgress.Progress(new UploadProgressProgress { BytesUploaded = lengths[..(file + 1)].Sum(), TotalBytes = lengths.Sum() })),
                new UploadProgress.Finished(new UploadProgressFinished { ResourceId = finished }),
            ];
            Assert.Equal(reported, progress);
            Assert.True(JsonElement.DeepEquals(JsonSerializer.SerializeToElement(answer), JsonSerializer.SerializeToElement(await upload)));
        }

        var created = ResourceId.Parse("uploaded");
        foreach (var example in SurfaceStated("yield", method).Cases)
        {
            var data = example.Args.GetProperty("data");
            switch (method)
            {
                case "resource":
                    await VerifyAsync(example, () => client.Yield.Resource(new PutBinaryRequest
                    {
                        Name = Text(data, "name"),
                        File = FileOf(data),
                        Format = Text(data, "format"),
                        StorageUri = Text(data, "storageUri"),
                        Instrument = SurfaceInstrument(data),
                        Representations = data.TryGetProperty("representations", out var further) ? further.EnumerateArray().Select(RepresentationOf).ToArray() : null,
                    }, deadline.Token), created, new CreateResourceResponse { ResourceId = created });
                    break;
                case "representation":
                    var resource = example.Args.GetProperty("resourceId").Deserialize<ResourceId>();
                    await VerifyAsync(example, () => client.Yield.Representation(resource, RepresentationOf(data), deadline.Token), resource,
                        new AddRepresentationResponse { Representation = new Representation { MediaType = Text(data, "format"), Rel = RepresentationRel.Source, Checksum = "9f86d081" } });
                    break;
                case "anchoredText":
                    var read = example.Args.GetProperty("resourceId").Deserialize<ResourceId>();
                    await VerifyAsync(example, () => client.Yield.AnchoredText(read, new PutAnchoredTextRequest
                    {
                        File = FileOf(data),
                        ContentChecksum = Text(data, "contentChecksum"),
                        Replaces = data.TryGetProperty("replaces", out _) ? Text(data, "replaces") : null,
                        JobId = data.TryGetProperty("jobId", out var job) ? job.Deserialize<JobId>() : null,
                        Attempt = data.TryGetProperty("attempt", out var attempt) ? attempt.Deserialize<JobAttempt>() : null,
                        Language = data.TryGetProperty("language", out _) ? Text(data, "language") : null,
                        Instrument = SurfaceInstrument(data),
                    }, deadline.Token), read,
                        new AddRepresentationResponse { Representation = new Representation { MediaType = AnchoredTextFormat, Rel = RepresentationRel.AnchoredText, Checksum = "9f86d081" } });
                    break;
                case "message":
                    await VerifyAsync(example, () => client.Yield.Message(example.Args.GetProperty("conversationId").Deserialize<ConversationId>(),
                        example.Args.GetProperty("turnId").Deserialize<TurnId>(), new PutMessageRequest
                        {
                            Name = Text(data, "name"),
                            File = FileOf(data),
                            Format = Text(data, "format"),
                            PriorTurnId = data.TryGetProperty("priorTurnId", out var prior) ? prior.Deserialize<TurnId>() : null,
                            RunId = data.TryGetProperty("runId", out var run) ? run.Deserialize<RunId>() : null,
                            Instrument = SurfaceInstrument(data),
                        }, deadline.Token), created, new CreateResourceResponse { ResourceId = created });
                    break;
                case "givenText":
                    await VerifyAsync(example, () => client.Yield.GivenText(new PutGivenTextRequest
                    {
                        MadeAs = data.GetProperty("madeAs").Deserialize<GivenTextKind>(),
                        File = FileOf(data),
                    }, deadline.Token), created, new CreateResourceResponse { ResourceId = created });
                    break;
                default: throw new InvalidOperationException("Unknown upload " + method);
            }
        }

        static ByteSource FileOf(JsonElement data) => ByteSources.ByteSourceOf(Encoding.UTF8.GetBytes(Text(data, "file")));

        static PutRepresentationRequest RepresentationOf(JsonElement data) => new()
        {
            File = FileOf(data),
            Format = Text(data, "format"),
            Rel = data.GetProperty("rel").Deserialize<AddedRepresentationRole>(),
            StorageUri = Text(data, "storageUri"),
            Instrument = SurfaceInstrument(data),
        };
    }

    [Fact]
    public async Task DisposingTheUploadAbandonsTheHttpRequest()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        using var client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming(), "token", http);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var sent = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        server.Other = async (_, cancellation) =>
        {
            sent.SetResult();
            await Task.Delay(Timeout.InfiniteTimeSpan, cancellation);
            return new HttpResponseMessage(HttpStatusCode.Accepted);
        };
        using var upload = client.Yield.Resource(new PutBinaryRequest { Name = "Notes", File = ByteSources.ByteSourceOf([1]), Format = "text/plain", StorageUri = "file://notes.txt" });
        await sent.Task.WaitAsync(deadline.Token);
        upload.Dispose();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => upload.CompleteAsync().WaitAsync(deadline.Token));
    }

    private const string AnchoredTextFormat = "application/vnd.xynolog.anchored-text+json";

    private static ResourceDescriptor SourceResource() => Required<ResourceDescriptor>(
        SurfaceFixture("context").GetProperty("focus").GetProperty("resource"));

    /// <summary>Holds an upload to what a surface case says it sends: the text members under their own names, an
    /// instrument and an attempt as the JSON its text is, each file's bytes as <c>content</c> beside what is stated of it, and the
    /// resource a file is added to, or the conversation and the turn a message is of, by the ids its path names.</summary>
    /// <remarks>An anchored text's format and role are no caller's to say, and the case does not state them: its form's
    /// are held to what they always are.</remarks>
    private static async Task VerifyUploadAsync(HttpRequestMessage request, JsonElement expected, CancellationToken cancellation)
    {
        var actual = new JsonObject();
        var path = request.RequestUri?.AbsolutePath ?? throw new InvalidOperationException("No address");
        GivenTextKind? given = expected.TryGetProperty("madeAs", out var madeAs) ? madeAs.Deserialize<GivenTextKind>() : null;
        if (Regex.Match(path, "^/conversations/([^/]+)/turns/([^/]+)$") is { Success: true } turn)
        {
            Assert.Equal(HttpMethod.Put, request.Method);
            actual["conversationId"] = turn.Groups[1].Value;
            actual["turnId"] = turn.Groups[2].Value;
        }
        else
        {
            Assert.Equal(HttpMethod.Post, request.Method);
            if (Regex.Match(path, "^/resources/([^/]+)/representations$") is { Success: true } added) actual["resourceId"] = added.Groups[1].Value;
            else Assert.Equal(given is null ? "/resources" : "/given-texts", path);
        }
        var parts = await ReadPartsAsync(request, cancellation);
        var anchored = expected.TryGetProperty("contentChecksum", out _);
        var further = new Queue<SentPart>(parts.Where(part => part.Name == "representation"));
        foreach (var part in parts)
        {
            switch (part.Name)
            {
                case "file":
                    Assert.Equal(given is { } kind ? GivenTextFormat.Of(kind) : anchored ? AnchoredTextFormat : Text(expected, "format"), part.MediaType);
                    actual["content"] = part.Text;
                    break;
                case "format" when anchored: Assert.Equal(AnchoredTextFormat, part.Text); break;
                case "rel" when anchored: Assert.Equal("anchored-text", part.Text); break;
                case "representation": break;
                case "representationFields":
                    var described = Assert.IsType<JsonArray>(JsonNode.Parse(part.Text));
                    foreach (var fields in described.Select(row => Assert.IsType<JsonObject>(row)))
                    {
                        var file = further.Dequeue();
                        Assert.Equal(file.MediaType, fields["format"]?.GetValue<string>());
                        fields["content"] = file.Text;
                        if (fields["instrument"] is { } instrument) fields["instrument"] = JsonNode.Parse(instrument.GetValue<string>());
                    }
                    actual["representations"] = described;
                    break;
                case "instrument" or "attempt": actual[part.Name] = JsonNode.Parse(part.Text); break;
                default: actual[part.Name] = part.Text; break;
            }
        }
        Assert.Empty(further);
        Assert.True(JsonElement.DeepEquals(expected, JsonSerializer.SerializeToElement(actual)));
    }
}
