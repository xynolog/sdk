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
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentPut, new ActivityTagsCollection { { TelemetryKeys.ContentFormat, request.Format } });
        using var stated = Begin(request.File, progress);
        var put = new JsonObject { ["name"] = request.Name, ["format"] = request.Format, ["storageUri"] = request.StorageUri };
        if (stated.Length is long size)
        {
            put["sizeBytes"] = size;
            activity?.SetTag(TelemetryKeys.ContentSizeBytes, size);
        }
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.PUT, Channel, null, null, JsonSerializer.SerializeToElement(put), Activity.Current?.Context ?? default);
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
            var form = new MultipartFormDataContent();
            foreach (var (field, value) in Fields(request)) form.Add(new StringContent(value), field);
            var file = new SourceContent(stated, stated.Open(), Sent);
            file.Headers.ContentType = new MediaTypeHeaderValue(request.Format);
            form.Add(file, UploadField.File, request.Name);
            return form;
        }, upload: true, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
        var created = await transport.ReplyAsync<CreateResourceResponse>(response, GatewayRoute.UploadResource.Path, cancellation).ConfigureAwait(Spawning.Captures);
        progress?.Report(new UploadProgress.Finished(new UploadProgressFinished { ResourceId = created.ResourceId }));
        return created;
    }

    /// <summary>The upload's bytes, as its sendings read them. A held file that cannot be opened has no size: the upload
    /// begins stating none, and ends with its source's failure.</summary>
    private Sending Begin(ByteSource source, IProgress<UploadProgress>? progress)
    {
        try
        {
            return Sending.Of(source, failure => transport.Report(new TransportError(TransportErrorCode.Error,
                GatewayRoute.UploadResource.Path + ": the upload's source could not be released", inner: failure)));
        }
        catch (SourceFailure unopened)
        {
            progress?.Report(new UploadProgress.Started(new UploadProgressStarted()));
            throw transport.Report(new TransportError(TransportErrorCode.Error, GatewayRoute.UploadResource.Path + ": " + unopened.Message, inner: unopened.InnerException));
        }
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
            (UploadField.OriginatedFrom, Json(request.OriginatedFrom)),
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
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGet, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null, Asked(resource, null), Activity.Current?.Context ?? default);
        using var response = await transport.ExchangeAsync(GatewayRoute.GetResourceRepresentation.Method, PathOf(GatewayRoute.GetResourceRepresentation, resource), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
        return new ResourceRepresentation { Data = new Binary(await response.Content.ReadAsByteArrayAsync(cancellation).ConfigureAwait(Spawning.Captures)), ContentType = ContentType(response.Content) };
    }

    /// <summary>Opens a resource's representation as a stream, which the caller disposes, closing the response it reads.</summary>
    public async Task<ResourceRepresentationStream> GetBinaryStreamAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        var activity = SdkTelemetry.Start(TelemetrySpans.ContentGet, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value }, { TelemetryKeys.ContentStream, true } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null, Asked(resource, "stream"), Activity.Current?.Context ?? default);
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
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGetGraph, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null, Asked(resource, "graph"), Activity.Current?.Context ?? default);
        return await transport.AnswerAsync<GetResourceResponse>(GatewayRoute.GetResourceJsonLd.Method, PathOf(GatewayRoute.GetResourceJsonLd, resource), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }
    /// <summary>Reads the annotations on a resource.</summary>
    public async Task<GetAnnotationsResponse> GetAnnotationsAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGetAnnotations, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null, Asked(resource, "annotations"), Activity.Current?.Context ?? default);
        return await transport.AnswerAsync<GetAnnotationsResponse>(GatewayRoute.GetResourceAnnotations.Method, PathOf(GatewayRoute.GetResourceAnnotations, resource), cancellation: cancellation).ConfigureAwait(Spawning.Captures);
    }
    /// <summary>Reads a resource's text with the page locations of its items.</summary>
    public async Task<AnchoredTextAnswer> GetAnchoredTextAsync(ResourceId resource, CancellationToken cancellation = default)
    {
        using var linked = Link(cancellation);
        cancellation = linked.Token;
        using var activity = SdkTelemetry.Start(TelemetrySpans.ContentGetAnchoredText, new ActivityTagsCollection { { TelemetryKeys.ResourceId, resource.Value } });
        BusLog.Line(ServiceTelemetryLogLinesBusOpsItem.GET, Channel, null, null, Asked(resource, "anchoredText"), Activity.Current?.Context ?? default);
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
    /// them. A held file is opened as the upload begins, and states the size of that opening, which the first sending
    /// reads; each later sending opens it afresh, and one that finds it another size fails before it is sent. It is
    /// opened for reading alone, leaving it to others to write: one written to as it is sent gives other than that
    /// length. What a sending opened it releases; a release that fails is told to <c>unreleased</c>, and the sending
    /// ends as it would have: after a 2xx the upload has its resource, and on a failure that failure stands.</summary>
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

    /// <summary>An upload's bytes, for one sending: <paramref name="opened"/>, the opening it was made with, and an
    /// opening afresh for each time it is sent again. It states their length only where the sending does, and releases
    /// each opening however its sending ends, and the one it was made with when it is disposed unsent. A source that
    /// cannot be opened or read, or that gives other than the length it states, fails the sending as a
    /// <see cref="SourceFailure"/>.</summary>
    private sealed class SourceContent(Sending source, Stream opened, Action<long> sent) : HttpContent
    {
        private Stream? unread = opened;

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
