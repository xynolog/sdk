using Xynolog.Errors;
using System.Diagnostics;
using System.Net;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Net.Http.Headers;
using Xynolog.Identifiers;
using Xynolog.Resources;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog.Http;

/// <summary>Uploads and reads content over a transport's HTTP connection to its gateway: resources', the messages of
/// conversations, and the texts a model is given beside one. Reads conversations and their runs.</summary>
public sealed class HttpContentTransport(HttpTransport transport) : IDisposable
{
    private readonly CancellationTokenSource lifetime = new();
    private readonly object gate = new();
    private readonly HashSet<Stream> streams = [];
    private bool closed;

    /// <summary>The channel a bus log line of an upload or a read of content names.</summary>
    private const string Channel = "content";

    /// <summary>The media type of a packed anchored text: what one is uploaded as, and asked for by.</summary>
    private static readonly string AnchoredTextFormat =
        WireEnumConverter<AnchoredTextFieldsFormat>.Wire(AnchoredTextFieldsFormat.ApplicationVndXynologAnchoredTextPlusJson);

    /// <summary>Ends every read in progress, closing the streams it handed out.</summary>
    public void Dispose()
    {
        Stream[] ending;
        lock (gate)
        {
            if (closed) return;
            closed = true;
            ending = streams.ToArray();
            streams.Clear();
        }
        try { lifetime.Cancel(); }
        finally
        {
            foreach (var stream in ending) stream.Dispose();
            lifetime.Dispose();
        }
    }

    private void Released(Stream stream) { lock (gate) { streams.Remove(stream); } }

    private CancellationTokenSource Link(CancellationToken cancellation)
    {
        lock (gate)
        {
            ObjectDisposedException.ThrowIf(closed, this);
            return CancellationTokenSource.CreateLinkedTokenSource(lifetime.Token, cancellation);
        }
    }

    /// <summary>Uploads a resource, with the further files its request states, reporting its progress, and returns the
    /// new resource's id.</summary>
    public async Task<ResourceId> PutBinaryAsync(PutBinaryRequest request, IProgress<UploadProgress>? progress = null, CancellationToken cancellation = default) =>
        (await UploadAsync(request, progress, cancellation).ConfigureAwait(Spawning.Captures)).ResourceId;

    internal Task<CreateResourceResponse> UploadAsync(PutBinaryRequest request, IProgress<UploadProgress>? progress, CancellationToken cancellation) =>
        UploadAsync<CreateResourceResponse>(
            new UploadForm(
                GatewayRoute.UploadResource,
                [.. Fields(request)],
                [
                    new FilePart(ResourceUploadField.File, request.File, request.Name, request.Format),
                    .. (request.Representations ?? []).Select(further => PartOf(ResourceUploadField.Representation, further)),
                ],
                new JsonObject { ["name"] = request.Name, ["format"] = request.Format, ["storageUri"] = request.StorageUri }),
            created => created.ResourceId, progress, cancellation);

    /// <summary>Adds a file to a resource, beside its display, reporting its progress, and returns the representation as
    /// the resource holds it: the one it held before, when it held the same bytes.</summary>
    public Task<AddRepresentationResponse> PutRepresentationAsync(ResourceId resource, PutRepresentationRequest request, IProgress<UploadProgress>? progress = null, CancellationToken cancellation = default) =>
        UploadAsync<AddRepresentationResponse>(
            new UploadForm(
                GatewayRoute.UploadRepresentation with { Path = PathOf(GatewayRoute.UploadRepresentation, resource) },
                [.. Members(Described(request))],
                [PartOf(RepresentationUploadField.File, request)],
                new JsonObject { ["resourceId"] = resource.Value, ["format"] = request.Format, ["rel"] = WireEnumConverter<AddedRepresentationRole>.Wire(request.Rel), ["storageUri"] = request.StorageUri }),
            _ => resource, progress, cancellation);

