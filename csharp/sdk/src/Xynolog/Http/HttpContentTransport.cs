using Xynolog.Errors;
using System.Diagnostics;
using System.Net;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Net.Http.Headers;
using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog.Http;

/// <summary>Uploads and reads resources' content over a transport's HTTP connection to its gateway.</summary>
public sealed class HttpContentTransport(HttpTransport transport) : IDisposable
{
    private readonly CancellationTokenSource lifetime = new();
    private readonly object gate = new();
    private readonly HashSet<Stream> streams = [];
    private bool closed;

    /// <summary>The channel a bus log line of an upload or a read of content names.</summary>
    private const string Channel = "content";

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

    /// <summary>Uploads a resource, reporting its progress, and returns the new resource's id.</summary>
    public async Task<ResourceId> PutBinaryAsync(PutBinaryRequest request, IProgress<UploadProgress>? progress = null, CancellationToken cancellation = default) =>
        (await UploadAsync(request, progress, cancellation).ConfigureAwait(Spawning.Captures)).ResourceId;

    internal async Task<CreateResourceResponse> UploadAsync(PutBinaryRequest request, IProgress<UploadProgress>? progress, CancellationToken cancellation)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        var stated = Sending.Of(request.File);
        var put = new JsonObject { ["name"] = request.Name, ["format"] = request.Format, ["storageUri"] = request.StorageUri };
        var tags = new ActivityTagsCollection { { TelemetryKeys.ContentFormat, request.Format } };
        if (stated.Length is long size)
        {
            put["sizeBytes"] = size;
            tags.Add(TelemetryKeys.ContentSizeBytes, size);
        }
        BusLog.Line(BusOp.Put, Channel, null, null, JsonSerializer.SerializeToElement(put));
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentPut, tags);
        progress?.Report(new UploadProgress.Started(new UploadProgressStarted { TotalBytes = stated.Length }));
        // An upload sent again reports nothing less than it has: its progress is the most any sending of it has sent.
        long? most = null;
        void Sent(long sent)
        {
            if (sent <= most) return;
            most = sent;
            progress?.Report(new UploadProgress.Progress(new UploadProgressProgress { BytesUploaded = sent, TotalBytes = stated.Length }));
        }
        using var response = await transport.ExchangeAsync(GatewayRoute.UploadResource.Method, GatewayRoute.UploadResource.Path, () =>
        {
            stated.Unchanged(request.File);
            var form = new MultipartFormDataContent();
            foreach (var (field, value) in Fields(request)) form.Add(new StringContent(value), field);
            var file = new SourceContent(stated, Sent, failure => transport.Report(new TransportError(TransportErrorCode.Error,
                GatewayRoute.UploadResource.Path + ": the upload's source could not be released", inner: failure)));
            file.Headers.ContentType = new MediaTypeHeaderValue(request.Format);
            form.Add(file, UploadField.File, request.Name);
            return form;
        }, upload: true, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
        var created = await transport.ReplyAsync<CreateResourceResponse>(response, GatewayRoute.UploadResource.Path, cancellation).ConfigureAwait(Spawning.Captures);
        progress?.Report(new UploadProgress.Finished(new UploadProgressFinished { ResourceId = created.ResourceId }));
        return created;
    }

    /// <summary>Each member of <paramref name="request"/> but its bytes, under its own name, in the order the form states
    /// them: text as it is, any other value as its JSON. A member the request has no value for is not sent.</summary>
    internal static IEnumerable<(string Field, string Value)> Fields(PutBinaryRequest request)
    {
        (string Field, string? Value)[] stated =
        [
            (UploadField.Name, request.Name),
            (UploadField.Format, request.Format),
            (UploadField.StorageUri, request.StorageUri),
            (UploadField.Language, request.Language),
            (UploadField.EntityTypes, Json(request.EntityTypes)),
            (UploadField.SourceAnnotationId, request.SourceAnnotationId?.Value),
            (UploadField.SourceResourceId, request.SourceResourceId?.Value),
            (UploadField.GenerationPrompt, request.GenerationPrompt),
            (UploadField.Generator, Json(request.Generator)),
            (UploadField.JobId, request.JobId?.Value),
            (UploadField.IsDraft, Json(request.IsDraft)),
            (UploadField.CloneToken, request.CloneToken),
            (UploadField.ArchiveOriginal, Json(request.ArchiveOriginal)),
        ];
        foreach (var (field, value) in stated)
            if (value is not null) yield return (field, value);
    }

    private static string? Json<T>(T value) => value is null ? null : JsonSerializer.Serialize(value);

    /// <summary>Reads a resource's representation whole.</summary>
    public async Task<ResourceRepresentation> GetBinaryAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        BusLog.Line(BusOp.Get, Channel, null, null, Asked(resource, null));
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGet, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        using var response = await transport.ExchangeAsync(GatewayRoute.GetResourceRepresentation.Method, PathOf(GatewayRoute.GetResourceRepresentation, resource), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
        return new ResourceRepresentation { Data = new Binary(await response.Content.ReadAsByteArrayAsync(cancellation).ConfigureAwait(Spawning.Captures)), ContentType = ContentType(response.Content) };
    }

    /// <summary>Opens a resource's representation as a stream, which the caller disposes, closing the response it reads.</summary>
    public async Task<ResourceRepresentationStream> GetBinaryStreamAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        BusLog.Line(BusOp.Get, Channel, null, null, Asked(resource, "stream"));
        var activity = SdkTelemetry.Start(TelemetrySpans.ContentGet, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value }, { TelemetryKeys.ContentStream, true } });
        var response = await transport.ExchangeAsync(GatewayRoute.GetResourceRepresentation.Method, PathOf(GatewayRoute.GetResourceRepresentation, resource), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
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

    /// <summary>Reads a resource's description as JSON-LD.</summary>
    public async Task<GetResourceResponse> GetResourceGraphAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        BusLog.Line(BusOp.Get, Channel, null, null, Asked(resource, "graph"));
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGetGraph, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        return await transport.AnswerAsync<GetResourceResponse>(GatewayRoute.GetResourceJsonLd.Method, PathOf(GatewayRoute.GetResourceJsonLd, resource), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }
    /// <summary>Reads the annotations on a resource.</summary>
    public async Task<GetAnnotationsResponse> GetAnnotationsAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        BusLog.Line(BusOp.Get, Channel, null, null, Asked(resource, "annotations"));
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGetAnnotations, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        return await transport.AnswerAsync<GetAnnotationsResponse>(GatewayRoute.GetResourceAnnotations.Method, PathOf(GatewayRoute.GetResourceAnnotations, resource), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }
    /// <summary>Reads a resource's text with the page locations of its items.</summary>
    public async Task<AnchoredTextAnswer> GetAnchoredTextAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        BusLog.Line(BusOp.Get, Channel, null, null, Asked(resource, "anchoredText"));
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGetAnchoredText, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        return await transport.AnswerAsync<AnchoredTextAnswer>(GatewayRoute.GetResourceAnchoredText.Method, PathOf(GatewayRoute.GetResourceAnchoredText, resource), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }
    /// <summary>What a bus log line of a read of <paramref name="resource"/> shows: the resource, and which of its reads
    /// it is, when it is not of its bytes whole.</summary>
    private static JsonElement Asked(ResourceId resource, string? read)
    {
        var asked = new JsonObject { ["resourceId"] = resource.Value };
        if (read is not null) asked[read] = true;
        return JsonSerializer.SerializeToElement(asked);
    }

    private static string ContentType(HttpContent content) =>
        (content.Headers.NonValidated.TryGetValues("Content-Type", out var values) ? values.FirstOrDefault() : null)
        ?? throw new TransportError(TransportErrorCode.Error, "The content response has no media type");

    private static string PathOf(GatewayRoute route, ResourceId resource) => route.Path.Replace("{id}", Uri.EscapeDataString(resource.Value), StringComparison.Ordinal);

    /// <summary>What every sending of an upload reads: how it opens the bytes, and the one length the upload states of
    /// them. A held file states its size as the upload begins, and is opened for reading alone, leaving it to others to
    /// write: one written to as it is sent gives other than that length.</summary>
    private sealed record Sending(Func<Stream> Open, long? Length)
    {
        internal static Sending Of(ByteSource source) => source switch
        {
            ByteSource.Produced produced => new(produced.Open, produced.Length),
            ByteSource.Held held => Held(new FileInfo(held.File.FullName)),
        };

        /// <summary>Fails a sending, before any of it goes, whose held file is now another size than the upload
        /// states.</summary>
        internal void Unchanged(ByteSource source)
        {
            if (Of(source).Length is long now && Length is long length && now != length)
                throw new SourceFailure($"is {now} bytes, not the {length} it states", null);
        }

        private static Sending Held(FileInfo file) => new(
            () => file.Open(new FileStreamOptions
            {
                Mode = FileMode.Open,
                Access = FileAccess.Read,
                Share = FileShare.ReadWrite | FileShare.Delete,
                Options = FileOptions.Asynchronous | FileOptions.SequentialScan,
            }),
            Size(file));

        // A link's size is the size of the file it leads to. A file that is not there, that is no file, or that is a link
        // that cannot be followed or may not be read states no length, and its opening fails for what it is.
        private static long? Size(FileInfo file)
        {
            FileSystemInfo? target;
            try { target = file.ResolveLinkTarget(returnFinalTarget: true); }
            catch (Exception unfollowed) when (unfollowed is IOException or UnauthorizedAccessException) { return null; }
            return (target ?? file) is FileInfo { Exists: true } found ? found.Length : null;
        }
    }

    /// <summary>An upload's bytes, which each sending opens afresh and releases however the sending ends, stating their
    /// length only where the sending does. A source that cannot be opened or read, or that gives other than the length it
    /// states, fails the sending as a <see cref="SourceFailure"/>. A release that fails is told to
    /// <paramref name="unreleased"/> and never changes how the sending ends.</summary>
    private sealed class SourceContent(Sending source, Action<long> sent, Action<Exception> unreleased) : HttpContent
    {
        protected override bool TryComputeLength(out long length)
        {
            length = source.Length ?? 0;
            return source.Length is not null;
        }

        protected override Task SerializeToStreamAsync(Stream stream, TransportContext? context) => SerializeToStreamAsync(stream, context, CancellationToken.None);

        protected override async Task SerializeToStreamAsync(Stream stream, TransportContext? context, CancellationToken cancellationToken)
        {
            var opened = Open(source);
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
            finally { Release(opened); }
        }

        // The sending ends as it would have: after a 2xx the upload has its resource, and on a failure that failure stands.
        private void Release(Stream opened)
        {
            try { opened.Dispose(); }
            catch (Exception failure) { unreleased(failure); }
        }

        private static async Task<int> ReadAsync(Stream opened, byte[] buffer, CancellationToken cancellation)
        {
            try { return await opened.ReadAsync(buffer, cancellation).ConfigureAwait(Spawning.Captures); }
            catch (Exception error) when (error is not OperationCanceledException || !cancellation.IsCancellationRequested)
            {
                throw new SourceFailure("could not be read", error);
            }
        }

        private static Stream Open(Sending source)
        {
            try { return source.Open(); }
            catch (Exception error) { throw new SourceFailure("could not be opened", error); }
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