    /// <summary>Uploads the anchored text of what a resource shows, or showed: one more file of it, whose place no upload
    /// names. It reports its progress, and returns the representation as the resource holds it.</summary>
    public Task<AddRepresentationResponse> PutAnchoredTextAsync(ResourceId resource, PutAnchoredTextRequest request, IProgress<UploadProgress>? progress = null, CancellationToken cancellation = default)
    {
        var stated = Described(request);
        var rel = WireEnumConverter<AnchoredTextFieldsRel>.Wire(stated.Rel);
        return UploadAsync<AddRepresentationResponse>(
            new UploadForm(
                GatewayRoute.UploadRepresentation with { Path = PathOf(GatewayRoute.UploadRepresentation, resource) },
                [.. Members(stated)],
                [new FilePart(AnchoredTextUploadField.File, request.File, rel, AnchoredTextFormat)],
                new JsonObject { ["resourceId"] = resource.Value, ["format"] = AnchoredTextFormat, ["rel"] = rel, ["contentChecksum"] = stated.ContentChecksum }),
            _ => resource, progress, cancellation);
    }

    /// <summary>Uploads a message as a turn of a conversation, reporting its progress, and returns the id of the resource
    /// the message is. The turn's ids name the upload, so one sent again is the same turn.</summary>
    public async Task<ResourceId> PutMessageAsync(ConversationId conversation, TurnId turn, PutMessageRequest request, IProgress<UploadProgress>? progress = null, CancellationToken cancellation = default) =>
        (await UploadAsync(conversation, turn, request, progress, cancellation).ConfigureAwait(Spawning.Captures)).ResourceId;

    internal Task<CreateResourceResponse> UploadAsync(ConversationId conversation, TurnId turn, PutMessageRequest request, IProgress<UploadProgress>? progress, CancellationToken cancellation) =>
        UploadAsync<CreateResourceResponse>(
            new UploadForm(
                GatewayRoute.UploadMessage with { Path = PathOf(GatewayRoute.UploadMessage, ("conversationId", conversation.Value), ("turnId", turn.Value)) },
                [.. Fields(request)],
                [new FilePart(MessageUploadField.File, request.File, request.Name, request.Format)],
                new JsonObject { ["conversationId"] = conversation.Value, ["turnId"] = turn.Value, ["name"] = request.Name, ["format"] = request.Format }),
            created => created.ResourceId, progress, cancellation);

    /// <summary>Uploads a text a model is given beside a conversation, reporting its progress, and returns the id of the
    /// resource that holds the text. The same text is one resource, whoever sends it.</summary>
    public async Task<ResourceId> PutGivenTextAsync(PutGivenTextRequest request, IProgress<UploadProgress>? progress = null, CancellationToken cancellation = default) =>
        (await UploadAsync(request, progress, cancellation).ConfigureAwait(Spawning.Captures)).ResourceId;

    // The upload names no file and states no format: its part is named by which text it is, and has the media type the
    // knowledge base keeps that text as.
    internal Task<CreateResourceResponse> UploadAsync(PutGivenTextRequest request, IProgress<UploadProgress>? progress, CancellationToken cancellation)
    {
        var madeAs = WireEnumConverter<GivenTextKind>.Wire(request.MadeAs);
        var format = GivenTextFormat.Of(request.MadeAs);
        return UploadAsync<CreateResourceResponse>(
            new UploadForm(
                GatewayRoute.UploadGivenText,
                [(GivenTextUploadField.MadeAs, madeAs)],
                [new FilePart(GivenTextUploadField.File, request.File, madeAs, format)],
                new JsonObject { ["madeAs"] = madeAs, ["format"] = format }),
            created => created.ResourceId, progress, cancellation);
    }

    private async Task<T> UploadAsync<T>(UploadForm form, Func<T, ResourceId> resourceOf, IProgress<UploadProgress>? progress, CancellationToken cancellation) where T : class
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        foreach (var file in form.Files)
        {
            // A line break is refused whatever a .NET's parser takes in a quoted parameter: it would head the file's part as a line of its own.
            if (file.Format.AsSpan().ContainsAny('\r', '\n') || !MediaTypeHeaderValue.TryParse(file.Format, out _))
                throw transport.Report(new TransportError(TransportErrorCode.Error, $"{form.Route.Path}: the format {JsonSerializer.Serialize(file.Format)} is no media type"));
        }
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentPut, new ActivityTagsCollection { { TelemetryKeys.ContentFormat, form.Files[0].Format } });
        var sources = new List<Sending>();
        try
        {
            foreach (var file in form.Files) sources.Add(Begin(file.Bytes, form.Route.Path, progress));
            // None when any one source states none.
            var total = sources.Aggregate((long?)0, (sum, source) => sum + source.Length);
            if (total is long size)
            {
                form.Logged["sizeBytes"] = size;
                activity?.SetTag(TelemetryKeys.ContentSizeBytes, size);
            }
            BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.PUT, Channel, null, null, JsonSerializer.SerializeToElement(form.Logged), Activity.Current?.Context ?? default);
            progress?.Report(new UploadProgress.Started(new UploadProgressStarted { TotalBytes = total }));
            // A sending sends its files in turn, so what it has sent is each file before the one it is at, and what of that
            // one has gone.
            var gone = new long[sources.Count];
            // An upload sent again reports nothing less than it has: its progress is the most any sending of it has sent.
            long? most = null;
            void Sent(int file, long count)
            {
                gone[file] = count;
                var sent = gone.Take(file + 1).Sum();
                if (sent <= most) return;
                most = sent;
                progress?.Report(new UploadProgress.Progress(new UploadProgressProgress { BytesUploaded = sent, TotalBytes = total }));
            }
            using var response = await transport.ExchangeAsync(form.Route.Method, form.Route.Path, () => Opened(form, sources, Sent), upload: true, keyed: form.Route.Keyed, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
            var answer = await transport.ReplyAsync<T>(response, form.Route.Path, cancellation).ConfigureAwait(Spawning.Captures);
            progress?.Report(new UploadProgress.Finished(new UploadProgressFinished { ResourceId = resourceOf(answer) }));
            return answer;
        }
        finally
        {
            foreach (var source in sources) source.Dispose();
        }
    }

    /// <summary>One file's bytes, as the upload's sendings read them. A held file that cannot be opened has no size: the
    /// upload begins stating none, and ends with its source's failure.</summary>
    private Sending Begin(ByteSource source, string path, IProgress<UploadProgress>? progress)
    {
        try
        {
            return Sending.Of(source, failure => transport.Report(new TransportError(TransportErrorCode.Error,
                path + ": the upload's source could not be released", inner: failure)));
        }
        catch (SourceFailure unopened)
        {
            progress?.Report(new UploadProgress.Started(new UploadProgressStarted()));
            throw transport.Report(new TransportError(TransportErrorCode.Error, path + ": " + unopened.Message, inner: unopened.InnerException));
        }
    }

    /// <summary>The form as one sending sends it, each file opened for it. A file that cannot be opened fails the
    /// sending before any of it goes, and those opened before it are released.</summary>
    private static MultipartFormDataContent Opened(UploadForm upload, List<Sending> sources, Action<int, long> sent)
    {
        var form = new MultipartFormDataContent { HeaderEncodingSelector = (_, _) => Encoding.UTF8 };
        try
        {
            foreach (var (field, value) in upload.Fields) form.Add(new StringContent(value), field);
            foreach (var (index, (file, source)) in upload.Files.Zip(sources).Index())
            {
                var content = new SourceContent(source, count => sent(index, count));
                content.Headers.ContentType = MediaTypeHeaderValue.Parse(file.Format);
                content.Headers.ContentDisposition = Named(file);
                form.Add(content);
                content.Open();
            }
            return form;
        }
        catch { form.Dispose(); throw; }
    }

    /// <summary>An upload: its route, its form's text members and its files, each in the order they are sent, the
    /// upload's own file first, and what its bus log line shows beside its size.</summary>
    private sealed record UploadForm(GatewayRoute Route, (string Field, string Value)[] Fields, FilePart[] Files, JsonObject Logged);

    /// <summary>A file of an upload: the form's member it is sent as, its bytes, and the name and media type its part
    /// states.</summary>
    private sealed record FilePart(string Field, ByteSource Bytes, string Name, string Format);

    /// <summary>The header that names a file's part: what would end the name, or the line, is escaped. .NET's own way to
    /// state a file's name refuses a blank one and one that holds a quote, and writes one beyond ASCII as a mail
    /// does.</summary>
    private static ContentDispositionHeaderValue Named(FilePart file)
    {
        var name = file.Name.Replace("\\", "\\\\", StringComparison.Ordinal).Replace("\"", "\\\"", StringComparison.Ordinal)
            .Replace("\r", "%0D", StringComparison.Ordinal).Replace("\n", "%0A", StringComparison.Ordinal).Replace("\0", "%00", StringComparison.Ordinal);
        return new("form-data") { Name = file.Field, Parameters = { new("filename", $"\"{name}\"") } };
    }

    /// <summary>The part of a file beside the display, named by the last segment of where it goes.</summary>
    private static FilePart PartOf(string field, PutRepresentationRequest request) =>
        new(field, request.File, request.StorageUri[(request.StorageUri.LastIndexOf('/') + 1)..], request.Format);

    /// <summary>Each member of <paramref name="request"/> but its files' bytes, under its own name, in the order the form
    /// states them: text as it is, any other value as its JSON. A member the request has no value for is not sent.</summary>
    private static IEnumerable<(string Field, string Value)> Fields(PutBinaryRequest request)
    {
        (string Field, string? Value)[] stated =
        [
            (ResourceUploadField.Name, request.Name),
            (ResourceUploadField.RepresentationFields, request.Representations is { Count: > 0 } further ? Json(further.Select(Described)) : null),
            (ResourceUploadField.Format, request.Format),
            (ResourceUploadField.StorageUri, request.StorageUri),
            (ResourceUploadField.Language, request.Language),
            (ResourceUploadField.EntityTypes, Json(request.EntityTypes)),
            (ResourceUploadField.SourceAnnotationId, request.SourceAnnotationId?.Value),
            (ResourceUploadField.SourceResourceId, request.SourceResourceId?.Value),
            (ResourceUploadField.GenerationPrompt, request.GenerationPrompt),
            (ResourceUploadField.OriginatedFrom, Json(request.OriginatedFrom)),
            (ResourceUploadField.Instrument, Json(request.Instrument)),
            (ResourceUploadField.JobId, request.JobId?.Value),
            (ResourceUploadField.Attempt, Json(request.Attempt)),
            (ResourceUploadField.IsDraft, Json(request.IsDraft)),
            (ResourceUploadField.CloneToken, request.CloneToken),
            (ResourceUploadField.ArchiveOriginal, Json(request.ArchiveOriginal)),
        ];
        return Stated(stated);
    }

    /// <summary>Each member of an added file's form but its bytes, which are those of <paramref name="described"/>, what
    /// the upload states of the file: every one a text, in the order its schema states them.</summary>
    private static IEnumerable<(string Field, string Value)> Members<T>(T described) =>
        JsonSerializer.SerializeToElement(described).EnumerateObject().Select(member => (member.Name, member.Value.ToString()));

    /// <summary>Each member of a message but its bytes, under its own name, in the order the form states them: text as it
    /// is, its instrument as JSON. A member the request has no value for is not sent.</summary>
    private static IEnumerable<(string Field, string Value)> Fields(PutMessageRequest request)
    {
        (string Field, string? Value)[] stated =
        [
            (MessageUploadField.Name, request.Name),
            (MessageUploadField.Format, request.Format),
            (MessageUploadField.PriorTurnId, request.PriorTurnId?.Value),
            (MessageUploadField.RunId, request.RunId?.Value),
            (MessageUploadField.Instrument, Json(request.Instrument)),
        ];
        return Stated(stated);
    }

    /// <summary>The members a form sends: those that have a value.</summary>
    private static IEnumerable<(string Field, string Value)> Stated((string Field, string? Value)[] members)
    {
        foreach (var (field, value) in members)
            if (value is not null) yield return (field, value);
    }

    /// <summary>What an upload states of a file beside the display. An empty language is none.</summary>
    private static RepresentationFields Described(PutRepresentationRequest request) =>
        new()
        {
            Format = request.Format,
            Rel = request.Rel,
            StorageUri = request.StorageUri,
            Language = request.Language is "" ? null : request.Language,
            Instrument = Json(request.Instrument),
        };

    /// <summary>What an upload states of an anchored text. An empty language is none.</summary>
    private static AnchoredTextFields Described(PutAnchoredTextRequest request) =>
        new()
        {
            ContentChecksum = request.ContentChecksum,
            Replaces = request.Replaces,
            JobId = request.JobId,
            Attempt = Json(request.Attempt),
            Language = request.Language is "" ? null : request.Language,
            Instrument = Json(request.Instrument),
        };

    private static string? Json<T>(T value) => value is null ? null : JsonSerializer.Serialize(value);

    /// <summary>Reads one of a resource's representations whole: its display, or, given a
    /// <paramref name="checksum"/>, the one that has it.</summary>
    public async Task<ResourceRepresentation> GetBinaryAsync(ResourceId resource, string? checksum = null, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGet, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null, Asked(resource, null, checksum), Activity.Current?.Context ?? default);
        using var response = await BytesAsync(resource, checksum, cancellation).ConfigureAwait(Spawning.Captures);
        return new ResourceRepresentation { Data = new Binary(await response.Content.ReadAsByteArrayAsync(cancellation).ConfigureAwait(Spawning.Captures)), ContentType = ContentType(response.Content) };
    }

    /// <summary>Opens one of a resource's representations as a stream, which the caller disposes, closing the response it
    /// reads: its display, or, given a <paramref name="checksum"/>, the one that has it.</summary>
    public async Task<ResourceRepresentationStream> GetBinaryStreamAsync(ResourceId resource, string? checksum = null, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        var activity = SdkTelemetry.Start(TelemetrySpans.ContentGet, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value }, { TelemetryKeys.ContentStream, true } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null, Asked(resource, "stream", checksum), Activity.Current?.Context ?? default);
        var response = await BytesAsync(resource, checksum, cancellation).ConfigureAwait(Spawning.Captures);
        try
        {
            var mediaType = ContentType(response.Content);
            var stream = new ResponseStream(await response.Content.ReadAsStreamAsync(cancellation).ConfigureAwait(Spawning.Captures), response, activity, lifetime.Token, Released);
            lock (gate)
            {
                ObjectDisposedException.ThrowIf(closed, this);
                streams.Add(stream);
            }
            return new ResourceRepresentationStream { Stream = stream, ContentType = mediaType };
        }
        catch { activity?.Dispose(); response.Dispose(); throw; }
    }

    /// <summary>The answer to a read of a resource's bytes. Any media type will do, which the request says, so that one a
    /// caller-owned <see cref="HttpClient"/> asks for by default brings no other of the resource's files.</summary>
    private Task<HttpResponseMessage> BytesAsync(ResourceId resource, string? checksum, CancellationToken cancellation) =>
        transport.ExchangeAsync(GatewayRoute.GetResourceRepresentation.Method, BytesPath(resource, checksum),
            accept: GatewayMedia.GetResourceRepresentationAnswers, cancellation: cancellation);

    /// <summary>
    /// Reads a resource's anchored text, of what it shows now, asked for by its media type: which of the resource's files
    /// that is, the knowledge base says. The answer is the text unpacked, the decline that says why there is none, or that
    /// there is no such text here (<c>no-map</c>) or none yet (<c>not-yet</c>).
    /// </summary>
    /// <exception cref="TransportError">The gateway refused the read for another reason, or gave bytes that are no anchored
    /// text.</exception>
    public async Task<AnchoredTextAnswer> GetAnchoredTextAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGet, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null,
            JsonSerializer.SerializeToElement(new JsonObject { ["resourceId"] = resource.Value, ["accept"] = AnchoredTextFormat }), Activity.Current?.Context ?? default);
        var (response, refused) = await transport.ExchangedAsync(GatewayRoute.GetResourceRepresentation.Method, BytesPath(resource, null),
            accept: AnchoredTextFormat, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
        using (response)
        {
            if (refused is not null)
                return WhyAbsent((int)response.StatusCode, refused.Body) is { } kind
                    ? new AnchoredTextAnswer.AnchoredTextAbsent(new AnchoredTextAbsent { Kind = kind })
                    : throw transport.Report(refused.Failure);
            var packed = await response.Content.ReadAsByteArrayAsync(cancellation).ConfigureAwait(Spawning.Captures);
            try
            {
                return AnchoredTexts.UnpackAnchoredText(packed) switch
                {
                    ExtractionOutcome.ExtractedText(var text) => new AnchoredTextAnswer.ExtractedText(text),
                    ExtractionOutcome.ExtractionDeclined(var declined) => new AnchoredTextAnswer.ExtractionDeclined(declined),
                };
            }
            catch (TransportError broken) { throw transport.Report(broken); }
        }
    }

    /// <summary>Why a resource has no anchored text to give, where a refusal of <paramref name="status"/> says so, or null
    /// where it says something else.</summary>
    private static AnchoredTextAbsentKind? WhyAbsent(int status, string body)
    {
        try
        {
            return status switch
            {
                406 when Required.TryRead<RepresentationNotAcceptable>(ReceivedJson.Read(body), out var said, out _) => said.Code switch
                {
                    RepresentationNotAcceptableCode.NotYet => AnchoredTextAbsentKind.NotYet,
                    RepresentationNotAcceptableCode.NoSuchType => AnchoredTextAbsentKind.NoMap,
                },
                404 when Required.TryRead<RepresentationNotFound>(ReceivedJson.Read(body), out var said, out _)
                    && said.Code == RepresentationNotFoundCode.Representation => AnchoredTextAbsentKind.NoMap,
                _ => null,
            };
        }
        catch (JsonException) { return null; }
    }

    /// <summary>Reads a resource's description as JSON-LD.</summary>
    public async Task<GetResourceResponse> GetResourceGraphAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGetGraph, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null, Asked(resource, "graph", null), Activity.Current?.Context ?? default);
        return await transport.AnswerAsync<GetResourceResponse>(GatewayRoute.GetResourceRepresentationAsLdJson.Method,
            PathOf(GatewayRoute.GetResourceRepresentationAsLdJson, resource), accept: GatewayMedia.GetResourceRepresentationAsLdJsonAnswers, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }
    /// <summary>Reads the annotations on a resource.</summary>
    public async Task<GetAnnotationsResponse> GetAnnotationsAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGetAnnotations, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null, Asked(resource, "annotations", null), Activity.Current?.Context ?? default);
        return await transport.AnswerAsync<GetAnnotationsResponse>(GatewayRoute.GetResourceAnnotations.Method, PathOf(GatewayRoute.GetResourceAnnotations, resource), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }
    /// <summary>Reads a conversation: its turns, and the runs of models over it.</summary>
    public async Task<Conversation> GetConversationAsync(ConversationId conversation, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null,
            JsonSerializer.SerializeToElement(new JsonObject { ["conversationId"] = conversation.Value }), Activity.Current?.Context ?? default);
        return await transport.AnswerAsync<Conversation>(GatewayRoute.GetConversation.Method,
            PathOf(GatewayRoute.GetConversation, ("conversationId", conversation.Value)), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }
    /// <summary>Reads one run over a conversation, with each tool it called and what came of the call.</summary>
    public async Task<ConversationRunDetail> GetConversationRunAsync(ConversationId conversation, RunId run, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null,
            JsonSerializer.SerializeToElement(new JsonObject { ["conversationId"] = conversation.Value, ["runId"] = run.Value }), Activity.Current?.Context ?? default);
        return await transport.AnswerAsync<ConversationRunDetail>(GatewayRoute.GetConversationRun.Method,
            PathOf(GatewayRoute.GetConversationRun, ("conversationId", conversation.Value), ("runId", run.Value)), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }
    /// <summary>What a bus log line of a read of <paramref name="resource"/> shows: the resource, the checksum its
    /// representation is asked for by, when it is, and which of its reads it is, when it is not of its bytes whole.</summary>
    private static JsonElement Asked(ResourceId resource, string? read, string? checksum)
    {
        var asked = new JsonObject { ["resourceId"] = resource.Value };
        if (checksum is not null) asked["checksum"] = checksum;
        if (read is not null) asked[read] = true;
        return JsonSerializer.SerializeToElement(asked);
    }

    private static string ContentType(HttpContent content) =>
        (content.Headers.NonValidated.TryGetValues("Content-Type", out var values) ? values.FirstOrDefault() : null)
        ?? throw new TransportError(TransportErrorCode.Error, "The content response has no media type");

    private static string PathOf(GatewayRoute route, ResourceId resource) => PathOf(route, ("id", resource.Value));

    /// <summary>The route's path with each parameter it names filled from <paramref name="values"/>. A path that names
    /// another fails.</summary>
    private static string PathOf(GatewayRoute route, params ReadOnlySpan<(string Parameter, string Value)> values)
    {
        var path = route.Path;
        foreach (var (parameter, value) in values) path = path.Replace("{" + parameter + "}", Uri.EscapeDataString(value), StringComparison.Ordinal);
        return path.Contains('{', StringComparison.Ordinal) ? throw new InvalidOperationException(path + " has a parameter with no value.") : path;
    }

    /// <summary>Where a resource's bytes are read: its display's, or those of the representation that has
    /// <paramref name="checksum"/>.</summary>
    private static string BytesPath(ResourceId resource, string? checksum) =>
        checksum is null ? PathOf(GatewayRoute.GetResourceRepresentation, resource) : BytesPath(GatewayRoute.GetResourceRepresentation, resource, checksum);

    private static string BytesPath(GatewayRoute route, ResourceId resource, string checksum) =>
        PathOf(route, resource) + "?" + GatewayQueryParameter.Checksum + "=" + Uri.EscapeDataString(checksum);

    /// <summary>Where an address reads the bytes of the representation that has <paramref name="checksum"/>, opened by
    /// <paramref name="token"/>, a media token for it.</summary>
    internal static string MediaPath(ResourceId resource, string checksum, string token) =>
        BytesPath(GatewayRoute.GetResourceRepresentationWithMediaToken, resource, checksum) + "&" + GatewayQueryParameter.MediaToken + "=" + Uri.EscapeDataString(token);

    /// <summary>What every sending of an upload reads of one of its files: how it opens the bytes, and the one length the
    /// upload states of them. A held file is opened as the upload begins, and states the size of that opening, which the
    /// first sending reads; each later sending opens it afresh, and one that finds it another size fails before it is
    /// sent. It is opened for reading alone, leaving it to others to write: one written to as it is sent gives other than
    /// that length. What a sending opened it releases; a release that fails is told to <c>unreleased</c>, and the sending
    /// ends as it would have: after a 2xx the upload has its answer, and on a failure that failure stands.</summary>
    private sealed class Sending(Func<Stream> open, long? length, Stream? first, Action<Exception> unreleased) : IDisposable
    {
        private Stream? unread = first;

        internal long? Length => length;

        internal static Sending Of(ByteSource source, Action<Exception> unreleased) => source switch
        {
            ByteSource.Produced produced => new(produced.Open, produced.Length, null, unreleased),
            ByteSource.Held held => Held(new FileInfo(held.File.FullName), unreleased),
        };

        /// <summary>An opening of the bytes for one sending. One that cannot be made fails as a
        /// <see cref="SourceFailure"/>.</summary>
        internal Stream Open() => Interlocked.Exchange(ref unread, null) ?? Opened(open);

        internal void Release(Stream opened) => Released(opened, unreleased);

        /// <summary>Releases the held file's first opening when no sending read it.</summary>
        public void Dispose()
        {
            if (Interlocked.Exchange(ref unread, null) is { } left) Release(left);
        }

        private static Sending Held(FileInfo file, Action<Exception> unreleased)
        {
            var first = Opened(() => OpenRead(file));
#if NET11_0_OR_GREATER
            // .NET 11 reads a file's kind from its handle; .NET 10 reads none, and refuses only a directory, as it opens.
            if (first.SafeFileHandle.Type != FileHandleType.RegularFile)
            {
                Released(first, unreleased);
                throw new SourceFailure("could not be opened: it is not a regular file", null);
            }
#endif
            var size = Measured(first, unreleased);
            return new(() => Sized(OpenRead(file), size, unreleased), size, first, unreleased);
        }

        private static FileStream OpenRead(FileInfo file) => file.Open(new FileStreamOptions
        {
            Mode = FileMode.Open,
            Access = FileAccess.Read,
            Share = FileShare.ReadWrite | FileShare.Delete,
            Options = FileOptions.Asynchronous | FileOptions.SequentialScan,
        });

        private static FileStream Sized(FileStream opened, long size, Action<Exception> unreleased)
        {
            var found = Measured(opened, unreleased);
            if (found == size) return opened;
            Released(opened, unreleased);
            throw new SourceFailure($"is {found} bytes, not the {size} it states", null);
        }

        private static long Measured(Stream opened, Action<Exception> unreleased)
        {
            try { return opened.Length; }
            catch (Exception error)
            {
                Released(opened, unreleased);
                throw new SourceFailure("could not be measured", error);
            }
        }

        private static T Opened<T>(Func<T> open) where T : Stream
        {
            try { return open(); }
            catch (Exception error) when (error is not SourceFailure) { throw new SourceFailure("could not be opened", error); }
        }

        private static void Released(Stream opened, Action<Exception> unreleased)
        {
            try { opened.Dispose(); }
            catch (Exception failure) { unreleased(failure); }
        }
    }

    /// <summary>One file's bytes, for one sending: the opening <see cref="Open"/> makes, and an opening afresh for each
    /// time it is sent again. It states their length only where the sending does, and releases each opening however its
    /// sending ends, and the first when it is disposed unsent. A source that cannot be opened or read, or that gives
    /// other than the length it states, fails the sending as a <see cref="SourceFailure"/>.</summary>
    private sealed class SourceContent(Sending source, Action<long> sent) : HttpContent
    {
        private Stream? unread;

        internal void Open() => unread = source.Open();

        protected override bool TryComputeLength(out long length)
        {
            length = source.Length ?? 0;
            return source.Length is not null;
        }

        protected override Task SerializeToStreamAsync(Stream stream, TransportContext? context) => SerializeToStreamAsync(stream, context, CancellationToken.None);

        protected override async Task SerializeToStreamAsync(Stream stream, TransportContext? context, CancellationToken cancellationToken)
        {
            var opened = Interlocked.Exchange(ref unread, null) ?? source.Open();
            try
            {
                var buffer = new byte[65536];
                var count = 0L;
                while (await ReadAsync(opened, buffer, cancellationToken).ConfigureAwait(Spawning.Captures) is var read and > 0)
                {
                    count += read;
                    if (count > source.Length) throw new SourceFailure($"gave more than the {source.Length} bytes it states", null);
                    await stream.WriteAsync(buffer.AsMemory(0, read), cancellationToken).ConfigureAwait(Spawning.Captures);
                    sent(count);
                }
                if (count < source.Length) throw new SourceFailure($"gave {count} of the {source.Length} bytes it states", null);
                // An empty source reports that none of it has gone, so every upload's last report is all of its bytes.
                sent(count);
            }
            finally { source.Release(opened); }
        }

        private static async Task<int> ReadAsync(Stream opened, byte[] buffer, CancellationToken cancellation)
        {
            try { return await opened.ReadAsync(buffer, cancellation).ConfigureAwait(Spawning.Captures); }
            catch (Exception error) when (error is not OperationCanceledException || !cancellation.IsCancellationRequested)
            {
                throw new SourceFailure("could not be read", error);
            }
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing && Interlocked.Exchange(ref unread, null) is { } left) source.Release(left);
            base.Dispose(disposing);
        }
    }

    private sealed class ResponseStream(Stream stream, HttpResponseMessage response, Activity? activity, CancellationToken lifetime, Action<Stream> released) : Stream
    {
        private int closed;
        public override bool CanRead => Volatile.Read(ref closed) == 0 && stream.CanRead;
        public override bool CanSeek => false;
        public override bool CanWrite => false;
        public override long Length => throw new NotSupportedException();
        public override long Position { get => throw new NotSupportedException(); set => throw new NotSupportedException(); }
        public override int Read(byte[] buffer, int offset, int count) => stream.Read(buffer, offset, count);
        public override async ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default)
        {
            using var linked = CancellationTokenSource.CreateLinkedTokenSource(lifetime, cancellationToken);
            return await stream.ReadAsync(buffer, linked.Token).ConfigureAwait(Spawning.Captures);
        }
        public override void Flush() => throw new NotSupportedException();
        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();
        public override void SetLength(long value) => throw new NotSupportedException();
        public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();
        protected override void Dispose(bool disposing)
        {
            if (disposing && Interlocked.Exchange(ref closed, 1) == 0)
            {
                stream.Dispose();
                response.Dispose();
                activity?.Dispose();
                released(this);
            }
            base.Dispose(disposing);
        }
    }
}

/// <summary>An upload's source that failed as a sending read it: one the upload ends with, never sent again.</summary>
internal sealed class SourceFailure(string what, Exception? inner) : Exception("the upload's source " + what, inner)
{
    /// <summary>The source's failure <paramref name="error"/> is, or wraps, as the HTTP library wraps what its content
    /// throws.</summary>
    internal static SourceFailure? In(Exception? error) =>
        error switch
        {
            null => null,
            SourceFailure failure => failure,
            _ => In(error.InnerException),
        };
}
